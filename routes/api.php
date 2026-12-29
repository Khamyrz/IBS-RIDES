<?php

use App\Http\Controllers\ApiGatewayController;
use App\Http\Controllers\CartoTileController;
use App\Http\Controllers\CeoAccountPasswordController;
use App\Http\Controllers\CeoProfileController;
use App\Http\Controllers\LiveKitCallController;
use App\Http\Controllers\TopupController;
use App\Http\Middleware\TopupApiMiddleware;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::post('/auth/login.php', static fn (Request $request) =>
    app(ApiGatewayController::class)($request, 'auth/login.php'));
Route::get('/auth/admin-registration-status.php', static fn (Request $request) =>
    app(ApiGatewayController::class)($request, 'auth/admin-registration-status.php'));
Route::post('/auth/register-admin.php', static fn (Request $request) =>
    app(ApiGatewayController::class)($request, 'auth/register-admin.php'));
Route::get('/auth/me.php', static fn (Request $request) =>
    app(ApiGatewayController::class)($request, 'auth/me.php'));
Route::post('/auth/logout.php', static fn (Request $request) =>
    app(ApiGatewayController::class)($request, 'auth/logout.php'));

Route::get('/map/carto/{style}/{z}/{x}/{y}.png', [CartoTileController::class, 'show'])
    ->whereNumber(['z', 'x', 'y'])
    ->whereIn('style', ['voyager', 'dark_all', 'dark_only_labels']);

Route::middleware(TopupApiMiddleware::class)->group(function (): void {
    Route::post('/admin/accounts/password-reset.php', [CeoAccountPasswordController::class, 'reset']);
    Route::post('/admin/ceo/verify-pin.php', [CeoProfileController::class, 'verifyCurrentPin']);
    Route::post('/admin/ceo/profile.php', [CeoProfileController::class, 'update']);
    Route::post('/admin/ceo/username.php', [CeoProfileController::class, 'updateUsername']);
    Route::post('/admin/ceo/login-pin.php', [CeoProfileController::class, 'updateLoginPin']);
    Route::post('/admin/ceo/debit-pin.php', [CeoProfileController::class, 'updateDebitPin']);
    Route::post('/admin/ceo/photo.php', [CeoProfileController::class, 'updatePhoto']);
    Route::options('/topup/{path?}', static fn () => response()->noContent())
        ->where('path', '.*');
    Route::options('/admin/topup/{path?}', static fn () => response()->noContent())
        ->where('path', '.*');
    Route::get('/topup/channels.php', [TopupController::class, 'channels']);
    Route::post('/topup/request.php', [TopupController::class, 'submit']);
    Route::get('/topup/mine.php', [TopupController::class, 'mine']);
    Route::get('/admin/topup/requests.php', [TopupController::class, 'adminRequests']);
    Route::get('/admin/topup/location.php', [TopupController::class, 'locationLabel']);
    Route::post('/admin/topup/decide.php', [TopupController::class, 'decide']);
    Route::get('/admin/earnings.php', [TopupController::class, 'earnings']);
    Route::post('/admin/earnings/topup-settings.php', [TopupController::class, 'saveTopupSettings']);
    Route::get('/admin/topup/channels.php', [TopupController::class, 'adminChannels']);
    Route::post('/admin/topup/channel-save.php', [TopupController::class, 'saveChannel']);
    Route::options('/rides/call-token.php', static fn () => response()->noContent());
    Route::post('/rides/call-token.php', [LiveKitCallController::class, 'token']);
    Route::options('/rides/call-status.php', static fn () => response()->noContent());
    Route::get('/rides/call-status.php', [LiveKitCallController::class, 'status']);
    Route::options('/rides/call-signal.php', static fn () => response()->noContent());
    Route::post('/rides/call-signal.php', [LiveKitCallController::class, 'signal']);
    Route::options('/calls/direct-token.php', static fn () => response()->noContent());
    Route::post('/calls/direct-token.php', [LiveKitCallController::class, 'directToken']);
    Route::options('/calls/direct-status.php', static fn () => response()->noContent());
    Route::get('/calls/direct-status.php', [LiveKitCallController::class, 'directStatus']);
    Route::options('/calls/direct-signal.php', static fn () => response()->noContent());
    Route::post('/calls/direct-signal.php', [LiveKitCallController::class, 'directSignal']);
});

Route::any('/{route?}', ApiGatewayController::class)
    ->where('route', '.*');
