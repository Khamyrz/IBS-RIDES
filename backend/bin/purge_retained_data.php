<?php
declare(strict_types=1);

if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}

passthru(escapeshellarg(PHP_BINARY).' '.escapeshellarg(dirname(__DIR__).DIRECTORY_SEPARATOR.'artisan').' ibs:purge-retained-data', $code);
exit($code);
