<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{{ $pageTitle }}</title>
  <link rel="stylesheet" href="{{ $assetPrefix }}admin.css?v=20261109-1">
  <link rel="stylesheet" href="{{ $assetPrefix }}vendor/sweetalert2.min.css">
  <style>
    #loginForm :disabled { cursor: not-allowed; opacity: .6; }
    .login-lockout-overlay { position: fixed; z-index: 1040; inset: 0; display: grid; place-items: center; padding: 24px; background: rgb(17 35 33 / 58%); -webkit-backdrop-filter: blur(7px); backdrop-filter: blur(7px); }
    .login-lockout-overlay[hidden] { display: none; }
    .login-lockout-card { width: min(390px, 100%); padding: 30px 26px; border: 1px solid rgb(255 255 255 / 70%); border-radius: 20px; background: #fff; color: #172a29; text-align: center; box-shadow: 0 24px 70px rgb(0 0 0 / 24%); }
    .login-lockout-icon { display: grid; width: 52px; height: 52px; place-items: center; margin: 0 auto 16px; border-radius: 50%; background: #fff1df; color: #9a5700; font-size: 25px; }
    .login-lockout-card h2 { margin: 0 0 8px; font-size: 20px; }
    .login-lockout-card p { margin: 0; color: #647773; font-size: 14px; line-height: 1.5; }
    .login-lockout-timer { display: block; margin-top: 18px; color: #124b48; font-size: clamp(42px, 12vw, 58px); font-variant-numeric: tabular-nums; font-weight: 800; letter-spacing: .04em; line-height: 1; }
    .forgot-row { display: flex; justify-content: flex-end; margin-top: -4px; }
    .forgot-link { padding: 0; border: 0; background: none; color: var(--primary); font: inherit; font-size: 13px; font-weight: 700; text-decoration: underline; cursor: pointer; }
    .forgot-link:hover, .forgot-link:focus-visible { color: var(--primary-dark); }
    .auth-status { margin: 0; padding: 10px 12px; border: 1px solid #b8d7d1; border-radius: 8px; background: #eaf5f2; color: #14514b; font-size: 13px; font-weight: 600; line-height: 1.45; }
    .auth-status.is-error { border-color: #f3b8b8; background: #fdecec; color: #9b1c1c; }
    .auth-status[hidden] { display: none; }
    @media (prefers-reduced-motion: reduce) { .login-lockout-overlay { -webkit-backdrop-filter: none; backdrop-filter: none; } }
  </style>
  <script nonce="{{ request()->attributes->get('cspNonce') }}">
  /* Login lockout: 3 unsuccessful sign-ins lock the form for 5 minutes.
     Every lockout after the first lasts 1 hour. A successful sign-in resets everything.
     Runs before admin.js (which is deferred) so it can watch the login request. */
  (() => {
    'use strict';
    const MAX_ATTEMPTS = 3;
    const FIRST_LOCK_MINUTES = 5;
    const REPEAT_LOCK_MINUTES = 60;
    const KEY = 'ibs-login-lock';
    let timer = null;
    let lockoutOverlayTimer = null;
    let announcedLockUntil = 0;

    const read = () => {
      try {
        const v = JSON.parse(localStorage.getItem(KEY) || '{}');
        return {fails: Number(v.fails) || 0, lockedUntil: Number(v.lockedUntil) || 0, lockouts: Number(v.lockouts) || 0};
      } catch { return {fails: 0, lockedUntil: 0, lockouts: 0}; }
    };
    const write = state => { try { localStorage.setItem(KEY, JSON.stringify(state)); } catch {} };
    const clear = () => { try { localStorage.removeItem(KEY); } catch {} };
    const remainingMs = () => Math.max(0, read().lockedUntil - Date.now());
    const format = ms => {
      const total = Math.ceil(ms / 1000);
      const hours = Math.floor(total / 3600);
      const minutes = Math.floor((total % 3600) / 60);
      const seconds = String(total % 60).padStart(2, '0');
      return hours > 0 ? `${hours}:${String(minutes).padStart(2, '0')}:${seconds}` : `${minutes}:${seconds}`;
    };
    const nextLockMinutes = lockouts => (lockouts === 0 ? FIRST_LOCK_MINUTES : REPEAT_LOCK_MINUTES);
    const lockMessage = () => `Too many unsuccessful sign-in attempts. Try again in ${format(remainingMs())}.`;

    function updateLockoutOverlay(locked, message) {
      const overlay = document.getElementById('loginLockoutOverlay');
      const countdown = document.getElementById('loginLockoutCountdown');
      const shell = document.querySelector('.shell');
      if (!overlay || !countdown) return;

      const wasHidden = overlay.hidden;
      overlay.hidden = !locked;
      if (shell) shell.inert = locked;
      if (locked) {
        countdown.textContent = format(remainingMs());
        overlay.setAttribute('aria-label', message);
        if (wasHidden) {
          overlay.focus({preventScroll: true});
        }
      } else {
        countdown.textContent = '';
      }
    }

    function registerFailure() {
      let state = read();
      if (state.lockedUntil && state.lockedUntil <= Date.now()) state = {fails: 0, lockedUntil: 0, lockouts: state.lockouts};
      state.fails += 1;
      if (state.fails >= MAX_ATTEMPTS) {
        state.lockedUntil = Date.now() + nextLockMinutes(state.lockouts) * 60 * 1000;
        state.lockouts += 1;
      }
      write(state);
      if (state.fails < MAX_ATTEMPTS) {
        const remaining = MAX_ATTEMPTS - state.fails;
        const minutes = nextLockMinutes(state.lockouts);
        const duration = minutes >= 60 ? `${minutes / 60} hour${minutes === 60 ? '' : 's'}` : `${minutes} minutes`;
        window.dispatchEvent(new CustomEvent('ibs:login-attempts', {
          detail: {
            message: `Incorrect credentials. ${remaining} attempt${remaining === 1 ? '' : 's'} remaining before sign-in is locked for ${duration}.`,
          },
        }));
      }
    }

    function refresh() {
      const form = document.getElementById('loginForm');
      if (!form) return;
      let state = read();
      const left = remainingMs();
      if (state.lockedUntil && !left) {
        write({fails: 0, lockedUntil: 0, lockouts: state.lockouts});
        state = read();
      }
      const locked = left > 0;
      form.querySelectorAll('input, button[type="submit"]').forEach(node => { node.disabled = locked; });
      updateLockoutOverlay(locked, lockMessage());
      if (locked && state.lockedUntil !== announcedLockUntil) {
        announcedLockUntil = state.lockedUntil;
        window.dispatchEvent(new CustomEvent('ibs:login-lock', {
          detail: {message: lockMessage(), lockedUntil: state.lockedUntil},
        }));
      }
      clearInterval(timer);
      timer = locked ? setInterval(refresh, 1000) : null;
      clearInterval(lockoutOverlayTimer);
      lockoutOverlayTimer = locked
        ? setInterval(() => updateLockoutOverlay(remainingMs() > 0, lockMessage()), 1000)
        : null;
    }

    const nativeFetch = window.fetch.bind(window);
    window.fetch = async (input, init) => {
      const url = typeof input === 'string' ? input : (input && input.url) || String(input || '');
      const method = String((init && init.method) || (input && input.method) || 'GET').toUpperCase();
      if (method !== 'POST' || !/auth\/login\.php/.test(url)) return nativeFetch(input, init);

      if (remainingMs() > 0) {
        refresh();
        return new Response(JSON.stringify({message: lockMessage()}), {status: 429, headers: {'Content-Type': 'application/json'}});
      }
      const response = await nativeFetch(input, init);
      if (response.ok) clear();
      else if ([400, 401, 403, 422].includes(response.status)) registerFailure();
      refresh();
      setTimeout(refresh, 50);
      return response;
    };

    window.addEventListener('storage', refresh);
    document.addEventListener('DOMContentLoaded', refresh);
  })();
  </script>
  <script nonce="{{ request()->attributes->get('cspNonce') }}">
  /* Forgot password: request a reset link, then set a new password from the emailed link.
     Needs POST /api/auth/forgot-password.php and POST /api/auth/reset-password.php. */
  (() => {
    'use strict';
    const COOLDOWN_SECONDS = 60;
    const MIN_PASSWORD = 12;
    let selectedRole = '';
    let cooldownTimer = null;

    const $ = id => document.getElementById(id);
    const api = path => new URL(`/api/${path}`, window.location.origin);

    document.addEventListener('click', event => {
      const button = event.target.closest('[data-login-role]');
      if (button) selectedRole = button.dataset.loginRole || '';
    }, true);

    async function post(path, body) {
      const response = await fetch(api(path), {
        method: 'POST',
        headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
        body: JSON.stringify(body),
      });
      let data = {};
      try { data = await response.json(); } catch {}
      if (!response.ok) throw new Error(data.message || data.error || `Request failed (${response.status}).`);
      return data;
    }

    function status(node, text, isError = false) {
      node.textContent = text;
      node.classList.toggle('is-error', isError);
      node.hidden = !text;
    }

    function startCooldown(button, label) {
      let left = COOLDOWN_SECONDS;
      clearInterval(cooldownTimer);
      button.disabled = true;
      const tick = () => {
        if (left <= 0) {
          clearInterval(cooldownTimer);
          button.disabled = false;
          button.textContent = label;
          return;
        }
        button.textContent = `Resend in ${left}s`;
        left -= 1;
      };
      tick();
      cooldownTimer = setInterval(tick, 1000);
    }

    document.addEventListener('DOMContentLoaded', () => {
      const forgotDialog = $('forgotDialog');
      const forgotForm = $('forgotForm');
      const forgotStatus = $('forgotStatus');
      const forgotSubmit = forgotForm.querySelector('button[type="submit"]');
      const resetDialog = $('resetDialog');
      const resetForm = $('resetForm');
      const resetStatus = $('resetStatus');
      const resetSubmit = resetForm.querySelector('button[type="submit"]');

      $('forgotPasswordLink').addEventListener('click', () => {
        const loginEmail = $('loginForm').elements.email.value.trim();
        if (loginEmail) forgotForm.elements.email.value = loginEmail;
        status(forgotStatus, '');
        forgotDialog.showModal();
        forgotForm.elements.email.focus();
      });
      $('closeForgotDialog').addEventListener('click', () => forgotDialog.close());
      $('forgotBack').addEventListener('click', () => forgotDialog.close());

      forgotForm.addEventListener('submit', async event => {
        event.preventDefault();
        if (!forgotForm.reportValidity()) return;
        forgotSubmit.disabled = true;
        status(forgotStatus, '');
        try {
          await post('auth/forgot-password.php', {email: forgotForm.elements.email.value.trim(), role: selectedRole});
          status(forgotStatus, 'If an administrator account exists for that email, a password reset link has been sent. The link expires shortly, so please use it soon.');
          startCooldown(forgotSubmit, 'Send reset link');
        } catch (error) {
          status(forgotStatus, error.message, true);
          forgotSubmit.disabled = false;
        }
      });

      const params = new URLSearchParams(window.location.search);
      const token = params.get('reset_token');
      const closeReset = () => {
        params.delete('reset_token');
        const query = params.toString();
        history.replaceState(null, '', window.location.pathname + (query ? `?${query}` : '') + window.location.hash);
        resetDialog.close();
      };
      if (token) {
        resetDialog.showModal();
        resetForm.elements.password.focus();
      }
      $('closeResetDialog').addEventListener('click', closeReset);
      resetDialog.addEventListener('cancel', event => { event.preventDefault(); closeReset(); });

      resetForm.addEventListener('submit', async event => {
        event.preventDefault();
        if (!resetForm.reportValidity()) return;
        const password = resetForm.elements.password.value;
        if (password.length < MIN_PASSWORD) { status(resetStatus, `Use at least ${MIN_PASSWORD} characters.`, true); return; }
        if (password !== resetForm.elements.password_confirm.value) { status(resetStatus, 'The passwords do not match.', true); return; }
        resetSubmit.disabled = true;
        status(resetStatus, '');
        try {
          await post('auth/reset-password.php', {token, password, password_confirm: resetForm.elements.password_confirm.value});
          status(resetStatus, 'Your password has been updated. You can now sign in with your new password.');
          resetForm.reset();
          setTimeout(closeReset, 2500);
        } catch (error) {
          status(resetStatus, error.message, true);
          resetSubmit.disabled = false;
        }
      });
    });
  })();
  </script>
  <script src="{{ $assetPrefix }}vendor/sweetalert2.all.min.js" defer></script>
  <script src="{{ $assetPrefix }}admin.js?v=20261126-6" defer></script>
</head>
<body>
  <main class="shell">
    <header class="topbar">
      <a class="brand" href="./" aria-label="IBS-RIDES home">
        <span class="brand-mark">IR</span>
        <span>IBS-RIDES <small>Administration</small></span>
      </a>
      <div id="accountArea" class="account-area" hidden>
        <span id="currentUser"></span>
        <button id="signOut" class="button button-quiet" type="button">Sign out</button>
      </div>
    </header>

    <section id="loginPanel" class="login-panel">
      <div class="login-copy">
        <p class="eyebrow">IBS-RIDES Administration</p>
        <h1>Choose your workspace</h1>
        <p>Select your administration portal to sign in.</p>
      </div>
      <div class="auth-forms">
        <div id="rolePicker">
          <div class="role-grid" aria-label="Choose an administration portal">
            <button class="role-button role-ceo" type="button" data-login-role="CEO">CEO</button>
            <button class="role-button role-axma" type="button" data-login-role="AXMA">AXMA</button>
            <button class="role-button role-exa" type="button" data-login-role="AEX">EXA</button>
            <button class="role-button role-nav" type="button" data-login-role="NAV">NAV</button>
            <button class="role-button role-bnk" type="button" data-login-role="BNK">BNK Admin</button>
            <button class="role-button role-bcs" type="button" data-login-role="BCS">BCS Admin</button>
          </div>
          <button id="showRegistration" class="button button-quiet registration-link" type="button" hidden>Register the first administrator</button>
        </div>
        <form id="registrationForm" class="panel login-form" hidden>
          <h2>Register the first administrator</h2>
          <p class="muted">Only one initial administrator account can be registered.</p>
          <label>First name
            <input name="first_name" autocomplete="given-name" required maxlength="80">
          </label>
          <label>Last name
            <input name="last_name" autocomplete="family-name" required maxlength="80">
          </label>
          <label>Email
            <input name="email" type="email" autocomplete="email" required maxlength="190">
          </label>
          <label>Password
            <input name="password" type="password" autocomplete="new-password" required minlength="12" maxlength="200">
          </label>
          <label>Confirm password
            <input name="password_confirm" type="password" autocomplete="new-password" required minlength="12" maxlength="200">
          </label>
          <button class="button button-primary" type="submit">Register administrator</button>
          <button id="cancelRegistration" class="button button-quiet" type="button">Back to sign in</button>
        </form>
      </div>
      <dialog id="loginDialog" class="login-dialog" aria-labelledby="loginDialogTitle">
        <form id="loginForm" class="login-form">
          <div class="login-dialog-header">
            <h2 id="loginDialogTitle">Administrator sign in</h2>
            <button id="closeLoginDialog" class="dialog-close" type="button" aria-label="Close sign in dialog">&times;</button>
          </div>
          <label>Email
            <input name="email" type="email" autocomplete="username" required maxlength="190">
          </label>
          <label>Password
            <input name="password" type="password" autocomplete="current-password" required>
          </label>
          <div class="forgot-row">
            <button id="forgotPasswordLink" class="forgot-link" type="button">Forgot password?</button>
          </div>
          <button class="button button-primary" type="submit">Sign in</button>
        </form>
      </dialog>
      <dialog id="forgotDialog" class="login-dialog" aria-labelledby="forgotDialogTitle">
        <form id="forgotForm" class="login-form">
          <div class="login-dialog-header">
            <h2 id="forgotDialogTitle">Reset your password</h2>
            <button id="closeForgotDialog" class="dialog-close" type="button" aria-label="Close reset password dialog">&times;</button>
          </div>
          <p class="muted">Enter the email address of your administrator account and we will send you a link to set a new password.</p>
          <label>Email
            <input name="email" type="email" autocomplete="username" required maxlength="190">
          </label>
          <p id="forgotStatus" class="auth-status" role="status" hidden></p>
          <button class="button button-primary" type="submit">Send reset link</button>
          <button id="forgotBack" class="button button-quiet" type="button">Back to sign in</button>
        </form>
      </dialog>
      <dialog id="resetDialog" class="login-dialog" aria-labelledby="resetDialogTitle">
        <form id="resetForm" class="login-form">
          <div class="login-dialog-header">
            <h2 id="resetDialogTitle">Set a new password</h2>
            <button id="closeResetDialog" class="dialog-close" type="button" aria-label="Close set password dialog">&times;</button>
          </div>
          <label>New password
            <input name="password" type="password" autocomplete="new-password" required minlength="12" maxlength="200">
          </label>
          <label>Confirm new password
            <input name="password_confirm" type="password" autocomplete="new-password" required minlength="12" maxlength="200">
          </label>
          <p id="resetStatus" class="auth-status" role="status" hidden></p>
          <button class="button button-primary" type="submit">Update password</button>
        </form>
      </dialog>
    </section>

    <section id="workspace" hidden>
      <div class="welcome-row">
        <div>
          <p class="eyebrow">Secure workspace</p>
          <h1 id="pageTitle">Dashboard</h1>
        </div>
        <span id="roleBadge" class="badge"></span>
      </div>
      <nav id="navigation" class="navigation" aria-label="Dashboard modules"></nav>
      <section id="moduleContent" class="module-content"></section>
    </section>
  </main>
  <section id="loginLockoutOverlay" class="login-lockout-overlay" role="alertdialog" aria-modal="true" aria-labelledby="loginLockoutTitle" tabindex="-1" hidden>
    <div class="login-lockout-card">
      <span class="login-lockout-icon" aria-hidden="true">!</span>
      <h2 id="loginLockoutTitle">Sign-in temporarily locked</h2>
      <p>Too many unsuccessful attempts. Please wait before trying again.</p>
      <time id="loginLockoutCountdown" class="login-lockout-timer" aria-live="off"></time>
    </div>
  </section>
</body>
</html>