<?php
declare(strict_types=1);

require_once __DIR__ . '/bootstrap.php';

function api_admin_registration_status(): never
{
    api_method('GET');
    $hasCeo = database()->query(
        "SELECT EXISTS(
           SELECT 1 FROM users u JOIN roles r ON r.id = u.role_id WHERE r.name = 'CEO'
         )"
    )->fetchColumn();
    api_response(['available' => !(bool) $hasCeo]);
}

function api_register_admin(): never
{
    api_method('POST');
    $contentType = strtolower((string) ($_SERVER['CONTENT_TYPE'] ?? ''));
    $isMultipart = str_contains($contentType, 'multipart/form-data');
    $input = $isMultipart ? $_POST : api_input();
    $username = strtolower(api_required_string($input, 'username', 32));
    if (!preg_match('/^[a-z][a-z0-9._-]{2,31}$/D', $username)) {
        api_error('Username must be 3 to 32 characters and start with a letter. Use only letters, numbers, dots, underscores, or hyphens.');
    }
    $email = strtolower(api_required_string($input, 'email', 190));
    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        api_error('A valid email address is required.');
    }
    $username = isset($input['username']) && is_string($input['username'])
        ? strtolower(trim($input['username']))
        : null;
    if ($username === '') {
        $username = null;
    }
    if ($username !== null && !preg_match('/^[a-z][a-z0-9._-]{2,31}$/D', $username)) {
        api_error('Username must be 3 to 32 characters and start with a letter. Use only letters, numbers, dots, underscores, or hyphens.');
    }
    $firstName = api_required_string($input, 'first_name', 80);
    $lastName = api_required_string($input, 'last_name', 80);
    $password = $input['password'] ?? null;
    if (!is_string($password) || strlen($password) < 6 || strlen($password) > 200) {
        api_error('Password must contain between 6 and 200 characters.');
    }

    $uploadedPhotoPath = null;
    if (isset($_FILES['photo']) && ($_FILES['photo']['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_NO_FILE) {
        $photoFile = $_FILES['photo'];
        if (($photoFile['error'] ?? UPLOAD_ERR_OK) !== UPLOAD_ERR_OK || !is_uploaded_file((string) ($photoFile['tmp_name'] ?? ''))) {
            api_error('Please upload a valid JPG, JPEG, or PNG photo.');
        }
        $originalName = strtolower((string) ($photoFile['name'] ?? ''));
        if (str_contains($originalName, '.php') || !preg_match('/\.(jpe?g|png)$/', $originalName)) {
            api_error('Only JPG, JPEG, and PNG images are allowed.');
        }
        if ((int) ($photoFile['size'] ?? 0) > 5 * 1024 * 1024) {
            api_error('Photo must be 5 MB or smaller.');
        }
        $binary = @file_get_contents((string) $photoFile['tmp_name']);
        if (!is_string($binary) || $binary === '') {
            api_error('Could not read the uploaded photo.');
        }
        $finfo = finfo_open(FILEINFO_MIME_TYPE);
        $mime = $finfo ? finfo_buffer($finfo, $binary) : false;
        if ($finfo) {
            finfo_close($finfo);
        }
        $imgInfo = @getimagesizefromstring($binary);
        $imgType = is_array($imgInfo) ? ($imgInfo[2] ?? null) : null;
        if ($mime === 'image/jpeg' && $imgType === IMAGETYPE_JPEG) {
            $ext = 'jpg';
        } elseif ($mime === 'image/png' && $imgType === IMAGETYPE_PNG) {
            $ext = 'png';
        } else {
            api_error('Only genuine JPG, JPEG, or PNG images are allowed.');
        }
        $uploadedPhotoPath = api_store_profile_photo($binary, $ext);
    }

    $db = database();
    $db->beginTransaction();
    try {
        $roleQuery = $db->prepare('SELECT id FROM roles WHERE name = ? FOR UPDATE');
        $roleQuery->execute(['CEO']);
        $roleId = $roleQuery->fetchColumn();
        if (!$roleId) {
            throw new RuntimeException('Configured CEO role is missing from the database.');
        }

        $ceoQuery = $db->prepare(
            'SELECT id FROM users WHERE role_id = ? ORDER BY id LIMIT 1'
        );
        $ceoQuery->execute([(int) $roleId]);
        $existingCeo = $ceoQuery->fetchColumn();
        if ($existingCeo) {
            $db->commit();
            api_error('The initial administrator has already been registered.', 409);
        }

        $loginPin = api_generate_six_digit_pin();
        $debitPin = api_generate_six_digit_pin();
        $insertUser = $db->prepare(
            "INSERT INTO users
             (role_id, username, email, photo_path, password_hash, login_pin_hash, debit_pin_hash, login_pin, debit_pin,
              first_name, last_name, status, email_verified_at)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'Active', UTC_TIMESTAMP())"
        );
        $insertUser->execute([
            (int) $roleId,
            $username,
            $email,
            $uploadedPhotoPath,
            password_hash($password, PASSWORD_DEFAULT),
            password_hash($loginPin, PASSWORD_DEFAULT),
            password_hash($debitPin, PASSWORD_DEFAULT),
            $loginPin,
            $debitPin,
            $firstName,
            $lastName,
        ]);
        $userId = (int) $db->lastInsertId();

        $token = bin2hex(random_bytes(32));
        $expiry = gmdate('Y-m-d H:i:s', time() + API_SESSION_HOURS * 3600);
        $session = $db->prepare(
            'INSERT INTO auth_sessions (user_id, token_hash, expires_at) VALUES (?, ?, ?)'
        );
        $session->execute([$userId, hash('sha256', $token), $expiry]);

        $db->commit();
    } catch (PDOException $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        api_delete_profile_photo($uploadedPhotoPath);
        if ($exception->getCode() === '23000') {
            api_error('An account with this email or username already exists.', 409);
        }
        throw $exception;
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        api_delete_profile_photo($uploadedPhotoPath);
        throw $exception;
    }

    api_response([
        'token' => $token,
        'expires_at' => $expiry,
        'user' => [
            'id' => $userId,
            'username' => $username,
            'email' => $email,
            'first_name' => $firstName,
            'last_name' => $lastName,
            'role' => 'CEO',
            'status' => 'Active',
        ],
    ], 201);
}

function api_login(): never
{
    api_method('POST');
    $input = api_input();
    $identity = strtolower(trim((string) ($input['username'] ?? $input['email'] ?? '')));
    $password = $input['password'] ?? null;
    $portalRole = $input['portal_role'] ?? null;
    $allowedPortalRoles = ['CEO', 'AXMA', 'AEX', 'NAV', 'BCS', 'BNK', 'CLP', 'CLB'];
    if (!is_string($portalRole) || !in_array($portalRole, $allowedPortalRoles, true)) {
        api_error('Invalid sign-in credentials.', 401);
    }
    $accountId = $input['account_id'] ?? null;
    $loginPin = $input['login_pin'] ?? null;
    $credential = is_string($loginPin) && $loginPin !== '' ? $loginPin : (is_string($password) ? $password : '');
    $hasAccountId = is_string($accountId)
        && preg_match('/^\d{4,20}$/D', trim($accountId))
        && (int) trim($accountId) > 0;
    $pinLogin = $hasAccountId
        && is_string($credential)
        && preg_match('/^\d{6}$/D', $credential);
    if (!$hasAccountId && (!filter_var($identity, FILTER_VALIDATE_EMAIL)
        && !preg_match('/^[a-z][a-z0-9._-]{2,31}$/D', $identity))) {
        api_error('Invalid sign-in credentials.', 401);
    }
    if ($credential === '') {
        api_error('Invalid sign-in credentials.', 401);
    }

    $db = database();
    $identityHash = hash(
        'sha256',
        $hasAccountId ? 'account-id:'.(int) trim((string) $accountId)
            : (filter_var($identity, FILTER_VALIDATE_EMAIL) ? 'email:' : 'username:').$identity,
    );
    $ipHash = hash('sha256', $_SERVER['REMOTE_ADDR'] ?? 'unknown');
    $attempts = $db->prepare(
        'SELECT COUNT(*) FROM auth_login_attempts
         WHERE identity_hash = ? AND ip_hash = ? AND succeeded = 0
           AND attempted_at > UTC_TIMESTAMP() - INTERVAL 15 MINUTE'
    );
    $attempts->execute([$identityHash, $ipHash]);
    if ((int) $attempts->fetchColumn() >= 10) {
        api_error('Too many sign-in attempts. Try again in 15 minutes.', 429);
    }
    $ipAttempts = $db->prepare(
        'SELECT COUNT(*) FROM auth_login_attempts
         WHERE ip_hash = ? AND succeeded = 0
           AND attempted_at > UTC_TIMESTAMP() - INTERVAL 15 MINUTE'
    );
    $ipAttempts->execute([$ipHash]);
    if ((int) $ipAttempts->fetchColumn() >= 60) {
        api_error('Too many sign-in attempts from this network. Try again in 15 minutes.', 429);
    }

    $query = $db->prepare(
        'SELECT u.id, u.role_id, u.email, u.first_name, u.last_name, u.photo_path, u.password_hash,
                u.login_pin_hash, u.login_pin, u.debit_pin,
                u.status, r.name AS role, rp.approved_at AS rider_approved_at,
                cp.user_id AS commuter_profile_id
         FROM users u
         JOIN roles r ON r.id = u.role_id
         LEFT JOIN rider_profiles rp ON rp.user_id = u.id
         LEFT JOIN commuter_profiles cp ON cp.user_id = u.id
            WHERE '.($hasAccountId ? 'u.id = ?' : '(u.email = ? OR u.username = ?)').' LIMIT 1'
    );
    $query->execute($hasAccountId ? [(int) trim((string) $accountId)] : [$identity, $identity]);
    $user = $query->fetch();
    $pinMatches = preg_match('/^\d{6}$/D', $credential)
        && is_string($user['login_pin_hash'] ?? null)
        && password_verify($credential, $user['login_pin_hash']);
    $passwordMatches = is_string($user['password_hash'] ?? null)
        && password_verify($credential, $user['password_hash']);
    $valid = $user && ($pinMatches || $passwordMatches);
    $roleMatches = !$valid
        || $user['role'] === $portalRole
        || ($portalRole === 'CLB'
            && ($user['role'] === 'CLB' || $user['commuter_profile_id'] !== null))
        || ($portalRole === 'CLP' && $user['rider_approved_at'] !== null);
    $recordAttempt = $db->prepare(
        'INSERT INTO auth_login_attempts (identity_hash, ip_hash, succeeded) VALUES (?, ?, ?)'
    );
    $recordAttempt->execute([$identityHash, $ipHash, $valid && $roleMatches ? 1 : 0]);

    if (!$valid) {
        api_error('Invalid sign-in credentials, or the account is not active.', 401);
    }
    if (!$roleMatches) {
        api_error('Role does not match the selected portal.', 403);
    }

    if ($user['status'] === 'Pending' && $user['role'] === 'CLB') {
        $activate = $db->prepare(
            "UPDATE users SET status = 'Active',
                    email_verified_at = COALESCE(email_verified_at, UTC_TIMESTAMP())
             WHERE id = ?"
        );
        $activate->execute([(int) $user['id']]);
        $user['status'] = 'Active';
    }
    if ($user['status'] !== 'Active') {
        $message = $user['status'] === 'Pending'
            ? 'This account is waiting for NAV approval.'
            : 'This account is not active.';
        api_error($message, 403);
    }
    if ($portalRole === 'CLP' && $user['rider_approved_at'] === null) {
        api_error('This Rider account is waiting for NAV approval.', 403);
    }
    if ($portalRole === 'CLB'
        && $user['role'] !== 'CLB'
        && $user['commuter_profile_id'] === null) {
        api_error('This account does not have a Commuter dashboard.', 403);
    }

    $token = bin2hex(random_bytes(32));
    $expiry = gmdate('Y-m-d H:i:s', time() + API_SESSION_HOURS * 3600);
    $createSession = $db->prepare(
        'INSERT INTO auth_sessions (user_id, active_role, token_hash, expires_at) VALUES (?, ?, ?, ?)'
    );
    $createSession->execute([
        (int) $user['id'],
        $portalRole,
        hash('sha256', $token),
        $expiry,
    ]);
    $user['role'] = $portalRole;

    api_response([
        'token' => $token,
        'expires_at' => $expiry,
        'user' => api_public_user($user),
    ]);
}

function api_ibs_apps_request(string $method, string $url, array $headers = [], ?array $jsonBody = null): array
{
    $ch = curl_init($url);
    if ($ch === false) {
        api_error('Could not connect to ibs-apps.com.', 502);
    }
    $headerLines = array_merge(['Accept: application/json'], $headers);
    $options = [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_FOLLOWLOCATION => true,
        CURLOPT_TIMEOUT => 12,
        CURLOPT_CONNECTTIMEOUT => 6,
        CURLOPT_CUSTOMREQUEST => $method,
    ];
    if ($jsonBody !== null) {
        $headerLines[] = 'Content-Type: application/json';
        $options[CURLOPT_POSTFIELDS] = json_encode($jsonBody, JSON_THROW_ON_ERROR);
    }
    $options[CURLOPT_HTTPHEADER] = $headerLines;
    curl_setopt_array($ch, $options);
    $raw = curl_exec($ch);
    $status = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $curlError = curl_error($ch);
    curl_close($ch);
    if ($raw === false) {
        api_error('Could not reach ibs-apps.com: ' . ($curlError ?: 'connection failed'), 502);
    }
    $decoded = json_decode((string) $raw, true);
    return [$status, is_array($decoded) ? $decoded : []];
}

function api_ac_login(): never
{
    api_method('POST');
    $input = api_input();
    $portalRole = $input['portal_role'] ?? 'CLB';
    if (!is_string($portalRole) || !in_array($portalRole, ['CLB', 'CLP'], true)) {
        $portalRole = 'CLB';
    }

    $sanctumToken = trim((string) ($input['sanctum_token'] ?? ''));
    $identifier = trim((string) ($input['email'] ?? $input['username'] ?? $input['identifier'] ?? ''));
    $password = (string) ($input['password'] ?? '');
    if ($sanctumToken === '' && ($identifier === '' || $password === '')) {
        api_error('Enter your ibs-apps.com email/username and password, or provide a Sanctum token.', 422);
    }

    $baseUrl = rtrim((string) (env('IBS_APPS_BASE_URL') ?: 'https://ibs-apps.com'), '/');
    $remoteUser = null;
    $remoteToken = $sanctumToken;

    if ($remoteToken === '') {
        $loginPayload = [
            'username' => $identifier,
            'password' => $password,
        ];
        [$loginStatus, $loginData] = api_ibs_apps_request(
            'POST',
            $baseUrl . '/api/v2/mobile/login',
            [],
            $loginPayload
        );
        if ($loginStatus === 401 || $loginStatus === 422) {
            $msg = is_string($loginData['message'] ?? null) ? $loginData['message'] : 'Invalid ibs-apps.com credentials.';
            api_error($msg, 401);
        }
        if ($loginStatus === 403) {
            api_error('ibs-apps.com blocked the request (403). Ensure Cloudflare allows /api/v2/* requests.', 502);
        }
        if ($loginStatus < 200 || $loginStatus >= 300) {
            $msg = is_string($loginData['message'] ?? null) ? $loginData['message'] : "ibs-apps.com sign-in failed ({$loginStatus}).";
            api_error($msg, 502);
        }
        $remoteToken = (string) ($loginData['access_token']
            ?? $loginData['token']
            ?? ($loginData['data']['access_token'] ?? ''));
    }

    if ($remoteUser === null && $remoteToken !== '') {
        [$userStatus, $userData] = api_ibs_apps_request(
            'GET',
            $baseUrl . '/api/v2/mobile/customer',
            ['Authorization: Bearer ' . $remoteToken]
        );
        if ($userStatus === 401 || $userStatus === 403) {
            api_error('The ibs-apps.com Sanctum token is invalid, expired, or blocked.', 401);
        }
        if ($userStatus < 200 || $userStatus >= 300) {
            api_error("Could not fetch customer details from ibs-apps.com ({$userStatus}).", 502);
        }
        $remoteUser = isset($userData['customer']) && is_array($userData['customer'])
            ? $userData['customer']
            : (isset($userData['user']) && is_array($userData['user']) ? $userData['user'] : $userData);
    }

    if (!is_array($remoteUser) || empty($remoteUser)) {
        api_error('ibs-apps.com did not return account details.', 502);
    }

    $fullName = trim((string) ($remoteUser['name'] ?? ''));
    $firstName = trim((string) ($remoteUser['first_name'] ?? ''));
    $lastName = trim((string) ($remoteUser['last_name'] ?? ''));
    if ($firstName === '' && $fullName !== '') {
        $parts = preg_split('/\s+/', $fullName) ?: [];
        $firstName = (string) ($parts[0] ?? 'User');
        if ($lastName === '') {
            $lastName = count($parts) > 1 ? implode(' ', array_slice($parts, 1)) : 'Account';
        }
    }
    if ($firstName === '') {
        $firstName = 'A&C';
    }
    if ($lastName === '') {
        $lastName = 'User';
    }
    $firstName = substr($firstName, 0, 80);
    $lastName = substr($lastName, 0, 80);

    $rawEmail = strtolower(trim((string) ($remoteUser['email'] ?? '')));
    if ($rawEmail === '' && str_contains($identifier, '@')) {
        $rawEmail = strtolower($identifier);
    }
    $rawUsername = trim((string) ($remoteUser['username'] ?? ''));
    if ($rawUsername === '' && $rawEmail !== '') {
        $rawUsername = strstr($rawEmail, '@', true) ?: '';
    }
    if ($rawUsername === '' && $identifier !== '') {
        $rawUsername = str_contains($identifier, '@') ? (strstr($identifier, '@', true) ?: '') : $identifier;
    }
    $cleanUsername = preg_replace('/[^A-Za-z0-9._-]/', '', $rawUsername) ?: 'acuser';
    if (!preg_match('/^[A-Za-z]/', $cleanUsername)) {
        $cleanUsername = 'u' . $cleanUsername;
    }
    $cleanUsername = substr($cleanUsername, 0, 28);
    if (strlen($cleanUsername) < 3) {
        $cleanUsername = str_pad($cleanUsername, 3, '0');
    }
    $email = $rawEmail !== '' ? $rawEmail : ($cleanUsername . '@users.ibs-apps.com');
    $phone = trim((string) ($remoteUser['phone'] ?? '')) ?: null;

    $db = database();
    $lookup = $db->prepare(
        "SELECT u.id, u.role_id, r.name AS role, u.username, u.email, u.first_name, u.middle_name, u.last_name,
                u.birthdate, u.address, u.phone, u.photo_path, u.status, u.login_pin, u.debit_pin,
                rp.approved_at AS rider_approved_at,
                cp.user_id AS commuter_profile_id
         FROM users u
         JOIN roles r ON r.id = u.role_id
         LEFT JOIN rider_profiles rp ON rp.user_id = u.id
         LEFT JOIN commuter_profiles cp ON cp.user_id = u.id
         WHERE u.email = ? OR (u.username IS NOT NULL AND u.username = ?)
         LIMIT 1"
    );
    $lookup->execute([$email, $cleanUsername]);
    $user = $lookup->fetch();

    $createdCredentials = null;
    if (!$user) {
        $roleQuery = $db->prepare('SELECT id FROM roles WHERE name = ? LIMIT 1');
        $roleQuery->execute(['CLB']);
        $clbRoleId = $roleQuery->fetchColumn();
        if (!$clbRoleId) {
            throw new RuntimeException('Configured CLB role is missing from the database.');
        }

        $candidateUsername = $cleanUsername;
        $suffix = 1;
        while (true) {
            $checkUser = $db->prepare('SELECT 1 FROM users WHERE username = ? LIMIT 1');
            $checkUser->execute([$candidateUsername]);
            if (!$checkUser->fetchColumn()) {
                break;
            }
            $suffix++;
            $candidateUsername = substr($cleanUsername, 0, 26) . $suffix;
        }

        $loginPin = api_generate_pin();
        $debitPin = api_generate_pin();
        $randomPassword = bin2hex(random_bytes(16));

        $db->beginTransaction();
        try {
            $insert = $db->prepare(
                'INSERT INTO users
                   (role_id, username, email, phone, password_hash,
                    login_pin_hash, debit_pin_hash, login_pin, debit_pin,
                    first_name, last_name, status, email_verified_at)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, UTC_TIMESTAMP())'
            );
            $insert->execute([
                $clbRoleId,
                $candidateUsername,
                $email,
                $phone,
                password_hash($randomPassword, PASSWORD_DEFAULT),
                password_hash($loginPin, PASSWORD_DEFAULT),
                password_hash($debitPin, PASSWORD_DEFAULT),
                $loginPin,
                $debitPin,
                $firstName,
                $lastName,
                'Active',
            ]);
            $userId = (int) $db->lastInsertId();
            $db->prepare('INSERT INTO commuter_profiles (user_id) VALUES (?)')->execute([$userId]);
            $db->commit();
        } catch (Throwable $e) {
            if ($db->inTransaction()) {
                $db->rollBack();
            }
            throw $e;
        }

        $createdCredentials = [
            'account_id' => str_pad((string) $userId, 4, '0', STR_PAD_LEFT),
            'login_pin' => $loginPin,
            'debit_pin' => $debitPin,
        ];
        $lookup->execute([$email, $candidateUsername]);
        $user = $lookup->fetch();
    } else {
        if ($user['status'] !== 'Active') {
            api_error($user['status'] === 'Pending' ? 'This account is waiting for NAV approval.' : 'This account is not active.', 403);
        }
        $updates = [];
        $params = [];
        if ($firstName !== '' && $user['first_name'] !== $firstName) {
            $updates[] = 'first_name = ?';
            $params[] = $firstName;
            $user['first_name'] = $firstName;
        }
        if ($lastName !== '' && $user['last_name'] !== $lastName) {
            $updates[] = 'last_name = ?';
            $params[] = $lastName;
            $user['last_name'] = $lastName;
        }
        if (empty($user['login_pin']) || empty($user['debit_pin'])) {
            $loginPin = !empty($user['login_pin']) ? (string) $user['login_pin'] : api_generate_pin();
            $debitPin = !empty($user['debit_pin']) ? (string) $user['debit_pin'] : api_generate_pin();
            $updates[] = 'login_pin = ?';
            $params[] = $loginPin;
            $updates[] = 'login_pin_hash = ?';
            $params[] = password_hash($loginPin, PASSWORD_DEFAULT);
            $updates[] = 'debit_pin = ?';
            $params[] = $debitPin;
            $updates[] = 'debit_pin_hash = ?';
            $params[] = password_hash($debitPin, PASSWORD_DEFAULT);
            $createdCredentials = [
                'account_id' => str_pad((string) (int) $user['id'], 4, '0', STR_PAD_LEFT),
                'login_pin' => $loginPin,
                'debit_pin' => $debitPin,
            ];
        }
        if ($updates) {
            $params[] = (int) $user['id'];
            $db->prepare('UPDATE users SET ' . implode(', ', $updates) . ' WHERE id = ?')->execute($params);
        }
    }

    if ($portalRole === 'CLP' && $user['rider_approved_at'] === null) {
        api_error('This Rider account is waiting for NAV approval.', 403);
    }
    if ($portalRole === 'CLB' && $user['role'] !== 'CLB' && $user['commuter_profile_id'] === null) {
        api_error('This account does not have a Commuter dashboard.', 403);
    }

    $token = bin2hex(random_bytes(32));
    $expiry = gmdate('Y-m-d H:i:s', time() + API_SESSION_HOURS * 3600);
    $db->prepare('INSERT INTO auth_sessions (user_id, active_role, token_hash, expires_at) VALUES (?, ?, ?, ?)')
        ->execute([(int) $user['id'], $portalRole, hash('sha256', $token), $expiry]);
    $user['role'] = $portalRole;

    api_response([
        'token' => $token,
        'expires_at' => $expiry,
        'user' => api_public_user($user),
        'created_credentials' => $createdCredentials,
        'ac_token' => $remoteToken !== '' ? $remoteToken : null,
    ]);
}

function api_logout(?array $actor = null): never
{
    api_method('POST');
    $user = $actor ?? api_user();
    $db = database();
    $query = $db->prepare('UPDATE auth_sessions SET revoked_at = UTC_TIMESTAMP() WHERE id = ?');
    $query->execute([$user['session_id']]);
    $db->prepare('UPDATE rider_profiles SET online = 0, available = 0 WHERE user_id = ?')
        ->execute([(int) $user['id']]);
    if (($user['role'] ?? null) === 'CLB') {
        $clearLocation = $db->prepare('DELETE FROM current_locations WHERE user_id = ?');
        $clearLocation->execute([(int) $user['id']]);
    }
    api_response(['message' => 'Signed out.']);
}

function api_current_user(array $actor): never
{
    api_method('GET');
    api_response(['user' => api_public_user($actor)]);
}

function api_switch_account_role(array $actor): never
{
    api_method('POST');
    $input = api_input();
    $targetRole = $input['role'] ?? null;
    if (!is_string($targetRole) || !in_array($targetRole, ['CLB', 'CLP'], true)) {
        api_error('Choose a valid account role.');
    }

    $primaryRole = $actor['primary_role'] ?? $actor['role'];
    if ($targetRole === 'CLP') {
        $rider = database()->prepare(
            'SELECT approved_at FROM rider_profiles WHERE user_id = ?'
        );
        $rider->execute([(int) $actor['id']]);
        $approvedAt = $rider->fetchColumn();
        if ($approvedAt === false || $approvedAt === null) {
            api_error('NAV approval is required before switching to the Rider dashboard.', 403);
        }
    } elseif ($primaryRole !== 'CLB') {
        $commuter = database()->prepare(
            'SELECT 1 FROM commuter_profiles WHERE user_id = ? LIMIT 1'
        );
        $commuter->execute([(int) $actor['id']]);
        if (!$commuter->fetchColumn()) {
            api_error('This account does not have a Commuter dashboard.', 403);
        }
    }

    if ($targetRole === 'CLB') {
        $offline = database()->prepare(
            'UPDATE rider_profiles
             SET online = 0, available = 0
             WHERE user_id = ?'
        );
        $offline->execute([(int) $actor['id']]);
    }

    $update = database()->prepare(
        'UPDATE auth_sessions SET active_role = ? WHERE id = ? AND user_id = ?'
    );
    $update->execute([$targetRole, $actor['session_id'], $actor['id']]);
    if ($targetRole === 'CLP') {
        api_audit($actor, 'account.role.switched_to_rider', 'user', (int) $actor['id']);
    }
    $actor['role'] = $targetRole;
    api_response(['user' => api_public_user($actor)]);
}

function api_rider_registration_options(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLB'], $actor);
    if (($actor['primary_role'] ?? '') !== 'CLB') {
        api_error('Only a Commuter account can apply to become a Rider.', 403);
    }

    $types = database()->query(
        'SELECT name FROM vehicle_types ORDER BY sort_order, name'
    )->fetchAll(PDO::FETCH_COLUMN);
    api_response([
        'vehicle_types' => $types,
        'primary_services' => ['Motor Taxi', 'Car Taxi', 'Delivery', 'Errand', 'Moving'],
    ]);
}

function api_find_rider_by_debit_pin(string $debitPin, int $excludeUserId): ?array
{
    if (!preg_match('/^\d{6}$/D', $debitPin)) {
        return null;
    }
    $db = database();
    $baseSql = "SELECT u.id, u.first_name, u.middle_name, u.last_name, u.phone, u.debit_pin_hash
                FROM users u
                JOIN roles r ON r.id = u.role_id
                LEFT JOIN rider_profiles rp ON rp.user_id = u.id
                WHERE u.status = 'Active'
                  AND u.id <> ?
                  AND (r.name = 'CLP' OR rp.approved_at IS NOT NULL)";
    $direct = $db->prepare($baseSql . ' AND u.debit_pin = ? LIMIT 1');
    $direct->execute([$excludeUserId, $debitPin]);
    $match = $direct->fetch();
    if (!$match) {
        $hashed = $db->prepare($baseSql . ' AND u.debit_pin IS NULL AND u.debit_pin_hash IS NOT NULL');
        $hashed->execute([$excludeUserId]);
        foreach ($hashed->fetchAll() as $candidate) {
            if (is_string($candidate['debit_pin_hash'] ?? null)
                && password_verify($debitPin, $candidate['debit_pin_hash'])) {
                $match = $candidate;
                break;
            }
        }
    }
    if (!$match) {
        return null;
    }
    $fullName = trim(implode(' ', array_filter([
        $match['first_name'] ?? '',
        $match['middle_name'] ?? '',
        $match['last_name'] ?? '',
    ], static fn ($part): bool => is_string($part) && trim($part) !== '')));
    return [
        'user_id' => (int) $match['id'],
        'account_id' => str_pad((string) (int) $match['id'], 4, '0', STR_PAD_LEFT),
        'name' => $fullName,
        'phone' => $match['phone'] ?? null,
    ];
}

function api_lookup_rider_referral(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLB'], $actor);
    $pin = trim((string) ($_GET['debit_pin'] ?? ''));
    if (!preg_match('/^\d{6}$/D', $pin)) {
        api_error('Enter a valid 6-digit Rider Debit PIN.', 422);
    }
    $rider = api_find_rider_by_debit_pin($pin, (int) $actor['id']);
    if ($rider === null) {
        api_error('No active Rider found with that Debit PIN.', 404);
    }
    api_response(['rider' => $rider]);
}

function api_get_rider_registration(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLB'], $actor);
    if (($actor['primary_role'] ?? '') !== 'CLB') {
        api_error('Only a Commuter account can view this Rider application.', 403);
    }
    $query = database()->prepare(
        "SELECT a.status, a.resubmit_phase, a.decline_reason, a.application_address, a.application_age, a.application_phone,
                a.facebook_name, a.facebook_link, a.referral_debit_pin,
                NULLIF(TRIM(CONCAT_WS(' ', ref.first_name, ref.middle_name, ref.last_name)), '') AS referral_rider_name,
                ref.phone AS referral_rider_phone,
                a.vehicle_type,
                a.vehicle_make, a.vehicle_model, a.year_model,
                a.plate_number, a.registration_valid_until, a.drivers_license_number,
                a.drivers_license_valid_until, a.franchise_number, a.franchise_valid_until,
                a.primary_service, a.secondary_services, a.passenger_count, a.fare_type,
                a.photo_front_path, a.photo_left_path, a.photo_right_path, a.photo_back_path,
                a.reviewed_at
         FROM rider_registration_applications a
         LEFT JOIN users ref ON ref.id = a.referral_user_id
         WHERE a.user_id = ? LIMIT 1"
    );
    $query->execute([(int) $actor['id']]);
    $application = $query->fetch() ?: null;
    if ($application && ($application['status'] ?? null) === 'Approved') {
        $seenStmt = database()->prepare(
            "SELECT 1 FROM admin_audit_logs
             WHERE actor_user_id = ?
               AND action = 'account.role.switched_to_rider'
               AND created_at >= COALESCE(?, '1970-01-01 00:00:00')
             LIMIT 1"
        );
        $seenStmt->execute([(int) $actor['id'], $application['reviewed_at'] ?? null]);
        $application['approval_notice_seen'] = (bool) $seenStmt->fetchColumn();
    }
    api_response(['application' => $application]);
}

function api_submit_rider_registration(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLB'], $actor);
    if (($actor['primary_role'] ?? '') !== 'CLB') {
        api_error('Only a Commuter account can apply to become a Rider.', 403);
    }

    $input = api_input();
    $applicationAddress = api_required_string($input, 'application_address', 255);
    $applicationPhone = api_required_string($input, 'application_phone', 32);
    if (!preg_match('/^\d{11}$/D', $applicationPhone)) {
        api_error('Mobile number must be exactly 11 digits.');
    }
    $applicationAge = filter_var($input['application_age'] ?? null, FILTER_VALIDATE_INT);
    if ($applicationAge === false || $applicationAge < 18 || $applicationAge > 100) {
        api_error('Application age must be between 18 and 100.');
    }
    $facebookName = api_optional_string($input, 'facebook_name', 120);
    $facebookLink = api_optional_string($input, 'facebook_link', 500);
    if ($facebookLink !== null && $facebookLink !== '') {
        if (!preg_match('#^https?://#i', $facebookLink)) {
            $facebookLink = 'https://' . $facebookLink;
        }
        if (filter_var($facebookLink, FILTER_VALIDATE_URL) === false) {
            api_error('Enter a valid Facebook profile link (e.g. https://www.facebook.com/...).');
        }
    } else {
        $facebookLink = null;
    }
    $referralDebitPin = api_optional_string($input, 'referral_debit_pin', 12);
    $referralUserId = null;
    if ($referralDebitPin !== null) {
        if (!preg_match('/^\d{6}$/D', $referralDebitPin)) {
            api_error('Referral Debit PIN must be 6 digits.');
        }
        $referralRider = api_find_rider_by_debit_pin($referralDebitPin, (int) $actor['id']);
        if ($referralRider === null) {
            api_error('No active Rider found with that referral Debit PIN.');
        }
        $referralUserId = $referralRider['user_id'];
    }
    $existing = database()->prepare(
        'SELECT status, photo_front_path, photo_left_path, photo_right_path, photo_back_path
         FROM rider_registration_applications WHERE user_id = ? LIMIT 1'
    );
    $existing->execute([(int) $actor['id']]);
    $existingRow = $existing->fetch() ?: null;
    $existingStatus = $existingRow ? $existingRow['status'] : false;
    if ($existingStatus === 'Pending') {
        api_error('Your Rider application is already awaiting NAV review.', 409);
    }
    if ($existingStatus === 'Approved') {
        api_error('Your Rider application has already been approved.', 409);
    }

    $vehicleType = $input['vehicle_type'] ?? null;
    if (!is_string($vehicleType)
        || ($vehicleType = api_vehicle_type_name($vehicleType)) === null) {
        api_error('Choose a vehicle type from the available options.');
    }
    $yearModel = filter_var($input['year_model'] ?? null, FILTER_VALIDATE_INT);
    if ($yearModel === false || $yearModel < 1900 || $yearModel > (int) gmdate('Y') + 1) {
        api_error('Year model must be a valid four-digit year.');
    }
    $dateFields = [
        'registration_valid_until' => 'Vehicle registration',
        'drivers_license_valid_until' => 'Driver’s license',
        'franchise_valid_until' => 'Franchise',
    ];
    $dates = [];
    foreach ($dateFields as $field => $label) {
        $date = api_required_string($input, $field, 10);
        $parsed = preg_match('/^\d{4}-\d{2}-\d{2}$/D', $date)
            ? DateTimeImmutable::createFromFormat('!Y-m-d', $date)
            : false;
        if ($parsed === false || $parsed->format('Y-m-d') !== $date || $date < gmdate('Y-m-d')) {
            api_error($label . ' validity must be a valid current or future date.');
        }
        $dates[$field] = $date;
    }
    $primaryService = api_required_string($input, 'primary_service', 80);
    $secondaryServices = '';
    if (array_key_exists('secondary_services', $input) && $input['secondary_services'] !== null) {
        if (!is_string($input['secondary_services'])) {
            api_error('Secondary services must be text.');
        }
        $secondaryServices = trim($input['secondary_services']);
        if (strlen($secondaryServices) > 255) {
            api_error('Secondary services must be 255 characters or fewer.');
        }
    }
    $passengerCount = filter_var($input['passenger_count'] ?? null, FILTER_VALIDATE_INT);
    if ($passengerCount === false || $passengerCount < 1 || $passengerCount > 50) {
        api_error('Passenger count must be between 1 and 50.');
    }
    if (strcasecmp($primaryService, 'Motor Taxi') === 0 && $passengerCount !== 1) {
        api_error('Motor Taxi passenger count must be 1.');
    }
    if (($input['fare_type'] ?? null) !== 'Open Rate') {
        api_error('Fare type must be Open Rate.');
    }
    $vehicleMake = api_required_string($input, 'vehicle_make', 80);
    $vehicleModel = api_required_string($input, 'vehicle_model', 80);
    $driversLicenseNumber = api_required_string($input, 'drivers_license_number', 80);
    $franchiseNumber = api_required_string($input, 'franchise_number', 80);
    $plateNumber = strtoupper(api_required_string($input, 'plate_number', 32));
    $duplicatePlate = database()->prepare(
        'SELECT 1 FROM vehicles WHERE plate_number = ? LIMIT 1'
    );
    $duplicatePlate->execute([$plateNumber]);
    if ($duplicatePlate->fetchColumn()) {
        api_error('This vehicle plate is already registered.', 409);
    }

    $photoFields = [
        'photo_front_base64' => 'front',
        'photo_left_base64' => 'left side',
        'photo_right_base64' => 'right side',
        'photo_back_base64' => 'back',
    ];
    $photos = [];
    foreach ($photoFields as $field => $label) {
        $rawPhoto = $input[$field] ?? null;
        if (($rawPhoto === null || $rawPhoto === '') && $existingStatus === 'Rejected' && !empty($existingRow["photo_{$label}_path"])) {
            $photos[$label] = null;
            continue;
        }
        $photo = api_decode_profile_photo(
            $rawPhoto,
            'Vehicle ' . $label . ' photo',
            3 * 1024 * 1024
        );
        if ($photo === null) {
            api_error('A vehicle ' . $label . ' photo is required.');
        }
        if (strlen($photo['binary']) > 3 * 1024 * 1024) {
            api_error('Each vehicle photo must be 3 MB or smaller.');
        }
        $photos[$label] = $photo;
    }

    $storedPaths = [];
    $previousPhotoPaths = [];
    $db = database();
    try {
        foreach ($photos as $label => $photo) {
            if ($photo === null) {
                $storedPaths[$label] = $existingRow["photo_{$label}_path"];
                continue;
            }
            $storedPaths[$label] = api_store_profile_photo(
                $photo['binary'],
                $photo['extension'],
                'vehicles',
                'Vehicle ' . $label . ' photo'
            );
            if ($existingStatus === 'Rejected' && !empty($existingRow["photo_{$label}_path"])) {
                $previousPhotoPaths[] = $existingRow["photo_{$label}_path"];
            }
        }
        $db->beginTransaction();
        $lock = $db->prepare(
            'SELECT status FROM rider_registration_applications WHERE user_id = ? FOR UPDATE'
        );
        $lock->execute([(int) $actor['id']]);
        $lockedStatus = $lock->fetchColumn();
        if ($lockedStatus === 'Pending' || $lockedStatus === 'Approved') {
            $db->rollBack();
            foreach ($photos as $label => $photo) {
                if ($photo !== null && isset($storedPaths[$label])) {
                    api_delete_profile_photo($storedPaths[$label], 'vehicles');
                }
            }
            api_error(
                $lockedStatus === 'Pending'
                    ? 'Your Rider application is already awaiting NAV review.'
                    : 'Your Rider application has already been approved.',
                409
            );
        }
        $save = $db->prepare(
            "INSERT INTO rider_registration_applications
             (user_id, status, application_address, application_age, application_phone,
              facebook_name, facebook_link, referral_user_id, referral_debit_pin,
              vehicle_type, vehicle_make, vehicle_model, year_model,
              plate_number, registration_valid_until, drivers_license_number,
              drivers_license_valid_until, franchise_number, franchise_valid_until,
              primary_service, secondary_services, passenger_count, fare_type,
              photo_front_path, photo_left_path, photo_right_path, photo_back_path)
             VALUES (?, 'Pending', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'Open Rate',
                     ?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE
               status = 'Pending',
               resubmit_phase = NULL,
               decline_reason = NULL,
               application_address = VALUES(application_address),
               application_age = VALUES(application_age),
               application_phone = VALUES(application_phone),
               facebook_name = VALUES(facebook_name),
               facebook_link = VALUES(facebook_link),
               referral_user_id = VALUES(referral_user_id),
               referral_debit_pin = VALUES(referral_debit_pin),
               vehicle_type = VALUES(vehicle_type),
               vehicle_make = VALUES(vehicle_make), vehicle_model = VALUES(vehicle_model),
               year_model = VALUES(year_model), plate_number = VALUES(plate_number),
               registration_valid_until = VALUES(registration_valid_until),
               drivers_license_number = VALUES(drivers_license_number),
               drivers_license_valid_until = VALUES(drivers_license_valid_until),
               franchise_number = VALUES(franchise_number),
               franchise_valid_until = VALUES(franchise_valid_until),
               primary_service = VALUES(primary_service),
               secondary_services = VALUES(secondary_services),
               passenger_count = VALUES(passenger_count), fare_type = 'Open Rate',
               photo_front_path = VALUES(photo_front_path),
               photo_left_path = VALUES(photo_left_path),
               photo_right_path = VALUES(photo_right_path),
               photo_back_path = VALUES(photo_back_path),
               reviewed_by = NULL, reviewed_at = NULL,
               created_at = CURRENT_TIMESTAMP"
        );
        $save->execute([
            (int) $actor['id'],
            $applicationAddress,
            $applicationAge,
            $applicationPhone,
            $facebookName === '' ? null : $facebookName,
            $facebookLink,
            $referralUserId,
            $referralDebitPin,
            $vehicleType,
            $vehicleMake,
            $vehicleModel,
            $yearModel,
            $plateNumber,
            $dates['registration_valid_until'],
            $driversLicenseNumber,
            $dates['drivers_license_valid_until'],
            $franchiseNumber,
            $dates['franchise_valid_until'],
            $primaryService,
            $secondaryServices === '' ? null : $secondaryServices,
            $passengerCount,
            $storedPaths['front'],
            $storedPaths['left side'],
            $storedPaths['right side'],
            $storedPaths['back'],
        ]);
        $db->commit();
    } catch (PDOException $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        foreach ($storedPaths as $path) {
            api_delete_profile_photo($path, 'vehicles');
        }
        if ($exception->getCode() === '23000') {
            api_error('This vehicle plate is already registered.', 409);
        }
        throw $exception;
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        foreach ($storedPaths as $path) {
            api_delete_profile_photo($path, 'vehicles');
        }
        throw $exception;
    }

    foreach ($previousPhotoPaths as $path) {
        api_delete_profile_photo(is_string($path) ? $path : null, 'vehicles');
    }
    api_audit($actor, 'rider.application_submitted', 'user', (int) $actor['id']);
    api_response(['status' => 'Pending', 'message' => 'Rider application submitted for NAV review.'], 201);
}

function api_update_profile_photo(array $actor): never
{
    api_method('POST');
    $input = api_input();
    $photo = api_decode_profile_photo($input['photo_base64'] ?? null);
    if ($photo === null) {
        api_error('Choose a profile photo to upload.');
    }
    $photoPath = api_set_user_photo($actor, $photo['binary'], $photo['extension']);
    api_audit($actor, 'profile.photo_updated', 'user', (int) $actor['id']);

    $actor['photo_path'] = $photoPath;
    api_response(['user' => api_public_user($actor)]);
}

function api_create_account(array $actor): never
{
    api_method('POST');
    api_require_permission($actor, 'accounts.create');
    $input = api_input();
    $role = strtoupper(api_required_string($input, 'role', 20));
    $allowed = match ($actor['role']) {
        'CEO' => ['AXMA', 'AEX', 'NAV', 'BCS', 'BNK', 'CLP', 'CLB'],
        'AXMA' => ['AEX'],
        'AEX', 'NAV' => ['CLP', 'CLB'],
        default => [],
    };
    if (!in_array($role, $allowed, true)) {
        api_error('You cannot create an account with this role.', 403);
    }

    $username = strtolower(api_required_string($input, 'username', 32));
    if (!preg_match('/^[a-z][a-z0-9._-]{2,31}$/D', $username)) {
        api_error('Username must be 3 to 32 characters and start with a letter. Use only letters, numbers, dots, underscores, or hyphens.');
    }
    $rawEmail = isset($input['email']) && is_string($input['email']) ? strtolower(trim($input['email'])) : '';
    if ($rawEmail !== '') {
        if (strlen($rawEmail) > 190 || !filter_var($rawEmail, FILTER_VALIDATE_EMAIL)) {
            api_error('A valid email address is required.');
        }
        $email = $rawEmail;
    } else {
        $email = $username . '@users.ibs-rides.local';
    }
    $firstName = api_required_string($input, 'first_name', 80);
    $lastName = api_required_string($input, 'last_name', 80);
    $middleName = isset($input['middle_name']) && is_string($input['middle_name']) ? (trim($input['middle_name']) ?: null) : null;
    $birthdate = null;
    $address = isset($input['address']) && is_string($input['address']) ? trim($input['address']) : null;
    if ($address === '') {
        $address = null;
    }
    if ($address !== null && strlen($address) > 255) {
        api_error('Address must be 255 characters or fewer.');
    }
    $driversLicenseNumber = null;
    $vehicleDetails = null;
    $isCeoBypass = $actor['role'] === 'CEO';
    if ($role === 'CLP') {
        $rawBirthdate = isset($input['birthdate']) && is_string($input['birthdate']) ? trim($input['birthdate']) : '';
        if ($rawBirthdate !== '') {
            if (!preg_match('/^\d{4}-\d{2}-\d{2}$/D', $rawBirthdate)) {
                api_error('Birthdate must be a valid date before today.');
            }
            $parsedBirthdate = DateTimeImmutable::createFromFormat('!Y-m-d', $rawBirthdate);
            if ($parsedBirthdate === false
                || $parsedBirthdate->format('Y-m-d') !== $rawBirthdate
                || $rawBirthdate >= gmdate('Y-m-d')) {
                api_error('Birthdate must be a valid date before today.');
            }
            $birthdate = $rawBirthdate;
        } elseif (!$isCeoBypass) {
            api_error('Birthdate must be a valid date before today.');
        }

        if ($address === null && !$isCeoBypass) {
            api_error('Address is required.');
        }
        $rawPhone = isset($input['phone']) && is_string($input['phone']) ? trim($input['phone']) : '';
        if ($rawPhone !== '') {
            if (!preg_match('/^\d{11}$/', $rawPhone)) {
                api_error('Mobile number must contain exactly 11 digits.');
            }
        } elseif (!$isCeoBypass) {
            api_error('Mobile number must contain exactly 11 digits.');
        }
        $rawLicense = isset($input['drivers_license_number']) && is_string($input['drivers_license_number'])
            ? trim($input['drivers_license_number'])
            : '';
        if ($rawLicense !== '') {
            if (strlen($rawLicense) > 80) {
                api_error('Driver license number must be 80 characters or fewer.');
            }
            $driversLicenseNumber = $rawLicense;
        } elseif (!$isCeoBypass) {
            api_error('Driver license number is required.');
        }

        $vehicleTypeRaw = isset($input['vehicle_type']) && is_string($input['vehicle_type']) ? trim($input['vehicle_type']) : '';
        $hasAnyVehicleInput = $vehicleTypeRaw !== ''
            || trim((string) ($input['vehicle_make'] ?? '')) !== ''
            || trim((string) ($input['vehicle_model'] ?? '')) !== ''
            || trim((string) ($input['year_model'] ?? '')) !== ''
            || trim((string) ($input['plate_number'] ?? '')) !== ''
            || trim((string) ($input['registration_valid_until'] ?? '')) !== ''
            || trim((string) ($input['serial_number'] ?? '')) !== '';

        if (!$isCeoBypass || $hasAnyVehicleInput) {
            $vehicleType = api_vehicle_type_name($vehicleTypeRaw);
            if ($vehicleType === null) {
                api_error('Choose a vehicle type from the available options.');
            }
            $yearModel = filter_var($input['year_model'] ?? null, FILTER_VALIDATE_INT);
            if ($yearModel === false || $yearModel < 1900 || $yearModel > 2100) {
                api_error('Year model must be a valid four-digit year.');
            }
            $registrationValidUntil = api_required_string($input, 'registration_valid_until', 10);
            if (!preg_match('/^\d{4}-\d{2}-\d{2}$/D', $registrationValidUntil)) {
                api_error('Registration valid until must be a valid date.');
            }
            $parsedRegistrationDate = DateTimeImmutable::createFromFormat('!Y-m-d', $registrationValidUntil);
            if ($parsedRegistrationDate === false
                || $parsedRegistrationDate->format('Y-m-d') !== $registrationValidUntil) {
                api_error('Registration valid until must be a valid date.');
            }
            $vehicleDetails = [
                'type' => $vehicleType,
                'make' => api_required_string($input, 'vehicle_make', 80),
                'model' => api_required_string($input, 'vehicle_model', 80),
                'year_model' => $yearModel,
                'plate_number' => strtoupper(api_required_string($input, 'plate_number', 32)),
                'registration_valid_until' => $registrationValidUntil,
                'serial_number' => api_required_string($input, 'serial_number', 80),
            ];
        }
    }
    $password = $input['password'] ?? null;
    if (!is_string($password) || strlen($password) < 6 || strlen($password) > 200) {
        api_error('Password must contain between 6 and 200 characters.');
    }

    $uploadedPhotoPath = null;
    if (isset($_FILES['photo']) && ($_FILES['photo']['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_NO_FILE) {
        $photoFile = $_FILES['photo'];
        if (($photoFile['error'] ?? UPLOAD_ERR_OK) !== UPLOAD_ERR_OK || !is_uploaded_file((string) ($photoFile['tmp_name'] ?? ''))) {
            api_error('Please upload a valid JPG, JPEG, or PNG photo.');
        }
        $originalName = strtolower((string) ($photoFile['name'] ?? ''));
        if (str_contains($originalName, '.php') || !preg_match('/\.(jpe?g|png)$/', $originalName)) {
            api_error('Only JPG, JPEG, and PNG images are allowed.');
        }
        if ((int) ($photoFile['size'] ?? 0) > 5 * 1024 * 1024) {
            api_error('Photo must be 5 MB or smaller.');
        }
        $binary = @file_get_contents((string) $photoFile['tmp_name']);
        if (!is_string($binary) || $binary === '') {
            api_error('Could not read the uploaded photo.');
        }
        $finfo = finfo_open(FILEINFO_MIME_TYPE);
        $mime = $finfo ? finfo_buffer($finfo, $binary) : false;
        if ($finfo) {
            finfo_close($finfo);
        }
        $imgInfo = @getimagesizefromstring($binary);
        $imgType = is_array($imgInfo) ? ($imgInfo[2] ?? null) : null;
        if ($mime === 'image/jpeg' && $imgType === IMAGETYPE_JPEG) {
            $ext = 'jpg';
        } elseif ($mime === 'image/png' && $imgType === IMAGETYPE_PNG) {
            $ext = 'png';
        } else {
            api_error('Only genuine JPG, JPEG, or PNG images are allowed.');
        }
        $uploadedPhotoPath = api_store_profile_photo($binary, $ext);
    }
    $phone = isset($input['phone']) && is_string($input['phone']) ? trim($input['phone']) : null;
    if ($phone === '') {
        $phone = null;
    }
    if ($phone !== null && !preg_match('/^\d{11}$/', $phone)) {
        api_error('Mobile number must contain exactly 11 digits.');
    }
    $photo = api_decode_profile_photo($input['photo_base64'] ?? null);
    if ($role === 'CLP' && !$isCeoBypass && $photo === null) {
        api_error('A Rider profile photo is required.');
    }
    $loginPin = api_generate_six_digit_pin();
    $debitPin = api_generate_six_digit_pin();
    $parentUserId = (int) $actor['id'];
    if (isset($input['referral_user_id']) && $input['referral_user_id'] !== '') {
        $referralUserId = api_positive_int($input, 'referral_user_id');
        $referralQuery = database()->prepare(
            "SELECT u.id
             FROM users u
             JOIN roles r ON r.id = u.role_id
             LEFT JOIN rider_profiles rp ON rp.user_id = u.id
             WHERE u.id = ? AND (r.name = 'CLP' OR rp.approved_at IS NOT NULL)"
        );
        $referralQuery->execute([$referralUserId]);
        if (!$referralQuery->fetchColumn()) {
            api_error('Referral must be an existing Rider account.');
        }
        $parentUserId = $referralUserId;
    }
    $unitId = $actor['role'] === 'CEO'
        ? (in_array($role, ['AEX', 'CLP', 'CLB'], true)
            && isset($input['organizational_unit_id'])
            && $input['organizational_unit_id'] !== ''
                ? api_positive_int($input, 'organizational_unit_id')
                : null)
        : ($actor['organizational_unit_id'] === null ? null : (int) $actor['organizational_unit_id']);
    if ($actor['role'] !== 'CEO' && $role !== 'AXMA'
        && in_array($role, ['AEX', 'CLP', 'CLB'], true) && $unitId === null) {
        api_error('Operational accounts must be assigned to an organizational unit.');
    }

    $db = database();
    if ($unitId !== null) {
        $unit = $db->prepare('SELECT id FROM organizational_units WHERE id = ? AND status = \'Active\'');
        $unit->execute([(int) $unitId]);
        if (!$unit->fetchColumn()) {
            api_error('Organizational unit does not exist or is inactive.');
        }
    }

    $photoPath = null;
    $db->beginTransaction();
    try {
        $photoPath = $photo === null ? null : api_store_profile_photo($photo['binary'], $photo['extension']);
        if (in_array($role, ['AXMA', 'NAV'], true)) {
            $organization = $db->query(
                "SELECT id FROM organizations WHERE status = 'Active' ORDER BY id LIMIT 1 FOR UPDATE"
            )->fetchColumn();
            if (!$organization) {
                $createOrganization = $db->prepare('INSERT INTO organizations (name) VALUES (?)');
                $createOrganization->execute(['IBS-RIDES']);
                $organization = (int) $db->lastInsertId();
                api_audit($actor, 'organization.created', 'organization', (int) $organization, [
                    'name' => 'IBS-RIDES',
                    'automatic' => true,
                ]);
            }
            $createUnit = $db->prepare(
                'INSERT INTO organizational_units (organization_id, name) VALUES (?, ?)'
            );
            $createUnit->execute([(int) $organization, $firstName . ' ' . $lastName]);
            $unitId = (int) $db->lastInsertId();
            api_audit($actor, 'organizational_unit.created', 'organizational_unit', $unitId, [
                'automatic' => true,
            ]);
        }

        $roleQuery = $db->prepare('SELECT id FROM roles WHERE name = ?');
        $roleQuery->execute([$role]);
        $roleId = $roleQuery->fetchColumn();
        if (!$roleId) {
            throw new RuntimeException('Configured role is missing from the database.');
        }
        $accountStatus = $role === 'CLP' ? 'Pending' : 'Active';
        $emailVerifiedAt = $accountStatus === 'Active' ? gmdate('Y-m-d H:i:s') : null;
        $insert = $db->prepare(
            'INSERT INTO users
               (role_id, parent_user_id, organizational_unit_id, username, email, phone, photo_path, password_hash,
                login_pin_hash, debit_pin_hash, login_pin, debit_pin,
              first_name, middle_name, last_name, birthdate, address, status, email_verified_at, created_by)
               VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)'
        );
        $insert->execute([
            $roleId,
            $parentUserId,
            $unitId === null ? null : (int) $unitId,
            $username,
            $email,
            $phone,
            $photoPath,
            password_hash($password, PASSWORD_DEFAULT),
            $loginPin === null ? null : password_hash($loginPin, PASSWORD_DEFAULT),
            $debitPin === null ? null : password_hash($debitPin, PASSWORD_DEFAULT),
            $loginPin,
            $debitPin,
            $firstName,
            $middleName,
            $lastName,
            $birthdate,
            $address,
            $accountStatus,
            $emailVerifiedAt,
            $actor['id'],
        ]);
        $userId = (int) $db->lastInsertId();
        $relation = $db->prepare('INSERT INTO account_relationships (parent_user_id, child_user_id) VALUES (?, ?)');
        $relation->execute([$parentUserId, $userId]);

        if ($role === 'CLP') {
            $serviceAreaId = null;
            if (isset($input['service_area_id']) && $input['service_area_id'] !== '') {
                $serviceAreaId = api_positive_int($input, 'service_area_id');
                $area = $db->prepare('SELECT organizational_unit_id FROM service_areas WHERE id = ? AND status = \'Active\'');
                $area->execute([$serviceAreaId]);
                $areaUnitId = $area->fetchColumn();
                if ($areaUnitId === false || (int) $areaUnitId !== (int) $unitId) {
                    $db->rollBack();
                    api_delete_profile_photo($photoPath);
                    api_error('Rider service area must belong to the selected organizational unit.', 403);
                }
            }
            $profile = $db->prepare(
                'INSERT INTO rider_profiles (user_id, service_area_id, drivers_license_number) VALUES (?, ?, ?)'
            );
            $profile->execute([$userId, $serviceAreaId, $driversLicenseNumber]);
            if ($vehicleDetails !== null) {
                $vehicle = $db->prepare(
                    'INSERT INTO vehicles
                     (rider_user_id, make, model, year_model, color, plate_number, registration_valid_until,
                      serial_number, vehicle_type)
                     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)'
                );
                $vehicle->execute([
                    $userId,
                    $vehicleDetails['make'],
                    $vehicleDetails['model'],
                    $vehicleDetails['year_model'],
                    'Not specified',
                    $vehicleDetails['plate_number'],
                    $vehicleDetails['registration_valid_until'],
                    $vehicleDetails['serial_number'],
                    $vehicleDetails['type'],
                ]);
                api_audit($actor, 'vehicle.created', 'vehicle', (int) $db->lastInsertId(), [
                    'created_with_rider_account' => true,
                ]);
            }
        } elseif ($role === 'CLB') {
            $profile = $db->prepare('INSERT INTO commuter_profiles (user_id) VALUES (?)');
            $profile->execute([$userId]);
        }

        api_audit($actor, 'account.created', 'user', $userId, ['role' => $role]);
        $db->commit();
    } catch (PDOException $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        api_delete_profile_photo($photoPath);
        if ($exception->getCode() === '23000') {
            api_error('An account with this username, email, or vehicle plate already exists.', 409);
        }
        throw $exception;
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        api_delete_profile_photo($photoPath);
        throw $exception;
    }

    api_response([
        'account' => [
            'id' => $userId,
            'account_id' => str_pad((string) $userId, 4, '0', STR_PAD_LEFT),
            'role' => $role,
            'status' => $accountStatus,
            'organizational_unit_id' => $unitId,
        ],
        'credentials' => $loginPin === null ? null : [
            'login_pin' => $loginPin,
            'debit_pin' => $debitPin,
        ],
    ], 201);
}

function api_reset_account_pins(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $userId = api_positive_int(api_input(), 'user_id');
    $query = database()->prepare(
        'SELECT u.id, r.name AS role
         FROM users u JOIN roles r ON r.id = u.role_id
         WHERE u.id = ?'
    );
    $query->execute([$userId]);
    $account = $query->fetch();
    if (!$account) {
        api_error('Account not found.', 404);
    }

    $input = api_input();
    $pinType = $input['pin_type'] ?? null;
    if (!is_string($pinType) || !in_array($pinType, ['login', 'debit'], true)) {
        api_error('Choose whether to reset the Login PIN or Debit PIN.', 422);
    }

    $pin = api_generate_six_digit_pin();
    if ($pinType === 'login') {
        $update = database()->prepare(
            'UPDATE users SET login_pin_hash = ?, login_pin = ? WHERE id = ?'
        );
        $update->execute([password_hash($pin, PASSWORD_DEFAULT), $pin, $userId]);
    } else {
        $update = database()->prepare(
            'UPDATE users SET debit_pin_hash = ?, debit_pin = ? WHERE id = ?'
        );
        $update->execute([password_hash($pin, PASSWORD_DEFAULT), $pin, $userId]);
    }
    api_audit($actor, 'account.pins_issued', 'user', $userId);

    api_response([
        'account_id' => str_pad((string) $userId, 4, '0', STR_PAD_LEFT),
        'credentials' => [
            'pin_type' => $pinType,
            'pin' => $pin,
        ],
    ]);
}

function api_account_creation_options(array $actor): never
{
    api_method('GET');
    api_require_permission($actor, 'accounts.create');

    $unitId = $actor['role'] === 'CEO'
        ? null
        : ($actor['organizational_unit_id'] === null
            ? null
            : (int) $actor['organizational_unit_id']);
    $units = [];
    $serviceAreas = [];
    if ($actor['role'] === 'CEO' || $unitId !== null) {
        $unitFilter = $actor['role'] === 'CEO' ? '' : ' AND u.id = ?';
        $unitQuery = database()->prepare(
            'SELECT u.id, u.name, o.name AS organization_name
             FROM organizational_units u
             JOIN organizations o ON o.id = u.organization_id
             WHERE u.status = \'Active\' AND o.status = \'Active\'' . $unitFilter . '
             ORDER BY o.name, u.name, u.id'
        );
        $unitQuery->execute($actor['role'] === 'CEO' ? [] : [$unitId]);
        $units = $unitQuery->fetchAll();

        $areaQuery = database()->prepare(
            'SELECT a.id, a.name, a.organizational_unit_id
             FROM service_areas a
             JOIN organizational_units u ON u.id = a.organizational_unit_id
             JOIN organizations o ON o.id = u.organization_id
             WHERE a.status = \'Active\' AND u.status = \'Active\' AND o.status = \'Active\''
                . $unitFilter . '
             ORDER BY a.name, a.id'
        );
        $areaQuery->execute($actor['role'] === 'CEO' ? [] : [$unitId]);
        $serviceAreas = $areaQuery->fetchAll();
    }

    $vehicleTypes = database()->query(
        'SELECT name FROM vehicle_types ORDER BY sort_order, name'
    )->fetchAll(PDO::FETCH_COLUMN);

    api_response([
        'organizational_unit_id' => $unitId,
        'units' => $units,
        'service_areas' => $serviceAreas,
        'vehicle_types' => $vehicleTypes,
    ]);
}

function api_account_is_in_scope(array $actor, int $accountId): bool
{
    if ($actor['role'] === 'CEO') {
        return true;
    }
    $query = database()->prepare(
        'WITH RECURSIVE descendants AS (
           SELECT id FROM users WHERE parent_user_id = ?
           UNION ALL
           SELECT u.id FROM users u JOIN descendants d ON u.parent_user_id = d.id
         )
         SELECT id FROM descendants WHERE id = ? LIMIT 1'
    );
    $query->execute([$actor['id'], $accountId]);
    if ($query->fetchColumn()) {
        return true;
    }
    if ($actor['role'] !== 'NAV') {
        return false;
    }

    $approvalCandidate = database()->prepare(
        "SELECT 1
         FROM users u
         JOIN roles r ON r.id = u.role_id
         LEFT JOIN rider_profiles rp ON rp.user_id = u.id
         WHERE u.id = ?
           AND ((r.name = 'CLP'
                 AND (u.status IN ('Pending', 'Suspended', 'Disabled')
                      OR (u.status = 'Active' AND rp.approved_at IS NULL)))
                OR (r.name = 'CLB'
                    AND u.status = 'Active'
                    AND EXISTS (
                        SELECT 1 FROM rider_registration_applications rra
                        WHERE rra.user_id = u.id AND rra.status = 'Pending'
                    )))
         LIMIT 1"
    );
    $approvalCandidate->execute([$accountId]);
    return (bool) $approvalCandidate->fetchColumn();
}

function api_list_accounts(array $actor): never
{
    api_method('GET');
    api_require_permission($actor, 'accounts.list');
    $sql = "SELECT u.id, u.username, u.email, u.phone, u.first_name, u.middle_name, u.last_name,
                   u.birthdate, u.address, u.photo_path, u.status, u.organizational_unit_id,
                   u.parent_user_id, r.name AS role, u.created_at,
                   u.login_pin, u.debit_pin,
                   c.first_name AS creator_first_name, c.last_name AS creator_last_name,
                   cr.name AS creator_role,
                   rp.approved_at AS rider_approved_at,
                   ap.first_name AS approver_first_name, ap.last_name AS approver_last_name,
                   ar.name AS approver_role
            FROM users u
            JOIN roles r ON r.id = u.role_id
            LEFT JOIN users c ON c.id = u.created_by
            LEFT JOIN roles cr ON cr.id = c.role_id
            LEFT JOIN rider_profiles rp ON rp.user_id = u.id
            LEFT JOIN users ap ON ap.id = rp.approved_by
            LEFT JOIN roles ar ON ar.id = ap.role_id";
    if ($actor['role'] === 'CEO') {
        $query = database()->query($sql . ' ORDER BY u.created_at DESC LIMIT 500');
    } elseif ($actor['role'] === 'NAV') {
        $query = database()->prepare(
            'WITH RECURSIVE descendants AS (
               SELECT id FROM users WHERE parent_user_id = ?
               UNION ALL
               SELECT child.id FROM users child JOIN descendants d ON child.parent_user_id = d.id
             )
             ' . $sql . "
             WHERE u.id IN (SELECT id FROM descendants)
                OR (r.name = 'CLP'
                    AND (u.status IN ('Pending', 'Suspended', 'Disabled')
                         OR (u.status = 'Active' AND rp.approved_at IS NULL)))
                OR (r.name = 'CLB'
                    AND u.status = 'Active'
                    AND EXISTS (
                        SELECT 1 FROM rider_registration_applications rra
                        WHERE rra.user_id = u.id AND rra.status = 'Pending'
                    ))
             ORDER BY u.created_at DESC LIMIT 500"
        );
        $query->execute([$actor['id']]);
    } else {
        $query = database()->prepare(
            'WITH RECURSIVE descendants AS (
               SELECT id FROM users WHERE parent_user_id = ?
               UNION ALL
               SELECT child.id FROM users child JOIN descendants d ON child.parent_user_id = d.id
             )
             ' . $sql . ' WHERE u.id IN (SELECT id FROM descendants) ORDER BY u.created_at DESC LIMIT 500'
        );
        $query->execute([$actor['id']]);
    }

    $accounts = $query->fetchAll();
    foreach ($accounts as &$account) {
        $isRider = $account['role'] === 'CLP';
        $account['creator'] = $account['creator_first_name'] === null ? null : [
            'first_name' => $account['creator_first_name'],
            'last_name' => $account['creator_last_name'],
            'role' => $account['creator_role'],
        ];
        $account['rider_approved'] = $account['rider_approved_at'] !== null;
        $account['approver'] = $account['approver_first_name'] === null ? null : [
            'first_name' => $account['approver_first_name'],
            'last_name' => $account['approver_last_name'],
            'role' => $account['approver_role'],
        ];
        $account['approved'] = $isRider ? $account['rider_approved'] : $account['status'] === 'Active';
        unset(
            $account['creator_first_name'],
            $account['creator_last_name'],
            $account['creator_role'],
            $account['rider_approved_at'],
            $account['approver_first_name'],
            $account['approver_last_name'],
            $account['approver_role'],
        );
    }
    unset($account);

    api_response(['accounts' => $accounts]);
}

function api_list_rider_applications(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO', 'NAV'], $actor);
    api_require_permission($actor, 'accounts.list');
    $query = database()->query(
        "SELECT a.user_id, a.status, a.resubmit_phase, a.decline_reason, a.application_address, a.application_age, a.application_phone,
                a.facebook_name, a.facebook_link, a.referral_user_id, a.referral_debit_pin,
                NULLIF(TRIM(CONCAT_WS(' ', ref.first_name, ref.middle_name, ref.last_name)), '') AS referral_rider_name,
                ref.phone AS referral_rider_phone,
                ref.address AS referral_rider_address,
                ref.photo_path AS referral_rider_photo_path,
                ref.username AS referral_rider_username,
                ref.email AS referral_rider_email,
                a.vehicle_type, a.vehicle_make, a.vehicle_model,
                a.year_model, a.plate_number, a.registration_valid_until,
                a.drivers_license_number, a.drivers_license_valid_until,
                a.franchise_number, a.franchise_valid_until, a.primary_service,
                a.secondary_services, a.passenger_count, a.fare_type,
                a.photo_front_path, a.photo_left_path, a.photo_right_path,
                a.photo_back_path, a.created_at,
                u.first_name, u.middle_name, u.last_name, u.username, u.email, u.phone,
                u.address, u.photo_path, u.organizational_unit_id, r.name AS account_role
         FROM rider_registration_applications a
         JOIN users u ON u.id = a.user_id
         JOIN roles r ON r.id = u.role_id
         LEFT JOIN users ref ON ref.id = a.referral_user_id
         WHERE a.status IN ('Pending', 'Rejected') AND u.status = 'Active'
         ORDER BY a.created_at ASC LIMIT 500"
    );
    $applications = [];
    foreach ($query->fetchAll() as $application) {
        $inScope = api_account_is_in_scope($actor, (int) $application['user_id'])
            || ($actor['role'] === 'NAV'
                && $application['status'] === 'Rejected'
                && $application['account_role'] === 'CLB');
        if (!$inScope) {
            continue;
        }
        unset($application['account_role']);
        $applications[] = $application;
    }
    api_response(['applications' => $applications]);
}

function api_rider_application_in_scope(array $actor, int $userId): bool
{
    if (api_account_is_in_scope($actor, $userId)) {
        return true;
    }
    if (($actor['role'] ?? '') !== 'NAV') {
        return false;
    }
    $check = database()->prepare(
        "SELECT 1
         FROM rider_registration_applications a
         JOIN users u ON u.id = a.user_id
         JOIN roles r ON r.id = u.role_id
         WHERE a.user_id = ? AND a.status IN ('Rejected', 'Declined') AND r.name = 'CLB'
         LIMIT 1"
    );
    $check->execute([$userId]);
    return (bool) $check->fetchColumn();
}

function api_update_rider_application(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO', 'NAV'], $actor);
    api_require_permission($actor, 'accounts.status');
    $input = api_input();
    $userId = api_positive_int($input, 'user_id');
    if (!api_rider_application_in_scope($actor, $userId)) {
        api_error('The Rider application is outside your organizational scope.', 403);
    }

    $db = database();
    $db->beginTransaction();
    try {
        $query = $db->prepare(
            "SELECT a.*, u.status AS account_status, r.name AS account_role
             FROM rider_registration_applications a
             JOIN users u ON u.id = a.user_id
             JOIN roles r ON r.id = u.role_id
             WHERE a.user_id = ? FOR UPDATE"
        );
        $query->execute([$userId]);
        $application = $query->fetch();
        if (!$application || !in_array($application['status'], ['Pending', 'Declined', 'Rejected'], true)) {
            $db->rollBack();
            api_error('There is no pending Rider application for this account.', 409);
        }

        $updates = [];
        $params = [];

        if (array_key_exists('application_address', $input)) {
            $updates[] = 'application_address = ?';
            $params[] = api_required_string($input, 'application_address', 255);
        }
        if (array_key_exists('application_age', $input)) {
            $age = filter_var($input['application_age'], FILTER_VALIDATE_INT);
            if ($age === false || $age < 18 || $age > 100) {
                $db->rollBack();
                api_error('Application age must be between 18 and 100.');
            }
            $updates[] = 'application_age = ?';
            $params[] = $age;
        }
        if (array_key_exists('application_phone', $input)) {
            $phone = api_required_string($input, 'application_phone', 32);
            if (!preg_match('/^\d{11}$/D', $phone)) {
                $db->rollBack();
                api_error('Mobile number must be exactly 11 digits.');
            }
            $updates[] = 'application_phone = ?';
            $params[] = $phone;
        }
        if (array_key_exists('facebook_name', $input)) {
            $fbName = api_optional_string($input, 'facebook_name', 120);
            $updates[] = 'facebook_name = ?';
            $params[] = $fbName === '' ? null : $fbName;
        }
        if (array_key_exists('facebook_link', $input)) {
            $fbLink = api_optional_string($input, 'facebook_link', 500);
            if ($fbLink !== null && $fbLink !== '') {
                if (!preg_match('#^https?://#i', $fbLink)) {
                    $fbLink = 'https://' . $fbLink;
                }
                if (filter_var($fbLink, FILTER_VALIDATE_URL) === false) {
                    $db->rollBack();
                    api_error('Enter a valid Facebook profile link.');
                }
            } else {
                $fbLink = null;
            }
            $updates[] = 'facebook_link = ?';
            $params[] = $fbLink;
        }
        if (array_key_exists('vehicle_type', $input)) {
            $vehicleType = $input['vehicle_type'];
            if (!is_string($vehicleType) || ($vehicleType = api_vehicle_type_name($vehicleType)) === null) {
                $db->rollBack();
                api_error('Choose a vehicle type from the available options.');
            }
            $updates[] = 'vehicle_type = ?';
            $params[] = $vehicleType;
        }
        if (array_key_exists('vehicle_make', $input)) {
            $updates[] = 'vehicle_make = ?';
            $params[] = api_required_string($input, 'vehicle_make', 80);
        }
        if (array_key_exists('vehicle_model', $input)) {
            $updates[] = 'vehicle_model = ?';
            $params[] = api_required_string($input, 'vehicle_model', 80);
        }
        if (array_key_exists('year_model', $input)) {
            $yearModel = filter_var($input['year_model'], FILTER_VALIDATE_INT);
            if ($yearModel === false || $yearModel < 1900 || $yearModel > (int) gmdate('Y') + 1) {
                $db->rollBack();
                api_error('Year model must be a valid four-digit year.');
            }
            $updates[] = 'year_model = ?';
            $params[] = $yearModel;
        }
        if (array_key_exists('plate_number', $input)) {
            $plateNumber = strtoupper(api_required_string($input, 'plate_number', 32));
            $duplicatePlate = $db->prepare('SELECT 1 FROM vehicles WHERE plate_number = ? LIMIT 1');
            $duplicatePlate->execute([$plateNumber]);
            if ($duplicatePlate->fetchColumn()) {
                $db->rollBack();
                api_error('The vehicle plate is already assigned to another Rider.', 409);
            }
            $updates[] = 'plate_number = ?';
            $params[] = $plateNumber;
        }
        $dateFields = [
            'registration_valid_until' => 'Vehicle registration',
            'drivers_license_valid_until' => 'Driver’s license',
            'franchise_valid_until' => 'Franchise',
        ];
        foreach ($dateFields as $field => $label) {
            if (!array_key_exists($field, $input)) {
                continue;
            }
            $date = api_required_string($input, $field, 10);
            $parsed = preg_match('/^\d{4}-\d{2}-\d{2}$/D', $date)
                ? DateTimeImmutable::createFromFormat('!Y-m-d', $date)
                : false;
            if ($parsed === false || $parsed->format('Y-m-d') !== $date) {
                $db->rollBack();
                api_error($label . ' validity must be a valid date.');
            }
            $updates[] = $field . ' = ?';
            $params[] = $date;
        }
        if (array_key_exists('drivers_license_number', $input)) {
            $updates[] = 'drivers_license_number = ?';
            $params[] = api_required_string($input, 'drivers_license_number', 80);
        }
        if (array_key_exists('franchise_number', $input)) {
            $updates[] = 'franchise_number = ?';
            $params[] = api_required_string($input, 'franchise_number', 80);
        }
        $effectivePrimaryService = $application['primary_service'];
        if (array_key_exists('primary_service', $input)) {
            $effectivePrimaryService = api_required_string($input, 'primary_service', 80);
            $updates[] = 'primary_service = ?';
            $params[] = $effectivePrimaryService;
        }
        if (array_key_exists('secondary_services', $input)) {
            $secondary = $input['secondary_services'];
            if ($secondary !== null && !is_string($secondary)) {
                $db->rollBack();
                api_error('Secondary services must be text.');
            }
            $secondary = $secondary === null ? '' : trim($secondary);
            if (strlen($secondary) > 255) {
                $db->rollBack();
                api_error('Secondary services must be 255 characters or fewer.');
            }
            $updates[] = 'secondary_services = ?';
            $params[] = $secondary === '' ? null : $secondary;
        }
        $effectivePassengerCount = (int) $application['passenger_count'];
        if (array_key_exists('passenger_count', $input)) {
            $passengerCount = filter_var($input['passenger_count'], FILTER_VALIDATE_INT);
            if ($passengerCount === false || $passengerCount < 1 || $passengerCount > 50) {
                $db->rollBack();
                api_error('Passenger count must be between 1 and 50.');
            }
            $effectivePassengerCount = $passengerCount;
            $updates[] = 'passenger_count = ?';
            $params[] = $passengerCount;
        }
        if (strcasecmp((string) $effectivePrimaryService, 'Motor Taxi') === 0
            && $effectivePassengerCount !== 1) {
            $db->rollBack();
            api_error('Motor Taxi passenger count must be 1.');
        }
        if (array_key_exists('fare_type', $input)) {
            if ($input['fare_type'] !== 'Open Rate') {
                $db->rollBack();
                api_error('Fare type must be Open Rate.');
            }
            $updates[] = 'fare_type = ?';
            $params[] = 'Open Rate';
        }

        if ($updates !== []) {
            $params[] = $userId;
            $save = $db->prepare(
                'UPDATE rider_registration_applications SET ' . implode(', ', $updates)
                . " WHERE user_id = ? AND status = 'Pending'"
            );
            $save->execute($params);
        }
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_audit($actor, 'rider.application_updated', 'user', $userId);
    api_response(['user_id' => $userId, 'message' => 'Rider application updated.']);
}

function api_approve_rider_application(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO', 'NAV'], $actor);
    api_require_permission($actor, 'accounts.status');
    $input = api_input();
    $userId = api_positive_int($input, 'user_id');
    if (!api_rider_application_in_scope($actor, $userId)) {
        api_error('The Rider application is outside your organizational scope.', 403);
    }

    $db = database();
    $db->beginTransaction();
    try {
        $query = $db->prepare(
            "SELECT a.*, u.status AS account_status, r.name AS account_role
             FROM rider_registration_applications a
             JOIN users u ON u.id = a.user_id
             JOIN roles r ON r.id = u.role_id
             WHERE a.user_id = ? FOR UPDATE"
        );
        $query->execute([$userId]);
        $application = $query->fetch();
        if (!$application || !in_array($application['status'], ['Pending', 'Declined', 'Rejected'], true)) {
            $db->rollBack();
            api_error('There is no pending Rider application for this account.', 409);
        }
        if ($application['account_role'] !== 'CLB' || $application['account_status'] !== 'Active') {
            $db->rollBack();
            api_error('Only an active Commuter account can be approved as a Rider.', 409);
        }
        $duplicatePlate = $db->prepare(
            'SELECT 1 FROM vehicles WHERE plate_number = ? LIMIT 1'
        );
        $duplicatePlate->execute([$application['plate_number']]);
        if ($duplicatePlate->fetchColumn()) {
            $db->rollBack();
            api_error('The vehicle plate is already assigned to another Rider.', 409);
        }

        $profile = $db->prepare(
            'INSERT INTO rider_profiles
             (user_id, drivers_license_number, drivers_license_valid_until,
              franchise_number, franchise_valid_until, primary_service,
              secondary_services, passenger_count, fare_type, approved_at, approved_by)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, UTC_TIMESTAMP(), ?)'
        );
        $profile->execute([
            $userId,
            $application['drivers_license_number'],
            $application['drivers_license_valid_until'],
            $application['franchise_number'],
            $application['franchise_valid_until'],
            $application['primary_service'],
            $application['secondary_services'],
            $application['passenger_count'],
            $application['fare_type'],
            (int) $actor['id'],
        ]);
        $vehicle = $db->prepare(
            "INSERT INTO vehicles
             (rider_user_id, make, model, year_model, color, plate_number,
              registration_valid_until, serial_number, vehicle_type, photo_path,
              photo_front_path, photo_left_path, photo_right_path, photo_back_path)
             VALUES (?, ?, ?, ?, 'Not specified', ?, ?, NULL, ?, ?, ?, ?, ?, ?)"
        );
        $vehicle->execute([
            $userId,
            $application['vehicle_make'],
            $application['vehicle_model'],
            $application['year_model'],
            $application['plate_number'],
            $application['registration_valid_until'],
            $application['vehicle_type'],
            $application['photo_front_path'],
            $application['photo_front_path'],
            $application['photo_left_path'],
            $application['photo_right_path'],
            $application['photo_back_path'],
        ]);
        $update = $db->prepare(
            "UPDATE rider_registration_applications
             SET status = 'Approved', resubmit_phase = NULL, decline_reason = NULL, reviewed_by = ?, reviewed_at = UTC_TIMESTAMP()
             WHERE user_id = ? AND status IN ('Pending', 'Declined', 'Rejected')"
        );
        $update->execute([(int) $actor['id'], $userId]);
        if ($update->rowCount() !== 1) {
            throw new RuntimeException('The Rider application approval could not be finalized.');
        }
        if (!empty($application['referral_user_id'])) {
            $refId = (int) $application['referral_user_id'];
            $db->prepare(
                'UPDATE users SET parent_user_id = ? WHERE id = ? AND parent_user_id IS NULL'
            )->execute([$refId, $userId]);
            $db->prepare(
                'INSERT IGNORE INTO account_relationships (parent_user_id, child_user_id) VALUES (?, ?)'
            )->execute([$refId, $userId]);
        }
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_audit($actor, 'rider.application_approved', 'user', $userId);
    api_response(['user_id' => $userId, 'status' => 'Approved']);
}

function api_decline_rider_application(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO', 'NAV'], $actor);
    api_require_permission($actor, 'accounts.status');
    $input = api_input();
    $userId = api_positive_int($input, 'user_id');
    $reason = $input['reason'] ?? '';
    if (!is_string($reason) || strlen($reason) > 2000) {
        api_error('The initial decline note must be 500 characters or fewer.');
    }
    $finalDecline = !empty($input['final_decline']);
    if (!api_rider_application_in_scope($actor, $userId)) {
        api_error('The Rider application is outside your organizational scope.', 403);
    }

    $trimmedReason = trim($reason);
    if ($finalDecline) {
        $db = database();
        $existing = $db->prepare(
            "SELECT photo_front_path, photo_left_path, photo_right_path, photo_back_path
             FROM rider_registration_applications
             WHERE user_id = ? AND status IN ('Rejected', 'Declined')
             LIMIT 1"
        );
        $existing->execute([$userId]);
        $row = $existing->fetch();
        if (!$row) {
            api_error('Only an initially declined Rider application can be declined here.', 409);
        }
        $delete = $db->prepare(
            "DELETE FROM rider_registration_applications
             WHERE user_id = ? AND status IN ('Rejected', 'Declined')"
        );
        $delete->execute([$userId]);
        if ($delete->rowCount() !== 1) {
            api_error('Only an initially declined Rider application can be declined here.', 409);
        }
        foreach ($row as $path) {
            if (is_string($path) && $path !== '') {
                api_delete_profile_photo($path, 'vehicles');
            }
        }
        $db->prepare(
            'INSERT INTO notifications (user_id, type, title, message) VALUES (?, ?, ?, ?)'
        )->execute([
            $userId,
            'rider.application_declined',
            'Your Application',
            $trimmedReason !== ''
                ? "Your Rider application was declined ($trimmedReason). Please submit a new application from the start."
                : 'Your Rider application was declined. Please submit a new application from the start.',
        ]);
        api_audit(
            $actor,
            'rider.application_final_declined',
            'user',
            $userId,
            ['reason' => $trimmedReason],
        );
        api_response(['user_id' => $userId, 'status' => 'Deleted']);
    }

    $resubmitPhase = $input['resubmit_phase'] ?? 'personal';
    if (!is_string($resubmitPhase) || !in_array($resubmitPhase, ['personal', 'vehicle', 'services_photos'], true)) {
        api_error('Choose a valid registration phase to resubmit.');
    }

    $update = database()->prepare(
        "UPDATE rider_registration_applications
         SET status = 'Rejected', resubmit_phase = ?, decline_reason = ?, reviewed_by = ?, reviewed_at = UTC_TIMESTAMP()
         WHERE user_id = ? AND status = 'Pending'"
    );
    $update->execute([$resubmitPhase, $trimmedReason !== '' ? $trimmedReason : null, (int) $actor['id'], $userId]);
    if ($update->rowCount() !== 1) {
        api_error('There is no pending Rider application for this account.', 409);
    }

    api_audit(
        $actor,
        'rider.application_initially_declined',
        'user',
        $userId,
        ['reason' => $trimmedReason, 'resubmit_phase' => $resubmitPhase],
    );
    api_response(['user_id' => $userId, 'status' => 'Rejected', 'resubmit_phase' => $resubmitPhase]);
}

function api_update_account(array $actor): never
{
    api_method('POST');
    api_require_permission($actor, 'accounts.status');
    $input = api_input();
    $accountId = api_positive_int($input, 'user_id');
    if (!api_account_is_in_scope($actor, $accountId)) {
        api_error('The account is outside your organizational scope.', 403);
    }

    $email = strtolower(api_required_string($input, 'email', 190));
    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        api_error('A valid email address is required.');
    }
    $username = isset($input['username']) && is_string($input['username'])
        ? strtolower(trim($input['username']))
        : null;
    if ($username === '') {
        $username = null;
    }
    if ($username !== null && !preg_match('/^[a-z][a-z0-9._-]{2,31}$/D', $username)) {
        api_error('Username must be 3 to 32 characters and start with a letter. Use only letters, numbers, dots, underscores, or hyphens.');
    }
    $firstName = api_required_string($input, 'first_name', 80);
    $lastName = api_required_string($input, 'last_name', 80);
    $middleName = isset($input['middle_name']) && is_string($input['middle_name'])
        ? trim($input['middle_name'])
        : null;
    $phone = isset($input['phone']) && is_string($input['phone']) ? trim($input['phone']) : null;
    $address = isset($input['address']) && is_string($input['address']) ? trim($input['address']) : null;
    $birthdate = isset($input['birthdate']) && is_string($input['birthdate']) ? trim($input['birthdate']) : null;

    if ($middleName === '') $middleName = null;
    if ($phone === '') $phone = null;
    if ($address === '') $address = null;
    if ($birthdate === '') $birthdate = null;
    if ($phone !== null && !preg_match('/^\d{11}$/', $phone)) {
        api_error('Mobile number must contain exactly 11 digits.');
    }
    if ($address !== null && strlen($address) > 255) {
        api_error('Address must be 255 characters or fewer.');
    }
    if ($birthdate !== null) {
        $date = DateTimeImmutable::createFromFormat('!Y-m-d', $birthdate);
        if ($date === false || $date->format('Y-m-d') !== $birthdate || $birthdate >= gmdate('Y-m-d')) {
            api_error('Birthdate must be a valid date before today.');
        }
    }
    $newPasswordHash = null;
    if (isset($input['password']) && is_string($input['password']) && $input['password'] !== '') {
        if (strlen($input['password']) < 6 || strlen($input['password']) > 200) {
            api_error('Password must contain between 6 and 200 characters.');
        }
        $newPasswordHash = password_hash($input['password'], PASSWORD_DEFAULT);
    }

    $db = database();
    $emailCheck = $db->prepare('SELECT id FROM users WHERE email = ? AND id <> ? LIMIT 1');
    $emailCheck->execute([$email, $accountId]);
    if ($emailCheck->fetchColumn()) {
        api_error('An account with this email already exists.', 409);
    }
    if ($username !== null) {
        $usernameCheck = $db->prepare('SELECT id FROM users WHERE username = ? AND id <> ? LIMIT 1');
        $usernameCheck->execute([$username, $accountId]);
        if ($usernameCheck->fetchColumn()) {
            api_error('An account with this username already exists.', 409);
        }
    }

    if ($newPasswordHash !== null) {
        $update = $db->prepare(
            'UPDATE users SET username = ?, email = ?, phone = ?, first_name = ?, middle_name = ?, last_name = ?, birthdate = ?, address = ?, password_hash = ? WHERE id = ?'
        );
        $update->execute([$username, $email, $phone, $firstName, $middleName, $lastName, $birthdate, $address, $newPasswordHash, $accountId]);
    } else {
        $update = $db->prepare(
            'UPDATE users SET username = ?, email = ?, phone = ?, first_name = ?, middle_name = ?, last_name = ?, birthdate = ?, address = ? WHERE id = ?'
        );
        $update->execute([$username, $email, $phone, $firstName, $middleName, $lastName, $birthdate, $address, $accountId]);
    }
    api_audit($actor, 'account.updated', 'user', $accountId, [
        'email' => $email,
        'first_name' => $firstName,
        'last_name' => $lastName,
    ]);
    api_response(['message' => 'Account information updated.']);
}

function api_change_account_status(array $actor): never
{
    api_method('POST');
    api_require_permission($actor, 'accounts.status');
    $input = api_input();
    $accountId = api_positive_int($input, 'user_id');
    $status = $input['status'] ?? null;
    if (!is_string($status) || !in_array($status, ['Active', 'Suspended', 'Disabled'], true)) {
        api_error('Status must be Active, Suspended, or Disabled.');
    }
    if (!api_account_is_in_scope($actor, $accountId)) {
        api_error('The account is outside your organizational scope.', 403);
    }

    $db = database();
    $query = $db->prepare(
        'SELECT u.id, u.status, r.name AS role
         FROM users u JOIN roles r ON r.id = u.role_id WHERE u.id = ?'
    );
    $query->execute([$accountId]);
    $account = $query->fetch();
    if (!$account || ($actor['role'] !== 'CEO' && in_array($account['role'], ['CEO', 'AXMA', 'BCS', 'BNK'], true))) {
        api_error('The account cannot be managed by this user.', 403);
    }
    if ($account['role'] === 'CLP' && $status === 'Active') {
        if ($account['status'] === 'Pending') {
            api_error('Rider accounts must be approved through the NAV approval action.');
        }
        if (!in_array($actor['role'], ['CEO', 'NAV'], true)) {
            api_error('Only NAV may reactivate a Rider account.', 403);
        }
    }

    $update = $db->prepare('UPDATE users SET status = ? WHERE id = ?');
    $update->execute([$status, $accountId]);
    if ($account['role'] === 'CLP' && $status === 'Active') {
        $approve = $db->prepare(
            'UPDATE rider_profiles SET approved_at = UTC_TIMESTAMP(), approved_by = ? WHERE user_id = ?'
        );
        $approve->execute([$actor['id'], $accountId]);
    } elseif ($account['role'] === 'CLP') {
        $revoke = $db->prepare(
            'UPDATE rider_profiles SET approved_at = NULL, approved_by = NULL, online = 0, available = 0
             WHERE user_id = ?'
        );
        $revoke->execute([$accountId]);
    }
    api_audit($actor, 'account.status_changed', 'user', $accountId, ['status' => $status]);
    api_response(['message' => 'Account status updated.']);
}

function api_approve_account(array $actor): never
{
    api_method('POST');
    api_require_permission($actor, 'accounts.status');
    $input = api_input();
    $accountId = api_positive_int($input, 'user_id');
    if (!api_account_is_in_scope($actor, $accountId)) {
        api_error('The account is outside your organizational scope.', 403);
    }

    $db = database();
    $query = $db->prepare(
        'SELECT u.id, u.status, r.name AS role FROM users u JOIN roles r ON r.id = u.role_id WHERE u.id = ?'
    );
    $query->execute([$accountId]);
    $account = $query->fetch();
    if (!$account) {
        api_error('The account could not be found.', 404);
    }
    if ($account['role'] === 'CLP'
        && !in_array($actor['role'], ['CEO', 'NAV'], true)) {
        api_error('Only NAV may approve Rider accounts.', 403);
    }
    if ($account['role'] === 'CLB') {
        api_error('Commuter accounts do not require approval.', 409);
    }
    if ($actor['role'] !== 'CEO' && in_array($account['role'], ['CEO', 'AXMA', 'BCS', 'BNK'], true)) {
        api_error('The account cannot be managed by this user.', 403);
    }
    if (in_array($account['status'], ['Suspended', 'Disabled'], true)) {
        api_error('Activate the account before approving it.');
    }

    $db->beginTransaction();
    try {
        $activate = $db->prepare(
            "UPDATE users SET status = 'Active',
                    email_verified_at = COALESCE(email_verified_at, UTC_TIMESTAMP())
             WHERE id = ?"
        );
        $activate->execute([$accountId]);
        if ($account['role'] === 'CLP') {
            $approve = $db->prepare(
                'UPDATE rider_profiles SET approved_at = UTC_TIMESTAMP(), approved_by = ? WHERE user_id = ?'
            );
            $approve->execute([$actor['id'], $accountId]);
        }
        api_audit($actor, 'account.approved', 'user', $accountId, ['role' => $account['role']]);
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_response(['message' => 'Account approved.', 'user_id' => $accountId, 'status' => 'Active']);
}

function api_create_service_area(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $input = api_input();
    $name = api_required_string($input, 'name', 160);
    $minLat = api_coordinate($input, 'min_latitude', -90, 90);
    $maxLat = api_coordinate($input, 'max_latitude', -90, 90);
    $minLng = api_coordinate($input, 'min_longitude', -180, 180);
    $maxLng = api_coordinate($input, 'max_longitude', -180, 180);
    $radius = isset($input['matching_radius_meters'])
        ? filter_var($input['matching_radius_meters'], FILTER_VALIDATE_INT)
        : API_DEFAULT_MATCH_RADIUS_METERS;
    if ($minLat >= $maxLat || $minLng >= $maxLng || $radius === false || $radius < 100 || $radius > API_MAX_MATCH_RADIUS_METERS) {
        api_error('Service-area bounds or matching radius are invalid.');
    }

    $unitId = api_positive_int($input, 'organizational_unit_id');
    $unit = database()->prepare(
        "SELECT id FROM organizational_units WHERE id = ? AND status = 'Active'"
    );
    $unit->execute([$unitId]);
    if (!$unit->fetchColumn()) {
        api_error('Service-area unit does not exist or is inactive.');
    }
    $query = database()->prepare(
        'INSERT INTO service_areas
         (organizational_unit_id, name, min_latitude, max_latitude, min_longitude, max_longitude, matching_radius_meters)
         VALUES (?, ?, ?, ?, ?, ?, ?)'
    );
    $query->execute([$unitId, $name, $minLat, $maxLat, $minLng, $maxLng, $radius]);
    $id = (int) database()->lastInsertId();
    api_audit($actor, 'service_area.created', 'service_area', $id);
    api_response(['id' => $id], 201);
}

function api_update_location(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLP', 'CLB'], $actor);
    $input = api_input();
    $latitude = api_coordinate($input, 'latitude', -90, 90);
    $longitude = api_coordinate($input, 'longitude', -180, 180);
    $accuracy = isset($input['accuracy_meters'])
        ? filter_var($input['accuracy_meters'], FILTER_VALIDATE_FLOAT)
        : null;
    if ($accuracy !== null && ($accuracy === false || $accuracy < 0 || $accuracy > 10000)) {
        api_error('Location accuracy is invalid.');
    }
    if (isset($input['recorded_at'])) {
        $recorded = is_string($input['recorded_at']) ? strtotime($input['recorded_at']) : false;
        // A device GPS fix can legitimately arrive minutes late, so only an
        // implausible clock is refused; the row is always stamped server-side.
        if ($recorded === false || $recorded > time() + 300) {
            api_error('Location timestamp is invalid.');
        }
    }
    if ($actor['role'] === 'CLP') {
        $eligibility = database()->prepare(
            "SELECT 1 FROM rider_profiles rp JOIN users u ON u.id = rp.user_id
             WHERE rp.user_id = ? AND rp.approved_at IS NOT NULL AND u.status = 'Active'"
        );
        $eligibility->execute([$actor['id']]);
        if (!$eligibility->fetchColumn()) {
            api_error('Only active, approved Riders may update a shareable location.', 403);
        }
    }

    $db = database();
    // Precision arbitration. A browser with no Wi-Fi or cellular radio can only
    // answer an IP-level estimate, and it stamps that with a confidence radius it
    // has not earned. The person's phone, open on the same account, reports real
    // GPS. Neither device knows about the other, so the shared row is the only
    // place the disagreement can be settled: while a genuinely tight fix is
    // recent, a much coarser report is refused rather than allowed to overwrite it,
    // and the retained coordinates come back so the reporting device can display
    // where the person actually is instead of its own guess.
    $held = $db->prepare(
        'SELECT latitude, longitude, accuracy_meters,
                TIMESTAMPDIFF(SECOND, recorded_at, UTC_TIMESTAMP()) AS age_seconds
         FROM current_locations WHERE user_id = ?'
    );
    $held->execute([$actor['id']]);
    $incumbent = $held->fetch();
    if ($incumbent !== false
        && $accuracy !== null
        && $incumbent['accuracy_meters'] !== null
        && (float) $incumbent['accuracy_meters'] <= API_PRECISE_FIX_METERS
        && $accuracy >= (float) $incumbent['accuracy_meters'] * API_COARSE_REPORT_FACTOR
        && (int) $incumbent['age_seconds'] <= API_PRECISE_HOLD_SECONDS) {
        // Refresh the presence timestamp without overwriting the tighter fix.
        $touch = $db->prepare('UPDATE current_locations SET recorded_at = UTC_TIMESTAMP() WHERE user_id = ?');
        $touch->execute([$actor['id']]);
        api_response([
            'message' => 'Held a more precise position from another of your devices.',
            'held' => true,
            'latitude' => (float) $incumbent['latitude'],
            'longitude' => (float) $incumbent['longitude'],
            'accuracy_meters' => (float) $incumbent['accuracy_meters'],
        ]);
    }

    $query = $db->prepare(
        'INSERT INTO current_locations (user_id, latitude, longitude, accuracy_meters, recorded_at)
         VALUES (?, ?, ?, ?, UTC_TIMESTAMP())
         ON DUPLICATE KEY UPDATE latitude = VALUES(latitude), longitude = VALUES(longitude),
           accuracy_meters = VALUES(accuracy_meters), recorded_at = UTC_TIMESTAMP()'
    );
    $query->execute([$actor['id'], $latitude, $longitude, $accuracy === null ? null : (float) $accuracy]);
    api_response([
        'message' => 'Location updated.',
        'held' => false,
        'latitude' => $latitude,
        'longitude' => $longitude,
        'accuracy_meters' => $accuracy === null ? null : (float) $accuracy,
    ]);
}

function api_set_availability(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLP'], $actor);
    $input = api_input();
    if (!isset($input['online'], $input['available']) || !is_bool($input['online']) || !is_bool($input['available'])) {
        api_error('online and available must be boolean values.');
    }

    $db = database();
    $db->beginTransaction();
    $query = $db->prepare(
        'SELECT approved_at FROM rider_profiles WHERE user_id = ? FOR UPDATE'
    );
    $query->execute([$actor['id']]);
    $profile = $query->fetch();
    if (!$profile || ($input['online'] && empty($profile['approved_at']))) {
        api_error('Only approved Riders may go online.', 403);
    }
    if ($input['online']) {
        // Having shared a position at all is the requirement; how long ago is not
        // a question here, because a backgrounded tab is not a Rider logging off.
        $location = $db->prepare(
            'SELECT 1 FROM current_locations WHERE user_id = ?'
        );
        $location->execute([$actor['id']]);
        if (!$location->fetchColumn()) {
            api_error('Update your location before going online.');
        }
    }
    $activeRide = $db->prepare(
        "SELECT 1 FROM rides WHERE rider_user_id = ? AND status IN ('Accepted', 'Arriving', 'In Progress') LIMIT 1"
    );
    $activeRide->execute([$actor['id']]);
    if ($activeRide->fetchColumn() && $input['available']) {
        api_error('Availability cannot be enabled during an assigned trip.', 409);
    }

    $update = $db->prepare(
        'UPDATE rider_profiles SET online = ?, available = ? WHERE user_id = ?'
    );
    $update->execute([$input['online'] ? 1 : 0, $input['online'] && $input['available'] ? 1 : 0, $actor['id']]);
    $db->commit();
    api_response(['online' => $input['online'], 'available' => $input['online'] && $input['available']]);
}

function api_get_availability(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLP'], $actor);
    $query = database()->prepare(
        'SELECT online, available, approved_at, service_area_id, ringtone_path
         FROM rider_profiles WHERE user_id = ?'
    );
    $query->execute([$actor['id']]);
    $profile = $query->fetch();
    if (!$profile) {
        api_error('Rider profile not found.', 404);
    }
    $vehicle = database()->prepare(
        "SELECT vehicle_type, make, model, color, plate_number
         FROM vehicles
         WHERE rider_user_id = ? AND approval_status <> 'Rejected'
         ORDER BY (approved_at IS NULL), approved_at DESC, created_at DESC LIMIT 1"
    );
    $vehicle->execute([$actor['id']]);
    $vehicleDetails = $vehicle->fetch() ?: [];
    api_response([
        'online' => (bool) $profile['online'],
        'available' => (bool) $profile['available'],
        'approved' => $profile['approved_at'] !== null,
        'service_area_id' => $profile['service_area_id'] === null ? null : (int) $profile['service_area_id'],
        'vehicle_type' => $vehicleDetails['vehicle_type'] ?? null,
        'make' => $vehicleDetails['make'] ?? null,
        'model' => $vehicleDetails['model'] ?? null,
        'color' => $vehicleDetails['color'] ?? null,
        'plate_number' => $vehicleDetails['plate_number'] ?? null,
        // Carried on the call the dashboard already makes when a Rider signs
        // in, so a ringtone can play without another round trip first.
        'ringtone_path' => $profile['ringtone_path'],
    ]);
}

function api_rider_ringtones(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLP'], $actor);
    $profile = api_ringtone_profile($actor);
    api_response([
        'ringtone_path' => $profile['ringtone_path'],
        'upload_path' => $profile['ringtone_upload_path'],
        'builtins' => api_list_builtin_ringtones(),
    ]);
}

function api_set_rider_ringtone(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLP'], $actor);
    $input = api_input();
    $profile = api_ringtone_profile($actor);
    $db = database();

    $upload = api_decode_ringtone($input['ringtone_base64'] ?? null);
    if ($upload !== null) {
        $stored = api_store_profile_photo(
            $upload['binary'],
            $upload['extension'],
            API_RINGTONE_UPLOAD_FOLDER,
            'Ringtone'
        );
        try {
            $update = $db->prepare(
                'UPDATE rider_profiles SET ringtone_path = ?, ringtone_upload_path = ? WHERE user_id = ?'
            );
            $update->execute([$stored, $stored, (int) $actor['id']]);
        } catch (Throwable $exception) {
            api_delete_profile_photo($stored, API_RINGTONE_UPLOAD_FOLDER);
            throw $exception;
        }
        // One tone per Rider: the clip it replaces is removed only after the
        // row points at the new one, and only from the Rider upload folder.
        api_delete_profile_photo($profile['ringtone_upload_path'], API_RINGTONE_UPLOAD_FOLDER);
        api_audit($actor, 'rider.ringtone_uploaded', 'user', (int) $actor['id'], [
            'extension' => $upload['extension'],
        ]);
        api_response(['ringtone_path' => $stored, 'upload_path' => $stored]);
    }

    if (!array_key_exists('ringtone_path', $input)) {
        api_error('Choose a ringtone or upload an audio file.');
    }
    $selection = $input['ringtone_path'];
    if ($selection === null || $selection === '') {
        $update = $db->prepare('UPDATE rider_profiles SET ringtone_path = NULL WHERE user_id = ?');
        $update->execute([(int) $actor['id']]);
        api_audit($actor, 'rider.ringtone_cleared', 'user', (int) $actor['id']);
        api_response(['ringtone_path' => null, 'upload_path' => $profile['ringtone_upload_path']]);
    }
    if (!is_string($selection) || !in_array(
        $selection,
        array_merge(
            array_column(api_list_builtin_ringtones(), 'path'),
            $profile['ringtone_upload_path'] === null ? [] : [$profile['ringtone_upload_path']]
        ),
        true
    )) {
        // The value is a path the client chose, so it is only ever accepted as
        // an exact member of what this Rider may hear. Nothing is opened, and
        // a built-in is never deleted when the selection moves off it.
        api_error('That ringtone is not available.', 404);
    }

    $update = $db->prepare('UPDATE rider_profiles SET ringtone_path = ? WHERE user_id = ?');
    $update->execute([$selection, (int) $actor['id']]);
    api_audit($actor, 'rider.ringtone_updated', 'user', (int) $actor['id']);
    api_response(['ringtone_path' => $selection, 'upload_path' => $profile['ringtone_upload_path']]);
}

function api_ringtone_profile(array $actor): array
{
    $query = database()->prepare(
        'SELECT ringtone_path, ringtone_upload_path FROM rider_profiles WHERE user_id = ?'
    );
    $query->execute([(int) $actor['id']]);
    $profile = $query->fetch();
    if (!$profile) {
        api_error('Rider profile not found.', 404);
    }

    return $profile;
}

function api_activate_due_scheduled_requests(PDO $db): void
{
    $db->beginTransaction();
    try {
        $expireStale = $db->prepare(
            "UPDATE ride_requests SET status = 'Expired'
             WHERE status = 'Scheduled'
               AND scheduled_pickup_at < UTC_TIMESTAMP() - INTERVAL 30 DAY"
        );
        $expireStale->execute();

        $due = $db->prepare(
            "SELECT q.id, q.selected_rider_user_id,
                    c.first_name AS commuter_first_name, q.pickup_label
             FROM ride_requests q
             JOIN users c ON c.id = q.commuter_user_id
             WHERE q.status = 'Scheduled'
               AND q.scheduled_pickup_at <= UTC_TIMESTAMP()
               AND q.scheduled_pickup_at >= UTC_TIMESTAMP() - INTERVAL 30 DAY
             ORDER BY q.id
             FOR UPDATE"
        );
        $due->execute();
        $dueRequests = $due->fetchAll();

        $activate = $db->prepare(
            "UPDATE ride_requests
             SET status = 'Requested', expires_at = UTC_TIMESTAMP() + INTERVAL 30 SECOND
             WHERE id = ? AND status = 'Scheduled'
               AND scheduled_pickup_at <= UTC_TIMESTAMP()
               AND scheduled_pickup_at >= UTC_TIMESTAMP() - INTERVAL 30 DAY"
        );
        $notify = $db->prepare(
            "INSERT INTO notifications (user_id, type, title, message)
             VALUES (?, 'ride.requested', 'Scheduled ride ready', ?)"
        );
        foreach ($dueRequests as $dueRequest) {
            $activate->execute([(int) $dueRequest['id']]);
            if ($activate->rowCount() !== 1 || $dueRequest['selected_rider_user_id'] === null) {
                continue;
            }
            $notify->execute([
                (int) $dueRequest['selected_rider_user_id'],
                $dueRequest['commuter_first_name'] . ' scheduled a ride from '
                    . ($dueRequest['pickup_label'] === null || $dueRequest['pickup_label'] === ''
                        ? 'your area'
                        : $dueRequest['pickup_label']) . ' and it is now ready.',
            ]);
        }
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }
}

function api_nearby_requests(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLP'], $actor);
    $db = database();
    api_activate_due_scheduled_requests($db);
    $expire = database()->prepare(
        "UPDATE ride_requests SET status = 'Expired'
         WHERE status = 'Requested' AND expires_at <= UTC_TIMESTAMP()"
    );
    $expire->execute();
    $query = database()->prepare(
        "SELECT q.id, q.id AS request_id,
                q.pickup_latitude, q.pickup_longitude, q.pickup_label,
                q.destination_latitude, q.destination_longitude, q.destination_label,
                commuter.id AS commuter_user_id,
                q.expires_at, q.status, q.scheduled_pickup_at,
                commuter.first_name AS commuter_first_name,
                commuter.photo_path AS commuter_photo_path,
                commuter.created_at AS commuter_created_at,
                ROUND(ST_Distance_Sphere(POINT(l.longitude, l.latitude),
                  POINT(q.pickup_longitude, q.pickup_latitude))) AS distance_meters,
                q.created_at
         FROM ride_requests q
         JOIN users commuter ON commuter.id = q.commuter_user_id
         LEFT JOIN service_areas a ON a.id = q.service_area_id AND a.status = 'Active'
         LEFT JOIN current_locations l ON l.user_id = ?
         JOIN rider_profiles rp ON rp.user_id = ?
         JOIN users rider ON rider.id = rp.user_id
                 WHERE (
                                 (q.status = 'Requested' AND q.expires_at > UTC_TIMESTAMP())
                                 OR (q.status = 'Scheduled' AND q.scheduled_pickup_at > UTC_TIMESTAMP())
                             )
           AND rp.approved_at IS NOT NULL AND rider.status = 'Active'
           AND (q.selected_rider_user_id IS NULL OR q.selected_rider_user_id = rp.user_id)
           AND NOT EXISTS (
             SELECT 1 FROM rider_request_rejections rejection
             WHERE rejection.ride_request_id = q.id AND rejection.rider_user_id = rp.user_id
           )
           AND (
                 -- Direct requests remain visible to their selected Rider even
                 -- when the Rider is offline or has no current location row.
                 q.selected_rider_user_id = rp.user_id
                 OR (
                      rp.online = 1 AND rp.available = 1
                      AND l.user_id IS NOT NULL
                      AND (rp.service_area_id IS NULL OR q.service_area_id IS NULL
                           OR rp.service_area_id = q.service_area_id)
                      AND ST_Distance_Sphere(POINT(l.longitude, l.latitude),
                            POINT(q.pickup_longitude, q.pickup_latitude))
                          <= COALESCE(a.matching_radius_meters, " . API_DEFAULT_MATCH_RADIUS_METERS . ")
                    )
               )
         ORDER BY distance_meters ASC LIMIT 50"
    );
    $query->execute([$actor['id'], $actor['id']]);
    api_response(['requests' => $query->fetchAll()]);
}

function api_rider_effective_passenger_count(
    ?int $profilePassengerCount,
    ?string $primaryService,
    ?string $vehicleType
): ?int {
    if ($profilePassengerCount !== null && $profilePassengerCount >= 1) {
        return $profilePassengerCount;
    }
    $service = strtolower(trim((string) ($primaryService ?? '')));
    $type = strtolower(trim((string) ($vehicleType ?? '')));
    if ($service === 'motor taxi' || $type === 'motorcycle' || $type === 'motor taxi') {
        return 1;
    }
    return null;
}

function api_nearby_riders(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLB'], $actor);
    $query = database()->prepare(
        "SELECT l.latitude, l.longitude FROM current_locations l
         WHERE l.user_id = ?"
    );
    $query->execute([$actor['id']]);
    $commuterLocation = $query->fetch();
    if (!$commuterLocation) {
        api_error('Update your location to find nearby Riders.', 409);
    }

    $riders = database()->prepare(
        "SELECT u.id, u.first_name, u.photo_path, cl.latitude, cl.longitude,
                rp.available,
                COALESCE(rp.passenger_count, reg.passenger_count) AS passenger_count,
                rp.primary_service,
                EXISTS (
                  SELECT 1 FROM rides active_ride
                  WHERE active_ride.rider_user_id = rp.user_id
                    AND active_ride.status IN ('Accepted', 'Arriving', 'In Progress')
                ) AS on_trip,
                v.make, v.model, v.color, v.vehicle_type,
                v.photo_path AS vehicle_photo_path,
                ROUND(ST_Distance_Sphere(POINT(cl.longitude, cl.latitude), POINT(?, ?))) AS distance_meters,
                TIMESTAMPDIFF(SECOND, cl.recorded_at, UTC_TIMESTAMP()) AS position_age_seconds,
                cl.recorded_at > " . api_position_fresh_cutoff() . " AS position_fresh
         FROM rider_profiles rp
         JOIN users u ON u.id = rp.user_id
         JOIN current_locations cl ON cl.user_id = rp.user_id
         LEFT JOIN rider_registration_applications reg
           ON reg.user_id = rp.user_id AND reg.status = 'Approved'
         LEFT JOIN service_areas a ON a.id = rp.service_area_id AND a.status = 'Active'
         LEFT JOIN vehicles v ON v.id = (
             SELECT approved_vehicle.id
             FROM vehicles approved_vehicle
             WHERE approved_vehicle.rider_user_id = rp.user_id
               AND approved_vehicle.approved_at IS NOT NULL
             ORDER BY approved_vehicle.approved_at DESC, approved_vehicle.id DESC
             LIMIT 1
         )
         WHERE u.status = 'Active' AND rp.approved_at IS NOT NULL
           AND rp.online = 1
           AND rp.available = 1
           AND rp.user_id <> ?
           AND cl.recorded_at >= DATE_SUB(UTC_TIMESTAMP(), INTERVAL 35 SECOND)
           AND EXISTS (
             SELECT 1 FROM auth_sessions rider_session
             WHERE rider_session.user_id = rp.user_id
               AND rider_session.revoked_at IS NULL
               AND rider_session.expires_at > UTC_TIMESTAMP()
               AND (rider_session.active_role IS NULL OR rider_session.active_role = 'CLP')
           )
           AND NOT EXISTS (
             SELECT 1 FROM rides active_ride
             WHERE active_ride.rider_user_id = rp.user_id
               AND active_ride.status IN ('Accepted', 'Arriving', 'In Progress')
           )
           AND NOT EXISTS (
             SELECT 1 FROM auth_sessions active_session
             WHERE active_session.user_id = rp.user_id
               AND active_session.revoked_at IS NULL
               AND active_session.active_role = 'CLB'
               AND active_session.expires_at > UTC_TIMESTAMP()
           )
           AND (a.id IS NULL OR a.organizational_unit_id = ?)
           AND ST_Distance_Sphere(POINT(cl.longitude, cl.latitude), POINT(?, ?))
               <= COALESCE(a.matching_radius_meters, " . API_DEFAULT_MATCH_RADIUS_METERS . ")
         ORDER BY position_fresh DESC, distance_meters ASC LIMIT 50"
    );
    $riders->execute([
        $commuterLocation['longitude'],
        $commuterLocation['latitude'],
        $actor['id'],
        $actor['organizational_unit_id'],
        $commuterLocation['longitude'],
        $commuterLocation['latitude'],
    ]);
    $result = array_map(static function (array $rider): array {
        $passengerCount = api_rider_effective_passenger_count(
            $rider['passenger_count'] !== null ? (int) $rider['passenger_count'] : null,
            is_string($rider['primary_service']) ? $rider['primary_service'] : null,
            is_string($rider['vehicle_type']) ? $rider['vehicle_type'] : null
        );
        return [
            'id' => (int) $rider['id'],
            'first_name' => $rider['first_name'],
            'photo_path' => $rider['photo_path'] ?: null,
            'latitude' => (float) $rider['latitude'],
            'longitude' => (float) $rider['longitude'],
            'passenger_count' => $passengerCount,
            'vehicle' => $rider['make'] ? [
                'make' => $rider['make'],
                'model' => $rider['model'],
                'color' => $rider['color'],
                'type' => $rider['vehicle_type'],
                'passenger_count' => $passengerCount,
                'photo_path' => $rider['vehicle_photo_path'] ?: null,
            ] : null,
            'distance_meters' => (int) $rider['distance_meters'],
            'position_age_seconds' => max(0, (int) $rider['position_age_seconds']),
            'position_fresh' => (bool) $rider['position_fresh'],
            'available' => (bool) $rider['available'],
            'on_trip' => (bool) $rider['on_trip'],
        ];
    }, $riders->fetchAll());
    api_response(['riders' => $result]);
}

function api_commuter_places(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLB'], $actor);
    $query = database()->prepare(
        'SELECT name, label, latitude, longitude
         FROM commuter_saved_places
         WHERE user_id = ?
         ORDER BY id'
    );
    $query->execute([$actor['id']]);
    $places = array_map(static fn (array $place): array => [
        'name' => $place['name'],
        'label' => $place['label'],
        'latitude' => (float) $place['latitude'],
        'longitude' => (float) $place['longitude'],
    ], $query->fetchAll());
    api_response(['places' => $places]);
}

function api_save_commuter_places(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLB'], $actor);
    $input = api_input();
    $places = $input['places'] ?? null;
    if (!is_array($places) || !array_is_list($places)) {
        api_error('places must be a list.');
    }

    $normalized = [];
    $names = [];
    foreach ($places as $place) {
        if (!is_array($place)) {
            api_error('Each saved place must be an object.');
        }
        $name = $place['name'] ?? null;
        $label = $place['label'] ?? null;
        $latitude = $place['latitude'] ?? null;
        $longitude = $place['longitude'] ?? null;
        if (!is_string($name) || trim($name) === '' || strlen(trim($name)) > 80) {
            api_error('Each saved place needs a name of at most 80 characters.');
        }
        if (!is_string($label) || trim($label) === '' || strlen(trim($label)) > 255) {
            api_error('Each saved place needs a label of at most 255 characters.');
        }
        if ((!is_int($latitude) && !is_float($latitude) && !is_string($latitude))
            || !is_numeric($latitude)
            || !is_finite((float) $latitude)
            || (float) $latitude < -90
            || (float) $latitude > 90) {
            api_error('Each saved place needs a valid latitude.');
        }
        if ((!is_int($longitude) && !is_float($longitude) && !is_string($longitude))
            || !is_numeric($longitude)
            || !is_finite((float) $longitude)
            || (float) $longitude < -180
            || (float) $longitude > 180) {
            api_error('Each saved place needs a valid longitude.');
        }

        $name = trim($name);
        $nameKey = strtolower($name);
        if (isset($names[$nameKey])) {
            api_error('Saved place names must be unique.');
        }
        $names[$nameKey] = true;
        $normalized[] = [
            'name' => $name,
            'label' => trim($label),
            'latitude' => (float) $latitude,
            'longitude' => (float) $longitude,
        ];
    }

    $db = database();
    $db->beginTransaction();
    try {
        $delete = $db->prepare('DELETE FROM commuter_saved_places WHERE user_id = ?');
        $delete->execute([$actor['id']]);
        $insert = $db->prepare(
            'INSERT INTO commuter_saved_places (user_id, name, label, latitude, longitude)
             VALUES (?, ?, ?, ?, ?)'
        );
        foreach ($normalized as $place) {
            $insert->execute([
                $actor['id'],
                $place['name'],
                $place['label'],
                $place['latitude'],
                $place['longitude'],
            ]);
        }
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_response(['places' => $normalized]);
}

function api_rider_details(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLB'], $actor);
    $riderId = filter_var($_GET['rider_id'] ?? null, FILTER_VALIDATE_INT);
    if ($riderId === false || $riderId < 1) {
        api_error('A valid rider_id is required.');
    }

    $query = database()->prepare(
        "SELECT u.id, u.first_name, u.last_name, u.photo_path AS rider_photo_path,
                rp.available,
                COALESCE(rp.passenger_count, reg.passenger_count) AS passenger_count,
                rp.primary_service,
                EXISTS (
                  SELECT 1 FROM rides active_ride
                  WHERE active_ride.rider_user_id = rp.user_id
                    AND active_ride.status IN ('Accepted', 'Arriving', 'In Progress')
                ) AS on_trip,
                v.make, v.model, v.color, v.plate_number, v.vehicle_type,
                v.photo_path AS vehicle_photo_path,
                (SELECT COUNT(*) FROM rides r WHERE r.rider_user_id = u.id AND r.status = 'Completed') AS total_rides,
                (SELECT ROUND(AVG(rr.rating), 2) FROM ride_ratings rr WHERE rr.rider_user_id = u.id) AS rating_average,
                (SELECT COUNT(*) FROM ride_ratings rr WHERE rr.rider_user_id = u.id) AS rating_count
         FROM users u
         JOIN rider_profiles rp ON rp.user_id = u.id
         LEFT JOIN rider_registration_applications reg
           ON reg.user_id = rp.user_id AND reg.status = 'Approved'
         LEFT JOIN service_areas a ON a.id = rp.service_area_id AND a.status = 'Active'
         LEFT JOIN vehicles v ON v.rider_user_id = u.id AND v.approved_at IS NOT NULL
         WHERE u.id = ? AND u.status = 'Active'
           AND rp.approved_at IS NOT NULL AND rp.online = 1
           AND (a.id IS NULL OR a.organizational_unit_id = ?)
         ORDER BY v.approved_at DESC LIMIT 1"
    );
    $query->execute([$riderId, $actor['organizational_unit_id']]);
    $rider = $query->fetch();
    if (!$rider) {
        api_error('This Rider is no longer available.', 404);
    }

    $reviewsQuery = database()->prepare(
        "SELECT rr.rating, rr.comment, c.photo_path AS commuter_photo_path,
                DATE_FORMAT(rr.created_at, '%Y-%m-%d') AS created_at,
                c.first_name AS commuter_first_name
         FROM ride_ratings rr
         LEFT JOIN users c ON c.id = rr.commuter_user_id
         WHERE rr.rider_user_id = ?
           AND rr.comment IS NOT NULL AND TRIM(rr.comment) <> ''
         ORDER BY rr.created_at DESC, rr.id DESC
         LIMIT 5"
    );
    $reviewsQuery->execute([$riderId]);
    $reviews = array_map(static fn (array $review): array => [
        'rating' => (int) $review['rating'],
        'comment' => $review['comment'],
        'created_at' => $review['created_at'],
        'commuter_name' => trim((string) ($review['commuter_first_name'] ?? '')) ?: 'Commuter',
        'commuter_photo_path' => $review['commuter_photo_path'] ?: null,
    ], $reviewsQuery->fetchAll());

    $passengerCount = api_rider_effective_passenger_count(
        $rider['passenger_count'] !== null ? (int) $rider['passenger_count'] : null,
        is_string($rider['primary_service']) ? $rider['primary_service'] : null,
        is_string($rider['vehicle_type']) ? $rider['vehicle_type'] : null
    );
    api_response([
        'rider' => [
            'id' => (int) $rider['id'],
            'name' => trim(($rider['first_name'] ?? '') . ' ' . ($rider['last_name'] ?? '')),
            'photo_path' => $rider['rider_photo_path'] ?: null,
            'verified' => true,
            'available' => (bool) $rider['available'],
            'on_trip' => (bool) $rider['on_trip'],
            'passenger_count' => $passengerCount,
            'vehicle' => $rider['make'] ? [
                'make' => $rider['make'],
                'model' => $rider['model'],
                'color' => $rider['color'],
                'plate_number' => $rider['plate_number'],
                'type' => $rider['vehicle_type'],
                'passenger_count' => $passengerCount,
                'photo_path' => $rider['vehicle_photo_path'] ?: null,
            ] : null,
            'total_rides' => (int) $rider['total_rides'],
            'rating_average' => $rider['rating_average'] === null
                ? null
                : (float) $rider['rating_average'],
            'rating_count' => (int) $rider['rating_count'],
            'reviews' => $reviews,
        ],
    ]);
}

function api_nearby_commuters(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLP'], $actor);
    $radius = isset($_GET['radius'])
        ? (int) $_GET['radius']
        : API_DEFAULT_MATCH_RADIUS_METERS;
    $radius = max(1000, min($radius, 20000));
    $query = database()->prepare(
        "SELECT l.latitude, l.longitude FROM current_locations l
         WHERE l.user_id = ?"
    );
    $query->execute([$actor['id']]);
    $riderLocation = $query->fetch();
    if (!$riderLocation) {
        api_error('Update your location to find nearby commuters.', 409);
    }

    $commuters = database()->prepare(
        "SELECT u.id, u.first_name, u.photo_path, cl.latitude, cl.longitude,
                TIMESTAMPDIFF(SECOND, cl.recorded_at, UTC_TIMESTAMP()) AS position_age_seconds,
                EXISTS (
                  SELECT 1 FROM rides ar
                  WHERE ar.commuter_user_id = u.id
                    AND ar.status IN ('Accepted', 'Arriving', 'In Progress')
                ) AS has_active_ride,
                ROUND(ST_Distance_Sphere(POINT(cl.longitude, cl.latitude), POINT(?, ?))) AS distance_meters
         FROM users u
         JOIN roles r ON r.id = u.role_id
         JOIN current_locations cl ON cl.user_id = u.id
         WHERE r.name = 'CLB' AND u.status = 'Active'
           AND u.id <> ?
           AND (
             cl.recorded_at >= UTC_TIMESTAMP() - INTERVAL 20 SECOND
             OR EXISTS (
               SELECT 1 FROM rides ar
               WHERE ar.commuter_user_id = u.id
                 AND ar.status IN ('Accepted', 'Arriving', 'In Progress')
             )
           )
           AND EXISTS (
             SELECT 1 FROM auth_sessions s
             WHERE s.user_id = u.id
               AND s.revoked_at IS NULL
               AND s.expires_at > UTC_TIMESTAMP()
               AND (s.active_role IS NULL OR s.active_role = 'CLB')
           )
           AND ST_Distance_Sphere(POINT(cl.longitude, cl.latitude), POINT(?, ?)) <= ?
         ORDER BY distance_meters ASC LIMIT 50"
    );
    $commuters->execute([
        $riderLocation['longitude'],
        $riderLocation['latitude'],
        (int) $actor['id'],
        $riderLocation['longitude'],
        $riderLocation['latitude'],
        $radius,
    ]);
    $result = array_map(static function (array $commuter): array {
        $hasActiveRide = (int) ($commuter['has_active_ride'] ?? 0) === 1;
        return [
            'id' => (int) $commuter['id'],
            'first_name' => $commuter['first_name'],
            'photo_path' => $commuter['photo_path'] ?: null,
            'latitude' => (float) $commuter['latitude'],
            'longitude' => (float) $commuter['longitude'],
            'distance_meters' => (int) $commuter['distance_meters'],
            'position_age_seconds' => $hasActiveRide ? 0 : (int) $commuter['position_age_seconds'],
            'active_ride' => $hasActiveRide,
        ];
    }, $commuters->fetchAll());
    api_response(['commuters' => $result]);
}

function api_http_get(string $url, float $timeout = API_GEO_ATTEMPT_SECONDS): ?string
{
    $context = stream_context_create([
        'http' => [
            'method' => 'GET',
            'header' => "User-Agent: IBS-RIDES/1.0 (ride-hailing academic project)\r\nAccept: application/json\r\n",
            'timeout' => $timeout,
            'ignore_errors' => true,
        ],
    ]);
    $body = @file_get_contents($url, false, $context);

    return is_string($body) && $body !== '' ? $body : null;
}

/**
 * Shared public geocoders regularly stall a connection, so a single request is
 * not a usable place search. Every lookup walks a provider list under one
 * total deadline instead, and the caller decides what a dead chain means.
 *
 * `$accepts` lets a caller reject a body that is valid JSON but useless to it —
 * a page of places that all fail a category filter — and keep walking the chain
 * inside the same deadline.
 *
 * @param list<string> $urls
 */
function api_geo_fetch(array $urls, ?callable $accepts = null): ?array
{
    $deadline = microtime(true) + API_GEO_BUDGET_SECONDS;
    foreach ($urls as $url) {
        $remaining = $deadline - microtime(true);
        if ($remaining < 1) {
            break;
        }
        $body = api_http_get($url, min(API_GEO_ATTEMPT_SECONDS, $remaining));
        $decoded = is_string($body) ? json_decode($body, true) : null;
        if (is_array($decoded) && ($accepts === null || $accepts($decoded))) {
            return $decoded;
        }
        usleep(150000);
    }

    return null;
}

function api_geo_key(string $scope, array $parts): string
{
    return $scope . '-' . hash('sha256', implode('|', $parts));
}

/** @return array{value: mixed, fresh: bool}|null */
function api_geo_cached(string $key): ?array
{
    $path = api_geo_cache_path($key);
    $raw = is_file($path) ? @file_get_contents($path) : false;
    $entry = is_string($raw) ? json_decode($raw, true) : null;
    if (!is_array($entry) || !array_key_exists('value', $entry)
        || time() - (int) ($entry['stored_at'] ?? 0) > API_GEO_STALE_SECONDS) {
        return null;
    }

    return [
        'value' => $entry['value'],
        'fresh' => time() - (int) ($entry['stored_at'] ?? 0) <= API_GEO_CACHE_SECONDS,
    ];
}

function api_geo_store(string $key, mixed $value): void
{
    @file_put_contents(
        api_geo_cache_path($key),
        json_encode(['stored_at' => time(), 'value' => $value], JSON_UNESCAPED_UNICODE),
        LOCK_EX
    );
}

function api_geo_cache_path(string $key): string
{
    $dir = sys_get_temp_dir() . DIRECTORY_SEPARATOR . 'ibs-rides-geo';
    if (!is_dir($dir)) {
        @mkdir($dir, 0700, true);
    }

    return $dir . DIRECTORY_SEPARATOR . $key . '.json';
}

function api_photon_label(array $properties): ?string
{
    $name = $properties['name'] ?? $properties['street'] ?? '';
    $locality = $properties['city'] ?? $properties['district'] ?? null;
    $region = $properties['state'] ?? $properties['country'] ?? null;
    $parts = [];
    foreach ([$name, $locality, $region] as $part) {
        if (is_string($part) && $part !== '' && !in_array($part, $parts, true)) {
            $parts[] = $part;
        }
    }

    return $parts === [] ? null : implode(', ', $parts);
}

/** Nominatim hands back one long display_name; the three closest parts match
 *  the shape Photon builds, so a commuter cannot tell which provider answered. */
function api_nominatim_label(array $row): ?string
{
    $display = $row['display_name'] ?? null;
    if (!is_string($display) || trim($display) === '') {
        return null;
    }
    $parts = array_values(array_filter(
        array_map('trim', explode(',', $display)),
        static fn (string $part): bool => $part !== ''
    ));

    return $parts === [] ? null : implode(', ', array_slice($parts, 0, 3));
}

/**
 * The chips a Commuter can tap instead of typing. `query` is what gets handed to
 * the geocoder — Nominatim resolves a bare category word into real places of
 * that kind — and `types` is the allow-list of OSM values worth keeping, because
 * a word like "cafe" also matches streets and barangays called Cafe.
 *
 * @return array<string, array{label: string, query: string, types: list<string>}>
 */
function api_place_categories(): array
{
    return [
        'restaurant' => [
            'label' => 'Restaurants',
            'query' => 'restaurant',
            'types' => ['restaurant', 'fast_food', 'food'],
        ],
        'cafe' => [
            'label' => 'Cafes',
            'query' => 'cafe',
            'types' => ['cafe', 'ice_cream', 'coffee_shop'],
        ],
        'mall' => [
            'label' => 'Malls',
            'query' => 'shopping mall',
            'types' => ['mall', 'department_store', 'supermarket', 'marketplace'],
        ],
        'hospital' => [
            'label' => 'Hospitals',
            'query' => 'hospital',
            'types' => ['hospital', 'clinic', 'doctors'],
        ],
        'school' => [
            'label' => 'Schools',
            'query' => 'school',
            'types' => ['school', 'university', 'college', 'kindergarten'],
        ],
        'fuel' => [
            'label' => 'Fuel',
            'query' => 'gas station',
            'types' => ['fuel', 'charging_station'],
        ],
        'transport' => [
            // "station" is what the geocoder resolves to rail and transit hubs;
            // "train station" matches nothing inside a city box.
            'label' => 'Transport',
            'query' => 'station',
            'types' => [
                'station', 'stop', 'halt', 'tram_station', 'subway_entrance',
                'ferry_terminal', 'aerodrome', 'airport', 'taxi',
            ],
        ],
    ];
}

/** Geometry words both providers return for a name match, which say nothing
 *  about what kind of place it is. */
const API_GEO_GEOMETRY_TYPES = [
    'address', 'city', 'country', 'county', 'district', 'footway', 'highway', 'house',
    'locality', 'municipality', 'neighbourhood', 'place', 'postcode', 'region',
    'road', 'state', 'street', 'suburb',
];

/** Understood OSM values spelled for a person; anything else is humanised. */
function api_geo_type_label(mixed $type): ?string
{
    if (!is_string($type) || $type === '') {
        return null;
    }
    $normalized = strtolower($type);
    if (in_array($normalized, API_GEO_GEOMETRY_TYPES, true)) {
        return null;
    }
    $known = [
        'restaurant' => 'Restaurant', 'fast_food' => 'Fast food', 'food' => 'Food court',
        'cafe' => 'Cafe', 'ice_cream' => 'Ice cream', 'coffee_shop' => 'Coffee shop',
        'bar' => 'Bar', 'pub' => 'Pub', 'mall' => 'Shopping mall',
        'department_store' => 'Department store', 'supermarket' => 'Supermarket',
        'marketplace' => 'Market', 'hospital' => 'Hospital', 'clinic' => 'Clinic',
        'doctors' => 'Medical clinic', 'pharmacy' => 'Pharmacy', 'school' => 'School',
        'university' => 'University', 'college' => 'College', 'kindergarten' => 'Kindergarten',
        'fuel' => 'Fuel station', 'charging_station' => 'EV charging', 'station' => 'Train station',
        'halt' => 'Rail halt', 'stop' => 'Rail stop', 'tram_station' => 'Tram station',
        'subway_entrance' => 'Metro entrance',
        'bus_station' => 'Bus terminal', 'bus_stop' => 'Bus stop', 'taxi' => 'Taxi stand',
        'aerodrome' => 'Airport', 'airport' => 'Airport', 'ferry_terminal' => 'Ferry terminal',
        'hotel' => 'Hotel', 'bank' => 'Bank', 'atm' => 'ATM', 'car_wash' => 'Car wash',
        'convenience' => 'Convenience store', 'park' => 'Park', 'place_of_worship' => 'Place of worship',
        'police' => 'Police station', 'fire_station' => 'Fire station', 'post_office' => 'Post office',
    ];
    if (isset($known[$normalized])) {
        return $known[$normalized];
    }

    return ucwords(str_replace('_', ' ', $normalized));
}

/**
 * Normalises whichever provider answered into the list the client expects.
 *
 * `$allowedTypes` is the category allow-list in chip mode and null for typed
 * searches, where any kind of place is a legitimate answer.
 *
 * @param list<string>|null $allowedTypes
 * @return list<array{label: string, category_label: string|null, latitude: float, longitude: float}>
 */
function api_geo_results(array $decoded, ?array $allowedTypes = null): array
{
    if (isset($decoded['features']) && is_array($decoded['features'])) {
        $results = [];
        foreach ($decoded['features'] as $feature) {
            $coordinates = $feature['geometry']['coordinates'] ?? null;
            if (!is_array($coordinates) || count($coordinates) < 2) {
                continue;
            }
            $properties = is_array($feature['properties'] ?? null) ? $feature['properties'] : [];
            $label = api_photon_label($properties);
            if ($label === null) {
                continue;
            }
            $rawType = match (true) {
                isset($properties['type']) && is_string($properties['type']) => $properties['type'],
                isset($properties['class']) && is_string($properties['class']) => $properties['class'],
                default => null,
            };
            if ($allowedTypes !== null
                && ($rawType === null || !in_array(strtolower($rawType), $allowedTypes, true))) {
                continue;
            }
            $results[] = [
                'label' => $label,
                'category_label' => api_geo_type_label($rawType),
                'latitude' => (float) $coordinates[1],
                'longitude' => (float) $coordinates[0],
            ];
            if (count($results) === 6) {
                break;
            }
        }

        return $results;
    }

    if (array_is_list($decoded)) {
        $results = [];
        foreach ($decoded as $row) {
            if (!is_array($row)) {
                continue;
            }
            $label = api_nominatim_label($row);
            $latitude = filter_var($row['lat'] ?? null, FILTER_VALIDATE_FLOAT);
            $longitude = filter_var($row['lon'] ?? null, FILTER_VALIDATE_FLOAT);
            if ($label === null || $latitude === false || $longitude === false) {
                continue;
            }
            $rawType = match (true) {
                isset($row['type']) && is_string($row['type']) => $row['type'],
                isset($row['addresstype']) && is_string($row['addresstype']) => $row['addresstype'],
                isset($row['category']) && is_string($row['category']) => $row['category'],
                default => null,
            };
            if ($allowedTypes !== null
                && ($rawType === null || !in_array(strtolower($rawType), $allowedTypes, true))) {
                continue;
            }
            $results[] = [
                'label' => $label,
                'category_label' => api_geo_type_label($rawType),
                'latitude' => $latitude,
                'longitude' => $longitude,
            ];
            if (count($results) === 6) {
                break;
            }
        }

        return $results;
    }

    return [];
}

function api_search_places(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLB'], $actor);
    $text = isset($_GET['q']) && is_string($_GET['q']) ? trim($_GET['q']) : '';
    $categoryKey = isset($_GET['category']) && is_string($_GET['category'])
        ? strtolower(trim($_GET['category']))
        : '';
    $categories = api_place_categories();
    $category = $categories[$categoryKey] ?? null;
    if ($category === null) {
        $categoryKey = '';
    }
    $query = $category === null
        ? $text
        : ($text === '' ? $category['query'] : $text . ' ' . $category['query']);
    if (mb_strlen($query) < 3) {
        api_response(['results' => []]);
    }
    $query = mb_substr($query, 0, 200);
    $latitude = filter_var($_GET['latitude'] ?? null, FILTER_VALIDATE_FLOAT);
    $longitude = filter_var($_GET['longitude'] ?? null, FILTER_VALIDATE_FLOAT);
    $nearby = $latitude !== false && $longitude !== false
        && $latitude >= -90 && $latitude <= 90
        && $longitude >= -180 && $longitude <= 180;
    $photon = [
        'q' => $query,
        'limit' => 6,
        'lang' => 'en',
    ];
    $nominatim = [
        'q' => $query,
        'format' => 'jsonv2',
        'limit' => 6,
        'accept-language' => 'en',
    ];
    if ($nearby) {
        $photon['lat'] = $latitude;
        $photon['lon'] = $longitude;
        // Nominatim biases with a box around the commuter instead of a point.
        $nominatim['viewbox'] = ($longitude - 0.15) . ',' . ($latitude + 0.15) . ','
            . ($longitude + 0.15) . ',' . ($latitude - 0.15);
    }
    $allowedTypes = $category['types'] ?? null;
    $photonUrl = 'https://photon.komoot.io/api/?' . http_build_query($photon);
    $nominatimUrl = 'https://nominatim.openstreetmap.org/search?' . http_build_query($nominatim);
    $attempts = [];
    if ($allowedTypes !== null && $nearby) {
        // A chip means "somewhere near me", so first try a box small enough to
        // exclude a restaurant in another city.
        $tight = $nominatim;
        $tight['viewbox'] = ($longitude - 0.04) . ',' . ($latitude + 0.04) . ','
            . ($longitude + 0.04) . ',' . ($latitude - 0.04);
        $tight['bounded'] = 1;
        $attempts[] = 'https://nominatim.openstreetmap.org/search?' . http_build_query($tight);
        // Then the wider box.
        $attempts[] = $nominatimUrl;
        // Photon matches a category word against names, so it only answers when
        // both Nominatim pages come back empty or stalled.
        $attempts[] = $photonUrl;
    } else {
        $attempts[] = $photonUrl;
        $attempts[] = $nominatimUrl;
        // A geocoder that stalls once often answers the retry, so the chain ends
        // where it began.
        $attempts[] = $photonUrl;
    }
    $key = api_geo_key('search', [
        $categoryKey,
        mb_strtolower($query),
        $nearby ? round($latitude, 2) . ',' . round($longitude, 2) : 'anywhere',
    ]);
    $cached = api_geo_cached($key);
    if ($cached !== null && $cached['fresh']) {
        api_response(['results' => $cached['value']]);
    }
    $decoded = null;
    $results = [];
    // In category mode a page whose places all fail the allow-list is not an
    // answer, so keep walking the providers until one yields a real place.
    $accepted = api_geo_fetch($attempts, static function (array $page) use (
        &$decoded,
        &$results,
        $allowedTypes,
    ): bool {
        $decoded = $page;
        $candidate = api_geo_results($page, $allowedTypes);
        if ($candidate === []) {
            return false;
        }
        $results = $candidate;

        return true;
    });
    if ($accepted === null && $decoded === null) {
        if ($cached !== null) {
            api_response(['results' => $cached['value']]);
        }
        api_error('Place search is unavailable right now. Try again.', 502);
    }
    api_geo_store($key, $results);
    api_response(['results' => $results]);
}

function api_reverse_place(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLB', 'CLP'], $actor);
    $latitude = api_coordinate($_GET, 'latitude', -90, 90);
    $longitude = api_coordinate($_GET, 'longitude', -180, 180);
    api_response(['label' => api_reverse_place_label($latitude, $longitude)]);
}

function api_reverse_place_label(float $latitude, float $longitude): ?string
{
    $key = api_geo_key('reverse', [round($latitude, 4), round($longitude, 4)]);
    $cached = api_geo_cached($key);
    if ($cached !== null && $cached['fresh'] && ($cached['value']['label'] ?? null) !== null) {
        return $cached['value']['label'];
    }
    $decoded = api_geo_fetch([
        'https://photon.komoot.io/reverse?' . http_build_query([
            'lat' => $latitude,
            'lon' => $longitude,
            'lang' => 'en',
        ]),
        'https://nominatim.openstreetmap.org/reverse?' . http_build_query([
            'lat' => $latitude,
            'lon' => $longitude,
            'format' => 'jsonv2',
            'accept-language' => 'en',
        ]),
    ]);
    if ($decoded === null) {
        return $cached['value']['label'] ?? null;
    }
    $feature = is_array($decoded['features'] ?? null) ? ($decoded['features'][0] ?? null) : null;
    $label = is_array($feature)
        ? api_photon_label(is_array($feature['properties'] ?? null) ? $feature['properties'] : [])
        : api_nominatim_label($decoded);
    $result = ['label' => $label];
    if ($label !== null) {
        api_geo_store($key, $result);
    }

    return $label;
}

function api_ph_locations(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLB', 'CLP'], $actor);
    $level = isset($_GET['level']) && is_string($_GET['level'])
        ? strtolower(trim($_GET['level']))
        : '';
    $code = isset($_GET['code']) && is_string($_GET['code'])
        ? strtoupper(trim($_GET['code']))
        : '';

    if ($level === 'provinces') {
        $cacheKey = api_geo_key('ph-locations', ['provinces']);
        $urls = ['https://psgc.gitlab.io/api/provinces/'];
    } elseif ($level === 'cities') {
        if ($code === 'NCR') {
            $cacheKey = api_geo_key('ph-locations', ['cities', 'NCR']);
            $urls = ['https://psgc.gitlab.io/api/regions/130000000/cities-municipalities/'];
        } elseif (preg_match('/^\d{9,10}$/D', $code)) {
            $cacheKey = api_geo_key('ph-locations', ['cities', $code]);
            $urls = ["https://psgc.gitlab.io/api/provinces/{$code}/cities-municipalities/"];
        } else {
            api_error('A valid province code is required.');
        }
    } elseif ($level === 'barangays') {
        if (!preg_match('/^\d{9,10}$/D', $code)) {
            api_error('A valid city or municipality code is required.');
        }
        $cacheKey = api_geo_key('ph-locations', ['barangays', $code]);
        $urls = ["https://psgc.gitlab.io/api/cities-municipalities/{$code}/barangays/"];
    } else {
        api_error('Location level must be provinces, cities, or barangays.');
    }

    $cached = api_geo_cached($cacheKey);
    if ($cached !== null && $cached['fresh'] && is_array($cached['value'])) {
        api_response(['items' => $cached['value']]);
    }

    $decoded = api_geo_fetch($urls);
    if (!is_array($decoded)) {
        if ($cached !== null && is_array($cached['value'])) {
            api_response(['items' => $cached['value']]);
        }
        api_error('Philippine address list is temporarily unavailable.', 502);
    }

    $items = [];
    foreach ($decoded as $row) {
        if (!is_array($row)) {
            continue;
        }
        $rowCode = isset($row['code']) && is_string($row['code']) ? trim($row['code']) : '';
        $rowName = isset($row['name']) && is_string($row['name']) ? trim($row['name']) : '';
        if ($rowCode === '' || $rowName === '') {
            continue;
        }
        $items[] = ['code' => $rowCode, 'name' => $rowName];
    }
    if ($level === 'provinces') {
        $items[] = ['code' => 'NCR', 'name' => 'Metro Manila (NCR)'];
    }
    usort($items, static fn (array $a, array $b): int => strcasecmp($a['name'], $b['name']));

    api_geo_store($cacheKey, $items);
    api_response(['items' => $items]);
}

function api_reject_ride_request(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLP'], $actor);
    $input = api_input();
    $requestId = api_positive_int($input, 'request_id');
    $db = database();
    $db->beginTransaction();
    try {
        $query = $db->prepare(
            "SELECT id, commuter_user_id, selected_rider_user_id FROM ride_requests
             WHERE id = ? AND (
                 (status = 'Requested' AND expires_at > UTC_TIMESTAMP())
                 OR (status = 'Scheduled' AND scheduled_pickup_at > UTC_TIMESTAMP())
             )
             FOR UPDATE"
        );
        $query->execute([$requestId]);
        $rideRequest = $query->fetch();
        if (!$rideRequest
            || ($rideRequest['selected_rider_user_id'] !== null
                && (int) $rideRequest['selected_rider_user_id'] !== (int) $actor['id'])) {
            $db->rollBack();
            api_error('Ride request is unavailable.', 409);
        }
        $eligible = $db->prepare(
            "SELECT u.first_name FROM rider_profiles rp JOIN users u ON u.id = rp.user_id
             WHERE rp.user_id = ? AND rp.online = 1 AND rp.available = 1
               AND rp.approved_at IS NOT NULL AND u.status = 'Active'
             FOR UPDATE"
        );
        $eligible->execute([$actor['id']]);
        $riderName = $eligible->fetchColumn();
        if ($riderName === false) {
            $db->rollBack();
            api_error('Ride request is unavailable.', 409);
        }
        $insert = $db->prepare(
            'INSERT INTO rider_request_rejections (ride_request_id, rider_user_id) VALUES (?, ?)'
        );
        try {
            $insert->execute([$requestId, $actor['id']]);
        } catch (PDOException $exception) {
            if ($exception->getCode() === '23000') {
                $db->rollBack();
                api_error('This request has already been rejected.', 409);
            }
            throw $exception;
        }
        $status = 'Requested';
        if ($rideRequest['selected_rider_user_id'] !== null) {
            $update = $db->prepare(
                "UPDATE ride_requests SET status = 'Rejected' WHERE id = ? AND status = 'Requested'"
            );
            $update->execute([$requestId]);
            $status = 'Rejected';
            $notify = $db->prepare(
                "INSERT INTO notifications (user_id, type, title, message)
                 VALUES (?, 'ride.rejected', 'Rider declined', ?)"
            );
            $notify->execute([
                $rideRequest['commuter_user_id'],
                $riderName . ' declined your ride request. Choose another Rider.',
            ]);
        }
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }
    api_response(['request_id' => $requestId, 'status' => $status]);
}

function api_cancel_ride_request(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLB'], $actor);
    $input = api_input();
    $requestId = api_positive_int($input, 'request_id');
    $update = database()->prepare(
        "UPDATE ride_requests SET status = 'Cancelled'
         WHERE id = ? AND commuter_user_id = ? AND status IN ('Requested', 'Scheduled')"
    );
    $update->execute([$requestId, $actor['id']]);
    if ($update->rowCount() !== 1) {
        api_error('Ride request is unavailable or has already been assigned.', 409);
    }
    api_response(['request_id' => $requestId, 'status' => 'Cancelled']);
}

function api_request_ride(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLB'], $actor);
    $input = api_input();
    $pickupLat = round(api_coordinate($input, 'pickup_latitude', -90, 90), 7);
    $pickupLng = round(api_coordinate($input, 'pickup_longitude', -180, 180), 7);
    $destinationLat = round(api_coordinate($input, 'destination_latitude', -90, 90), 7);
    $destinationLng = round(api_coordinate($input, 'destination_longitude', -180, 180), 7);
    $selectedRiderId = api_positive_int($input, 'selected_rider_user_id');
    $idempotencyKey = api_required_string($input, 'idempotency_key', 100);
    $rideType = 'single';
    if (array_key_exists('ride_type', $input) && $input['ride_type'] !== null && $input['ride_type'] !== '') {
        if (!is_string($input['ride_type'])) {
            api_error('Ride type must be single or group.', 422);
        }
        $normalizedRideType = strtolower(trim($input['ride_type']));
        if ($normalizedRideType !== 'single' && $normalizedRideType !== 'group') {
            api_error('Ride type must be single or group.', 422);
        }
        $rideType = $normalizedRideType;
    }
    $pickupLabel = isset($input['pickup_label']) && is_string($input['pickup_label'])
        ? mb_substr(trim($input['pickup_label']), 0, 255)
        : null;
    $destinationLabel = isset($input['destination_label']) && is_string($input['destination_label'])
        ? mb_substr(trim($input['destination_label']), 0, 255)
        : null;
    $scheduledAt = null;
    if (array_key_exists('scheduled_pickup_at', $input) && $input['scheduled_pickup_at'] !== null) {
        if (!is_string($input['scheduled_pickup_at'])) {
            api_error('A valid scheduled pickup time is required.');
        }
        $scheduledInput = trim($input['scheduled_pickup_at']);
        if (!preg_match(
            '/\A\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d{1,6})?(?:Z|[+-]\d{2}:\d{2})\z/',
            $scheduledInput
        )) {
            api_error('A valid scheduled pickup time is required.');
        }
        $normalizedScheduledInput = preg_replace('/Z\z/', '+00:00', $scheduledInput);
        $format = str_contains($normalizedScheduledInput, '.')
            ? '!Y-m-d\TH:i:s.uP'
            : '!Y-m-d\TH:i:sP';
        $timestamp = \DateTimeImmutable::createFromFormat($format, $normalizedScheduledInput);
        $errors = \DateTimeImmutable::getLastErrors();
        if (!$timestamp || ($errors !== false && ($errors['warning_count'] > 0 || $errors['error_count'] > 0))) {
            api_error('A valid scheduled pickup time is required.');
        }
        $timestamp = $timestamp->setTimezone(new \DateTimeZone('UTC'));
        $now = new \DateTimeImmutable('now', new \DateTimeZone('UTC'));
        $minimum = $now->modify('+2 minutes');
        $maximum = $now->modify('+30 days');
        if ($timestamp < $minimum) {
            api_error('Scheduled pickup must be at least 2 minutes in the future.', 422);
        }
        if ($timestamp > $maximum) {
            api_error('Scheduled pickup cannot be more than 30 days in the future.', 422);
        }
        $scheduledAt = $timestamp->format('Y-m-d H:i:s');
    }

    $area = database()->prepare(
        "SELECT id FROM service_areas
         WHERE status = 'Active' AND organizational_unit_id = ?
           AND ? BETWEEN min_latitude AND max_latitude
           AND ? BETWEEN min_longitude AND max_longitude
         ORDER BY matching_radius_meters ASC LIMIT 1"
    );
    $area->execute([$actor['organizational_unit_id'], $pickupLat, $pickupLng]);
    $areaId = $area->fetchColumn();
    $areaId = $areaId ? (int) $areaId : null;

    $db = database();
    $db->beginTransaction();
    try {
        $commuter = $db->prepare(
            'SELECT user_id FROM commuter_profiles WHERE user_id = ? FOR UPDATE'
        );
        $commuter->execute([(int) $actor['id']]);
        if (!$commuter->fetchColumn()) {
            $db->rollBack();
            api_error('The Commuter profile is unavailable.', 409);
        }

        $previousRequest = $db->prepare(
            'SELECT id, status,
                    selected_rider_user_id = ? AND
                    pickup_latitude = CAST(? AS DECIMAL(10,7)) AND pickup_longitude = CAST(? AS DECIMAL(10,7)) AND pickup_label <=> ? AND
                    destination_latitude = CAST(? AS DECIMAL(10,7)) AND destination_longitude = CAST(? AS DECIMAL(10,7))
                    AND destination_label <=> ? AND scheduled_pickup_at <=> ? AS same_request
             FROM ride_requests
             WHERE commuter_user_id = ? AND idempotency_key = ?
             LIMIT 1'
        );
        $previousRequest->execute([
            $selectedRiderId,
            $pickupLat,
            $pickupLng,
            $pickupLabel,
            $destinationLat,
            $destinationLng,
            $destinationLabel,
            $scheduledAt,
            (int) $actor['id'],
            $idempotencyKey,
        ]);
        $existingRequest = $previousRequest->fetch();
        if ($existingRequest) {
            if (!(int) $existingRequest['same_request']) {
                $db->rollBack();
                api_error('Idempotency key was already used for a different ride request.', 409);
            }
            $db->commit();
            api_response([
                'request' => [
                    'id' => (int) $existingRequest['id'],
                    'status' => $existingRequest['status'],
                ],
                'selected_rider_user_id' => $selectedRiderId,
            ]);
        }

        $activeRide = $db->prepare(
            "SELECT id FROM rides
             WHERE commuter_user_id = ? AND status IN ('Accepted', 'Arriving', 'In Progress')
             LIMIT 1"
        );
        $activeRide->execute([(int) $actor['id']]);
        if ($activeRide->fetchColumn()) {
            $db->rollBack();
            api_error('Finish your current trip before requesting another ride.', 409);
        }

        $activeRequest = $db->prepare(
            "SELECT id, selected_rider_user_id, status, scheduled_pickup_at FROM ride_requests
             WHERE commuter_user_id = ? AND (
               (status = 'Requested' AND expires_at > UTC_TIMESTAMP())
               OR status = 'Scheduled'
             )
             ORDER BY created_at DESC FOR UPDATE"
        );
        $activeRequest->execute([(int) $actor['id']]);
        $replaceableRequestIds = [];
        $hasSameRiderRequest = false;
        foreach ($activeRequest->fetchAll() as $existingRequest) {
            if ($existingRequest['status'] === 'Scheduled') {
                continue;
            } elseif ((int) $existingRequest['selected_rider_user_id'] === $selectedRiderId) {
                $hasSameRiderRequest = true;
            } else {
                $replaceableRequestIds[] = (int) $existingRequest['id'];
            }
        }
        if ($hasSameRiderRequest) {
            $db->rollBack();
            api_error('Request already sent.', 409);
        }

        if ($scheduledAt !== null) {
            $riderSlotConflict = $db->prepare(
                "SELECT q.id FROM ride_requests q
                 WHERE q.selected_rider_user_id = ?
                   AND q.status IN ('Scheduled', 'Accepted')
                   AND q.scheduled_pickup_at = ?
                 LIMIT 1"
            );
            $riderSlotConflict->execute([$selectedRiderId, $scheduledAt]);
            if ($riderSlotConflict->fetch()) {
                $db->rollBack();
                api_error("Rider isn't available on that time and Date please adjust your schedule", 409);
            }
        }
        $isRiderSwitch = $replaceableRequestIds !== [];
        if ($isRiderSwitch) {
            $placeholders = implode(',', array_fill(0, count($replaceableRequestIds), '?'));
            $cancelPreviousRequests = $db->prepare(
                "UPDATE ride_requests SET status = 'Cancelled'
                 WHERE id IN ({$placeholders}) AND commuter_user_id = ?
                   AND status = 'Requested' AND expires_at > UTC_TIMESTAMP()"
            );
            $cancelPreviousRequests->execute([
                ...$replaceableRequestIds,
                (int) $actor['id'],
            ]);
            if ($cancelPreviousRequests->rowCount() !== count($replaceableRequestIds)) {
                $db->rollBack();
                api_error('The previous ride request is no longer available. Try again.', 409);
            }
        }

        $cooldown = $db->prepare(
            'SELECT GREATEST(
               0,
               30 - TIMESTAMPDIFF(SECOND, MAX(created_at), UTC_TIMESTAMP())
             )
             FROM ride_requests
             WHERE commuter_user_id = ? AND created_at >= UTC_TIMESTAMP() - INTERVAL 30 SECOND'
        );
        $cooldown->execute([(int) $actor['id']]);
        $remainingSeconds = (int) $cooldown->fetchColumn();
        if ($scheduledAt === null && !$isRiderSwitch && $remainingSeconds > 0) {
            $db->rollBack();
            api_error(
                "Please wait {$remainingSeconds} seconds before sending another ride request.",
                429
            );
        }

        if ($scheduledAt === null) {
            $imminentScheduled = $db->prepare(
                "SELECT r.id
                 FROM rides r
                 JOIN ride_requests q ON q.id = r.request_id
                 WHERE r.commuter_user_id = ?
                   AND r.status IN ('Accepted', 'Arriving')
                   AND q.scheduled_pickup_at IS NOT NULL
                   AND q.scheduled_pickup_at >= UTC_TIMESTAMP() - INTERVAL 1 MINUTE
                   AND q.scheduled_pickup_at <= UTC_TIMESTAMP() + INTERVAL 2 MINUTE
                 LIMIT 1"
            );
            $imminentScheduled->execute([(int) $actor['id']]);
            if ($imminentScheduled->fetchColumn()) {
                $db->rollBack();
                api_error(
                    'You have a scheduled ride starting within 2 minutes. Instant booking is disabled to avoid conflicts.',
                    409
                );
            }
        }

        // An addressed Rider is not re-checked against the matching window: the
        // commuter already picked them out of commuters/nearby-riders.php, which
        // does enforce it, and a backgrounded tab stops reporting positions so the
        // ping is always minutes behind. Proximity to the last position still is.
        $rider = $db->prepare(
        "SELECT rp.user_id,
                COALESCE(rp.passenger_count, reg.passenger_count) AS passenger_count,
                rp.primary_service,
                v.vehicle_type
         FROM rider_profiles rp
         JOIN users u ON u.id = rp.user_id
         LEFT JOIN rider_registration_applications reg
           ON reg.user_id = rp.user_id AND reg.status = 'Approved'
         LEFT JOIN vehicles v ON v.id = (
             SELECT approved_vehicle.id
             FROM vehicles approved_vehicle
             WHERE approved_vehicle.rider_user_id = rp.user_id
               AND approved_vehicle.approved_at IS NOT NULL
             ORDER BY approved_vehicle.approved_at DESC, approved_vehicle.id DESC
             LIMIT 1
         )
         " . ($scheduledAt === null
             ? "JOIN current_locations l ON l.user_id = rp.user_id
                LEFT JOIN service_areas a ON a.id = rp.service_area_id AND a.status = 'Active'"
             : "") . "
         WHERE rp.user_id = ? AND u.status = 'Active' AND rp.approved_at IS NOT NULL
           " . ($scheduledAt === null
             ? "AND rp.online = 1
                AND (a.id IS NULL OR a.organizational_unit_id = ?)
                AND ST_Distance_Sphere(POINT(l.longitude, l.latitude), POINT(?, ?))
                    <= COALESCE(a.matching_radius_meters, " . API_DEFAULT_MATCH_RADIUS_METERS . ")"
             : "") . "
         FOR UPDATE"
        );
        $rider->execute($scheduledAt === null
            ? [
                $selectedRiderId,
                $actor['organizational_unit_id'],
                $pickupLng,
                $pickupLat,
              ]
            : [$selectedRiderId]);
        $riderRow = $rider->fetch();
        if (!$riderRow) {
            $db->rollBack();
            api_error('The selected Rider is no longer available nearby. Choose another Rider.', 409);
        }
        $effectivePassengerCount = api_rider_effective_passenger_count(
            $riderRow['passenger_count'] !== null ? (int) $riderRow['passenger_count'] : null,
            is_string($riderRow['primary_service']) ? $riderRow['primary_service'] : null,
            is_string($riderRow['vehicle_type']) ? $riderRow['vehicle_type'] : null
        );
        if ($rideType === 'group' && $effectivePassengerCount !== null && $effectivePassengerCount <= 1) {
            $db->rollBack();
            api_error("Passenger count isn't applicable to this Rider, kindly adjust.", 409);
        }

        $insertSql =
        "INSERT INTO ride_requests
         (commuter_user_id, selected_rider_user_id, service_area_id, pickup_latitude, pickup_longitude, pickup_label,
          destination_latitude, destination_longitude, destination_label, idempotency_key, status,
          scheduled_pickup_at, expires_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, " .
         ($scheduledAt === null
             ? "UTC_TIMESTAMP() + INTERVAL 30 SECOND)"
             : "NULL)") .
         " ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id)";
        $insert = $db->prepare($insertSql);
        $insert->execute([
            $actor['id'],
            $selectedRiderId,
            $areaId,
            $pickupLat,
            $pickupLng,
            $pickupLabel,
            $destinationLat,
            $destinationLng,
            $destinationLabel,
            $idempotencyKey,
            $scheduledAt === null ? 'Requested' : 'Scheduled',
            $scheduledAt,
        ]);
        $isNewRequest = $insert->rowCount() === 1;
        $requestId = (int) $db->lastInsertId();
        $existing = $db->prepare(
            'SELECT id, status,
                    selected_rider_user_id = ? AND
                    pickup_latitude = CAST(? AS DECIMAL(10,7)) AND pickup_longitude = CAST(? AS DECIMAL(10,7)) AND pickup_label <=> ? AND
                    destination_latitude = CAST(? AS DECIMAL(10,7)) AND destination_longitude = CAST(? AS DECIMAL(10,7)) AND destination_label <=> ? 
                    AND scheduled_pickup_at <=> ? AS same_request
             FROM ride_requests WHERE id = ? AND commuter_user_id = ?'
        );
        $existing->execute([
            $selectedRiderId,
            $pickupLat,
            $pickupLng,
            $pickupLabel,
            $destinationLat,
            $destinationLng,
            $destinationLabel,
            $scheduledAt,
            $requestId,
            $actor['id'],
        ]);
        $rideRequest = $existing->fetch();
        if (!$rideRequest || !(int) $rideRequest['same_request']) {
            $db->rollBack();
            api_error('Idempotency key was already used for a different ride request.', 409);
        }
        unset($rideRequest['same_request']);
        if ($isNewRequest) {
            // The Rider's dashboard only learns of a request by polling, and a
            // backgrounded tab stops polling. The inbox is the record that
            // survives, so address the request there as well.
            $notify = $db->prepare(
                "INSERT INTO notifications (user_id, type, title, message)
                 VALUES (?, 'ride.requested', ?, ?)"
            );
            $notify->execute([
                $selectedRiderId,
                $scheduledAt === null ? 'Ride request' : 'Scheduled ride request',
                $actor['first_name'] . ($scheduledAt === null
                    ? ' requested a ride from '
                    : ' scheduled a ride from ')
                    . ($pickupLabel === null || $pickupLabel === '' ? ' your area' : $pickupLabel) . '.',
            ]);
        }
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        if ($exception->getCode() === '23000') {
            error_log($exception->__toString());
            api_error('This ride could not be booked because its service area is no longer valid.', 409);
        }
        throw $exception;
    }
    api_response([
        'request' => $rideRequest,
        'selected_rider_user_id' => $selectedRiderId,
    ], $isNewRequest ? 201 : 200);
}

function api_accept_ride(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLP'], $actor);
    $input = api_input();
    $requestId = api_positive_int($input, 'request_id');
    $db = database();
    $db->beginTransaction();
    try {
        $profile = $db->prepare(
            "SELECT rp.approved_at, rp.online, rp.available, rp.service_area_id, u.status, u.first_name
             FROM rider_profiles rp JOIN users u ON u.id = rp.user_id
             WHERE rp.user_id = ? FOR UPDATE"
        );
        $profile->execute([$actor['id']]);
        $rider = $profile->fetch();
        if (!$rider || $rider['status'] !== 'Active' || !$rider['approved_at']
            || !(int) $rider['online'] || !(int) $rider['available']) {
            $db->rollBack();
            api_error('Rider must be active, approved, online, and available.', 403);
        }
        $request = $db->prepare(
            "SELECT q.* FROM ride_requests q
             LEFT JOIN service_areas a ON a.id = q.service_area_id AND a.status = 'Active'
             LEFT JOIN current_locations l ON l.user_id = ?
                         WHERE q.id = ?
                             AND (q.status = 'Scheduled'
                                        OR (q.status = 'Requested' AND q.expires_at > UTC_TIMESTAMP()))
               AND (q.selected_rider_user_id IS NULL OR q.selected_rider_user_id = ?)
               AND NOT EXISTS (
                 SELECT 1 FROM rider_request_rejections rejection
                 WHERE rejection.ride_request_id = q.id AND rejection.rider_user_id = ?
               )
               AND (
                     q.selected_rider_user_id IS NOT NULL
                     OR (
                          ( ? IS NULL OR q.service_area_id IS NULL OR ? = q.service_area_id)
                          AND ST_Distance_Sphere(POINT(l.longitude, l.latitude),
                              POINT(q.pickup_longitude, q.pickup_latitude))
                            <= COALESCE(a.matching_radius_meters, " . API_DEFAULT_MATCH_RADIUS_METERS . ")
                        )
                   )
             FOR UPDATE"
        );
        $serviceAreaId = $rider['service_area_id'] === null ? null : (int) $rider['service_area_id'];
        $request->execute([$actor['id'], $requestId, $actor['id'], $actor['id'], $serviceAreaId, $serviceAreaId]);
        $rideRequest = $request->fetch();
        if (!$rideRequest) {
            $db->rollBack();
            api_error('Ride request is unavailable or outside your matching scope.', 409);
        }

        if (!empty($rideRequest['scheduled_pickup_at'])) {
            $slotConflict = $db->prepare(
                "SELECT q.id FROM ride_requests q
                 WHERE q.selected_rider_user_id = ?
                   AND q.status = 'Scheduled'
                   AND q.scheduled_pickup_at = ?
                   AND q.id <> ?
                 LIMIT 1"
            );
            $slotConflict->execute([
                (int) $actor['id'],
                $rideRequest['scheduled_pickup_at'],
                (int) $requestId,
            ]);
            if ($slotConflict->fetch()) {
                $db->rollBack();
                api_error("Rider isn't available on that time and Date please adjust your schedule", 409);
            }
        } else {
            $imminentScheduled = $db->prepare(
                "SELECT r.id
                 FROM rides r
                 JOIN ride_requests q ON q.id = r.request_id
                 WHERE r.rider_user_id = ?
                   AND r.status IN ('Accepted', 'Arriving')
                   AND q.scheduled_pickup_at IS NOT NULL
                   AND q.scheduled_pickup_at >= UTC_TIMESTAMP() - INTERVAL 1 MINUTE
                   AND q.scheduled_pickup_at <= UTC_TIMESTAMP() + INTERVAL 2 MINUTE
                 LIMIT 1"
            );
            $imminentScheduled->execute([(int) $actor['id']]);
            if ($imminentScheduled->fetchColumn()) {
                $db->rollBack();
                api_error(
                    'You have a scheduled ride starting within 2 minutes. Instant ride acceptance is disabled to avoid conflicts.',
                    409
                );
            }
        }

        $updateRequest = $db->prepare(
            "UPDATE ride_requests SET status = 'Accepted'
             WHERE id = ? AND status IN ('Requested', 'Scheduled')"
        );
        $updateRequest->execute([$requestId]);
        if ($updateRequest->rowCount() !== 1) {
            $db->rollBack();
            api_error('Ride request was already accepted.', 409);
        }
        $rideInsert = $db->prepare(
            "INSERT INTO rides (request_id, commuter_user_id, rider_user_id, status, accepted_at)
             VALUES (?, ?, ?, 'Accepted', UTC_TIMESTAMP())"
        );
        $rideInsert->execute([$requestId, $rideRequest['commuter_user_id'], $actor['id']]);
        $rideId = (int) $db->lastInsertId();
        $history = $db->prepare(
            'INSERT INTO ride_status_history (ride_id, status, changed_by) VALUES (?, \'Accepted\', ?)'
        );
        $history->execute([$rideId, $actor['id']]);
        $updateAvailability = $db->prepare(
            'UPDATE rider_profiles SET available = 0 WHERE user_id = ?'
        );
        $updateAvailability->execute([$actor['id']]);
        $notify = $db->prepare(
            "INSERT INTO notifications (user_id, type, title, message)
             VALUES (?, 'ride.accepted', 'Rider assigned', ?)"
        );
        $notify->execute([
            $rideRequest['commuter_user_id'],
            "{$rider['first_name']} accepted your ride request.",
        ]);
        // The ride is paid for at this moment: both accounts are charged the
        // commission for the rider's vehicle type and nothing reverses it, so a
        // later cancellation or completion leaves the debit on the ledger.
        $commuterId = (int) $rideRequest['commuter_user_id'];
        $charge = api_charge_ride_commission($db, $rideId, $commuterId, (int) $actor['id']);
        $chargeNotice = $db->prepare(
            "INSERT INTO notifications (user_id, type, title, message)
             VALUES (?, 'ride.charged', 'Ride commission charged', ?)"
        );
        foreach ($charge['balances'] as $accountRole => $balanceAfter) {
            $chargedUserId = $charge['users'][$accountRole];
            $chargeNotice->execute([
                $chargedUserId,
                "{$charge['amount']} points charged to your "
                    . ($accountRole === 'CLP' ? 'Rider' : 'Commuter')
                    . " wallet for the {$charge['vehicle_type']} ride. Balance: {$balanceAfter}.",
            ]);
        }
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_response([
        'ride_id' => $rideId,
        'status' => 'Accepted',
        'vehicle_type' => $charge['vehicle_type'],
        'commission_amount' => $charge['amount'],
        'balance' => $charge['balances']['CLP'] ?? api_point_balance((int) $actor['id'], 'CLP'),
    ], 201);
}

function api_ride_details(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO', 'AXMA', 'AEX', 'NAV', 'CLP', 'CLB'], $actor);
    $rideId = filter_var($_GET['ride_id'] ?? null, FILTER_VALIDATE_INT);
    if ($rideId === false || $rideId < 1) {
        api_error('A valid ride_id is required.');
    }
    $query = database()->prepare(
        "SELECT r.id,
            CASE WHEN r.status = 'Accepted' AND q.scheduled_pickup_at > UTC_TIMESTAMP()
                 THEN 'Scheduled' ELSE r.status END AS status,
            r.fare_amount, r.accepted_at, r.started_at, r.completed_at, r.cancelled_at,
                q.scheduled_pickup_at,
                q.pickup_latitude, q.pickup_longitude, q.pickup_label,
                q.destination_latitude, q.destination_longitude, q.destination_label,
                rider.id AS rider_id, rider.first_name AS rider_first_name, rider.last_name AS rider_last_name,
                rider.photo_path AS rider_photo_path,
                commuter.id AS commuter_id, commuter.id AS commuter_user_id,
                commuter.first_name AS commuter_first_name,
                commuter.photo_path AS commuter_photo_path,
                commuter.created_at AS commuter_created_at,
                v.make, v.model, v.color, v.plate_number, v.vehicle_type,
                v.photo_path AS vehicle_photo_path,
                (SELECT rr.rating FROM ride_ratings rr
                  WHERE rr.ride_id = r.id AND rr.commuter_user_id = r.commuter_user_id
                  LIMIT 1) AS rider_rating,
                (SELECT rr.comment FROM ride_ratings rr
                  WHERE rr.ride_id = r.id AND rr.commuter_user_id = r.commuter_user_id
                  LIMIT 1) AS rating_comment
         FROM rides r
         JOIN ride_requests q ON q.id = r.request_id
         JOIN users rider ON rider.id = r.rider_user_id
         JOIN users commuter ON commuter.id = r.commuter_user_id
         LEFT JOIN vehicles v ON v.rider_user_id = rider.id AND v.approved_at IS NOT NULL
         WHERE r.id = ?"
    );
    $query->execute([$rideId]);
    $ride = $query->fetch();
    if (!$ride) {
        api_error('Ride not found.', 404);
    }
    $authorized = in_array($actor['role'], ['CEO', 'AXMA', 'AEX', 'NAV'], true)
        ? api_account_is_in_scope($actor, (int) $ride['rider_id'])
        : (int) $ride['rider_id'] === (int) $actor['id']
            || (int) $ride['commuter_id'] === (int) $actor['id'];
    if (!$authorized) {
        api_error('You are not authorized to view this ride.', 403);
    }
    if ($actor['role'] !== 'CLP') {
        unset($ride['commuter_created_at']);
    }
    if (in_array($actor['role'], ['CLP', 'CLB'], true)) {
        $unread = database()->prepare(
            'SELECT COUNT(*)
             FROM conversations c
             JOIN conversation_messages m ON m.conversation_id = c.id
             LEFT JOIN conversation_message_reads mr
               ON mr.conversation_id = c.id AND mr.user_id = ?
             WHERE c.commuter_user_id = ? AND c.rider_user_id = ?
               AND m.sender_user_id <> ?
               AND m.id > COALESCE(mr.last_read_id, 0)'
        );
        $unread->execute([
            (int) $actor['id'],
            (int) $ride['commuter_id'],
            (int) $ride['rider_id'],
            (int) $actor['id'],
        ]);
        $ride['unread_messages'] = (int) $unread->fetchColumn();
    }
    if ($actor['role'] === 'CLP' && (int) $ride['commuter_id'] !== (int) $actor['id']) {
        unset($ride['commuter_id']);
    }
    if ($actor['role'] === 'CLB' && (int) $ride['rider_id'] !== (int) $actor['id']) {
        unset($ride['rider_id']);
    }
    api_response(['ride' => $ride]);
}

function api_update_ride_status(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLP', 'CLB'], $actor);
    $input = api_input();
    $rideId = api_positive_int($input, 'ride_id');
    $nextStatus = $input['status'] ?? null;
    if (!is_string($nextStatus) || !in_array($nextStatus, ['Arriving', 'In Progress', 'Completed', 'Cancelled'], true)) {
        api_error('Unsupported ride status.');
    }
    $db = database();
    $db->beginTransaction();
    try {
        $query = $db->prepare(
            'SELECT r.*, q.scheduled_pickup_at
             FROM rides r JOIN ride_requests q ON q.id = r.request_id
             WHERE r.id = ? FOR UPDATE'
        );
        $query->execute([$rideId]);
        $ride = $query->fetch();
        if (!$ride || ((int) $ride['rider_user_id'] !== (int) $actor['id']
            && (int) $ride['commuter_user_id'] !== (int) $actor['id'])) {
            $db->rollBack();
            api_error('Ride not found or not assigned to you.', 404);
        }
        $current = $ride['status'];
        if ($nextStatus !== 'Cancelled' && $ride['scheduled_pickup_at'] !== null) {
            $pickupAt = new DateTimeImmutable(
                $ride['scheduled_pickup_at'],
                new DateTimeZone('UTC')
            );
            if ($pickupAt > new DateTimeImmutable('now', new DateTimeZone('UTC'))) {
                $db->rollBack();
                api_error('This scheduled ride is not active until its pickup time.', 409);
            }
        }
        $allowed = $actor['role'] === 'CLP'
            ? [
                // Arriving is a courtesy ping, not a gate: a Rider who was
                // already at the curb accepts and then boards the Commuter, so
                // Accepted must be able to go straight to In Progress.
                'Accepted' => ['Arriving', 'In Progress', 'Cancelled'],
                'Arriving' => ['In Progress', 'Cancelled'],
                'In Progress' => ['Completed', 'Cancelled'],
            ]
            : [
                'Accepted' => ['Cancelled'],
                'Arriving' => ['Cancelled'],
                'In Progress' => ['Cancelled'],
            ];
        if (!in_array($nextStatus, $allowed[$current] ?? [], true)) {
            $db->rollBack();
            api_error('Invalid ride status transition.', 409);
        }
        $timestampColumn = match ($nextStatus) {
            'In Progress' => ', started_at = UTC_TIMESTAMP()',
            'Completed' => ', completed_at = UTC_TIMESTAMP()',
            'Cancelled' => ', cancelled_at = UTC_TIMESTAMP()',
            default => '',
        };
        $update = $db->prepare("UPDATE rides SET status = ? {$timestampColumn} WHERE id = ?");
        $update->execute([$nextStatus, $rideId]);
        if ($nextStatus === 'Completed' || $nextStatus === 'Cancelled') {
            $requestStatus = $nextStatus === 'Cancelled' ? 'Cancelled' : 'Completed';
            $request = $db->prepare(
                'UPDATE ride_requests SET status = ? WHERE id = ? AND status = \'Accepted\''
            );
            $request->execute([$requestStatus, $ride['request_id']]);
            $available = $db->prepare(
                "UPDATE rider_profiles SET available = IF(online = 1, 1, 0) WHERE user_id = ?"
            );
            $available->execute([(int) $ride['rider_user_id']]);
        }
        $history = $db->prepare(
            'INSERT INTO ride_status_history (ride_id, status, changed_by) VALUES (?, ?, ?)'
        );
        $history->execute([$rideId, $nextStatus, $actor['id']]);
        $recipient = $actor['role'] === 'CLP' ? $ride['commuter_user_id'] : $ride['rider_user_id'];
        if ($nextStatus === 'Cancelled') {
            // A cancellation is the one transition that strands both people, so
            // both get the inbox row — including whoever pressed Cancel, whose
            // dashboard otherwise just quietly returns to normal with no record
            // of the trip that was there.
            $byRider = $actor['role'] === 'CLP';
            $otherSide = $db->prepare('SELECT first_name FROM users WHERE id = ?');
            $otherSide->execute([(int) $recipient]);
            $otherName = trim((string) $otherSide->fetchColumn());
            $withWho = $otherName === '' ? '' : ' with ' . $otherName;
            $notification = $db->prepare(
                'INSERT INTO notifications (user_id, type, title, message) VALUES (?, ?, ?, ?)'
            );
            $notification->execute([
                $recipient,
                'ride.cancelled',
                'Ride cancelled',
                ($byRider ? 'Rider ' : 'Commuter ') . $actor['first_name']
                    . ' cancelled your ride.',
            ]);
            $notification->execute([
                $actor['id'],
                'ride.cancelled',
                'Ride cancelled',
                "You cancelled your ride{$withWho}.",
            ]);
        } else {
            $notification = $db->prepare(
                'INSERT INTO notifications (user_id, type, title, message) VALUES (?, ?, ?, ?)'
            );
            $notification->execute([
                $recipient,
                'ride.status',
                'Ride status updated',
                "Your ride status is now {$nextStatus}.",
            ]);
        }
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }
    api_response(['ride_id' => $rideId, 'status' => $nextStatus]);
}

function api_rate_ride(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLB', 'CLP'], $actor);
    $input = api_input();
    $rideId = api_positive_int($input, 'ride_id');
    $rating = filter_var($input['rating'] ?? null, FILTER_VALIDATE_INT);
    if ($rating === false || $rating < 1 || $rating > 5) {
        api_error('Rating must be a whole number between 1 and 5.');
    }
    $fareAmount = null;
    if (array_key_exists('fare_amount', $input)) {
        $fareAmount = api_commission_amount($input, 'fare_amount');
        if ((float) $fareAmount <= 0 || (float) $fareAmount > 99999999.99) {
            api_error('fare_amount must be greater than zero and at most 99999999.99.');
        }
    }
    $comment = null;
    if (isset($input['comment']) && is_string($input['comment']) && trim($input['comment']) !== '') {
        $comment = mb_substr(trim($input['comment']), 0, 280);
    }

    $db = database();
    $db->beginTransaction();
    try {
        $rideQuery = $actor['role'] === 'CLB'
            ? "SELECT id, rider_user_id, commuter_user_id, status FROM rides
               WHERE id = ? AND commuter_user_id = ? FOR UPDATE"
            : "SELECT id, rider_user_id, commuter_user_id, status FROM rides
               WHERE id = ? AND rider_user_id = ? FOR UPDATE";
        $ride = $db->prepare($rideQuery);
        $ride->execute([$rideId, $actor['id']]);
        $target = $ride->fetch();
        if (!$target) {
            $db->rollBack();
            api_error('Ride not found or not assigned to you.', 404);
        }
        if (!in_array($target['status'], ['Completed', 'Cancelled'], true)) {
            $db->rollBack();
            api_error('Only completed or cancelled rides can be rated.', 409);
        }

        if ($fareAmount !== null) {
            $updateFare = $db->prepare('UPDATE rides SET fare_amount = ? WHERE id = ?');
            $updateFare->execute([$fareAmount, $rideId]);
        }
        $insert = $db->prepare(
            'INSERT INTO ride_ratings (ride_id, rider_user_id, commuter_user_id, rating, comment)
             VALUES (?, ?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE rating = VALUES(rating), comment = VALUES(comment)'
        );
        $insert->execute([$rideId, $target['rider_user_id'], $actor['id'], $rating, $comment]);
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_response([
        'ride_id' => $rideId,
        'rating' => $rating,
        'fare_amount' => $fareAmount,
    ], 201);
}

function api_assigned_location(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLB'], $actor);
    $rideId = filter_var($_GET['ride_id'] ?? null, FILTER_VALIDATE_INT);
    if ($rideId === false || $rideId < 1) {
        api_error('A valid ride_id is required.');
    }
    $query = database()->prepare(
        "SELECT l.latitude, l.longitude, l.recorded_at,
                TIMESTAMPDIFF(SECOND, l.recorded_at, UTC_TIMESTAMP()) AS position_age_seconds,
                l.recorded_at > " . api_position_fresh_cutoff() . " AS position_fresh
         FROM rides r LEFT JOIN current_locations l ON l.user_id = r.rider_user_id
         WHERE r.id = ? AND r.commuter_user_id = ?
           AND r.status IN ('Accepted', 'Arriving', 'In Progress')
         LIMIT 1"
    );
    $query->execute([$rideId, $actor['id']]);
    $location = $query->fetch();
    if (!$location) {
        api_error('Live location is unavailable for this active ride.', 404);
    }
    // A Rider who has not reported a position even once still holds a live ride,
    // which the ten-second poll used to report as the ride having gone away.
    // Empty coordinates mean "nothing to draw yet", and the client draws nothing.
    if ($location['latitude'] === null) {
        api_response(['location' => new stdClass()]);
    }
    api_response(['location' => $location]);
}

function api_admin_reports(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO', 'AXMA', 'AEX', 'NAV'], $actor);
    if ($actor['role'] === 'CEO') {
        $users = database()->query(
            'SELECT r.name AS role, u.status, COUNT(*) AS total
             FROM users u JOIN roles r ON r.id = u.role_id GROUP BY r.name, u.status'
        );
        $rides = database()->query(
            'SELECT status, COUNT(*) AS total FROM rides GROUP BY status'
        );
    } else {
        $users = database()->prepare(
            'WITH RECURSIVE descendants AS (
               SELECT id FROM users WHERE parent_user_id = ?
               UNION ALL
               SELECT child.id FROM users child JOIN descendants d ON child.parent_user_id = d.id
             )
             SELECT r.name AS role, u.status, COUNT(*) AS total
             FROM users u JOIN roles r ON r.id = u.role_id
             WHERE u.id IN (SELECT id FROM descendants) GROUP BY r.name, u.status'
        );
        $users->execute([$actor['id']]);
        $rides = database()->prepare(
            'WITH RECURSIVE descendants AS (
               SELECT id FROM users WHERE parent_user_id = ?
               UNION ALL
               SELECT child.id FROM users child JOIN descendants d ON child.parent_user_id = d.id
             )
             SELECT r.status, COUNT(*) AS total FROM rides r
             WHERE r.rider_user_id IN (SELECT id FROM descendants) GROUP BY r.status'
        );
        $rides->execute([$actor['id']]);
    }
    api_response(['accounts' => $users->fetchAll(), 'rides' => $rides->fetchAll()]);
}

function api_admin_audit(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO'], $actor);
    $limit = filter_var($_GET['limit'] ?? 100, FILTER_VALIDATE_INT);
    if ($limit === false || $limit < 1 || $limit > 500) {
        api_error('limit must be between 1 and 500.');
    }
    $admin = database()->prepare(
        'SELECT l.id, l.action, l.entity_type, l.entity_id, l.details, l.created_at,
                u.email AS actor_email
         FROM admin_audit_logs l JOIN users u ON u.id = l.actor_user_id
         ORDER BY l.created_at DESC LIMIT ?'
    );
    $admin->bindValue(1, $limit, PDO::PARAM_INT);
    $admin->execute();
    $financial = database()->prepare(
        'SELECT l.id, l.action, l.transaction_id, l.details, l.created_at,
                u.email AS actor_email
         FROM financial_audit_logs l JOIN users u ON u.id = l.actor_user_id
         ORDER BY l.created_at DESC LIMIT ?'
    );
    $financial->bindValue(1, $limit, PDO::PARAM_INT);
    $financial->execute();
    api_response([
        'administrative' => $admin->fetchAll(),
        'financial' => $financial->fetchAll(),
    ]);
}

function api_update_ride_review(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLB'], $actor);
    $input = api_input();
    $rideId = api_positive_int($input, 'ride_id');
    $fareAmount = api_commission_amount($input, 'fare_amount');
    if ((float) $fareAmount <= 0 || (float) $fareAmount > 99999999.99) {
        api_error('fare_amount must be greater than zero and at most 99999999.99.');
    }

    $comment = $input['comment'] ?? '';
    if (!is_string($comment)) {
        api_error('comment must be a string.');
    }
    $comment = mb_substr(trim($comment), 0, 280);
    $rating = null;
    if (array_key_exists('rating', $input)) {
        $rating = filter_var($input['rating'], FILTER_VALIDATE_INT);
        if ($rating === false || $rating < 1 || $rating > 5) {
            api_error('Rating must be a whole number between 1 and 5.');
        }
    }

    $db = database();
    $db->beginTransaction();
    try {
        $rideQuery = $db->prepare(
            'SELECT id, rider_user_id, status FROM rides
             WHERE id = ? AND commuter_user_id = ? FOR UPDATE'
        );
        $rideQuery->execute([$rideId, $actor['id']]);
        $ride = $rideQuery->fetch();
        if (!$ride) {
            $db->rollBack();
            api_error('Ride not found or not assigned to you.', 404);
        }
        if ($ride['status'] !== 'Completed') {
            $db->rollBack();
            api_error('Only completed rides can be edited.', 409);
        }

        $reviewQuery = $db->prepare(
            'SELECT id FROM ride_ratings
             WHERE ride_id = ? AND commuter_user_id = ? FOR UPDATE'
        );
        $reviewQuery->execute([$rideId, $actor['id']]);
        $existingReview = $reviewQuery->fetch();
        if (!$existingReview && $comment !== '' && $rating === null) {
            $db->rollBack();
            api_error('Choose a rating before adding a comment.', 422);
        }

        $updateFare = $db->prepare('UPDATE rides SET fare_amount = ? WHERE id = ?');
        $updateFare->execute([$fareAmount, $rideId]);
        if ($rating !== null) {
            $upsertReview = $db->prepare(
                'INSERT INTO ride_ratings
                    (ride_id, rider_user_id, commuter_user_id, rating, comment)
                 VALUES (?, ?, ?, ?, ?)
                 ON DUPLICATE KEY UPDATE rating = VALUES(rating), comment = VALUES(comment)'
            );
            $upsertReview->execute([
                $rideId,
                $ride['rider_user_id'],
                $actor['id'],
                $rating,
                $comment === '' ? null : $comment,
            ]);
        } elseif ($existingReview) {
            $updateComment = $db->prepare(
                'UPDATE ride_ratings SET comment = ?
                 WHERE ride_id = ? AND commuter_user_id = ?'
            );
            $updateComment->execute([
                $comment === '' ? null : $comment,
                $rideId,
                $actor['id'],
            ]);
        }
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_response([
        'ride_id' => $rideId,
        'fare_amount' => $fareAmount,
        'comment' => $comment === '' ? null : $comment,
        'rating' => $rating,
    ]);
}

function api_ride_history(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLP', 'CLB'], $actor);
    $limit = filter_var($_GET['limit'] ?? 50, FILTER_VALIDATE_INT);
    if ($limit === false || $limit < 1 || $limit > 100) {
        api_error('limit must be between 1 and 100.');
    }
    $column = $actor['role'] === 'CLP' ? 'rider_user_id' : 'commuter_user_id';
    $query = database()->prepare(
        "SELECT r.id,
            CASE WHEN r.status = 'Accepted' AND q.scheduled_pickup_at > UTC_TIMESTAMP()
                 THEN 'Scheduled' ELSE r.status END AS status,
            r.fare_amount, r.accepted_at, r.started_at, r.completed_at, r.cancelled_at,
                 r.commuter_user_id AS commuter_id,
                (SELECT h.changed_by FROM ride_status_history h
                  WHERE h.ride_id = r.id AND h.status = 'Cancelled'
                  ORDER BY h.id DESC LIMIT 1) AS cancelled_by,
                q.scheduled_pickup_at,
                q.pickup_latitude, q.pickup_longitude, q.pickup_label,
                q.destination_latitude, q.destination_longitude, q.destination_label,
                rider.id AS rider_id,
                rider.first_name AS rider_first_name, rider.last_name AS rider_last_name,
                rider.photo_path AS rider_photo_path,
                commuter.first_name AS commuter_first_name,
                commuter.last_name AS commuter_last_name,
                EXISTS (SELECT 1 FROM ride_ratings rr WHERE rr.ride_id = r.id) AS rated,
                (SELECT rr.rating FROM ride_ratings rr
                  WHERE rr.ride_id = r.id LIMIT 1) AS rider_rating,
                COALESCE(
                  (SELECT pt.vehicle_type FROM point_transactions pt
                    WHERE pt.ride_id = r.id
                      AND pt.user_id = r.commuter_user_id
                      AND pt.kind = 'Ride commission'
                    ORDER BY pt.id LIMIT 1),
                  (SELECT v.vehicle_type FROM vehicles v
                    WHERE v.rider_user_id = r.rider_user_id
                      AND v.approved_at IS NOT NULL
                    ORDER BY v.id DESC LIMIT 1)
                ) AS vehicle_type,
                (SELECT v.photo_path FROM vehicles v
                  WHERE v.rider_user_id = r.rider_user_id
                    AND v.approved_at IS NOT NULL
                  ORDER BY v.id DESC LIMIT 1) AS vehicle_photo_path
         FROM rides r JOIN ride_requests q ON q.id = r.request_id
         JOIN users rider ON rider.id = r.rider_user_id
         JOIN users commuter ON commuter.id = r.commuter_user_id
         WHERE r.{$column} = ? ORDER BY r.created_at DESC LIMIT ?"
    );
    $query->bindValue(1, (int) $actor['id'], PDO::PARAM_INT);
    $query->bindValue(2, $limit, PDO::PARAM_INT);
    $query->execute();
    $rides = array_map(static function (array $ride): array {
        $ride['rated'] = (bool) $ride['rated'];
        return $ride;
    }, $query->fetchAll());
    $summaryQuery = database()->prepare(
        "SELECT COUNT(*) AS total_count,
                COALESCE(SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END), 0) AS completed_count,
                COALESCE(SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END), 0) AS cancelled_count
         FROM rides WHERE {$column} = ?"
    );
    $summaryQuery->execute([(int) $actor['id']]);
    api_response([
        'rides' => $rides,
        'summary' => $summaryQuery->fetch(),
    ]);
}

function api_my_ride_requests(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLB'], $actor);
    $db = database();
    api_activate_due_scheduled_requests($db);
    $expire = $db->prepare(
        "UPDATE ride_requests SET status = 'Expired'
         WHERE commuter_user_id = ? AND status = 'Requested'
           AND expires_at <= UTC_TIMESTAMP()"
    );
    $expire->execute([$actor['id']]);
    $query = $db->prepare(
        'SELECT id, selected_rider_user_id, pickup_label, destination_label, status,
            scheduled_pickup_at, created_at, expires_at
         FROM ride_requests WHERE commuter_user_id = ?
         ORDER BY created_at DESC LIMIT 50'
    );
    $query->execute([$actor['id']]);
    api_response(['requests' => $query->fetchAll()]);
}

function api_ride_messages(array $actor): never
{
    api_require_roles(['CLP', 'CLB'], $actor);
    $method = strtoupper($_SERVER['REQUEST_METHOD'] ?? '');
    if (!in_array($method, ['GET', 'POST'], true)) {
        api_error('Method not allowed.', 405);
    }
    $input = $method === 'POST' ? api_input() : [];
    $rideId = $method === 'POST'
        ? api_positive_int($input, 'ride_id')
        : filter_var($_GET['ride_id'] ?? null, FILTER_VALIDATE_INT);
    if ($rideId === false || $rideId === null || (int) $rideId < 1) {
        api_error('A valid ride_id is required.');
    }

    $db = database();
    $membership = $db->prepare(
        "SELECT id FROM rides
         WHERE id = ? AND status IN ('Accepted', 'Arriving', 'In Progress')
           AND (commuter_user_id = ? OR rider_user_id = ?)"
    );
    $membership->execute([$rideId, $actor['id'], $actor['id']]);
    if (!$membership->fetchColumn()) {
        api_error('Messages are available only to participants in an active ride.', 403);
    }

    $participants = $db->prepare(
        'SELECT commuter_user_id, rider_user_id FROM rides WHERE id = ?'
    );
    $participants->execute([(int) $rideId]);
    $ride = $participants->fetch();
    $partnerId = (int) ($actor['role'] === 'CLP'
        ? $ride['commuter_user_id']
        : $ride['rider_user_id']);
    $conversationId = api_open_conversation($db, $actor, $partnerId);

    if ($method === 'POST') {
        $body = $input['body'] ?? '';
        if (!is_string($body)) {
            api_error('Message body must be text.');
        }
        $body = trim($body);
        if (mb_strlen($body) > 1000) {
            api_error('Message must contain between 1 and 1000 characters.');
        }
        $photoPath = null;
        $photo = api_decode_profile_photo($input['photo_base64'] ?? null, 'Photo');
        if ($photo !== null) {
            $photoPath = api_store_profile_photo(
                $photo['binary'],
                $photo['extension'],
                'messages',
                'Photo'
            );
        }
        // Either half is enough on its own: a picture of the pickup spot with no
        // text is still a message.
        if ($body === '' && $photoPath === null) {
            api_error('Write a message or attach a photo.');
        }
        $insert = $db->prepare(
            'INSERT INTO conversation_messages (conversation_id, sender_user_id, body, photo_path)
             VALUES (?, ?, ?, ?)'
        );
        $insert->execute([$conversationId, $actor['id'], $body, $photoPath]);
    }

    $messages = $db->prepare(
        'SELECT id, sender_user_id, body, photo_path, created_at
         FROM conversation_messages WHERE conversation_id = ?
         ORDER BY created_at DESC, id DESC LIMIT 100'
    );
    $messages->execute([$conversationId]);
    $rows = array_reverse($messages->fetchAll());

    // Reading the thread is what marks it read, so the tab badge clears by
    // opening it. The count reported back is the one from before this read.
    $marker = $db->prepare(
        'SELECT last_read_id FROM conversation_message_reads
         WHERE conversation_id = ? AND user_id = ?'
    );
    $marker->execute([$conversationId, $actor['id']]);
    $lastReadId = (int) $marker->fetchColumn();
    $unread = 0;
    foreach ($rows as $message) {
        if ((int) $message['id'] > $lastReadId
            && (int) $message['sender_user_id'] !== (int) $actor['id']) {
            $unread++;
        }
    }
    $newestId = $rows === [] ? 0 : (int) $rows[array_key_last($rows)]['id'];
    if ($newestId > $lastReadId) {
        $db->prepare(
            'INSERT INTO conversation_message_reads
               (conversation_id, user_id, last_read_id) VALUES (?, ?, ?)
             ON DUPLICATE KEY UPDATE last_read_id = VALUES(last_read_id)'
        )->execute([$conversationId, (int) $actor['id'], $newestId]);
    }
    api_response(['messages' => $rows, 'unread' => $unread]);
}

function api_conversations(array $actor): never
{
    api_require_roles(['CLP', 'CLB'], $actor);
    $method = strtoupper($_SERVER['REQUEST_METHOD'] ?? '');
    if ($method === 'POST') {
        $input = api_input();
        $partnerId = api_positive_int($input, 'partner_user_id');
        $db = database();
        if (!api_is_nearby_conversation_partner($db, $actor, $partnerId)) {
            api_error('Start a conversation from a nearby Rider or Commuter profile.', 403);
        }
        $conversationId = api_open_conversation($db, $actor, $partnerId);
        $query = database()->prepare(
            'SELECT id, commuter_user_id, rider_user_id FROM conversations WHERE id = ?'
        );
        $query->execute([$conversationId]);
        api_response(['conversation' => $query->fetch()], 201);
    }
    if ($method !== 'GET') {
        api_error('Method not allowed.', 405);
    }

    $query = database()->prepare(
        'SELECT c.id,
                partner.id AS partner_user_id,
                partner.first_name AS partner_first_name,
                partner.photo_path AS partner_photo_path,
                partner_role.name AS partner_role,
                latest.body AS last_message,
                latest.photo_path AS last_photo_path,
                latest.created_at AS last_message_at,
                (SELECT COUNT(*)
                 FROM conversation_messages unread
                 LEFT JOIN conversation_message_reads marker
                   ON marker.conversation_id = c.id AND marker.user_id = ?
                 WHERE unread.conversation_id = c.id
                   AND unread.sender_user_id <> ?
                   AND unread.id > COALESCE(marker.last_read_id, 0)) AS unread
         FROM conversations c
         JOIN users partner
           ON partner.id = CASE
             WHEN c.commuter_user_id = ? THEN c.rider_user_id
             ELSE c.commuter_user_id
           END
         JOIN roles partner_role ON partner_role.id = partner.role_id
         LEFT JOIN conversation_messages latest
           ON latest.id = (
             SELECT MAX(m.id) FROM conversation_messages m
             WHERE m.conversation_id = c.id
           )
         WHERE c.commuter_user_id = ? OR c.rider_user_id = ?
         ORDER BY COALESCE(latest.created_at, c.created_at) DESC, c.id DESC'
    );
    $query->execute([
        (int) $actor['id'],
        (int) $actor['id'],
        (int) $actor['id'],
        (int) $actor['id'],
        (int) $actor['id'],
    ]);
    $conversations = array_map(static function (array $row): array {
        $row['id'] = (int) $row['id'];
        $row['partner_user_id'] = (int) $row['partner_user_id'];
        $row['unread'] = (int) $row['unread'];
        return $row;
    }, $query->fetchAll());
    api_response(['conversations' => $conversations]);
}

function api_open_conversation(PDO $db, array $actor, int $partnerId): int
{
    if ($partnerId < 1 || $partnerId === (int) $actor['id']) {
        api_error('Choose a valid conversation partner.');
    }
    $expectedRole = $actor['role'] === 'CLP' ? 'CLB' : 'CLP';
    $partner = $db->prepare(
        'SELECT r.name AS role
         FROM users u JOIN roles r ON r.id = u.role_id
         WHERE u.id = ? AND u.status = ?'
    );
    $partner->execute([$partnerId, 'Active']);
    $account = $partner->fetch();
    if (!$account || $account['role'] !== $expectedRole) {
        api_error('Conversations are only available between active Riders and Commuters.', 403);
    }
    $commuterId = $actor['role'] === 'CLB' ? (int) $actor['id'] : $partnerId;
    $riderId = $actor['role'] === 'CLP' ? (int) $actor['id'] : $partnerId;
    $db->prepare(
        'INSERT IGNORE INTO conversations (commuter_user_id, rider_user_id) VALUES (?, ?)'
    )->execute([$commuterId, $riderId]);
    $query = $db->prepare(
        'SELECT id FROM conversations WHERE commuter_user_id = ? AND rider_user_id = ?'
    );
    $query->execute([$commuterId, $riderId]);
    $conversationId = $query->fetchColumn();
    if (!$conversationId) {
        api_error('The conversation could not be opened.', 500);
    }
    return (int) $conversationId;
}

function api_is_nearby_conversation_partner(PDO $db, array $actor, int $partnerId): bool
{
    if ($actor['role'] === 'CLB') {
        $query = $db->prepare(
            'SELECT u.id
             FROM rider_profiles rp
             JOIN users u ON u.id = rp.user_id
             JOIN current_locations rider_location ON rider_location.user_id = u.id
             JOIN current_locations commuter_location ON commuter_location.user_id = ?
             LEFT JOIN service_areas a
               ON a.id = rp.service_area_id AND a.status = ?
             WHERE rp.user_id = ? AND u.status = ? AND rp.approved_at IS NOT NULL
               AND rp.online = 1
               AND (a.id IS NULL OR a.organizational_unit_id = ?)
               AND ST_Distance_Sphere(
                 POINT(rider_location.longitude, rider_location.latitude),
                 POINT(commuter_location.longitude, commuter_location.latitude)
               ) <= COALESCE(a.matching_radius_meters, ?)
             LIMIT 1'
        );
        $query->execute([
            (int) $actor['id'],
            'Active',
            $partnerId,
            'Active',
            $actor['organizational_unit_id'],
            API_DEFAULT_MATCH_RADIUS_METERS,
        ]);
        return (bool) $query->fetchColumn();
    }

    $query = $db->prepare(
        'SELECT partner.id
         FROM users partner
         JOIN roles partner_role ON partner_role.id = partner.role_id
         JOIN current_locations commuter_location ON commuter_location.user_id = partner.id
         JOIN current_locations rider_location ON rider_location.user_id = ?
         WHERE partner.id = ? AND partner.status = ? AND partner_role.name = ?
           AND ST_Distance_Sphere(
             POINT(commuter_location.longitude, commuter_location.latitude),
             POINT(rider_location.longitude, rider_location.latitude)
           ) <= ?
         LIMIT 1'
    );
    $query->execute([
        (int) $actor['id'],
        $partnerId,
        'Active',
        'CLB',
        API_DEFAULT_MATCH_RADIUS_METERS,
    ]);
    return (bool) $query->fetchColumn();
}

function api_conversation_messages(array $actor): never
{
    api_require_roles(['CLP', 'CLB'], $actor);
    $method = strtoupper($_SERVER['REQUEST_METHOD'] ?? '');
    if (!in_array($method, ['GET', 'POST'], true)) {
        api_error('Method not allowed.', 405);
    }
    $input = $method === 'POST' ? api_input() : [];
    $conversationId = $method === 'POST'
        ? api_positive_int($input, 'conversation_id')
        : filter_var($_GET['conversation_id'] ?? null, FILTER_VALIDATE_INT);
    if ($conversationId === false || $conversationId === null || (int) $conversationId < 1) {
        api_error('A valid conversation_id is required.');
    }

    $db = database();
    $membership = $db->prepare(
        'SELECT id FROM conversations
         WHERE id = ? AND (commuter_user_id = ? OR rider_user_id = ?)'
    );
    $membership->execute([(int) $conversationId, $actor['id'], $actor['id']]);
    if (!$membership->fetchColumn()) {
        api_error('You are not a participant in this conversation.', 403);
    }

    if ($method === 'POST') {
        $body = $input['body'] ?? '';
        if (!is_string($body)) {
            api_error('Message body must be text.');
        }
        $body = trim($body);
        if (mb_strlen($body) > 1000) {
            api_error('Message must contain between 1 and 1000 characters.');
        }
        $photoPath = null;
        $photo = api_decode_profile_photo($input['photo_base64'] ?? null, 'Photo');
        if ($photo !== null) {
            $photoPath = api_store_profile_photo(
                $photo['binary'],
                $photo['extension'],
                'messages',
                'Photo'
            );
        }
        if ($body === '' && $photoPath === null) {
            api_error('Write a message or attach a photo.');
        }
        $db->prepare(
            'INSERT INTO conversation_messages (conversation_id, sender_user_id, body, photo_path)
             VALUES (?, ?, ?, ?)'
        )->execute([(int) $conversationId, $actor['id'], $body, $photoPath]);
    }

    $messages = $db->prepare(
        'SELECT id, sender_user_id, body, photo_path, created_at
         FROM conversation_messages WHERE conversation_id = ?
         ORDER BY created_at DESC, id DESC LIMIT 100'
    );
    $messages->execute([(int) $conversationId]);
    $rows = array_reverse($messages->fetchAll());
    $marker = $db->prepare(
        'SELECT last_read_id FROM conversation_message_reads
         WHERE conversation_id = ? AND user_id = ?'
    );
    $marker->execute([(int) $conversationId, $actor['id']]);
    $lastReadId = (int) $marker->fetchColumn();
    $unread = 0;
    foreach ($rows as $message) {
        if ((int) $message['id'] > $lastReadId
            && (int) $message['sender_user_id'] !== (int) $actor['id']) {
            $unread++;
        }
    }
    $newestId = $rows === [] ? 0 : (int) $rows[array_key_last($rows)]['id'];
    if ($newestId > $lastReadId) {
        $db->prepare(
            'INSERT INTO conversation_message_reads
               (conversation_id, user_id, last_read_id) VALUES (?, ?, ?)
             ON DUPLICATE KEY UPDATE last_read_id = VALUES(last_read_id)'
        )->execute([(int) $conversationId, (int) $actor['id'], $newestId]);
    }
    api_response(['messages' => $rows, 'unread' => $unread]);
}

function api_notifications(array $actor): never
{
    api_method('GET');
    $query = database()->prepare(
        'SELECT id, type, title, message, read_at, created_at,
                TIMESTAMPDIFF(SECOND, created_at, CURRENT_TIMESTAMP) AS age_seconds
         FROM notifications WHERE user_id = ? ORDER BY id DESC LIMIT 100'
    );
    $query->execute([$actor['id']]);
    api_response([
        'notifications' => $query->fetchAll(),
        'notice_sounds' => api_effective_notice_sounds((int) $actor['id']),
    ]);
}

function api_get_notice_sound_preferences(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLP', 'CLB'], $actor);
    api_response(api_notice_sound_preferences((int) $actor['id']));
}

function api_set_notice_sound_preferences(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLP', 'CLB'], $actor);
    $input = api_input();
    $db = database();
    $userId = (int) $actor['id'];
    $preferences = api_notice_sound_preferences($userId);

    if (isset($input['audio_base64'])) {
        $type = $input['sound_type'] ?? null;
        if (!in_array($type, ['success', 'revert'], true)) {
            api_error('Choose a success or cancellation/error sound.');
        }
        $upload = api_decode_ringtone($input['audio_base64']);
        if ($upload === null) {
            api_error('Choose an audio file to upload.');
        }
        $stored = api_store_profile_photo(
            $upload['binary'],
            $upload['extension'],
            API_NOTICE_SOUND_UPLOAD_FOLDER,
            'Ringtone'
        );
        $selectedColumn = $type . '_path';
        $uploadColumn = $type . '_upload_path';
        $previousUpload = $preferences[$uploadColumn];
        try {
            $db->prepare(
                "INSERT INTO user_notice_sounds (user_id) VALUES (?)
                 ON DUPLICATE KEY UPDATE user_id = VALUES(user_id)"
            )->execute([$userId]);
            $db->prepare(
                "UPDATE user_notice_sounds
                 SET {$uploadColumn} = ?
                 WHERE user_id = ?"
            )->execute([$stored, $userId]);
        } catch (Throwable $exception) {
            api_delete_profile_photo($stored, API_NOTICE_SOUND_UPLOAD_FOLDER);
            throw $exception;
        }
        if ($previousUpload !== $preferences[$selectedColumn]) {
            api_delete_profile_photo($previousUpload, API_NOTICE_SOUND_UPLOAD_FOLDER);
        }
        api_audit($actor, 'notice_sound.uploaded', 'user', $userId, [
            'type' => $type,
            'extension' => $upload['extension'],
        ]);
        api_response(api_notice_sound_preferences($userId));
    }

    if (!array_key_exists('success_path', $input) || !array_key_exists('revert_path', $input)) {
        api_error('Choose a sound for each event or use the defaults.');
    }
    $successPath = $input['success_path'];
    $revertPath = $input['revert_path'];
    foreach ([
        'success' => $successPath,
        'revert' => $revertPath,
    ] as $type => $path) {
        if (
            $path !== null
            && (!is_string($path) || !in_array(
                $path,
                [$preferences[$type . '_upload_path'], $preferences[$type . '_path']],
                true
            ))
        ) {
            api_error('Choose one of your uploaded sounds or use the default.', 404);
        }
    }
    $db->prepare(
        'INSERT INTO user_notice_sounds (user_id, success_path, revert_path)
         VALUES (?, ?, ?)
         ON DUPLICATE KEY UPDATE success_path = VALUES(success_path), revert_path = VALUES(revert_path)'
    )->execute([$userId, $successPath, $revertPath]);
    foreach ([
        'success' => $successPath,
        'revert' => $revertPath,
    ] as $type => $path) {
        $previousSelection = $preferences[$type . '_path'];
        if ($previousSelection !== $path && $previousSelection !== $preferences[$type . '_upload_path']) {
            api_delete_profile_photo(
                $previousSelection,
                API_NOTICE_SOUND_UPLOAD_FOLDER
            );
        }
    }
    api_audit($actor, 'notice_sound.preferences_updated', 'user', $userId);
    api_response(api_notice_sound_preferences($userId));
}

function api_notice_sound_preferences(int $userId): array
{
    $query = database()->prepare(
        'SELECT success_path, success_upload_path, revert_path, revert_upload_path
         FROM user_notice_sounds WHERE user_id = ?'
    );
    $query->execute([$userId]);
    $stored = $query->fetch() ?: [];
    $defaults = api_notice_sounds();
    $successPath = $stored['success_path'] ?? null;
    $revertPath = $stored['revert_path'] ?? null;

    return [
        'success_path' => $successPath,
        'success_upload_path' => $stored['success_upload_path'] ?? null,
        'revert_path' => $revertPath,
        'revert_upload_path' => $stored['revert_upload_path'] ?? null,
        'defaults' => $defaults,
        'effective' => [
            'success' => $successPath ?? $defaults['success'],
            'revert' => $revertPath ?? $defaults['revert'],
            'message' => $defaults['message'],
            'scheduled_reminder' => $defaults['scheduled_reminder'],
        ],
    ];
}

function api_effective_notice_sounds(int $userId): array
{
    return api_notice_sound_preferences($userId)['effective'];
}

function api_mark_notifications_read(array $actor): never
{
    api_method('POST');
    $update = database()->prepare(
        'UPDATE notifications SET read_at = UTC_TIMESTAMP()
         WHERE user_id = ? AND read_at IS NULL'
    );
    $update->execute([$actor['id']]);
    api_response(['marked' => $update->rowCount()]);
}

function api_create_organization(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $input = api_input();
    $name = api_required_string($input, 'name', 160);
    $insert = database()->prepare('INSERT INTO organizations (name) VALUES (?)');
    $insert->execute([$name]);
    $id = (int) database()->lastInsertId();
    api_audit($actor, 'organization.created', 'organization', $id);
    api_response(['id' => $id], 201);
}

function api_create_organizational_unit(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $input = api_input();
    $organizationId = api_positive_int($input, 'organization_id');
    $name = api_required_string($input, 'name', 160);
    $parentUnitId = isset($input['parent_unit_id']) ? api_positive_int($input, 'parent_unit_id') : null;
    $organization = database()->prepare('SELECT id FROM organizations WHERE id = ? AND status = \'Active\'');
    $organization->execute([$organizationId]);
    if (!$organization->fetchColumn()) {
        api_error('Organization does not exist or is inactive.');
    }
    if ($parentUnitId !== null) {
        $parent = database()->prepare(
            'SELECT id FROM organizational_units WHERE id = ? AND organization_id = ? AND status = \'Active\''
        );
        $parent->execute([$parentUnitId, $organizationId]);
        if (!$parent->fetchColumn()) {
            api_error('Parent unit must belong to this organization.');
        }
    }
    $insert = database()->prepare(
        'INSERT INTO organizational_units (organization_id, parent_unit_id, name) VALUES (?, ?, ?)'
    );
    $insert->execute([$organizationId, $parentUnitId, $name]);
    $id = (int) database()->lastInsertId();
    api_audit($actor, 'organizational_unit.created', 'organizational_unit', $id);
    api_response(['id' => $id], 201);
}

function api_update_rider_profile(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLP'], $actor);
    $input = api_input();
    $firstName = api_required_string($input, 'first_name', 80);
    $lastName = api_required_string($input, 'last_name', 80);
    $make = api_required_string($input, 'make', 80);
    $model = api_required_string($input, 'model', 80);
    $nameChanged = $firstName !== $actor['first_name'] || $lastName !== $actor['last_name'];
    $debitPin = $input['debit_pin'] ?? null;
    if ($nameChanged && (!is_string($debitPin) || !preg_match('/^\d{6}$/D', $debitPin))) {
        api_error('Enter your 6-digit Debit PIN to change your name.');
    }
    if ($nameChanged) {
        api_verify_debit_pin((int) $actor['id'], $debitPin);
    }

    $db = database();
    $db->beginTransaction();
    try {
        $vehicleQuery = $db->prepare(
            "SELECT id FROM vehicles
             WHERE rider_user_id = ? AND approval_status <> 'Rejected'
             ORDER BY (approved_at IS NULL), approved_at DESC, created_at DESC
             LIMIT 1 FOR UPDATE"
        );
        $vehicleQuery->execute([(int) $actor['id']]);
        $vehicleId = $vehicleQuery->fetchColumn();
        if ($vehicleId === false) {
            $db->rollBack();
            api_error('Add a vehicle before editing its brand or model.', 404);
        }

        $db->prepare('UPDATE users SET first_name = ?, last_name = ? WHERE id = ?')
            ->execute([$firstName, $lastName, (int) $actor['id']]);
        $db->prepare('UPDATE vehicles SET make = ?, model = ? WHERE id = ? AND rider_user_id = ?')
            ->execute([$make, $model, (int) $vehicleId, (int) $actor['id']]);
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_audit($actor, 'rider.profile_updated', 'user', (int) $actor['id']);
    api_response([
        'user' => ['first_name' => $firstName, 'last_name' => $lastName],
        'vehicle' => ['make' => $make, 'model' => $model],
    ]);
}

function api_update_commuter_profile(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLB'], $actor);
    $input = api_input();
    $firstName = api_required_string($input, 'first_name', 80);
    $lastName = api_required_string($input, 'last_name', 80);
    $nameChanged = $firstName !== $actor['first_name'] || $lastName !== $actor['last_name'];
    $debitPin = $input['debit_pin'] ?? null;
    if ($nameChanged && (!is_string($debitPin) || !preg_match('/^\d{6}$/D', $debitPin))) {
        api_error('Enter your 6-digit Debit PIN to change your name.');
    }
    if ($nameChanged) {
        api_verify_debit_pin((int) $actor['id'], $debitPin);
    }

    $db = database();
    $db->beginTransaction();
    try {
        $update = $db->prepare('UPDATE users SET first_name = ?, last_name = ? WHERE id = ?');
        $update->execute([$firstName, $lastName, (int) $actor['id']]);
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_audit($actor, 'commuter.profile_name_updated', 'user', (int) $actor['id']);
    api_response(['user' => ['first_name' => $firstName, 'last_name' => $lastName]]);
}

function api_create_vehicle(array $actor): never
{
    api_method('POST');
    api_require_roles(['CLP'], $actor);
    $input = api_input();
    $make = api_required_string($input, 'make', 80);
    $model = api_required_string($input, 'model', 80);
    $color = api_required_string($input, 'color', 50);
    $plate = strtoupper(api_required_string($input, 'plate_number', 32));
    $type = $input['vehicle_type'] ?? null;
    if (!is_string($type) || ($type = api_vehicle_type_name($type)) === null) {
        api_error('Choose a vehicle type from the available options.');
    }
    $photoPath = null;
    if (isset($input['photo_base64']) && $input['photo_base64'] !== '') {
        $decoded = api_decode_profile_photo($input['photo_base64']);
        $photoPath = api_store_profile_photo(
            $decoded['binary'],
            $decoded['extension'],
            'vehicles',
            'Vehicle photo'
        );
    }
    try {
        $insert = database()->prepare(
            'INSERT INTO vehicles (rider_user_id, make, model, color, plate_number, vehicle_type, photo_path)
             VALUES (?, ?, ?, ?, ?, ?, ?)'
        );
        $insert->execute([$actor['id'], $make, $model, $color, $plate, $type, $photoPath]);
    } catch (PDOException $exception) {
        api_delete_profile_photo($photoPath, 'vehicles');
        if ($exception->getCode() === '23000') {
            api_error('This vehicle plate is already registered.', 409);
        }
        throw $exception;
    }
    $id = (int) database()->lastInsertId();
    api_audit($actor, 'vehicle.created', 'vehicle', $id);
    api_response(['id' => $id, 'status' => 'Pending Approval', 'vehicle_type' => $type], 201);
}

function api_rider_vehicle_types(array $actor): never
{
    api_method('GET');
    api_require_roles(['CLB', 'CLP'], $actor);
    $types = database()->query(
        'SELECT name FROM vehicle_types ORDER BY sort_order, name'
    )->fetchAll(PDO::FETCH_COLUMN);

    api_response(['vehicle_types' => $types]);
}

function api_change_vehicle_status(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO', 'AXMA', 'AEX', 'NAV'], $actor);
    $input = api_input();
    $vehicleId = api_positive_int($input, 'vehicle_id');
    $status = $input['status'] ?? null;
    if (!is_string($status) || !in_array($status, ['Approved', 'Rejected'], true)) {
        api_error('Vehicle status must be Approved or Rejected.');
    }
    $query = database()->prepare('SELECT id, rider_user_id FROM vehicles WHERE id = ?');
    $query->execute([$vehicleId]);
    $vehicle = $query->fetch();
    if (!$vehicle || !api_account_is_in_scope($actor, (int) $vehicle['rider_user_id'])) {
        api_error('Vehicle is outside your organizational scope.', 403);
    }
    $update = database()->prepare(
        'UPDATE vehicles SET approval_status = ?, approved_at = ? WHERE id = ?'
    );
    $update->execute([
        $status,
        $status === 'Approved' ? gmdate('Y-m-d H:i:s') : null,
        $vehicleId,
    ]);
    api_audit($actor, 'vehicle.status_changed', 'vehicle', $vehicleId, ['status' => $status]);
    api_response(['vehicle_id' => $vehicleId, 'status' => $status]);
}

function api_list_vehicles(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO', 'AXMA', 'AEX', 'NAV'], $actor);
    api_require_permission($actor, 'accounts.list');
    if ($actor['role'] === 'CEO') {
        $query = database()->query(
            "SELECT v.id, v.rider_user_id, v.make, v.model, v.color, v.plate_number,
                    v.vehicle_type, v.approval_status AS status, v.approved_at,
                    u.first_name, u.last_name
             FROM vehicles v JOIN users u ON u.id = v.rider_user_id
             ORDER BY v.created_at DESC LIMIT 500"
        );
    } else {
        $query = database()->prepare(
            "WITH RECURSIVE descendants AS (
               SELECT id FROM users WHERE parent_user_id = ?
               UNION ALL
               SELECT child.id FROM users child JOIN descendants d ON child.parent_user_id = d.id
             )
             SELECT v.id, v.rider_user_id, v.make, v.model, v.color, v.plate_number,
                    v.vehicle_type, v.approval_status AS status, v.approved_at,
                    u.first_name, u.last_name
             FROM vehicles v JOIN users u ON u.id = v.rider_user_id
             WHERE u.id IN (SELECT id FROM descendants)
             ORDER BY v.created_at DESC LIMIT 500"
        );
        $query->execute([$actor['id']]);
    }
    api_response(['vehicles' => $query->fetchAll()]);
}

function api_commission_rows(): array
{
    $query = database()->query(
        "SELECT s.vehicle_type, s.amount, s.currency, s.updated_at,
                CONCAT(u.first_name, ' ', u.last_name) AS updated_by
         FROM ride_commission_settings s
         JOIN vehicle_types t ON t.name = s.vehicle_type
         LEFT JOIN users u ON u.id = s.updated_by
         ORDER BY t.sort_order, t.name"
    );

    return $query->fetchAll();
}

function api_commission_settings(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO'], $actor);
    api_response(['commission' => api_commission_rows()]);
}

function api_dashboard_customization(array $actor): never
{
    api_method('GET');
    $allowedRoles = ['CLP', 'CLB'];
    if (!in_array($actor['role'], $allowedRoles, true)) {
        api_error('Dashboard customization is only available to Rider and Commuter accounts.', 403);
    }

    $role = $actor['role'];
    $query = database()->prepare(
        'SELECT role, accent_hex, appearance, marker_path, destination_marker_path FROM dashboard_customization_settings WHERE role = ?'
    );
    $query->execute([$role]);
    $settings = $query->fetch();
    api_response(['customization' => $settings ?: [
        'role' => $role,
        'accent_hex' => 'FF1D63D8',
        'appearance' => 'auto',
        'marker_path' => null,
    ]]);
}

function api_dashboard_customization_admin(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO'], $actor);
    $query = database()->query(
        "SELECT role, accent_hex, appearance, marker_path, destination_marker_path, updated_at
         FROM dashboard_customization_settings
         WHERE role IN ('CLP', 'CLB')
         ORDER BY role"
    );
    $rows = $query->fetchAll();
    $byRole = [];
    foreach ($rows as $row) {
        $byRole[$row['role']] = $row;
    }
    foreach (['CLP', 'CLB'] as $role) {
        $byRole[$role] ??= [
            'role' => $role,
            'accent_hex' => 'FF1D63D8',
            'appearance' => 'auto',
            'marker_path' => null,
            'destination_marker_path' => null,
            'updated_at' => null,
        ];
    }
    api_response(['customization' => array_values($byRole)]);
}

function api_update_dashboard_customization(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $input = api_input();
    $role = $input['role'] ?? null;
    $accent = $input['accent_hex'] ?? null;
    $appearance = $input['appearance'] ?? null;

    if (!is_string($role) || !in_array($role, ['CLP', 'CLB'], true)) {
        api_error('Choose Rider or Commuter customization.', 422);
    }
    if (!is_string($accent) || !preg_match('/^[0-9A-Fa-f]{8}$/D', $accent)) {
        api_error('Choose a valid accent color.', 422);
    }
    if (!is_string($appearance) || !in_array($appearance, ['light', 'dark', 'auto'], true)) {
        api_error('Choose a valid appearance mode.', 422);
    }

    $db = database();
    $upsert = $db->prepare(
        'INSERT INTO dashboard_customization_settings (role, accent_hex, appearance, updated_by)
         VALUES (?, ?, ?, ?)
         ON DUPLICATE KEY UPDATE accent_hex = VALUES(accent_hex), appearance = VALUES(appearance),
             updated_by = VALUES(updated_by), updated_at = CURRENT_TIMESTAMP'
    );
    $upsert->execute([$role, strtoupper($accent), $appearance, (int) $actor['id']]);
    api_audit($actor, 'dashboard.customization.updated', 'dashboard_customization_setting', null, [
        'role' => $role,
        'accent_hex' => strtoupper($accent),
        'appearance' => $appearance,
    ]);
    api_response(['customization' => [
        'role' => $role,
        'accent_hex' => strtoupper($accent),
        'appearance' => $appearance,
    ]]);
}

function api_ensure_passenger_feature_settings(): PDO
{
    $db = database();
    $db->exec(
        'CREATE TABLE IF NOT EXISTS passenger_feature_settings (
            feature_key VARCHAR(64) NOT NULL,
            enabled TINYINT(1) NOT NULL DEFAULT 1,
            updated_by BIGINT UNSIGNED NULL,
            updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (feature_key)
        ) ENGINE=InnoDB'
    );
    $db->exec(
        "INSERT IGNORE INTO passenger_feature_settings (feature_key, enabled)
         VALUES ('direct_search', 1)"
    );
    return $db;
}

function api_passenger_features_snapshot(PDO $db): array
{
    $row = $db->query(
        "SELECT enabled, updated_at FROM passenger_feature_settings WHERE feature_key = 'direct_search'"
    )->fetch();
    return [
        'direct_search' => $row ? (bool) (int) $row['enabled'] : true,
        'updated_at' => $row['updated_at'] ?? null,
    ];
}

function api_passenger_features(array $actor): never
{
    api_method('GET');
    if (!in_array($actor['role'], ['CLB', 'CEO'], true)) {
        api_error('Passenger features are only available to Commuter and CEO accounts.', 403);
    }
    $db = api_ensure_passenger_feature_settings();
    api_response(['features' => api_passenger_features_snapshot($db)]);
}

function api_passenger_features_admin(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO'], $actor);
    $db = api_ensure_passenger_feature_settings();
    api_response(['features' => api_passenger_features_snapshot($db)]);
}

function api_update_passenger_features(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $input = api_input();
    if (!array_key_exists('direct_search', $input) || !is_bool($input['direct_search'])) {
        api_error('Choose On or Off for Direct Search.', 422);
    }
    $enabled = $input['direct_search'] ? 1 : 0;
    $db = api_ensure_passenger_feature_settings();
    $upsert = $db->prepare(
        "INSERT INTO passenger_feature_settings (feature_key, enabled, updated_by)
         VALUES ('direct_search', ?, ?)
         ON DUPLICATE KEY UPDATE enabled = VALUES(enabled), updated_by = VALUES(updated_by), updated_at = CURRENT_TIMESTAMP"
    );
    $upsert->execute([$enabled, (int) $actor['id']]);
    api_audit($actor, 'passenger.features.updated', 'passenger_feature_setting', null, [
        'direct_search' => (bool) $enabled,
    ]);
    api_response(['features' => api_passenger_features_snapshot($db)]);
}

function api_update_dashboard_marker(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $input = api_input();
    $role = $input['role'] ?? null;
    if (!is_string($role) || !in_array($role, ['CLP', 'CLB'], true)) {
        api_error('Choose Rider or Commuter marker customization.', 422);
    }

    $kind = $input['kind'] ?? 'location';
    if (!is_string($kind) || !in_array($kind, ['location', 'destination'], true)) {
        api_error('Choose a location or destination marker.', 422);
    }

    $column = $kind === 'destination' ? 'destination_marker_path' : 'marker_path';
    $db = database();
    $query = $db->prepare("SELECT {$column} FROM dashboard_customization_settings WHERE role = ?");
    $query->execute([$role]);
    $previous = $query->fetchColumn();

    if (($input['reset'] ?? false) === true) {
        $update = $db->prepare(
            "INSERT INTO dashboard_customization_settings (role, accent_hex, appearance, {$column}, updated_by)
             VALUES (?, 'FF1D63D8', 'auto', NULL, ?)
             ON DUPLICATE KEY UPDATE {$column} = NULL, updated_by = VALUES(updated_by),
                 updated_at = CURRENT_TIMESTAMP"
        );
        $update->execute([$role, (int) $actor['id']]);
        if (is_string($previous) && $previous !== '') {
            api_delete_profile_photo($previous, 'dashboard-markers');
        }
        api_audit($actor, 'dashboard.marker.reset', 'dashboard_customization_setting', null, [
            'role' => $role,
            'kind' => $kind,
        ]);
        $responseKey = $kind === 'destination' ? 'destination_marker_path' : 'marker_path';
        api_response([$responseKey => null]);
    }

    $image = api_decode_profile_photo($input['marker_base64'] ?? null, 'Marker image');
    if ($image === null) {
        api_error('Choose a marker image to upload.', 422);
    }
    $stored = api_store_profile_photo($image['binary'], $image['extension'], 'dashboard-markers', 'Marker image');

    try {
        $update = $db->prepare(
            "INSERT INTO dashboard_customization_settings (role, accent_hex, appearance, {$column}, updated_by)
             VALUES (?, 'FF1D63D8', 'auto', ?, ?)
             ON DUPLICATE KEY UPDATE {$column} = VALUES({$column}), updated_by = VALUES(updated_by),
                 updated_at = CURRENT_TIMESTAMP"
        );
        $update->execute([$role, $stored, (int) $actor['id']]);
        if (is_string($previous) && $previous !== '') {
            api_delete_profile_photo($previous, 'dashboard-markers');
        }
    } catch (Throwable $exception) {
        api_delete_profile_photo($stored, 'dashboard-markers');
        throw $exception;
    }

    api_audit($actor, 'dashboard.marker.uploaded', 'dashboard_customization_setting', null, [
        'role' => $role,
        'kind' => $kind,
        'marker_path' => $stored,
    ]);
    $responseKey = $kind === 'destination' ? 'destination_marker_path' : 'marker_path';
    api_response([$responseKey => $stored]);
}

function api_update_commission_settings(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $input = api_input();
    $submitted = $input['commissions'] ?? null;
    if (!is_array($submitted) || $submitted === []) {
        api_error('Commission settings are required.');
    }

    $amounts = [];
    foreach ($submitted as $commission) {
        if (!is_array($commission)
            || !isset($commission['vehicle_type'])
            || !is_string($commission['vehicle_type'])
            || ($vehicleType = api_vehicle_type_name($commission['vehicle_type'])) === null) {
            api_error('Each commission must use an available vehicle type.');
        }
        if (array_key_exists($vehicleType, $amounts)) {
            api_error('A vehicle type can only have one commission amount.');
        }
        $amounts[$vehicleType] = api_commission_amount(
            ['amount' => $commission['amount'] ?? null],
            'amount'
        );
    }

    $statement = database()->prepare(
        'INSERT INTO ride_commission_settings (vehicle_type, amount, updated_by)
         VALUES (?, ?, ?)
         ON DUPLICATE KEY UPDATE amount = VALUES(amount), updated_by = VALUES(updated_by)'
    );
    foreach ($amounts as $vehicleType => $amount) {
        $statement->execute([$vehicleType, $amount, $actor['id']]);
    }
    api_audit($actor, 'commission.updated', 'ride_commission_setting', null, $amounts);
    api_response(['commission' => api_commission_rows()]);
}

function api_vehicle_type_name(string $vehicleType): ?string
{
    $query = database()->prepare('SELECT name FROM vehicle_types WHERE name = ?');
    $query->execute([$vehicleType]);
    $name = $query->fetchColumn();

    return $name === false ? null : (string) $name;
}

function api_create_vehicle_type(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $input = api_input();
    $name = $input['name'] ?? null;
    if (!is_string($name)) {
        api_error('Vehicle type name is required.');
    }
    $name = trim($name);
    if ($name === ''
        || strlen($name) > 80
        || !preg_match('/^[\p{L}\p{N}][\p{L}\p{N} &()\/-]{0,79}$/uD', $name)) {
        api_error('Vehicle type must be 1–80 characters and use letters, numbers, spaces, or - / & ().');
    }

    $db = database();
    try {
        $db->beginTransaction();
        $insert = $db->prepare(
            'INSERT INTO vehicle_types (name, sort_order, created_by) VALUES (?, 100, ?)'
        );
        $insert->execute([$name, $actor['id']]);
        $commission = $db->prepare(
            'INSERT INTO ride_commission_settings (vehicle_type, amount, currency, updated_by)
             VALUES (?, 0.00, \'PHP\', ?)'
        );
        $commission->execute([$name, $actor['id']]);
        api_audit($actor, 'vehicle_type.created', 'vehicle_type', null, ['name' => $name]);
        $db->commit();
    } catch (PDOException $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        if ($exception->getCode() === '23000') {
            api_error('That vehicle type already exists.', 409);
        }
        throw $exception;
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_response(['name' => $name, 'commission' => '0.00'], 201);
}

function api_update_vehicle_type(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $input = api_input();
    $name = api_required_string($input, 'name', 80);
    $newName = api_required_string($input, 'new_name', 80);
    if (!preg_match('/^[\p{L}\p{N}][\p{L}\p{N} &()\/-]{0,79}$/uD', $newName)) {
        api_error('Vehicle type must use letters, numbers, spaces, or - / & ().');
    }
    if ($name === $newName) {
        api_response(['name' => $name, 'updated' => false]);
    }

    $db = database();
    $db->beginTransaction();
    try {
        $type = $db->prepare('SELECT name FROM vehicle_types WHERE name = ? FOR UPDATE');
        $type->execute([$name]);
        if ($type->fetchColumn() === false) {
            $db->rollBack();
            api_error('Vehicle type not found.', 404);
        }
        $duplicate = $db->prepare('SELECT 1 FROM vehicle_types WHERE name = ?');
        $duplicate->execute([$newName]);
        if ($duplicate->fetchColumn()) {
            $db->rollBack();
            api_error('That vehicle type already exists.', 409);
        }

        $rename = $db->prepare('UPDATE vehicle_types SET name = ? WHERE name = ?');
        $rename->execute([$newName, $name]);
        $commission = $db->prepare(
            'UPDATE ride_commission_settings SET vehicle_type = ?, updated_by = ? WHERE vehicle_type = ?'
        );
        $commission->execute([$newName, (int) $actor['id'], $name]);
        foreach (['vehicles', 'rider_registration_applications'] as $table) {
            $update = $db->prepare("UPDATE {$table} SET vehicle_type = ? WHERE vehicle_type = ?");
            $update->execute([$newName, $name]);
        }

        api_audit($actor, 'vehicle_type.updated', 'vehicle_type', null, [
            'old_name' => $name,
            'new_name' => $newName,
        ]);
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_response(['name' => $newName, 'updated' => true]);
}

function api_delete_vehicle_type(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $name = api_required_string(api_input(), 'name', 80);
    $db = database();
    $db->beginTransaction();
    try {
        $type = $db->prepare('SELECT name FROM vehicle_types WHERE name = ? FOR UPDATE');
        $type->execute([$name]);
        if ($type->fetchColumn() === false) {
            $db->rollBack();
            api_error('Vehicle type not found.', 404);
        }

        $references = $db->prepare(
            'SELECT EXISTS (SELECT 1 FROM vehicles WHERE vehicle_type = ?)
                 OR EXISTS (SELECT 1 FROM rider_registration_applications WHERE vehicle_type = ?)
                 OR EXISTS (SELECT 1 FROM point_transactions WHERE vehicle_type = ?)'
        );
        $references->execute([$name, $name, $name]);
        if ((bool) $references->fetchColumn()) {
            $db->rollBack();
            api_error('This vehicle type is already in use and cannot be removed.', 409);
        }

        $commission = $db->prepare('DELETE FROM ride_commission_settings WHERE vehicle_type = ?');
        $commission->execute([$name]);
        $delete = $db->prepare('DELETE FROM vehicle_types WHERE name = ?');
        $delete->execute([$name]);
        if ($delete->rowCount() !== 1) {
            throw new RuntimeException('The vehicle type could not be removed.');
        }

        api_audit($actor, 'vehicle_type.deleted', 'vehicle_type', null, ['name' => $name]);
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_response(['name' => $name, 'deleted' => true]);
}

/// The price of one ride for a vehicle type, as [amount, currency].
function api_ride_commission(string $vehicleType): array
{
    $query = database()->prepare('SELECT amount, currency FROM ride_commission_settings WHERE vehicle_type = ?');
    $query->execute([$vehicleType]);
    $row = $query->fetch();

    return [api_decimal_string((string) ($row['amount'] ?? '0')), (string) ($row['currency'] ?? 'PHP')];
}

/// The vehicle type that prices a rider's ride: their approved vehicle, otherwise
/// the newest one on file, otherwise Motorcycle so a rider without a recorded
/// vehicle is still charged.
function api_rider_vehicle_type(int $riderUserId): string
{
    $query = database()->prepare(
        "SELECT vehicle_type FROM vehicles
         WHERE rider_user_id = ?
         ORDER BY approval_status = 'Approved' DESC, created_at DESC
         LIMIT 1"
    );
    $query->execute([$riderUserId]);
    $vehicleType = $query->fetchColumn();

    return $vehicleType === false ? 'Motorcycle' : (string) $vehicleType;
}

function api_point_balance(int $userId, string $accountRole): string
{
    $query = database()->prepare(
        'SELECT balance FROM point_balances WHERE user_id = ? AND account_role = ?'
    );
    $query->execute([$userId, $accountRole]);
    $balance = $query->fetchColumn();

    return $balance === false ? '0.00' : api_decimal_string((string) $balance);
}

/// Moves one account's points and appends the ledger row that explains the move.
/// Takes the connection so a charge joins the transaction it belongs to.
function api_move_points(
    PDO $db,
    int $userId,
    string $accountRole,
    string $entryType,
    string $kind,
    string $amount,
    ?int $rideId,
    ?string $vehicleType,
    ?int $createdBy,
    ?string $note,
    ?int $revertsTransactionId = null
): string {
    $db->prepare(
        'INSERT IGNORE INTO point_balances (user_id, account_role, balance) VALUES (?, ?, 0.00)'
    )->execute([$userId, $accountRole]);
    $sign = $entryType === 'Credit' ? '+' : '-';
    $db->prepare(
        "UPDATE point_balances SET balance = balance {$sign} ? WHERE user_id = ? AND account_role = ?"
    )->execute([$amount, $userId, $accountRole]);
    $balance = $db->prepare(
        'SELECT balance FROM point_balances WHERE user_id = ? AND account_role = ?'
    );
    $balance->execute([$userId, $accountRole]);
    $after = (string) $balance->fetchColumn();
    $db->prepare(
        'INSERT INTO point_transactions (user_id, account_role, entry_type, kind, amount, balance_after,
                                         ride_id, reverts_transaction_id, vehicle_type, created_by, note)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)'
    )->execute([
        $userId, $accountRole, $entryType, $kind, $amount, $after,
        $rideId, $revertsTransactionId, $vehicleType, $createdBy, $note,
    ]);

    return api_decimal_string($after);
}

/// Tells the account what just happened to its points. Every admin movement
/// writes one of these, and the app raises a popup for it.
function api_notify_points(
    PDO $db,
    int $userId,
    string $type,
    string $title,
    string $message
): void {
    $db->prepare('INSERT INTO notifications (user_id, type, title, message) VALUES (?, ?, ?, ?)')
        ->execute([$userId, $type, $title, $message]);
}

/// Rebuilds one account's ledger from its rows: oldest first, each balance_after
/// is the running total through that row, and the cached balance is the last of
/// them. An edit or a delete changes every figure below it, so the chain is
/// re-derived instead of patched and cannot drift from the rows it reports.
function api_recompute_point_ledger(PDO $db, int $userId, string $accountRole): string
{
    $db->prepare(
        'INSERT IGNORE INTO point_balances (user_id, account_role, balance) VALUES (?, ?, 0.00)'
    )->execute([$userId, $accountRole]);
    $rows = $db->prepare(
        'SELECT id, entry_type, amount FROM point_transactions
         WHERE user_id = ? AND account_role = ? ORDER BY id'
    );
    $rows->execute([$userId, $accountRole]);
    $update = $db->prepare('UPDATE point_transactions SET balance_after = ? WHERE id = ?');
    $running = '0.00';
    foreach ($rows->fetchAll() as $entry) {
        $running = $entry['entry_type'] === 'Credit'
            ? bcadd($running, (string) $entry['amount'], 2)
            : bcsub($running, (string) $entry['amount'], 2);
        $update->execute([$running, $entry['id']]);
    }
    $db->prepare(
        'UPDATE point_balances SET balance = ? WHERE user_id = ? AND account_role = ?'
    )->execute([$running, $userId, $accountRole]);

    return api_decimal_string($running);
}

/// Charges the commuter and the rider the commission for the ride's vehicle type.
/// Called from api_accept_ride inside its transaction: a ride is paid for the
/// moment it is accepted, so a later cancellation or a completed ride changes
/// nothing and no refund is ever written.
function api_charge_ride_commission(PDO $db, int $rideId, int $commuterUserId, int $riderUserId): array
{
    $vehicleType = api_rider_vehicle_type($riderUserId);
    [$amount] = api_ride_commission($vehicleType);
    $charges = [];
    $users = ['CLB' => $commuterUserId, 'CLP' => $riderUserId];
    foreach ($users as $accountRole => $userId) {
        $charges[$accountRole] = api_move_points(
            $db,
            $userId,
            $accountRole,
            'Debit',
            'Ride commission',
            $amount,
            $rideId,
            $vehicleType,
            null,
            "{$vehicleType} ride commission"
        );
    }

    return [
        'vehicle_type' => $vehicleType,
        'amount' => $amount,
        'balances' => $charges,
        'users' => $users,
    ];
}

function api_points_ledger_rows(int $userId, string $accountRole, int $limit): array
{
    $query = database()->prepare(
        'SELECT t.id, t.entry_type, t.kind, t.amount, t.balance_after, t.ride_id,
                t.reverts_transaction_id, t.vehicle_type, t.note, t.created_at,
                CONCAT(c.first_name, " ", c.last_name) AS created_by,
                EXISTS (SELECT 1 FROM point_transactions r WHERE r.reverts_transaction_id = t.id)
                    AS reverted
         FROM point_transactions t
         LEFT JOIN users c ON c.id = t.created_by
         WHERE t.user_id = ? AND t.account_role = ?
         ORDER BY t.id DESC
         LIMIT ' . max(1, min(100, $limit))
    );
    $query->execute([$userId, $accountRole]);

    return $query->fetchAll();
}

function api_my_points(array $actor): never
{
    api_method('GET');
    $limit = filter_var($_GET['limit'] ?? 20, FILTER_VALIDATE_INT);
    if ($limit === false || $limit < 1 || $limit > 100) {
        api_error('limit must be between 1 and 100.');
    }
    api_response([
        'balance' => api_point_balance((int) $actor['id'], $actor['role']),
        'transactions' => api_points_ledger_rows((int) $actor['id'], $actor['role'], $limit),
    ]);
}

function api_points_overview(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO'], $actor);
    $db = database();
    $accounts = $db->query(
        "SELECT u.id AS user_id, u.email, CONCAT(u.first_name, ' ', u.last_name) AS name,
                'CLB' AS role, COALESCE(b.balance, 0.00) AS balance, b.updated_at AS last_change
         FROM users u JOIN roles r ON r.id = u.role_id
         LEFT JOIN commuter_profiles cp ON cp.user_id = u.id
         LEFT JOIN point_balances b ON b.user_id = u.id AND b.account_role = 'CLB'
         WHERE r.name = 'CLB' OR cp.user_id IS NOT NULL
         UNION ALL
         SELECT u.id AS user_id, u.email, CONCAT(u.first_name, ' ', u.last_name) AS name,
                'CLP' AS role, COALESCE(b.balance, 0.00) AS balance, b.updated_at AS last_change
         FROM users u JOIN roles r ON r.id = u.role_id
         LEFT JOIN rider_profiles rp ON rp.user_id = u.id
         LEFT JOIN point_balances b ON b.user_id = u.id AND b.account_role = 'CLP'
         WHERE r.name = 'CLP' OR rp.approved_at IS NOT NULL
         ORDER BY role DESC, name"
    )->fetchAll();
    $ledger = $db->query(
        "SELECT t.id, t.user_id, CONCAT(u.first_name, ' ', u.last_name) AS name,
                t.account_role AS role,
                t.entry_type, t.kind, t.amount, t.balance_after, t.ride_id,
                t.reverts_transaction_id, t.vehicle_type,
                t.note, t.created_at, CONCAT(c.first_name, ' ', c.last_name) AS created_by,
                EXISTS (SELECT 1 FROM point_transactions rev WHERE rev.reverts_transaction_id = t.id)
                    AS reverted
         FROM point_transactions t
         JOIN users u ON u.id = t.user_id
         LEFT JOIN users c ON c.id = t.created_by
         ORDER BY t.id DESC LIMIT 80"
    )->fetchAll();
    api_response(['accounts' => $accounts, 'transactions' => $ledger]);
}

function api_topup_points(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $input = api_input();
    $userId = api_positive_int($input, 'user_id');
    $accountRole = $input['account_role'] ?? null;
    if ($accountRole === null) {
        $primary = database()->prepare(
            'SELECT r.name FROM users u JOIN roles r ON r.id = u.role_id WHERE u.id = ?'
        );
        $primary->execute([$userId]);
        $accountRole = $primary->fetchColumn();
    }
    if (!is_string($accountRole) || !in_array($accountRole, ['CLB', 'CLP'], true)) {
        api_error('Choose a valid wallet account type.');
    }
    $amount = api_amount($input);
    $note = isset($input['note']) && is_string($input['note']) && trim($input['note']) !== ''
        ? mb_substr(trim($input['note']), 0, 255)
        : 'Points topped up';
    $db = database();
    $account = $db->prepare(
        "SELECT u.id, u.first_name
         FROM users u JOIN roles r ON r.id = u.role_id
         LEFT JOIN commuter_profiles cp ON cp.user_id = u.id
         LEFT JOIN rider_profiles rp ON rp.user_id = u.id
         WHERE u.id = ? AND (
           (? = 'CLB' AND (r.name = 'CLB' OR cp.user_id IS NOT NULL))
           OR (? = 'CLP' AND (r.name = 'CLP' OR rp.approved_at IS NOT NULL))
         )"
    );
    $account->execute([$userId, $accountRole, $accountRole]);
    $target = $account->fetch();
    if (!$target) {
        api_error('Only rider and commuter accounts can hold points.', 404);
    }

    $db->beginTransaction();
    try {
        $balance = api_move_points(
            $db, $userId, $accountRole, 'Credit', 'Top-up', $amount,
            null, null, (int) $actor['id'], $note
        );
        $notice = $db->prepare(
            "INSERT INTO notifications (user_id, type, title, message)
             VALUES (?, 'points.topped_up', 'Points added', ?)"
        );
        $notice->execute([
            $userId,
            "{$amount} points added to your "
                . ($accountRole === 'CLP' ? 'Rider' : 'Commuter')
                . " wallet. Reason: {$note}. New balance: {$balance}.",
        ]);
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_audit($actor, 'points.topped_up', 'user', $userId, [
        'account_role' => $accountRole,
        'amount' => $amount,
        'note' => $note,
    ]);
    api_response(['user_id' => $userId, 'account_role' => $accountRole, 'balance' => $balance]);
}

/// One ledger row plus the account it belongs to, refused when that account is
/// not a Rider or a Commuter — the same rule the top-up applies.
function api_points_entry(int $transactionId): array
{
    $query = database()->prepare(
        "SELECT t.id, t.user_id, t.account_role AS role, t.entry_type, t.kind, t.amount,
                t.note, t.reverts_transaction_id
         FROM point_transactions t
         WHERE t.id = ?"
    );
    $query->execute([$transactionId]);
    $entry = $query->fetch();
    if (!$entry || !in_array($entry['role'], ['CLP', 'CLB'], true)) {
        api_error('Point entry not found.', 404);
    }

    return $entry;
}

function api_points_reason(array $input, string $fallback): string
{
    return isset($input['note']) && is_string($input['note']) && trim($input['note']) !== ''
        ? mb_substr(trim($input['note']), 0, 255)
        : $fallback;
}

/// Undoes an entry by appending the opposite movement. The original row stays
/// where it is: the ledger has to keep telling the story of what was charged,
/// so a reversal is a new fact rather than a rewritten one.
function api_revert_points(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $input = api_input();
    $entry = api_points_entry(api_positive_int($input, 'transaction_id'));
    $entryId = (int) $entry['id'];
    $userId = (int) $entry['user_id'];
    if ($entry['reverts_transaction_id'] !== null) {
        api_error('A reversal is undone by deleting it, not by reverting it.', 409);
    }
    $amount = api_decimal_string((string) $entry['amount']);
    $note = api_points_reason($input, "Reverted entry #{$entryId}");

    $db = database();
    $db->beginTransaction();
    try {
        $taken = $db->prepare('SELECT id FROM point_transactions WHERE reverts_transaction_id = ?');
        $taken->execute([$entryId]);
        if ($taken->fetchColumn()) {
            $db->rollBack();
            api_error('That entry has already been reverted.', 409);
        }
        $opposite = $entry['entry_type'] === 'Credit' ? 'Debit' : 'Credit';
        $balance = api_move_points(
            $db, $userId, $entry['role'], $opposite, 'Reversal', $amount,
            null, null, (int) $actor['id'], $note, $entryId
        );
        $verb = $opposite === 'Credit' ? 'returned' : 'taken back';
        api_notify_points(
            $db, $userId, 'points.reverted', 'Points reversed',
            "An administrator reverted entry #{$entryId}: {$amount} points {$verb}."
            . ' In your ' . ($entry['role'] === 'CLP' ? 'Rider' : 'Commuter')
            . " wallet. Reason: {$note}. New balance: {$balance}."
        );
        $reversalId = (int) $db->lastInsertId();
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_audit($actor, 'points.reverted', 'point_transaction', $entryId, [
        'reversal_id' => $reversalId, 'amount' => $amount, 'note' => $note,
    ]);
    api_response(['transaction_id' => $reversalId, 'reverted_id' => $entryId, 'balance' => $balance]);
}

/// Edits the amount or the reason of an entry. Changing the amount moves the
/// whole tail of the ledger, so the balances are re-derived from the rows.
function api_update_points_entry(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $input = api_input();
    $entry = api_points_entry(api_positive_int($input, 'transaction_id'));
    $entryId = (int) $entry['id'];
    $userId = (int) $entry['user_id'];
    $amount = isset($input['amount']) ? api_amount($input) : api_decimal_string((string) $entry['amount']);
    $note = api_points_reason($input, (string) ($entry['note'] ?? ''));

    $db = database();
    $db->beginTransaction();
    try {
        $db->prepare('UPDATE point_transactions SET amount = ?, note = ? WHERE id = ?')
            ->execute([$amount, $note, $entryId]);
        $balance = api_recompute_point_ledger($db, $userId, $entry['role']);
        api_notify_points(
            $db, $userId, 'points.updated', 'Points entry changed',
            "An administrator changed entry #{$entryId} to {$amount} points."
            . ' in your ' . ($entry['role'] === 'CLP' ? 'Rider' : 'Commuter')
            . " wallet. Reason: {$note}. New balance: {$balance}."
        );
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_audit($actor, 'points.updated', 'point_transaction', $entryId, [
        'amount' => $amount, 'note' => $note,
    ]);
    api_response(['transaction_id' => $entryId, 'balance' => $balance]);
}

/// Removes an entry outright. Any reversal of it goes too, because the two only
/// mean something as a pair, and the remaining rows are re-numbered below it.
function api_delete_points_entry(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $input = api_input();
    $entry = api_points_entry(api_positive_int($input, 'transaction_id'));
    $entryId = (int) $entry['id'];
    $userId = (int) $entry['user_id'];
    $note = api_points_reason($input, "Entry #{$entryId} removed");

    $db = database();
    $db->beginTransaction();
    try {
        $db->prepare('DELETE FROM point_transactions WHERE reverts_transaction_id = ?')->execute([$entryId]);
        $db->prepare('DELETE FROM point_transactions WHERE id = ?')->execute([$entryId]);
        $balance = api_recompute_point_ledger($db, $userId, $entry['role']);
        api_notify_points(
            $db, $userId, 'points.removed', 'Points entry removed',
            "An administrator deleted entry #{$entryId} ({$entry['kind']} of"
            . " {$entry['amount']} points) from your "
            . ($entry['role'] === 'CLP' ? 'Rider' : 'Commuter')
            . " wallet. Reason: {$note}. New balance: {$balance}."
        );
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }

    api_audit($actor, 'points.deleted', 'point_transaction', $entryId, ['note' => $note]);
    api_response(['deleted_id' => $entryId, 'balance' => $balance]);
}

// ---------------------------------------------------------------------------
// USER TOP-UP REQUESTS: proof in, points out, photo deleted, receipt kept.
