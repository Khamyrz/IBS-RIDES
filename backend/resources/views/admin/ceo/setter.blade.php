<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{{ $pageTitle }}</title>
<link rel="stylesheet" href="{{ $assetPrefix }}admin.css">
<link rel="stylesheet" href="{{ $assetPrefix }}vendor/sweetalert2.min.css">
<style>
    .navigation-link { display: block; padding: 7px 9px; border: 1px solid var(--line); border-radius: 8px; background: #fff; color: var(--muted); font-size: 13px; font-weight: 700; text-decoration: none; }
    .navigation-link:hover, .navigation-link:focus-visible { border-color: var(--primary); color: var(--primary); }
    .navigation-link.active { border-color: var(--primary); background: var(--primary); color: #fff; }
    .topbar { position: sticky; top: 0; z-index: 60; background: var(--canvas); }
    .navigation { position: sticky; top: 82px; align-self: start; max-height: calc(100vh - 100px); overflow-y: auto; z-index: 50; }
    .ceo-toast { position: fixed; z-index: 90; right: 18px; bottom: 18px; max-width: min(460px, calc(100vw - 36px)); padding: 14px 18px; border-radius: 10px; background: var(--primary-dark); color: #fff; font-size: 14px; box-shadow: 0 8px 24px rgb(22 53 47 / 25%); }
    .ceo-toast.error { background: var(--danger); }
    .ceo-setter-shortcut { position: fixed; left: 20px; bottom: 20px; z-index: 80; display: grid; width: 52px; height: 52px; place-items: center; border: 0; border-radius: 50%; background: var(--primary); color: #fff; box-shadow: 0 8px 24px rgb(22 53 47 / 28%); text-decoration: none; }
    .ceo-setter-shortcut:hover, .ceo-setter-shortcut:focus-visible { background: var(--primary-dark); color: #fff; transform: translateY(-2px); }
    .ceo-setter-shortcut svg { width: 25px; height: 25px; }

    /* Consistent, professional button sizing */
    #ceo-content .button, .setter-dialog .button { display: inline-flex; align-items: center; justify-content: center; gap: 8px; min-height: 42px; min-width: 130px; padding: 0 20px; border-radius: 10px; font-size: 14px; font-weight: 700; line-height: 1; cursor: pointer; transition: background .15s, border-color .15s, color .15s, opacity .15s; }
    #ceo-content .button:disabled, .setter-dialog .button:disabled { opacity: .55; cursor: not-allowed; }
    #ceo-content .button-soft, .setter-dialog .button-soft, .setter-dialog .button-quiet { border: 1px solid var(--line); background: #fff; color: var(--primary); }
    #ceo-content .button-soft:hover, .setter-dialog .button-soft:hover, .setter-dialog .button-quiet:hover { border-color: var(--primary); }
    #ceo-content .button svg { width: 16px; height: 16px; }

    /* Dashboard preview (used inside the customization modal) */
    .customization-dashboard-preview { position: relative; height: 300px; overflow: hidden; border: 1px solid var(--line); border-radius: 14px; background: #edf1f5; transition: background .2s; }
    .customization-dashboard-preview.dark { background: #202833; color: #fff; }
    .customization-dashboard-preview-map { position: absolute; inset: 0; background-image: linear-gradient(28deg, transparent 48%, rgb(160 173 188 / 42%) 49%, rgb(160 173 188 / 42%) 51%, transparent 52%), linear-gradient(145deg, transparent 48%, rgb(160 173 188 / 28%) 49%, rgb(160 173 188 / 28%) 51%, transparent 52%); background-size: 52px 52px, 70px 70px; }
    .customization-dashboard-preview.dark .customization-dashboard-preview-map { background-image: linear-gradient(28deg, transparent 48%, rgb(101 119 139 / 36%) 49%, rgb(101 119 139 / 36%) 51%, transparent 52%), linear-gradient(145deg, transparent 48%, rgb(101 119 139 / 24%) 49%, rgb(101 119 139 / 24%) 51%, transparent 52%); }
    .customization-dashboard-preview-bar { position: absolute; top: 12px; left: 12px; right: 12px; height: 36px; display: flex; align-items: center; justify-content: space-between; padding: 0 12px; border-radius: 9px; background: rgb(255 255 255 / 92%); color: #1b2633; font-size: 11px; font-weight: 800; box-shadow: 0 4px 12px rgb(22 53 47 / 10%); }
    .customization-dashboard-preview.dark .customization-dashboard-preview-bar { background: rgb(18 24 32 / 92%); color: #fff; }
    .customization-dashboard-preview-marker { position: absolute; left: 46%; top: 44%; width: 46px; height: 46px; transform: translate(-50%, -50%); display: grid; place-items: center; }
    .customization-dashboard-preview-marker img { width: 46px; height: 46px; object-fit: contain; }
    .customization-dashboard-preview-marker-default { width: 28px; height: 28px; border: 6px solid currentColor; border-radius: 50% 50% 50% 4px; transform: rotate(-45deg); background: #fff; }
    .customization-dashboard-preview-card { position: absolute; left: 12px; right: 12px; bottom: 12px; padding: 11px 12px 12px; border-radius: 11px; background: rgb(255 255 255 / 94%); color: #1b2633; box-shadow: 0 6px 16px rgb(22 53 47 / 14%); }
    .customization-dashboard-preview.dark .customization-dashboard-preview-card { background: rgb(18 24 32 / 94%); color: #fff; }
    .customization-dashboard-preview-card span { display: block; font-size: 10px; font-weight: 700; opacity: .65; }
    .customization-dashboard-preview-card strong { display: block; margin: 3px 0 9px; font-size: 13px; }
    .customization-dashboard-preview-action { display: grid; place-items: center; height: 28px; border-radius: 8px; color: #fff; font-size: 11px; font-weight: 800; transition: background .2s; }

    /* Pull the content up: tighter page heading and less space above the cards */
    #workspace { row-gap: 10px; }
    #workspace .welcome-row { margin: 0; padding-top: 0; padding-bottom: 0; }
    #workspace .welcome-row .eyebrow { margin: 0 0 2px; }
    #workspace .welcome-row h1 { margin: 0; font-size: clamp(26px, 3vw, 30px); line-height: 1.15; }
    #workspace .navigation, #workspace .module-content { margin-top: 0; padding-top: 0; }

    /* Setter layout */
    .setter-stack { display: grid; gap: 12px; width: 100%; max-width: 680px; margin-left: auto; }
    .setter-card-compact .setter-card-header { flex-wrap: nowrap; gap: 24px; }
    .setter-card-compact .setter-header-actions { flex: none; }
    .setter-card { padding: 24px; }
    .setter-card-compact { padding: 14px 18px; }
    .setter-card-compact .setter-card-header h3 { font-size: 16px; }
    .setter-card-compact .setter-card-meta { margin-top: 6px; }
    .setter-card-header { display: flex; flex-wrap: wrap; align-items: flex-start; justify-content: space-between; gap: 12px; margin-bottom: 20px; padding-bottom: 16px; border-bottom: 1px solid var(--line); }
    .setter-card-compact .setter-card-header { margin: 0; padding: 0; border: 0; align-items: center; }
    .setter-card-header h3 { margin: 0 0 4px; font-size: 18px; }
    .setter-card-header p { margin: 0; max-width: 560px; font-size: 14px; color: var(--muted); }
    .setter-card-meta { display: inline-block; margin-top: 10px; padding: 3px 10px; border: 1px solid var(--line); border-radius: 999px; background: var(--canvas); color: var(--muted); font-size: 12px; font-weight: 700; }
    .setter-header-actions { display: flex; flex-wrap: wrap; align-items: center; gap: 10px; }
    .commission-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(220px, 1fr)); gap: 10px; }
    .commission-field { display: grid; gap: 8px; padding: 10px 12px; border: 1px solid var(--line); border-radius: 12px; background: #fff; }
    .commission-field-heading { display: flex; align-items: center; justify-content: space-between; gap: 8px; }
    .commission-field-heading > span { font-size: 13px; font-weight: 700; color: var(--ink); }
    .setter-row-actions { display: flex; flex-wrap: wrap; align-items: center; gap: 6px; }
    .setter-row-actions .button { min-width: 0 !important; min-height: 34px !important; padding: 0 12px !important; }
    .setter-row-actions .button-danger { border-color: #e4b7b7; color: var(--danger); }
    .setter-row-actions .button-danger:hover:not(:disabled) { border-color: var(--danger); background: #fff5f5; }
    .setter-swal-field { display: grid; gap: 6px; margin: 0 0 12px; color: var(--ink); font-size: 13px; font-weight: 700; text-align: left; }
    .setter-swal-field input, .setter-swal-field select { width: 100%; min-height: 42px; padding: 8px 10px; border: 1px solid var(--line); border-radius: 8px; background: #fff; color: var(--ink); font: inherit; }
    .commission-input { display: flex; align-items: stretch; overflow: hidden; border: 1px solid var(--line); border-radius: 8px; background: #fff; }
    .commission-input:focus-within { border-color: var(--primary); box-shadow: 0 0 0 3px rgb(22 53 47 / 12%); }
    .commission-input b { display: grid; place-items: center; padding: 0 12px; background: var(--canvas); color: var(--muted); font-size: 12px; letter-spacing: .04em; }
    .commission-input input, .setter-dialog .commission-input input, .setter-dialog .commission-input input:focus { flex: 1; min-width: 0; height: 40px; padding: 0 12px; border: 0; outline: 0; box-shadow: none; background: transparent; font-size: 15px; font-weight: 700; text-align: right; }
    .commission-input input[type="number"] { -moz-appearance: textfield; appearance: textfield; }
    .commission-input input[type="number"]::-webkit-outer-spin-button,
    .commission-input input[type="number"]::-webkit-inner-spin-button { -webkit-appearance: none; margin: 0; }
    .setter-actions { display: flex; flex-wrap: wrap; justify-content: flex-end; gap: 12px; margin-top: 24px; padding-top: 20px; border-top: 1px solid var(--line); }
    .setter-hint { margin: 0 auto 0 0; align-self: center; font-size: 13px; color: var(--muted); }

    /* Dialogs (form dialogs and archive dialogs) */
    .setter-dialog { width: min(440px, calc(100vw - 32px)); max-height: 88vh; padding: 28px; border: 1px solid var(--line); border-radius: 18px; background: var(--surface, #fff); color: var(--ink); box-shadow: 0 24px 80px rgb(22 53 47 / 25%); }
    .setter-dialog::backdrop { background: rgb(10 25 23 / 58%); }
    .setter-dialog h2 { margin: 0 0 6px; font-size: 20px; }
    .setter-dialog label { display: grid; gap: 6px; margin-top: 18px; font-size: 13px; font-weight: 700; }
    .setter-dialog input { height: 42px; padding: 0 12px; border: 1px solid var(--line); border-radius: 8px; font-size: 14px; }
    .setter-dialog input:focus { border-color: var(--primary); outline: 0; box-shadow: 0 0 0 3px rgb(22 53 47 / 12%); }
    .setter-dialog .form-actions { display: flex; justify-content: flex-end; gap: 12px; margin-top: 24px; }
    .setter-dialog-error { margin: 0 0 14px; padding: 10px 12px; border-radius: 8px; background: #fff5f5; color: var(--danger); font-size: 13px; font-weight: 600; }
    .setter-dialog .form-actions + .setter-dialog-error { margin-top: 14px; }
    .setter-dialog-error[hidden] { display: none; }

    .setter-dialog-wide { width: min(860px, calc(100vw - 32px)); padding: 0; overflow: auto; }
    .setter-dialog-head { position: sticky; top: 0; z-index: 1; display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 18px 24px; border-bottom: 1px solid var(--line); background: var(--surface, #fff); }
    .setter-dialog-head h2 { margin: 0; font-size: 18px; }
    .setter-dialog-close { padding: 2px 10px; border: 0; background: none; color: var(--ink); font-size: 24px; line-height: 1; cursor: pointer; }
    .setter-dialog-close:hover { color: var(--primary); }
    .setter-dialog-body { padding: 20px 24px 24px; }

    /* ---------- Shared "workbench" modal (customization, commission, top-up accounts) ---------- */
    .cz-dialog { max-height: 92vh; overflow: hidden; }
    .cz-dialog[open] { display: flex; flex-direction: column; }
    .cz-dialog > form { display: flex; flex: 1; flex-direction: column; min-height: 0; }
    .cz-dialog .setter-dialog-head { position: static; padding: 12px 18px; }
    #customization-dialog { width: min(760px, calc(100vw - 32px)); }
    #commission-dialog { width: min(580px, calc(100vw - 32px)); }
    #accounts-dialog { width: min(720px, calc(100vw - 32px)); }
    .cz-title { display: flex; align-items: center; gap: 12px; }
    .cz-title-icon { display: grid; flex: none; width: 34px; height: 34px; place-items: center; border-radius: 11px; background: var(--primary); color: #fff; }
    .cz-title-icon svg { width: 18px; height: 18px; }
    .cz-title h2 { margin: 0; font-size: 18px; }
    .cz-title p { margin: 2px 0 0; font-size: 13px; color: var(--muted); }
    .cz-body { flex: 1; min-height: 0; overflow-y: auto; padding: 14px 18px 4px; background: var(--canvas); }
    .cz-body > :last-child { margin-bottom: 12px; }
    .cz-foot { display: flex; flex-wrap: wrap; align-items: center; justify-content: flex-end; gap: 10px; padding: 10px 18px; border-top: 1px solid var(--line); background: var(--surface, #fff); }
    .cz-foot-hint { margin: 0 auto 0 0; font-size: 13px; color: var(--muted); }
    .cz-toolbar { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 10px; margin-bottom: 12px; }
    .cz-toolbar-text { margin: 0; max-width: 420px; font-size: 13px; color: var(--muted); }
    .cz-notice { margin: 0 0 14px; padding: 10px 12px; border: 1px solid #cfe5d6; border-radius: 10px; background: #eef7f1; color: var(--primary-dark); font-size: 13px; font-weight: 700; }
    .cz-notice[hidden] { display: none; }
    .cz-panel { overflow: auto; border: 1px solid var(--line); border-radius: 14px; background: #fff; }
    .cz-panel .table-wrap { margin: 0; }

    .cz-tabs { display: inline-flex; gap: 4px; padding: 4px; border: 1px solid var(--line); border-radius: 12px; background: #fff; }
    .cz-tab { display: inline-flex; align-items: center; gap: 8px; min-width: 120px; min-height: 38px; padding: 0 16px; justify-content: center; border: 0; border-radius: 9px; background: transparent; color: var(--muted); font: inherit; font-size: 14px; font-weight: 700; cursor: pointer; transition: background .15s, color .15s; }
    .cz-tab:hover { color: var(--primary); }
    .cz-tab[aria-selected="true"] { background: var(--primary); color: #fff; }
    .cz-tab-dot { width: 10px; height: 10px; border-radius: 50%; background: var(--dot, #1D63D8); box-shadow: 0 0 0 2px #fff; }
    .cz-layout { display: grid; grid-template-columns: minmax(0, 1.05fr) minmax(0, 1fr); gap: 14px; margin-top: 12px; align-items: start; }
    .cz-controls { display: grid; gap: 10px; }
    .cz-section { padding: 12px 14px; border: 1px solid var(--line); border-radius: 14px; background: #fff; }
    .cz-section-head { display: flex; align-items: baseline; justify-content: space-between; gap: 10px; margin-bottom: 12px; }
    .cz-section-head strong { font-size: 14px; }
    .cz-section-head span { font-size: 12px; color: var(--muted); }
    .cz-swatches { display: grid; grid-template-columns: repeat(6, 1fr); gap: 10px; }
    .cz-swatch { position: relative; display: grid; aspect-ratio: 1; width: 100%; max-width: 44px; padding: 0; place-items: center; border: 3px solid #fff; border-radius: 50%; box-shadow: 0 0 0 1px var(--line); color: #fff; cursor: pointer; transition: transform .12s, box-shadow .12s; }
    .cz-swatch:hover { transform: scale(1.08); }
    .cz-swatch:focus-visible { outline: 2px solid var(--primary); outline-offset: 3px; }
    .cz-swatch svg { width: 16px; height: 16px; opacity: 0; transform: scale(.5); transition: opacity .12s, transform .12s; }
    .cz-swatch.selected { box-shadow: 0 0 0 2px var(--ink); }
    .cz-swatch.selected svg { opacity: 1; transform: scale(1); }
    .cz-custom { display: flex; align-items: center; gap: 12px; margin-top: 14px; padding-top: 14px; border-top: 1px dashed var(--line); }
    .setter-dialog .cz-custom { margin-top: 14px; display: flex; }
    .cz-custom input[type="color"] { width: 42px; height: 42px; padding: 3px; border: 1px solid var(--line); border-radius: 10px; background: #fff; cursor: pointer; }
    .cz-custom input[type="color"].selected { border-color: var(--ink); box-shadow: 0 0 0 2px var(--ink); }
    .cz-custom-text { display: grid; gap: 2px; font-size: 13px; }
    .cz-custom-text strong { font-size: 13px; }
    .cz-custom-text code { color: var(--muted); font-size: 12px; }
    .cz-modes { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
    .cz-mode { display: grid; gap: 4px; justify-items: center; padding: 10px 6px 9px; border: 1px solid var(--line); border-radius: 11px; background: #fff; color: var(--ink); font: inherit; font-size: 13px; font-weight: 700; cursor: pointer; transition: border-color .15s, background .15s; }
    .cz-mode:hover { border-color: var(--primary); }
    .cz-mode[aria-pressed="true"] { border-color: var(--primary); background: var(--primary); color: #fff; }
    .cz-mode-chip { display: block; width: 34px; height: 22px; border: 1px solid rgb(0 0 0 / 15%); border-radius: 6px; }
    .cz-mode-chip.light { background: linear-gradient(#fff 0 35%, #e8edf2 35%); }
    .cz-mode-chip.dark { background: linear-gradient(#2a3441 0 35%, #1a212b 35%); }
    .cz-mode-chip.auto { background: linear-gradient(90deg, #f4f6f9 50%, #1f2833 50%); }
    .cz-mode small { font-size: 11px; font-weight: 600; opacity: .7; }
    .cz-drop { display: flex; align-items: center; gap: 14px; margin: 0; padding: 12px; border: 1.5px dashed var(--line); border-radius: 12px; background: var(--canvas); cursor: pointer; transition: border-color .15s, background .15s; }
    .setter-dialog .cz-drop { display: flex; margin-top: 0; gap: 14px; }
    .cz-drop:hover, .cz-drop:focus-within { border-color: var(--primary); background: #fff; }
    .cz-drop input { position: absolute; width: 1px; height: 1px; padding: 0; border: 0; opacity: 0; overflow: hidden; clip: rect(0 0 0 0); }
    .cz-drop-preview { display: grid; flex: none; width: 64px; height: 64px; place-items: center; overflow: hidden; border: 1px solid var(--line); border-radius: 12px; background: #fff; }
    .cz-drop-preview img { width: 100%; height: 100%; object-fit: contain; }
    .cz-drop-preview span { font-size: 11px; font-weight: 700; color: var(--muted); }
    .cz-drop-text { display: grid; gap: 3px; font-size: 13px; }
    .cz-drop-text strong { font-size: 13px; color: var(--primary); }
    .cz-drop-text span { font-size: 12px; font-weight: 500; color: var(--muted); }
    .cz-marker-reset { margin-top: 10px; min-height: 34px !important; min-width: 0 !important; padding: 0 12px !important; font-size: 13px !important; }
    .cz-preview-col { position: sticky; top: 0; display: grid; gap: 10px; }
    .cz-preview-col .cz-caption { display: flex; align-items: center; justify-content: space-between; font-size: 13px; font-weight: 700; }
    .cz-preview-col .cz-caption span { font-size: 12px; font-weight: 600; color: var(--muted); }
    @media (max-width: 760px) {
        .cz-layout { grid-template-columns: 1fr; }
        .cz-preview-col { position: static; order: -1; }
        .cz-body { padding: 12px 12px 4px; }
        .cz-dialog .setter-dialog-head, .cz-foot { padding-left: 12px; padding-right: 12px; }
        .cz-tabs { display: flex; }
        .cz-tab { flex: 1; min-width: 0; }
        .cz-foot .button { flex: 1 1 100%; }
        .cz-foot-hint { flex: 1 1 100%; }
        .cz-toolbar .setter-header-actions { width: 100%; }
        .cz-toolbar .setter-header-actions .button { flex: 1 1 auto; }
    }
    @media (prefers-reduced-motion: reduce) {
        .cz-swatch, .cz-swatch svg, .customization-dashboard-preview, .customization-dashboard-preview-action { transition: none; }
    }

    @media (max-width: 760px) {
        .setter-card-compact .setter-card-header { flex-wrap: wrap; }
        .setter-stack { max-width: none; margin-left: 0; }
        #workspace { grid-template-columns: 1fr; grid-template-areas: "header" "nav" "main"; }
        .topbar { top: 0; }
        .navigation { position: sticky; top: 70px; flex-direction: row; max-height: none; overflow-x: auto; overflow-y: hidden; border-right: 0; background: var(--canvas); }
        .navigation-link { flex: 0 0 auto; }
        .setter-card { padding: 18px; }
        .setter-actions .button, .setter-dialog .form-actions .button { flex: 1 1 100%; }
        .setter-hint { flex: 1 1 100%; }
    }
</style>
</head>
<body>
<div class="shell">
    <header class="topbar">
        <a class="brand" href="{{ $assetPrefix }}index">
            <span class="brand-mark">IBS</span>
            <span>IBS-RIDES<small>Administration portal</small></span>
        </a>
        <div class="account-area">
            <span id="ceo-user">Loading account…</span>
            <span class="badge">CEO</span>
            <button class="button button-quiet" id="ceo-sign-out" type="button">Sign out</button>
        </div>
    </header>
    <main id="workspace">
        <section class="welcome-row">
            <div><p class="eyebrow">CEO portal</p><h1>Setter</h1></div>
        </section>
        <nav class="navigation" aria-label="CEO pages">
            <a class="navigation-link" href="../CEO/dashboard">Dashboard</a>
            <a class="navigation-link" href="../CEO/accounts">Accounts</a>
            <a class="navigation-link" href="../CEO/reports">Reports</a>
            <a class="navigation-link active" href="../CEO/setter">Setter</a>
            <a class="navigation-link" href="../CEO/top-up">Top-up</a>
            <a class="navigation-link" href="../CEO/transactions">Transactions</a>
        </nav>
        <section id="ceo-content" class="module-content">
            <p class="empty">Loading commission settings…</p>
        </section>
    </main>
</div>
<a class="ceo-setter-shortcut" href="/admin/CEO/setter" aria-label="Open Setter" title="Setter">
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 8.5a3.5 3.5 0 1 0 0 7 3.5 3.5 0 0 0 0-7Z"/><path d="m19.4 15 .1.1a1.8 1.8 0 0 1-2.5 2.5l-.1-.1a1.8 1.8 0 0 0-3 .8v.2a1.8 1.8 0 0 1-3.6 0v-.2a1.8 1.8 0 0 0-3-.8l-.1.1a1.8 1.8 0 0 1-2.5-2.5l.1-.1a1.8 1.8 0 0 0-.8-3h-.2a1.8 1.8 0 0 1 0-3.6h.2a1.8 1.8 0 0 0 .8-3l-.1-.1a1.8 1.8 0 0 1 2.5-2.5l.1.1a1.8 1.8 0 0 0 3-.8v-.2a1.8 1.8 0 0 1 3.6 0v.2a1.8 1.8 0 0 0 3 .8l.1-.1a1.8 1.8 0 0 1 2.5 2.5l-.1.1a1.8 1.8 0 0 0 .8 3h.2a1.8 1.8 0 0 1 0 3.6h-.2a1.8 1.8 0 0 0-.8 3Z"/></svg>
</a>

<!-- Dashboard customization -->
<dialog id="customization-dialog" class="setter-dialog setter-dialog-wide cz-dialog" data-backdrop-close aria-labelledby="customization-title">
    <div class="setter-dialog-head">
        <div class="cz-title">
            <span class="cz-title-icon" aria-hidden="true">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3a9 9 0 1 0 0 18c1.1 0 2-.9 2-2 0-.5-.2-1-.5-1.3-.3-.4-.5-.8-.5-1.3 0-1.1.9-2 2-2h2.4A3.6 3.6 0 0 0 21 11C21 6.6 17 3 12 3Z"/><circle cx="7.5" cy="11" r="1"/><circle cx="10.5" cy="7" r="1"/><circle cx="15" cy="7.5" r="1"/></svg>
            </span>
            <div>
                <h2 id="customization-title">Dashboard customization</h2>
                <p>Choose how the Rider and Commuter dashboards look.</p>
            </div>
        </div>
        <button class="setter-dialog-close" type="button" data-close-dialog aria-label="Close">&times;</button>
    </div>
    <div class="cz-body">
        <div class="cz-tabs" id="customization-tabs" role="tablist" aria-label="Dashboard"></div>
        <div id="customization-preview"></div>
    </div>
    <div class="cz-foot">
        <p class="cz-foot-hint">Changes apply to both apps after you save.</p>
        <button class="button button-soft" id="customization-reset" type="button">Reset both</button>
        <button class="button button-primary" id="customization-save" type="button">Save customization</button>
    </div>
</dialog>

<!-- Commission per ride -->
<dialog id="commission-dialog" class="setter-dialog setter-dialog-wide cz-dialog" aria-labelledby="commission-title">
    <form id="commission-form">
        <div class="setter-dialog-head">
            <div class="cz-title">
                <span class="cz-title-icon" aria-hidden="true">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="6" width="18" height="12" rx="2"/><circle cx="12" cy="12" r="2.6"/><path d="M6.5 9.5v.01M17.5 14.5v.01"/></svg>
                </span>
                <div>
                    <h2 id="commission-title">Commission per ride</h2>
                    <p>Both the Rider and Commuter are charged this amount when a ride is accepted.</p>
                </div>
            </div>
            <button class="setter-dialog-close" type="button" data-close-dialog aria-label="Close">&times;</button>
        </div>
        <div class="cz-body">
            <div class="cz-toolbar">
                <p class="cz-toolbar-text">Set the amount charged for each vehicle type.</p>
                <div class="setter-header-actions">
                    <button class="button button-soft" id="commission-archive-open" type="button">Currently set</button>
                    <button class="button button-soft" id="vehicle-type-open" type="button">+ Add vehicle type</button>
                </div>
            </div>
            <p class="cz-notice" id="commission-notice" role="status" hidden></p>
            <p class="setter-dialog-error" role="alert" hidden></p>
            <div class="commission-grid" id="commission-grid"></div>
        </div>
        <div class="cz-foot">
            <p class="cz-foot-hint">Changes apply to rides accepted after saving.</p>
            <button class="button button-soft" id="commission-reset" type="button">Reset</button>
            <button class="button button-primary" id="commission-save" type="submit">Save commission</button>
        </div>
    </form>
</dialog>

<!-- Top-up receive accounts -->
<dialog id="accounts-dialog" class="setter-dialog setter-dialog-wide cz-dialog" data-backdrop-close aria-labelledby="accounts-title">
    <div class="setter-dialog-head">
        <div class="cz-title">
            <span class="cz-title-icon" aria-hidden="true">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M3 10 12 4l9 6"/><path d="M5 10v7M9.5 10v7M14.5 10v7M19 10v7"/><path d="M3 20h18"/></svg>
            </span>
            <div>
                <h2 id="accounts-title">Top-up receive accounts</h2>
                <p>Accounts saved here appear in the Rider and Commuter top-up forms.</p>
            </div>
        </div>
        <button class="setter-dialog-close" type="button" data-close-dialog aria-label="Close">&times;</button>
    </div>
    <div class="cz-body">
        <div class="cz-toolbar">
            <p class="cz-toolbar-text">Deactivating an account hides it from new top-ups. Existing requests are kept.</p>
            <div class="setter-header-actions">
                <button class="button button-soft" id="account-add-open" type="button">+ Add account</button>
            </div>
        </div>
        <p class="cz-notice" id="accounts-notice" role="status" hidden></p>
        <div class="cz-panel" id="accounts-body"></div>
    </div>
    <div class="cz-foot">
        <button class="button button-soft" type="button" data-close-dialog>Close</button>
    </div>
</dialog>

<!-- Add vehicle type -->
<dialog id="vehicle-type-dialog" class="account-create-dialog setter-dialog" aria-labelledby="vehicle-type-title">
    <form id="vehicle-type-form">
        <h2 id="vehicle-type-title">Add vehicle type</h2>
        <p class="muted">New types start with a commission of PHP 0.00 per ride. You can update it afterwards.</p>
        <label>Vehicle type name
            <input name="name" maxlength="80" required autocomplete="off" placeholder="E-Bike">
        </label>
        <p class="setter-dialog-error" role="alert" hidden></p>
        <div class="form-actions">
            <button class="button button-quiet" id="vehicle-type-cancel" type="button">Cancel</button>
            <button class="button button-primary" type="submit">Add vehicle type</button>
        </div>
    </form>
</dialog>

<!-- Add top-up receive account -->
<dialog id="account-add-dialog" class="account-create-dialog setter-dialog" aria-labelledby="account-add-title">
    <form id="account-add-form">
        <h2 id="account-add-title">Add top-up account</h2>
        <p class="muted">Accounts saved here appear in the Rider and Commuter top-up forms.</p>
        <label>Bank / service name
            <input name="name" maxlength="80" required autocomplete="off" placeholder="e.g. BDO or GCash">
        </label>
        <label>Account holder
            <input name="account_name" maxlength="160" required autocomplete="off" placeholder="Account holder">
        </label>
        <label>Account number
            <input name="account_number" maxlength="11" minlength="11" pattern="[0-9]{11}" inputmode="numeric" required autocomplete="off" placeholder="11-digit account number" title="Enter exactly 11 digits">
        </label>
        <p class="setter-dialog-error" role="alert" hidden></p>
        <div class="form-actions">
            <button class="button button-quiet" id="account-add-cancel" type="button">Cancel</button>
            <button class="button button-primary" type="submit">Add account</button>
        </div>
    </form>
</dialog>

<!-- Commission: currently set -->
<dialog id="commission-archive-dialog" class="setter-dialog setter-dialog-wide" data-backdrop-close aria-labelledby="commission-archive-title">
    <div class="setter-dialog-head">
        <h2 id="commission-archive-title">Currently set</h2>
        <button class="setter-dialog-close" type="button" data-close-dialog aria-label="Close">&times;</button>
    </div>
    <div class="setter-dialog-body" id="commission-archive-body"></div>
</dialog>

<div class="ceo-toast" id="ceo-toast" role="status" hidden></div>
<script src="{{ $assetPrefix }}vendor/sweetalert2.all.min.js"></script>
<script nonce="{{ request()->attributes->get('cspNonce') }}">
(() => {
    'use strict';
    const tokenKey = 'ibs-token';
    const token = sessionStorage.getItem(tokenKey);
    const adminRoot = new URL('../', window.location.href);
    const apiRoot = new URL('../api/', adminRoot);
    const content = document.getElementById('ceo-content');
    const toast = document.getElementById('ceo-toast');
    const vehicleTypeDialog = document.getElementById('vehicle-type-dialog');
    const vehicleTypeForm = document.getElementById('vehicle-type-form');
    const accountAddDialog = document.getElementById('account-add-dialog');
    const accountAddForm = document.getElementById('account-add-form');
    const commissionDialog = document.getElementById('commission-dialog');
    const commissionForm = document.getElementById('commission-form');
    const commissionGrid = document.getElementById('commission-grid');
    const commissionNotice = document.getElementById('commission-notice');
    const commissionReset = document.getElementById('commission-reset');
    const commissionSave = document.getElementById('commission-save');
    const commissionArchiveDialog = document.getElementById('commission-archive-dialog');
    const commissionArchiveBody = document.getElementById('commission-archive-body');
    const accountsDialog = document.getElementById('accounts-dialog');
    const accountsBody = document.getElementById('accounts-body');
    const accountsNotice = document.getElementById('accounts-notice');
    const customizationDialog = document.getElementById('customization-dialog');
    const customizationPreview = document.getElementById('customization-preview');
    const customizationTabs = document.getElementById('customization-tabs');
    let timer;

    function msg(text, error = false) {
        toast.textContent = text;
        toast.classList.toggle('error', error);
        toast.hidden = false;
        clearTimeout(timer);
        timer = setTimeout(() => { toast.hidden = true; }, 6000);
    }

    /* Errors inside an open dialog are shown in the dialog, because a toast would sit behind it. */
    function dialogError(form, message) {
        const box = form.querySelector('.setter-dialog-error');
        if (!box) { if (message) msg(message, true); return; }
        box.textContent = message || '';
        box.hidden = !message;
    }

    /* Success messages inside a modal, for the same reason. */
    function flashNotice(node, text) {
        node.textContent = text;
        node.hidden = false;
        clearTimeout(node._timer);
        node._timer = setTimeout(() => { node.hidden = true; }, 6000);
    }

    function openFormDialog(dialog, form) {
        dialogError(form, '');
        dialog.showModal();
        const first = form.querySelector('input');
        if (first) first.focus();
    }

    /*
     * SweetAlert pop-ups cannot appear above an open <dialog>, so the modal
     * is closed while the pop-up runs and opened again afterwards.
     */
    async function runOutside(dialog, action) {
        dialog.close();
        try { await action(); }
        finally { dialog.showModal(); }
    }

    async function request(path, options = {}) {
        const headers = new Headers(options.headers || {});
        headers.set('Accept', 'application/json');
        if (token) headers.set('Authorization', `Bearer ${token}`);
        if (options.body && !(options.body instanceof FormData)) {
            headers.set('Content-Type', 'application/json');
            options.body = JSON.stringify(options.body);
        }
        const response = await fetch(new URL(path, apiRoot), {...options, headers});
        let data;
        try { data = await response.json(); }
        catch {
            const error = new Error(`Unreadable server response (${response.status}).`);
            error.status = response.status;
            throw error;
        }
        if (!response.ok) {
            const error = new Error(data.message || data.error || `Request failed (${response.status}).`);
            error.status = response.status;
            throw error;
        }
        return data;
    }

    function el(tag, text, className) {
        const node = document.createElement(tag);
        if (text !== undefined) node.textContent = String(text);
        if (className) node.className = className;
        return node;
    }

    function table(headers, rows) {
        const wrap = el('div', undefined, 'table-wrap');
        const tableNode = document.createElement('table');
        const head = document.createElement('thead');
        const headRow = document.createElement('tr');
        headers.forEach(label => headRow.append(el('th', label)));
        head.append(headRow);
        const body = document.createElement('tbody');
        if (!rows.length) {
            const row = document.createElement('tr');
            const cell = el('td', 'No records found.');
            cell.colSpan = headers.length;
            row.append(cell);
            body.append(row);
        } else {
            rows.forEach(values => {
                const row = document.createElement('tr');
                values.forEach(value => {
                    const cell = el('td');
                    if (value instanceof Node) cell.append(value);
                    else cell.textContent = value === null || value === undefined || value === '' ? '—' : String(value);
                    row.append(cell);
                });
                body.append(row);
            });
        }
        tableNode.append(head, body);
        wrap.append(tableNode);
        return wrap;
    }

    function money(amount, currency) {
        const number = Number(amount);
        return `${currency || 'PHP'} ${Number.isFinite(number) ? number.toFixed(2) : '0.00'}`;
    }

    const ACCOUNT_NUMBER_PATTERN = /^\d{11}$/;
    const ACCOUNT_NUMBER_MESSAGE = 'Account number must be exactly 11 digits.';
    const digitsOnly = value => String(value ?? '').replace(/\D/g, '').slice(0, 11);

    function escapeHtml(value) {
        return String(value ?? '').replace(/[&<>"']/g, character => ({
            '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
        })[character]);
    }

    async function editVehicleType(name) {
        const result = await Swal.fire({
            title: 'Edit vehicle type',
            input: 'text',
            inputValue: name,
            inputAttributes: {maxlength: 80, autocapitalize: 'words'},
            showCancelButton: true,
            confirmButtonText: 'Save changes',
            inputValidator: value => value.trim() ? undefined : 'Enter a vehicle type name.',
        });
        if (!result.isConfirmed) return;

        try {
            const newName = result.value.trim();
            await request('admin/vehicle-types/update.php', {
                method: 'POST',
                body: {name, new_name: newName},
            });
            await Swal.fire({icon: 'success', title: 'Vehicle type updated', text: `${name} is now ${newName}.`});
            await load({keepEdits: true});
        } catch (error) {
            await Swal.fire({icon: 'error', title: 'Could not update vehicle type', text: error.message});
        }
    }

    async function deleteVehicleType(name) {
        const result = await Swal.fire({
            icon: 'warning',
            title: 'Delete vehicle type?',
            text: `Remove ${name}? A type already used by a vehicle, application, or point history cannot be deleted.`,
            showCancelButton: true,
            confirmButtonText: 'Delete type',
            cancelButtonText: 'Keep type',
            confirmButtonColor: '#b42318',
        });
        if (!result.isConfirmed) return;

        try {
            await request('admin/vehicle-types/delete.php', {method: 'POST', body: {name}});
            await Swal.fire({icon: 'success', title: 'Vehicle type deleted', text: `${name} was removed.`});
            await load({keepEdits: true});
        } catch (error) {
            await Swal.fire({icon: 'error', title: 'Could not delete vehicle type', text: error.message});
        }
    }

    async function editReceiveAccount(channel) {
        const result = await Swal.fire({
            title: 'Edit top-up account',
            html: `
                <label class="setter-swal-field">Bank / service name<input id="setter-account-name" maxlength="80" value="${escapeHtml(channel.name)}"></label>
                <label class="setter-swal-field">Account holder<input id="setter-account-holder" maxlength="160" value="${escapeHtml(channel.account_name)}"></label>
                <label class="setter-swal-field">Account number<input id="setter-account-number" maxlength="11" inputmode="numeric" pattern="[0-9]{11}" placeholder="11-digit account number" value="${escapeHtml(channel.account_number)}"></label>
                <label class="setter-swal-field">Status<select id="setter-account-status"><option value="Active">Active</option><option value="Inactive">Inactive</option></select></label>
            `,
            didOpen: () => {
                const popup = Swal.getPopup();
                popup.querySelector('#setter-account-status').value = channel.status;
                const number = popup.querySelector('#setter-account-number');
                number.addEventListener('input', () => { number.value = digitsOnly(number.value); });
            },
            showCancelButton: true,
            confirmButtonText: 'Save changes',
            preConfirm: () => {
                const popup = Swal.getPopup();
                const account = {
                    name: popup.querySelector('#setter-account-name').value.trim(),
                    account_name: popup.querySelector('#setter-account-holder').value.trim(),
                    account_number: popup.querySelector('#setter-account-number').value.trim(),
                    status: popup.querySelector('#setter-account-status').value,
                };
                if (!account.name || !account.account_name || !account.account_number) {
                    Swal.showValidationMessage('Complete all account fields.');
                    return false;
                }
                if (!ACCOUNT_NUMBER_PATTERN.test(account.account_number)) {
                    Swal.showValidationMessage(ACCOUNT_NUMBER_MESSAGE);
                    return false;
                }
                return account;
            },
        });
        if (!result.isConfirmed) return;

        try {
            await request('admin/topup/channel-save.php', {
                method: 'POST',
                body: {id: Number(channel.id), ...result.value},
            });
            await Swal.fire({icon: 'success', title: 'Top-up account updated', text: `${result.value.name} was saved.`});
            await load({keepEdits: true});
        } catch (error) {
            await Swal.fire({icon: 'error', title: 'Could not update top-up account', text: error.message});
        }
    }

    async function deleteReceiveAccount(channel) {
        const result = await Swal.fire({
            icon: 'warning',
            title: 'Deactivate top-up account?',
            text: `${channel.name} will no longer appear in Rider or Commuter top-up forms. Existing requests will be preserved.`,
            showCancelButton: true,
            confirmButtonText: 'Deactivate account',
            cancelButtonText: 'Keep account',
            confirmButtonColor: '#b42318',
        });
        if (!result.isConfirmed) return;

        try {
            await request('admin/topup/channel-save.php', {
                method: 'POST',
                body: {
                    id: Number(channel.id),
                    name: channel.name,
                    account_name: channel.account_name,
                    account_number: channel.account_number,
                    status: 'Inactive',
                },
            });
            await Swal.fire({icon: 'success', title: 'Top-up account deactivated', text: `${channel.name} is hidden from new top-up forms.`});
            await load({keepEdits: true});
        } catch (error) {
            await Swal.fire({icon: 'error', title: 'Could not deactivate top-up account', text: error.message});
        }
    }

    /* ---------- Commission modal ---------- */
    let commissionRows = [];
    let commissionInitial = new Map();
    const commissionInputs = () => [...commissionGrid.querySelectorAll('input[data-vehicle-type]')];

    function refreshCommission() {
        const changed = commissionInputs().some(input => input.value !== commissionInitial.get(input.dataset.vehicleType));
        commissionSave.disabled = !changed;
        commissionReset.disabled = !changed;
    }

    function renderCommission(rows, keepEdits = false) {
        // When the list is refreshed while the modal is in use (add, rename, delete), keep unsaved amounts.
        const pending = keepEdits
            ? new Map(commissionInputs().map(input => [input.dataset.vehicleType, input.value]))
            : new Map();
        commissionRows = rows;
        commissionInitial = new Map();
        commissionGrid.replaceChildren();

        rows.forEach((row, index) => {
            const field = el('div', undefined, 'commission-field');
            const fieldHeading = el('div', undefined, 'commission-field-heading');
            fieldHeading.append(el('span', row.vehicle_type));
            const typeActions = el('div', undefined, 'setter-row-actions');
            const editType = el('button', 'Edit', 'button button-soft');
            editType.type = 'button';
            editType.addEventListener('click', () => runOutside(commissionDialog, () => editVehicleType(row.vehicle_type)));
            const deleteType = el('button', 'Delete', 'button button-danger');
            deleteType.type = 'button';
            deleteType.addEventListener('click', () => runOutside(commissionDialog, () => deleteVehicleType(row.vehicle_type)));
            typeActions.append(editType, deleteType);
            fieldHeading.append(typeActions);

            const input = document.createElement('input');
            input.type = 'number';
            input.min = '0';
            input.step = '0.01';
            input.required = true;
            input.value = row.amount || '0.00';
            input.dataset.vehicleType = row.vehicle_type;
            input.name = `commission-${index}`;
            input.setAttribute('aria-label', `${row.vehicle_type} commission per ride`);
            input.setAttribute('inputmode', 'decimal');
            commissionInitial.set(row.vehicle_type, input.value);
            if (pending.has(row.vehicle_type)) input.value = pending.get(row.vehicle_type);

            const group = el('div', undefined, 'commission-input');
            group.append(el('b', row.currency || 'PHP'), input);
            field.append(fieldHeading, group);
            commissionGrid.append(field);
        });

        if (!rows.length) {
            commissionGrid.append(el('p', 'No vehicle types yet. Add one to set its commission.', 'empty'));
        }
        refreshCommission();
    }

    function openCommission() {
        renderCommission(commissionRows, false); // discard edits left over from an earlier visit
        commissionNotice.hidden = true;
        dialogError(commissionForm, '');
        commissionDialog.showModal();
    }

    commissionForm.addEventListener('input', refreshCommission);
    commissionReset.addEventListener('click', () => {
        commissionInputs().forEach(input => { input.value = commissionInitial.get(input.dataset.vehicleType); });
        refreshCommission();
    });
    document.getElementById('commission-archive-open').addEventListener('click', () => commissionArchiveDialog.showModal());
    document.getElementById('vehicle-type-open').addEventListener('click', () => openFormDialog(vehicleTypeDialog, vehicleTypeForm));
    commissionForm.addEventListener('submit', async event => {
        event.preventDefault();
        commissionSave.disabled = true;
        dialogError(commissionForm, '');
        try {
            const commissions = commissionInputs().map(input => ({vehicle_type: input.dataset.vehicleType, amount: input.value}));
            await request('admin/commission/update.php', {method: 'POST', body: {commissions}});
        } catch (error) {
            dialogError(commissionForm, error.message);
            refreshCommission();
            return;
        }
        commissionDialog.close();
        msg('Ride commission saved.');
        try { await load(); }
        catch (error) { msg(`Setter could not refresh: ${error.message}`, true); }
    });

    /* ---------- Dashboard customization ---------- */
    const customizationSwatches = [
        ['FF1D63D8', 'Blue'], ['FF4338CA', 'Indigo'], ['FF7C3AED', 'Violet'],
        ['FFDB2777', 'Pink'], ['FFE11D48', 'Rose'], ['FFEA580C', 'Orange'],
        ['FFD97706', 'Amber'], ['FF16A34A', 'Green'], ['FF0D9488', 'Teal'],
        ['FF0891B2', 'Cyan'], ['FF0284C7', 'Sky'], ['FF475569', 'Slate'],
    ];
    const customizationRoles = [['CLP', 'Rider'], ['CLB', 'Commuter']];
    const customizationModes = [['light', 'Light', 'Always bright'], ['dark', 'Dark', 'Always dark'], ['auto', 'Auto', 'Follow device']];
    const CHECK_SVG = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m5 12.5 4.5 4.5L19 7.5"/></svg>';
    let customizationState = {};
    let customizationActiveRole = 'CLP';

    const hexToCss = hex => `#${String(hex).slice(-6)}`;
    const defaultCustomization = () => ({
        accent_hex: 'FF1D63D8', appearance: 'auto',
        marker_path: null, marker_base64: null, reset_marker: false,
        destination_marker_path: null, destination_marker_base64: null, reset_destination_marker: false,
    });

    function makeTransparentMarker(file) {
        return new Promise((resolve, reject) => {
            const image = new Image();
            const url = URL.createObjectURL(file);
            image.onload = () => {
                const maxSize = 512;
                const scale = Math.min(1, maxSize / Math.max(image.width, image.height));
                const width = Math.max(1, Math.round(image.width * scale));
                const height = Math.max(1, Math.round(image.height * scale));
                const canvas = document.createElement('canvas');
                canvas.width = width;
                canvas.height = height;
                const context = canvas.getContext('2d', {willReadFrequently: true});
                context.drawImage(image, 0, 0, width, height);

                const imageData = context.getImageData(0, 0, width, height);
                const pixels = imageData.data;
                const visited = new Uint8Array(width * height);
                const queue = new Int32Array(width * height);

                const similar = (index, red, green, blue) => {
                    const offset = index * 4;
                    if (pixels[offset + 3] === 0) return false;
                    return Math.abs(pixels[offset] - red) <= 28
                        && Math.abs(pixels[offset + 1] - green) <= 28
                        && Math.abs(pixels[offset + 2] - blue) <= 28;
                };

                const floodCorner = (startX, startY) => {
                    const start = startY * width + startX;
                    if (visited[start]) return;
                    const offset = start * 4;
                    const red = pixels[offset], green = pixels[offset + 1], blue = pixels[offset + 2];
                    let head = 0, tail = 0;
                    queue[tail++] = start;
                    visited[start] = 1;
                    while (head < tail) {
                        const index = queue[head++];
                        const x = index % width;
                        const y = Math.floor(index / width);
                        if (!similar(index, red, green, blue)) continue;
                        pixels[index * 4 + 3] = 0;
                        if (x > 0 && !visited[index - 1]) { visited[index - 1] = 1; queue[tail++] = index - 1; }
                        if (x + 1 < width && !visited[index + 1]) { visited[index + 1] = 1; queue[tail++] = index + 1; }
                        if (y > 0 && !visited[index - width]) { visited[index - width] = 1; queue[tail++] = index - width; }
                        if (y + 1 < height && !visited[index + width]) { visited[index + width] = 1; queue[tail++] = index + width; }
                    }
                };

                floodCorner(0, 0);
                floodCorner(width - 1, 0);
                floodCorner(0, height - 1);
                floodCorner(width - 1, height - 1);
                context.putImageData(imageData, 0, 0);
                canvas.toBlob(blob => {
                    URL.revokeObjectURL(url);
                    if (!blob) { reject(new Error('Could not process the marker image.')); return; }
                    const reader = new FileReader();
                    reader.onload = () => resolve(String(reader.result || ''));
                    reader.onerror = () => reject(new Error('Could not read the marker image.'));
                    reader.readAsDataURL(blob);
                }, 'image/png');
            };
            image.onerror = () => {
                URL.revokeObjectURL(url);
                reject(new Error('Could not load the marker image.'));
            };
            image.src = url;
        });
    }

    function customizationSection(title, hint) {
        const section = el('div', undefined, 'cz-section');
        const head = el('div', undefined, 'cz-section-head');
        head.append(el('strong', title));
        if (hint) head.append(el('span', hint));
        section.append(head);
        return section;
    }

    function renderCustomization(rows) {
        customizationState = {};
        (rows || []).forEach(row => {
            customizationState[row.role] = {
                ...defaultCustomization(),
                accent_hex: row.accent_hex || 'FF1D63D8',
                appearance: row.appearance || 'auto',
                marker_path: row.marker_path || null,
                destination_marker_path: row.destination_marker_path || null,
            };
        });
        customizationRoles.forEach(([role]) => {
            customizationState[role] ??= defaultCustomization();
        });
        customizationActiveRole = 'CLP';
        drawCustomization();
    }

    function drawCustomization() {
        const role = customizationActiveRole;
        const label = customizationRoles.find(([key]) => key === role)[1];
        const state = customizationState[role];

        /* Tabs */
        customizationTabs.replaceChildren();
        customizationRoles.forEach(([key, tabLabel]) => {
            const tab = el('button', undefined, 'cz-tab');
            tab.type = 'button';
            tab.setAttribute('role', 'tab');
            tab.setAttribute('aria-selected', String(key === role));
            const dot = el('span', undefined, 'cz-tab-dot');
            dot.style.setProperty('--dot', hexToCss(customizationState[key].accent_hex));
            tab.append(dot, document.createTextNode(tabLabel));
            tab.addEventListener('click', () => {
                if (key === customizationActiveRole) return;
                customizationActiveRole = key;
                drawCustomization();
            });
            customizationTabs.append(tab);
        });

        /* Live preview column */
        const previewCol = el('div', undefined, 'cz-preview-col');
        const caption = el('div', undefined, 'cz-caption');
        caption.append(el('strong', `${label} dashboard`), el('span', 'Live preview'));
        const mockup = el('div', undefined, 'customization-dashboard-preview');
        mockup.setAttribute('aria-hidden', 'true');
        mockup.append(el('div', undefined, 'customization-dashboard-preview-map'));
        const mockBar = el('div', undefined, 'customization-dashboard-preview-bar');
        mockBar.append(el('span', label), el('span', '•••'));
        const mockMarker = el('div', undefined, 'customization-dashboard-preview-marker');
        const mockCard = el('div', undefined, 'customization-dashboard-preview-card');
        const mockAction = el('div', 'Accept ride', 'customization-dashboard-preview-action');
        mockCard.append(el('span', 'Active destination'), el('strong', 'Cebu City'), mockAction);
        mockup.append(mockBar, mockMarker, mockCard);
        previewCol.append(caption, mockup);

        /* Controls */
        const controls = el('div', undefined, 'cz-controls');

        // Accent
        const accent = customizationSection('Accent color', 'Buttons, highlights and links');
        const swatchGrid = el('div', undefined, 'cz-swatches');
        const swatchButtons = [];
        customizationSwatches.forEach(([hex, name]) => {
            const button = el('button', undefined, 'cz-swatch');
            button.type = 'button';
            button.title = name;
            button.setAttribute('aria-label', `${label} accent: ${name}`);
            button.style.backgroundColor = hexToCss(hex);
            button.innerHTML = CHECK_SVG;
            button.addEventListener('click', () => {
                state.accent_hex = hex;
                syncAccent();
                updatePreview();
            });
            swatchButtons.push([hex, button]);
            swatchGrid.append(button);
        });
        const custom = el('div', undefined, 'cz-custom');
        const colorInput = document.createElement('input');
        colorInput.type = 'color';
        colorInput.setAttribute('aria-label', `${label} custom accent color`);
        colorInput.addEventListener('input', () => {
            state.accent_hex = `FF${colorInput.value.slice(1).toUpperCase()}`;
            syncAccent();
            updatePreview();
        });
        const customText = el('div', undefined, 'cz-custom-text');
        const customCode = el('code');
        customText.append(el('strong', 'Custom color'), customCode);
        custom.append(colorInput, customText);
        accent.append(swatchGrid, custom);

        const syncAccent = () => {
            const current = state.accent_hex.toUpperCase();
            let matched = false;
            swatchButtons.forEach(([hex, button]) => {
                const selected = hex === current;
                matched = matched || selected;
                button.classList.toggle('selected', selected);
                button.setAttribute('aria-pressed', String(selected));
            });
            colorInput.value = hexToCss(current).toLowerCase();
            colorInput.classList.toggle('selected', !matched);
            customCode.textContent = hexToCss(current).toUpperCase();
            const tabDot = customizationTabs.querySelector('.cz-tab[aria-selected="true"] .cz-tab-dot');
            if (tabDot) tabDot.style.setProperty('--dot', hexToCss(current));
        };

        // Appearance
        const appearance = customizationSection('Appearance', 'Light, dark or follow the device');
        const modeGrid = el('div', undefined, 'cz-modes');
        const modeButtons = [];
        customizationModes.forEach(([mode, modeLabel, modeHint]) => {
            const button = el('button', undefined, 'cz-mode');
            button.type = 'button';
            button.append(el('span', undefined, `cz-mode-chip ${mode}`), el('span', modeLabel), el('small', modeHint));
            button.addEventListener('click', () => {
                state.appearance = mode;
                syncModes();
                updatePreview();
            });
            modeButtons.push([mode, button]);
            modeGrid.append(button);
        });
        appearance.append(modeGrid);
        const syncModes = () => {
            modeButtons.forEach(([mode, button]) => button.setAttribute('aria-pressed', String(state.appearance === mode)));
        };

        // Marker
        const marker = customizationSection('Dashboard marker', 'Shown on the map for this role');
        const drop = el('label', undefined, 'cz-drop');
        const dropPreview = el('div', undefined, 'cz-drop-preview');
        const dropText = el('div', undefined, 'cz-drop-text');
        const dropTitle = el('strong', 'Upload marker');
        dropText.append(dropTitle, el('span', 'PNG, JPG or WebP, up to 2 MB'));
        const file = document.createElement('input');
        file.type = 'file';
        file.accept = 'image/jpeg,image/png,image/webp';
        file.setAttribute('aria-label', `${label} dashboard marker image`);
        drop.append(dropPreview, dropText, file);
        const resetMarker = el('button', 'Use default marker', 'button button-quiet cz-marker-reset');
        resetMarker.type = 'button';
        marker.append(drop, resetMarker);

        const markerSource = () => {
            if (state.marker_base64) return state.marker_base64;
            if (!state.reset_marker && state.marker_path) return new URL(state.marker_path, apiRoot).href;
            return null;
        };
        const syncMarker = () => {
            const source = markerSource();
            dropPreview.replaceChildren();
            if (source) {
                const image = document.createElement('img');
                image.src = source;
                image.alt = '';
                dropPreview.append(image);
            } else {
                dropPreview.append(el('span', 'Default'));
            }
            dropTitle.textContent = source ? 'Replace marker' : 'Upload marker';
            resetMarker.disabled = !source;
        };

        file.addEventListener('change', () => {
            const selected = file.files && file.files[0];
            if (!selected) return;
            if (selected.size > 2 * 1024 * 1024) {
                Swal.fire({icon: 'error', title: 'Marker too large', text: 'Choose an image no larger than 2 MB.'});
                file.value = '';
                return;
            }
            const reader = new FileReader();
            reader.onload = () => {
                state.marker_base64 = String(reader.result || '');
                state.reset_marker = false;
                syncMarker();
                updatePreview();
            };
            reader.readAsDataURL(selected);
        });
        resetMarker.addEventListener('click', () => {
            state.marker_base64 = null;
            state.reset_marker = true;
            file.value = '';
            syncMarker();
            updatePreview();
        });

        controls.append(accent, appearance, marker);

        /* Preview painter */
        function updatePreview() {
            const dark = state.appearance === 'dark'
                || (state.appearance === 'auto' && window.matchMedia('(prefers-color-scheme: dark)').matches);
            const color = hexToCss(state.accent_hex);
            mockup.classList.toggle('dark', dark);
            mockBar.style.borderLeft = `4px solid ${color}`;
            mockAction.style.background = color;
            mockMarker.replaceChildren();
            const source = markerSource();
            if (source) {
                const image = document.createElement('img');
                image.src = source;
                image.alt = '';
                mockMarker.append(image);
            } else {
                const fallback = el('div', undefined, 'customization-dashboard-preview-marker-default');
                fallback.style.color = color;
                mockMarker.append(fallback);
            }
        }

        syncAccent();
        syncModes();
        syncMarker();
        updatePreview();

        const layout = el('div', undefined, 'cz-layout');
        layout.append(controls, previewCol);
        customizationPreview.replaceChildren(layout);
    }

    document.getElementById('customization-reset').addEventListener('click', () => {
        customizationRoles.forEach(([role]) => {
            customizationState[role] = {...defaultCustomization(), reset_marker: true};
        });
        drawCustomization();
    });

    document.getElementById('customization-save').addEventListener('click', async () => {
        const save = document.getElementById('customization-save');
        save.disabled = true;
        try {
            for (const [role] of customizationRoles) {
                const state = customizationState[role];
                await request('admin/dashboard-customization/update.php', {
                    method: 'POST',
                    body: {role, accent_hex: state.accent_hex, appearance: state.appearance},
                });
                if (state.reset_marker) {
                    await request('admin/dashboard-customization/marker.php', {
                        method: 'POST',
                        body: {role, reset: true},
                    });
                } else if (state.marker_base64) {
                    await request('admin/dashboard-customization/marker.php', {
                        method: 'POST',
                        body: {role, marker_base64: state.marker_base64},
                    });
                }
            }
            customizationDialog.close();
            await Swal.fire({icon: 'success', title: 'Dashboard customization saved', text: 'Rider and Commuter dashboards will use these settings.'});
            await load();
        } catch (error) {
            // Close the modal first: SweetAlert cannot appear above an open <dialog>.
            customizationDialog.close();
            await Swal.fire({icon: 'error', title: 'Could not save customization', text: error.message});
            customizationDialog.showModal();
        } finally {
            save.disabled = false;
        }
    });

    /* ---------- Page cards ---------- */
    function summaryCard(title, description, meta, buttonLabel, onOpen) {
        const section = el('section', undefined, 'card setter-card setter-card-compact');
        const header = el('div', undefined, 'setter-card-header');
        const heading = el('div');
        heading.append(el('h3', title), el('p', description));
        if (meta) heading.append(el('span', meta, 'setter-card-meta'));
        const actions = el('div', undefined, 'setter-header-actions');
        const button = el('button', buttonLabel, 'button button-soft');
        button.type = 'button';
        button.addEventListener('click', onOpen);
        actions.append(button);
        header.append(heading, actions);
        section.append(header);
        return section;
    }

    async function load({keepEdits = false} = {}) {
        const [settings, receiveAccounts, dashboardCustomization] = await Promise.all([
            request('admin/commission.php'),
            request('admin/topup/channels.php'),
            request('admin/dashboard-customization.php'),
        ]);
        const channels = receiveAccounts.channels || [];

        /* ---------- Commission modal content ---------- */
        renderCommission(settings.commission, keepEdits);
        commissionArchiveBody.replaceChildren(
            table(
                ['Vehicle type', 'Commission per ride', 'Last change', 'Changed by'],
                settings.commission.map(row => [row.vehicle_type, money(row.amount, row.currency), row.updated_at, row.updated_by])
            )
        );

        /* ---------- Top-up accounts modal content ---------- */
        accountsBody.replaceChildren(
            table(
                ['Bank / service', 'Account holder', 'Account number', 'Status', 'Actions'],
                channels.map(channel => {
                    const rowActions = el('div', undefined, 'setter-row-actions');
                    const edit = el('button', 'Edit', 'button button-soft');
                    edit.type = 'button';
                    edit.addEventListener('click', () => runOutside(accountsDialog, () => editReceiveAccount(channel)));
                    const remove = el('button', 'Delete', 'button button-danger');
                    remove.type = 'button';
                    remove.disabled = channel.status !== 'Active';
                    remove.title = remove.disabled ? 'This account is already inactive' : 'Deactivate account';
                    remove.addEventListener('click', () => runOutside(accountsDialog, () => deleteReceiveAccount(channel)));
                    rowActions.append(edit, remove);
                    return [channel.name, channel.account_name, channel.account_number, channel.status, rowActions];
                })
            )
        );

        /* ---------- Cards on the page ---------- */
        const typeCount = settings.commission.length;
        const activeCount = channels.filter(channel => channel.status === 'Active').length;

        const customizationCard = summaryCard(
            'Dashboard customization',
            'Control the accent color and appearance of the Rider and Commuter dashboards.',
            '',
            'Customize',
            () => {
                renderCustomization(dashboardCustomization.customization);
                customizationDialog.showModal();
            }
        );
        const commissionCard = summaryCard(
            'Commission per ride',
            'Both the Rider and Commuter are charged this amount when a ride is accepted.',
            `${typeCount} vehicle ${typeCount === 1 ? 'type' : 'types'}`,
            'Set commission',
            openCommission
        );
        const accountsCard = summaryCard(
            'Top-up receive accounts',
            'Accounts saved here appear in the Rider and Commuter top-up forms.',
            `${activeCount} active of ${channels.length} ${channels.length === 1 ? 'account' : 'accounts'}`,
            'Manage accounts',
            () => {
                accountsNotice.hidden = true;
                accountsDialog.showModal();
            }
        );

        const stack = el('div', undefined, 'setter-stack');
        stack.append(customizationCard, commissionCard, accountsCard);
        content.replaceChildren(stack);
    }

    /* ---------- Dialog wiring ---------- */
    document.querySelectorAll('[data-close-dialog]').forEach(button => {
        button.addEventListener('click', () => button.closest('dialog').close());
    });

    // Dialogs marked data-backdrop-close close when the dimmed area outside them is clicked.
    document.querySelectorAll('dialog[data-backdrop-close]').forEach(dialog => {
        let pressedOutside = false;
        const isOutside = event => {
            const box = dialog.getBoundingClientRect();
            return event.clientX < box.left || event.clientX > box.right
                || event.clientY < box.top || event.clientY > box.bottom;
        };
        dialog.addEventListener('mousedown', event => { pressedOutside = isOutside(event); });
        dialog.addEventListener('click', event => {
            if (pressedOutside && isOutside(event)) dialog.close();
            pressedOutside = false;
        });
    });

    document.getElementById('vehicle-type-cancel').addEventListener('click', () => vehicleTypeDialog.close());
    vehicleTypeForm.addEventListener('submit', async event => {
        event.preventDefault();
        const button = vehicleTypeForm.querySelector('button[type="submit"]');
        button.disabled = true;
        dialogError(vehicleTypeForm, '');
        try {
            const data = new FormData(vehicleTypeForm);
            await request('admin/vehicle-types/create.php', {method: 'POST', body: {name: String(data.get('name') || '').trim()}});
            vehicleTypeForm.reset();
            vehicleTypeDialog.close();
            flashNotice(commissionNotice, 'Vehicle type added with a PHP 0.00 commission.');
            await load({keepEdits: true});
        } catch (error) {
            dialogError(vehicleTypeForm, error.message);
        } finally {
            button.disabled = false;
        }
    });

    const accountNumberInput = accountAddForm.elements.account_number;
    accountNumberInput.addEventListener('input', () => { accountNumberInput.value = digitsOnly(accountNumberInput.value); });
    document.getElementById('account-add-open').addEventListener('click', () => openFormDialog(accountAddDialog, accountAddForm));
    document.getElementById('account-add-cancel').addEventListener('click', () => accountAddDialog.close());
    accountAddForm.addEventListener('submit', async event => {
        event.preventDefault();
        const button = accountAddForm.querySelector('button[type="submit"]');
        button.disabled = true;
        dialogError(accountAddForm, '');
        try {
            const data = new FormData(accountAddForm);
            if (!ACCOUNT_NUMBER_PATTERN.test(String(data.get('account_number') || '').trim())) {
                throw new Error(ACCOUNT_NUMBER_MESSAGE);
            }
            await request('admin/topup/channel-save.php', {
                method: 'POST',
                body: {
                    name: String(data.get('name') || '').trim(),
                    account_name: String(data.get('account_name') || '').trim(),
                    account_number: String(data.get('account_number') || '').trim(),
                    status: 'Active',
                },
            });
            accountAddForm.reset();
            accountAddDialog.close();
            flashNotice(accountsNotice, 'Top-up account added and made available to Riders and Commuters.');
            await load({keepEdits: true});
        } catch (error) {
            dialogError(accountAddForm, error.message);
        } finally {
            button.disabled = false;
        }
    });

    document.getElementById('ceo-sign-out').addEventListener('click', async () => {
        try {
            if (token) await request('auth/logout.php', {method: 'POST'});
        } finally {
            sessionStorage.removeItem(tokenKey);
            window.location.assign(adminRoot);
        }
    });

    if (!token) {
        window.location.replace(adminRoot);
        return;
    }

    (async () => {
        try {
            const result = await request('auth/me.php');
            if (result.user.role !== 'CEO') {
                const dirs = {AXMA: 'AXMA', AEX: 'EXA', NAV: 'NAV', BCS: 'BCS', BNK: 'BNK'};
                sessionStorage.removeItem(tokenKey);
                window.location.replace(dirs[result.user.role] ? new URL(`${dirs[result.user.role]}/dashboard`, adminRoot) : adminRoot);
                return;
            }
            document.getElementById('ceo-user').textContent = `${result.user.first_name} ${result.user.last_name}`;
            try { await load(); }
            catch (error) { msg(`Setter could not load: ${error.message}`, true); }
        } catch (error) {
            msg(error.message, true);
            if (error.status === 401) {
                sessionStorage.removeItem(tokenKey);
                window.location.replace(adminRoot);
            }
        }
    })();
})();
</script>
</body>
</html>