<?php

// Router for `php artisan serve`. The built-in PHP server hands any URI that maps to
// something inside the docroot to its static handler, and public/admin and public/api
// are real directories holding portal assets and uploads. Directories therefore have to
// reach Laravel; only real files may be served as-is.

$uri = urldecode(parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH) ?? '');

if ($uri !== '/' && is_file(__DIR__.'/public'.$uri)) {
    return false;
}

require_once __DIR__.'/public/index.php';
