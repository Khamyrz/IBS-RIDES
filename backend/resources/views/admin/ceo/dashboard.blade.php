<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $pageTitle }}</title>
    <link rel="stylesheet" href="{{ $assetPrefix }}admin.css">
    <style>
        .navigation-link { display: block; padding: 7px 9px; border: 1px solid var(--line); border-radius: 8px; background: #fff; color: var(--muted); font-size: 13px; font-weight: 700; text-decoration: none; }
        .navigation-link:hover, .navigation-link:focus-visible { border-color: var(--primary); color: var(--primary); }
        .navigation-link.active { border-color: var(--primary); background: var(--primary); color: #fff; }
        .topbar { position: sticky; top: 0; z-index: 60; background: var(--canvas); }
        .navigation { position: sticky; top: 82px; align-self: start; max-height: calc(100vh - 100px); overflow-y: auto; z-index: 50; }
        .ceo-setter-shortcut { position: fixed; right: 20px; bottom: 20px; z-index: 80; display: grid; width: 52px; height: 52px; place-items: center; border: 0; border-radius: 50%; background: var(--primary); color: #fff; box-shadow: 0 8px 24px rgb(22 53 47 / 28%); text-decoration: none; }
        .ceo-setter-shortcut:hover, .ceo-setter-shortcut:focus-visible { background: var(--primary-dark); color: #fff; transform: translateY(-2px); }
        .ceo-setter-shortcut svg { width: 25px; height: 25px; }
        .ceo-toast { position: fixed; z-index: 50; right: 18px; bottom: 18px; max-width: min(460px, calc(100vw - 36px)); padding: 14px 18px; border-radius: 10px; background: var(--primary-dark); color: #fff; }
        .ceo-toast.error { background: var(--danger); }
        .topup-alert-dialog { width: min(480px, calc(100vw - 32px)); max-width: none; padding: 24px; border: 1px solid var(--line); border-radius: 18px; background: var(--surface); color: var(--ink); box-shadow: 0 24px 80px rgb(22 53 47 / 25%); }
        .topup-alert-dialog::backdrop { background: rgb(10 25 23 / 58%); }
        .topup-alert-dialog h2 { margin: 0; }
        .topup-alert-header, .topup-alert-actions { display: flex; align-items: center; justify-content: space-between; gap: 12px; }
        .topup-alert-details { margin: 18px 0; }
        .topup-alert-proof { display: block; max-width: 100%; max-height: 260px; margin: 16px auto 0; border-radius: 10px; object-fit: contain; }
        .topup-alert-actions { justify-content: flex-end; }
        .earnings-calendar-header { display: flex; align-items: center; justify-content: space-between; gap: 12px; }
        .earnings-calendar-title { font-size: 18px; font-weight: 800; color: var(--ink); text-align: left; }
        #workspace { row-gap: 10px !important; }
        .welcome-row { margin: 0 !important; padding-bottom: 0 !important; }
        .welcome-row h1 { margin: 4px 0 0 !important; font-size: 30px !important; line-height: 1.15 !important; }
        #ceo-content { margin: 0 !important; padding-top: 0 !important; align-self: start; }
        @media (min-width: 761px) {
            #ceo-content { position: relative; z-index: 1; margin-top: -66px !important; }
        }
        .card.earnings-ledger { margin: 0 !important; padding: 0 !important; overflow: hidden; }
        .card.earnings-ledger::before, .card.earnings-ledger::after { content: none !important; display: none !important; }
        .card.earnings-ledger > .table-wrap { margin: 0 !important; border: 0 !important; border-radius: 0 !important; box-shadow: none !important; }
        .card.earnings-ledger thead tr:first-child th { padding-top: 14px; padding-bottom: 14px; border-top: 0 !important; }
        /* Ride commission: peso amount in green */
        .card.earnings-ledger .commission-highlight { color: #1f9d3a !important; font-weight: 700; }
        @media (max-width: 760px) {
            #workspace { grid-template-columns: 1fr; grid-template-areas: "header" "nav" "main"; }
            .topbar { top: 0; }
            .navigation { position: sticky; top: 70px; flex-direction: row; max-height: none; overflow-x: auto; overflow-y: hidden; border-right: 0; border-bottom: 1px solid var(--line); padding: 0 0 12px; background: var(--canvas); }
            .navigation-link { flex: 0 0 auto; }
        }
    </style>
</head>
<body>
<div class="shell">
    <header class="topbar">
        <a class="brand" href="/admin/">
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
            <div><p class="eyebrow">CEO portal</p><h1>Dashboard</h1></div>
        </section>
        <nav class="navigation" aria-label="CEO pages">
            <a class="navigation-link active" href="/admin/CEO/dashboard">Dashboard</a>
            <a class="navigation-link" href="/admin/CEO/accounts">Accounts</a>
            <a class="navigation-link" href="/admin/CEO/reports">Reports</a>
            <a class="navigation-link" href="/admin/CEO/setter">Setter</a>
            <a class="navigation-link" href="/admin/CEO/top-up">Top-up</a>
            <a class="navigation-link" href="/admin/CEO/transactions">Transactions</a>
        </nav>
        <section id="ceo-content" class="module-content" aria-live="polite">
            <p class="empty">Checking your CEO session…</p>
        </section>
    </main>
</div>
<a class="ceo-setter-shortcut" href="/admin/CEO/setter" aria-label="Open Setter" title="Setter">
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 8.5a3.5 3.5 0 1 0 0 7 3.5 3.5 0 0 0 0-7Z"/><path d="m19.4 15 .1.1a1.8 1.8 0 0 1-2.5 2.5l-.1-.1a1.8 1.8 0 0 0-3 .8v.2a1.8 1.8 0 0 1-3.6 0v-.2a1.8 1.8 0 0 0-3-.8l-.1.1a1.8 1.8 0 0 1-2.5-2.5l.1-.1a1.8 1.8 0 0 0-.8-3h-.2a1.8 1.8 0 0 1 0-3.6h.2a1.8 1.8 0 0 0 .8-3l-.1-.1a1.8 1.8 0 0 1 2.5-2.5l.1.1a1.8 1.8 0 0 0 3-.8v-.2a1.8 1.8 0 0 1 3.6 0v.2a1.8 1.8 0 0 0 3 .8l.1-.1a1.8 1.8 0 0 1 2.5 2.5l-.1.1a1.8 1.8 0 0 0 .8 3h.2a1.8 1.8 0 0 1 0 3.6h-.2a1.8 1.8 0 0 0-.8 3Z"/></svg>
</a>
<div class="ceo-toast" id="ceo-toast" role="status" hidden></div>
<dialog class="topup-alert-dialog" id="ceo-topup-alert" aria-labelledby="ceo-topup-alert-title">
    <div class="topup-alert-header">
        <h2 id="ceo-topup-alert-title">New top-up request</h2>
        <button class="button button-quiet" id="ceo-topup-alert-close" type="button">Later</button>
    </div>
    <div id="ceo-topup-alert-content" class="topup-alert-details"></div>
    <div class="topup-alert-actions">
        <button class="button button-primary" id="ceo-topup-alert-review" type="button">Review transactions</button>
    </div>
</dialog>
<script nonce="{{ request()->attributes->get('cspNonce') }}">
(() => {
    'use strict';
    const tokenKey = 'ibs-token';
    const token = sessionStorage.getItem(tokenKey);
    const adminRoot = new URL('/admin/', window.location.origin);
    const apiRoot = new URL('/api/', window.location.origin);
    const content = document.getElementById('ceo-content');
    const toast = document.getElementById('ceo-toast');
    const topupAlert = document.getElementById('ceo-topup-alert');
    const topupAlertContent = document.getElementById('ceo-topup-alert-content');
    const topupSeenKey = 'ibs-topup-popup-seen';
    const topupPageUrl = '/admin/CEO/transactions';
    let toastTimer;
    let topupWatchTimer = null;
    let topupWatchInProgress = false;
    let topupWatchErrorShown = false;

    function showMessage(message, isError = false) {
        toast.textContent = message;
        toast.classList.toggle('error', isError);
        toast.hidden = false;
        clearTimeout(toastTimer);
        toastTimer = setTimeout(() => { toast.hidden = true; }, 6000);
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
        let result;
        try { result = await response.json(); }
        catch { throw new Error(`The server returned an unreadable response (${response.status}).`); }
        if (!response.ok) throw new Error(result.message || result.error || `Request failed (${response.status}).`);
        return result;
    }

    function element(tag, text, className) {
        const node = document.createElement(tag);
        if (text !== undefined && text !== null) node.textContent = String(text);
        if (className) node.className = className;
        return node;
    }

    function peso(value) {
        const amount = Number(value);
        return `₱${Number.isFinite(amount) ? amount.toFixed(2) : '0.00'}`;
    }

    function showTopupAlert(requestRow) {
        topupAlertContent.replaceChildren(
            element('p', `${requestRow.nickname} submitted a top-up request.`, 'muted'),
            element('p', `Amount: ${peso(requestRow.amount)}`),
            element('p', `Receive account: ${requestRow.channel_name} · ${requestRow.channel_account_number}`),
            element('p', `Submitted: ${requestRow.created_at}`, 'muted')
        );
        if (requestRow.proof_path) {
            const proofUrl = new URL(requestRow.proof_path, apiRoot).toString();
            const proof = document.createElement('a');
            proof.href = proofUrl;
            proof.target = '_blank';
            proof.rel = 'noopener noreferrer';
            proof.append(element('img', undefined, 'topup-alert-proof'));
            proof.firstChild.src = proofUrl;
            proof.firstChild.alt = 'Proof of payment for the top-up request';
            topupAlertContent.append(proof);
        }
        topupAlert.dataset.requestId = String(requestRow.id);
        topupAlert.showModal();
    }

    async function checkForTopupRequests() {
        if (topupWatchInProgress || document.hidden || topupAlert.open) return;
        topupWatchInProgress = true;
        try {
            const data = await request('admin/topup/requests.php');
            topupWatchErrorShown = false;
            const pending = data.requests
                .filter(row => row.status === 'Pending')
                .sort((left, right) => Number(left.id) - Number(right.id));
            const storedSeenId = sessionStorage.getItem(topupSeenKey);
            if (storedSeenId === null) {
                const latestPendingId = pending.reduce((max, row) => Math.max(max, Number(row.id)), 0);
                sessionStorage.setItem(topupSeenKey, String(latestPendingId));
                return;
            }
            const seenId = Number(storedSeenId);
            const nextRequest = pending.find(row => Number(row.id) > seenId);
            if (!nextRequest) return;
            sessionStorage.setItem(topupSeenKey, String(nextRequest.id));
            showTopupAlert(nextRequest);
        } catch (error) {
            if (!topupWatchErrorShown) {
                showMessage(`Could not check for new top-up requests. ${error.message}`, true);
                topupWatchErrorShown = true;
            }
        } finally {
            topupWatchInProgress = false;
        }
    }

    function renderEarningsSection(data) {
        const ledger = data.ledger;
        const section = element('section');
        section.className = `card earnings-ledger ${ledger.month === ledger.current_month ? 'current-month' : 'past-month'}`;
        const controls = element('div', undefined, 'earnings-calendar-controls');
        const form = document.createElement('form');
        form.className = 'earnings-calendar-form';
        const monthInput = document.createElement('input');
        monthInput.type = 'month';
        monthInput.name = 'month';
        monthInput.value = ledger.month;
        monthInput.max = ledger.current_month;
        monthInput.required = true;
        monthInput.setAttribute('aria-label', 'Select earnings calendar month');
        const selectButton = element('button', 'Select', 'button button-primary');
        selectButton.type = 'submit';
        form.append(monthInput, selectButton);
        controls.append(form);

        form.addEventListener('submit', async event => {
            event.preventDefault();
            if (!/^\d{4}-(0[1-9]|1[0-2])$/.test(monthInput.value) || monthInput.value > ledger.current_month) {
                showMessage('Choose an available month in YYYY-MM format.', true);
                return;
            }
            selectButton.disabled = true;
            try {
                const selected = await request(`admin/earnings.php?month=${encodeURIComponent(monthInput.value)}`);
                section.replaceWith(renderEarningsSection(selected));
            } catch (error) {
                showMessage(error.message, true);
            } finally {
                selectButton.disabled = false;
            }
        });

        const wrapper = element('div', undefined, 'table-wrap');
        const calendar = document.createElement('table');
        const head = document.createElement('thead');
        const controlRow = document.createElement('tr');
        const controlCell = element('th', undefined);
        controlCell.colSpan = 3;
        const controlHeader = element('div', undefined, 'earnings-calendar-header');
        controlHeader.append(element('span', 'Cashflow', 'earnings-calendar-title'), controls);
        controlCell.append(controlHeader);
        controlRow.append(controlCell);
        const totalRow = document.createElement('tr');
        const topupTotal = element('th');
        topupTotal.append(element(
            'strong',
            peso(ledger.topup_payments_php),
            Number(ledger.topup_payments_php) > 0 ? 'earnings-ledger-total' : 'earnings-zero',
        ));
        const commissionTotal = element('th');
        commissionTotal.append(element(
            'strong',
            peso(ledger.ride_commission_points),
            Number(ledger.ride_commission_points) > 0 ? 'commission-highlight' : 'earnings-zero',
        ));
        totalRow.append(
            element('th', ''),
            topupTotal,
            commissionTotal
        );
        const headingRow = document.createElement('tr');
        ['Dates', 'Top-up payments (PHP)', 'Ride commission (PHP)'].forEach(label => headingRow.append(element('th', label)));
        head.append(controlRow, totalRow, headingRow);
        const body = document.createElement('tbody');
        ledger.days.forEach(day => {
            const row = document.createElement('tr');
            if (day.date === ledger.current_date) row.classList.add('earnings-today');
            const date = new Date(`${day.date}T00:00:00Z`).toLocaleDateString(undefined, {month: 'short', day: '2-digit', timeZone: 'UTC'});
            const commissionCell = element('td');
            commissionCell.append(element(
                'span',
                peso(day.ride_commission_points),
                Number(day.ride_commission_points) > 0 ? 'commission-highlight' : 'earnings-zero',
            ));
            row.append(
                element('td', date),
                element('td', peso(day.topup_payments_php), Number(day.topup_payments_php) > 0 ? 'earnings-value' : 'earnings-zero'),
                commissionCell
            );
            body.append(row);
        });
        calendar.append(head, body);
        wrapper.append(calendar);
        section.append(wrapper);
        return section;
    }

    async function loadDashboard() {
        const [topupResponse, earnings] = await Promise.all([
            request('admin/topup/requests.php'),
            request('admin/earnings.php')
        ]);
        if (sessionStorage.getItem(topupSeenKey) === null) {
            const latestPendingId = topupResponse.requests
                .filter(row => row.status === 'Pending')
                .reduce((max, row) => Math.max(max, Number(row.id)), 0);
            sessionStorage.setItem(topupSeenKey, String(latestPendingId));
        }
        content.replaceChildren(renderEarningsSection(earnings));
    }

    document.getElementById('ceo-sign-out').addEventListener('click', async () => {
        try {
            if (token) await request('auth/logout.php', {method: 'POST'});
        } catch (error) {
            showMessage(`The server could not revoke the session. The local session was cleared. ${error.message}`, true);
        } finally {
            sessionStorage.removeItem(tokenKey);
            window.location.assign('/admin/');
        }
    });

    document.getElementById('ceo-topup-alert-close').addEventListener('click', () => topupAlert.close());
    document.getElementById('ceo-topup-alert-review').addEventListener('click', () => {
        window.location.assign(topupPageUrl);
    });

    window.addEventListener('pagehide', () => {
        if (topupWatchTimer !== null) window.clearInterval(topupWatchTimer);
    });

    if (!token) {
        window.location.replace('/admin/');
        return;
    }

    request('auth/me.php').then(async result => {
        if (result.user.role !== 'CEO') {
            const directories = {AXMA: 'AXMA', AEX: 'EXA', NAV: 'NAV', BCS: 'BCS', BNK: 'BNK', CEO: 'CEO'};
            sessionStorage.removeItem(tokenKey);
            const target = directories[result.user.role]
                ? new URL(`/admin/${directories[result.user.role]}/dashboard`, window.location.origin)
                : adminRoot;
            window.location.replace(target);
            return;
        }
        document.getElementById('ceo-user').textContent = `${result.user.first_name} ${result.user.last_name}`;
        await loadDashboard();
        await checkForTopupRequests();
        topupWatchTimer = window.setInterval(checkForTopupRequests, 15000);
    }).catch(error => {
        sessionStorage.removeItem(tokenKey);
        showMessage(error.message, true);
        window.location.replace('/admin/');
    });
})();
</script>
</body>
</html>