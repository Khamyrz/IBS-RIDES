<?php

use App\Http\Controllers\AdminPortalController;
use App\Http\Middleware\AdminSecurityHeaders;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

Route::middleware(AdminSecurityHeaders::class)->group(function () {
    // Addresses kept from the pre-Laravel portal redirect to the extensionless page.
    Route::any('/admin/{page}.php', function (string $page) {
        return redirect('/admin/'.$page);
    })->where('page', '[A-Za-z0-9_-]+(?:/[A-Za-z0-9_-]+)?');

    Route::get('/admin', function (Request $request) {
        // admin.css and admin.js are addressed relatively, so the slashless
        // address has to settle on the directory form before it renders.
        if (str_ends_with((string) parse_url($request->getRequestUri(), PHP_URL_PATH), '/')) {
            return app(AdminPortalController::class)->home();
        }

        return redirect()->away(rtrim(url('/'), '/').'/admin/', 301);
    });
    Route::get('/admin/index', [AdminPortalController::class, 'home']);
    Route::get('/admin/dashboard', [AdminPortalController::class, 'dashboard']);
    Route::get('/admin/CEO/top-up', [AdminPortalController::class, 'page'])
        ->defaults('role', 'CEO')
        ->defaults('page', 'top-up');
    Route::get('/admin/CEO/topup', [AdminPortalController::class, 'page'])
        ->defaults('role', 'CEO')
        ->defaults('page', 'topup');
    Route::get('/admin/NAV/For-Approval', [AdminPortalController::class, 'page'])
        ->defaults('role', 'NAV')
        ->defaults('page', 'For-Approval');
    Route::get('/admin/NAV/for-approval', [AdminPortalController::class, 'page'])
        ->defaults('role', 'NAV')
        ->defaults('page', 'For-Approval');
    Route::get('/admin/{role}/{page}', [AdminPortalController::class, 'page'])
        ->where(['role' => '[A-Za-z0-9_-]+', 'page' => '[A-Za-z0-9_-]+']);
});
