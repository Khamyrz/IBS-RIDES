<?php

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // api_configure_cors() in app/Legacy/bootstrap.php owns preflight and
        // header behaviour, exactly as it did before the Laravel move.
        $middleware->remove([\Illuminate\Http\Middleware\HandleCors::class]);

        $middleware->validateCsrfTokens(except: [
            'api',
            'api/*',
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        //
    })->create();
