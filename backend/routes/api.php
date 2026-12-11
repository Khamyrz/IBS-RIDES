<?php

use App\Http\Controllers\ApiGatewayController;
use App\Http\Controllers\CartoTileController;
use App\Http\Controllers\CeoAccountPasswordController;
use App\Http\Controllers\TopupController;
use App\Http\Middleware\TopupApiMiddleware;
use Illuminate\Support\Facades\Route;

Route::get('/map/carto/{style}/{z}/{x}/{y}.png', [CartoTileController::class, 'show'])
    ->whereNumber(['z', 'x', 'y'])
    ->whereIn('style', ['voyager', 'dark_all', 'dark_only_labels']);

Route::middleware(TopupApiMiddleware::class)->group(function (): void {
    Route::post('/admin/accounts/password-reset.php', [CeoAccountPasswordController::class, 'reset']);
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
});

Route::any('/{route?}', ApiGatewayController::class)
    ->where('route', '.*');
