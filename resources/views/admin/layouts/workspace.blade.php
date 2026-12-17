<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{{ $pageTitle }}</title>
  <link rel="stylesheet" href="{{ $assetPrefix }}admin.css?v=20261109-14">
  <link rel="stylesheet" href="{{ $assetPrefix }}vendor/sweetalert2.min.css">
  <script src="{{ $assetPrefix }}vendor/sweetalert2.all.min.js" defer></script>
  <script src="{{ $assetPrefix }}admin.js?v=20261126-3" defer></script>
</head>
<body>
  <main class="shell">
    <header class="topbar">
      <a class="brand" href="dashboard" aria-label="IBS-RIDES dashboard">
        <span class="brand-mark">IR</span>
        <span>IBS-RIDES <small>Administration</small></span>
      </a>
      <div id="accountArea" class="account-area" hidden>
        <span id="currentUser"></span>
        <button id="signOut" class="button button-quiet" type="button">Sign out</button>
      </div>
    </header>

    <section id="workspace" hidden>
      <div class="welcome-row">
        <div>
          <p class="eyebrow">@yield('eyebrow', 'Secure workspace')</p>
          <h1 id="pageTitle">@yield('heading', 'Dashboard')</h1>
        </div>
        <span id="roleBadge" class="badge"></span>
      </div>
      <nav id="navigation" class="navigation" aria-label="Dashboard modules"></nav>
      <section id="moduleContent" class="module-content">
        @yield('content')
      </section>
    </section>
  </main>
</body>
</html>
