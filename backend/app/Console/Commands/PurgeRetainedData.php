<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;

class PurgeRetainedData extends Command
{
    protected $signature = 'ibs:purge-retained-data';

    protected $description = 'Remove stale location history and authentication records';

    public function handle(): int
    {
        require_once app_path('Legacy/database.php');

        $locationRetentionDays = filter_var(
            ibs_env('IBS_LOCATION_RETENTION_DAYS', '30'),
            FILTER_VALIDATE_INT
        );
        $securityRetentionDays = filter_var(
            ibs_env('IBS_SECURITY_LOG_RETENTION_DAYS', '90'),
            FILTER_VALIDATE_INT
        );
        if ($locationRetentionDays === false || $locationRetentionDays < 1 || $locationRetentionDays > 3650
            || $securityRetentionDays === false || $securityRetentionDays < 1 || $securityRetentionDays > 3650) {
            $this->error('Retention values must be between 1 and 3650 days.');

            return self::FAILURE;
        }

        $db = database();
        $db->beginTransaction();
        $db->exec(
            "DELETE FROM location_history WHERE recorded_at < UTC_TIMESTAMP() - INTERVAL {$locationRetentionDays} DAY"
        );
        $db->exec(
            "DELETE FROM auth_login_attempts WHERE attempted_at < UTC_TIMESTAMP() - INTERVAL {$securityRetentionDays} DAY"
        );
        $db->exec(
            "DELETE FROM auth_sessions
             WHERE (revoked_at IS NOT NULL AND revoked_at < UTC_TIMESTAMP() - INTERVAL {$securityRetentionDays} DAY)
                OR expires_at < UTC_TIMESTAMP() - INTERVAL {$securityRetentionDays} DAY"
        );
        $db->commit();

        $this->info('Removed stale location and authentication records.');

        return self::SUCCESS;
    }
}
