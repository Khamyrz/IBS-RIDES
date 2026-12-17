<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use RuntimeException;
use Throwable;

class CreateCeo extends Command
{
    protected $signature = 'ibs:create-ceo';

    protected $description = 'Create the initial IBS-RIDES CEO account';

    public function handle(): int
    {
        require_once app_path('Legacy/database.php');

        $email = strtolower((string) (ibs_env('IBS_ADMIN_EMAIL') ?? ''));
        $password = (string) (ibs_env('IBS_ADMIN_PASSWORD') ?? '');
        $firstName = trim((string) (ibs_env('IBS_ADMIN_FIRST_NAME', 'Platform') ?? 'Platform'));
        $lastName = trim((string) (ibs_env('IBS_ADMIN_LAST_NAME', 'Administrator') ?? 'Administrator'));
        if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($password) < 12 || strlen($password) > 200) {
            $this->error('Set IBS_ADMIN_EMAIL and a 12-200 character IBS_ADMIN_PASSWORD before running this command.');

            return self::FAILURE;
        }

        $db = database();
        $db->beginTransaction();
        try {
            $state = $db->query(
                'SELECT admin_user_id FROM admin_registration_state WHERE id = 1 FOR UPDATE'
            )->fetch();
            if (!$state) {
                throw new RuntimeException('Admin registration state is missing. Import database/sql/schema.sql or apply SQL migration 004.');
            }

            $query = $db->prepare("SELECT id FROM roles WHERE name = 'CEO'");
            $query->execute();
            $roleId = $query->fetchColumn();
            if (!$roleId) {
                throw new RuntimeException('Database roles are not initialized. Import database/sql/schema.sql first.');
            }

            $existingCeo = $db->prepare('SELECT id FROM users WHERE role_id = ? ORDER BY id LIMIT 1');
            $existingCeo->execute([(int) $roleId]);
            $existingCeoId = $existingCeo->fetchColumn();
            if ($state['admin_user_id'] || $existingCeoId) {
                if (!$state['admin_user_id'] && $existingCeoId) {
                    $repair = $db->prepare(
                        'UPDATE admin_registration_state SET admin_user_id = ?, registered_at = UTC_TIMESTAMP()
                         WHERE id = 1'
                    );
                    $repair->execute([(int) $existingCeoId]);
                    $db->commit();
                }
                throw new RuntimeException('A CEO account already exists; refusing to create another bootstrap account.');
            }

            $loginPin = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);
            $debitPin = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);
            $insert = $db->prepare(
                "INSERT INTO users (role_id, email, password_hash, login_pin_hash, debit_pin_hash,
                 login_pin, debit_pin, first_name, last_name, status, email_verified_at)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'Active', UTC_TIMESTAMP())"
            );
            $insert->execute([
                (int) $roleId,
                $email,
                password_hash($password, PASSWORD_DEFAULT),
                password_hash($loginPin, PASSWORD_DEFAULT),
                password_hash($debitPin, PASSWORD_DEFAULT),
                $loginPin,
                $debitPin,
                $firstName,
                $lastName,
            ]);
            $update = $db->prepare(
                'UPDATE admin_registration_state SET admin_user_id = ?, registered_at = UTC_TIMESTAMP() WHERE id = 1'
            );
            $update->execute([(int) $db->lastInsertId()]);
            $db->commit();
        } catch (Throwable $exception) {
            if ($db->inTransaction()) {
                $db->rollBack();
            }
            $this->error($exception->getMessage());

            return self::FAILURE;
        }

        $this->info('Created the initial IBS-RIDES CEO account.');

        return self::SUCCESS;
    }
}
