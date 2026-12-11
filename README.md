# IBS-RIDES

IBS-RIDES is implemented as three cooperating parts:

- Flutter mobile app for CLP Riders and CLB Commuters: [frontend/README.md](./frontend/README.md)
- Laravel REST API, Blade administration portals, and MySQL schema: [backend/README.md](./backend/README.md)
- Product requirements and architecture: [Ibs-Ride Blueprint.txt](./Ibs-Ride%20Blueprint.txt)

The backend uses the existing MySQL database named `ibs-rides`. It enforces
account hierarchy, server-side role checks, scoped administration, private
location matching, atomic ride assignment, transaction approvals, ledger
posting, and audit records. Client-side role screens are not treated as an
authorization boundary.

## Local setup

1. Start Apache and MySQL from the XAMPP Control Panel.
2. Import `backend/database/sql/schema.sql` into MySQL.
   If updating an existing database, also apply any missing files in
   `backend/database/sql/migrations/` (including `005_nav_role.sql` for NAV).
   Apply `024_rider_registration_details.sql` and
   `026_commuter_rider_registration.sql` before using Commuter-to-Rider
   applications, then `027_role_scoped_wallets.sql` for separate Commuter and
   Rider balances, and `028_rider_application_contact_fields.sql` to store
   application-only address and mobile edits, then
   `029_rider_application_age.sql` to store the applicant's editable age.
3. Configure `backend/.env` for the `ibs-rides` database. From the `backend`
   directory, run `php artisan serve --host=0.0.0.0 --port=8000`, then open
   `http://127.0.0.1:8000/admin/` and select **Register the first administrator**.
   The one-time registration creates the CEO account and signs it in;
   `php artisan ibs:create-ceo` is an alternative bootstrap method.
4. Use the admin dashboard to set up the organization, units, and service
   areas before creating scoped operational accounts.
5. Follow the Flutter setup instructions in `frontend/README.md`.

The implementation expects deployment-specific HTTPS, email/push providers,
SMTP credentials, backups, monitoring, and approved financial policies to be
configured outside source control before production use.

## Web hosting deployment

For production, configure the domain's document root to
`backend/public` (the Laravel public directory), not the repository root or
`backend`. Laravel's `public/.htaccess` then routes `/admin` and other app URLs
through its front controller on Apache/LiteSpeed hosts with `mod_rewrite`
enabled. On Nginx, configure the site root to `backend/public` and use the
standard Laravel `try_files $uri $uri/ /index.php?$query_string` front-controller
rule; Nginx does not read `.htaccess`. The repository-root `.htaccess` only
provides a local XAMPP shortcut and is not the production rewrite file.

Keep `.env`, `vendor`, `storage`, and the rest of the Laravel application
outside the public document root. Set production `APP_URL` to the domain root
and configure HTTPS before deployment. `/admin` redirects to `/admin/`, which
renders the administration login page. If a host forces a fixed web root,
keep the Laravel application outside it and configure a public front controller
whose paths point to that private application directory; do not upload the
entire repository into the public web root. The required path changes depend
on the host's directory layout.
