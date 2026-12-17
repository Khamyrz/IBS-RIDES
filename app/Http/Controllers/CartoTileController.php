<?php

namespace App\Http\Controllers;

use Illuminate\Http\Response;
use Illuminate\Support\Facades\Http;

class CartoTileController extends Controller
{
    private const STYLES = [
        'voyager',
        'dark_all',
        'dark_only_labels',
    ];

    public function show(string $style, int $z, int $x, int $y): Response
    {
        if (!in_array($style, self::STYLES, true)) {
            return response('Unknown CARTO style.', 404);
        }

        $url = "https://basemaps.cartocdn.com/rastertiles/{$style}/{$z}/{$x}/{$y}.png";
        $token = trim((string) env('CARTO_ACCESS_TOKEN', ''));
        if ($token !== '') {
            $url .= '?key=' . urlencode($token);
        }

        $tile = Http::timeout(15)->withHeaders([
            'Accept' => 'image/png,image/*,*/*',
            'User-Agent' => 'IBS-RIDES/1.0',
        ])->get($url);

        if (!$tile->successful()) {
            return response('CARTO tile unavailable.', 502)
                ->header('Cache-Control', 'no-store');
        }

        $contentType = $tile->header('Content-Type') ?: 'image/png';

        return response($tile->body(), 200)
            ->header('Content-Type', $contentType)
            ->header('Cache-Control', 'public, max-age=86400, s-maxage=604800')
            ->header('X-Carto-Proxy', '1');
    }
}
