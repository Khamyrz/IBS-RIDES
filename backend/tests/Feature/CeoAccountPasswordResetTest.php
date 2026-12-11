<?php

namespace Tests\Feature;

use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class CeoAccountPasswordResetTest extends TestCase
{
    protected function setUp(): void
    {
        parent::setUp();

        foreach (['admin_audit_logs', 'auth_sessions', 'users', 'roles'] as $table) {
            Schema::dropIfExists($table);
        }

        Schema::create('roles', function (Blueprint $table): void {
            $table->increments('id');
            $table->string('name', 20)->unique();
        });
        Schema::create('users', function (Blueprint $table): void {
            $table->bigIncrements('id');
            $table->unsignedInteger('role_id');
            $table->string('email', 190);
            $table->string('first_name', 80);
            $table->string('last_name', 80);
            $table->string('status', 20)->default('Active');
            $table->string('password_hash');
        });
        Schema::create('auth_sessions', function (Blueprint $table): void {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('user_id');
            $table->string('token_hash', 64)->unique();
            $table->dateTime('expires_at');
            $table->dateTime('revoked_at')->nullable();
        });
        Schema::create('admin_audit_logs', function (Blueprint $table): void {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('actor_user_id');
            $table->string('action', 100);
            $table->string('entity_type', 80);
            $table->unsignedBigInteger('entity_id')->nullable();
            $table->json('details')->nullable();
            $table->dateTime('created_at');
        });

        DB::table('roles')->insert([
            ['id' => 1, 'name' => 'CEO'],
            ['id' => 2, 'name' => 'CLP'],
            ['id' => 3, 'name' => 'NAV'],
        ]);
        DB::table('users')->insert([
            ['id' => 1, 'role_id' => 1, 'email' => 'ceo@example.test', 'first_name' => 'Casey', 'last_name' => 'CEO', 'status' => 'Active', 'password_hash' => password_hash('Old-ceo-password', PASSWORD_DEFAULT)],
            ['id' => 2, 'role_id' => 2, 'email' => 'rider@example.test', 'first_name' => 'Riley', 'last_name' => 'Rider', 'status' => 'Active', 'password_hash' => password_hash('Old-rider-password', PASSWORD_DEFAULT)],
            ['id' => 3, 'role_id' => 3, 'email' => 'nav@example.test', 'first_name' => 'Nico', 'last_name' => 'Nav', 'status' => 'Active', 'password_hash' => password_hash('Old-nav-password', PASSWORD_DEFAULT)],
        ]);
    }

    public function test_ceo_password_reset_hashes_the_new_password_audits_and_revokes_target_sessions(): void
    {
        $originalHash = (string) DB::table('users')->where('id', 2)->value('password_hash');
        DB::table('auth_sessions')->insert([
            ['user_id' => 2, 'token_hash' => hash('sha256', 'rider-session-one'), 'expires_at' => now()->addHour(), 'revoked_at' => null],
            ['user_id' => 2, 'token_hash' => hash('sha256', 'rider-session-two'), 'expires_at' => now()->addHour(), 'revoked_at' => null],
            ['user_id' => 2, 'token_hash' => hash('sha256', 'rider-session-old'), 'expires_at' => now()->addHour(), 'revoked_at' => '2026-01-01 00:00:00'],
        ]);
        $token = $this->authenticate(1);
        $newPassword = 'New-rider-password-2026';

        $response = $this->withHeader('Authorization', 'Bearer '.$token)
            ->postJson('/api/admin/accounts/password-reset.php', [
                'user_id' => 2,
                'password' => $newPassword,
            ]);

        $response->assertOk()
            ->assertExactJson(['message' => 'Password updated and active sessions revoked.'])
            ->assertDontSee($newPassword)
            ->assertDontSee($originalHash);
        $newHash = (string) DB::table('users')->where('id', 2)->value('password_hash');
        $this->assertNotSame($originalHash, $newHash);
        $this->assertTrue(password_verify($newPassword, $newHash));
        $this->assertSame(0, DB::table('auth_sessions')->where('user_id', 2)->whereNull('revoked_at')->count());
        $this->assertSame(3, DB::table('auth_sessions')->where('user_id', 2)->whereNotNull('revoked_at')->count());
        $this->assertDatabaseHas('admin_audit_logs', [
            'actor_user_id' => 1,
            'action' => 'account.password_reset',
            'entity_type' => 'user',
            'entity_id' => 2,
        ]);
        $audit = DB::table('admin_audit_logs')->first();
        $this->assertSame(['sessions_revoked' => 2], json_decode($audit->details, true));
        $this->assertStringNotContainsString($newPassword, $audit->details);
        $this->assertStringNotContainsString($newHash, $audit->details);
    }

    public function test_non_ceo_and_ceo_targets_cannot_be_reset(): void
    {
        $oldRiderHash = (string) DB::table('users')->where('id', 2)->value('password_hash');
        $navToken = $this->authenticate(3);

        $this->withHeader('Authorization', 'Bearer '.$navToken)
            ->postJson('/api/admin/accounts/password-reset.php', [
                'user_id' => 2,
                'password' => 'Replacement-password-2026',
            ])
            ->assertForbidden();

        $ceoToken = $this->authenticate(1);
        $this->withHeader('Authorization', 'Bearer '.$ceoToken)
            ->postJson('/api/admin/accounts/password-reset.php', [
                'user_id' => 1,
                'password' => 'Replacement-password-2026',
            ])
            ->assertForbidden();
        $this->assertSame($oldRiderHash, DB::table('users')->where('id', 2)->value('password_hash'));
        $this->assertDatabaseCount('admin_audit_logs', 0);
    }

    public function test_password_reset_rejects_invalid_passwords_before_writing(): void
    {
        $token = $this->authenticate(1);
        $originalHash = (string) DB::table('users')->where('id', 2)->value('password_hash');

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->postJson('/api/admin/accounts/password-reset.php', [
                'user_id' => 2,
                'password' => 'short',
            ])
            ->assertUnprocessable();

        $this->assertSame($originalHash, DB::table('users')->where('id', 2)->value('password_hash'));
        $this->assertDatabaseCount('admin_audit_logs', 0);
    }

    public function test_password_reset_validates_unicode_password_length_in_characters(): void
    {
        $token = $this->authenticate(1);
        $password = str_repeat('é', 110);

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->postJson('/api/admin/accounts/password-reset.php', [
                'user_id' => 2,
                'password' => $password,
            ])
            ->assertOk();

        $hash = (string) DB::table('users')->where('id', 2)->value('password_hash');
        $this->assertTrue(password_verify($password, $hash));
    }

    private function authenticate(int $userId): string
    {
        $token = bin2hex(random_bytes(32));
        DB::table('auth_sessions')->insert([
            'user_id' => $userId,
            'token_hash' => hash('sha256', $token),
            'expires_at' => now()->addHour(),
        ]);

        return $token;
    }
}
