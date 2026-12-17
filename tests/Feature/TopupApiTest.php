<?php

namespace Tests\Feature;

use Carbon\CarbonImmutable;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class TopupApiTest extends TestCase
{
    private ?string $proofFile = null;

    protected function setUp(): void
    {
        parent::setUp();

        foreach ([
            'admin_audit_logs',
            'notifications',
            'point_transactions',
            'point_balances',
            'topup_requests',
            'topup_point_settings',
            'topup_channels',
            'rider_profiles',
            'commuter_profiles',
            'auth_sessions',
            'current_locations',
            'users',
            'roles',
        ] as $table) {
            Schema::dropIfExists($table);
        }

        Schema::create('roles', function (Blueprint $table): void {
            $table->increments('id');
            $table->string('name', 20)->unique();
        });
        Schema::create('users', function (Blueprint $table): void {
            $table->bigIncrements('id');
            $table->unsignedInteger('role_id');
            $table->string('email');
            $table->string('first_name');
            $table->string('last_name');
            $table->string('status')->default('Active');
        });
        Schema::create('auth_sessions', function (Blueprint $table): void {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('user_id');
            $table->string('active_role', 3)->nullable();
            $table->string('token_hash', 64)->unique();
            $table->dateTime('expires_at');
            $table->dateTime('revoked_at')->nullable();
        });
        Schema::create('current_locations', function (Blueprint $table): void {
            $table->unsignedBigInteger('user_id')->primary();
            $table->decimal('latitude', 10, 7);
            $table->decimal('longitude', 10, 7);
            $table->decimal('accuracy_meters', 8, 2)->nullable();
            $table->dateTime('recorded_at');
        });
        Schema::create('rider_profiles', function (Blueprint $table): void {
            $table->unsignedBigInteger('user_id')->primary();
            $table->dateTime('approved_at')->nullable();
        });
        Schema::create('commuter_profiles', function (Blueprint $table): void {
            $table->unsignedBigInteger('user_id')->primary();
        });
        Schema::create('topup_channels', function (Blueprint $table): void {
            $table->bigIncrements('id');
            $table->string('name', 80);
            $table->string('account_name', 160);
            $table->string('account_number', 64);
            $table->string('status')->default('Active');
            $table->timestamps();
        });
        Schema::create('topup_requests', function (Blueprint $table): void {
            $table->bigIncrements('id');
            $table->string('reference', 40)->unique();
            $table->unsignedBigInteger('user_id');
            $table->string('account_role', 3)->default('CLP');
            $table->unsignedBigInteger('channel_id')->nullable();
            $table->string('channel_name', 80);
            $table->string('channel_account_number', 64);
            $table->decimal('amount', 18, 2);
            $table->decimal('points_amount', 18, 2)->nullable();
            $table->decimal('points_awarded', 18, 2)->nullable();
            $table->decimal('points_deducted', 18, 2)->default(0);
            $table->string('proof_path')->nullable();
            $table->string('status')->default('Pending');
            $table->string('note')->nullable();
            $table->unsignedBigInteger('point_transaction_id')->nullable();
            $table->unsignedBigInteger('decided_by')->nullable();
            $table->timestamps();
            $table->dateTime('decided_at')->nullable();
        });
        Schema::create('point_balances', function (Blueprint $table): void {
            $table->unsignedBigInteger('user_id');
            $table->string('account_role', 3)->default('CLP');
            $table->decimal('balance', 18, 2)->default(0);
            $table->timestamps();
            $table->primary(['user_id', 'account_role']);
        });
        Schema::create('topup_point_settings', function (Blueprint $table): void {
            $table->unsignedTinyInteger('id')->primary();
            $table->decimal('deduction_points', 18, 2)->default(0);
            $table->unsignedBigInteger('updated_by')->nullable();
            $table->timestamps();
        });
        Schema::create('point_transactions', function (Blueprint $table): void {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('user_id');
            $table->string('account_role', 3)->default('CLP');
            $table->string('entry_type');
            $table->string('kind');
            $table->decimal('amount', 18, 2);
            $table->decimal('balance_after', 18, 2);
            $table->unsignedBigInteger('created_by')->nullable();
            $table->string('note')->nullable();
            $table->unsignedBigInteger('reverts_transaction_id')->nullable();
            $table->timestamps();
        });
        Schema::create('notifications', function (Blueprint $table): void {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('user_id');
            $table->string('type', 80);
            $table->string('title', 160);
            $table->string('message', 500);
            $table->dateTime('read_at')->nullable();
            $table->timestamps();
        });
        Schema::create('admin_audit_logs', function (Blueprint $table): void {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('actor_user_id');
            $table->string('action', 100);
            $table->string('entity_type', 80);
            $table->unsignedBigInteger('entity_id')->nullable();
            $table->json('details')->nullable();
            $table->timestamps();
        });

        DB::table('roles')->insert([
            ['id' => 1, 'name' => 'CEO'],
            ['id' => 2, 'name' => 'CLP'],
            ['id' => 3, 'name' => 'CLB'],
        ]);
        DB::table('users')->insert([
            ['id' => 1, 'role_id' => 1, 'email' => 'ceo@example.test', 'first_name' => 'Chief', 'last_name' => 'Officer', 'status' => 'Active'],
            ['id' => 2, 'role_id' => 2, 'email' => 'rider@example.test', 'first_name' => 'Test', 'last_name' => 'Rider', 'status' => 'Active'],
        ]);
        DB::table('rider_profiles')->insert([
            'user_id' => 2,
            'approved_at' => now('UTC'),
        ]);
        DB::table('topup_channels')->insert([
            'id' => 1,
            'name' => 'GCash',
            'account_name' => 'IBS Rides',
            'account_number' => '09123456789',
            'status' => 'Active',
        ]);
        DB::table('topup_point_settings')->insert([
            'id' => 1,
            'deduction_points' => '0.00',
        ]);
    }

    protected function tearDown(): void
    {
        if ($this->proofFile !== null) {
            File::delete($this->proofFile);
        }
        CarbonImmutable::setTestNow();

        parent::tearDown();
    }

    public function test_topup_endpoints_authenticate_existing_bearer_sessions(): void
    {
        $this->getJson('/api/topup/channels.php')
            ->assertUnauthorized()
            ->assertJson(['error' => 'Authentication required.']);

        $token = $this->authenticate(2, 'CLP');
        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/topup/channels.php')
            ->assertOk()
            ->assertJsonPath('channels.0.account_number', '09123456789');
    }

    public function test_ceo_created_receive_account_is_available_to_riders_and_commuters(): void
    {
        DB::table('users')->insert([
            'id' => 3,
            'role_id' => 3,
            'email' => 'commuter@example.test',
            'first_name' => 'Test',
            'last_name' => 'Commuter',
            'status' => 'Active',
        ]);
        DB::table('commuter_profiles')->insert(['user_id' => 3]);

        $ceoToken = $this->authenticate(1, 'CEO');
        $this->withHeader('Authorization', 'Bearer '.$ceoToken)
            ->postJson('/api/admin/topup/channel-save.php', [
                'name' => 'BDO',
                'account_name' => 'IBS Rides',
                'account_number' => '1234567890',
                'status' => 'Active',
            ])
            ->assertOk()
            ->assertJsonPath('channels.1.name', 'BDO');

        foreach ([[2, 'CLP'], [3, 'CLB']] as [$userId, $role]) {
            $token = $this->authenticate($userId, $role);
            $this->withHeader('Authorization', 'Bearer '.$token)
                ->getJson('/api/topup/channels.php')
                ->assertOk()
                ->assertJsonFragment([
                    'name' => 'BDO',
                    'account_name' => 'IBS Rides',
                    'account_number' => '1234567890',
                ]);
        }
    }

    public function test_ceo_approval_preserves_paid_amount_and_deducts_configured_topup_points(): void
    {
        DB::table('topup_point_settings')->where('id', 1)->update(['deduction_points' => '5.00']);
        $proofPath = 'uploads/topup-proofs/test-proof.png';
        $proofFile = public_path('api/'.$proofPath);
        $this->proofFile = $proofFile;
        File::ensureDirectoryExists(dirname($proofFile));
        File::put($proofFile, 'temporary proof');

        $submittedAt = '2026-11-09 01:00:00';
        $requestId = DB::table('topup_requests')->insertGetId([
            'reference' => 'CS20261109010000123456',
            'user_id' => 2,
            'channel_id' => 1,
            'channel_name' => 'GCash',
            'channel_account_number' => '09123456789',
            'amount' => '100.00',
            'proof_path' => $proofPath,
            'status' => 'Pending',
            'created_at' => $submittedAt,
            'updated_at' => $submittedAt,
        ]);

        $token = $this->authenticate(1, 'CEO');
        $this->withHeader('Authorization', 'Bearer '.$token)
            ->postJson('/api/admin/topup/decide.php', [
                'request_id' => $requestId,
                'decision' => 'complete',
                'amount' => '95.00',
            ])
            ->assertOk()
            ->assertJsonPath('request.amount', '100.00')
            ->assertJsonPath('request.points_awarded', '95.00')
            ->assertJsonPath('request.points_deducted', '5.00')
            ->assertJsonPath('request.points_amount', '90.00')
            ->assertJsonPath('request.status', 'Completed')
            ->assertJsonPath('request.proof_path', null);

        $this->assertDatabaseHas('point_balances', ['user_id' => 2, 'balance' => '90.00']);
        $originalTransactionId = (int) DB::table('point_transactions')
            ->where('user_id', 2)
            ->where('kind', 'Top-up')
            ->value('id');
        $this->assertDatabaseHas('point_transactions', [
            'id' => $originalTransactionId,
            'user_id' => 2,
            'entry_type' => 'Credit',
            'amount' => '90.00',
            'balance_after' => '90.00',
        ]);
        $this->assertDatabaseHas('notifications', ['user_id' => 2, 'type' => 'points.topped_up']);
        $this->assertDatabaseHas('admin_audit_logs', ['action' => 'topup.completed']);
        $this->assertFileDoesNotExist($proofFile);

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/admin/topup/requests.php')
            ->assertOk()
            ->assertJsonPath('requests.0.account_type', 'Rider')
            ->assertJsonPath('requests.0.has_current_location', 0)
            ->assertJsonMissingPath('requests.0.current_latitude')
            ->assertJsonMissingPath('requests.0.current_longitude')
            ->assertJsonPath('requests.0.location_recorded_at', null);

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/admin/topup/location.php?user_id=2')
            ->assertOk()
            ->assertJsonPath('label', null);

        DB::table('current_locations')->insert([
            'user_id' => 2,
            'latitude' => '14.5995120',
            'longitude' => '120.9842220',
            'accuracy_meters' => '12.50',
            'recorded_at' => '2026-11-09 12:00:00',
        ]);
        require_once app_path('Legacy/handlers.php');
        api_geo_store(
            api_geo_key('reverse', [round(14.599512, 4), round(120.984222, 4)]),
            ['label' => 'Fuente Osmeña, Cebu City, Cebu']
        );
        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/admin/topup/requests.php')
            ->assertOk()
            ->assertJsonPath('requests.0.amount', '100.00')
            ->assertJsonPath('requests.0.points_awarded', '95.00')
            ->assertJsonPath('requests.0.points_deducted', '5.00')
            ->assertJsonPath('requests.0.points_amount', '90.00')
            ->assertJsonPath('requests.0.point_transaction_id', $originalTransactionId)
            ->assertJsonPath('requests.0.points_reverted', 0)
            ->assertJsonPath('requests.0.account_type', 'Rider')
            ->assertJsonPath('requests.0.has_current_location', 1)
            ->assertJsonPath('requests.0.location_recorded_at', '2026-11-09 12:00:00')
            ->assertJsonPath('requests.0.current_points_balance', '90.00');

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/admin/topup/location.php?user_id=2')
            ->assertOk()
            ->assertJsonPath('label', 'Fuente Osmeña, Cebu City, Cebu');

        DB::table('users')->where('id', 2)->update(['role_id' => 3]);
        $commuterToken = $this->authenticate(2, 'CLB');
        $this->withHeader('Authorization', 'Bearer '.$commuterToken)
            ->getJson('/api/admin/topup/location.php?user_id=2')
            ->assertForbidden();

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/admin/topup/requests.php')
            ->assertOk()
            ->assertJsonPath('requests.0.account_type', 'Rider');

        DB::table('point_transactions')->insert([
            'user_id' => 2,
            'entry_type' => 'Debit',
            'kind' => 'Reversal',
            'amount' => '53.00',
            'balance_after' => '37.00',
            'created_by' => 1,
            'note' => 'Entered in error',
            'reverts_transaction_id' => $originalTransactionId,
            'created_at' => now(),
            'updated_at' => now(),
        ]);
        DB::table('point_balances')->where('user_id', 2)->update(['balance' => '37.00']);

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/admin/topup/requests.php')
            ->assertOk()
            ->assertJsonPath('requests.0.points_amount', '90.00')
            ->assertJsonPath('requests.0.points_reverted', 1)
            ->assertJsonPath('requests.0.current_points_balance', '37.00');
    }

    public function test_ceo_can_configure_topup_deduction_and_read_monthly_activity(): void
    {
        $riderToken = $this->authenticate(2, 'CLP');
        $this->withHeader('Authorization', 'Bearer '.$riderToken)
            ->getJson('/api/admin/earnings.php')
            ->assertForbidden();

        $ceoToken = $this->authenticate(1, 'CEO');
        $this->withHeader('Authorization', 'Bearer '.$ceoToken)
            ->postJson('/api/admin/earnings/topup-settings.php', [
                'deduction_points' => '2.50',
            ])
            ->assertOk()
            ->assertJsonPath('settings.deduction_points', '2.50')
            ->assertJsonPath('ledger.topup_payments_php', '0.00')
            ->assertJsonPath('ledger.ride_commission_points', '0.00');

        $this->assertDatabaseHas('admin_audit_logs', [
            'action' => 'topup.deduction_updated',
            'actor_user_id' => 1,
        ]);

        DB::table('topup_requests')->insert([
            'reference' => 'CS20261109010000123456',
            'user_id' => 2,
            'channel_id' => 1,
            'channel_name' => 'GCash',
            'channel_account_number' => '09123456789',
            'amount' => '100.00',
            'points_amount' => '17.50',
            'points_awarded' => '20.00',
            'points_deducted' => '2.50',
            'status' => 'Completed',
            'decided_at' => '2026-11-09 12:00:00',
        ]);
        DB::table('point_transactions')->insert([
            'user_id' => 2,
            'entry_type' => 'Debit',
            'kind' => 'Ride commission',
            'amount' => '3.00',
            'balance_after' => '17.50',
            'created_at' => '2026-11-09 12:00:00',
            'updated_at' => '2026-11-09 12:00:00',
        ]);

        $this->withHeader('Authorization', 'Bearer '.$ceoToken)
            ->getJson('/api/admin/earnings.php?month=2026-11')
            ->assertOk()
            ->assertJsonPath('ledger.topup_payments_php', '100.00')
            ->assertJsonPath('ledger.ride_commission_points', '3.00')
            ->assertJsonPath('ledger.days.8.topup_payments_php', '100.00')
            ->assertJsonPath('ledger.days.8.ride_commission_points', '3.00');
    }

    public function test_ceo_earnings_ledger_shows_only_daily_topups_and_commissions(): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-12-01 10:00:00', 'Asia/Manila'));
        DB::table('topup_requests')->insert([
            [
                'reference' => 'CS20261031010000123456',
                'user_id' => 2,
                'channel_id' => 1,
                'channel_name' => 'GCash',
                'channel_account_number' => '09123456789',
                'amount' => '50.00',
                'points_amount' => '49.00',
                'points_awarded' => '50.00',
                'points_deducted' => '1.00',
                'status' => 'Completed',
                'decided_at' => '2026-10-31 12:00:00',
            ],
            [
                'reference' => 'CS20261103010000123456',
                'user_id' => 2,
                'channel_id' => 1,
                'channel_name' => 'GCash',
                'channel_account_number' => '09123456789',
                'amount' => '100.00',
                'points_amount' => '97.50',
                'points_awarded' => '100.00',
                'points_deducted' => '2.50',
                'status' => 'Completed',
                'decided_at' => '2026-11-03 12:00:00',
            ],
            [
                'reference' => 'CS20261105010000123456',
                'user_id' => 2,
                'channel_id' => 1,
                'channel_name' => 'GCash',
                'channel_account_number' => '09123456789',
                'amount' => '50.00',
                'points_amount' => '49.00',
                'points_awarded' => '50.00',
                'points_deducted' => '1.00',
                'status' => 'Completed',
                'decided_at' => '2026-11-05 12:00:00',
            ],
        ]);
        $revertedTopupTransactionId = DB::table('point_transactions')->insertGetId([
            'user_id' => 2,
            'entry_type' => 'Credit',
            'kind' => 'Top-up',
            'amount' => '97.50',
            'balance_after' => '97.50',
            'created_at' => '2026-11-03 12:00:00',
            'updated_at' => '2026-11-03 12:00:00',
        ]);
        DB::table('topup_requests')
            ->where('reference', 'CS20261103010000123456')
            ->update(['point_transaction_id' => $revertedTopupTransactionId]);
        $activeTopupTransactionId = DB::table('point_transactions')->insertGetId([
            'user_id' => 2,
            'entry_type' => 'Credit',
            'kind' => 'Top-up',
            'amount' => '49.00',
            'balance_after' => '49.00',
            'created_at' => '2026-11-05 12:00:00',
            'updated_at' => '2026-11-05 12:00:00',
        ]);
        DB::table('topup_requests')
            ->where('reference', 'CS20261105010000123456')
            ->update(['point_transaction_id' => $activeTopupTransactionId]);
        DB::table('point_transactions')->insert([
            [
                'user_id' => 2,
                'entry_type' => 'Debit',
                'kind' => 'Ride commission',
                'amount' => '10.00',
                'balance_after' => '0.00',
                'created_at' => '2026-10-31 12:00:00',
                'updated_at' => '2026-10-31 12:00:00',
            ],
            [
                'user_id' => 2,
                'entry_type' => 'Debit',
                'kind' => 'Ride commission',
                'amount' => '3.25',
                'balance_after' => '0.00',
                'created_at' => '2026-11-03 14:00:00',
                'updated_at' => '2026-11-03 14:00:00',
            ],
            [
                'user_id' => 2,
                'entry_type' => 'Debit',
                'kind' => 'Ride commission',
                'amount' => '5.00',
                'balance_after' => '0.00',
                'created_at' => '2026-11-05 14:00:00',
                'updated_at' => '2026-11-05 14:00:00',
            ],
        ]);
        $revertedCommissionId = DB::table('point_transactions')
            ->where('kind', 'Ride commission')
            ->where('amount', '5.00')
            ->value('id');
        DB::table('point_transactions')->insert([
            'user_id' => 2,
            'entry_type' => 'Credit',
            'kind' => 'Reversal',
            'amount' => '5.00',
            'balance_after' => '0.00',
            'created_by' => 1,
            'note' => 'Commission reversed',
            'reverts_transaction_id' => $revertedCommissionId,
            'created_at' => '2026-11-06 14:00:00',
            'updated_at' => '2026-11-06 14:00:00',
        ]);
        DB::table('point_transactions')->insert([
            'user_id' => 2,
            'entry_type' => 'Debit',
            'kind' => 'Reversal',
            'amount' => '97.50',
            'balance_after' => '0.00',
            'created_by' => 1,
            'note' => 'Top-up reversed',
            'reverts_transaction_id' => $revertedTopupTransactionId,
            'created_at' => '2026-11-06 15:00:00',
            'updated_at' => '2026-11-06 15:00:00',
        ]);
        $token = $this->authenticate(1, 'CEO');

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/admin/earnings.php?month=2026-11')
            ->assertOk()
            ->assertJsonPath('ledger.month', '2026-11')
            ->assertJsonPath('ledger.topup_payments_php', '50.00')
            ->assertJsonPath('ledger.ride_commission_points', '3.25')
            ->assertJsonPath('ledger.days.2.date', '2026-11-03')
            ->assertJsonPath('ledger.days.2.topup_payments_php', '0.00')
            ->assertJsonPath('ledger.days.2.ride_commission_points', '3.25')
            ->assertJsonPath('ledger.days.4.topup_payments_php', '50.00')
            ->assertJsonPath('ledger.days.4.ride_commission_points', '0.00')
            ->assertJsonMissingPath('ledger.opening_balance_points')
            ->assertJsonMissingPath('ledger.topup_fee_points')
            ->assertJsonMissingPath('ledger.closing_balance_points')
            ->assertJsonMissingPath('ledger.days.2.topup_fee_points')
            ->assertJsonMissingPath('ledger.days.2.total_earnings_points')
            ->assertJsonMissingPath('ledger.days.2.balance_points')
            ->assertJsonCount(30, 'ledger.days');

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/admin/earnings.php?month=2026-13')
            ->assertUnprocessable()
            ->assertJsonPath('error', 'Month must use the YYYY-MM format.');
    }

    public function test_current_earnings_month_stops_at_today_and_future_months_are_unavailable(): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-11-09 16:00:00', 'Asia/Manila'));
        DB::table('topup_requests')->insert([
            [
                'reference' => 'CS20261109010000123456',
                'user_id' => 2,
                'channel_id' => 1,
                'channel_name' => 'GCash',
                'channel_account_number' => '09123456789',
                'amount' => '20.00',
                'status' => 'Completed',
                'decided_at' => '2026-11-09 15:00:00',
            ],
            [
                'reference' => 'CS20261110010000123456',
                'user_id' => 2,
                'channel_id' => 1,
                'channel_name' => 'GCash',
                'channel_account_number' => '09123456789',
                'amount' => '90.00',
                'status' => 'Completed',
                'decided_at' => '2026-11-10 01:00:00',
            ],
        ]);
        DB::table('point_transactions')->insert([
            [
                'user_id' => 2,
                'entry_type' => 'Debit',
                'kind' => 'Ride commission',
                'amount' => '2.00',
                'balance_after' => '0.00',
                'created_at' => '2026-11-09 15:15:00',
                'updated_at' => '2026-11-09 15:15:00',
            ],
            [
                'user_id' => 2,
                'entry_type' => 'Debit',
                'kind' => 'Ride commission',
                'amount' => '9.00',
                'balance_after' => '0.00',
                'created_at' => '2026-11-10 01:15:00',
                'updated_at' => '2026-11-10 01:15:00',
            ],
        ]);
        $token = $this->authenticate(1, 'CEO');

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/admin/earnings.php')
            ->assertOk()
            ->assertJsonPath('ledger.month', '2026-11')
            ->assertJsonPath('ledger.current_month', '2026-11')
            ->assertJsonPath('ledger.current_date', '2026-11-09')
            ->assertJsonPath('ledger.topup_payments_php', '20.00')
            ->assertJsonPath('ledger.ride_commission_points', '2.00')
            ->assertJsonCount(9, 'ledger.days')
            ->assertJsonPath('ledger.days.8.date', '2026-11-09');

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/admin/earnings.php?month=2026-12')
            ->assertUnprocessable()
            ->assertJsonPath('error', 'Future months are not available in the earnings calendar.');
    }

    public function test_topup_is_not_completed_when_fixed_deduction_consumes_the_award(): void
    {
        DB::table('topup_point_settings')->where('id', 1)->update(['deduction_points' => '10.00']);
        $requestId = DB::table('topup_requests')->insertGetId([
            'reference' => 'CS20261109010000123456',
            'user_id' => 2,
            'channel_id' => 1,
            'channel_name' => 'GCash',
            'channel_account_number' => '09123456789',
            'amount' => '100.00',
            'proof_path' => null,
            'status' => 'Pending',
        ]);
        $ceoToken = $this->authenticate(1, 'CEO');

        $this->withHeader('Authorization', 'Bearer '.$ceoToken)
            ->postJson('/api/admin/topup/decide.php', [
                'request_id' => $requestId,
                'decision' => 'complete',
                'amount' => '10.00',
            ])
            ->assertUnprocessable()
            ->assertJsonPath('error', 'Points to send must be greater than the 10.00 point top-up deduction.');

        $this->assertDatabaseHas('topup_requests', [
            'id' => $requestId,
            'status' => 'Pending',
        ]);
        $this->assertDatabaseMissing('point_balances', ['user_id' => 2]);
    }

    public function test_rider_can_submit_a_topup_with_a_proof_for_ceo_review(): void
    {
        $token = $this->authenticate(2, 'CLP');
        $this->withHeader('Authorization', 'Bearer '.$token)
            ->postJson('/api/topup/request.php', [
                'channel_id' => 1,
                'amount' => '125.50',
                'photo_base64' => $this->proofImage(),
            ])
            ->assertCreated()
            ->assertJsonPath('request.amount', '125.50')
            ->assertJsonPath('request.status', 'Pending')
            ->assertJsonPath('request.channel_account_number', '09123456789')
            ->assertJsonPath('request.nickname', 'Test Rider');

        $request = DB::table('topup_requests')->first();
        $this->assertNotNull($request);
        $this->assertStringStartsWith('uploads/topup-proofs/', $request->proof_path);
        $this->proofFile = public_path('api/'.$request->proof_path);
        $this->assertFileExists($this->proofFile);

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/topup/mine.php')
            ->assertOk()
            ->assertJsonPath('requests.0.amount', '125.50')
            ->assertJsonPath('requests.0.status', 'Pending');
    }

    public function test_dual_role_topup_credits_only_the_active_role_wallet(): void
    {
        DB::table('commuter_profiles')->insert(['user_id' => 2]);
        DB::table('topup_requests')->insert([
            'reference' => 'CS20261109010000123456',
            'user_id' => 2,
            'account_role' => 'CLP',
            'channel_id' => 1,
            'channel_name' => 'GCash',
            'channel_account_number' => '09123456789',
            'amount' => '15.00',
            'status' => 'Pending',
        ]);
        DB::table('point_balances')->insert([
            'user_id' => 2,
            'account_role' => 'CLP',
            'balance' => '40.00',
        ]);
        $commuterToken = $this->authenticate(2, 'CLB');
        $this->withHeader('Authorization', 'Bearer '.$commuterToken)
            ->postJson('/api/topup/request.php', [
                'channel_id' => 1,
                'amount' => '25.00',
                'photo_base64' => $this->proofImage(),
            ])
            ->assertCreated()
            ->assertJsonPath('request.account_role', 'CLB');

        $this->withHeader('Authorization', 'Bearer '.$commuterToken)
            ->getJson('/api/topup/mine.php')
            ->assertOk()
            ->assertJsonCount(1, 'requests')
            ->assertJsonPath('requests.0.account_role', 'CLB');

        $request = DB::table('topup_requests')->orderByDesc('id')->first();
        $this->assertSame('CLB', $request->account_role);
        $ceoToken = $this->authenticate(1, 'CEO');
        $this->withHeader('Authorization', 'Bearer '.$ceoToken)
            ->postJson('/api/admin/topup/decide.php', [
                'request_id' => $request->id,
                'decision' => 'complete',
                'amount' => '25.00',
            ])
            ->assertOk()
            ->assertJsonPath('request.points_amount', '25.00');

        $this->assertDatabaseHas('point_balances', [
            'user_id' => 2,
            'account_role' => 'CLB',
            'balance' => '25.00',
        ]);
        $this->assertDatabaseHas('point_balances', [
            'user_id' => 2,
            'account_role' => 'CLP',
            'balance' => '40.00',
        ]);
        $this->assertDatabaseHas('point_transactions', [
            'user_id' => 2,
            'account_role' => 'CLB',
            'kind' => 'Top-up',
        ]);
    }

    private function authenticate(int $userId, string $role): string
    {
        $token = hash('sha384', $userId.':'.$role);
        DB::table('auth_sessions')->insert([
            'user_id' => $userId,
            'active_role' => $role,
            'token_hash' => hash('sha256', $token),
            'expires_at' => now('UTC')->addHour(),
        ]);

        return $token;
    }

    private function proofImage(): string
    {
        $chunk = static fn (string $type, string $data): string => pack('N', strlen($data))
            .$type.$data.pack('N', crc32($type.$data));
        $imageData = '';
        for ($row = 0; $row < 16; $row++) {
            $imageData .= "\0".str_repeat("\xff", 16 * 4);
        }

        $png = "\x89PNG\r\n\x1a\n"
            .$chunk('IHDR', pack('NNCCCCC', 16, 16, 8, 6, 0, 0, 0))
            .$chunk('IDAT', gzcompress($imageData))
            .$chunk('IEND', '');

        return base64_encode($png);
    }
}
