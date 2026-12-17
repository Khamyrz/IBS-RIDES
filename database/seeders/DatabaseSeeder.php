<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's baseline reference data idempotently.
     */
    public function run(): void
    {
        if (! in_array(DB::getDriverName(), ['mysql', 'mariadb'], true)) {
            return;
        }

        DB::unprepared(
            "INSERT IGNORE INTO admin_registration_state (id) VALUES (1)"
        );

        DB::unprepared(
            "INSERT IGNORE INTO vehicle_types (name, sort_order)
             VALUES ('Motorcycle', 10), ('Car/Taxi', 20)"
        );

        DB::unprepared(
            "INSERT IGNORE INTO dashboard_customization_settings (role, accent_hex, appearance)
             VALUES ('CLP', 'FF1D63D8', 'auto'), ('CLB', 'FF1D63D8', 'auto')"
        );

        DB::unprepared(
            "INSERT IGNORE INTO ride_commission_settings (vehicle_type, amount, currency)
             VALUES ('Motorcycle', 0.00, 'PHP'), ('Car/Taxi', 0.00, 'PHP')"
        );

        DB::unprepared(
            "INSERT IGNORE INTO topup_point_settings (id, deduction_points)
             VALUES (1, 0.00)"
        );

        DB::unprepared(
            "INSERT IGNORE INTO roles (name) VALUES
               ('CEO'), ('AXMA'), ('AEX'), ('NAV'), ('CLP'), ('CLB'), ('BCS'), ('BNK')"
        );

        DB::unprepared(
            "INSERT IGNORE INTO permissions (name) VALUES
               ('accounts.create'), ('accounts.list'), ('accounts.status'),
               ('rides.manage'), ('rides.request'), ('rides.accept'), ('rides.track'),
               ('locations.update'), ('locations.nearby_riders'), ('locations.nearby_requests'),
               ('finance.manage'), ('finance.approve'), ('finance.report'),
               ('banking.manage'), ('banking.reconcile'), ('debts.manage')"
        );

        DB::unprepared(
            "INSERT IGNORE INTO role_permissions (role_id, permission_id)
             SELECT r.id, p.id
             FROM roles r
             JOIN permissions p ON
               (r.name = 'CEO' AND p.name IN ('accounts.create', 'accounts.list', 'accounts.status', 'rides.manage', 'finance.manage', 'finance.approve', 'finance.report', 'banking.manage', 'banking.reconcile', 'debts.manage'))
               OR (r.name = 'AXMA' AND p.name IN ('accounts.create', 'accounts.list', 'accounts.status', 'rides.manage', 'finance.report'))
               OR (r.name = 'AEX' AND p.name IN ('accounts.create', 'accounts.list', 'accounts.status', 'rides.manage', 'finance.report'))
               OR (r.name = 'NAV' AND p.name IN ('accounts.create', 'accounts.list', 'accounts.status', 'rides.manage', 'finance.report'))
               OR (r.name = 'CLP' AND p.name IN ('rides.accept', 'locations.update', 'locations.nearby_requests', 'rides.track'))
               OR (r.name = 'CLB' AND p.name IN ('rides.request', 'locations.nearby_riders', 'rides.track'))
               OR (r.name = 'BCS' AND p.name IN ('finance.manage', 'finance.approve', 'finance.report'))
               OR (r.name = 'BNK' AND p.name IN ('banking.manage', 'banking.reconcile', 'debts.manage', 'finance.report'))"
        );
    }
}
