<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $pageTitle }}</title>
    <link rel="stylesheet" href="{{ $assetPrefix }}admin.css">
    <style>
        .axma-actions { display: flex; flex-wrap: wrap; gap: 10px; }
        .axma-status-form { display: flex; min-width: 190px; gap: 6px; align-items: center; }
        .axma-status-form select { min-width: 110px; padding: 7px; }
        .axma-toast { position: fixed; z-index: 50; right: 18px; bottom: 18px; max-width: min(460px, calc(100vw - 36px)); padding: 14px 18px; border-radius: 10px; background: var(--primary-dark); color: #fff; box-shadow: 0 12px 32px rgb(22 53 47 / 20%); }
        .axma-toast.error { background: var(--danger); }
        .axma-dialog-form { display: grid; gap: 14px; }
        .axma-dialog-form .form-grid { margin: 0; }
        .axma-rider-fields { display: contents; }
        .axma-rider-fields[hidden] { display: none; }
        @media (max-width: 760px) {
            #workspace { grid-template-columns: 1fr; grid-template-areas: "header" "nav" "main"; }
            .navigation { position: static; flex-direction: row; max-height: none; overflow-x: auto; border-right: 0; border-bottom: 1px solid var(--line); padding: 0 0 12px; }
            .navigation button { flex: 0 0 auto; white-space: nowrap; }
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
            <span id="axma-user">Loading account…</span>
            <span class="badge">AXMA</span>
            <button class="button button-quiet" id="axma-sign-out" type="button">Sign out</button>
        </div>
    </header>

    <main id="workspace">
        <section class="welcome-row">
            <div>
                <p class="eyebrow">AXMA portal</p>
                <h1 id="axma-page-title">Dashboard</h1>
            </div>
        </section>
        <nav class="navigation" aria-label="AXMA dashboard sections">
            <button class="active" type="button" data-module="dashboard">Dashboard</button>
            <button type="button" data-module="accounts">Accounts</button>
            <button type="button" data-module="reports">Reports</button>
        </nav>
        <section id="axma-content" class="module-content" aria-live="polite">
            <p class="empty">Checking your AXMA session…</p>
        </section>
    </main>
</div>

<dialog class="account-create-dialog" id="axma-account-dialog" aria-labelledby="axma-account-title">
    <div class="account-create-header">
        <h2 id="axma-account-title">Create AEX account</h2>
        <button class="button button-quiet" id="axma-close-account" type="button">Close</button>
    </div>
    <form class="axma-dialog-form" id="axma-account-form">
        <p class="muted account-guidance">Create an AEX administrator account for your organizational unit.</p>
        <div class="form-grid">
            <label>Account type
                <select name="role" required>
                    <option value="AEX">AEX</option>
                </select>
            </label>
            <label>Email
                <input name="email" type="email" maxlength="190" autocomplete="email" required>
            </label>
            <label>First name
                <input name="first_name" maxlength="80" autocomplete="given-name" required>
            </label>
            <label>Last name
                <input name="last_name" maxlength="80" autocomplete="family-name" required>
            </label>
            <label>Phone (optional)
                <input name="phone" type="tel" maxlength="32" autocomplete="tel">
            </label>
            <label>Initial password (12–200 characters)
                <input name="password" type="password" minlength="12" maxlength="200" autocomplete="new-password" required>
            </label>
            <label>Confirm password
                <input name="password_confirm" type="password" minlength="12" maxlength="200" autocomplete="new-password" required>
            </label>
        </div>
        <div class="form-grid axma-rider-fields" id="axma-rider-fields" hidden>
            <label>Profile photo (JPEG, PNG, or WebP; max 2 MB)
                <input name="photo" type="file" accept="image/jpeg,image/png,image/webp" disabled>
            </label>
            <label>Middle name
                <input name="middle_name" maxlength="80" disabled>
            </label>
            <label>Birthdate
                <input name="birthdate" type="date" disabled>
            </label>
            <label>Address
                <input name="address" maxlength="255" autocomplete="street-address" disabled>
            </label>
            <label>Mobile number (11 digits)
                <input name="rider_phone" type="tel" inputmode="numeric" pattern="[0-9]{11}" maxlength="11" disabled>
            </label>
            <label>Service area (optional)
                <select name="service_area_id" disabled>
                    <option value="">No service area selected</option>
                </select>
            </label>
            <label>Vehicle type
                <select name="vehicle_type" disabled>
                    <option value="">Choose a vehicle type</option>
                </select>
            </label>
            <label>Vehicle brand
                <input name="vehicle_make" maxlength="80" disabled>
            </label>
            <label>Vehicle model
                <input name="vehicle_model" maxlength="80" disabled>
            </label>
            <label>Year model
                <input name="year_model" type="number" min="1900" max="2100" step="1" disabled>
            </label>
            <label>Plate number
                <input name="plate_number" maxlength="32" disabled>
            </label>
            <label>Registration valid until
                <input name="registration_valid_until" type="date" disabled>
            </label>
            <label>Driver’s license number
                <input name="drivers_license_number" maxlength="80" disabled>
            </label>
            <label>Vehicle serial number
                <input name="serial_number" maxlength="80" disabled>
            </label>
        </div>
        <div class="form-actions">
            <button class="button button-primary" type="submit">Create account</button>
        </div>
    </form>
</dialog>
<div class="axma-toast" id="axma-toast" role="status" hidden></div>

<script nonce="{{ request()->attributes->get('cspNonce') }}">
(() => {
    'use strict';

    const tokenKey = 'ibs-token';
    const token = sessionStorage.getItem(tokenKey);
    const adminRoot = new URL('../', window.location.href);
    const apiRoot = new URL('../api/', adminRoot);
    const content = document.getElementById('axma-content');
    const pageTitle = document.getElementById('axma-page-title');
    const userLabel = document.getElementById('axma-user');
    const toast = document.getElementById('axma-toast');
    const dialog = document.getElementById('axma-account-dialog');
    const accountForm = document.getElementById('axma-account-form');
    const riderFields = document.getElementById('axma-rider-fields');
    const moduleNames = {dashboard: 'Dashboard', accounts: 'Accounts', reports: 'Reports'};
    let activeModule = 'dashboard';
    let currentUser = null;
    let toastTimer;

    function showMessage(message, isError = false) {
        toast.textContent = message;
        toast.classList.toggle('error', isError);
        toast.hidden = false;
        window.clearTimeout(toastTimer);
        toastTimer = window.setTimeout(() => { toast.hidden = true; }, 6000);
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
        try {
            result = await response.json();
        } catch {
            throw new Error(`The server returned an unreadable response (${response.status}).`);
        }
        if (!response.ok) {
            throw new Error(result.message || result.error || `Request failed (${response.status}).`);
        }
        return result;
    }

    function element(tag, text, className) {
        const node = document.createElement(tag);
        if (text !== undefined && text !== null) node.textContent = String(text);
        if (className) node.className = className;
        return node;
    }

    function card(title, body) {
        const section = element('section', undefined, 'card');
        section.append(element('h3', title));
        if (body) section.append(body);
        return section;
    }

    function table(headers, rows) {
        const wrapper = element('div', undefined, 'table-wrap');
        const tableNode = document.createElement('table');
        const head = document.createElement('thead');
        const headerRow = document.createElement('tr');
        headers.forEach((label) => headerRow.append(element('th', label)));
        head.append(headerRow);
        const body = document.createElement('tbody');
        if (!rows.length) {
            const row = document.createElement('tr');
            const cell = element('td', 'No records found.');
            cell.colSpan = headers.length;
            row.append(cell);
            body.append(row);
        } else {
            rows.forEach((values) => {
                const row = document.createElement('tr');
                values.forEach((value) => {
                    const cell = document.createElement('td');
                    if (value instanceof Node) cell.append(value);
                    else cell.textContent = value === null || value === undefined || value === '' ? '—' : String(value);
                    row.append(cell);
                });
                body.append(row);
            });
        }
        tableNode.append(head, body);
        wrapper.append(tableNode);
        return wrapper;
    }

    function metric(title, value) {
        const node = element('section', undefined, 'card metric-card');
        node.append(element('strong', value), element('span', title));
        return node;
    }

    function actionButton(label, callback, className = 'button button-soft') {
        const button = element('button', label, className);
        button.type = 'button';
        button.addEventListener('click', async () => {
            button.disabled = true;
            try {
                await callback();
            } catch (error) {
                showMessage(error.message, true);
            } finally {
                button.disabled = false;
            }
        });
        return button;
    }

    function openAccountDialog() {
        accountForm.reset();
        updateRiderFields();
        dialog.showModal();
    }

    function updateRiderFields() {
        const isRider = accountForm.elements.role.value === 'CLP';
        riderFields.hidden = !isRider;
        riderFields.querySelectorAll('input, select').forEach((input) => {
            input.disabled = !isRider;
            input.required = isRider && input.name !== 'service_area_id';
        });
    }

    async function openModule(module, {push = true} = {}) {
        if (!moduleNames[module]) return;
        const changed = activeModule !== module;
        activeModule = module;
        pageTitle.textContent = moduleNames[module];
        document.querySelectorAll('[data-module]').forEach((button) => {
            button.classList.toggle('active', button.dataset.module === module);
        });
        const url = new URL('AXMA/dashboard', adminRoot);
        url.hash = module;
        if (push && changed) window.history.pushState({module}, '', url);
        else window.history.replaceState({module}, '', url);
        content.replaceChildren(element('p', 'Loading…', 'empty'));
        try {
            if (module === 'dashboard') await renderDashboard();
            if (module === 'accounts') await renderAccounts();
            if (module === 'reports') await renderReports();
        } catch (error) {
            content.replaceChildren(element('p', error.message, 'empty'));
            showMessage(error.message, true);
        }
    }

    function createAccountControl(label = 'Create AEX account') {
        return actionButton(label, openAccountDialog, 'button button-primary');
    }

    function accountApproval(account) {
        if (account.approved) {
            const approver = account.approver
                ? ` by ${account.approver.first_name} ${account.approver.last_name} (${account.approver.role})`
                : '';
            return `Approved${approver}`;
        }
        if (['Pending', 'Active'].includes(account.status)) {
            return account.role === 'CLP' ? 'Pending Rider approval' : 'Pending NAV approval';
        }
        return 'Not approved';
    }

    async function renderDashboard() {
        const [reports, accountResponse, vehicleResponse] = await Promise.all([
            request('admin/reports.php'),
            request('admin/accounts/list.php'),
            request('admin/vehicles.php'),
        ]);
        const accounts = accountResponse.accounts;
        const vehicles = vehicleResponse.vehicles;
        const total = reports.accounts.reduce((sum, row) => sum + Number(row.total), 0);
        const countStatus = (status) => reports.accounts
            .filter((row) => row.status === status)
            .reduce((sum, row) => sum + Number(row.total), 0);
        const activeRides = reports.rides
            .filter((row) => ['Accepted', 'Arriving', 'In Progress'].includes(row.status))
            .reduce((sum, row) => sum + Number(row.total), 0);
        const waitingApproval = accounts.filter((account) =>
            !account.approved && ['Pending', 'Active'].includes(account.status)).length;
        const pendingVehicles = vehicles.filter((vehicle) => vehicle.status === 'Pending Approval');
        const metrics = element('div', undefined, 'dashboard-metrics');
        metrics.append(
            metric('Accounts in scope', total),
            metric('Active accounts', countStatus('Active')),
            metric('Pending accounts', countStatus('Pending')),
            metric('Accounts awaiting NAV approval', waitingApproval),
            metric('Active rides', activeRides),
            metric('Vehicles awaiting review', pendingVehicles.length),
        );
        const actions = element('div', undefined, 'axma-actions');
        actions.append(
            createAccountControl(),
            actionButton('Manage accounts', () => openModule('accounts')),
            actionButton('View reports', () => openModule('reports'), 'button button-quiet'),
        );
        content.replaceChildren(
            element('p', `Welcome, ${currentUser.first_name}. Here's your organization overview.`, 'muted dashboard-welcome'),
            metrics,
            actions,
            card('Accounts by role and status', table(
                ['Role', 'Status', 'Accounts'],
                reports.accounts.map((row) => [row.role, row.status, row.total]),
            )),
            card('Ride activity', table(
                ['Status', 'Rides'],
                reports.rides.map((row) => [row.status, row.total]),
            )),
            card('Recent accounts', table(
                ['Name', 'Email', 'Role', 'Status'],
                accounts.slice(0, 8).map((account) => [
                    `${account.first_name} ${account.last_name}`, account.email, account.role, account.status,
                ]),
            )),
            card('Vehicles awaiting review', table(
                ['Rider', 'Type', 'Brand', 'Model', 'Plate'],
                pendingVehicles.map((vehicle) => [
                    `${vehicle.first_name} ${vehicle.last_name}`,
                    vehicle.vehicle_type, vehicle.make, vehicle.model, vehicle.plate_number,
                ]),
            )),
        );
    }

    async function renderAccounts() {
        const [accountResponse, vehicleResponse] = await Promise.all([
            request('admin/accounts/list.php'),
            request('admin/vehicles.php'),
        ]);
        const accountRows = accountResponse.accounts.map((account) => {
            const creator = account.creator
                ? `${account.creator.first_name} ${account.creator.last_name} (${account.creator.role})`
                : '—';
            const approval = element('span', accountApproval(account), `status ${account.approved ? 'Approved' : 'Pending'}`);
            const actions = element('div', undefined, 'row-actions');
            if (account.status === 'Active' || ['Suspended', 'Disabled'].includes(account.status)) {
                const statusForm = document.createElement('form');
                statusForm.className = 'axma-status-form';
                const select = document.createElement('select');
                select.setAttribute('aria-label', `New status for ${account.email}`);
                (account.status === 'Active' ? ['Suspended', 'Disabled'] : ['Active']).forEach((status) => {
                    const option = element('option', status);
                    option.value = status;
                    select.append(option);
                });
                const save = element('button', 'Update', 'button button-quiet');
                save.type = 'submit';
                statusForm.append(select, save);
                statusForm.addEventListener('submit', async (event) => {
                    event.preventDefault();
                    save.disabled = true;
                    try {
                        await request('admin/accounts/status.php', {
                            method: 'POST',
                            body: {user_id: Number(account.id), status: select.value},
                        });
                        showMessage('Account status updated.');
                        await openModule('accounts');
                    } catch (error) {
                        showMessage(error.message, true);
                    } finally {
                        save.disabled = false;
                    }
                });
                actions.append(statusForm);
            }
            return [
                String(account.id).padStart(4, '0'),
                `${account.first_name} ${account.last_name}`,
                account.email,
                account.role,
                account.status,
                account.organizational_unit_id,
                creator,
                approval,
                actions,
            ];
        });
        const vehicleRows = vehicleResponse.vehicles.map((vehicle) => {
            const actions = element('div', undefined, 'row-actions');
            if (vehicle.status === 'Pending Approval') {
                ['Approved', 'Rejected'].forEach((status) => {
                    actions.append(actionButton(status, async () => {
                        await request('admin/vehicles/status.php', {
                            method: 'POST',
                            body: {vehicle_id: Number(vehicle.id), status},
                        });
                        showMessage(`Vehicle ${status.toLowerCase()}.`);
                        await openModule('accounts');
                    }));
                });
            }
            return [
                vehicle.id,
                `${vehicle.first_name} ${vehicle.last_name}`,
                vehicle.vehicle_type,
                vehicle.make,
                vehicle.model,
                vehicle.plate_number,
                vehicle.status,
                actions,
            ];
        });
        const actions = element('div', undefined, 'axma-actions');
        actions.append(createAccountControl());
        content.replaceChildren(
            actions,
            card('Assigned accounts', table(
                ['ID', 'Name', 'Email', 'Role', 'Status', 'Unit', 'Created by', 'Approval', 'Actions'],
                accountRows,
            )),
            card('Rider vehicles', table(
                ['ID', 'Rider', 'Type', 'Brand', 'Model', 'Plate', 'Status', 'Actions'],
                vehicleRows,
            )),
        );
    }

    async function renderReports() {
        const reports = await request('admin/reports.php');
        const totalAccounts = reports.accounts.reduce((sum, row) => sum + Number(row.total), 0);
        const totalRides = reports.rides.reduce((sum, row) => sum + Number(row.total), 0);
        const metrics = element('div', undefined, 'dashboard-metrics');
        metrics.append(metric('Accounts in scope', totalAccounts), metric('Rides in scope', totalRides));
        content.replaceChildren(
            metrics,
            card('Accounts by role and status', table(
                ['Role', 'Status', 'Accounts'],
                reports.accounts.map((row) => [row.role, row.status, row.total]),
            )),
            card('Ride activity', table(
                ['Status', 'Rides'],
                reports.rides.map((row) => [row.status, row.total]),
            )),
        );
    }

    function readPhoto(file) {
        return new Promise((resolve, reject) => {
            const reader = new FileReader();
            reader.onload = () => resolve(String(reader.result).replace(/^data:[^;]+;base64,/, ''));
            reader.onerror = () => reject(new Error('Could not read the selected profile photo.'));
            reader.readAsDataURL(file);
        });
    }

    async function submitAccount(event) {
        event.preventDefault();
        const submit = accountForm.querySelector('button[type="submit"]');
        submit.disabled = true;
        try {
            const data = new FormData(accountForm);
            const role = String(data.get('role'));
            const password = String(data.get('password') || '');
            if (password.length < 12 || password.length > 200) {
                throw new Error('Password must contain between 12 and 200 characters.');
            }
            if (password !== String(data.get('password_confirm') || '')) {
                throw new Error('Passwords do not match.');
            }
            const payload = {
                role,
                email: String(data.get('email') || '').trim(),
                first_name: String(data.get('first_name') || '').trim(),
                last_name: String(data.get('last_name') || '').trim(),
                password,
            };
            const phone = String(data.get('phone') || '').trim();
            if (phone) payload.phone = phone;
            if (role === 'CLP') {
                Object.assign(payload, {
                    middle_name: String(data.get('middle_name') || '').trim(),
                    birthdate: String(data.get('birthdate') || ''),
                    address: String(data.get('address') || '').trim(),
                    phone: String(data.get('rider_phone') || '').trim(),
                    vehicle_type: String(data.get('vehicle_type') || ''),
                    vehicle_make: String(data.get('vehicle_make') || '').trim(),
                    vehicle_model: String(data.get('vehicle_model') || '').trim(),
                    year_model: String(data.get('year_model') || ''),
                    plate_number: String(data.get('plate_number') || '').trim(),
                    registration_valid_until: String(data.get('registration_valid_until') || ''),
                    drivers_license_number: String(data.get('drivers_license_number') || '').trim(),
                    serial_number: String(data.get('serial_number') || '').trim(),
                });
                if (!/^\d{11}$/.test(payload.phone)) {
                    throw new Error('Mobile number must contain exactly 11 digits.');
                }
                const photo = data.get('photo');
                if (!(photo instanceof File) || !photo.size) {
                    throw new Error('A Rider profile photo is required.');
                }
                if (!['image/jpeg', 'image/png', 'image/webp'].includes(photo.type) || photo.size > 2 * 1024 * 1024) {
                    throw new Error('Choose a JPEG, PNG, or WebP profile photo no larger than 2 MB.');
                }
                payload.photo_base64 = await readPhoto(photo);
                const serviceAreaId = String(data.get('service_area_id') || '');
                if (serviceAreaId) payload.service_area_id = Number(serviceAreaId);
            }
            const result = await request('admin/accounts/create.php', {method: 'POST', body: payload});
            dialog.close();
            accountForm.reset();
            updateRiderFields();
            showMessage(`AEX account created.${result.account.status === 'Pending' ? ' It is pending NAV approval and cannot sign in until approved.' : ' It can sign in immediately.'}`);
            await openModule(activeModule);
        } catch (error) {
            showMessage(error.message, true);
        } finally {
            submit.disabled = false;
        }
    }

    document.querySelectorAll('[data-module]').forEach((button) => {
        button.addEventListener('click', () => openModule(button.dataset.module));
    });
    document.getElementById('axma-close-account').addEventListener('click', () => dialog.close());
    accountForm.elements.role.addEventListener('change', updateRiderFields);
    accountForm.addEventListener('submit', submitAccount);

    document.getElementById('axma-sign-out').addEventListener('click', async () => {
        try {
            if (token) await request('auth/logout.php', {method: 'POST'});
        } catch (error) {
            showMessage(`The server could not revoke the session. The local session was cleared. ${error.message}`, true);
        } finally {
            sessionStorage.removeItem(tokenKey);
            window.location.assign(adminRoot);
        }
    });

    window.addEventListener('popstate', () => {
        const current = window.location.hash.slice(1).toLowerCase();
        openModule(moduleNames[current] ? current : 'dashboard', {push: false});
    });

    if (!token) {
        window.location.replace(adminRoot);
        return;
    }

    request('auth/me.php').then(async (result) => {
        currentUser = result.user;
        if (currentUser.role !== 'AXMA') {
            const directories = {CEO: 'CEO', AXMA: 'AXMA', AEX: 'EXA', NAV: 'NAV', BCS: 'BCS', BNK: 'BNK'};
            sessionStorage.removeItem(tokenKey);
            const target = directories[currentUser.role]
                ? new URL(`${directories[currentUser.role]}/dashboard`, adminRoot)
                : adminRoot;
            window.location.replace(target);
            return;
        }
        userLabel.textContent = `${currentUser.first_name} ${currentUser.last_name}`;
        const options = await request('admin/account-creation-options.php');
        const serviceArea = accountForm.elements.service_area_id;
        options.vehicle_types.forEach((type) => {
            const option = element('option', type);
            option.value = type;
            accountForm.elements.vehicle_type.append(option);
        });
        options.service_areas.forEach((area) => {
            const option = element('option', area.name);
            option.value = area.id;
            serviceArea.append(option);
        });
        const pathModule = window.location.hash.slice(1).toLowerCase();
        await openModule(moduleNames[pathModule] ? pathModule : 'dashboard', {push: false});
    }).catch((error) => {
        sessionStorage.removeItem(tokenKey);
        showMessage(error.message, true);
        window.location.replace(adminRoot);
    });
})();
</script>
</body>
</html>
