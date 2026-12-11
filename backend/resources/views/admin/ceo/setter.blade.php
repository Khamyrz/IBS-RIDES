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
    .customization-marker { display: grid; gap: 8px; margin-top: 14px; }
    .customization-marker input { width: 100%; font-size: 12px; }
    .customization-marker-preview { display: grid; place-items: center; width: 72px; height: 72px; border: 1px solid var(--line); border-radius: 10px; background: var(--canvas); overflow: hidden; }
    .customization-marker-preview img { width: 100%; height: 100%; object-fit: contain; }
    .customization-dashboard-preview { position: relative; height: 230px; margin-top: 14px; overflow: hidden; border: 1px solid var(--line); border-radius: 10px; background: #edf1f5; }
    .customization-dashboard-preview.dark { background: #202833; color: #fff; }
    .customization-dashboard-preview-map { position: absolute; inset: 0; background-image: linear-gradient(28deg, transparent 48%, rgb(160 173 188 / 42%) 49%, rgb(160 173 188 / 42%) 51%, transparent 52%), linear-gradient(145deg, transparent 48%, rgb(160 173 188 / 28%) 49%, rgb(160 173 188 / 28%) 51%, transparent 52%); background-size: 52px 52px, 70px 70px; }
    .customization-dashboard-preview.dark .customization-dashboard-preview-map { background-image: linear-gradient(28deg, transparent 48%, rgb(101 119 139 / 36%) 49%, rgb(101 119 139 / 36%) 51%, transparent 52%), linear-gradient(145deg, transparent 48%, rgb(101 119 139 / 24%) 49%, rgb(101 119 139 / 24%) 51%, transparent 52%); }
    .customization-dashboard-preview-bar { position: absolute; top: 10px; left: 10px; right: 10px; height: 34px; display: flex; align-items: center; justify-content: space-between; padding: 0 10px; border-radius: 8px; background: rgb(255 255 255 / 92%); color: #1b2633; font-size: 11px; font-weight: 800; box-shadow: 0 4px 12px rgb(22 53 47 / 10%); }
    .customization-dashboard-preview.dark .customization-dashboard-preview-bar { background: rgb(18 24 32 / 92%); color: #fff; }
    .customization-dashboard-preview-marker { position: absolute; left: 50%; top: 48%; width: 42px; height: 42px; transform: translate(-50%, -50%); display: grid; place-items: center; }
    .customization-dashboard-preview-marker img { width: 42px; height: 42px; object-fit: contain; }
    .customization-dashboard-preview-destination { position: absolute; left: 68%; top: 62%; width: 38px; height: 38px; transform: translate(-50%, -50%); display: grid; place-items: center; }
    .customization-dashboard-preview-destination img { width: 38px; height: 38px; object-fit: contain; }
    .customization-dashboard-preview-destination-default { width: 22px; height: 22px; border: 5px solid currentColor; border-radius: 50% 50% 50% 4px; transform: rotate(-45deg); background: #fff; }
    .customization-dashboard-preview-marker-default { width: 28px; height: 28px; border: 6px solid currentColor; border-radius: 50% 50% 50% 4px; transform: rotate(-45deg); background: #fff; }
    .customization-dashboard-preview-card { position: absolute; left: 10px; right: 10px; bottom: 10px; height: 62px; padding: 9px 10px; border-radius: 9px; background: rgb(255 255 255 / 94%); color: #1b2633; box-shadow: 0 6px 16px rgb(22 53 47 / 14%); }
    .customization-dashboard-preview.dark .customization-dashboard-preview-card { background: rgb(18 24 32 / 94%); color: #fff; }
    .customization-dashboard-preview-card span { display: block; font-size: 9px; font-weight: 700; opacity: .65; }
    .customization-dashboard-preview-card strong { display: block; margin: 3px 0 7px; font-size: 11px; }
    .customization-dashboard-preview-action { height: 23px; border-radius: 6px; }

    /* Pull the content up: tighter page heading and less space above the cards */
    #workspace { row-gap: 10px; }
    #workspace .welcome-row { margin: 0; padding-top: 0; padding-bottom: 0; }
    #workspace .welcome-row .eyebrow { margin: 0 0 2px; }
    #workspace .welcome-row h1 { margin: 0; font-size: clamp(26px, 3vw, 30px); line-height: 1.15; }
    #workspace .navigation, #workspace .module-content { margin-top: 0; padding-top: 0; }

    /* Setter layout */
    .setter-stack { display: grid; gap: 16px; }
    .setter-card { padding: 24px; }
    .setter-card-header { display: flex; flex-wrap: wrap; align-items: flex-start; justify-content: space-between; gap: 12px; margin-bottom: 20px; padding-bottom: 16px; border-bottom: 1px solid var(--line); }
    .setter-card-compact .setter-card-header { margin: 0; padding: 0; border: 0; }
    .setter-card-header h3 { margin: 0 0 4px; font-size: 18px; }
    .setter-card-header p { margin: 0; max-width: 560px; font-size: 14px; color: var(--muted); }
    .setter-header-actions { display: flex; flex-wrap: wrap; align-items: center; gap: 10px; }
    .commission-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(260px, 1fr)); gap: 16px; }
    .commission-field { display: grid; gap: 8px; padding: 14px 16px; border: 1px solid var(--line); border-radius: 12px; background: #fff; }
    .commission-field-heading { display: flex; align-items: center; justify-content: space-between; gap: 8px; }
    .commission-field-heading > span { font-size: 13px; font-weight: 700; color: var(--ink); }
    .vehicle-type-remove { display: grid; width: 28px; height: 28px; padding: 0; place-items: center; border: 1px solid var(--line); border-radius: 7px; background: #fff; color: var(--danger); font-size: 19px; line-height: 1; cursor: pointer; }
    .vehicle-type-remove:hover:not(:disabled) { border-color: var(--danger); background: #fff5f5; }
    .vehicle-type-remove:disabled { opacity: .5; cursor: wait; }
    .setter-row-actions { display: flex; flex-wrap: wrap; align-items: center; gap: 6px; }
    .setter-row-actions .button { min-width: 0 !important; min-height: 34px !important; padding: 0 12px !important; }
    .setter-row-actions .button-danger { border-color: #e4b7b7; color: var(--danger); }
    .setter-row-actions .button-danger:hover:not(:disabled) { border-color: var(--danger); background: #fff5f5; }
    .setter-swal-field { display: grid; gap: 6px; margin: 0 0 12px; color: var(--ink); font-size: 13px; font-weight: 700; text-align: left; }
    .setter-swal-field input, .setter-swal-field select { width: 100%; min-height: 42px; padding: 8px 10px; border: 1px solid var(--line); border-radius: 8px; background: #fff; color: var(--ink); font: inherit; }
    .commission-input { display: flex; align-items: stretch; overflow: hidden; border: 1px solid var(--line); border-radius: 8px; background: #fff; }
    .commission-input:focus-within { border-color: var(--primary); box-shadow: 0 0 0 3px rgb(22 53 47 / 12%); }
    .commission-input b { display: grid; place-items: center; padding: 0 12px; background: var(--canvas); color: var(--muted); font-size: 12px; letter-spacing: .04em; }
    .commission-input input { flex: 1; min-width: 0; height: 40px; padding: 0 12px; border: 0; outline: 0; background: transparent; font-size: 15px; font-weight: 700; text-align: right; }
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
    .setter-dialog-error { margin: 14px 0 0; padding: 10px 12px; border-radius: 8px; background: #fff5f5; color: var(--danger); font-size: 13px; font-weight: 600; }
    .setter-dialog-error[hidden] { display: none; }

    .setter-dialog-wide { width: min(860px, calc(100vw - 32px)); padding: 0; overflow: auto; }
    .setter-dialog-head { position: sticky; top: 0; z-index: 1; display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 18px 24px; border-bottom: 1px solid var(--line); background: var(--surface, #fff); }
    .setter-dialog-head h2 { margin: 0; font-size: 18px; }
    .setter-dialog-close { padding: 2px 10px; border: 0; background: none; color: var(--ink); font-size: 24px; line-height: 1; cursor: pointer; }
    .setter-dialog-close:hover { color: var(--primary); }
    .setter-dialog-body { padding: 20px 24px 24px; }
    #customization-dialog { width: min(620px, calc(100vw - 32px)); }
    .customization-preview { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin: 18px 0 20px; }
    .customization-role { padding: 14px; border: 1px solid var(--line); border-radius: 10px; background: #fff; }
    .customization-role label { display: flex; align-items: center; gap: 8px; margin: 0 0 12px; }
    .customization-swatches { display: grid; grid-template-columns: repeat(6, 32px); gap: 8px; }
    .customization-swatch { width: 32px; height: 32px; padding: 0; border: 3px solid #fff; border-radius: 50%; box-shadow: 0 0 0 1px var(--line); cursor: pointer; }
    .customization-swatch.selected { box-shadow: 0 0 0 3px var(--ink); }
    .customization-mode { display: flex; gap: 8px; margin-top: 12px; }
    .customization-mode button { min-width: 0; min-height: 36px; padding: 0 12px; border: 1px solid var(--line); border-radius: 8px; background: #fff; color: var(--ink); font: inherit; font-weight: 700; cursor: pointer; }
    .customization-mode button.selected { border-color: var(--primary); background: var(--primary); color: #fff; }
    @media (max-width: 520px) { .customization-preview { grid-template-columns: 1fr; } }

    @media (max-width: 760px) {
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
<dialog id="customization-dialog" class="account-create-dialog setter-dialog setter-dialog-wide" aria-labelledby="customization-title">
    <div class="setter-dialog-head">
        <h2 id="customization-title">Dashboard customization</h2>
        <button class="setter-dialog-close" type="button" data-close-dialog aria-label="Close">&times;</button>
    </div>
    <div class="setter-dialog-body">
        <p class="muted">Customize the accent and appearance for Rider and Commuter dashboards.</p>
        <div class="customization-preview" id="customization-preview"></div>
        <div class="setter-actions">
            <button class="button button-soft" id="customization-reset" type="button">Reset</button>
            <button class="button button-primary" id="customization-save" type="button">Save customization</button>
        </div>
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

<!-- Archive: Currently set -->
<dialog id="commission-archive-dialog" class="setter-dialog setter-dialog-wide" data-backdrop-close aria-labelledby="commission-archive-title">
    <div class="setter-dialog-head">
        <h2 id="commission-archive-title">Currently set</h2>
        <button class="setter-dialog-close" type="button" data-close-dialog aria-label="Close">&times;</button>
    </div>
    <div class="setter-dialog-body" id="commission-archive-body"></div>
</dialog>

<!-- Archive: Top-up receive accounts -->
<dialog id="accounts-archive-dialog" class="setter-dialog setter-dialog-wide" data-backdrop-close aria-labelledby="accounts-archive-title">
    <div class="setter-dialog-head">
        <h2 id="accounts-archive-title">Top-up receive accounts</h2>
        <button class="setter-dialog-close" type="button" data-close-dialog aria-label="Close">&times;</button>
    </div>
    <div class="setter-dialog-body" id="accounts-archive-body"></div>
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
    const commissionArchiveDialog = document.getElementById('commission-archive-dialog');
    const commissionArchiveBody = document.getElementById('commission-archive-body');
    const accountsArchiveDialog = document.getElementById('accounts-archive-dialog');
    const accountsArchiveBody = document.getElementById('accounts-archive-body');
    const customizationDialog = document.getElementById('customization-dialog');
    const customizationPreview = document.getElementById('customization-preview');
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

    function openFormDialog(dialog, form) {
        dialogError(form, '');
        dialog.showModal();
        const first = form.querySelector('input');
        if (first) first.focus();
    }

    /*
     * SweetAlert pop-ups cannot appear above an open <dialog>, so the archive
     * dialog is closed while the pop-up runs and opened again afterwards.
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
            await load();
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
            await load();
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
            await load();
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
            await load();
        } catch (error) {
            await Swal.fire({icon: 'error', title: 'Could not deactivate top-up account', text: error.message});
        }
    }

    const customizationSwatches = [
        ['FF1D63D8', 'Blue'], ['FF4338CA', 'Indigo'], ['FF7C3AED', 'Violet'],
        ['FFDB2777', 'Pink'], ['FFE11D48', 'Rose'], ['FFEA580C', 'Orange'],
        ['FFD97706', 'Amber'], ['FF16A34A', 'Green'], ['FF0D9488', 'Teal'],
        ['FF0891B2', 'Cyan'], ['FF0284C7', 'Sky'], ['FF475569', 'Slate'],
    ];
    let customizationState = {};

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

    function renderCustomization(rows) {
        customizationState = {};
        (rows || []).forEach(row => {
            customizationState[row.role] = {
                accent_hex: row.accent_hex || 'FF1D63D8',
                appearance: row.appearance || 'auto',
                marker_path: row.marker_path || null,
                marker_base64: null,
                reset_marker: false,
                destination_marker_path: row.destination_marker_path || null,
                destination_marker_base64: null,
                reset_destination_marker: false,
            };
        });
        ['CLP', 'CLB'].forEach(role => {
            customizationState[role] ??= {accent_hex: 'FF1D63D8', appearance: 'auto', marker_path: null, marker_base64: null, reset_marker: false, destination_marker_path: null, destination_marker_base64: null, reset_destination_marker: false};
        });

        customizationPreview.replaceChildren();
        [['CLP', 'Rider'], ['CLB', 'Commuter']].forEach(([role, label]) => {
            const panel = el('div', undefined, 'customization-role');
            const title = el('label');
            title.append(el('strong', label));

            const swatches = el('div', undefined, 'customization-swatches');
            customizationSwatches.forEach(([hex, name]) => {
                const button = el('button', undefined, 'customization-swatch');
                button.type = 'button';
                button.title = name;
                button.setAttribute('aria-label', `${label} accent: ${name}`);
                button.style.backgroundColor = `#${hex.slice(-6)}`;
                if (customizationState[role].accent_hex.toUpperCase() === hex) button.classList.add('selected');
                button.addEventListener('click', () => {
                    customizationState[role].accent_hex = hex;
                    swatches.querySelectorAll('.customization-swatch').forEach(item => item.classList.remove('selected'));
                    button.classList.add('selected');
                });
                swatches.append(button);
            });

            const modes = el('div', undefined, 'customization-mode');
            [['light', 'Light'], ['dark', 'Dark'], ['auto', 'Auto']].forEach(([mode, modeLabel]) => {
                const button = el('button', modeLabel);
                button.type = 'button';
                if (customizationState[role].appearance === mode) button.classList.add('selected');
                button.addEventListener('click', () => {
                    customizationState[role].appearance = mode;
                    modes.querySelectorAll('button').forEach(item => item.classList.remove('selected'));
                    button.classList.add('selected');
                });
                modes.append(button);
            });

            const marker = el('div', undefined, 'customization-marker');
            marker.append(el('span', 'Dashboard marker', 'muted'));
            const preview = el('div', undefined, 'customization-marker-preview');
            if (customizationState[role].marker_path) {
                const previewImage = document.createElement('img');
                previewImage.src = new URL(customizationState[role].marker_path, apiRoot).href;
                preview.append(previewImage);
            } else {
                preview.append(el('span', 'Default', 'muted'));
            }
            const file = document.createElement('input');
            file.type = 'file';
            file.accept = 'image/jpeg,image/png,image/webp';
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
                    customizationState[role].marker_base64 = String(reader.result || '');
                    customizationState[role].reset_marker = false;
                    preview.replaceChildren();
                    const previewImage = document.createElement('img');
                    previewImage.src = customizationState[role].marker_base64;
                    preview.append(previewImage);
                    updateMockup();
                };
                reader.readAsDataURL(selected);
            });
            const resetMarker = el('button', 'Use default marker', 'button button-quiet');
            resetMarker.type = 'button';
            resetMarker.addEventListener('click', () => {
                customizationState[role].marker_base64 = null;
                customizationState[role].reset_marker = true;
                file.value = '';
                preview.replaceChildren(el('span', 'Default', 'muted'));
                updateMockup();
            });
            marker.append(preview, file, resetMarker);

            const mockup = el('div', undefined, 'customization-dashboard-preview');
            mockup.append(el('div', undefined, 'customization-dashboard-preview-map'));
            const mockBar = el('div', undefined, 'customization-dashboard-preview-bar');
            mockBar.append(el('span', label), el('span', '•••'));
            const mockMarker = el('div', undefined, 'customization-dashboard-preview-marker');
            const mockMarkerDefault = el('div', undefined, 'customization-dashboard-preview-marker-default');
            mockMarker.append(mockMarkerDefault);
            const mockCard = el('div', undefined, 'customization-dashboard-preview-card');
            mockCard.append(el('span', 'Active destination'), el('strong', 'Cebu City'), el('div', undefined, 'customization-dashboard-preview-action'));
            mockup.append(mockBar, mockMarker, mockCard);

            const updateMockup = () => {
                const state = customizationState[role];
                const dark = state.appearance === 'dark'
                    || (state.appearance === 'auto' && window.matchMedia('(prefers-color-scheme: dark)').matches);
                mockup.classList.toggle('dark', dark);
                mockup.style.setProperty('--preview-accent', `#${state.accent_hex.slice(-6)}`);
                mockBar.style.borderLeft = `4px solid ${mockup.style.getPropertyValue('--preview-accent')}`;
                mockCard.querySelector('.customization-dashboard-preview-action').style.background = mockup.style.getPropertyValue('--preview-accent');
                mockMarkerDefault.style.color = mockup.style.getPropertyValue('--preview-accent');

                mockMarker.replaceChildren();
                if (state.reset_marker) {
                    mockMarker.append(mockMarkerDefault);
                } else if (state.marker_base64) {
                    const image = document.createElement('img');
                    image.src = state.marker_base64;
                    mockMarker.append(image);
                } else if (state.marker_path) {
                    const image = document.createElement('img');
                    image.src = new URL(state.marker_path, apiRoot).href;
                    mockMarker.append(image);
                } else {
                    mockMarker.append(mockMarkerDefault);
                }
            };

            swatches.querySelectorAll('.customization-swatch').forEach(button => {
                button.addEventListener('click', updateMockup);
            });
            modes.querySelectorAll('button').forEach(button => {
                button.addEventListener('click', updateMockup);
            });

            panel.append(title, el('span', 'Accent', 'muted'), swatches, el('span', 'Appearance', 'muted'), modes, marker, el('span', 'Preview', 'muted'), mockup);
            updateMockup();
            customizationPreview.append(panel);
        });
    }

    document.getElementById('customization-reset').addEventListener('click', () => {
        renderCustomization([
            {role: 'CLP', accent_hex: 'FF1D63D8', appearance: 'auto', marker_path: null},
            {role: 'CLB', accent_hex: 'FF1D63D8', appearance: 'auto', marker_path: null},
        ]);
        ['CLP', 'CLB'].forEach(role => {
            customizationState[role].reset_marker = true;
        });
    });

    document.getElementById('customization-save').addEventListener('click', async () => {
        const save = document.getElementById('customization-save');
        save.disabled = true;
        try {
            for (const role of ['CLP', 'CLB']) {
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
            await Swal.fire({icon: 'success', title: 'Dashboard customization saved', text: 'Rider and Commuter dashboards will use these settings.'});
            customizationDialog.close();
            await load();
        } catch (error) {
            await Swal.fire({icon: 'error', title: 'Could not save customization', text: error.message});
        } finally {
            save.disabled = false;
        }
    });

    async function load() {
        const [settings, receiveAccounts, dashboardCustomization] = await Promise.all([
            request('admin/commission.php'),
            request('admin/topup/channels.php'),
            request('admin/dashboard-customization.php'),
        ]);

        /* ---------- Commission card ---------- */
        const form = el('form', undefined, 'card setter-card');

        const header = el('div', undefined, 'setter-card-header');
        const heading = el('div');
        heading.append(
            el('h3', 'Commission per ride'),
            el('p', 'Both the Rider and Commuter are charged this amount when a ride is accepted.')
        );
        const headerActions = el('div', undefined, 'setter-header-actions');
        const archive = el('button', 'Currently set', 'button button-soft');
        archive.type = 'button';
        archive.addEventListener('click', () => commissionArchiveDialog.showModal());
        const add = el('button', '+ Add vehicle type', 'button button-soft');
        add.type = 'button';
        headerActions.append(archive, add);
        header.append(heading, headerActions);

        const grid = el('div', undefined, 'commission-grid');
        const initial = new Map();
        settings.commission.forEach((row, index) => {
            const field = el('div', undefined, 'commission-field');
            const fieldHeading = el('div', undefined, 'commission-field-heading');
            fieldHeading.append(el('span', row.vehicle_type));
            const typeActions = el('div', undefined, 'setter-row-actions');
            const editType = el('button', 'Edit', 'button button-soft');
            editType.type = 'button';
            editType.addEventListener('click', () => editVehicleType(row.vehicle_type));
            const deleteType = el('button', 'Delete', 'button button-danger');
            deleteType.type = 'button';
            deleteType.addEventListener('click', () => deleteVehicleType(row.vehicle_type));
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
            initial.set(input, input.value);
            const group = el('div', undefined, 'commission-input');
            group.append(el('b', row.currency || 'PHP'), input);
            field.append(fieldHeading, group);
            grid.append(field);
        });

        const actions = el('div', undefined, 'setter-actions');
        const hint = el('p', 'Changes apply to rides accepted after saving.', 'setter-hint');
        const reset = el('button', 'Reset', 'button button-soft');
        const save = el('button', 'Save commission', 'button button-primary');
        reset.type = 'button';
        save.type = 'submit';
        actions.append(hint, reset, save);
        form.append(header, grid, actions);

        const inputs = () => [...form.querySelectorAll('input[data-vehicle-type]')];
        const refresh = () => {
            const changed = inputs().some(input => input.value !== initial.get(input));
            save.disabled = !changed;
            reset.disabled = !changed;
        };
        form.addEventListener('input', refresh);
        reset.addEventListener('click', () => {
            inputs().forEach(input => { input.value = initial.get(input); });
            refresh();
        });
        refresh();

        add.addEventListener('click', () => openFormDialog(vehicleTypeDialog, vehicleTypeForm));
        form.addEventListener('submit', async event => {
            event.preventDefault();
            save.disabled = true;
            try {
                const commissions = inputs().map(input => ({vehicle_type: input.dataset.vehicleType, amount: input.value}));
                await request('admin/commission/update.php', {method: 'POST', body: {commissions}});
                msg('Ride commission saved.');
                await load();
            } catch (error) {
                msg(error.message, true);
                refresh();
            }
        });

        /* ---------- Archive: Currently set ---------- */
        commissionArchiveBody.replaceChildren(
            table(
                ['Vehicle type', 'Commission per ride', 'Last change', 'Changed by'],
                settings.commission.map(row => [row.vehicle_type, money(row.amount, row.currency), row.updated_at, row.updated_by])
            )
        );

        /* ---------- Top-up receive accounts card ---------- */
        const receiveAccountSection = el('section', undefined, 'card setter-card setter-card-compact');
        const receiveAccountHeader = el('div', undefined, 'setter-card-header');
        const receiveAccountHeading = el('div');
        receiveAccountHeading.append(
            el('h3', 'Top-up receive accounts'),
            el('p', 'Accounts saved here appear in the Rider and Commuter top-up forms.')
        );
        const receiveAccountActions = el('div', undefined, 'setter-header-actions');
        const viewAccounts = el('button', 'View accounts', 'button button-soft');
        viewAccounts.type = 'button';
        viewAccounts.addEventListener('click', () => accountsArchiveDialog.showModal());
        const addAccount = el('button', '+ Add account', 'button button-soft');
        addAccount.type = 'button';
        addAccount.addEventListener('click', () => openFormDialog(accountAddDialog, accountAddForm));
        receiveAccountActions.append(viewAccounts, addAccount);
        receiveAccountHeader.append(receiveAccountHeading, receiveAccountActions);
        receiveAccountSection.append(receiveAccountHeader);

        /* ---------- Archive: Top-up receive accounts ---------- */
        accountsArchiveBody.replaceChildren(
            table(
                ['Bank / service', 'Account holder', 'Account number', 'Status', 'Actions'],
                (receiveAccounts.channels || []).map(channel => {
                    const rowActions = el('div', undefined, 'setter-row-actions');
                    const edit = el('button', 'Edit', 'button button-soft');
                    edit.type = 'button';
                    edit.addEventListener('click', () => runOutside(accountsArchiveDialog, () => editReceiveAccount(channel)));
                    const remove = el('button', 'Delete', 'button button-danger');
                    remove.type = 'button';
                    remove.disabled = channel.status !== 'Active';
                    remove.title = remove.disabled ? 'This account is already inactive' : 'Deactivate account';
                    remove.addEventListener('click', () => runOutside(accountsArchiveDialog, () => deleteReceiveAccount(channel)));
                    rowActions.append(edit, remove);
                    return [channel.name, channel.account_name, channel.account_number, channel.status, rowActions];
                })
            )
        );

        /* ---------- Dashboard customization card ---------- */
        const customizationSection = el('section', undefined, 'card setter-card setter-card-compact');
        const customizationHeader = el('div', undefined, 'setter-card-header');
        const customizationHeading = el('div');
        customizationHeading.append(
            el('h3', 'Dashboard customization'),
            el('p', 'Control the accent color and appearance of the Rider and Commuter dashboards.')
        );
        const customizationActions = el('div', undefined, 'setter-header-actions');
        const openCustomization = el('button', 'Customize', 'button button-soft');
        openCustomization.type = 'button';
        openCustomization.addEventListener('click', () => {
            renderCustomization(dashboardCustomization.customization);
            customizationDialog.showModal();
        });
        customizationActions.append(openCustomization);
        customizationHeader.append(customizationHeading, customizationActions);
        customizationSection.append(customizationHeader);

        const stack = el('div', undefined, 'setter-stack');
        stack.append(customizationSection, form, receiveAccountSection);
        content.replaceChildren(stack);
    }

    /* ---------- Dialog wiring ---------- */
    document.querySelectorAll('[data-close-dialog]').forEach(button => {
        button.addEventListener('click', () => button.closest('dialog').close());
    });

    // Archive dialogs close when the dimmed area outside them is clicked.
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
            msg('Vehicle type added with a PHP 0.00 commission.');
            await load();
        } catch (error) {
            dialogError(vehicleTypeForm, error.message);
        } finally {
            button.disabled = false;
        }
    });

    const accountNumberInput = accountAddForm.elements.account_number;
    accountNumberInput.addEventListener('input', () => { accountNumberInput.value = digitsOnly(accountNumberInput.value); });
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
            msg('Top-up account added and made available to Riders and Commuters.');
            await load();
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