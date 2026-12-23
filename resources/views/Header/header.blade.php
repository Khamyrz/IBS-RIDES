@once
<style>
  .topbar {
    position: sticky;
    top: 0;
    z-index: 60;
    min-height: 76px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    border-bottom: 1px solid var(--line, #dbe3ec);
    background: var(--canvas, #f8fafc);
  }
  .brand {
    display: flex;
    align-items: center;
    gap: 12px;
    color: var(--ink, #334155);
    text-decoration: none;
    font-weight: 800;
    letter-spacing: .04em;
  }
  .brand small {
    display: block;
    color: var(--muted, #64748b);
    font-size: 11px;
    font-weight: 500;
    letter-spacing: .02em;
  }
  .brand-mark {
    width: 40px;
    height: 40px;
    display: grid;
    place-items: center;
    border-radius: 12px;
    background: var(--primary, #1d4ed8);
    color: #fff;
    font-size: 13px;
    flex-shrink: 0;
  }
  .account-area {
    display: flex;
    align-items: center;
    gap: 14px;
    color: var(--muted, #64748b);
    font-size: 14px;
  }
  .account-area .button:hover,
  .ceo-nav-layout-switch button:hover,
  .ceo-nav-layout-switch button:focus-visible {
    border-color: var(--hover, var(--primary, #111827));
    background: var(--hover, var(--primary, #111827));
    color: #fff;
  }
  .badge {
    border-radius: 99px;
    padding: 8px 13px;
    background: var(--soft, #dbeafe);
    color: var(--primary, #1d4ed8);
    font-size: 12px;
    font-weight: 800;
    line-height: 1;
  }
  .ceo-nav-layout-switch {
    display: inline-flex;
    align-items: center;
    gap: 4px;
  }
  .ceo-nav-layout-switch button {
    display: grid;
    place-items: center;
    min-width: 30px;
    height: 30px;
    padding: 0 6px;
    border: 1px solid var(--line, #dbe3ec);
    border-radius: 8px;
    background: var(--surface, #fff);
    color: var(--muted, #64748b);
    font-size: 13px;
    font-weight: 800;
    line-height: 1;
    cursor: pointer;
  }
  .ceo-nav-layout-switch button[aria-pressed="true"] {
    border-color: var(--primary, #1d4ed8);
    background: var(--soft, #dbeafe);
    color: var(--primary, #1d4ed8);
  }
  .ceo-nav-layout-switch button:focus-visible {
    outline: 3px solid rgb(29 78 216 / 28%);
    outline-offset: 2px;
  }

  /* Header navigation mode (toggled via layout switch) */
  .topbar.has-ceo-header-navigation {
    flex-wrap: nowrap;
    align-items: center;
    gap: 20px;
    min-height: 76px;
    padding: 0;
    background: #fff;
    border-bottom-color: var(--line, #dbe3ec);
    color: var(--ink, #334155);
  }
  .topbar.has-ceo-header-navigation .brand {
    flex: 0 0 auto;
    min-width: max-content;
    gap: 12px;
    color: var(--ink, #334155);
    letter-spacing: .04em;
  }
  .topbar.has-ceo-header-navigation .brand small {
    color: var(--muted, #64748b);
  }
  .topbar.has-ceo-header-navigation .brand > span:not(.brand-mark) {
    flex: 0 0 auto;
    white-space: nowrap;
  }
  .topbar .navigation.ceo-header-navigation {
    order: 1;
    align-self: center;
    align-items: center;
    flex: 1 1 0%;
    width: auto;
    min-width: 0;
    display: flex;
    flex-direction: row;
    justify-content: flex-start;
    gap: 12px;
    position: static;
    top: auto;
    max-width: none;
    max-height: none;
    overflow-x: auto;
    overflow-y: hidden;
    padding: 0;
    border: 0;
    background: transparent;
  }
  .topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link,
  .topbar.has-ceo-header-navigation .ceo-header-navigation button {
    flex: 0 0 auto;
    padding: 5px 7px;
    border: 0;
    border-radius: 4px;
    background: transparent;
    color: var(--ink, #334155);
    font-size: 11px;
    font-weight: 700;
    white-space: nowrap;
  }
  .topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:hover,
  .topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:focus-visible,
  .topbar.has-ceo-header-navigation .ceo-header-navigation button:hover,
  .topbar.has-ceo-header-navigation .ceo-header-navigation button:focus-visible {
    background: var(--canvas, #f8fafc);
    color: var(--primary, #1d4ed8);
  }
  .topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link.active,
  .topbar.has-ceo-header-navigation .ceo-header-navigation button.active {
    border-radius: 0;
    background: transparent;
    color: var(--primary, #1d4ed8);
    box-shadow: inset 0 -2px var(--primary, #1d4ed8);
  }
  .topbar.has-ceo-header-navigation .account-area {
    order: 2;
    flex: 0 0 auto;
    margin-left: auto;
    gap: 14px;
    color: var(--muted, #64748b);
    font-size: 14px;
    white-space: nowrap;
  }
  .topbar.has-ceo-header-navigation .ceo-nav-layout-switch {
    gap: 2px;
    padding: 3px;
    border: 1px solid var(--line, #dbe3ec);
    border-radius: 9px;
    background: var(--canvas, #f8fafc);
  }
  .topbar.has-ceo-header-navigation .ceo-nav-layout-switch button {
    width: 30px;
    min-width: 30px;
    height: 28px;
    padding: 0;
    border: 0;
    border-radius: 6px;
    background: transparent;
    color: var(--muted, #64748b);
    transition: background .15s ease, color .15s ease;
  }
  .topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:hover {
    background: #e8efff;
    color: var(--primary, #1d4ed8);
  }
  .topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"] {
    border: 1px solid var(--primary, #1d4ed8);
    background: transparent;
    color: var(--primary, #1d4ed8);
    box-shadow: none;
  }
  .topbar.has-ceo-header-navigation .button-quiet {
    min-height: 40px;
    padding: 9px 14px;
    border-color: var(--line, #dbe3ec);
    border-radius: 9px;
    background: #fff;
    color: var(--ink, #334155);
    font-size: 14px;
    font-weight: 700;
    white-space: nowrap;
  }
  .topbar.has-ceo-header-navigation .button-quiet:hover {
    border-color: var(--primary, #1d4ed8);
    background: var(--soft, #dbeafe);
    color: var(--primary, #1d4ed8);
  }

  @media (min-width: 761px) {
    .topbar.has-ceo-header-navigation {
      display: grid;
      grid-template-columns: max-content minmax(0, 1fr) max-content;
      grid-template-areas: "brand navigation account";
      align-items: center;
      gap: 0 20px;
    }
    .topbar.has-ceo-header-navigation .brand { grid-area: brand; }
    .topbar .navigation.ceo-header-navigation {
      grid-area: navigation;
      order: 0;
      justify-self: stretch;
      flex: none;
      width: 100%;
      min-width: 0;
    }
    .topbar.has-ceo-header-navigation .account-area {
      grid-area: account;
      order: 0;
      justify-self: end;
      flex: 0 0 max-content;
      width: max-content;
      margin-left: 0;
    }
  }

  body.ceo-nav-in-header #workspace {
    grid-template-columns: 178px minmax(0, 1fr);
    grid-template-areas: "header main" "nav main";
    grid-template-rows: auto 1fr;
    column-gap: 22px;
  }
  .ceo-nav-placeholder {
    grid-area: nav;
    min-width: 0;
  }

  @media (max-width: 760px) {
    body.ceo-nav-in-header #workspace {
      grid-template-columns: 1fr;
      grid-template-areas: "header" "main";
      column-gap: 0;
    }
    body.ceo-nav-in-header .ceo-nav-placeholder {
      display: none;
    }
    .topbar {
      flex-wrap: wrap;
      gap: 8px 0;
      padding: 8px 0;
    }
    .topbar .brand { flex: 0 0 100%; }
    .topbar .account-area {
      width: 100%;
      justify-content: flex-end;
      gap: 6px;
      flex-wrap: wrap;
    }
    .topbar.has-ceo-header-navigation {
      flex-wrap: wrap;
      gap: 8px 0;
      min-height: 0;
      padding: 8px 0 0;
    }
    .topbar.has-ceo-header-navigation .brand {
      order: 0;
      flex: 0 0 100%;
      min-width: 0;
      padding: 0 12px;
    }
    .topbar.has-ceo-header-navigation .account-area {
      order: 2;
      width: 100%;
      flex: 0 0 100%;
      min-width: 0;
      justify-content: flex-end;
      flex-wrap: wrap;
      gap: 7px;
      padding: 0 12px;
    }
    .topbar .navigation.ceo-header-navigation {
      order: 3;
      width: 100%;
      flex: 0 0 100%;
      gap: 8px;
      padding: 0 12px 8px;
      border-bottom: 1px solid var(--line, #dbe3ec);
    }
    .ceo-nav-layout-switch { gap: 2px; }
    .ceo-nav-layout-switch button { min-width: 26px; height: 28px; padding: 0 5px; }
  }
</style>
@endonce

<header class="topbar">
    <a class="brand" href="{{ $brandHref ?? '/admin/' }}">
        <span class="brand-mark">{{ $brandMark ?? 'IBS' }}</span>
        <span>{{ $brandName ?? 'IBS-RIDES' }}<small>{{ $brandSubtitle ?? 'Administration portal' }}</small></span>
    </a>
    <div class="account-area">
        <span id="{{ $userElementId ?? 'ceo-user' }}">{{ $userLoadingText ?? 'Loading account…' }}</span>
        <span class="badge">{{ $roleBadge ?? 'CEO' }}</span>
        @if ($showLayoutSwitch ?? true)
            <div class="ceo-nav-layout-switch" role="group" aria-label="Navigation layout">
                <button type="button" data-nav-layout="sidebar" aria-label="Show navigation in sidebar" title="Sidebar navigation" aria-pressed="true">II</button>
                <button type="button" data-nav-layout="header" aria-label="Show navigation in header" title="Header navigation" aria-pressed="false">=</button>
            </div>
        @endif
        @if ($showDrawerTrigger ?? false)
            <button class="button button-quiet" type="button" data-drawer-open="{{ $drawerId ?? 'ceo-profile-drawer' }}">
                {{ $drawerTriggerLabel ?? 'Profile' }}
            </button>
        @endif
        <button class="button button-quiet" id="{{ $signOutId ?? 'ceo-sign-out' }}" type="button">{{ $signOutLabel ?? 'Sign out' }}</button>
    </div>
</header>

@once
<script nonce="{{ request()->attributes->get('cspNonce') }}">
(() => {
    function initNavLayoutSwitch() {
        const storageKey = 'ibs-ceo-navigation-layout';
        const nav = document.querySelector('#workspace .navigation');
        const topbar = document.querySelector('.topbar');
        const content = document.querySelector('#workspace .module-content') || document.getElementById('ceo-content');
        const buttons = document.querySelectorAll('[data-nav-layout]');
        if (!nav || !topbar || !content || !buttons.length) return;

        const placeholder = document.createElement('div');
        placeholder.className = 'ceo-nav-placeholder';
        placeholder.setAttribute('aria-hidden', 'true');

        function applyLayout(mode, save = false) {
            const headerMode = mode === 'header';
            if (headerMode) {
                nav.classList.add('ceo-header-navigation');
                content.before(placeholder);
                topbar.append(nav);
            } else {
                nav.classList.remove('ceo-header-navigation');
                placeholder.remove();
                content.before(nav);
            }
            document.body.classList.toggle('ceo-nav-in-header', headerMode);
            topbar.classList.toggle('has-ceo-header-navigation', headerMode);
            buttons.forEach(button => button.setAttribute('aria-pressed', String(button.dataset.navLayout === mode)));
            if (save) {
                try { localStorage.setItem(storageKey, mode); } catch {}
            }
        }

        let mode = 'sidebar';
        try {
            if (localStorage.getItem(storageKey) === 'header') mode = 'header';
        } catch {}
        applyLayout(mode);
        buttons.forEach(button => button.addEventListener('click', () => applyLayout(button.dataset.navLayout, true)));
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', initNavLayoutSwitch, { once: true });
    } else {
        initNavLayoutSwitch();
    }
})();
</script>
@endonce
