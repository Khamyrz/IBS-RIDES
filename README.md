# IBS-RIDES Laravel backend

The administration portals and REST API now run on Laravel. Flutter Rider and
Commuter apps keep the same JSON endpoints and `.php` paths as before.

- Admin Blade portals: `/admin/`
- REST API: `/backend/api/`
- Existing MySQL database: `ibs-rides`

Run `php artisan migrate` to initialize the IBS-RIDES schema and baseline roles,
permissions, and settings against the database configured in `.env`. The Laravel
migration in `database/migrations/2026_01_01_000000_create_ibs_rides_schema.php`
applies `database/sql/schema.sql` directly to the active connection (without
hardcoding a database name) so both `php artisan migrate` (on fresh or existing
databases) and `php artisan migrate:fresh` (to wipe and recreate a local
database) work cleanly.

## Local setup

1. Start Apache and MySQL from the XAMPP Control Panel.
2. Import `database/sql/schema.sql` into MySQL if the database is empty.
   For an existing `ibs-rides` database, apply any missing files under
   `database/sql/migrations/`, including
   `018_ceo_earnings_and_topup_deduction.sql`. The top-up points deduction
   starts at zero; only the CEO can set the fixed points fee per approved
   Rider/Commuter top-up on the CEO dashboard. The CEO dashboard opens to that
   setting and a monthly ledger showing daily top-up payments in PHP and ride
   commissions in points. The calendar limits the current month to today,
   hides future months, and allows scrolling through past months.
   Apply `020_commuter_saved_places.sql` to persist Commuter saved locations
   across sessions, and `021_open_ride_fare.sql` to store the open fare entered
   by the Commuter after a completed ride. Apply
   `022_partner_conversations.sql` to migrate ride chat history into direct
   Rider/Commuter conversations and enable negotiation before a trip. Apply
   `023_remove_activation_tokens.sql` to remove the retired activation-token
   table (back up the database before applying it). If the admin page says it
   could not check the initial administrator registration status, verify the
   `DB_DATABASE`, `DB_USERNAME`, and `DB_PASSWORD` values in `backend/.env`.
   Registration availability is checked against the CEO role directly and no
   longer depends on `004_admin_registration_state.sql`. Apply
   `034_admin_usernames.sql` to existing databases before registering the
   initial administrator with a username. Apply
   `024_rider_registration_details.sql` before creating Riders with the
   required personal, contact, vehicle, and license details.
   Apply `026_commuter_rider_registration.sql` before serving Commuter-to-Rider
   applications or account switching, then apply
   `027_role_scoped_wallets.sql` so the same user's Commuter and Rider
   balances remain separate, then `028_rider_application_contact_fields.sql`
   to store address and mobile edits with the Rider application only, then
   `029_rider_application_age.sql` to store the application-only age field,
   then `030_scheduled_ride_requests.sql` to add scheduled pickup storage,
   status, and matching activation support.
   Apply `031_commuter_rider_pins.sql` when upgrading an existing database
   because it adds the login and debit PIN columns used by Rider and Commuter
   account authentication.

### Scheduled ride requests

Scheduled requests use `status='Scheduled'` and an absolute UTC
`scheduled_pickup_at`. The API accepts only ISO-8601 timestamps at least 2
minutes and no more than 30 days from the server clock. They are never sent to
a Rider as live requests, are listed by `rides/requests.php`, and can be
canceled through `rides/cancel-request.php` until activation.

Rider discovery and the Commuter's request-list refresh activate due scheduled
rows through normal matching: the status becomes `Requested`, `expires_at` is
set to UTC now +30 seconds, and only then does the existing nearby-request
query expose it. Activation and the Rider notification are committed together
under row locks, so concurrent polls do not notify twice. Requests that remain
scheduled more than 30 days past pickup are marked `Expired` the next time
either endpoint processes scheduled requests. Scheduled time is part of the
ride-request idempotency comparison. Apply migration
`030_scheduled_ride_requests.sql` to existing databases; schema additions do
not alter the immediate-request 30-second matching lifecycle.
3. Copy `.env.example` to `.env` if needed, then set:

   ```
   APP_URL=http://localhost/IBS-RIDES-BACKUP/backend
   DB_CONNECTION=mysql
   DB_DATABASE="ibs-rides"
   DB_USERNAME=root
   DB_PASSWORD=
   ```

   If this project is served as `/IBS-RIDES/` instead, set `APP_URL` to
   `http://localhost/IBS-RIDES/backend`.
   Generate the Laravel encryption key once for a new `.env` file:

   ```powershell
   php artisan key:generate
   ```

   If the key was just added or changed while serving the app, clear cached
   configuration with `php artisan config:clear`.
4. Start Laravel from the `backend` directory:

   ```
   php artisan serve --host=0.0.0.0 --port=8000
   ```

   Open `http://127.0.0.1:8000/admin/` and register the first administrator,
   or run:

   ```
   php artisan ibs:create-ceo
   ```

   with `IBS_ADMIN_EMAIL` and `IBS_ADMIN_PASSWORD` set in `.env`.
5. Keep using the Flutter app against `/backend/api` when using XAMPP. For this copy the default API URL still points at
   `/IBS-RIDES/`, so override it:

   ```powershell
   flutter run --dart-define=IBS_API_BASE_URL=http://10.0.2.2/IBS-RIDES-BACKUP/backend/api
   ```

## Running with `php artisan serve`

```powershell
php artisan serve --host=0.0.0.0 --port=8000
```

The portal and API sit at the server root instead of under `/backend`:

- `http://127.0.0.1:8000/admin/` — administration portals
- `http://127.0.0.1:8000/api/` — REST API

Then point the Flutter app at `http://10.0.2.2:8000/api` for the Android
emulator, or `http://<computer-ip>:8000/api` for a physical device.

## Production web hosting

Set the domain's document root to this app's `public` directory. For this
repository that is `backend/public`; do not expose the repository root or the
`backend` directory as the public document root. Set `APP_URL` to the deployed
HTTPS domain and configure the host's PHP version/extensions and writable
`storage` and `bootstrap/cache` directories.

Apache/LiteSpeed hosts should allow the `public/.htaccess` rewrite rules.
Nginx ignores `.htaccess`; configure its server block to use the standard
Laravel front controller (`try_files $uri $uri/ /index.php?$query_string`).
With either setup, visiting `/admin` redirects to `/admin/` and shows the
administration login page.

## Artisan commands

- `php artisan ibs:create-ceo` — bootstrap the first CEO account
- `php artisan ibs:purge-retained-data` — remove stale location and auth rows

The older CLI wrappers `bin/create_ceo.php` and `bin/purge_retained_data.php`
call those same commands.
