<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\DB;

class CeoAccountPasswordController extends Controller
{
    public function reset(Request $request): JsonResponse
    {
        $actor = $request->attributes->get('topup.actor');
        if ($actor === null || $actor->role !== 'CEO') {
            return response()->json(['message' => 'You are not authorized to perform this action.'], 403);
        }

        $accountId = filter_var($request->input('user_id'), FILTER_VALIDATE_INT);
        $password = $request->input('password');
        if ($accountId === false || $accountId < 1) {
            return response()->json(['message' => 'A valid account ID is required.'], 422);
        }
        if (! is_string($password) || Str::length($password) < 12 || Str::length($password) > 200) {
            return response()->json([
                'message' => 'Password must contain between 12 and 200 characters.',
            ], 422);
        }
        if ((int) $actor->id === $accountId) {
            return response()->json([
                'message' => 'You cannot reset your own password from this screen.',
            ], 403);
        }

        DB::transaction(function () use ($actor, $accountId, $password): void {
            $target = DB::table('users')
                ->join('roles', 'roles.id', '=', 'users.role_id')
                ->where('users.id', $accountId)
                ->lockForUpdate()
                ->select('users.id', 'roles.name as role')
                ->first();

            if ($target === null) {
                abort(404, 'The account could not be found.');
            }
            if ($target->role === 'CEO') {
                abort(403, 'CEO account credentials cannot be reset from this screen.');
            }

            DB::table('users')->where('id', $accountId)->update([
                'password_hash' => password_hash($password, PASSWORD_DEFAULT),
            ]);
            $revokedSessions = DB::table('auth_sessions')
                ->where('user_id', $accountId)
                ->whereNull('revoked_at')
                ->update(['revoked_at' => now('UTC')->toDateTimeString()]);

            DB::table('admin_audit_logs')->insert([
                'actor_user_id' => $actor->id,
                'action' => 'account.password_reset',
                'entity_type' => 'user',
                'entity_id' => $accountId,
                'details' => json_encode(
                    ['sessions_revoked' => $revokedSessions],
                    JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR,
                ),
                'created_at' => now('UTC')->toDateTimeString(),
            ]);
        });

        return response()->json([
            'message' => 'Password updated and active sessions revoked.',
        ]);
    }
}
