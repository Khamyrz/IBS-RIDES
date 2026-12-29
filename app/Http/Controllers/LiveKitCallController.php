<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

class LiveKitCallController extends Controller
{
    private const ACTIVE_RIDE_STATUSES = ['Accepted', 'Arriving', 'In Progress'];

    private const RING_TIMEOUT_SECONDS = 20;

    private const MISSED_AUDIO_CALL_MARKER = '__IBS_MISSED_AUDIO_CALL__';

    public function token(Request $request): JsonResponse
    {
        $resolved = $this->resolveAuthorizedActiveRide($request, $request->input('ride_id'));
        if ($resolved instanceof JsonResponse) {
            return $resolved;
        }
        [$actor, $ride, $isRider] = $resolved;

        $livekitUrl = trim((string) config('services.livekit.url', ''));
        $apiKey = trim((string) config('services.livekit.api_key', ''));
        $apiSecret = trim((string) config('services.livekit.api_secret', ''));

        if ($livekitUrl === '' || $apiKey === '' || $apiSecret === '') {
            return response()->json([
                'error' => 'LiveKit voice call is not configured yet. Set LIVEKIT_URL, LIVEKIT_API_KEY, and LIVEKIT_API_SECRET in backend/.env.',
            ], 503);
        }

        $rideId = (int) $ride->id;
        $actorId = (int) $actor->id;
        $roomName = 'ibs-ride-'.$rideId;
        $participantRole = $isRider ? 'rider' : 'commuter';
        $identity = $participantRole.'-'.$actorId;
        $participantName = trim(((string) ($actor->first_name ?? '')).' '.((string) ($actor->last_name ?? '')));
        if ($participantName === '') {
            $participantName = $isRider ? 'Rider' : 'Passenger';
        }

        $action = strtolower(trim((string) $request->input('action', 'start')));
        $cacheKey = $this->callCacheKey($rideId);
        $existing = Cache::get($cacheKey);
        $now = time();

        $existingRingingFresh = is_array($existing)
            && ($existing['status'] ?? '') === 'ringing'
            && ($now - (int) ($existing['started_at'] ?? $existing['updated_at'] ?? 0)) <= self::RING_TIMEOUT_SECONDS + 2;

        if ($action === 'accept' && $existingRingingFresh) {
            $callState = [
                ...$existing,
                'status' => 'accepted',
                'accepted_by_user_id' => $actorId,
                'updated_at' => $now,
            ];
            Cache::put($cacheKey, $callState, now()->addHours(2));
        } elseif ($existingRingingFresh && (int) ($existing['caller_user_id'] ?? 0) !== $actorId) {
            $callState = [
                ...$existing,
                'status' => 'accepted',
                'accepted_by_user_id' => $actorId,
                'updated_at' => $now,
            ];
            Cache::put($cacheKey, $callState, now()->addHours(2));
        } else {
            $callState = [
                'call_id' => 'call-'.$rideId.'-'.bin2hex(random_bytes(6)),
                'ride_id' => $rideId,
                'caller_user_id' => $actorId,
                'caller_role' => $participantRole,
                'caller_name' => $participantName,
                'status' => 'ringing',
                'started_at' => $now,
                'updated_at' => $now,
                'missed_logged' => false,
            ];
            Cache::put($cacheKey, $callState, now()->addSeconds(120));
        }

        $ttl = 7200; // 2 hours
        $payload = [
            'iss' => $apiKey,
            'sub' => $identity,
            'name' => $participantName,
            'nbf' => $now - 5,
            'exp' => $now + $ttl,
            'jti' => $identity.'-'.$now,
            'video' => [
                'roomJoin' => true,
                'room' => $roomName,
                'canPublish' => true,
                'canSubscribe' => true,
                'canPublishData' => true,
            ],
        ];

        $token = $this->signJwt($payload, $apiSecret);

        return response()->json([
            'url' => $livekitUrl,
            'token' => $token,
            'room' => $roomName,
            'identity' => $identity,
            'participant_name' => $participantName,
            'ride_id' => $rideId,
            'call' => $callState,
        ]);
    }

    public function status(Request $request): JsonResponse
    {
        $resolved = $this->resolveAuthorizedActiveRide($request, $request->query('ride_id'));
        if ($resolved instanceof JsonResponse) {
            return $resolved;
        }
        [, $ride] = $resolved;

        $rideId = (int) $ride->id;
        $cacheKey = $this->callCacheKey($rideId);
        $call = Cache::get($cacheKey);
        if (! is_array($call)) {
            return response()->json(['call' => null]);
        }

        $startedAt = (int) ($call['started_at'] ?? $call['updated_at'] ?? 0);
        $status = (string) ($call['status'] ?? '');
        if ($status === 'ringing' && $startedAt > 0 && (time() - $startedAt) >= self::RING_TIMEOUT_SECONDS) {
            $call = $this->markCallMissed($ride, $call, $cacheKey);
        }

        return response()->json(['call' => $call]);
    }

    public function signal(Request $request): JsonResponse
    {
        $resolved = $this->resolveAuthorizedActiveRide($request, $request->input('ride_id'));
        if ($resolved instanceof JsonResponse) {
            return $resolved;
        }
        [$actor, $ride] = $resolved;

        $action = strtolower(trim((string) $request->input('action', '')));
        if (! in_array($action, ['accept', 'decline', 'end', 'missed'], true)) {
            return response()->json(['error' => 'Invalid call action.'], 422);
        }

        $rideId = (int) $ride->id;
        $cacheKey = $this->callCacheKey($rideId);
        $existing = Cache::get($cacheKey);

        if ($action === 'missed') {
            $base = is_array($existing) ? $existing : [
                'call_id' => 'call-'.$rideId.'-'.time(),
                'ride_id' => $rideId,
                'caller_user_id' => (int) $actor->id,
                'caller_role' => '',
                'caller_name' => '',
                'status' => 'ringing',
                'started_at' => time() - self::RING_TIMEOUT_SECONDS,
                'updated_at' => time(),
                'missed_logged' => false,
            ];
            $callState = $this->markCallMissed($ride, $base, $cacheKey);

            return response()->json(['call' => $callState]);
        }

        $nextStatus = match ($action) {
            'accept' => 'accepted',
            'decline' => 'declined',
            'end' => 'ended',
        };

        $callState = is_array($existing)
            ? [
                ...$existing,
                'status' => $nextStatus,
                'acted_by_user_id' => (int) $actor->id,
                'updated_at' => time(),
            ]
            : [
                'call_id' => 'call-'.$rideId.'-'.time(),
                'ride_id' => $rideId,
                'caller_user_id' => (int) $actor->id,
                'caller_role' => '',
                'caller_name' => '',
                'status' => $nextStatus,
                'acted_by_user_id' => (int) $actor->id,
                'updated_at' => time(),
            ];

        $ttl = $nextStatus === 'accepted' ? now()->addHours(2) : now()->addSeconds(20);
        Cache::put($cacheKey, $callState, $ttl);

        return response()->json(['call' => $callState]);
    }

    private function markCallMissed(object $ride, array $call, string $cacheKey): array
    {
        $alreadyLogged = (bool) ($call['missed_logged'] ?? false);
        $callId = (string) ($call['call_id'] ?? '');
        $dedupeKey = $callId !== '' ? 'ibs_ride_call_missed_'.$callId : null;

        if (! $alreadyLogged && ($dedupeKey === null || Cache::add($dedupeKey, true, now()->addMinutes(10)))) {
            $this->logMissedAudioCallMessage($ride, (int) ($call['caller_user_id'] ?? 0));
        }

        $updated = [
            ...$call,
            'status' => 'missed',
            'missed_logged' => true,
            'updated_at' => time(),
        ];
        Cache::put($cacheKey, $updated, now()->addSeconds(20));

        return $updated;
    }

    private function logMissedAudioCallMessage(object $ride, int $callerUserId): void
    {
        $commuterId = (int) ($ride->commuter_user_id ?? 0);
        $riderId = (int) ($ride->rider_user_id ?? 0);
        if ($commuterId <= 0 || $riderId <= 0) {
            return;
        }
        $senderId = $callerUserId > 0 ? $callerUserId : $commuterId;

        try {
            DB::statement(
                'INSERT IGNORE INTO conversations (commuter_user_id, rider_user_id) VALUES (?, ?)',
                [$commuterId, $riderId],
            );
            $conversationId = DB::table('conversations')
                ->where('commuter_user_id', $commuterId)
                ->where('rider_user_id', $riderId)
                ->value('id');

            if ($conversationId) {
                DB::table('conversation_messages')->insert([
                    'conversation_id' => (int) $conversationId,
                    'sender_user_id' => $senderId,
                    'body' => self::MISSED_AUDIO_CALL_MARKER,
                    'created_at' => now('UTC')->format('Y-m-d H:i:s'),
                ]);
            }
        } catch (\Throwable) {
            // Do not fail call status if conversation logging encounters an error.
        }
    }

    /**
     * @return array{0: object, 1: object, 2: bool}|JsonResponse
     */
    private function resolveAuthorizedActiveRide(Request $request, mixed $rawRideId): array|JsonResponse
    {
        $actor = $request->attributes->get('topup.actor');
        if ($actor === null) {
            return response()->json(['error' => 'Authentication required.'], 401);
        }

        $rideId = filter_var($rawRideId, FILTER_VALIDATE_INT, [
            'options' => ['min_range' => 1],
        ]);
        if ($rideId === false) {
            return response()->json(['error' => 'A valid ride_id is required.'], 422);
        }

        $ride = DB::table('rides')
            ->where('id', $rideId)
            ->select(['id', 'commuter_user_id', 'rider_user_id', 'status'])
            ->first();

        if ($ride === null) {
            return response()->json(['error' => 'Ride not found.'], 404);
        }

        $actorId = (int) $actor->id;
        $isCommuter = (int) $ride->commuter_user_id === $actorId;
        $isRider = $ride->rider_user_id !== null && (int) $ride->rider_user_id === $actorId;
        if (! $isCommuter && ! $isRider) {
            return response()->json(['error' => 'You are not a participant of this ride.'], 403);
        }

        if (! in_array((string) $ride->status, self::ACTIVE_RIDE_STATUSES, true)) {
            return response()->json([
                'error' => 'Voice call is only available during an active trip.',
            ], 409);
        }

        return [$actor, $ride, $isRider];
    }

    private function callCacheKey(int $rideId): string
    {
        return 'ibs_ride_call_'.$rideId;
    }

    private function directCallCacheKey(int $targetUserId): string
    {
        return 'ibs_direct_call_'.$targetUserId;
    }

    public function directToken(Request $request): JsonResponse
    {
        $actor = $request->attributes->get('topup.actor');
        if ($actor === null) {
            return response()->json(['error' => 'Authentication required.'], 401);
        }

        $livekitUrl = trim((string) config('services.livekit.url', ''));
        $apiKey = trim((string) config('services.livekit.api_key', ''));
        $apiSecret = trim((string) config('services.livekit.api_secret', ''));
        if ($livekitUrl === '' || $apiKey === '' || $apiSecret === '') {
            return response()->json([
                'error' => 'LiveKit voice call is not configured yet. Set LIVEKIT_URL, LIVEKIT_API_KEY, and LIVEKIT_API_SECRET in backend/.env.',
            ], 503);
        }

        $action = strtolower(trim((string) $request->input('action', 'start')));
        $actorId = (int) $actor->id;
        $actorRole = strtoupper((string) ($actor->role ?? ''));
        $isAdminCaller = in_array($actorRole, ['NAV', 'CEO', 'AXMA', 'AEX', 'BCS', 'BNK'], true);

        $targetUser = null;
        $rawTargetId = $request->input('target_user_id');
        if ($action === 'accept' && ! $isAdminCaller) {
            $targetUserId = $actorId;
            $targetUser = DB::table('users')
                ->where('id', $targetUserId)
                ->select(['id', 'first_name', 'last_name', 'phone', 'photo_path'])
                ->first();
        } else {
            if (! $isAdminCaller && (int) $rawTargetId !== $actorId) {
                return response()->json(['error' => 'Only NAV/Admin accounts can initiate a direct call.'], 403);
            }
            $targetId = filter_var($rawTargetId, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
            if ($targetId !== false) {
                $targetUser = DB::table('users')
                    ->where('id', $targetId)
                    ->select(['id', 'first_name', 'last_name', 'phone', 'photo_path'])
                    ->first();
            }
            if ($targetUser === null) {
                $phoneDigits = preg_replace('/\D+/', '', (string) $request->input('phone', ''));
                if ($phoneDigits !== '') {
                    $targetUser = DB::table('users')
                        ->whereRaw("REPLACE(REPLACE(REPLACE(COALESCE(phone, ''), '-', ''), ' ', ''), '+', '') LIKE ?", ['%'.substr($phoneDigits, -10)])
                        ->select(['id', 'first_name', 'last_name', 'phone', 'photo_path'])
                        ->first();
                }
            }
        }

        if ($targetUser === null) {
            return response()->json(['error' => 'No account was found for that contact number.'], 404);
        }

        $targetUserId = (int) $targetUser->id;
        $targetName = trim(((string) ($targetUser->first_name ?? '')).' '.((string) ($targetUser->last_name ?? '')));
        if ($targetName === '') {
            $targetName = 'Account #'.$targetUserId;
        }
        $targetPhotoPath = is_string($targetUser->photo_path ?? null) && trim($targetUser->photo_path) !== ''
            ? trim($targetUser->photo_path)
            : null;
        $callerPhotoRaw = DB::table('users')->where('id', $actorId)->value('photo_path');
        $callerPhotoPath = is_string($callerPhotoRaw) && trim($callerPhotoRaw) !== ''
            ? trim($callerPhotoRaw)
            : null;

        $actorName = trim(((string) ($actor->first_name ?? '')).' '.((string) ($actor->last_name ?? '')));
        if ($actorName === '') {
            $actorName = $actorRole !== '' ? $actorRole.' Account' : 'User';
        }
        $callerDisplay = $actorRole === 'NAV' ? 'Nav: '.$actorName : ($isAdminCaller ? $actorRole.': '.$actorName : $actorName);

        $roomName = 'ibs-nav-call-'.$targetUserId;
        $cacheKey = $this->directCallCacheKey($targetUserId);
        $existing = Cache::get($cacheKey);
        $now = time();

        if ($action === 'accept' && $targetUserId === $actorId) {
            if (! is_array($existing) || ($existing['status'] ?? '') !== 'ringing') {
                return response()->json(['error' => 'This incoming call is no longer ringing.'], 409);
            }
            $callState = [
                ...$existing,
                'status' => 'accepted',
                'accepted_by_user_id' => $actorId,
                'updated_at' => $now,
            ];
            Cache::put($cacheKey, $callState, now()->addHours(2));
            $identity = 'user-'.$actorId;
            $participantName = $targetName;
        } else {
            $callState = [
                'call_id' => 'dcall-'.$targetUserId.'-'.bin2hex(random_bytes(6)),
                'ride_id' => 0,
                'target_user_id' => $targetUserId,
                'target_name' => $targetName,
                'target_photo_path' => $targetPhotoPath,
                'caller_user_id' => $actorId,
                'caller_role' => $actorRole,
                'caller_name' => $callerDisplay,
                'caller_photo_path' => $callerPhotoPath,
                'room' => $roomName,
                'is_direct' => true,
                'status' => 'ringing',
                'started_at' => $now,
                'updated_at' => $now,
                'missed_logged' => false,
            ];
            Cache::put($cacheKey, $callState, now()->addSeconds(120));
            $identity = strtolower($actorRole ?: 'nav').'-'.$actorId;
            $participantName = $callerDisplay;
        }

        $ttl = 7200;
        $payload = [
            'iss' => $apiKey,
            'sub' => $identity,
            'name' => $participantName,
            'nbf' => $now - 5,
            'exp' => $now + $ttl,
            'jti' => $identity.'-'.$now,
            'video' => [
                'roomJoin' => true,
                'room' => $roomName,
                'canPublish' => true,
                'canSubscribe' => true,
                'canPublishData' => true,
            ],
        ];

        $token = $this->signJwt($payload, $apiSecret);

        return response()->json([
            'url' => $livekitUrl,
            'token' => $token,
            'room' => $roomName,
            'identity' => $identity,
            'participant_name' => $participantName,
            'target_user_id' => $targetUserId,
            'target_name' => $targetName,
            'target_photo_path' => $targetPhotoPath,
            'caller_photo_path' => $callState['caller_photo_path'] ?? $callerPhotoPath,
            'call' => $callState,
        ]);
    }

    public function directStatus(Request $request): JsonResponse
    {
        $actor = $request->attributes->get('topup.actor');
        if ($actor === null) {
            return response()->json(['error' => 'Authentication required.'], 401);
        }

        $actorId = (int) $actor->id;
        $actorRole = strtoupper((string) ($actor->role ?? ''));
        $isAdmin = in_array($actorRole, ['NAV', 'CEO', 'AXMA', 'AEX', 'BCS', 'BNK'], true);

        $rawTarget = $request->query('target_user_id');
        if ($rawTarget !== null && $rawTarget !== '') {
            $targetUserId = filter_var($rawTarget, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
            if ($targetUserId === false) {
                return response()->json(['error' => 'A valid target_user_id is required.'], 422);
            }
            if (! $isAdmin && $targetUserId !== $actorId) {
                return response()->json(['error' => 'Forbidden.'], 403);
            }
        } else {
            $targetUserId = $actorId;
        }

        $cacheKey = $this->directCallCacheKey($targetUserId);
        $call = Cache::get($cacheKey);
        if (! is_array($call)) {
            return response()->json(['call' => null]);
        }

        $startedAt = (int) ($call['started_at'] ?? $call['updated_at'] ?? 0);
        $status = (string) ($call['status'] ?? '');
        if ($status === 'ringing' && $startedAt > 0 && (time() - $startedAt) >= self::RING_TIMEOUT_SECONDS) {
            $call = $this->markDirectCallMissed($targetUserId, $call, $cacheKey);
        }

        return response()->json(['call' => $call]);
    }

    public function directSignal(Request $request): JsonResponse
    {
        $actor = $request->attributes->get('topup.actor');
        if ($actor === null) {
            return response()->json(['error' => 'Authentication required.'], 401);
        }

        $actorId = (int) $actor->id;
        $actorRole = strtoupper((string) ($actor->role ?? ''));
        $isAdmin = in_array($actorRole, ['NAV', 'CEO', 'AXMA', 'AEX', 'BCS', 'BNK'], true);

        $rawTarget = $request->input('target_user_id');
        if ($rawTarget !== null && $rawTarget !== '') {
            $targetUserId = filter_var($rawTarget, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
            if ($targetUserId === false) {
                return response()->json(['error' => 'A valid target_user_id is required.'], 422);
            }
            if (! $isAdmin && $targetUserId !== $actorId) {
                return response()->json(['error' => 'Forbidden.'], 403);
            }
        } else {
            $targetUserId = $actorId;
        }

        $action = strtolower(trim((string) $request->input('action', '')));
        if (! in_array($action, ['accept', 'decline', 'end', 'missed'], true)) {
            return response()->json(['error' => 'Invalid call action.'], 422);
        }

        $cacheKey = $this->directCallCacheKey($targetUserId);
        $existing = Cache::get($cacheKey);

        if ($action === 'missed') {
            $base = is_array($existing) ? $existing : [
                'call_id' => 'dcall-'.$targetUserId.'-'.time(),
                'ride_id' => 0,
                'target_user_id' => $targetUserId,
                'caller_user_id' => $actorId,
                'caller_role' => $actorRole,
                'caller_name' => $actorRole === 'NAV'
                    ? 'Nav: '.trim(((string) ($actor->first_name ?? '')).' '.((string) ($actor->last_name ?? '')))
                    : 'NAV',
                'is_direct' => true,
                'status' => 'ringing',
                'started_at' => time() - self::RING_TIMEOUT_SECONDS,
                'updated_at' => time(),
                'missed_logged' => false,
            ];
            $callState = $this->markDirectCallMissed($targetUserId, $base, $cacheKey);

            return response()->json(['call' => $callState]);
        }

        $nextStatus = match ($action) {
            'accept' => 'accepted',
            'decline' => 'declined',
            'end' => 'ended',
        };

        $callState = is_array($existing)
            ? [
                ...$existing,
                'status' => $nextStatus,
                'acted_by_user_id' => $actorId,
                'updated_at' => time(),
            ]
            : [
                'call_id' => 'dcall-'.$targetUserId.'-'.time(),
                'ride_id' => 0,
                'target_user_id' => $targetUserId,
                'caller_user_id' => $actorId,
                'caller_role' => $actorRole,
                'caller_name' => '',
                'is_direct' => true,
                'status' => $nextStatus,
                'acted_by_user_id' => $actorId,
                'updated_at' => time(),
            ];

        $ttl = $nextStatus === 'accepted' ? now()->addHours(2) : now()->addSeconds(20);
        Cache::put($cacheKey, $callState, $ttl);

        return response()->json(['call' => $callState]);
    }

    private function markDirectCallMissed(int $targetUserId, array $call, string $cacheKey): array
    {
        $alreadyLogged = (bool) ($call['missed_logged'] ?? false);
        $callId = (string) ($call['call_id'] ?? '');
        $dedupeKey = $callId !== '' ? 'ibs_direct_call_missed_'.$callId : null;

        if (! $alreadyLogged && ($dedupeKey === null || Cache::add($dedupeKey, true, now()->addMinutes(10)))) {
            $callerName = trim((string) ($call['caller_name'] ?? ''));
            if ($callerName === '') {
                $callerName = 'Nav';
            }
            try {
                DB::table('notifications')->insert([
                    'user_id' => $targetUserId,
                    'type' => 'call.missed',
                    'title' => 'Missed audio call',
                    'message' => 'Missed audio call from '.$callerName.'.',
                    'created_at' => now('UTC')->format('Y-m-d H:i:s'),
                ]);
            } catch (\Throwable) {
                // Keep status response resilient even if notification insert fails.
            }
        }

        $updated = [
            ...$call,
            'status' => 'missed',
            'missed_logged' => true,
            'updated_at' => time(),
        ];
        Cache::put($cacheKey, $updated, now()->addSeconds(20));

        return $updated;
    }

    private function signJwt(array $payload, string $secret): string
    {
        $header = ['alg' => 'HS256', 'typ' => 'JWT'];
        $segments = [
            $this->base64UrlEncode((string) json_encode($header, JSON_UNESCAPED_SLASHES)),
            $this->base64UrlEncode((string) json_encode($payload, JSON_UNESCAPED_SLASHES)),
        ];
        $signingInput = implode('.', $segments);
        $signature = hash_hmac('sha256', $signingInput, $secret, true);
        $segments[] = $this->base64UrlEncode($signature);

        return implode('.', $segments);
    }

    private function base64UrlEncode(string $data): string
    {
        return rtrim(strtr(base64_encode($data), '+/', '-_'), '=');
    }
}
