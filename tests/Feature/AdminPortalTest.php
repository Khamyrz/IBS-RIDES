<?php

namespace Tests\Feature;

use Illuminate\Http\Request;
use Tests\TestCase;

class AdminPortalTest extends TestCase
{
    public function test_the_root_address_sends_visitors_to_the_portal(): void
    {
        $this->get('/')->assertRedirectContains('/admin');
    }

    public function test_the_slashless_portal_address_defers_to_the_directory_form(): void
    {
        // admin.css and admin.js are referenced relatively, so the page must not
        // render from /admin or they would resolve one level too high.
        $this->get('/admin')->assertStatus(301)->assertRedirectContains('/admin/');
    }

    public function test_the_login_page_renders(): void
    {
        $directory = $this->app->handle(Request::create('/admin/', 'GET'));

        $this->assertSame(200, $directory->getStatusCode());
        $this->assertStringContainsString('IBS-RIDES Administration', $directory->getContent());

        $this->get('/admin/index')
            ->assertOk()
            ->assertSee('IBS-RIDES Administration')
            ->assertSee('admin.js?v=20261126-6', false)
            ->assertSee('ibs:login-lock', false)
            ->assertSee('ibs:login-attempts', false)
            ->assertSee('id="loginLockoutOverlay"', false)
            ->assertSee('id="loginLockoutCountdown"', false)
            ->assertSee('data-login-role="AEX"', false)
            ->assertSee('data-login-role="BNK"', false)
            ->assertSee('data-login-role="BCS"', false);

        $adminScript = file_get_contents(public_path('admin/admin.js'));
        $this->assertIsString($adminScript);
        $this->assertStringContainsString("window.addEventListener('ibs:login-lock'", $adminScript);
        $this->assertStringContainsString(
            "showMessage(message, true, 'Sign-in temporarily locked', {",
            $adminScript,
        );
        $this->assertStringContainsString('resumeLogin: false', $adminScript);
        $this->assertStringContainsString("window.addEventListener('ibs:login-attempts'", $adminScript);
        $this->assertStringContainsString(
            "showMessage(message, true, 'Sign-in attempt unsuccessful')",
            $adminScript,
        );
    }

    public function test_first_admin_registration_and_login_support_usernames(): void
    {
        $this->get('/admin/index')
            ->assertOk()
            ->assertSee('name="username"', false)
            ->assertSee("username: value(data, 'username')", false)
            ->assertSee('name="password" type="password" autocomplete="new-password" required minlength="6"', false)
            ->assertSee('name="password_confirm" type="password" autocomplete="new-password" required minlength="6"', false)
            ->assertSee("Your CEO administrator account has been created successfully.", false)
            ->assertSee("window.location.assign(dashboardUrl('CEO'));", false)
            ->assertSee('Email, username, or account ID', false)
            ->assertSee('Password or Login PIN', false)
            ->assertSee('showRegistrationButton.hidden = false;', false)
            ->assertSee('#registrationForm { width: min(620px, calc(100vw - 28px));', false)
            ->assertSee('grid-template-columns: repeat(2, minmax(0, 1fr));', false)
            ->assertDontSee('max-height: calc(100vh - 120px)', false)
            ->assertDontSee('Administrator registration is unavailable because its status could not be checked.', false);
    }

    public function test_php_page_addresses_redirect_to_the_clean_address(): void
    {
        $this->get('/admin/index.php')->assertStatus(302)->assertRedirectContains('/admin/index');
        $this->get('/admin/dashboard.php')->assertStatus(302)->assertRedirectContains('/admin/dashboard');
        $this->get('/admin/CEO/dashboard.php')
            ->assertStatus(302)
            ->assertRedirectContains('/admin/CEO/dashboard');
    }

    public function test_role_dashboards_render_for_every_role_in_any_case(): void
    {
        foreach (['CEO', 'AXMA', 'EXA', 'NAV', 'BCS', 'BNK'] as $role) {
            $this->get('/admin/'.$role.'/dashboard')->assertOk();
            $this->get('/admin/'.strtolower($role).'/dashboard')->assertOk();
        }
    }

    public function test_exa_dashboard_is_standalone_and_contains_its_account_workflow(): void
    {
        $this->get('/admin/EXA/dashboard')
            ->assertOk()
            ->assertSee('admin.css', false)
            ->assertDontSee('admin.js', false)
            ->assertSee('exa-account-form', false)
            ->assertSee('exa-rider-fields', false)
            ->assertSee('admin/accounts/create.php', false)
            ->assertSee('admin/accounts/list.php', false)
            ->assertSee('admin/reports.php', false);
    }

    public function test_exa_inline_script_uses_the_portal_csp_nonce(): void
    {
        $response = $this->get('/admin/EXA/dashboard');
        $policy = (string) $response->headers->get('Content-Security-Policy');
        $this->assertSame(1, preg_match("/script-src 'self' 'nonce-([^']+)'/", $policy, $matches));
        $this->assertStringContainsString('nonce="'.$matches[1].'"', (string) $response->getContent());
        $this->assertStringContainsString('nonce="'.$matches[1].'"', (string) $response->getContent());
    }

    public function test_ceo_axma_and_nav_dashboards_are_standalone(): void
    {
        foreach ([
            'CEO' => [
                'earnings-calendar-form',
                'earnings-ledger',
                'admin/reports.php',
                'admin/accounts/list.php',
                'admin/vehicles.php',
                'admin/topup/requests.php',
                'admin/points.php',
                'admin/earnings.php',
                'ceo-topup-alert',
                'Review transactions',
                'ibs-topup-popup-seen',
                'setInterval(checkForTopupRequests, 15000)',
                'Top-up payments (PHP)',
                'Ride commission (points)',
            ],
            'AXMA' => ['axma-account-form', 'Create AEX account', 'admin/accounts/create.php'],
            'NAV' => [
                'nav-account-form',
                'admin/accounts/approve.php',
                'admin/vehicles/status.php',
                'admin/rider-applications.php',
                'admin/rider-applications/approve.php',
                'Rider registration application',
                'Vehicle registration valid until',
                'Driver’s license valid until',
                'Franchise valid until',
                'Rider applications awaiting NAV approval',
                'href="For-Approval"',
            ],
        ] as $role => $expected) {
            $response = $this->get('/admin/'.$role.'/dashboard');
            $response->assertOk()
                ->assertDontSee('admin.js', false)
                ->assertSee('admin.css', false);
            foreach ($expected as $content) {
                $response->assertSee($content, false);
            }
            if ($role === 'CEO') {
                $response->assertDontSee('ceo-account-form', false)
                    ->assertDontSee('renderAccounts', false)
                    ->assertDontSee('renderSetter', false)
                    ->assertDontSee('renderTopup', false)
                    ->assertDontSee('renderTransactions', false)
                    ->assertDontSee('renderReports', false)
                    ->assertDontSee('window.location.hash', false);
            }
            $policy = (string) $response->headers->get('Content-Security-Policy');
            $this->assertSame(1, preg_match("/script-src 'self' 'nonce-([^']+)'/", $policy, $matches));
            $this->assertStringContainsString('nonce="'.$matches[1].'"', (string) $response->getContent());
        }
    }

    public function test_nav_dashboard_displays_rider_application_review_controls(): void
    {
        $this->get('/admin/NAV/dashboard')
            ->assertOk()
            ->assertSee('admin/rider-applications.php', false)
            ->assertSee('admin/rider-applications/approve.php', false)
            ->assertSee('Rider registration application', false)
            ->assertSee('Application address', false)
            ->assertSee('Application mobile number', false)
            ->assertSee('Vehicle registration valid until', false)
            ->assertSee('Driver’s license valid until', false)
            ->assertSee('Franchise valid until', false)
            ->assertSee('Primary service', false)
            ->assertSee('Passenger count', false)
            ->assertSee('Fare type', false)
            ->assertSee('photo_front_path', false)
            ->assertSee('photo_left_path', false)
            ->assertSee('photo_right_path', false)
            ->assertSee('photo_back_path', false)
            ->assertSee('uploadsRoot = new URL(', false)
            ->assertSee('/api/', false);
    }

    public function test_nav_for_approval_page_renders_the_scoped_review_workflow(): void
    {
        foreach (['/admin/NAV/For-Approval', '/admin/NAV/for-approval'] as $path) {
            $response = $this->get($path);
            $response
                ->assertOk()
                ->assertViewIs('admin.nav.For-Approval')
                ->assertSee('admin.css', false)
                ->assertSee('Rider applications awaiting NAV approval')
                ->assertSee('Only applications within your authorized organizational scope are shown.')
                ->assertSee('sessionStorage.getItem(tokenKey)', false)
                ->assertSee("const tokenKey = 'ibs-token'", false)
                ->assertSee("request('auth/me.php')", false)
                ->assertSee("headers.set('Authorization'", false)
                ->assertSee('admin/rider-applications.php', false)
                ->assertSee('admin/rider-applications/approve.php', false)
                ->assertSee('admin/rider-applications/decline.php', false)
                ->assertSee('Initial Decline', false)
                ->assertSee('Click the photo to zoom', false)
                ->assertSee('event.target !== lightboxImage', false)
                ->assertDontSee("addEventListener('pointerenter'", false)
                ->assertSee('No Rider applications are awaiting approval.', false)
                ->assertSee('Loading pending Rider applications…', false)
                ->assertSee('photo_front_path', false)
                ->assertSee('photo_left_path', false)
                ->assertSee('photo_right_path', false)
                ->assertSee('photo_back_path', false)
                ->assertSee('For-Approval', false);
            $policy = (string) $response->headers->get('Content-Security-Policy');
            $this->assertStringContainsString("img-src 'self' data: blob:", $policy);
            $this->assertSame(1, preg_match("/script-src 'self' 'nonce-([^']+)'/", $policy, $matches));
            $this->assertStringContainsString('nonce="'.$matches[1].'"', (string) $response->getContent());
        }

        $this->get('/admin/NAV/not-allowed')->assertNotFound();
    }

    public function test_the_shared_dashboard_and_ceo_pages_render(): void
    {
        $this->get('/admin/dashboard')->assertOk();
        $this->get('/admin/index')->assertOk();
        foreach (['accounts', 'reports', 'setter', 'top-up', 'transactions'] as $page) {
            $response = $this->get('/admin/CEO/'.$page)
                ->assertOk()
                ->assertDontSee('admin.js', false)
                ->assertSee('admin.css', false);
            if ($page === 'top-up') {
                $response->assertViewIs('admin.ceo.top-up');
            }
            $policy = (string) $response->headers->get('Content-Security-Policy');
            $this->assertSame(1, preg_match("/script-src 'self' 'nonce-([^']+)'/", $policy, $matches));
            $this->assertStringContainsString('nonce="'.$matches[1].'"', (string) $response->getContent());
        }
        $this->get('/admin/CEO/topup')
            ->assertOk()
            ->assertViewIs('admin.ceo.top-up')
            ->assertSee('Give points', false);
        $this->get('/admin/CEO/Top-Up')
            ->assertOk()
            ->assertViewIs('admin.ceo.top-up');
        $this->get('/admin/CEO/Setter')->assertOk();
        $this->get('/admin/CEO/setter')->assertOk();
    }

    public function test_ceo_accounts_page_has_searchable_protected_account_grid_and_reset_action(): void
    {
        $this->get('/admin/CEO/accounts')
            ->assertOk()
            ->assertSee('account-grid-toolbar', false)
            ->assertSee('Accounts per page', false)
            ->assertSee('Search accounts', false)
            ->assertSee('account-sort', false)
            ->assertSee('Sort by ${label}', false)
            ->assertSee('account-grid-footer', false)
            ->assertSee('Email', false)
            ->assertSee('Protected · not viewable', false)
            ->assertSee('password-reset.php', false)
            ->assertSee('admin/accounts/pins/reset.php', false)
            ->assertSee('Issue / reset PINs', false)
            ->assertSee('String(account.id).padStart(4', false)
            ->assertSee('All active sessions for this account were revoked.', false)
            ->assertDontSee('password_hash', false)
            ->assertDontSee('stored password', false);
    }

    public function test_ceo_accounts_page_hides_organization_setup_and_rider_vehicle_sections(): void
    {
        $this->get('/admin/CEO/accounts')
            ->assertOk()
            ->assertSee('Create account', false)
            ->assertSee('Organizational unit (optional)', false)
            ->assertSee('unit.required=false', false)
            ->assertSee("dialog.close();form.reset();updateRiderFields();if(result.credentials)await Swal.fire", false)
            ->assertSee('didOpen:()=>Swal.getPopup()?.focus()', false)
            ->assertSee('Assigned accounts', false)
            ->assertDontSee('Create organization', false)
            ->assertDontSee('Create unit', false)
            ->assertDontSee('Configure service area', false)
            ->assertDontSee('ceo-organization-dialog', false)
            ->assertDontSee('ceo-unit-dialog', false)
            ->assertDontSee('ceo-service-area-dialog', false)
            ->assertDontSee('Rider vehicles', false)
            ->assertDontSee('admin/vehicles.php', false);
    }

    public function test_ceo_transactions_use_accessible_native_decision_dialogs(): void
    {
        $response = $this->get('/admin/CEO/transactions');

        $response->assertOk()
            ->assertSee('transaction-dialog', false)
            ->assertSee('openCompleteDialog', false)
            ->assertSee('openRejectDialog', false)
            ->assertSee('openRevertDialog', false)
            ->assertSee('Current location', false)
            ->assertSee('Top-up receipt', false)
            ->assertSee('admin/topup/location.php?user_id=', false)
            ->assertSee('accountTypeBadge', false)
            ->assertSee('loadCurrentLocation', false)
            ->assertDontSee("table(['Reference','Account','Location'", false)
            ->assertSee('showModal()', false)
            ->assertSee("input.type='number'", false)
            ->assertSee('reason.maxLength=255', false)
            ->assertSee('admin/topup/decide.php', false)
            ->assertSee('admin/points/revert.php', false)
            ->assertDontSee('window.prompt', false)
            ->assertDontSee('window.confirm', false);

        $policy = (string) $response->headers->get('Content-Security-Policy');
        $this->assertSame(1, preg_match("/script-src 'self' 'nonce-([^']+)'/", $policy, $matches));
    }

    public function test_ceo_topup_has_live_fuzzy_account_search_and_per_account_action(): void
    {
        $this->get('/admin/CEO/top-up')
            ->assertOk()
            ->assertSee("search.type='search'", false)
            ->assertSee('accountSearchScore', false)
            ->assertSee('editDistance', false)
            ->assertSee('Number of accounts to show', false)
            ->assertSee('Show', false)
            ->assertSee('Search:', false)
            ->assertSee("table(['No','Account ID','Account Name','Email','Account Type','Balance','Actions']", false)
            ->assertSee('account-table-footer', false)
            ->assertSee('openAddPointsDialog', false)
            ->assertSee("request('admin/points/topup.php'", false);
    }

    public function test_ceo_pages_keep_setter_shortcut_and_navigation_visible(): void
    {
        foreach (['dashboard', 'accounts', 'reports', 'setter', 'top-up', 'transactions'] as $page) {
            $this->get('/admin/CEO/'.$page)
                ->assertOk()
                ->assertSee('ceo-setter-shortcut', false)
                ->assertSee('aria-label="Open Setter"', false)
                ->assertSee('sticky', false)
                ->assertSee('fixed', false);
        }

        $this->get('/admin/CEO/setter')
            ->assertOk()
            ->assertSee('Add vehicle type', false)
            ->assertSee('vehicle-types/create.php', false)
            ->assertSee('vehicle-types/update.php', false)
            ->assertSee('vehicle-types/delete.php', false)
            ->assertSee('Edit', false)
            ->assertSee('Delete', false)
            ->assertSee('Swal.fire', false)
            ->assertSee('vendor/sweetalert2.all.min.js', false)
            ->assertSee('Top-up receive accounts', false)
            ->assertSee("request('admin/topup/channels.php')", false)
            ->assertSee("request('admin/topup/channel-save.php'", false)
            ->assertSee('available to Riders and Commuters', false)
            ->assertSee('dataset.vehicleType', false)
            ->assertSee('href="/admin/CEO/setter"', false)
            ->assertSee('error.status === 401', false)
            ->assertSee('Setter could not load:', false);
    }

    public function test_rider_account_forms_load_vehicle_types_from_the_catalog(): void
    {
        foreach (['CEO/accounts', 'AXMA/dashboard', 'EXA/dashboard', 'NAV/dashboard'] as $page) {
            $this->get('/admin/'.$page)
                ->assertOk()
                ->assertSee('options.vehicle_types', false)
                ->assertSee('Choose a vehicle type', false);
        }
    }

    public function test_ceo_only_pages_reject_other_roles(): void
    {
        foreach (['AXMA', 'NAV', 'EXA', 'BCS', 'BNK'] as $role) {
            foreach (['accounts', 'reports', 'setter', 'top-up', 'topup', 'transactions'] as $page) {
                $this->get('/admin/'.$role.'/'.$page)->assertNotFound();
            }
        }
    }

    public function test_pages_outside_the_portal_matrix_are_not_found(): void
    {
        $this->get('/admin/nope')->assertNotFound();
        $this->get('/admin/ZZZ/dashboard')->assertNotFound();
        $this->get('/admin/BCS/setter')->assertNotFound();
        $this->get('/admin/CEO/dashboard/extra')->assertNotFound();
    }

    public function test_portal_pages_carry_the_legacy_security_headers(): void
    {
        $response = $this->get('/admin/CEO/dashboard');

        $response->assertHeader('Cache-Control', 'no-store, private');
        $response->assertHeader('X-Content-Type-Options', 'nosniff');
        $response->assertHeader('Referrer-Policy', 'strict-origin-when-cross-origin');
        $this->assertStringContainsString("default-src 'self'", (string) $response->headers->get('Content-Security-Policy'));
        $this->assertStringContainsString("frame-ancestors 'none'", (string) $response->headers->get('Content-Security-Policy'));
    }

    public function test_the_health_check_stays_available(): void
    {
        $this->get('/up')->assertOk();
    }
}
