<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Symfony\Component\HttpFoundation\Response;

class TopupApiMiddleware
{
    public function handle(Request $request, Closure $next): Response
    {
        if (env('IBS_ENV') === 'production' && ! $request->isSecure()) {
            return response()->json(['error' => 'HTTPS is required in production.'], 400);
        }

        $origin = $request->headers->get('Origin');
        if ($origin !== null && ! $this->originAllowed($request, $origin)) {
            return response()->json(['error' => 'This web origin is not allowed to use the API.'], 403);
        }

        if ($request->isMethod('OPTIONS')) {
            return $this->cors(response()->json([], 204), $origin);
        }

        $authorization = (string) $request->header('Authorization', '');
        if (! preg_match('/^Bearer\s+([A-Za-z0-9._~-]{32,512})$/i', $authorization, $matches)) {
            return $this->cors(response()->json(['error' => 'Authentication required.'], 401), $origin);
        }

        $user = DB::table('auth_sessions as s')
            ->join('users as u', 'u.id', '=', 's.user_id')
            ->join('roles as r', 'r.id', '=', 'u.role_id')
            ->leftJoin('rider_profiles as rp', 'rp.user_id', '=', 'u.id')
            ->leftJoin('commuter_profiles as cp', 'cp.user_id', '=', 'u.id')
            ->where('s.token_hash', hash('sha256', $matches[1]))
            ->whereNull('s.revoked_at')
            ->where('s.expires_at', '>', now('UTC'))
            ->where('u.status', 'Active')
            ->select([
                'u.id',
                'u.role_id',
                'r.name as primary_role',
                's.active_role',
                'rp.approved_at as rider_approved_at',
                'cp.user_id as commuter_profile_id',
                'u.email',
                'u.first_name',
                'u.last_name',
                'u.status',
            ])
            ->first();

        if ($user === null) {
            return $this->cors(
                response()->json(['error' => 'Invalid, expired, or inactive session.'], 401),
                $origin,
            );
        }

        $role = $user->active_role ?: $user->primary_role;
        $canUseCommuterRole = $user->primary_role === 'CLB'
            || $user->commuter_profile_id !== null;
        $canUseRiderRole = $user->primary_role === 'CLP'
            || $user->rider_approved_at !== null;
        if (($role === 'CLB' && ! $canUseCommuterRole)
            || ($role === 'CLP' && ! $canUseRiderRole)
            || (! in_array($role, ['CLB', 'CLP'], true) && $role !== $user->primary_role)) {
            $role = $user->primary_role;
        }
        $user->role = $role;

        $request->attributes->set('topup.actor', $user);

        return $this->cors($next($request), $origin);
    }

    private function originAllowed(Request $request, string $origin): bool
    {
        $originParts = parse_url($origin);
        $requestParts = parse_url($request->getSchemeAndHttpHost());
        if (! is_array($originParts) || ! is_array($requestParts)) {
            return false;
        }

        $isSameOrigin = isset($originParts['scheme'], $originParts['host'], $requestParts['host'])
            && strtolower($originParts['scheme']) === strtolower($request->getScheme())
            && strtolower($originParts['host']) === strtolower($requestParts['host'])
            && ($originParts['port'] ?? null) === ($requestParts['port'] ?? null)
            && in_array($originParts['path'] ?? '', ['', '/'], true)
            && ! array_key_exists('user', $originParts)
            && ! array_key_exists('pass', $originParts)
            && ! array_key_exists('query', $originParts)
            && ! array_key_exists('fragment', $originParts);

        $isLocalDevelopment = env('IBS_ENV') !== 'production'
            && strtolower($request->getScheme()) === 'http'
            && in_array(strtolower($originParts['host'] ?? ''), ['localhost', '127.0.0.1'], true)
            && in_array(strtolower($requestParts['host'] ?? ''), ['localhost', '127.0.0.1'], true)
            && in_array($originParts['path'] ?? '', ['', '/'], true)
            && ! array_key_exists('user', $originParts)
            && ! array_key_exists('pass', $originParts)
            && ! array_key_exists('query', $originParts)
            && ! array_key_exists('fragment', $originParts);

        $allowedOrigins = array_filter(array_map(
            'trim',
            explode(',', (string) env('IBS_ALLOWED_ORIGINS', '')),
        ));

        return $isSameOrigin || $isLocalDevelopment || in_array($origin, $allowedOrigins, true);
    }

    private function cors(Response $response, ?string $origin): Response
    {
        $response->headers->set('Cache-Control', 'no-store');
        if ($origin !== null) {
            $response->headers->set('Access-Control-Allow-Origin', $origin);
            $response->headers->set('Vary', 'Origin');
            $response->headers->set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
            $response->headers->set('Access-Control-Allow-Headers', 'Authorization, Content-Type, Accept');
            $response->headers->set('Access-Control-Max-Age', '600');
        }

        return $response;
    }
}
