<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $pageTitle }}</title>
    <link rel="stylesheet" href="{{ $assetPrefix }}fonts/nunito.css">
    <link rel="stylesheet" href="{{ $assetPrefix }}ceo-profile.css">
    <link rel="stylesheet" href="{{ $assetPrefix }}vendor/sweetalert2.min.css">
    <style>
    :root {
      color-scheme: light;
      --ink: #334155;
      --muted: #64748b;
      --line: #dbe3ec;
      --surface: #fff;
      --canvas: #f8fafc;
      --primary: #1d4ed8;
      --primary-dark: #1e40af;
      --hover: #111827;
      --soft: #dbeafe;
      --danger: #8d2929;
      font-family: "Nunito", "Segoe UI", Arial, sans-serif;
    }

    * { box-sizing: border-box; }

    .navigation .navigation-link { text-align: left; padding-left: 16px; }
    .navigation .navigation-link.active { border-color: #111827; background: #111827; color: #fff; }

    body {
      margin: 0;
      background: var(--canvas);
      color: var(--ink);
      font-family: "Nunito", "Segoe UI", Arial, sans-serif;
      -webkit-font-smoothing: antialiased;
      -moz-osx-font-smoothing: grayscale;
    }

    button, input, select, textarea { font: inherit; }
    code, pre, kbd, samp, dialog { font-family: inherit; }
    button { cursor: pointer; }
    [hidden] { display: none !important; }

    .shell { width: 100%; max-width: none; margin: 0; padding: 0 14px 48px; }
    .topbar {
      min-height: 76px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      border-bottom: 1px solid var(--line);
      position: sticky;
      top: 0;
      z-index: 60;
      background: var(--canvas);
    }
    .brand { display: flex; align-items: center; gap: 12px; color: var(--ink); text-decoration: none; font-weight: 800; letter-spacing: .04em; }
    .brand small { display: block; color: var(--muted); font-size: 11px; font-weight: 500; letter-spacing: .02em; }
    .brand-mark { width: 40px; height: 40px; display: grid; place-items: center; border-radius: 12px; background: var(--primary); color: white; font-size: 13px; }
    .account-area { display: flex; align-items: center; gap: 14px; color: var(--muted); font-size: 14px; }
    .account-area .button:hover, .ceo-nav-layout-switch button:hover, .ceo-nav-layout-switch button:focus-visible { border-color: var(--hover); background: var(--hover); color: #fff; }
    h1 { margin: 0; font-size: clamp(30px, 5vw, 48px); line-height: 1.12; letter-spacing: -.035em; }
    h2 { margin: 0 0 14px; font-size: 20px; color: #0f172a; }
    .eyebrow { margin: 0 0 4px; color: var(--primary); font-size: 11px; font-weight: 800; letter-spacing: .13em; text-transform: uppercase; }
    .panel, .card {
      border: 1px solid var(--line);
      border-radius: 16px;
      background: var(--surface);
      box-shadow: 0 8px 26px rgb(15 23 42 / 4%);
    }
    label { display: grid; gap: 6px; color: #151515; font-size: 12.5px; font-weight: 700; }
    input, select, textarea { width: 100%; padding: 7px 10px; border: 1px solid #d1d5db; border-bottom-color: #8a8d90; border-radius: 2px; background: #fff; color: #151515; font-size: 13px; transition: border-color .15s ease; }
    input:focus, select:focus, textarea:focus { outline: none; border-bottom: 2px solid #0066cc; box-shadow: none; }
    textarea { min-height: 88px; resize: vertical; line-height: 1.45; }
    .button { min-height: 34px; padding: 6px 14px; border: 1px solid transparent; border-radius: 4px; font-weight: 700; font-size: 13px; transition: background .15s ease, border-color .15s ease, color .15s ease; }
    .button-primary { background: #0066cc; color: white; }
    .button-primary:hover { background: #004c99; }
    .button-dark { background: #0066cc; color: #fff; border-color: #0066cc; }
    .button-dark:hover { background: #004c99; border-color: #004c99; }
    .button-quiet { border-color: #d2d2d2; background: #fff; color: #151515; font-weight: 600; }
    .button-quiet:hover { border-color: #cbd5e1; background: #f5f5f5; color: #151515; }
    .button-soft { border-color: #d2d2d2; background: #fff; color: #151515; font-weight: 600; }
    .button-soft:hover { background: #f5f5f5; color: #151515; }
    .button-danger { border-color: #fecaca; background: #fff5f5; color: var(--danger); }
    .button-danger:hover { background: #fee2e2; }
    .welcome-row { display: flex; align-items: end; justify-content: space-between; gap: 16px; padding: 12px 10px 8px 0; grid-area: header; }
    .welcome-row h1 { font-size: 17px; letter-spacing: -.02em; text-transform: uppercase; }
    .welcome-row h1::first-letter { font-size: 1.15em; }
    .badge { border-radius: 99px; padding: 8px 13px; background: var(--soft); color: var(--primary); font-size: 12px; font-weight: 800; }

    #workspace {
      display: grid;
      grid-template-columns: 178px minmax(0, 1fr);
      grid-template-areas:
        "header main"
        "nav main";
      grid-template-rows: auto 1fr;
      column-gap: 22px;
      align-items: start;
    }
    .navigation {
      grid-area: nav;
      display: flex;
      flex-direction: column;
      align-items: stretch;
      gap: 4px;
      position: sticky;
      top: 82px;
      align-self: start;
      max-width: 100%;
      max-height: calc(100vh - 100px);
      overflow-y: auto;
      padding: 2px 10px 18px 0;
      border-right: 1px solid var(--line);
      z-index: 50;
    }
    .navigation-link { display: block; padding: 7px 9px; border: 1px solid var(--line); border-radius: 8px; background: #fff; color: var(--muted); font-size: 13px; font-weight: 700; text-decoration: none; }
    .navigation-link:hover { border-color: var(--hover); background: var(--hover); color: #fff; }
    .navigation-link::first-letter { font-size: 16px; font-weight: 800; }
    .module-content { grid-area: main; display: grid; gap: 16px; min-width: 0; padding: 14px 0 18px; }
    .empty { margin: 0; padding: 24px; color: var(--muted); text-align: center; font-size: 14px; }

    /* ---- CMS Workspace Layout (matching accounts.blade.php enterprise UI) ---- */
    .cms-header-strip {
      display: flex;
      align-items: center;
      justify-content: space-between;
      flex-wrap: wrap;
      gap: 10px;
      padding: 10px 14px;
      border: 1px solid #f1f5f9;
      border-radius: 6px;
      background: #fff;
      box-shadow: 0 4px 20px rgb(226 232 240 / 45%), 0 1px 4px rgb(241 245 249 / 80%);
    }
    .cms-tabs {
      display: inline-flex;
      align-items: center;
      flex-wrap: wrap;
      gap: 6px;
    }
    .cms-tab {
      border: 1px solid #d2d2d2;
      background: #fff;
      color: #151515;
      padding: 6px 13px;
      border-radius: 4px;
      font-size: 12.5px;
      font-weight: 700;
      transition: background .15s ease, color .15s ease, border-color .15s ease;
    }
    .cms-tab:hover {
      background: #f5f5f5;
      border-color: #cbd5e1;
      color: #151515;
    }
    .cms-tab.active {
      background: #0066cc;
      color: #fff;
      border-color: #0066cc;
      box-shadow: none;
    }
    .cms-subtitle {
      font-size: 12px;
      font-weight: 700;
      color: var(--muted);
    }

    .cms-grid {
      display: grid;
      grid-template-columns: minmax(0, 1fr) 310px;
      gap: 20px;
      align-items: start;
    }
    .cms-left {
      display: grid;
      gap: 12px;
      min-width: 0;
    }
    .cms-card {
      padding: 16px 20px;
      border: 1px solid #f1f5f9;
      border-radius: 6px;
      background: #fff;
      box-shadow: 0 4px 20px rgb(226 232 240 / 45%), 0 1px 4px rgb(241 245 249 / 80%);
    }
    .cms-card-title {
      margin: 0 0 12px;
      font-size: 15px;
      font-weight: 800;
      color: #151515;
      letter-spacing: -.01em;
    }
    .cms-form {
      display: grid;
      gap: 12px;
    }
    .cms-field-label {
      display: block;
      margin-bottom: 6px;
      font-size: 12.5px;
      font-weight: 700;
      color: #151515;
    }

    /* Audience selector pills */
    .cms-audience-group {
      display: inline-flex;
      flex-wrap: wrap;
      gap: 6px;
    }
    .cms-audience-pill {
      display: inline-flex;
      align-items: center;
      gap: 6px;
      padding: 5px 12px;
      border-radius: 4px;
      border: 1px solid #d2d2d2;
      background: #fff;
      color: #151515;
      font-size: 12px;
      font-weight: 700;
      transition: all .15s ease;
    }
    .cms-audience-pill:hover {
      background: #f5f5f5;
    }
    .cms-audience-pill .dot {
      width: 6px;
      height: 6px;
      border-radius: 50%;
      background: #94a3b8;
    }
    .cms-audience-pill.active {
      border-color: #0066cc;
      background: #eff6ff;
      color: #0066cc;
      box-shadow: none;
    }
    .cms-audience-pill.active .dot {
      background: #0066cc;
    }

    .cms-schedule-row {
      display: grid;
      grid-template-columns: repeat(2, minmax(0, 1fr));
      gap: 12px;
      padding: 12px 14px;
      border: 1px solid #e2e8f0;
      border-radius: 4px;
      background: #f8fafc;
    }
    .cms-actions {
      display: flex;
      align-items: center;
      flex-wrap: wrap;
      gap: 8px;
      margin-top: 2px;
    }

    /* Quick highlight tiles below the composer (enterprise card style) */
    .cms-quick-tiles {
      display: grid;
      grid-template-columns: repeat(2, minmax(0, 1fr));
      gap: 12px;
    }
    .cms-tile {
      display: flex;
      flex-direction: column;
      justify-content: space-between;
      min-height: 78px;
      padding: 14px 16px;
      border-radius: 6px;
      border: 1px solid #e2e8f0;
      border-left: 3px solid #0066cc;
      background: #fff;
      text-align: left;
      color: #151515;
      box-shadow: 0 4px 20px rgb(226 232 240 / 45%), 0 1px 4px rgb(241 245 249 / 80%);
      transition: background .15s ease, border-color .15s ease;
    }
    .cms-tile:hover {
      background: #f0f7ff;
      border-color: #bfdbfe;
      border-left-color: #004c99;
    }
    .cms-tile-dark {
      border-left-color: #0066cc;
    }
    .cms-tile-slate {
      border-left-color: #5b8def;
    }
    .cms-tile-tag {
      font-size: 10px;
      font-weight: 800;
      letter-spacing: .08em;
      text-transform: uppercase;
      color: #64748b;
    }
    .cms-tile-title {
      font-size: 13.5px;
      font-weight: 800;
      color: #151515;
      letter-spacing: -.01em;
    }

    /* Enterprise Data Table (matching accounts.blade.php .account-table) */
    .cms-table-wrap {
      margin: 0;
      border: 1px solid #e2e8f0;
      border-radius: 2px;
      background: #fff;
      overflow-x: auto;
    }
    .cms-table {
      width: 100%;
      border-collapse: collapse;
      border-spacing: 0;
      font-size: 11px;
      line-height: 1.3;
      font-variant-numeric: tabular-nums;
      background: #fff;
    }
    .cms-table th {
      padding: 6px 8px;
      border: 1px solid #e2e8f0;
      background: #f8fafc;
      color: #151515;
      font-size: 9.5px;
      font-weight: 800;
      line-height: 1.2;
      text-transform: uppercase;
      text-align: center;
      vertical-align: middle;
      white-space: nowrap;
    }
    .cms-table td {
      padding: 6px 8px;
      border: 1px solid #e2e8f0;
      color: #151515;
      text-align: left;
      overflow-wrap: anywhere;
      vertical-align: middle;
    }
    .cms-table td.is-center {
      text-align: center;
      white-space: nowrap;
    }
    .cms-table tbody tr:nth-child(even) {
      background: #fafafa;
    }
    .cms-table tbody tr:hover {
      background: #f0f7ff;
    }
    .cms-row-actions {
      display: inline-flex;
      flex-wrap: nowrap;
      gap: 4px;
      align-items: center;
    }
    .cms-row-actions .button {
      min-height: 22px;
      padding: 2px 8px;
      border: 0;
      border-radius: 3px;
      font-size: 10px;
      font-weight: 700;
      line-height: 1.2;
      white-space: nowrap;
      color: #fff;
    }
    .cms-row-actions .button-action-info { background: #f59e0b; }
    .cms-row-actions .button-action-info:hover { background: #d97706; }
    .cms-row-actions .button-action-edit { background: #5b8def; }
    .cms-row-actions .button-action-edit:hover { background: #3b71df; }
    .cms-row-actions .button-action-danger { background: #f1556c; }
    .cms-row-actions .button-action-danger:hover { background: #dc3545; }
    .cms-row-actions .button-action-success { background: #10b981; }
    .cms-row-actions .button-action-success:hover { background: #059669; }
    .cms-pill-status {
      display: inline-block;
      padding: 2px 8px;
      border-radius: 3px;
      font-size: 10px;
      font-weight: 800;
      background: #dbeafe;
      color: #1e40af;
    }
    .cms-pill-status.scheduled {
      background: #fff4d8;
      color: #745300;
    }
    .cms-pill-status.paused {
      background: #e2e8f0;
      color: #475569;
    }

    /* ---- Live Mobile Phone Preview (right column) ---- */
    .cms-preview-col {
      display: flex;
      flex-direction: column;
      align-items: center;
      gap: 10px;
      position: sticky;
      top: 94px;
    }
    .cms-phone {
      width: 274px;
      min-height: 528px;
      border-radius: 42px;
      border: 7px solid #111827;
      background: linear-gradient(165deg, #e8eeff 0%, #f4f7ff 52%, #e2e8f0 100%);
      box-shadow: 0 22px 48px rgb(15 23 42 / 14%), inset 0 0 0 1px rgb(255 255 255 / 70%);
      padding: 18px 14px 20px;
      display: flex;
      flex-direction: column;
      position: relative;
      overflow: hidden;
    }
    .cms-phone-notch {
      width: 78px;
      height: 18px;
      border-radius: 999px;
      background: #111827;
      margin: 0 auto 24px;
    }
    .cms-phone-time {
      text-align: center;
      font-size: 46px;
      font-weight: 800;
      letter-spacing: -.04em;
      line-height: 1;
      color: #0f172a;
      margin-bottom: 6px;
    }
    .cms-phone-date {
      text-align: center;
      font-size: 11.5px;
      font-weight: 700;
      color: #475569;
      margin-bottom: 24px;
    }
    .cms-notif-card {
      background: rgb(255 255 255 / 94%);
      backdrop-filter: blur(8px);
      border: 1px solid rgb(255 255 255 / 90%);
      border-radius: 16px;
      padding: 12px 13px;
      box-shadow: 0 10px 24px rgb(15 23 42 / 10%);
    }
    .cms-notif-head {
      display: flex;
      align-items: center;
      gap: 6px;
      margin-bottom: 5px;
      font-size: 11px;
      font-weight: 700;
      color: #64748b;
    }
    .cms-notif-app {
      width: 16px;
      height: 16px;
      border-radius: 4px;
      background: var(--primary);
      color: #fff;
      display: grid;
      place-items: center;
      font-size: 7.5px;
      font-weight: 900;
      letter-spacing: 0;
    }
    .cms-notif-title {
      margin: 0 0 3px;
      font-size: 13px;
      font-weight: 800;
      color: #0f172a;
      line-height: 1.25;
      overflow-wrap: anywhere;
    }
    .cms-notif-body {
      margin: 0;
      font-size: 12px;
      color: #334155;
      line-height: 1.38;
      overflow-wrap: anywhere;
    }
    .cms-phone-audience-tag {
      margin-top: auto;
      padding-top: 16px;
      text-align: center;
      font-size: 11px;
      font-weight: 700;
      color: #64748b;
    }
    .cms-phone-homebar {
      width: 96px;
      height: 4px;
      border-radius: 999px;
      background: rgb(15 23 42 / 28%);
      margin: 10px auto 0;
    }
    .cms-preview-caption {
      font-size: 12px;
      font-weight: 700;
      color: var(--muted);
    }

    /* Toast, Eye toggle, Confirm dialog, Nav layout switch (same as accounts.blade.php) */
    .ceo-toast { position: fixed; z-index: 50; right: 18px; bottom: 18px; padding: 14px 18px; border-radius: 10px; background: var(--primary-dark); color: #fff; font-weight: 700; font-size: 13.5px; box-shadow: 0 10px 26px rgb(15 23 42 / 20%); }
    .ceo-toast.error { background: var(--danger); }
    .ceo-eye-toggle { position: fixed; left: 20px; bottom: 20px; z-index: 80; display: grid; width: 52px; height: 52px; place-items: center; border: 0; border-radius: 50%; background: var(--primary); color: #fff; box-shadow: 0 8px 24px rgb(15 23 42 / 28%); text-decoration: none; }
    .ceo-eye-toggle:hover, .ceo-eye-toggle:focus-visible { background: var(--primary-dark); color: #fff; transform: translateY(-2px); }
    .ceo-eye-toggle svg { width: 25px; height: 25px; }
    .ceo-eye-toggle .eye-open, .ceo-eye-toggle .eye-pupil { opacity: 0; transform: scaleY(.1); transform-box: fill-box; transform-origin: center; transition: opacity .18s ease, transform .18s ease; }
    .ceo-eye-toggle .eye-closed { opacity: 1; transition: opacity .18s ease; }
    .ceo-eye-toggle:hover .eye-open, .ceo-eye-toggle:hover .eye-pupil, .ceo-eye-toggle:focus-visible .eye-open, .ceo-eye-toggle:focus-visible .eye-pupil, .ceo-eye-toggle:active .eye-open, .ceo-eye-toggle:active .eye-pupil { opacity: 1; transform: scaleY(1); }
    .ceo-eye-toggle:hover .eye-closed, .ceo-eye-toggle:focus-visible .eye-closed, .ceo-eye-toggle:active .eye-closed { opacity: 0; }

    .ceo-nav-layout-switch { display: inline-flex; align-items: center; gap: 4px; }
    .ceo-nav-layout-switch button { display: grid; place-items: center; min-width: 30px; height: 30px; padding: 0 6px; border: 1px solid var(--line); border-radius: 8px; background: var(--surface); color: var(--muted); font-size: 13px; font-weight: 800; line-height: 1; cursor: pointer; }
    .ceo-nav-layout-switch button[aria-pressed="true"] { border-color: var(--primary); background: var(--soft); color: var(--primary); }
    .ceo-nav-layout-switch button:focus-visible { outline: 3px solid rgb(29 78 216 / 28%); outline-offset: 2px; }
    .topbar.has-ceo-header-navigation { background: #fff; border-bottom-color: var(--line); color: var(--ink); gap: 20px; }
    .topbar.has-ceo-header-navigation .brand { flex: 0 0 auto; min-width: max-content; gap: 12px; letter-spacing: .04em; color: var(--ink); }
    .topbar.has-ceo-header-navigation .brand small { color: var(--muted); }
    .topbar.has-ceo-header-navigation .brand-mark { flex: 0 0 40px; width: 40px; height: 40px; border-radius: 12px; }
    .topbar.has-ceo-header-navigation .brand > span:not(.brand-mark) { flex: 0 0 auto; white-space: nowrap; }
    .topbar .navigation.ceo-header-navigation { display: flex; flex-direction: row; align-items: center; gap: 12px; position: static; top: auto; max-width: none; max-height: none; overflow-x: auto; overflow-y: hidden; padding: 0; border: 0; background: transparent; flex: 1 1 0%; min-width: 0; }
    .topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link { flex: 0 0 auto; padding: 5px 7px; border: 0; border-radius: 4px; background: transparent; color: var(--ink); font-size: 11px; font-weight: 700; white-space: nowrap; }
    .topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:hover, .topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:focus-visible { background: var(--canvas); color: var(--primary); }
    .topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link.active { border-radius: 0; background: transparent; color: var(--primary); box-shadow: inset 0 -2px var(--primary); }
    .topbar.has-ceo-header-navigation .account-area { flex: 0 0 auto; gap: 14px; font-size: 14px; color: var(--muted); }
    .topbar.has-ceo-header-navigation #ceo-user { color: var(--muted); font-size: 14px; white-space: nowrap; }
    .topbar.has-ceo-header-navigation .badge { padding: 8px 13px; font-size: 12px; background: var(--soft); color: var(--primary); }
    .topbar.has-ceo-header-navigation .ceo-nav-layout-switch { gap: 2px; padding: 3px; border: 1px solid var(--line); border-radius: 9px; background: var(--canvas); }
    .topbar.has-ceo-header-navigation .ceo-nav-layout-switch button { width: 30px; min-width: 30px; height: 28px; padding: 0; border-color: transparent; background: transparent; color: var(--muted); }
    .topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:hover { background: #e8efff; color: var(--primary); }
    .topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"] { border: 1px solid var(--primary); background: transparent; color: var(--primary); }
    .topbar.has-ceo-header-navigation #ceo-sign-out { flex: 0 0 auto; min-height: 40px; padding: 9px 14px; border-radius: 9px; font-size: 14px; white-space: nowrap; border-color: var(--line); background: #fff; color: var(--ink); }
    .topbar.has-ceo-header-navigation #ceo-sign-out:hover { border-color: var(--primary); background: var(--soft); color: var(--primary); }
    body.ceo-nav-in-header #workspace { grid-template-columns: 178px minmax(0, 1fr); grid-template-areas: "header main" "nav main"; grid-template-rows: auto 1fr; column-gap: 22px; }
    .ceo-nav-placeholder { grid-area: nav; min-width: 0; }
    .ceo-confirm-dialog { width: min(380px, calc(100vw - 32px)); max-width: none; padding: 22px; border: 1px solid var(--line); border-radius: 12px; background: var(--surface); color: var(--ink); box-shadow: 0 24px 80px rgb(15 23 42 / 25%); }
    .ceo-confirm-dialog::backdrop { background: rgb(15 23 42 / 48%); }
    .ceo-confirm-dialog h2 { margin: 0 0 8px; font-size: 18px; }
    .ceo-confirm-dialog p { margin: 0 0 18px; color: var(--muted); font-size: 14px; }
    .ceo-confirm-actions { display: flex; justify-content: flex-end; gap: 8px; }
    .ceo-confirm-actions .button { min-width: 72px; }
    .ibs-swal-popup { border: 1px solid var(--line); border-radius: 18px; font-family: "Nunito", "Segoe UI", Arial, sans-serif; }
    .ibs-swal-title { color: var(--ink); }
    .ibs-swal-message { color: var(--muted); }
    .ibs-swal-button { margin: 0 4px; }
    .swal2-container.swal2-backdrop-show { -webkit-backdrop-filter: blur(5px); backdrop-filter: blur(5px); }

    @media (min-width: 761px) {
      .topbar.has-ceo-header-navigation { display: grid; grid-template-columns: max-content minmax(0, 1fr) max-content; grid-template-areas: "brand navigation account"; align-items: center; gap: 0 20px; }
      .topbar.has-ceo-header-navigation .brand { grid-area: brand; }
      .topbar .navigation.ceo-header-navigation { grid-area: navigation; order: 0; justify-self: stretch; flex: none; width: 100%; min-width: 0; }
      .topbar.has-ceo-header-navigation .account-area { grid-area: account; order: 0; justify-self: end; flex: 0 0 max-content; width: max-content; margin-left: 0; }
    }
    @media (max-width: 1020px) {
      .cms-grid { grid-template-columns: 1fr; }
      .cms-preview-col { position: static; }
    }
    @media (max-width: 760px) {
      #workspace { grid-template-columns: 1fr; grid-template-areas: "header" "nav" "main"; }
      .welcome-row { padding: 14px 0 8px; }
      .module-content { padding-top: 0; }
      .topbar { flex-wrap: wrap; gap: 8px 0; padding: 8px 0; }
      .topbar .brand { flex: 0 0 100%; }
      .topbar .account-area { width: 100%; justify-content: flex-end; gap: 6px; flex-wrap: wrap; }
      .navigation { position: sticky; top: 70px; flex-direction: row; max-height: none; overflow-x: auto; overflow-y: hidden; border-right: 0; border-bottom: 1px solid var(--line); padding: 0 0 12px; background: var(--canvas); }
      .navigation-link { flex: 0 0 auto; }
      body.ceo-nav-in-header #workspace { grid-template-columns: 1fr; grid-template-areas: "header" "main"; column-gap: 0; }
      .ceo-nav-placeholder { display: none; }
      .cms-quick-tiles { grid-template-columns: 1fr; }
      .cms-schedule-row { grid-template-columns: 1fr; }
    }
    </style>
</head>
<body>
<div class="shell">
    <header class="topbar">
        <a class="brand" href="{{ $assetPrefix }}index"><span class="brand-mark">IBS</span><span>IBS-RIDES<small>Administration portal</small></span></a>
        <div class="account-area">
            <span id="ceo-user">Loading account…</span>
            <span class="badge">CEO</span>
            <div class="ceo-nav-layout-switch" role="group" aria-label="Navigation layout">
                <button type="button" data-nav-layout="sidebar" aria-label="Show navigation in sidebar" title="Sidebar navigation" aria-pressed="true">II</button>
                <button type="button" data-nav-layout="header" aria-label="Show navigation in header" title="Header navigation" aria-pressed="false">=</button>
            </div>
            <button class="button button-quiet" id="ceo-sign-out" type="button">Sign out</button>
        </div>
    </header>
    <main id="workspace">
        <section class="welcome-row">
            <div>
                <p class="eyebrow">CEO portal</p>
                <h1>CMS · apps content</h1>
            </div>
        </section>
        <nav class="navigation" aria-label="CEO pages">
            <a class="navigation-link" href="../CEO/dashboard">Dashboard</a>
            <a class="navigation-link" href="../CEO/accounts">Accounts</a>
            <a class="navigation-link active" href="../CEO/cms">CMS</a>
            <a class="navigation-link" href="../CEO/top-up">Top-up</a>
            <a class="navigation-link" href="../CEO/transactions">Transactions</a>
        </nav>
        <section id="ceo-content" class="module-content" aria-live="polite">
            <p class="empty">Checking your CEO session…</p>
        </section>
    </main>
</div>

<a class="ceo-eye-toggle" href="../CEO/setter" aria-label="Open Setter" title="Open Setter">
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <path class="eye-open" d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7-10-7-10-7Z"/>
        <circle class="eye-pupil" cx="12" cy="12" r="3"/>
        <path class="eye-closed" d="M3 12c2.2 2.5 5.2 3.8 9 3.8s6.8-1.3 9-3.8"/>
    </svg>
</a>
<div class="ceo-toast" id="ceo-toast" role="status" hidden></div>

<script src="{{ $assetPrefix }}vendor/sweetalert2.all.min.js" nonce="{{ request()->attributes->get('cspNonce') }}"></script>
<script nonce="{{ request()->attributes->get('cspNonce') }}">
(() => {
  'use strict';
  const tokenKey = 'ibs-token';
  const cmsStoreKey = 'ibs-ceo-cms-state-v1';
  const token = sessionStorage.getItem(tokenKey);
  const adminRoot = new URL('../', window.location.href);
  const apiRoot = new URL('../api/', adminRoot);
  const content = document.getElementById('ceo-content');
  const toast = document.getElementById('ceo-toast');
  let toastTimer;

  function showMessage(text, isError = false, title = '') {
    if (typeof Swal !== 'undefined') {
      return Swal.fire({
        target: document.querySelector('dialog[open]') || document.body,
        icon: isError ? 'error' : 'success',
        title: title || (isError ? 'Error' : 'Success'),
        text: String(text || ''),
        confirmButtonColor: '#1d4ed8',
        customClass: {
          popup: 'ibs-swal-popup',
          title: 'ibs-swal-title',
          htmlContainer: 'ibs-swal-message',
          confirmButton: 'ibs-swal-button'
        }
      });
    }
    toast.textContent = text;
    toast.classList.toggle('error', isError);
    toast.hidden = false;
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => { toast.hidden = true; }, 5000);
    return Promise.resolve();
  }

  async function confirmAction({ title, text, confirmButtonText = 'Yes', cancelButtonText = 'Cancel', icon = 'warning', confirmButtonColor = '#1d4ed8' }) {
    if (typeof Swal !== 'undefined') {
      const result = await Swal.fire({
        target: document.querySelector('dialog[open]') || document.body,
        icon,
        title,
        text,
        showCancelButton: true,
        confirmButtonText,
        cancelButtonText,
        confirmButtonColor,
        cancelButtonColor: '#64748b',
        reverseButtons: true,
        customClass: {
          popup: 'ibs-swal-popup',
          title: 'ibs-swal-title',
          htmlContainer: 'ibs-swal-message',
          confirmButton: 'ibs-swal-button',
          cancelButton: 'ibs-swal-button'
        }
      });
      return Boolean(result.isConfirmed);
    }
    return window.confirm(text || title);
  }

  async function request(path, options = {}) {
    const headers = new Headers(options.headers || {});
    headers.set('Accept', 'application/json');
    if (token) headers.set('Authorization', `Bearer ${token}`);
    const response = await fetch(new URL(path, apiRoot), { ...options, headers });
    let data;
    try { data = await response.json(); } catch { throw new Error(`Unreadable server response (${response.status}).`); }
    if (!response.ok) throw new Error(data.message || data.error || `Request failed (${response.status}).`);
    return data;
  }

  function el(tag, text, className) {
    const node = document.createElement(tag);
    if (text !== undefined && text !== null) node.textContent = String(text);
    if (className) node.className = className;
    return node;
  }

  const defaultState = {
    activeTab: 'push',
    push: {
      audience: 'all',
      title: 'Weekend rides, on us',
      message: 'Weekend special: 20% off your next 3 rides',
      scheduleOpen: false,
      scheduleDate: '',
      scheduleTime: '',
      history: []
    },
    banners: [
      { id: 'bn-1', title: 'Airport rides', subtitle: 'Fast pickup at Mactan-Cebu terminal gates', cta: 'Book now', active: true },
      { id: 'bn-2', title: 'Rainy day guarantee', subtitle: 'Priority matching during peak weather hours', cta: 'Learn more', active: true }
    ],
    offers: [
      { id: 'of-1', title: 'First ride ₱50', code: 'WELCOME50', discount: '₱50 off', audience: 'Passenger', active: true },
      { id: 'of-2', title: 'Weekend 20% off', code: 'WEEKEND20', discount: '20% off', audience: 'All', active: true }
    ],
    pages: [
      { id: 'pg-terms', name: 'Terms of Service', updated: 'Updated today', body: 'By using IBS-RIDES, passengers and riders agree to follow local traffic rules, fare transparency standards, and community safety guidelines.' },
      { id: 'pg-privacy', name: 'Privacy Policy', updated: 'Updated today', body: 'IBS-RIDES collects live location only while booking or completing an active trip to provide accurate pickup, routing, and safety tracking.' },
      { id: 'pg-safety', name: 'Safety & Community', updated: 'Updated today', body: 'Verified riders, real-time trip sharing, and 24/7 support keep every journey secure for both passengers and riders.' }
    ],
    selectedPageId: 'pg-terms'
  };

  function loadCmsState() {
    try {
      const raw = localStorage.getItem(cmsStoreKey);
      if (!raw) return structuredClone(defaultState);
      const parsed = JSON.parse(raw);
      const mergedPush = { ...structuredClone(defaultState.push), ...(parsed.push || {}) };
      if (mergedPush.audience === 'customers') mergedPush.audience = 'passenger';
      if (mergedPush.audience === 'drivers') mergedPush.audience = 'riders';
      if (!['all', 'passenger', 'riders'].includes(mergedPush.audience)) mergedPush.audience = 'all';
      return {
        ...structuredClone(defaultState),
        ...parsed,
        push: mergedPush
      };
    } catch {
      return structuredClone(defaultState);
    }
  }

  let state = loadCmsState();
  function saveCmsState() {
    try { localStorage.setItem(cmsStoreKey, JSON.stringify(state)); } catch {}
  }

  function audienceLabel(key) {
    if (key === 'passenger') return 'Passenger';
    if (key === 'riders') return 'Riders';
    return 'All';
  }

  function buildPhonePreview() {
    const col = el('aside', undefined, 'cms-preview-col');
    const phone = el('div', undefined, 'cms-phone');
    const notch = el('div', undefined, 'cms-phone-notch');
    const now = new Date();
    const hours = now.getHours() % 12 || 12;
    const mins = String(now.getMinutes()).padStart(2, '0');
    const clock = el('div', `${hours}:${mins}`, 'cms-phone-time');
    const dateLine = el('div', now.toLocaleDateString(undefined, { weekday: 'long', month: 'long', day: 'numeric' }), 'cms-phone-date');

    const notif = el('div', undefined, 'cms-notif-card');
    const notifHead = el('div', undefined, 'cms-notif-head');
    notifHead.append(el('span', 'IBS', 'cms-notif-app'));

    let previewLabel = 'IBS-RIDES · now';
    let previewTitle = '';
    let previewBody = '';
    let footerNote = '';

    if (state.activeTab === 'push') {
      previewTitle = state.push.title.trim() || 'Notification title';
      previewBody = state.push.message.trim() || 'Your push notification message preview appears here.';
      footerNote = `Audience: ${audienceLabel(state.push.audience)}`;
    } else if (state.activeTab === 'banners') {
      const first = state.banners.find(b => b.active) || state.banners[0];
      previewLabel = 'IBS-RIDES · Home Banner';
      previewTitle = first ? first.title : 'No active banner';
      previewBody = first ? `${first.subtitle}${first.cta ? ` · ${first.cta}` : ''}` : 'Create a banner to preview it here.';
      footerNote = `${state.banners.filter(b => b.active).length} active banner(s)`;
    } else if (state.activeTab === 'offers') {
      const first = state.offers.find(o => o.active) || state.offers[0];
      previewLabel = 'IBS-RIDES · Promo Offer';
      previewTitle = first ? first.title : 'No active offer';
      previewBody = first ? `Use code ${first.code} (${first.discount}) · ${first.audience}` : 'Create an offer to preview it here.';
      footerNote = `${state.offers.filter(o => o.active).length} active offer(s)`;
    } else {
      const page = state.pages.find(p => p.id === state.selectedPageId) || state.pages[0];
      previewLabel = 'IBS-RIDES · In-App Page';
      previewTitle = page ? page.name : 'App Page';
      previewBody = page ? page.body.slice(0, 140) + (page.body.length > 140 ? '…' : '') : '';
      footerNote = page ? page.updated : '';
    }

    notifHead.append(el('span', previewLabel));
    const titleNode = el('p', previewTitle, 'cms-notif-title');
    titleNode.id = 'cms-preview-title';
    const bodyNode = el('p', previewBody, 'cms-notif-body');
    bodyNode.id = 'cms-preview-body';
    notif.append(notifHead, titleNode, bodyNode);

    const audienceTag = el('div', footerNote, 'cms-phone-audience-tag');
    audienceTag.id = 'cms-preview-audience';
    const homebar = el('div', undefined, 'cms-phone-homebar');

    phone.append(notch, clock, dateLine, notif, audienceTag, homebar);
    col.append(phone, el('span', 'Live mobile preview', 'cms-preview-caption'));
    return col;
  }

  function updatePhonePreview(title, body, footer) {
    const t = document.getElementById('cms-preview-title');
    const b = document.getElementById('cms-preview-body');
    const a = document.getElementById('cms-preview-audience');
    if (t && title !== undefined) t.textContent = title;
    if (b && body !== undefined) b.textContent = body;
    if (a && footer !== undefined) a.textContent = footer;
  }

  function updatePushPreviewLive() {
    updatePhonePreview(
      state.push.title.trim() || 'Notification title',
      state.push.message.trim() || 'Your push notification message preview appears here.',
      `Audience: ${audienceLabel(state.push.audience)}`
    );
  }

  function renderPushTab() {
    const left = el('div', undefined, 'cms-left');
    const card = el('section', undefined, 'cms-card');
    card.append(el('h2', 'New push notification', 'cms-card-title'));

    const form = el('form', undefined, 'cms-form');

    // Audience pills
    const audienceWrap = el('div');
    audienceWrap.append(el('span', 'Audience', 'cms-field-label'));
    const audienceGroup = el('div', undefined, 'cms-audience-group');
    [
      { key: 'all', label: 'All' },
      { key: 'passenger', label: 'Passenger' },
      { key: 'riders', label: 'Riders' }
    ].forEach(opt => {
      const btn = el('button', undefined, `cms-audience-pill${state.push.audience === opt.key ? ' active' : ''}`);
      btn.type = 'button';
      btn.append(el('span', undefined, 'dot'), el('span', opt.label));
      btn.addEventListener('click', () => {
        state.push.audience = opt.key;
        saveCmsState();
        audienceGroup.querySelectorAll('.cms-audience-pill').forEach(p => p.classList.remove('active'));
        btn.classList.add('active');
        updatePushPreviewLive();
      });
      audienceGroup.append(btn);
    });
    audienceWrap.append(audienceGroup);

    // Title
    const titleLabel = el('label', 'Title');
    const titleInput = document.createElement('input');
    titleInput.type = 'text';
    titleInput.maxLength = 100;
    titleInput.placeholder = 'Weekend rides, on us';
    titleInput.value = state.push.title;
    titleInput.addEventListener('input', () => {
      state.push.title = titleInput.value;
      saveCmsState();
      updatePushPreviewLive();
    });
    titleLabel.append(titleInput);

    // Message
    const msgLabel = el('label', 'Message');
    const msgInput = document.createElement('textarea');
    msgInput.maxLength = 300;
    msgInput.placeholder = 'Weekend special: 20% off your next 3 rides';
    msgInput.value = state.push.message;
    msgInput.addEventListener('input', () => {
      state.push.message = msgInput.value;
      saveCmsState();
      updatePushPreviewLive();
    });
    msgLabel.append(msgInput);

    // Optional schedule inputs
    const scheduleRow = el('div', undefined, 'cms-schedule-row');
    scheduleRow.hidden = !state.push.scheduleOpen;
    const dateLabel = el('label', 'Schedule date');
    const dateInput = document.createElement('input');
    dateInput.type = 'date';
    dateInput.value = state.push.scheduleDate;
    dateInput.addEventListener('change', () => { state.push.scheduleDate = dateInput.value; saveCmsState(); });
    dateLabel.append(dateInput);

    const timeLabel = el('label', 'Schedule time');
    const timeInput = document.createElement('input');
    timeInput.type = 'time';
    timeInput.value = state.push.scheduleTime;
    timeInput.addEventListener('change', () => { state.push.scheduleTime = timeInput.value; saveCmsState(); });
    timeLabel.append(timeInput);
    scheduleRow.append(dateLabel, timeLabel);

    // Actions
    const actions = el('div', undefined, 'cms-actions');
    const sendBtn = el('button', 'Send now', 'button button-dark');
    sendBtn.type = 'submit';
    const scheduleBtn = el('button', state.push.scheduleOpen ? 'Confirm schedule' : 'Schedule', 'button button-soft');
    scheduleBtn.type = 'button';

    form.addEventListener('submit', e => {
      e.preventDefault();
      const title = state.push.title.trim();
      const message = state.push.message.trim();
      if (!title || !message) {
        showMessage('Please enter both a title and a message.', true);
        return;
      }
      state.push.history.unshift({
        id: `push-${Date.now()}`,
        title,
        message,
        audience: audienceLabel(state.push.audience),
        status: 'Sent',
        at: new Date().toLocaleString()
      });
      state.push.history = state.push.history.slice(0, 8);
      state.push.scheduleOpen = false;
      saveCmsState();
      showMessage(`Push notification sent to ${audienceLabel(state.push.audience)}.`);
      renderCms();
    });

    scheduleBtn.addEventListener('click', () => {
      if (!state.push.scheduleOpen) {
        state.push.scheduleOpen = true;
        saveCmsState();
        renderCms();
        return;
      }
      const title = state.push.title.trim();
      const message = state.push.message.trim();
      if (!title || !message) {
        showMessage('Please enter both a title and a message.', true);
        return;
      }
      if (!state.push.scheduleDate || !state.push.scheduleTime) {
        showMessage('Choose a date and time to schedule this notification.', true);
        return;
      }
      state.push.history.unshift({
        id: `push-${Date.now()}`,
        title,
        message,
        audience: audienceLabel(state.push.audience),
        status: 'Scheduled',
        at: `${state.push.scheduleDate} ${state.push.scheduleTime}`
      });
      state.push.history = state.push.history.slice(0, 8);
      state.push.scheduleOpen = false;
      saveCmsState();
      showMessage(`Push notification scheduled for ${state.push.scheduleDate} at ${state.push.scheduleTime}.`);
      renderCms();
    });

    actions.append(sendBtn, scheduleBtn);
    form.append(audienceWrap, titleLabel, msgLabel, scheduleRow, actions);
    card.append(form);
    left.append(card);

    // Quick feature tiles (matching bottom dark/slate cards in screenshot)
    const quickTiles = el('div', undefined, 'cms-quick-tiles');
    const firstBanner = state.banners[0];
    const firstOffer = state.offers[0];

    const bannerTile = el('button', undefined, 'cms-tile cms-tile-dark');
    bannerTile.type = 'button';
    bannerTile.append(
      el('span', 'Active banner', 'cms-tile-tag'),
      el('span', `Banner · ${firstBanner ? firstBanner.title : 'Airport rides'}`, 'cms-tile-title')
    );
    bannerTile.addEventListener('click', () => { state.activeTab = 'banners'; saveCmsState(); renderCms(); });

    const offerTile = el('button', undefined, 'cms-tile cms-tile-slate');
    offerTile.type = 'button';
    offerTile.append(
      el('span', 'Active offer', 'cms-tile-tag'),
      el('span', `Offer · ${firstOffer ? firstOffer.title : 'First ride ₱50'}`, 'cms-tile-title')
    );
    offerTile.addEventListener('click', () => { state.activeTab = 'offers'; saveCmsState(); renderCms(); });

    quickTiles.append(bannerTile, offerTile);
    left.append(quickTiles);

    // Recent notifications history if any
    if (state.push.history.length) {
      const historyCard = el('section', undefined, 'cms-card');
      historyCard.append(el('h2', 'Recent notifications', 'cms-card-title'));
      const wrap = el('div', undefined, 'cms-table-wrap');
      const tbl = el('table', undefined, 'cms-table');
      const thead = document.createElement('thead');
      const htr = document.createElement('tr');
      ['#', 'Title', 'Audience', 'Timestamp', 'Status'].forEach(h => htr.append(el('th', h)));
      thead.append(htr);
      const tbody = document.createElement('tbody');
      state.push.history.forEach((item, idx) => {
        const tr = document.createElement('tr');
        tr.append(
          el('td', idx + 1, 'is-center'),
          el('td', item.title),
          el('td', item.audience, 'is-center'),
          el('td', item.at, 'is-center')
        );
        const statusTd = el('td', undefined, 'is-center');
        statusTd.append(el('span', item.status, `cms-pill-status${item.status === 'Scheduled' ? ' scheduled' : ''}`));
        tr.append(statusTd);
        tbody.append(tr);
      });
      tbl.append(thead, tbody);
      wrap.append(tbl);
      historyCard.append(wrap);
      left.append(historyCard);
    }

    return left;
  }

  function renderBannersTab() {
    const left = el('div', undefined, 'cms-left');
    const card = el('section', undefined, 'cms-card');
    card.append(el('h2', 'Create home banner', 'cms-card-title'));

    const form = el('form', undefined, 'cms-form');
    const titleLabel = el('label', 'Banner title');
    const titleInput = document.createElement('input');
    titleInput.placeholder = 'e.g. Airport rides';
    titleLabel.append(titleInput);

    const subLabel = el('label', 'Subtitle');
    const subInput = document.createElement('input');
    subInput.placeholder = 'e.g. Fast pickup at terminal gates';
    subLabel.append(subInput);

    const ctaLabel = el('label', 'Button label');
    const ctaInput = document.createElement('input');
    ctaInput.placeholder = 'Book now';
    ctaLabel.append(ctaInput);

    const updateBannerPreviewLive = () => {
      const title = titleInput.value.trim();
      const subtitle = subInput.value.trim();
      const cta = ctaInput.value.trim();
      if (title || subtitle || cta) {
        updatePhonePreview(
          title || 'Banner title',
          `${subtitle || 'Featured in-app banner'}${cta ? ` · ${cta}` : ''}`,
          'Live draft preview'
        );
      } else {
        const first = state.banners.find(b => b.active) || state.banners[0];
        updatePhonePreview(
          first ? first.title : 'No active banner',
          first ? `${first.subtitle}${first.cta ? ` · ${first.cta}` : ''}` : 'Create a banner to preview it here.',
          `${state.banners.filter(b => b.active).length} active banner(s)`
        );
      }
    };
    titleInput.addEventListener('input', updateBannerPreviewLive);
    subInput.addEventListener('input', updateBannerPreviewLive);
    ctaInput.addEventListener('input', updateBannerPreviewLive);

    const actions = el('div', undefined, 'cms-actions');
    const addBtn = el('button', 'Publish banner', 'button button-dark');
    addBtn.type = 'submit';
    actions.append(addBtn);

    form.addEventListener('submit', e => {
      e.preventDefault();
      if (!titleInput.value.trim()) { showMessage('Enter a banner title.', true); return; }
      state.banners.unshift({
        id: `bn-${Date.now()}`,
        title: titleInput.value.trim(),
        subtitle: subInput.value.trim() || 'Featured in-app banner',
        cta: ctaInput.value.trim() || 'Explore',
        active: true
      });
      saveCmsState();
      showMessage('Banner published.');
      renderCms();
    });

    form.append(titleLabel, subLabel, ctaLabel, actions);
    card.append(form);

    const listCard = el('section', undefined, 'cms-card');
    listCard.append(el('h2', 'App banners', 'cms-card-title'));
    const wrap = el('div', undefined, 'cms-table-wrap');
    const tbl = el('table', undefined, 'cms-table');
    const thead = document.createElement('thead');
    const htr = document.createElement('tr');
    ['#', 'Title', 'Subtitle', 'CTA', 'Status', 'Action'].forEach(h => htr.append(el('th', h)));
    thead.append(htr);
    const tbody = document.createElement('tbody');
    if (!state.banners.length) {
      const tr = document.createElement('tr');
      const td = el('td', 'No banners found.', 'is-center');
      td.colSpan = 6;
      tr.append(td);
      tbody.append(tr);
    } else {
      state.banners.forEach((b, idx) => {
        const tr = document.createElement('tr');
        tr.append(
          el('td', idx + 1, 'is-center'),
          el('td', b.title),
          el('td', b.subtitle),
          el('td', b.cta || '—', 'is-center')
        );
        const statusTd = el('td', undefined, 'is-center');
        statusTd.append(el('span', b.active ? 'Active' : 'Paused', `cms-pill-status${b.active ? '' : ' paused'}`));
        const actionTd = el('td', undefined, 'is-center');
        const rowActions = el('div', undefined, 'cms-row-actions');
        const toggleBtn = el('button', b.active ? 'Pause' : 'Enable', `button ${b.active ? 'button-action-info' : 'button-action-success'}`);
        toggleBtn.type = 'button';
        toggleBtn.addEventListener('click', () => {
          b.active = !b.active;
          saveCmsState();
          renderCms();
          showMessage(`Banner "${b.title}" ${b.active ? 'enabled' : 'paused'}.`);
        });
        const delBtn = el('button', 'Remove', 'button button-action-danger');
        delBtn.type = 'button';
        delBtn.addEventListener('click', async () => {
          const confirmed = await confirmAction({
            title: 'Remove banner?',
            text: `Are you sure you want to remove "${b.title}"?`,
            confirmButtonText: 'Remove',
            confirmButtonColor: '#8d2929'
          });
          if (!confirmed) return;
          state.banners = state.banners.filter(x => x.id !== b.id);
          saveCmsState();
          renderCms();
          showMessage(`Banner "${b.title}" removed.`);
        });
        rowActions.append(toggleBtn, delBtn);
        actionTd.append(rowActions);
        tr.append(statusTd, actionTd);
        tbody.append(tr);
      });
    }
    tbl.append(thead, tbody);
    wrap.append(tbl);
    listCard.append(wrap);

    left.append(card, listCard);
    return left;
  }

  function renderOffersTab() {
    const left = el('div', undefined, 'cms-left');
    const card = el('section', undefined, 'cms-card');
    card.append(el('h2', 'Create promo offer', 'cms-card-title'));

    const form = el('form', undefined, 'cms-form');
    const titleLabel = el('label', 'Offer title');
    const titleInput = document.createElement('input');
    titleInput.placeholder = 'e.g. First ride ₱50';
    titleLabel.append(titleInput);

    const codeLabel = el('label', 'Promo code');
    const codeInput = document.createElement('input');
    codeInput.placeholder = 'e.g. WELCOME50';
    codeLabel.append(codeInput);

    const discLabel = el('label', 'Discount');
    const discInput = document.createElement('input');
    discInput.placeholder = 'e.g. ₱50 off or 20% off';
    discLabel.append(discInput);

    const updateOfferPreviewLive = () => {
      const title = titleInput.value.trim();
      const code = codeInput.value.trim().toUpperCase();
      const disc = discInput.value.trim();
      if (title || code || disc) {
        updatePhonePreview(
          title || 'Promo offer',
          `Use code ${code || 'CODE'} (${disc || 'Special discount'}) · All`,
          'Live draft preview'
        );
      } else {
        const first = state.offers.find(o => o.active) || state.offers[0];
        updatePhonePreview(
          first ? first.title : 'No active offer',
          first ? `Use code ${first.code} (${first.discount}) · ${first.audience}` : 'Create an offer to preview it here.',
          `${state.offers.filter(o => o.active).length} active offer(s)`
        );
      }
    };
    titleInput.addEventListener('input', updateOfferPreviewLive);
    codeInput.addEventListener('input', updateOfferPreviewLive);
    discInput.addEventListener('input', updateOfferPreviewLive);

    const actions = el('div', undefined, 'cms-actions');
    const addBtn = el('button', 'Publish offer', 'button button-dark');
    addBtn.type = 'submit';
    actions.append(addBtn);

    form.addEventListener('submit', e => {
      e.preventDefault();
      if (!titleInput.value.trim() || !codeInput.value.trim()) {
        showMessage('Enter both an offer title and a promo code.', true);
        return;
      }
      state.offers.unshift({
        id: `of-${Date.now()}`,
        title: titleInput.value.trim(),
        code: codeInput.value.trim().toUpperCase(),
        discount: discInput.value.trim() || 'Special discount',
        audience: 'All',
        active: true
      });
      saveCmsState();
      showMessage('Offer published.');
      renderCms();
    });

    form.append(titleLabel, codeLabel, discLabel, actions);
    card.append(form);

    const listCard = el('section', undefined, 'cms-card');
    listCard.append(el('h2', 'Active offers', 'cms-card-title'));
    const wrap = el('div', undefined, 'cms-table-wrap');
    const tbl = el('table', undefined, 'cms-table');
    const thead = document.createElement('thead');
    const htr = document.createElement('tr');
    ['#', 'Title', 'Code', 'Discount', 'Audience', 'Status', 'Action'].forEach(h => htr.append(el('th', h)));
    thead.append(htr);
    const tbody = document.createElement('tbody');
    if (!state.offers.length) {
      const tr = document.createElement('tr');
      const td = el('td', 'No offers found.', 'is-center');
      td.colSpan = 7;
      tr.append(td);
      tbody.append(tr);
    } else {
      state.offers.forEach((o, idx) => {
        const tr = document.createElement('tr');
        tr.append(
          el('td', idx + 1, 'is-center'),
          el('td', o.title),
          el('td', o.code, 'is-center'),
          el('td', o.discount, 'is-center'),
          el('td', o.audience, 'is-center')
        );
        const statusTd = el('td', undefined, 'is-center');
        statusTd.append(el('span', o.active ? 'Active' : 'Paused', `cms-pill-status${o.active ? '' : ' paused'}`));
        const actionTd = el('td', undefined, 'is-center');
        const rowActions = el('div', undefined, 'cms-row-actions');
        const toggleBtn = el('button', o.active ? 'Pause' : 'Enable', `button ${o.active ? 'button-action-info' : 'button-action-success'}`);
        toggleBtn.type = 'button';
        toggleBtn.addEventListener('click', () => {
          o.active = !o.active;
          saveCmsState();
          renderCms();
          showMessage(`Offer "${o.title}" ${o.active ? 'enabled' : 'paused'}.`);
        });
        const delBtn = el('button', 'Remove', 'button button-action-danger');
        delBtn.type = 'button';
        delBtn.addEventListener('click', async () => {
          const confirmed = await confirmAction({
            title: 'Remove offer?',
            text: `Are you sure you want to remove "${o.title}"?`,
            confirmButtonText: 'Remove',
            confirmButtonColor: '#8d2929'
          });
          if (!confirmed) return;
          state.offers = state.offers.filter(x => x.id !== o.id);
          saveCmsState();
          renderCms();
          showMessage(`Offer "${o.title}" removed.`);
        });
        rowActions.append(toggleBtn, delBtn);
        actionTd.append(rowActions);
        tr.append(statusTd, actionTd);
        tbody.append(tr);
      });
    }
    tbl.append(thead, tbody);
    wrap.append(tbl);
    listCard.append(wrap);

    left.append(card, listCard);
    return left;
  }

  function renderPagesTab() {
    const left = el('div', undefined, 'cms-left');
    const card = el('section', undefined, 'cms-card');
    card.append(el('h2', 'In-app content pages', 'cms-card-title'));

    const selector = el('div', undefined, 'cms-audience-group');
    state.pages.forEach(pg => {
      const btn = el('button', undefined, `cms-audience-pill${state.selectedPageId === pg.id ? ' active' : ''}`);
      btn.type = 'button';
      btn.append(el('span', undefined, 'dot'), el('span', pg.name));
      btn.addEventListener('click', () => { state.selectedPageId = pg.id; saveCmsState(); renderCms(); });
      selector.append(btn);
    });

    const current = state.pages.find(p => p.id === state.selectedPageId) || state.pages[0];
    const form = el('form', undefined, 'cms-form');
    form.style.marginTop = '14px';

    const titleLabel = el('label', 'Page title');
    const titleInput = document.createElement('input');
    titleInput.value = current.name;
    titleLabel.append(titleInput);

    const bodyLabel = el('label', 'Page content');
    const bodyInput = document.createElement('textarea');
    bodyInput.style.minHeight = '160px';
    bodyInput.value = current.body;
    bodyLabel.append(bodyInput);

    const updatePagePreviewLive = () => {
      const title = titleInput.value.trim() || current.name || 'App Page';
      const body = bodyInput.value.trim();
      updatePhonePreview(
        title,
        body ? body.slice(0, 140) + (body.length > 140 ? '…' : '') : 'Page content preview appears here.',
        'Live draft preview'
      );
    };
    titleInput.addEventListener('input', updatePagePreviewLive);
    bodyInput.addEventListener('input', updatePagePreviewLive);

    const actions = el('div', undefined, 'cms-actions');
    const saveBtn = el('button', 'Save page', 'button button-dark');
    saveBtn.type = 'submit';
    actions.append(saveBtn);

    form.addEventListener('submit', e => {
      e.preventDefault();
      current.name = titleInput.value.trim() || current.name;
      current.body = bodyInput.value.trim();
      current.updated = `Updated ${new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}`;
      saveCmsState();
      showMessage(`Saved "${current.name}".`);
      renderCms();
    });

    form.append(titleLabel, bodyLabel, actions);
    card.append(selector, form);
    left.append(card);
    return left;
  }

  function renderCms() {
    const headerStrip = el('div', undefined, 'cms-header-strip');
    const tabs = el('div', undefined, 'cms-tabs');
    tabs.setAttribute('role', 'tablist');
    [
      { key: 'banners', label: 'Banners' },
      { key: 'offers', label: 'Offers' },
      { key: 'push', label: 'Push notifications' },
      { key: 'pages', label: 'Pages' }
    ].forEach(tab => {
      const btn = el('button', tab.label, `cms-tab${state.activeTab === tab.key ? ' active' : ''}`);
      btn.type = 'button';
      btn.setAttribute('role', 'tab');
      btn.setAttribute('aria-selected', String(state.activeTab === tab.key));
      btn.addEventListener('click', () => {
        state.activeTab = tab.key;
        saveCmsState();
        renderCms();
      });
      tabs.append(btn);
    });
    headerStrip.append(tabs);

    const grid = el('div', undefined, 'cms-grid');
    const left = state.activeTab === 'banners'
      ? renderBannersTab()
      : state.activeTab === 'offers'
      ? renderOffersTab()
      : state.activeTab === 'pages'
      ? renderPagesTab()
      : renderPushTab();

    grid.append(left, buildPhonePreview());
    content.replaceChildren(headerStrip, grid);
  }

  async function confirmSignOut() {
    return confirmAction({
      title: 'Sign out?',
      text: 'Are you sure you want to sign out?',
      confirmButtonText: 'Yes',
      cancelButtonText: 'No',
      icon: 'question'
    });
  }

  document.getElementById('ceo-sign-out').addEventListener('click', async () => {
    if (!await confirmSignOut()) return;
    try {
      if (token) await request('auth/logout.php', { method: 'POST' });
    } catch (error) {
      await showMessage(`Session revoke failed. ${error.message}`, true);
    } finally {
      sessionStorage.removeItem(tokenKey);
      window.location.assign(adminRoot);
    }
  });

  if (!token) { window.location.replace(adminRoot); return; }
  request('auth/me.php').then(result => {
    if (result.user.role !== 'CEO') {
      const dirs = { AXMA: 'AXMA', AEX: 'EXA', NAV: 'NAV', BCS: 'BCS', BNK: 'BNK' };
      const target = dirs[result.user.role] ? new URL(`${dirs[result.user.role]}/dashboard`, adminRoot) : adminRoot;
      sessionStorage.removeItem(tokenKey);
      window.location.replace(target);
      return;
    }
    document.getElementById('ceo-user').textContent = `${result.user.first_name} ${result.user.last_name}`;
    renderCms();
  }).catch(async error => {
    sessionStorage.removeItem(tokenKey);
    await showMessage(error.message, true);
    window.location.replace(adminRoot);
  });
})();
</script>
<script nonce="{{ request()->attributes->get('cspNonce') }}">(()=>{const storageKey='ibs-ceo-navigation-layout',nav=document.querySelector('#workspace .navigation'),topbar=document.querySelector('.topbar'),content=document.getElementById('ceo-content'),buttons=document.querySelectorAll('[data-nav-layout]');if(!nav||!topbar||!content||!buttons.length)return;const placeholder=document.createElement('div');placeholder.className='ceo-nav-placeholder';placeholder.setAttribute('aria-hidden','true');function applyLayout(mode,save=false){const headerMode=mode==='header';if(headerMode){nav.classList.add('ceo-header-navigation');content.before(placeholder);topbar.append(nav)}else{nav.classList.remove('ceo-header-navigation');placeholder.remove();content.before(nav)}document.body.classList.toggle('ceo-nav-in-header',headerMode);topbar.classList.toggle('has-ceo-header-navigation',headerMode);buttons.forEach(button=>button.setAttribute('aria-pressed',String(button.dataset.navLayout===mode)));if(save){try{localStorage.setItem(storageKey,mode)}catch{}}}let mode='sidebar';try{if(localStorage.getItem(storageKey)==='header')mode='header'}catch{}applyLayout(mode);buttons.forEach(button=>button.addEventListener('click',()=>applyLayout(button.dataset.navLayout,true)))})();</script>
<script src="{{ $assetPrefix }}ceo-profile.js" nonce="{{ request()->attributes->get('cspNonce') }}" defer></script>
</body>
</html>
