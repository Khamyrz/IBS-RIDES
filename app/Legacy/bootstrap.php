<?php
declare(strict_types=1);

require_once __DIR__ . '/database.php';

const API_SESSION_HOURS = 12;
const API_MAX_MATCH_RADIUS_METERS = 50000;
/**
 * Radius used when a profile has no Active service area. Every search shares it
 * so the two views stay symmetric: a Commuter may only pick a Rider the request
 * will actually reach, and a Rider must be able to find a Commuter they can be
 * matched with.
 */
const API_DEFAULT_MATCH_RADIUS_METERS = 10000;
/**
 * How recent a reported position has to be to read as live in the other person's
 * list. This is a display signal and nothing else: a position never expires. A
 * browser throttles timers in a background tab, so a Rider who is genuinely
 * working can go minutes without posting, and treating that as "no longer here"
 * removed them from every search, every list and their own commuter's tracking
 * screen while they were still exactly where their last fix said they were.
 * Nothing is excluded for being old; the pin is only coloured and labelled by how
 * long ago it was reported.
 */
const API_POSITION_FRESH_MINUTES = 10;
const API_GEO_ATTEMPT_SECONDS = 6.0;
const API_GEO_BUDGET_SECONDS = 14.0;
const API_GEO_CACHE_SECONDS = 86400;
const API_GEO_STALE_SECONDS = 2592000;
/**
 * One row per user is what every matching query reads, so the last device to
 * speak wins. A desktop without a Wi-Fi radio answers the browser's geolocation
 * request with an IP-level estimate: on this deployment two accounts reported the
 * identical point, ±155 m, 2.4 km from where the person actually stood. Left as
 * last-write-wins, that estimate re-stamps over a phone's 10 m GPS fix every
 * fifteen seconds and the accurate device is shouted down. While a fix this tight
 * is this fresh, a report this much coarser is refused instead, and the refusal
 * returns the retained point so even the coarse device can show where the person
 * really is.
 */
const API_PRECISE_FIX_METERS = 30.0;
const API_COARSE_REPORT_FACTOR = 3.0;
const API_PRECISE_HOLD_SECONDS = 300;

/**
 * Cutoff for the live/stale colour and the "position from 12 min ago" label. It
 * deliberately decides nothing about whether a position may be used.
 */
function api_position_fresh_cutoff(): string
{
    return 'UTC_TIMESTAMP() - INTERVAL ' . API_POSITION_FRESH_MINUTES . ' MINUTE';
}

function api_configure_cors(): void
{
    if (getenv('IBS_ENV') === 'production'
        && !in_array(strtolower($_SERVER['HTTPS'] ?? ''), ['on', '1'], true)) {
        api_error('HTTPS is required in production.', 400);
    }

    $origin = $_SERVER['HTTP_ORIGIN'] ?? '';
    if ($origin === '') {
        return;
    }

    $originParts = parse_url($origin);
    $requestScheme = in_array(strtolower($_SERVER['HTTPS'] ?? ''), ['on', '1'], true)
        ? 'https'
        : 'http';
    $requestHost = $_SERVER['HTTP_HOST'] ?? $_SERVER['SERVER_NAME'] ?? '';
    $requestParts = parse_url($requestScheme . '://' . $requestHost);
    $sameOrigin = is_array($originParts)
        && is_array($requestParts)
        && isset($originParts['scheme'], $originParts['host'], $requestParts['host'])
        && strtolower($originParts['scheme']) === $requestScheme
        && strtolower($originParts['host']) === strtolower($requestParts['host'])
        && !array_key_exists('user', $originParts)
        && !array_key_exists('pass', $originParts)
        && !array_key_exists('query', $originParts)
        && !array_key_exists('fragment', $originParts)
        && in_array($originParts['path'] ?? '', ['', '/'], true)
        && ($originParts['port'] ?? ($requestScheme === 'https' ? 443 : 80))
            === ($requestParts['port'] ?? ($requestScheme === 'https' ? 443 : 80));
    $localHosts = ['localhost', '127.0.0.1'];
    $localDevelopmentOrigin = getenv('IBS_ENV') !== 'production'
        && $requestScheme === 'http'
        && is_array($originParts)
        && is_array($requestParts)
        && strtolower($originParts['scheme'] ?? '') === 'http'
        && in_array(strtolower($originParts['host'] ?? ''), $localHosts, true)
        && in_array(strtolower($requestParts['host'] ?? ''), $localHosts, true)
        && !array_key_exists('user', $originParts)
        && !array_key_exists('pass', $originParts)
        && !array_key_exists('query', $originParts)
        && !array_key_exists('fragment', $originParts)
        && in_array($originParts['path'] ?? '', ['', '/'], true);

    $configured = getenv('IBS_ALLOWED_ORIGINS') ?: '';
    $allowedOrigins = array_filter(array_map('trim', explode(',', $configured)));
    if (!$sameOrigin && !$localDevelopmentOrigin && !in_array($origin, $allowedOrigins, true)) {
        api_error('This web origin is not allowed to use the API.', 403);
    }

    header('Access-Control-Allow-Origin: ' . $origin);
    header('Vary: Origin');
    header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
    header('Access-Control-Allow-Headers: Authorization, Content-Type, Accept');
    header('Access-Control-Max-Age: 600');
    if (strtoupper($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
        http_response_code(204);
        exit;
    }
}

function api_response(array $data, int $status = 200): never
{
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');
    echo json_encode($data, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR);
    exit;
}

function api_error(string $message, int $status = 400): never
{
    api_response(['error' => $message], $status);
}

function api_method(string $method): void
{
    if (strtoupper($_SERVER['REQUEST_METHOD'] ?? '') !== $method) {
        header('Allow: ' . $method);
        api_error('Method not allowed.', 405);
    }
}

function api_input(): array
{
    $raw = file_get_contents('php://input');
    if ($raw === false || $raw === '') {
        return [];
    }

    try {
        $input = json_decode($raw, true, 512, JSON_THROW_ON_ERROR);
    } catch (JsonException) {
        api_error('Request body must be valid JSON.');
    }

    if (!is_array($input)) {
        api_error('Request body must be a JSON object.');
    }

    return $input;
}

function api_required_string(array $input, string $key, int $maxLength = 255): string
{
    $value = $input[$key] ?? null;
    if (!is_string($value) || trim($value) === '' || strlen(trim($value)) > $maxLength) {
        api_error("A valid {$key} is required.");
    }

    return trim($value);
}

function api_optional_string(array $input, string $key, int $maxLength = 255): ?string
{
    $value = $input[$key] ?? null;
    if ($value === null) {
        return null;
    }
    if (!is_string($value)) {
        api_error("A valid {$key} is required.");
    }
    $trimmed = trim($value);
    if ($trimmed === '') {
        return null;
    }
    if (strlen($trimmed) > $maxLength) {
        api_error("{$key} must be {$maxLength} characters or fewer.");
    }

    return $trimmed;
}

function api_generate_six_digit_pin(): string
{
    return str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);
}

function api_verify_debit_pin(int $userId, string $pin): void
{
    if (!preg_match('/^\d{6}$/D', $pin)) {
        api_error('Enter your 6-digit Debit PIN.');
    }
    $db = database();
    $identityHash = hash('sha256', 'debit-pin:'.$userId);
    $ipHash = hash('sha256', $_SERVER['REMOTE_ADDR'] ?? 'unknown');
    $attempts = $db->prepare(
        'SELECT COUNT(*) FROM auth_login_attempts
         WHERE identity_hash = ? AND ip_hash = ? AND succeeded = 0
           AND attempted_at > UTC_TIMESTAMP() - INTERVAL 15 MINUTE'
    );
    $attempts->execute([$identityHash, $ipHash]);
    if ((int) $attempts->fetchColumn() >= 5) {
        api_error('Too many Debit PIN attempts. Try again in 15 minutes.', 429);
    }
    $pinQuery = $db->prepare('SELECT debit_pin_hash FROM users WHERE id = ?');
    $pinQuery->execute([$userId]);
    $pinHash = $pinQuery->fetchColumn();
    $valid = is_string($pinHash) && password_verify($pin, $pinHash);
    $record = $db->prepare(
        'INSERT INTO auth_login_attempts (identity_hash, ip_hash, succeeded) VALUES (?, ?, ?)'
    );
    $record->execute([$identityHash, $ipHash, $valid ? 1 : 0]);
    if (!$valid) {
        api_error('Debit PIN is incorrect or has not been issued.', 403);
    }
}

function api_positive_int(array $input, string $key): int
{
    $value = filter_var($input[$key] ?? null, FILTER_VALIDATE_INT);
    if ($value === false || $value < 1) {
        api_error("A valid {$key} is required.");
    }

    return $value;
}

function api_amount(array $input): string
{
    $value = $input['amount'] ?? null;
    if ((!is_string($value) && !is_int($value) && !is_float($value))
        || !preg_match('/^\d{1,16}(?:\.\d{1,2})?$/', (string) $value)
        || !preg_match('/[1-9]/', (string) $value)) {
        api_error('Amount must be a positive number with up to two decimal places.');
    }

    return api_decimal_string((string) $value);
}

/// A per-ride amount, such as the commission kept from a ride. Unlike api_amount()
/// zero is a valid answer here: it means that vehicle type pays nothing.
function api_commission_amount(array $input, string $key): string
{
    $value = $input[$key] ?? null;
    $text = is_string($value) || is_int($value) || is_float($value) ? trim((string) $value) : '';
    if ($text === '' || !preg_match('/^\d{1,16}(?:\.\d{1,2})?$/', $text)) {
        api_error(str_replace('_', ' ', $key) . ' must be a number with up to two decimal places.');
    }

    return api_decimal_string($text);
}

function api_decimal_string(string $value): string
{
    [$whole, $fraction] = array_pad(explode('.', $value, 2), 2, '');
    $whole = ltrim($whole, '0');
    $fraction = str_pad($fraction, 2, '0');
    return ($whole === '' ? '0' : $whole) . '.' . $fraction;
}

function api_coordinate(array $input, string $key, float $minimum, float $maximum): float
{
    $value = filter_var($input[$key] ?? null, FILTER_VALIDATE_FLOAT);
    if ($value === false || $value < $minimum || $value > $maximum) {
        api_error("A valid {$key} is required.");
    }

    return (float) $value;
}

function api_bearer_token(): ?string
{
    $header = $_SERVER['HTTP_AUTHORIZATION'] ?? $_SERVER['REDIRECT_HTTP_AUTHORIZATION'] ?? '';
    if ($header === '' && function_exists('getallheaders')) {
        $headers = getallheaders();
        $header = $headers['Authorization'] ?? $headers['authorization'] ?? '';
    }
    if (!preg_match('/^Bearer\s+([A-Za-z0-9._~-]{32,512})$/i', $header, $matches)) {
        return null;
    }

    return $matches[1];
}

function api_user(bool $required = true): ?array
{
    $token = api_bearer_token();
    if ($token === null) {
        if ($required) {
            api_error('Authentication required.', 401);
        }
        return null;
    }

    $query = database()->prepare(
        "SELECT u.id, u.role_id, r.name AS primary_role, s.active_role,
                u.parent_user_id, u.organizational_unit_id, u.username, u.email, u.first_name,
                u.middle_name, u.last_name, u.birthdate, u.address, u.phone,
                u.photo_path, u.status, u.login_pin, u.debit_pin, s.id AS session_id,
                rp.approved_at AS rider_approved_at, cp.user_id AS commuter_profile_id
         FROM auth_sessions s
         JOIN users u ON u.id = s.user_id
         JOIN roles r ON r.id = u.role_id
         LEFT JOIN rider_profiles rp ON rp.user_id = u.id
         LEFT JOIN commuter_profiles cp ON cp.user_id = u.id
         WHERE s.token_hash = ? AND s.revoked_at IS NULL AND s.expires_at > UTC_TIMESTAMP()
         LIMIT 1"
    );
    $query->execute([hash('sha256', $token)]);
    $user = $query->fetch();
    if (!$user || $user['status'] !== 'Active') {
        api_error('Invalid, expired, or inactive session.', 401);
    }

    $primaryRole = $user['primary_role'];
    $activeRole = $user['active_role'] ?: $primaryRole;
    $canUseCommuterRole = $primaryRole === 'CLB' || $user['commuter_profile_id'] !== null;
    $canUseRiderRole = $user['rider_approved_at'] !== null;
    if (($activeRole === 'CLB' && !$canUseCommuterRole)
        || ($activeRole === 'CLP' && !$canUseRiderRole)
        || !in_array($activeRole, ['CLB', 'CLP'], true) && $activeRole !== $primaryRole) {
        $activeRole = $primaryRole;
        $resetRole = database()->prepare('UPDATE auth_sessions SET active_role = ? WHERE id = ?');
        $resetRole->execute([$primaryRole, $user['session_id']]);
    }
    $user['role'] = $activeRole;
    $user['primary_role'] = $primaryRole;

    return $user;
}

function api_require_roles(array $allowed, ?array $user = null): array
{
    $user ??= api_user();
    if (!in_array($user['role'], $allowed, true)) {
        api_error('You are not authorized to perform this action.', 403);
    }

    return $user;
}

function api_require_permission(array $user, string $permission): void
{
    $query = database()->prepare(
        'SELECT 1 FROM role_permissions rp
         JOIN permissions p ON p.id = rp.permission_id
         WHERE rp.role_id = ? AND p.name = ? LIMIT 1'
    );
    $query->execute([$user['role_id'], $permission]);
    if (!$query->fetchColumn()) {
        api_error('You are not authorized to perform this action.', 403);
    }
}

function api_audit(array $user, string $action, string $entityType, ?int $entityId, array $details = []): void
{
    $query = database()->prepare(
        'INSERT INTO admin_audit_logs (actor_user_id, action, entity_type, entity_id, details)
         VALUES (?, ?, ?, ?, ?)'
    );
    $query->execute([
        $user['id'],
        $action,
        $entityType,
        $entityId,
        json_encode($details, JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR),
    ]);
}

function api_financial_audit(array $user, string $action, ?int $transactionId, array $details = []): void
{
    $query = database()->prepare(
        'INSERT INTO financial_audit_logs (actor_user_id, action, transaction_id, details)
         VALUES (?, ?, ?, ?)'
    );
    $query->execute([
        $user['id'],
        $action,
        $transactionId,
        json_encode($details, JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR),
    ]);
}

function api_json_response_for_database_error(Throwable $exception): never
{
    error_log($exception->__toString());
    api_error('The request could not be completed. Check the database configuration and server logs.', 500);
}

function api_public_user(array $user): array
{
    $photo = $user['photo_path'] ?? null;
    $relationships = api_user_relationships((int) $user['id']);
    $availableRoles = [];
    if (in_array($relationships['primary_role'], ['CLB', 'CLP'], true)) {
        $availableRoles[] = $relationships['primary_role'];
    }
    if ($relationships['commuter_profile']) {
        $availableRoles[] = 'CLB';
    }
    if ($relationships['rider_approval']['approved'] ?? false) {
        $availableRoles[] = 'CLP';
    }
    return [
        'id' => (int) $user['id'],
        'account_id' => str_pad((string) (int) $user['id'], 4, '0', STR_PAD_LEFT),
        'username' => $user['username'] ?? null,
        'email' => $user['email'],
        'role' => $user['role'],
        'available_roles' => array_values(array_unique($availableRoles)),
        'rider_registration_status' => $relationships['rider_registration_status'],
        'first_name' => $user['first_name'],
        'middle_name' => $user['middle_name'] ?? null,
        'last_name' => $user['last_name'],
        'birthdate' => $user['birthdate'] ?? null,
        'address' => $user['address'] ?? null,
        'phone' => $user['phone'] ?? null,
        'photo_path' => is_string($photo) && $photo !== '' ? $photo : null,
        'login_pin' => $user['login_pin'] ?? null,
        'debit_pin' => $user['debit_pin'] ?? null,
        'creator' => $relationships['creator'],
        'rider_approval' => $relationships['rider_approval'],
    ];
}

function api_user_relationships(int $userId): array
{
    $query = database()->prepare(
        'SELECT u.id, r.name AS role,
                c.id AS creator_id, c.first_name AS creator_first_name, c.last_name AS creator_last_name,
                c.email AS creator_email, cr.name AS creator_role,
                rp.approved_at AS rider_approved_at,
                cp.user_id AS commuter_profile_id,
                rra.status AS rider_registration_status,
                ap.id AS approver_id, ap.first_name AS approver_first_name,
                ap.last_name AS approver_last_name, ar.name AS approver_role
         FROM users u
         JOIN roles r ON r.id = u.role_id
         LEFT JOIN users c ON c.id = u.created_by
         LEFT JOIN roles cr ON cr.id = c.role_id
         LEFT JOIN rider_profiles rp ON rp.user_id = u.id
         LEFT JOIN commuter_profiles cp ON cp.user_id = u.id
         LEFT JOIN rider_registration_applications rra ON rra.user_id = u.id
         LEFT JOIN users ap ON ap.id = rp.approved_by
         LEFT JOIN roles ar ON ar.id = ap.role_id
         WHERE u.id = ? LIMIT 1'
    );
    $query->execute([$userId]);
    $row = $query->fetch();
    if (!$row) {
        return [
            'creator' => null,
            'rider_approval' => null,
            'primary_role' => null,
            'commuter_profile' => false,
            'rider_registration_status' => null,
        ];
    }

    $creator = $row['creator_id'] === null ? null : [
        'id' => (int) $row['creator_id'],
        'first_name' => $row['creator_first_name'],
        'last_name' => $row['creator_last_name'],
        'email' => $row['creator_email'],
        'role' => $row['creator_role'],
    ];
    $approver = $row['approver_id'] === null ? null : [
        'id' => (int) $row['approver_id'],
        'first_name' => $row['approver_first_name'],
        'last_name' => $row['approver_last_name'],
        'role' => $row['approver_role'],
    ];

    return [
        'creator' => $creator,
        'primary_role' => $row['role'],
        'commuter_profile' => $row['role'] === 'CLB' || $row['commuter_profile_id'] !== null,
        'rider_registration_status' => $row['rider_registration_status'],
        'rider_approval' => $row['rider_approved_at'] !== null || $row['role'] === 'CLP'
            ? [
                'approved' => $row['rider_approved_at'] !== null,
                'approved_at' => $row['rider_approved_at'],
                'approver' => $approver,
            ]
            : null,
    ];
}

function api_decode_profile_photo(
    mixed $value,
    string $label = 'Profile photo',
    int $maxBytes = 2 * 1024 * 1024
): ?array
{
    if ($value === null || $value === '') {
        return null;
    }
    if (!is_string($value)) {
        api_error('The ' . strtolower($label) . ' must be a base64 encoded image.');
    }

    $declaredMime = null;
    if (preg_match('#^data:image/(jpeg|png|webp);base64,#', $value, $matches)) {
        $declaredMime = $matches[1];
        $value = substr($value, strlen($matches[0]));
    }
    $binary = base64_decode($value, true);
    if ($binary === false || $binary === '') {
        api_error('The ' . strtolower($label) . ' is not valid base64 image data.');
    }
    if (strlen($binary) > $maxBytes) {
        api_error('The ' . strtolower($label) . ' must be ' . (int) round($maxBytes / (1024 * 1024)) . ' MB or smaller.');
    }

    $image = @getimagesizefromstring($binary);
    $extensions = [
        IMAGETYPE_JPEG => 'jpg',
        IMAGETYPE_PNG => 'png',
        IMAGETYPE_WEBP => 'webp',
    ];
    if ($image === false || !isset($extensions[$image[2]])) {
        api_error('The ' . strtolower($label) . ' must be a JPEG, PNG, or WebP image.');
    }
    $actualMime = $image[2] === IMAGETYPE_JPEG
        ? 'jpeg'
        : ($image[2] === IMAGETYPE_PNG ? 'png' : 'webp');
    if ($declaredMime !== null && $declaredMime !== $actualMime) {
        api_error('The ' . strtolower($label) . ' MIME type does not match its image contents.');
    }
    if ($image[0] < 16 || $image[1] < 16 || $image[0] > 4096 || $image[1] > 4096) {
        api_error(
            'The ' . strtolower($label) . ' must be between 16x16 and 4096x4096 pixels.'
        );
    }

    return ['binary' => $binary, 'extension' => $extensions[$image[2]]];
}

function api_uploads_root(): string
{
    if (function_exists('public_path')) {
        return public_path('api/uploads');
    }

    return dirname(__DIR__, 2) . '/public/api/uploads';
}

function api_store_profile_photo(
    string $binary,
    string $extension,
    string $folder = 'profiles',
    string $label = 'Profile photo'
): string {
    $directory = api_uploads_root() . '/' . $folder;
    if (!is_dir($directory) && !mkdir($directory, 0755, true) && !is_dir($directory)) {
        api_error($label . ' storage is unavailable.', 500);
    }
    $name = bin2hex(random_bytes(16)) . '.' . $extension;
    $path = $directory . '/' . $name;
    if (file_put_contents($path, $binary, LOCK_EX) === false) {
        api_error('Could not save the ' . strtolower($label) . '.', 500);
    }

    return 'uploads/' . $folder . '/' . $name;
}

function api_delete_profile_photo(?string $relativePath, string $folder = 'profiles'): void
{
    if ($relativePath === null || !str_starts_with($relativePath, 'uploads/' . $folder . '/')) {
        return;
    }
    $directory = realpath(api_uploads_root() . '/' . $folder);
    if ($directory === false) {
        return;
    }
    $file = realpath($directory . '/' . basename($relativePath));
    if ($file !== false && str_starts_with($file, $directory . DIRECTORY_SEPARATOR)) {
        @unlink($file);
    }
}

function api_set_user_photo(array $user, string $binary, string $extension): string
{
    $photoPath = api_store_profile_photo($binary, $extension);
    $previous = null;
    try {
        $query = database()->prepare('SELECT photo_path FROM users WHERE id = ?');
        $query->execute([(int) $user['id']]);
        $previous = $query->fetchColumn();
        $update = database()->prepare('UPDATE users SET photo_path = ? WHERE id = ?');
        $update->execute([$photoPath, (int) $user['id']]);
    } catch (Throwable $exception) {
        api_delete_profile_photo($photoPath);
        throw $exception;
    }
    api_delete_profile_photo(is_string($previous) ? $previous : null);

    return $photoPath;
}

/** Shared tones the operator drops into uploads/ringtones. */
const API_RINGTONE_LIBRARY_FOLDER = 'ringtones';
/** Event cues the operator drops into uploads/notice-sounds. */
const API_NOTICE_SOUND_FOLDER = 'notice-sounds';
/** A Rider's own tone, one per Rider, never shared. */
const API_RINGTONE_UPLOAD_FOLDER = 'rider-ringtones';
/** A user's own success and cancellation/error tones, never shared. */
const API_NOTICE_SOUND_UPLOAD_FOLDER = 'notice-sound-preferences';
const API_RINGTONE_MAX_BYTES = 2 * 1024 * 1024;

function api_ringtone_directory(string $folder): string
{
    $directory = api_uploads_root() . '/' . $folder;
    if (!is_dir($directory) && !mkdir($directory, 0755, true) && !is_dir($directory)) {
        api_error('Ringtone storage is unavailable.', 500);
    }

    return $directory;
}

/**
 * The container the bytes really are, read from their magic numbers. The
 * extension stored on disk comes from this instead of from whatever the upload
 * claimed, so a file can only ever be served as the kind of thing it is.
 */
function api_sniff_audio(string $binary): ?string
{
    if (str_starts_with($binary, 'ID3')) {
        return 'mp3';
    }
    if (strlen($binary) >= 12 && substr($binary, 8, 4) === 'WAVE') {
        return 'wav';
    }
    if (str_starts_with($binary, 'OggS')) {
        return 'ogg';
    }
    if (strlen($binary) >= 12 && substr($binary, 4, 4) === 'ftyp') {
        return 'm4a';
    }
    if (str_starts_with($binary, "\x1a\x45\xdf\xa3")) {
        return 'webm';
    }
    // MPEG frame sync: 0xFF followed by a 11x reserved bit and 011/10x layer.
    if (strlen($binary) >= 2 && ord($binary[0]) === 0xFF && (ord($binary[1]) & 0xE0) === 0xE0) {
        return 'mp3';
    }

    return null;
}

function api_decode_ringtone(mixed $value): ?array
{
    if ($value === null || $value === '') {
        return null;
    }
    if (!is_string($value)) {
        api_error('The ringtone must be a base64 encoded audio file.');
    }

    if (preg_match('#^data:[\w.+-]+/[\w.+-]+;base64,#', $value, $matches)) {
        $value = substr($value, strlen($matches[0]));
    }
    $binary = base64_decode($value, true);
    if ($binary === false || $binary === '') {
        api_error('The ringtone is not valid base64 audio data.');
    }
    if (strlen($binary) > API_RINGTONE_MAX_BYTES) {
        api_error('The ringtone must be 2 MB or smaller.');
    }

    $extension = api_sniff_audio($binary);
    if ($extension === null) {
        api_error('The ringtone must be an MP3, WAV, OGG, M4A, or WebM audio file.');
    }

    return ['binary' => $binary, 'extension' => $extension];
}

/**
 * Whatever is currently sitting in the built-in folder. Listing the directory
 * rather than hard-coding a set is the point: a new tone becomes available to
 * every Rider the moment the file is dropped in, with no rebuild.
 */
function api_list_builtin_ringtones(): array
{
    $directory = api_ringtone_directory(API_RINGTONE_LIBRARY_FOLDER);
    $allowed = ['mp3', 'wav', 'ogg', 'm4a', 'webm'];
    $tones = [];
    $entries = scandir($directory);
    if ($entries === false) {
        return $tones;
    }

    foreach ($entries as $entry) {
        if ($entry === '.' || $entry === '..' || str_starts_with($entry, '.')) {
            continue;
        }
        $file = $directory . '/' . $entry;
        if (!is_file($file) || !is_readable($file)) {
            continue;
        }
        $extension = strtolower(pathinfo($entry, PATHINFO_EXTENSION));
        if (!in_array($extension, $allowed, true)) {
            continue;
        }
        $label = trim(str_replace(['_', '-'], ' ', pathinfo($entry, PATHINFO_FILENAME)));
        $tones[] = [
            'label' => $label === '' ? $entry : $label,
            'path' => 'uploads/' . API_RINGTONE_LIBRARY_FOLDER . '/' . $entry,
            'bytes' => (int) filesize($file),
        ];
    }
    usort($tones, static fn (array $a, array $b): int => strcasecmp($a['label'], $b['label']));

    return $tones;
}

/**
 * The points-event cues the dashboards play: one file per event, named
 * topup-success or topup-revert, in any of the accepted audio formats.
 * Listing the directory keeps the drop-in rule of the ringtone library — a
 * file added or replaced on the server is heard on the next inbox poll,
 * with no rebuild. A missing file is null, and the popup still announces
 * the event without a sound.
 */
function api_notice_sounds(): array
{
    $directory = api_ringtone_directory(API_NOTICE_SOUND_FOLDER);
    $allowed = ['mp3', 'wav', 'ogg', 'm4a', 'webm'];
    $sounds = [
        'success' => null,
        'revert' => null,
        'message' => null,
        'scheduled_reminder' => null,
    ];
    $entries = scandir($directory);
    if ($entries === false) {
        return $sounds;
    }

    foreach ($entries as $entry) {
        if ($entry === '.' || $entry === '..' || str_starts_with($entry, '.')) {
            continue;
        }
        $file = $directory . '/' . $entry;
        if (!is_file($file) || !is_readable($file)) {
            continue;
        }
        $extension = strtolower(pathinfo($entry, PATHINFO_EXTENSION));
        if (!in_array($extension, $allowed, true)) {
            continue;
        }
        // Read the name before the first dot, so a clip uploaded with a doubled
        // extension (topup-success.mp3.mp3) still reads as topup-success. Both
        // the ride and top-up events share the same two cues.
        $base = strtolower(explode('.', $entry)[0]);
        $event = match ($base) {
            'topup-success', 'ride-success', 'success' => 'success',
            'topup-revert', 'ride-revert', 'ride-cancel', 'ride-error',
            'revert', 'cancel', 'error' => 'revert',
            'message', 'new-message', 'chat-message' => 'message',
            'scheduled-reminder', 'ride-reminder', 'pickup-reminder' => 'scheduled_reminder',
            default => null,
        };
        if ($event === null || $sounds[$event] !== null) {
            continue;
        }
        $sounds[$event] = 'uploads/' . API_NOTICE_SOUND_FOLDER . '/' . $entry;
    }

    return $sounds;
}
