<?php

namespace App\Http\Controllers;

use Carbon\CarbonImmutable;
use Illuminate\Http\Exceptions\HttpResponseException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Str;
use Throwable;

class TopupController extends Controller
{
    public function channels(): JsonResponse
    {
        $channels = DB::table('topup_channels')
            ->where('status', 'Active')
            ->orderBy('id')
            ->get(['id', 'name', 'account_name', 'account_number']);

        return $this->success(['channels' => $channels]);
    }

    public function submit(Request $request): JsonResponse
    {
        $actor = $this->actor($request, ['CLP', 'CLB']);
        $channelId = $this->positiveInteger($request->input('channel_id'), 'channel_id');
        $amount = $this->amount($request->input('amount'));
        $channel = DB::table('topup_channels')
            ->where('id', $channelId)
            ->where('status', 'Active')
            ->first(['id', 'name', 'account_number']);
        if ($channel === null) {
            return $this->error('That receive account is no longer available.', 404);
        }

        $photo = $this->decodeProof($request->input('photo_base64'));
        if ($photo instanceof JsonResponse) {
            return $photo;
        }
        $proofPath = $this->storeProof($photo['binary'], $photo['extension']);
        $reference = 'CS'.now('UTC')->format('YmdHis').random_int(100000, 999999);

        try {
            $requestId = DB::transaction(function () use ($actor, $channel, $amount, $reference, $proofPath): int {
                $id = DB::table('topup_requests')->insertGetId([
                    'reference' => $reference,
                    'user_id' => $actor->id,
                    'account_role' => $actor->role,
                    'channel_id' => $channel->id,
                    'channel_name' => $channel->name,
                    'channel_account_number' => $channel->account_number,
                    'amount' => $amount,
                    'proof_path' => $proofPath,
                ]);
                DB::table('admin_audit_logs')->insert([
                    'actor_user_id' => $actor->id,
                    'action' => 'topup.requested',
                    'entity_type' => 'topup_request',
                    'entity_id' => $id,
                    'details' => json_encode(
                        ['amount' => $amount, 'reference' => $reference],
                        JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR,
                    ),
                ]);

                return $id;
            });
        } catch (Throwable $exception) {
            $this->deleteProof($proofPath);
            throw $exception;
        }

        return $this->success(['request' => $this->requestRow($requestId)], 201);
    }

    public function mine(Request $request): JsonResponse
    {
        $actor = $this->actor($request);
        $requests = DB::table('topup_requests')
            ->where('user_id', $actor->id)
            ->where('account_role', $actor->role)
            ->orderByDesc('id')
            ->limit(100)
            ->get([
                'id',
                'reference',
                'channel_name',
                'channel_account_number',
                'account_role',
                'amount',
                'points_amount',
                'points_awarded',
                'points_deducted',
                'status',
                'note',
                'point_transaction_id',
                'created_at',
                'decided_at',
            ])
            ->map(fn (object $row): object => $this->formatAmounts($row));

        return $this->success(['requests' => $requests]);
    }

    public function adminRequests(Request $request): JsonResponse
    {
        $this->actor($request, ['CEO']);
        $requests = DB::table('topup_requests as t')
            ->join('users as u', 'u.id', '=', 't.user_id')
            ->join('roles as role', 'role.id', '=', 'u.role_id')
            ->leftJoin('point_balances as pb', function ($join): void {
                $join->on('pb.user_id', '=', 't.user_id')
                    ->on('pb.account_role', '=', 't.account_role');
            })
            ->leftJoin('current_locations as location', 'location.user_id', '=', 't.user_id')
            ->orderByRaw("t.status = 'Pending' DESC")
            ->orderByDesc('t.id')
            ->limit(300)
            ->get([
                't.id',
                't.reference',
                't.user_id',
                't.channel_name',
                't.channel_account_number',
                't.amount',
                't.points_amount',
                't.points_awarded',
                't.points_deducted',
                DB::raw('COALESCE(pb.balance, 0.00) AS current_points_balance'),
                't.proof_path',
                't.status',
                't.note',
                't.point_transaction_id',
                DB::raw(
                    'EXISTS (
                        SELECT 1 FROM point_transactions AS reversal
                        WHERE reversal.reverts_transaction_id = t.point_transaction_id
                    ) AS points_reverted'
                ),
                DB::raw('location.user_id IS NOT NULL AS has_current_location'),
                't.created_at',
                't.decided_at',
                DB::raw($this->nicknameExpression()),
                'u.email',
                DB::raw(
                    "CASE t.account_role
                        WHEN 'CLP' THEN 'Rider'
                        WHEN 'CLB' THEN 'Commuter'
                        ELSE t.account_role
                    END AS account_type"
                ),
                'location.recorded_at as location_recorded_at',
            ])
            ->map(fn (object $row): object => $this->formatAmounts($row));

        return $this->success(['requests' => $requests]);
    }

    public function locationLabel(Request $request): JsonResponse
    {
        $this->actor($request, ['CEO']);
        $userId = filter_var($request->query('user_id'), FILTER_VALIDATE_INT, [
            'options' => ['min_range' => 1],
        ]);
        if ($userId === false) {
            return $this->error('A valid user_id is required.', 422);
        }

        $location = DB::table('current_locations')
            ->where('user_id', $userId)
            ->first(['latitude', 'longitude']);
        if ($location === null) {
            return $this->success(['label' => null]);
        }

        require_once app_path('Legacy/handlers.php');

        return $this->success([
            'label' => api_reverse_place_label((float) $location->latitude, (float) $location->longitude),
        ]);
    }

    public function earnings(Request $request): JsonResponse
    {
        $this->actor($request, ['CEO']);
        $timezone = 'Asia/Manila';
        $currentMonth = now($timezone)->format('Y-m');
        $month = $request->query('month', $currentMonth);
        if (! is_string($month) || ! preg_match('/^\d{4}-(0[1-9]|1[0-2])$/D', $month)) {
            return $this->error('Month must use the YYYY-MM format.', 422);
        }
        if ($month > $currentMonth) {
            return $this->error('Future months are not available in the earnings calendar.', 422);
        }

        $settings = DB::table('topup_point_settings as s')
            ->leftJoin('users as u', 'u.id', '=', 's.updated_by')
            ->where('s.id', 1)
            ->first([
                's.deduction_points',
                's.updated_at',
                DB::raw($this->nicknameExpression()),
            ]);
        $settings ??= (object) [
            'deduction_points' => '0.00',
            'updated_at' => null,
            'nickname' => null,
        ];

        return $this->success([
            'settings' => [
                'deduction_points' => $this->formatAmount($settings->deduction_points),
                'updated_at' => $settings->updated_at,
                'updated_by' => $settings->nickname,
            ],
            'ledger' => $this->monthlyEarningsLedger($month, $timezone, $currentMonth),
        ]);
    }

    private function monthlyEarningsLedger(string $month, string $timezone, string $currentMonth): array
    {
        $start = CarbonImmutable::parse($month.'-01', $timezone)->startOfMonth();
        $end = $start->addMonth();
        $lastVisibleDay = $month === $currentMonth
            ? CarbonImmutable::now($timezone)->startOfDay()
            : $end->subDay();
        $visibleEnd = $month === $currentMonth
            ? $lastVisibleDay->addDay()
            : $end;
        $startUtc = $start->setTimezone('UTC')->format('Y-m-d H:i:s');
        $endUtc = $visibleEnd->setTimezone('UTC')->format('Y-m-d H:i:s');
        $daily = [];

        $topups = DB::table('topup_requests')
            ->where('status', 'Completed')
            ->whereNotNull('decided_at')
            ->where('decided_at', '>=', $startUtc)
            ->where('decided_at', '<', $endUtc)
            ->whereNotExists(function ($query): void {
                $query->selectRaw('1')
                    ->from('point_transactions as reversal')
                    ->whereColumn('reversal.reverts_transaction_id', 'topup_requests.point_transaction_id');
            })
            ->get(['amount', 'decided_at']);

        $commissions = DB::table('point_transactions')
            ->where('entry_type', 'Debit')
            ->where('kind', 'Ride commission')
            ->where('created_at', '>=', $startUtc)
            ->where('created_at', '<', $endUtc)
            ->whereNotExists(function ($query): void {
                $query->selectRaw('1')
                    ->from('point_transactions as reversal')
                    ->whereColumn('reversal.reverts_transaction_id', 'point_transactions.id');
            })
            ->get(['amount', 'created_at']);

        foreach ($topups as $topup) {
            $date = CarbonImmutable::parse($topup->decided_at, 'UTC')
                ->setTimezone($timezone)
                ->format('Y-m-d');
            $daily[$date] ??= ['topup_payments_php' => 0, 'ride_commission_points' => 0];
            $daily[$date]['topup_payments_php'] += $this->amountInCents($this->formatAmount($topup->amount));
        }
        foreach ($commissions as $commission) {
            $date = CarbonImmutable::parse($commission->created_at, 'UTC')
                ->setTimezone($timezone)
                ->format('Y-m-d');
            $daily[$date] ??= ['topup_payments_php' => 0, 'ride_commission_points' => 0];
            $daily[$date]['ride_commission_points'] += $this->amountInCents($this->formatAmount($commission->amount));
        }

        $days = [];
        for ($date = $start; $date->lte($lastVisibleDay); $date = $date->addDay()) {
            $key = $date->format('Y-m-d');
            $topupPayment = $daily[$key]['topup_payments_php'] ?? 0;
            $rideCommission = $daily[$key]['ride_commission_points'] ?? 0;
            $days[] = [
                'date' => $key,
                'topup_payments_php' => $this->amountFromCents($topupPayment),
                'ride_commission_points' => $this->amountFromCents($rideCommission),
            ];
        }

        return [
            'month' => $month,
            'current_month' => $currentMonth,
            'current_date' => CarbonImmutable::now($timezone)->format('Y-m-d'),
            'topup_payments_php' => $this->amountFromCents(array_sum(array_column($daily, 'topup_payments_php'))),
            'ride_commission_points' => $this->amountFromCents(array_sum(array_column($daily, 'ride_commission_points'))),
            'days' => $days,
        ];
    }

    public function saveTopupSettings(Request $request): JsonResponse
    {
        $actor = $this->actor($request, ['CEO']);
        $deduction = $this->nonNegativeAmount($request->input('deduction_points'));

        DB::transaction(function () use ($actor, $deduction): void {
            DB::table('topup_point_settings')->insertOrIgnore([
                'id' => 1,
                'deduction_points' => '0.00',
            ]);
            DB::table('topup_point_settings')->where('id', 1)->lockForUpdate()->first();
            DB::table('topup_point_settings')->where('id', 1)->update([
                'deduction_points' => $deduction,
                'updated_by' => $actor->id,
            ]);
            DB::table('admin_audit_logs')->insert([
                'actor_user_id' => $actor->id,
                'action' => 'topup.deduction_updated',
                'entity_type' => 'topup_point_setting',
                'entity_id' => 1,
                'details' => json_encode(
                    ['deduction_points' => $deduction],
                    JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR,
                ),
            ]);
        });

        return $this->earnings($request);
    }

    public function decide(Request $request): JsonResponse
    {
        $actor = $this->actor($request, ['CEO']);
        $requestId = $this->positiveInteger($request->input('request_id'), 'request_id');
        $decision = $request->input('decision');
        if (! in_array($decision, ['complete', 'reject'], true)) {
            return $this->error('Decision must be complete or reject.');
        }
        $reject = $decision === 'reject';
        $amount = $reject ? null : $this->amount($request->input('amount'));
        $note = is_string($request->input('note')) && trim($request->input('note')) !== ''
            ? Str::limit(trim($request->input('note')), 255, '')
            : ($reject ? 'Rejected by administrator' : null);

        $before = DB::table('topup_requests')->where('id', $requestId)->first(['id', 'status', 'proof_path']);
        if ($before === null) {
            return $this->error('Top-up request not found.', 404);
        }
        if ($before->status !== 'Pending') {
            return $this->error('That request was already decided.', 409);
        }

        $decided = DB::transaction(function () use ($requestId, $actor, $reject, $amount, $note): array {
            $topup = DB::table('topup_requests')->where('id', $requestId)->lockForUpdate()->first();
            if ($topup === null || $topup->status !== 'Pending') {
                throw new HttpResponseException($this->error('That request was already decided.', 409));
            }

            $now = now('UTC');
            $transactionId = null;
            $awarded = null;
            $deduction = null;
            $credited = null;
            if ($reject) {
                DB::table('topup_requests')->where('id', $requestId)->update([
                    'status' => 'Rejected',
                    'note' => $note,
                    'decided_by' => $actor->id,
                    'decided_at' => $now,
                    'proof_path' => null,
                ]);
                DB::table('notifications')->insert([
                    'user_id' => $topup->user_id,
                    'type' => 'topup.rejected',
                    'title' => 'Top-up rejected',
                    'message' => "Your top-up {$topup->reference} of {$topup->amount} was rejected. Reason: {$note}.",
                ]);
            } else {
                DB::table('topup_point_settings')->insertOrIgnore([
                    'id' => 1,
                    'deduction_points' => '0.00',
                ]);
                $settings = DB::table('topup_point_settings')
                    ->where('id', 1)
                    ->lockForUpdate()
                    ->first();
                $deduction = $this->formatAmount($settings->deduction_points ?? '0.00');
                $awarded = (string) $amount;
                $awardedCents = $this->amountInCents($awarded);
                $deductionCents = $this->amountInCents($deduction);
                if ($deductionCents >= $awardedCents) {
                    throw new HttpResponseException(
                        $this->error(
                            "Points to send must be greater than the {$deduction} point top-up deduction.",
                            422,
                        ),
                    );
                }
                $credited = $this->amountFromCents($awardedCents - $deductionCents);
                [$transactionId, $balance] = $this->movePoints(
                    (int) $topup->user_id,
                    (string) $topup->account_role,
                    $credited,
                    (int) $actor->id,
                    $topup->reference,
                );
                DB::table('topup_requests')->where('id', $requestId)->update([
                    'status' => 'Completed',
                    'points_amount' => $credited,
                    'points_awarded' => $awarded,
                    'points_deducted' => $deduction,
                    'note' => $note ?? 'Top-up '.$topup->reference,
                    'point_transaction_id' => $transactionId,
                    'decided_by' => $actor->id,
                    'decided_at' => $now,
                    'proof_path' => null,
                ]);
                DB::table('notifications')->insert([
                    'user_id' => $topup->user_id,
                    'type' => 'points.topped_up',
                    'title' => 'Points added',
                    'message' => "{$credited} points added to your "
                        . ($topup->account_role === 'CLP' ? 'Rider' : 'Commuter')
                        . ' wallet.'
                        . ($deductionCents > 0 ? " {$deduction} points retained as the top-up fee." : '')
                        . " Reason: Top-up {$topup->reference}. New balance: {$balance}.",
                ]);
            }

            DB::table('admin_audit_logs')->insert([
                'actor_user_id' => $actor->id,
                'action' => $reject ? 'topup.rejected' : 'topup.completed',
                'entity_type' => 'topup_request',
                'entity_id' => $requestId,
                'details' => json_encode([
                    'reference' => $topup->reference,
                    'points_awarded' => $reject ? null : $awarded,
                    'points_deducted' => $reject ? null : $deduction,
                    'points_credited' => $reject ? null : $credited,
                ], JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR),
            ]);

            return ['proof_path' => $topup->proof_path];
        });

        $this->deleteProof($decided['proof_path']);

        return $this->success(['request' => $this->requestRow($requestId)]);
    }

    public function adminChannels(Request $request): JsonResponse
    {
        $this->actor($request, ['CEO']);

        return $this->success([
            'channels' => DB::table('topup_channels')->orderBy('id')->get(),
        ]);
    }

    public function saveChannel(Request $request): JsonResponse
    {
        $actor = $this->actor($request, ['CEO']);
        $name = $this->requiredString($request->input('name'), 'name', 80);
        $accountName = $this->requiredString($request->input('account_name'), 'account_name', 160);
        $accountNumber = $this->requiredString($request->input('account_number'), 'account_number', 64);
        $status = $request->input('status', 'Active');
        if (! in_array($status, ['Active', 'Inactive'], true)) {
            return $this->error('Invalid receive account status.');
        }

        $id = $request->input('id');
        if ($id === null || $id === '') {
            $id = DB::table('topup_channels')->insertGetId([
                'name' => $name,
                'account_name' => $accountName,
                'account_number' => $accountNumber,
                'status' => $status,
            ]);
        } else {
            $id = $this->positiveInteger($id, 'id');
            $updated = DB::table('topup_channels')->where('id', $id)->update([
                'name' => $name,
                'account_name' => $accountName,
                'account_number' => $accountNumber,
                'status' => $status,
            ]);
            if ($updated === 0 && ! DB::table('topup_channels')->where('id', $id)->exists()) {
                return $this->error('Receive account not found.', 404);
            }
        }

        DB::table('admin_audit_logs')->insert([
            'actor_user_id' => $actor->id,
            'action' => 'topup.channel_saved',
            'entity_type' => 'topup_channel',
            'entity_id' => $id,
            'details' => json_encode(['name' => $name], JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR),
        ]);

        return $this->success([
            'channels' => DB::table('topup_channels')->orderBy('id')->get(),
        ]);
    }

    private function actor(Request $request, array $roles = []): object
    {
        $actor = $request->attributes->get('topup.actor');
        if ($actor === null) {
            throw new HttpResponseException($this->error('Authentication required.', 401));
        }
        if ($roles !== [] && ! in_array($actor->role, $roles, true)) {
            throw new HttpResponseException($this->error('You are not authorized to perform this action.', 403));
        }

        return $actor;
    }

    private function requestRow(int $requestId): object
    {
        $row = DB::table('topup_requests as t')
            ->join('users as u', 'u.id', '=', 't.user_id')
            ->where('t.id', $requestId)
            ->first([
                't.id',
                't.reference',
                't.user_id',
                't.account_role',
                't.channel_id',
                't.channel_name',
                't.channel_account_number',
                't.amount',
                't.points_amount',
                't.points_awarded',
                't.points_deducted',
                't.proof_path',
                't.status',
                't.note',
                't.point_transaction_id',
                't.decided_by',
                't.created_at',
                't.decided_at',
                DB::raw($this->nicknameExpression()),
                'u.email',
            ]);
        if ($row === null) {
            throw new \RuntimeException('Top-up request disappeared before its receipt could be loaded.');
        }

        return $this->formatAmounts($row);
    }

    private function nicknameExpression(): string
    {
        return DB::connection()->getDriverName() === 'sqlite'
            ? "u.first_name || ' ' || u.last_name AS nickname"
            : "CONCAT(u.first_name, ' ', u.last_name) AS nickname";
    }

    private function formatAmounts(object $row): object
    {
        $row->amount = $this->formatAmount($row->amount);
        if (property_exists($row, 'points_amount') && $row->points_amount !== null) {
            $row->points_amount = $this->formatAmount($row->points_amount);
        }
        foreach (['points_awarded', 'points_deducted'] as $field) {
            if (property_exists($row, $field) && $row->{$field} !== null) {
                $row->{$field} = $this->formatAmount($row->{$field});
            }
        }
        if (property_exists($row, 'current_points_balance')) {
            $row->current_points_balance = number_format((float) $row->current_points_balance, 2, '.', '');
        }

        return $row;
    }

    private function formatAmount(mixed $value): string
    {
        $value = (string) $value;
        if (! preg_match('/^(\d+)(?:\.(\d+))?$/', $value, $matches)) {
            throw new \UnexpectedValueException('Stored top-up amount has an invalid decimal format.');
        }

        $whole = ltrim($matches[1], '0') ?: '0';
        $fraction = str_pad($matches[2] ?? '', 2, '0');

        return $whole.'.'.substr($fraction, 0, 2);
    }

    private function movePoints(
        int $userId,
        string $accountRole,
        string $amount,
        int $createdBy,
        string $reference,
    ): array
    {
        DB::table('point_balances')->insertOrIgnore([
            'user_id' => $userId,
            'account_role' => $accountRole,
            'balance' => '0.00',
        ]);
        DB::table('point_balances')
            ->where('user_id', $userId)
            ->where('account_role', $accountRole)
            ->lockForUpdate()
            ->first();
        DB::update(
            'UPDATE point_balances SET balance = balance + ?
             WHERE user_id = ? AND account_role = ?',
            [$amount, $userId, $accountRole],
        );
        $balance = (string) DB::table('point_balances')
            ->where('user_id', $userId)
            ->where('account_role', $accountRole)
            ->value('balance');
        $transactionId = DB::table('point_transactions')->insertGetId([
            'user_id' => $userId,
            'account_role' => $accountRole,
            'entry_type' => 'Credit',
            'kind' => 'Top-up',
            'amount' => $amount,
            'balance_after' => $balance,
            'created_by' => $createdBy,
            'note' => 'Top-up '.$reference,
        ]);

        return [$transactionId, $balance];
    }

    private function decodeProof(mixed $value): array|JsonResponse
    {
        if (! is_string($value) || trim($value) === '') {
            return $this->error('Attach a photo of the transaction as proof of payment.');
        }
        if (preg_match('#^data:image/(jpeg|png|webp);base64,#', $value, $matches)) {
            $value = substr($value, strlen($matches[0]));
        }
        $binary = base64_decode($value, true);
        if ($binary === false || $binary === '') {
            return $this->error('The proof of payment is not valid base64 image data.');
        }
        if (strlen($binary) > 2 * 1024 * 1024) {
            return $this->error('The proof of payment must be 2 MB or smaller.');
        }

        $image = @getimagesizefromstring($binary);
        $extensions = [IMAGETYPE_JPEG => 'jpg', IMAGETYPE_PNG => 'png', IMAGETYPE_WEBP => 'webp'];
        if ($image === false || ! isset($extensions[$image[2]])) {
            return $this->error('The proof of payment must be a JPEG, PNG, or WebP image.');
        }
        if ($image[0] < 16 || $image[1] < 16 || $image[0] > 4096 || $image[1] > 4096) {
            return $this->error('The proof of payment must be between 16x16 and 4096x4096 pixels.');
        }

        return ['binary' => $binary, 'extension' => $extensions[$image[2]]];
    }

    private function storeProof(string $binary, string $extension): string
    {
        $directory = public_path('api/uploads/topup-proofs');
        File::ensureDirectoryExists($directory, 0755, true);
        $filename = bin2hex(random_bytes(16)).'.'.$extension;
        if (file_put_contents($directory.DIRECTORY_SEPARATOR.$filename, $binary, LOCK_EX) === false) {
            throw new HttpResponseException($this->error('Could not save the proof of payment.', 500));
        }

        return 'uploads/topup-proofs/'.$filename;
    }

    private function deleteProof(?string $relativePath): void
    {
        if ($relativePath === null || ! str_starts_with($relativePath, 'uploads/topup-proofs/')) {
            return;
        }
        $directory = realpath(public_path('api/uploads/topup-proofs'));
        if ($directory === false) {
            return;
        }
        $file = realpath($directory.DIRECTORY_SEPARATOR.basename($relativePath));
        if ($file !== false && str_starts_with($file, $directory.DIRECTORY_SEPARATOR)) {
            File::delete($file);
        }
    }

    private function amount(mixed $value): string
    {
        if ((! is_string($value) && ! is_int($value) && ! is_float($value))
            || ! preg_match('/^\d{1,16}(?:\.\d{1,2})?$/', (string) $value)
            || ! preg_match('/[1-9]/', (string) $value)) {
            throw new HttpResponseException(
                $this->error('Amount must be a positive number with up to two decimal places.'),
            );
        }

        [$whole, $fraction] = array_pad(explode('.', (string) $value, 2), 2, '');

        return (ltrim($whole, '0') ?: '0').'.'.str_pad($fraction, 2, '0');
    }

    private function nonNegativeAmount(mixed $value): string
    {
        if ((! is_string($value) && ! is_int($value) && ! is_float($value))
            || ! preg_match('/^\d{1,16}(?:\.\d{1,2})?$/', (string) $value)) {
            throw new HttpResponseException(
                $this->error('Deduction must be a non-negative number with up to two decimal places.'),
            );
        }

        [$whole, $fraction] = array_pad(explode('.', (string) $value, 2), 2, '');

        return (ltrim($whole, '0') ?: '0').'.'.str_pad($fraction, 2, '0');
    }

    private function amountInCents(string $amount): int
    {
        [$whole, $fraction] = array_pad(explode('.', $amount, 2), 2, '');

        return ((int) $whole * 100) + (int) str_pad($fraction, 2, '0');
    }

    private function amountFromCents(int $cents): string
    {
        return intdiv($cents, 100).'.'.str_pad((string) ($cents % 100), 2, '0', STR_PAD_LEFT);
    }

    private function positiveInteger(mixed $value, string $key): int
    {
        if (filter_var($value, FILTER_VALIDATE_INT) === false || (int) $value < 1) {
            throw new HttpResponseException($this->error("A valid {$key} is required."));
        }

        return (int) $value;
    }

    private function requiredString(mixed $value, string $key, int $maxLength): string
    {
        if (! is_string($value) || trim($value) === '' || mb_strlen(trim($value)) > $maxLength) {
            throw new HttpResponseException($this->error("A valid {$key} is required."));
        }

        return trim($value);
    }

    private function success(array $data, int $status = 200): JsonResponse
    {
        return response()->json($data, $status)->header('Cache-Control', 'no-store');
    }

    private function error(string $message, int $status = 400): JsonResponse
    {
        return $this->success(['error' => $message], $status);
    }
}
