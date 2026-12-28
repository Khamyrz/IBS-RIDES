<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class LiveKitCallController extends Controller
{
    public function token(Request $request): JsonResponse
    {
        $actor = $request->attributes->get('topup.actor');
        if ($actor === null) {
            return response()->json(['error' => 'Authentication required.'], 401);
        }

        $rideId = filter_var($request->input('ride_id'), FILTER_VALIDATE_INT, [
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

        $activeStatuses = ['Accepted', 'Arriving', 'In Progress'];
        if (! in_array((string) $ride->status, $activeStatuses, true)) {
            return response()->json([
                'error' => 'Voice call is only available during an active trip.',
            ], 409);
        }

        $livekitUrl = trim((string) config('services.livekit.url', ''));
        $apiKey = trim((string) config('services.livekit.api_key', ''));
        $apiSecret = trim((string) config('services.livekit.api_secret', ''));

        if ($livekitUrl === '' || $apiKey === '' || $apiSecret === '') {
            return response()->json([
                'error' => 'LiveKit voice call is not configured yet. Set LIVEKIT_URL, LIVEKIT_API_KEY, and LIVEKIT_API_SECRET in backend/.env.',
            ], 503);
        }

        $roomName = 'ibs-ride-'.$rideId;
        $participantRole = $isRider ? 'rider' : 'commuter';
        $identity = $participantRole.'-'.$actorId;
        $participantName = trim(((string) ($actor->first_name ?? '')).' '.((string) ($actor->last_name ?? '')));
        if ($participantName === '') {
            $participantName = $isRider ? 'Rider' : 'Passenger';
        }

        $now = time();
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
        ]);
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
