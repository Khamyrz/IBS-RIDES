<?php

require dirname(__DIR__) . '/vendor/autoload.php';

$app = require dirname(__DIR__) . '/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

$pdo = Illuminate\Support\Facades\DB::connection()->getPdo();
$rows = $pdo->query('SELECT id, login_pin, debit_pin, login_pin_hash, debit_pin_hash FROM users')->fetchAll(PDO::FETCH_ASSOC);
$update = $pdo->prepare(
    'UPDATE users SET login_pin_hash = ?, debit_pin_hash = ?, login_pin = ?, debit_pin = ? WHERE id = ?'
);

$count = 0;
foreach ($rows as $row) {
    $loginPin = preg_match('/^\d{6}$/D', (string) $row['login_pin'])
        ? (string) $row['login_pin']
        : str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);
    $debitPin = preg_match('/^\d{6}$/D', (string) $row['debit_pin'])
        ? (string) $row['debit_pin']
        : str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);

    $needsUpdate = (string) $row['login_pin'] !== $loginPin
        || (string) $row['debit_pin'] !== $debitPin
        || empty($row['login_pin_hash'])
        || empty($row['debit_pin_hash']);

    if ($needsUpdate) {
        $update->execute([
            password_hash($loginPin, PASSWORD_DEFAULT),
            password_hash($debitPin, PASSWORD_DEFAULT),
            $loginPin,
            $debitPin,
            (int) $row['id'],
        ]);
        $count++;
    }
}

echo "Backfilled {$count} accounts." . PHP_EOL;
