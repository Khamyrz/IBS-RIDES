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

    $databaseConfig = function_exists('config')
        ? config('database.connections.'.config('database.default'), [])
        : [];

    $host = (string) ($databaseConfig['host'] ?? ibs_env('DB_HOST', '127.0.0.1'));
    $port = (string) ($databaseConfig['port'] ?? ibs_env('DB_PORT', '3306'));
    $name = (string) ($databaseConfig['database'] ?? ibs_env('DB_DATABASE', 'ibs-rides'));
    $user = (string) ($databaseConfig['username'] ?? ibs_env('DB_USERNAME', 'root'));
    $password = (string) ($databaseConfig['password'] ?? ibs_env('DB_PASSWORD', '') ?? '');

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
