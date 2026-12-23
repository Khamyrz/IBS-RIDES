@once
<style>
  .navigation {
    grid-area: nav;
    display: flex;
    flex-direction: column;
    align-items: stretch;
    gap: 4px;
    position: sticky;
    top: 82px;
    align-self: start;
    z-index: 50;
    max-width: 100%;
    max-height: calc(100vh - 100px);
    overflow-y: auto;
    padding: 2px 10px 18px 0;
    border-right: 1px solid var(--line, #dbe3ec);
  }
  .navigation .navigation-link,
  .navigation button {
    display: block;
    padding: 7px 9px 7px 14px;
    border: 1px solid var(--line, #dbe3ec);
    border-radius: 8px;
    background: #fff;
    color: var(--muted, #64748b);
    font-size: 13px;
    font-weight: 700;
    text-align: left;
    text-decoration: none;
  }
  .navigation-link::first-letter {
    font-size: 16px;
    font-weight: 800;
  }
  .navigation .navigation-link:hover,
  .navigation .navigation-link:focus-visible,
  .navigation button:hover,
  .navigation button:focus-visible {
    border-color: var(--hover, var(--primary, #111827));
    background: var(--hover, var(--primary, #111827));
    color: #fff;
  }
  .navigation .navigation-link.active,
  .navigation button.active {
    border-color: var(--hover, var(--primary, #111827));
    background: var(--hover, var(--primary, #111827));
    color: #fff;
  }
  .ceo-nav-placeholder {
    grid-area: nav;
    min-width: 0;
  }
  @media (max-width: 760px) {
    .navigation {
      position: sticky;
      top: 70px;
      flex-direction: row;
      align-items: center;
      max-height: none;
      overflow-x: auto;
      overflow-y: hidden;
      border-right: 0;
      border-bottom: 1px solid var(--line, #dbe3ec);
      padding: 0 0 12px;
      background: var(--canvas, #f8fafc);
    }
    .navigation-link,
    .navigation button {
      flex: 0 0 auto;
      white-space: nowrap;
    }
    .ceo-nav-placeholder {
      display: none;
    }
  }
</style>
@endonce

@php
    $items = $navItems ?? [
        ['key' => 'dashboard', 'label' => 'Dashboard', 'href' => '/admin/CEO/dashboard'],
        ['key' => 'accounts', 'label' => 'Accounts', 'href' => '/admin/CEO/accounts'],
        ['key' => 'reports', 'label' => 'Reports', 'href' => '/admin/CEO/reports'],
        ['key' => 'top-up', 'label' => 'Top-up', 'href' => '/admin/CEO/top-up'],
        ['key' => 'transactions', 'label' => 'Transactions', 'href' => '/admin/CEO/transactions'],
    ];
    $currentPath = '/' . ltrim(request()->path(), '/');
@endphp

<nav class="navigation" aria-label="{{ $navAriaLabel ?? 'CEO pages' }}">
    @foreach ($items as $item)
        @php
            $isButton = ($item['type'] ?? 'link') === 'button' || isset($item['module']);
            $isActive = isset($activeNav)
                ? $activeNav === ($item['key'] ?? '')
                : (!$isButton && isset($item['href']) && strcasecmp($currentPath, $item['href']) === 0);
        @endphp
        @if ($isButton)
            <button
                class="navigation-link{{ $isActive ? ' active' : '' }}"
                type="button"
                @if (isset($item['module'])) data-module="{{ $item['module'] }}" @endif
            >{{ $item['label'] }}</button>
        @else
            <a class="navigation-link{{ $isActive ? ' active' : '' }}" href="{{ $item['href'] }}"@if ($isActive) aria-current="page"@endif>{{ $item['label'] }}</a>
        @endif
    @endforeach
</nav>
