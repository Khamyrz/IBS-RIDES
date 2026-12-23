@once
@php
    $drawerAssetPrefix = $assetPrefix ?? '/admin/';
@endphp
<link rel="stylesheet" href="{{ $drawerAssetPrefix }}ceo-profile.css">
<script src="{{ $drawerAssetPrefix }}ceo-profile.js" nonce="{{ request()->attributes->get('cspNonce') }}" defer></script>
@endonce
