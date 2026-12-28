<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use PDOException;
use Throwable;

class ApiGatewayController extends Controller
{
    public function __invoke(Request $request, ?string $route = null)
    {
        require_once app_path('Legacy/handlers.php');
        require_once app_path('Legacy/finance.php');

        try {
            api_configure_cors();
            $route = trim((string) ($route ?? $request->query('route', '')), '/');
            $method = strtoupper($request->method());
            if ($route === '') {
                api_response(['name' => 'IBS-RIDES API', 'database' => 'ibs-rides']);
            }

            $publicRoutes = [
                'auth/login.php' => ['POST', 'api_login'],
                'auth/ac-login.php' => ['POST', 'api_ac_login'],
                'auth/admin-registration-status.php' => ['GET', 'api_admin_registration_status'],
                'auth/register-admin.php' => ['POST', 'api_register_admin'],
            ];
            if (isset($publicRoutes[$route])) {
                [$allowedMethod, $handler] = $publicRoutes[$route];
                api_method($allowedMethod);
                $handler();
            }

            $user = api_user();
            $routes = [
                'auth/me.php' => ['GET', 'api_current_user', false],
                'auth/logout.php' => ['POST', 'api_logout', false],
                'account/switch-role.php' => ['POST', 'api_switch_account_role', false],
                'profile/photo.php' => ['POST', 'api_update_profile_photo', false],
                'admin/accounts/create.php' => ['POST', 'api_create_account', true],
                'admin/accounts/list.php' => ['GET', 'api_list_accounts', true],
                'admin/accounts/update.php' => ['POST', 'api_update_account', true],
                'admin/accounts/pins/reset.php' => ['POST', 'api_reset_account_pins', true],
                'admin/account-creation-options.php' => ['GET', 'api_account_creation_options', true],
                'admin/accounts/status.php' => ['POST', 'api_change_account_status', true],
                'admin/accounts/approve.php' => ['POST', 'api_approve_account', true],
                'admin/organizations/create.php' => ['POST', 'api_create_organization', true],
                'admin/units/create.php' => ['POST', 'api_create_organizational_unit', true],
                'admin/service-areas/create.php' => ['POST', 'api_create_service_area', true],
                'admin/financial-accounts/create.php' => ['POST', 'api_create_financial_account', false],
                'admin/vehicles/status.php' => ['POST', 'api_change_vehicle_status', true],
                'admin/vehicles.php' => ['GET', 'api_list_vehicles', true],
                'admin/reports.php' => ['GET', 'api_admin_reports', true],
                'admin/audit.php' => ['GET', 'api_admin_audit', true],
                'admin/commission.php' => ['GET', 'api_commission_settings', true],
                'admin/commission/update.php' => ['POST', 'api_update_commission_settings', true],
                'dashboard/customization.php' => ['GET', 'api_dashboard_customization', false],
                'admin/dashboard-customization.php' => ['GET', 'api_dashboard_customization_admin', true],
                'admin/dashboard-customization/update.php' => ['POST', 'api_update_dashboard_customization', true],
                'admin/dashboard-customization/marker.php' => ['POST', 'api_update_dashboard_marker', true],
                'passenger/features.php' => ['GET', 'api_passenger_features', false],
                'admin/passenger-features.php' => ['GET', 'api_passenger_features_admin', true],
                'admin/passenger-features/update.php' => ['POST', 'api_update_passenger_features', true],
                'admin/vehicle-types/create.php' => ['POST', 'api_create_vehicle_type', true],
                'admin/vehicle-types/update.php' => ['POST', 'api_update_vehicle_type', true],
                'admin/vehicle-types/delete.php' => ['POST', 'api_delete_vehicle_type', true],
                'admin/points.php' => ['GET', 'api_points_overview', true],
                'admin/points/topup.php' => ['POST', 'api_topup_points', true],
                'admin/points/revert.php' => ['POST', 'api_revert_points', true],
                'admin/points/update.php' => ['POST', 'api_update_points_entry', true],
                'admin/points/delete.php' => ['POST', 'api_delete_points_entry', true],
                'points/me.php' => ['GET', 'api_my_points', false],
                'riders/update-location.php' => ['POST', 'api_update_location', false],
                'riders/availability.php' => [$method === 'GET' ? 'GET' : 'POST',
                    $method === 'GET' ? 'api_get_availability' : 'api_set_availability', false],
                'riders/profile.php' => ['POST', 'api_update_rider_profile', false],
                'commuters/profile.php' => ['POST', 'api_update_commuter_profile', false],
                'riders/vehicle-types.php' => ['GET', 'api_rider_vehicle_types', false],
                'riders/registration-options.php' => ['GET', 'api_rider_registration_options', false],
                'riders/referral-lookup.php' => ['GET', 'api_lookup_rider_referral', false],
                'riders/registration.php' => [$method === 'POST' ? 'POST' : 'GET',
                    $method === 'POST' ? 'api_submit_rider_registration' : 'api_get_rider_registration', false],
                'riders/vehicle.php' => ['POST', 'api_create_vehicle', false],
                'admin/rider-applications.php' => ['GET', 'api_list_rider_applications', true],
                'admin/rider-applications/update.php' => ['POST', 'api_update_rider_application', true],
                'admin/rider-applications/approve.php' => ['POST', 'api_approve_rider_application', true],
                'admin/rider-applications/decline.php' => ['POST', 'api_decline_rider_application', true],
                'riders/ringtones.php' => [$method === 'POST' ? 'POST' : 'GET',
                    $method === 'POST' ? 'api_set_rider_ringtone' : 'api_rider_ringtones', false],
                'preferences/notice-sounds.php' => [$method === 'POST' ? 'POST' : 'GET',
                    $method === 'POST' ? 'api_set_notice_sound_preferences' : 'api_get_notice_sound_preferences', false],
                'riders/nearby-requests.php' => ['GET', 'api_nearby_requests', false],
                'riders/nearby-commuters.php' => ['GET', 'api_nearby_commuters', false],
                'commuters/nearby-riders.php' => ['GET', 'api_nearby_riders', false],
                'commuters/rider-details.php' => ['GET', 'api_rider_details', false],
                'commuters/saved-places.php' => [$method === 'POST' ? 'POST' : 'GET',
                    $method === 'POST' ? 'api_save_commuter_places' : 'api_commuter_places', false],
                'geo/search.php' => ['GET', 'api_search_places', false],
                'geo/reverse.php' => ['GET', 'api_reverse_place', false],
                'geo/ph-locations.php' => ['GET', 'api_ph_locations', false],
                'rides/request.php' => ['POST', 'api_request_ride', false],
                'rides/accept.php' => ['POST', 'api_accept_ride', false],
                'rides/reject.php' => ['POST', 'api_reject_ride_request', false],
                'rides/cancel-request.php' => ['POST', 'api_cancel_ride_request', false],
                'rides/details.php' => ['GET', 'api_ride_details', false],
                'rides/status.php' => ['POST', 'api_update_ride_status', false],
                'rides/rate.php' => ['POST', 'api_rate_ride', false],
                'rides/review.php' => ['POST', 'api_update_ride_review', false],
                'rides/assigned-location.php' => ['GET', 'api_assigned_location', false],
                'rides/history.php' => ['GET', 'api_ride_history', false],
                'rides/requests.php' => ['GET', 'api_my_ride_requests', false],
                'rides/messages.php' => [$method === 'POST' ? 'POST' : 'GET', 'api_ride_messages', false],
                'conversations.php' => [$method === 'POST' ? 'POST' : 'GET', 'api_conversations', false],
                'conversations/messages.php' => [$method === 'POST' ? 'POST' : 'GET',
                    'api_conversation_messages', false],
                'notifications.php' => ['GET', 'api_notifications', false],
                'notifications/read.php' => ['POST', 'api_mark_notifications_read', false],
                'bcs/send.php' => ['POST', 'api_initiate_send', false],
                'bcs/request.php' => ['POST', 'api_create_fund_request', false],
                'bcs/requests.php' => ['GET', 'api_list_fund_requests', false],
                'bcs/request-decision.php' => ['POST', 'api_decide_fund_request', false],
                'bcs/deposit.php' => ['POST', 'api_initiate_deposit', false],
                'bcs/withdraw.php' => ['POST', 'api_initiate_withdrawal', false],
                'bcs/approve.php' => ['POST', 'api_approve_transaction', false],
                'bcs/complete.php' => ['POST', 'api_complete_transaction', false],
                'bcs/transactions.php' => ['GET', 'api_list_financial_transactions', false],
                'bcs/balance.php' => ['GET', 'api_get_balance', false],
                'bnk/accounts.php' => [$method === 'POST' ? 'POST' : 'GET', 'api_bank_accounts', false],
                'bnk/transactions.php' => ['GET', 'api_list_bank_transactions', false],
                'bnk/reconciliations.php' => ['GET', 'api_list_reconciliations', false],
                'bnk/reconcile.php' => ['POST', 'api_reconcile_bank_account', false],
                'bnk/debts.php' => ['GET', 'api_list_debts', false],
                'bnk/debts/create.php' => ['POST', 'api_create_debt', false],
                'bnk/debts/payment.php' => ['POST', 'api_record_debt_payment', false],
                'bnk/reports.php' => ['GET', 'api_bnk_reports', false],
            ];
            if (!isset($routes[$route])) {
                api_error('Endpoint not found.', 404);
            }

            [$allowedMethod, $handler] = $routes[$route];
            api_method($allowedMethod);
            $handler($user);
        } catch (PDOException $exception) {
            api_json_response_for_database_error($exception);
        } catch (Throwable $exception) {
            error_log($exception->__toString());
            api_error('An unexpected server error occurred.', 500);
        }
    }
}
