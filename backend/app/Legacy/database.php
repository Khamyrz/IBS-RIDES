<?php
declare(strict_types=1);

function ibs_env(string $key, ?string $default = null): ?string
{
    if (function_exists('env')) {
        $value = env($key);
        if ($value !== null && $value !== false && $value !== '') {
            return (string) $value;
        }
    }

    $value = getenv($key);
    if ($value !== false && $value !== '') {
        return $value;
    }

    return $default;
}

function database(): PDO
{
    static $connection = null;
    if ($connection instanceof PDO) {
        return $connection;
    }

    $host = ibs_env('IBS_DB_HOST') ?: ibs_env('DB_HOST', '127.0.0.1');
    $port = ibs_env('IBS_DB_PORT') ?: ibs_env('DB_PORT', '3306');
    $name = ibs_env('IBS_DB_NAME') ?: ibs_env('DB_DATABASE', 'ibs-rides');
    $user = ibs_env('IBS_DB_USER') ?: ibs_env('DB_USERNAME', 'root');
    $password = ibs_env('IBS_DB_PASSWORD');
    if ($password === null) {
        $password = ibs_env('DB_PASSWORD', '') ?? '';
    }

    $connection = new PDO(
        "mysql:host={$host};port={$port};dbname={$name};charset=utf8mb4",
        $user,
        $password,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]
    );
    $connection->exec("SET time_zone = '+00:00'");

    return $connection;
}
