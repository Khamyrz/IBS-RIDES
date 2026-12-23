<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class CeoProfileController extends Controller
{
    private function requireCeoActor(Request $request): object
    {
        $actor = $request->attributes->get('topup.actor');
        if ($actor === null || ! in_array($actor->role, ['CEO', 'NAV'], true)) {
            return response()->json(['message' => 'You are not authorized to perform this action.'], 403);
        }

        return $actor;
    }

    private function verifyPin(Request $request, int $actorId, string $pinType, string $pin): ?JsonResponse
    {
        $label = $pinType === 'debit' ? 'Debit PIN' : 'Login PIN';
        if (! preg_match('/^\d{6}$/', $pin)) {
            return response()->json(['message' => "Enter your 6-digit {$label}."], 422);
        }

        $identityHash = hash('sha256', "ceo-{$pinType}-pin:{$actorId}");
        $ipHash = hash('sha256', $request->ip() ?? 'unknown');
        $recentFailures = DB::table('auth_login_attempts')
            ->where('identity_hash', $identityHash)
            ->where('ip_hash', $ipHash)
            ->where('succeeded', 0)
            ->whereRaw('attempted_at > UTC_TIMESTAMP() - INTERVAL 15 MINUTE')
            ->count();

        if ($recentFailures >= 5) {
            return response()->json(['message' => "Too many {$label} attempts. Try again in 15 minutes."], 429);
        }

        $column = $pinType === 'debit' ? 'debit_pin_hash' : 'login_pin_hash';
        $userRow = DB::table('users')
            ->where('id', $actorId)
            ->select('id', $column)
            ->first();

        $hash = $userRow?->{$column};
        $valid = is_string($hash) && password_verify($pin, $hash);

        DB::table('auth_login_attempts')->insert([
            'identity_hash' => $identityHash,
            'ip_hash' => $ipHash,
            'succeeded' => $valid ? 1 : 0,
        ]);

        if (! $valid) {
            return response()->json(['message' => "{$label} is incorrect or has not been issued."], 403);
        }

        return null;
    }

    private function formatUser(int $userId): array
    {
        $u = DB::table('users')
            ->join('roles', 'roles.id', '=', 'users.role_id')
            ->where('users.id', $userId)
            ->select(
                'users.id',
                'users.username',
                'users.email',
                'users.first_name',
                'users.middle_name',
                'users.last_name',
                'users.phone',
                'users.address',
                'users.birthdate',
                'users.photo_path',
                'roles.name as role'
            )
            ->first();

        return [
            'id' => (int) $u->id,
            'account_id' => str_pad((string) (int) $u->id, 4, '0', STR_PAD_LEFT),
            'username' => $u->username,
            'email' => $u->email,
            'role' => $u->role,
            'first_name' => $u->first_name,
            'middle_name' => $u->middle_name,
            'last_name' => $u->last_name,
            'phone' => $u->phone,
            'address' => $u->address,
            'birthdate' => $u->birthdate,
            'photo_path' => is_string($u->photo_path) && $u->photo_path !== '' ? $u->photo_path : null,
        ];
    }

    public function verifyCurrentPin(Request $request): JsonResponse
    {
        $actor = $this->requireCeoActor($request);
        if ($actor instanceof JsonResponse) {
            return $actor;
        }

        $pinType = (string) $request->input('pin_type', '');
        if (! in_array($pinType, ['login', 'debit'], true)) {
            return response()->json(['message' => 'Invalid PIN type.'], 422);
        }

        $pinError = $this->verifyPin($request, (int) $actor->id, $pinType, trim((string) $request->input('pin', '')));
        if ($pinError !== null) {
            return $pinError;
        }

        return response()->json(['verified' => true]);
    }

    public function update(Request $request): JsonResponse
    {
        $actor = $this->requireCeoActor($request);
        if ($actor instanceof JsonResponse) {
            return $actor;
        }

        $firstName = trim((string) $request->input('first_name', ''));
        $middleNameRaw = trim((string) $request->input('middle_name', ''));
        $middleName = $middleNameRaw !== '' ? $middleNameRaw : null;
        $lastName = trim((string) $request->input('last_name', ''));
        $email = trim((string) $request->input('email', ''));
        $phoneRaw = trim((string) $request->input('phone', ''));
        $phone = $phoneRaw !== '' ? $phoneRaw : null;
        $addressRaw = trim((string) $request->input('address', ''));
        $address = $addressRaw !== '' ? $addressRaw : null;
        $birthdateRaw = trim((string) $request->input('birthdate', ''));
        $birthdate = $birthdateRaw !== '' ? $birthdateRaw : null;

        if ($firstName === '' || Str::length($firstName) > 80) {
            return response()->json(['message' => 'First name must be between 1 and 80 characters.'], 422);
        }
        if ($middleName !== null && Str::length($middleName) > 80) {
            return response()->json(['message' => 'Middle name must be 80 characters or fewer.'], 422);
        }
        if ($lastName === '' || Str::length($lastName) > 80) {
            return response()->json(['message' => 'Last name must be between 1 and 80 characters.'], 422);
        }
        if ($email === '' || Str::length($email) > 190 || filter_var($email, FILTER_VALIDATE_EMAIL) === false) {
            return response()->json(['message' => 'A valid email address is required.'], 422);
        }
        if ($phone !== null && Str::length($phone) > 30) {
            return response()->json(['message' => 'Phone number must be 30 characters or fewer.'], 422);
        }
        if ($address !== null && Str::length($address) > 255) {
            return response()->json(['message' => 'Address must be 255 characters or fewer.'], 422);
        }
        if ($birthdate !== null && ! preg_match('/^\d{4}-\d{2}-\d{2}$/', $birthdate)) {
            return response()->json(['message' => 'Birthdate must be in YYYY-MM-DD format.'], 422);
        }

        $pinError = $this->verifyPin($request, (int) $actor->id, 'login', trim((string) $request->input('login_pin', '')));
        if ($pinError !== null) {
            return $pinError;
        }

        $emailInUse = DB::table('users')
            ->where('email', $email)
            ->where('id', '!=', (int) $actor->id)
            ->exists();
        if ($emailInUse) {
            return response()->json(['message' => 'That email address is already in use by another account.'], 422);
        }

        DB::transaction(function () use ($actor, $firstName, $middleName, $lastName, $email, $phone, $address, $birthdate): void {
            DB::table('users')
                ->where('id', (int) $actor->id)
                ->update([
                    'first_name' => $firstName,
                    'middle_name' => $middleName,
                    'last_name' => $lastName,
                    'email' => $email,
                    'phone' => $phone,
                    'address' => $address,
                    'birthdate' => $birthdate,
                ]);

            DB::table('admin_audit_logs')->insert([
                'actor_user_id' => (int) $actor->id,
                'action' => 'ceo.profile_updated',
                'entity_type' => 'user',
                'entity_id' => (int) $actor->id,
                'details' => json_encode([
                    'first_name' => $firstName,
                    'last_name' => $lastName,
                    'email' => $email,
                ], JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR),
                'created_at' => now('UTC')->toDateTimeString(),
            ]);
        });

        return response()->json([
            'message' => 'Profile details updated.',
            'user' => $this->formatUser((int) $actor->id),
        ]);
    }

    public function updateUsername(Request $request): JsonResponse
    {
        $actor = $this->requireCeoActor($request);
        if ($actor instanceof JsonResponse) {
            return $actor;
        }

        $username = strtolower(trim((string) $request->input('username', '')));
        if (! preg_match('/^[a-z][a-z0-9._-]{2,31}$/', $username)) {
            return response()->json([
                'message' => 'Username must be 3 to 32 characters and start with a letter. Use only letters, numbers, ., _, or -.',
            ], 422);
        }

        $pinError = $this->verifyPin($request, (int) $actor->id, 'login', trim((string) $request->input('login_pin', '')));
        if ($pinError !== null) {
            return $pinError;
        }

        $inUse = DB::table('users')
            ->where('username', $username)
            ->where('id', '!=', (int) $actor->id)
            ->exists();
        if ($inUse) {
            return response()->json(['message' => 'That username is already taken.'], 409);
        }

        DB::transaction(function () use ($actor, $username): void {
            DB::table('users')
                ->where('id', (int) $actor->id)
                ->update(['username' => $username]);

            DB::table('admin_audit_logs')->insert([
                'actor_user_id' => (int) $actor->id,
                'action' => 'ceo.username_updated',
                'entity_type' => 'user',
                'entity_id' => (int) $actor->id,
                'details' => json_encode(['username' => $username], JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR),
                'created_at' => now('UTC')->toDateTimeString(),
            ]);
        });

        return response()->json([
            'message' => 'Username updated.',
            'user' => $this->formatUser((int) $actor->id),
        ]);
    }

    public function updateLoginPin(Request $request): JsonResponse
    {
        $actor = $this->requireCeoActor($request);
        if ($actor instanceof JsonResponse) {
            return $actor;
        }

        $currentPin = trim((string) $request->input('current_login_pin', ''));
        $newPin = trim((string) $request->input('new_login_pin', ''));
        $confirmPin = trim((string) $request->input('confirm_login_pin', ''));
        if (! preg_match('/^\d{6}$/', $newPin)) {
            return response()->json(['message' => 'New Login PIN must be exactly 6 digits.'], 422);
        }
        if ($newPin !== $confirmPin) {
            return response()->json(['message' => 'New Login PIN and confirmation do not match.'], 422);
        }

        $debitPinError = $this->verifyPin($request, (int) $actor->id, 'debit', trim((string) $request->input('debit_pin', '')));
        if ($debitPinError !== null) {
            return $debitPinError;
        }
        $currentPinError = $this->verifyPin($request, (int) $actor->id, 'login', $currentPin);
        if ($currentPinError !== null) {
            return $currentPinError;
        }

        DB::transaction(function () use ($actor, $newPin): void {
            DB::table('users')
                ->where('id', (int) $actor->id)
                ->update([
                    'login_pin_hash' => password_hash($newPin, PASSWORD_DEFAULT),
                    'login_pin' => $newPin,
                ]);

            DB::table('admin_audit_logs')->insert([
                'actor_user_id' => (int) $actor->id,
                'action' => 'ceo.login_pin_updated',
                'entity_type' => 'user',
                'entity_id' => (int) $actor->id,
                'details' => json_encode(['pin_type' => 'login'], JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR),
                'created_at' => now('UTC')->toDateTimeString(),
            ]);
        });

        return response()->json(['message' => 'Login PIN updated.']);
    }

    public function updateDebitPin(Request $request): JsonResponse
    {
        $actor = $this->requireCeoActor($request);
        if ($actor instanceof JsonResponse) {
            return $actor;
        }

        $currentPin = trim((string) $request->input('current_debit_pin', ''));
        $newPin = trim((string) $request->input('new_debit_pin', ''));
        $confirmPin = trim((string) $request->input('confirm_debit_pin', ''));
        if (! preg_match('/^\d{6}$/', $newPin)) {
            return response()->json(['message' => 'New Debit PIN must be exactly 6 digits.'], 422);
        }
        if ($newPin !== $confirmPin) {
            return response()->json(['message' => 'New Debit PIN and confirmation do not match.'], 422);
        }

        $loginPinError = $this->verifyPin($request, (int) $actor->id, 'login', trim((string) $request->input('login_pin', '')));
        if ($loginPinError !== null) {
            return $loginPinError;
        }
        $currentPinError = $this->verifyPin($request, (int) $actor->id, 'debit', $currentPin);
        if ($currentPinError !== null) {
            return $currentPinError;
        }

        DB::transaction(function () use ($actor, $newPin): void {
            DB::table('users')
                ->where('id', (int) $actor->id)
                ->update([
                    'debit_pin_hash' => password_hash($newPin, PASSWORD_DEFAULT),
                    'debit_pin' => $newPin,
                ]);

            DB::table('admin_audit_logs')->insert([
                'actor_user_id' => (int) $actor->id,
                'action' => 'ceo.debit_pin_updated',
                'entity_type' => 'user',
                'entity_id' => (int) $actor->id,
                'details' => json_encode(['pin_type' => 'debit'], JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR),
                'created_at' => now('UTC')->toDateTimeString(),
            ]);
        });

        return response()->json(['message' => 'Debit PIN updated.']);
    }

    public function updatePhoto(Request $request): JsonResponse
    {
        $actor = $this->requireCeoActor($request);
        if ($actor instanceof JsonResponse) {
            return $actor;
        }

        $file = $request->file('photo');
        if ($file === null || ! $file->isValid()) {
            return response()->json(['message' => 'Please choose a valid JPEG or PNG image.'], 422);
        }

        $originalName = strtolower((string) $file->getClientOriginalName());
        if (str_contains($originalName, '.php') || ! preg_match('/\.(jpe?g|png)$/', $originalName)) {
            return response()->json(['message' => 'Only JPG, JPEG, and PNG images are allowed.'], 422);
        }

        if ($file->getSize() > 5 * 1024 * 1024) {
            return response()->json(['message' => 'Photo must be 5 MB or smaller.'], 422);
        }

        $realPath = $file->getRealPath();
        $binary = $realPath !== false ? @file_get_contents($realPath) : false;
        if (! is_string($binary) || $binary === '') {
            return response()->json(['message' => 'Could not read the uploaded image.'], 422);
        }

        $finfo = finfo_open(FILEINFO_MIME_TYPE);
        $mime = $finfo ? finfo_buffer($finfo, $binary) : false;
        if ($finfo) {
            finfo_close($finfo);
        }
        $imgInfo = @getimagesizefromstring($binary);
        $imgType = is_array($imgInfo) ? ($imgInfo[2] ?? null) : null;

        $ext = match (true) {
            $mime === 'image/jpeg' && $imgType === IMAGETYPE_JPEG => 'jpg',
            $mime === 'image/png' && $imgType === IMAGETYPE_PNG => 'png',
            default => null,
        };
        if ($ext === null) {
            return response()->json(['message' => 'Only genuine JPG, JPEG, or PNG images are allowed.'], 422);
        }

        $dir = public_path('api/uploads/profiles');
        if (! is_dir($dir) && ! mkdir($dir, 0755, true) && ! is_dir($dir)) {
            return response()->json(['message' => 'Profile photo storage is unavailable.'], 500);
        }

        $filename = bin2hex(random_bytes(16)).'.'.$ext;
        if (file_put_contents($dir.'/'.$filename, $binary, LOCK_EX) === false) {
            return response()->json(['message' => 'Could not save the profile photo.'], 500);
        }
        $newPhotoPath = 'uploads/profiles/'.$filename;

        $previous = DB::table('users')->where('id', (int) $actor->id)->value('photo_path');

        DB::transaction(function () use ($actor, $newPhotoPath): void {
            DB::table('users')
                ->where('id', (int) $actor->id)
                ->update(['photo_path' => $newPhotoPath]);

            DB::table('admin_audit_logs')->insert([
                'actor_user_id' => (int) $actor->id,
                'action' => 'ceo.photo_updated',
                'entity_type' => 'user',
                'entity_id' => (int) $actor->id,
                'details' => json_encode(['photo_path' => $newPhotoPath], JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR),
                'created_at' => now('UTC')->toDateTimeString(),
            ]);
        });

        if (is_string($previous) && str_starts_with($previous, 'uploads/profiles/')) {
            $oldFile = realpath($dir.'/'.basename($previous));
            $realDir = realpath($dir);
            if ($oldFile !== false && $realDir !== false && str_starts_with($oldFile, $realDir.DIRECTORY_SEPARATOR)) {
                @unlink($oldFile);
            }
        }

        return response()->json([
            'message' => 'Profile photo updated.',
            'user' => $this->formatUser((int) $actor->id),
        ]);
    }
}
