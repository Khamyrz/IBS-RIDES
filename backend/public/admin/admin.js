(() => {
  'use strict';

  const adminRoot = new URL('./', document.currentScript.src);
  const apiBase = new URL('../api/', adminRoot).toString().replace(/\/$/, '');
  const loginPanel = document.querySelector('#loginPanel');
  const rolePicker = document.querySelector('#rolePicker');
  const roleButtons = document.querySelectorAll('[data-login-role]');
  const loginDialog = document.querySelector('#loginDialog');
  const loginDialogTitle = document.querySelector('#loginDialogTitle');
  const closeLoginDialogButton = document.querySelector('#closeLoginDialog');
  const loginForm = document.querySelector('#loginForm');
  const registrationForm = document.querySelector('#registrationForm');
  const showRegistrationButton = document.querySelector('#showRegistration');
  const cancelRegistrationButton = document.querySelector('#cancelRegistration');
  const workspace = document.querySelector('#workspace');
  const navigation = document.querySelector('#navigation');
  const moduleContent = document.querySelector('#moduleContent');
  const currentUser = document.querySelector('#currentUser');
  const roleBadge = document.querySelector('#roleBadge');
  const pageTitle = document.querySelector('#pageTitle');
  const accountArea = document.querySelector('#accountArea');
  const signOutButton = document.querySelector('#signOut');
  // Two modules are real page files inside the role folder, so the address bar
  // can point straight at them and a reload lands on the same screen.
  const moduleForPage = {dashboard: 'dashboard', setter: 'setter', topup: 'topup', transactions: 'transactions'};
  const pageForModule = {dashboard: 'dashboard', setter: 'Setter', topup: 'topup', transactions: 'transactions'};

  function moduleFromPath(pathname) {
    const last = (pathname.split('/').filter(Boolean).pop() || '').replace(/\.php$/i, '').toLowerCase();

    return moduleForPage[last] || '';
  }

  const isWorkspacePage = moduleFromPath(window.location.pathname) !== '';
  const alertDialog = Swal.mixin({
    buttonsStyling: false,
    focusConfirm: false,
    customClass: {
      popup: 'ibs-swal-popup',
      title: 'ibs-swal-title',
      htmlContainer: 'ibs-swal-message',
      confirmButton: 'button button-primary ibs-swal-button',
      cancelButton: 'button button-quiet ibs-swal-button',
    },
  });
  const invalidForms = new WeakSet();
  let token = sessionStorage.getItem('ibs-token');
  let user = null;
  let activeModule = '';
  let loginLockAlertPending = false;
  let loginAttemptAlertPending = false;

  const moduleNames = {
    dashboard: 'Dashboard',
    accounts: 'Accounts & operations',
    reports: 'Reports',
    setter: 'Setter',
    topup: 'Top up points',
    transactions: 'Top-up transactions',
    bcs: 'BCS finance',
    bnk: 'BNK banking & debts',
  };
  const dashboardDirectories = {
    CEO: 'CEO',
    AXMA: 'AXMA',
    AEX: 'EXA',
    NAV: 'NAV',
    BCS: 'BCS',
    BNK: 'BNK',
  };
  let selectedLoginRole = null;

  function dashboardUrl(role) {
    const directory = dashboardDirectories[role];
    if (!directory) throw new Error('This role does not have administration portal access.');
    return new URL(`${directory}/dashboard`, adminRoot).toString();
  }

  async function request(path, {method = 'GET', body, anonymous = false} = {}) {
    const headers = {Accept: 'application/json'};
    if (body !== undefined) headers['Content-Type'] = 'application/json';
    if (!anonymous && token) headers.Authorization = `Bearer ${token}`;

    let response;
    try {
      response = await fetch(`${apiBase}/${path}`, {
        method,
        headers,
        body: body === undefined ? undefined : JSON.stringify(body),
        cache: 'no-store',
      });
    } catch {
      throw new Error('The API could not be reached. Check the XAMPP server.');
    }

    let result;
    try {
      result = await response.json();
    } catch {
      throw new Error(`The API returned an invalid response (${response.status}).`);
    }
    if (!response.ok) throw new Error(result.error || `Request failed (${response.status}).`);
    return result;
  }

  function focusAlertContent(popup) {
    const target = popup.querySelector('.swal2-input, .ibs-swal-message') || popup;
    target.tabIndex = 0;
    window.setTimeout(() => target.focus({preventScroll: true}), 50);
  }

  async function showMessage(
    message,
    isError = false,
    title = null,
    {resumeLogin: reopenLogin = true} = {},
  ) {
    const loginWasOpen = loginDialog?.open;
    const resumeLogin = reopenLogin && loginWasOpen;
    if (loginWasOpen) loginDialog.close();
    // A modal <dialog> sits in the browser's top layer, which paints over every
    // z-index the alert container can reach, so a message raised while a record
    // dialog is open only appears once the admin closes it. The dialogs are
    // taken out for the duration of the alert and put back afterwards, with the
    // form still holding whatever was typed into it.
    const parked = [...document.querySelectorAll('dialog[open]')]
      .filter((dialog) => dialog !== loginDialog);
    parked.forEach((dialog) => dialog.close());
    try {
      await alertDialog.fire({
        icon: isError ? 'error' : 'success',
        title: title || (isError ? 'Something went wrong' : 'Success'),
        text: message,
        confirmButtonText: 'OK',
        didOpen: focusAlertContent,
      });
    } finally {
      parked.forEach((dialog) => {
        if (dialog.isConnected) dialog.showModal();
      });
      if (resumeLogin && loginPanel && !loginPanel.hidden) {
        loginDialog.showModal();
        loginForm.elements.email.focus();
      }
    }
  }

  window.addEventListener('ibs:login-lock', (event) => {
    const message = event.detail?.message;
    if (typeof message === 'string' && message) {
      loginLockAlertPending = true;
      void showMessage(message, true, 'Sign-in temporarily locked', {
        resumeLogin: false,
      }).finally(() => {
        const overlay = document.getElementById('loginLockoutOverlay');
        if (overlay && !overlay.hidden) overlay.focus({preventScroll: true});
        loginLockAlertPending = false;
      });
    }
  });

  window.addEventListener('ibs:login-attempts', (event) => {
    const message = event.detail?.message;
    if (typeof message === 'string' && message) {
      loginAttemptAlertPending = true;
      void showMessage(message, true, 'Sign-in attempt unsuccessful').finally(() => {
        loginAttemptAlertPending = false;
      });
    }
  });

  document.addEventListener('invalid', (event) => {
    event.preventDefault();
    const form = event.target.form;
    if (form && !invalidForms.has(form)) {
      invalidForms.add(form);
      showMessage(event.target.validationMessage, true).then(() => invalidForms.delete(form));
    }
  }, true);

  document.addEventListener('input', (event) => {
    if (event.target.form) invalidForms.delete(event.target.form);
  });

  function element(tag, text, className) {
    const node = document.createElement(tag);
    if (text !== undefined && text !== null) node.textContent = String(text);
    if (className) node.className = className;
    return node;
  }

  function buildTable(headers, rows) {
    if (!rows.length) return element('p', 'No records yet.', 'empty');
    const wrapper = element('div', undefined, 'table-wrap');
    const table = document.createElement('table');
    const head = document.createElement('thead');
    const headerRow = document.createElement('tr');
    headers.forEach((header) => headerRow.append(element('th', header)));
    head.append(headerRow);
    table.append(head);
    const body = document.createElement('tbody');
    rows.forEach((cells) => {
      const row = document.createElement('tr');
      cells.forEach((cell) => {
        const td = document.createElement('td');
        if (cell instanceof Node) td.append(cell);
        else td.textContent = cell === null || cell === undefined || cell === '' ? '—' : String(cell);
        row.append(td);
      });
      body.append(row);
    });
    table.append(body);
    wrapper.append(table);
    return wrapper;
  }

  function card(title, content) {
    const panel = element('section', undefined, 'card');
    panel.append(element('h3', title));
    if (content) panel.append(content);
    return panel;
  }

  function field(label, name, {
    type = 'text', required = true, placeholder = '', options, minLength, maxLength, value, min, step,
  } = {}) {
    const wrapper = element('label', label);
    let control;
    if (options) {
      control = document.createElement('select');
      options.forEach(([value, title]) => {
        const option = element('option', title);
        option.value = value;
        control.append(option);
      });
    } else {
      control = document.createElement(type === 'textarea' ? 'textarea' : 'input');
      if (type !== 'textarea') control.type = type;
      if (placeholder) control.placeholder = placeholder;
    }
    control.name = name;
    if (required) control.required = true;
    if (minLength !== undefined) control.minLength = minLength;
    if (maxLength !== undefined) control.maxLength = maxLength;
    if (min !== undefined) control.min = min;
    if (step !== undefined) control.step = step;
    // A prefilled control is what lets one modal serve an existing record
    // instead of only a new one.
    if (value !== undefined && value !== null) control.value = String(value);
    wrapper.append(control);
    return wrapper;
  }

  function value(data, key) {
    return String(data.get(key) || '').trim();
  }

  function number(data, key) {
    const parsed = Number(value(data, key));
    if (!Number.isFinite(parsed)) throw new Error(`Enter a valid ${key.replaceAll('_', ' ')}.`);
    return parsed;
  }

  function readFileAsBase64(file) {
    return new Promise((resolve, reject) => {
      const reader = new FileReader();
      reader.onload = () => resolve(String(reader.result).replace(/^data:[^;]+;base64,/, ''));
      reader.onerror = () => reject(new Error('Could not read the selected profile photo.'));
      reader.readAsDataURL(file);
    });
  }

  function form(title, fields, submitLabel, onSubmit) {
    const content = document.createElement('form');
    content.className = 'form-grid';
    fields.forEach((item) => content.append(item));
    const actions = element('div', undefined, 'form-actions');
    const submit = element('button', submitLabel, 'button button-primary');
    submit.type = 'submit';
    actions.append(submit);
    content.append(actions);
    content.addEventListener('submit', async (event) => {
      event.preventDefault();
      submit.disabled = true;
      try {
        await onSubmit(new FormData(content));
      } catch (error) {
        await showMessage(error.message, true);
      } finally {
        submit.disabled = false;
      }
    });
    return card(title, content);
  }

  /// A form that only exists inside a modal, for acting on one record that is
  /// already on screen. The dialog closes itself once the submit resolves, so a
  /// rejected call leaves the half-typed form open for the admin to correct.
  function modalForm(titleText, summary, fields, submitLabel, onSubmit) {
    const dialog = element('dialog', undefined, 'account-create-dialog');
    const header = element('div', undefined, 'account-create-header');
    header.append(
      element('h2', titleText),
      (() => {
        const close = element('button', 'Close', 'button button-quiet');
        close.type = 'button';
        close.addEventListener('click', () => dialog.close());
        return close;
      })(),
    );
    const content = form(titleText, fields, submitLabel, async (data) => {
      await onSubmit(data);
      dialog.close();
    });
    dialog.append(header, ...(summary ? [element('p', summary, 'account-guidance')] : []), content);
    return dialog;
  }

  function availableModules(role) {
    // The Setter holds the commission and the Top-up page holds points, and only
    // the CEO may move either.
    if (role === 'CEO') return ['dashboard', 'accounts', 'reports', 'setter', 'topup', 'transactions'];
    if (['AXMA', 'AEX', 'NAV'].includes(role)) return ['dashboard', 'accounts', 'reports'];
    if (role === 'BCS') return ['bcs'];
    if (role === 'BNK') return ['bnk'];
    return [];
  }

  function moduleUrl(module) {
    const directory = dashboardDirectories[user.role];

    return new URL(`${directory}/${pageForModule[module] || 'dashboard'}`, adminRoot).toString();
  }

  function renderNavigation() {
    navigation.replaceChildren();
    availableModules(user.role).forEach((module) => {
      const button = element('button', moduleNames[module]);
      button.type = 'button';
      button.classList.toggle('active', activeModule === module);
      button.addEventListener('click', () => openModule(module));
      navigation.append(button);
    });
  }

  async function openModule(module, {push = true} = {}) {
    activeModule = module;
    if (push && window.history && window.history.pushState) {
      const url = moduleUrl(module);
      if (url !== window.location.href) window.history.pushState({module}, '', url);
    }
    pageTitle.textContent = moduleNames[module] || 'Dashboard';
    renderNavigation();
    moduleContent.replaceChildren(element('p', 'Loading…', 'empty'));
    try {
      if (module === 'dashboard') await renderDashboard();
      else if (module === 'accounts') await renderAccounts();
      else if (module === 'reports') await renderReports();
      else if (module === 'setter') await renderSetter();
      else if (module === 'topup') await renderTopup();
      else if (module === 'transactions') await renderTransactions();
      else if (module === 'bcs') await renderBcs();
      else if (module === 'bnk') await renderBnk();
    } catch (error) {
      moduleContent.replaceChildren();
      await showMessage(error.message, true);
    }
  }

  window.addEventListener('popstate', () => {
    if (!user) return;
    const module = moduleFromPath(window.location.pathname);
    if (module && module !== activeModule && availableModules(user.role).includes(module)) {
      openModule(module, {push: false});
    }
  });

  function metricCard(title, value) {
    const panel = element('section', undefined, 'card metric-card');
    panel.append(element('strong', value), element('span', title));
    return panel;
  }

  async function renderDashboard() {
    if (user.role === 'CEO') {
      const [topups, earnings, accountOptions, points] = await Promise.all([
        request('admin/topup/requests.php'),
        request('admin/earnings.php'),
        request('admin/account-creation-options.php'),
        request('admin/points.php'),
      ]);
      const pendingCount = topups.requests.filter((row) => row.status === 'Pending').length;
      const currentPointsBalance = points.accounts
        .reduce((sum, account) => sum + Number(account.balance), 0);
      const pendingTopups = metricCard('Top-up requests waiting', pendingCount);
      pendingTopups.classList.add('topup-request-card');
      const pointsBalance = metricCard('Rider/Commuter points remaining', `${currentPointsBalance.toFixed(2)} pts`);
      const topupMetrics = element('div', undefined, 'dashboard-metrics');
      topupMetrics.append(pendingTopups, pointsBalance);
      const accountCreateControl = createAccountForm(
        () => openModule('dashboard'),
        accountOptions,
        '+',
        true,
      );
      accountCreateControl.classList.add('account-create-giant-control');
      moduleContent.replaceChildren(
        element('p', `Welcome, ${user.first_name}. Here's your organization overview.`, 'muted dashboard-welcome'),
        topupMetrics,
        renderEarningsSection(earnings),
        accountCreateControl,
      );
      return;
    }

    const [reports, accounts, vehicles, accountOptions] = await Promise.all([
      request('admin/reports.php'),
      request('admin/accounts/list.php'),
      request('admin/vehicles.php'),
      request('admin/account-creation-options.php'),
    ]);
    const countStatus = (status) => reports.accounts
      .filter((row) => row.status === status)
      .reduce((sum, row) => sum + Number(row.total), 0);
    const totalAccounts = reports.accounts.reduce((sum, row) => sum + Number(row.total), 0);
    const activeRideStatuses = new Set(['Accepted', 'Arriving', 'In Progress']);
    const activeRides = reports.rides
      .filter((row) => activeRideStatuses.has(row.status))
      .reduce((sum, row) => sum + Number(row.total), 0);
    const pendingVehicles = vehicles.vehicles.filter((vehicle) => vehicle.status === 'Pending Approval');
    const pendingApprovals = accounts.accounts.filter(
      (account) => !account.approved && ['Pending', 'Active'].includes(account.status),
    ).length;
    const metrics = element('div', undefined, 'dashboard-metrics');
    metrics.append(
      metricCard('Total accounts in scope', totalAccounts),
      metricCard('Active accounts', countStatus('Active')),
      metricCard('Pending accounts', countStatus('Pending')),
      metricCard('Accounts awaiting approval', pendingApprovals),
      metricCard('Active rides', activeRides),
      metricCard('Vehicles awaiting review', pendingVehicles.length),
    );
    const quickActions = element('div', undefined, 'dashboard-actions');
    quickActions.append(
      createAccountForm(() => openModule('dashboard'), accountOptions),
      actionButton('Manage accounts', 'button button-primary', () => openModule('accounts')),
      actionButton('View reports', 'button button-quiet', () => openModule('reports')),
    );
    moduleContent.replaceChildren(
      element('p', `Welcome, ${user.first_name}. Here's your organization overview.`, 'muted dashboard-welcome'),
      metrics,
      quickActions,
      card('Accounts by role and status', buildTable(
        ['Role', 'Status', 'Accounts'],
        reports.accounts.map((row) => [row.role, row.status, row.total]),
      )),
      card('Ride activity', buildTable(
        ['Status', 'Rides'],
        reports.rides.map((row) => [row.status, row.total]),
      )),
      card('Recent accounts', buildTable(
        ['Name', 'Email', 'Role', 'Status'],
        accounts.accounts.slice(0, 8).map((account) => [
          `${account.first_name} ${account.last_name}`,
          account.email,
          account.role,
          element('span', account.status, `status ${account.status.replaceAll(' ', '-')}`),
        ]),
      )),
      card('Vehicles awaiting review', buildTable(
        ['Rider', 'Type', 'Make', 'Model', 'Plate'],
        vehicles.vehicles
          .filter((vehicle) => vehicle.status === 'Pending Approval')
          .map((vehicle) => [
            `${vehicle.first_name} ${vehicle.last_name}`,
            vehicle.vehicle_type, vehicle.make, vehicle.model, vehicle.plate_number,
          ]),
      )),
    );
  }

  function renderEarningsSection(data) {
    const ledger = data.ledger;
    const earningsCard = card('Top-up points and commissions');
    const ledgerCard = card(`Earnings calendar · ${ledger.month}`);
    const tableWrap = element('div', undefined, 'table-wrap');
    const ledgerTable = document.createElement('table');
    const tableHead = document.createElement('thead');
    const calendarRow = document.createElement('tr');
    const calendarCell = document.createElement('th');
    calendarCell.colSpan = 3;
    const calendarControls = element('div', undefined, 'earnings-calendar-controls');
    const monthInput = document.createElement('input');
    monthInput.type = 'month';
    monthInput.name = 'month';
    monthInput.value = ledger.month;
    monthInput.max = ledger.current_month;
    monthInput.required = true;
    monthInput.setAttribute('aria-label', 'Select earnings calendar month');
    const monthForm = document.createElement('form');
    monthForm.className = 'earnings-calendar-form';

    const changeMonth = async (month) => {
      if (!/^\d{4}-(0[1-9]|1[0-2])$/.test(month) || month > ledger.current_month) return;
      try {
        const selectedEarnings = await request(
          `admin/earnings.php?month=${encodeURIComponent(month)}`,
        );
        earningsCard.replaceWith(renderEarningsSection(selectedEarnings));
      } catch (error) {
        await showMessage(error.message, true);
      }
    };
    monthForm.addEventListener('submit', async (event) => {
      event.preventDefault();
      await changeMonth(monthInput.value);
    });
    const selectMonth = element('button', 'Select', 'button button-primary');
    selectMonth.type = 'submit';
    monthForm.append(monthInput, selectMonth);
    calendarControls.append(monthForm);
    calendarCell.append(calendarControls);
    calendarRow.append(calendarCell);

    const totalsRow = document.createElement('tr');
    const topupTotal = element(
      'th',
      peso(ledger.topup_payments_php),
      Number(ledger.topup_payments_php) > 0 ? 'earnings-ledger-total' : 'earnings-zero',
    );
    const commissionTotal = element('th');
    commissionTotal.append(element(
      'strong',
      `${ledger.ride_commission_points} pts`,
      Number(ledger.ride_commission_points) > 0 ? 'commission-highlight' : 'earnings-zero',
    ));
    totalsRow.append(element('th', ''), topupTotal, commissionTotal);
    const headingsRow = document.createElement('tr');
    ['Dates', 'Deposit', 'Ride commission'].forEach((label) => headingsRow.append(element('th', label)));
    tableHead.append(calendarRow, totalsRow, headingsRow);
    ledgerTable.append(tableHead);

    const tableBody = document.createElement('tbody');
    ledger.days.forEach((day) => {
      const row = document.createElement('tr');
      if (day.date === ledger.current_date) row.classList.add('earnings-today');
      const date = new Date(`${day.date}T00:00:00Z`).toLocaleDateString(undefined, {
        month: 'short',
        day: '2-digit',
        timeZone: 'UTC',
      });
      const commissionCell = element('td');
      commissionCell.append(element(
        'strong',
        `${day.ride_commission_points} pts`,
        Number(day.ride_commission_points) > 0 ? 'commission-highlight' : 'earnings-zero',
      ));
      row.append(
        element('td', date),
        element(
          'td',
          peso(day.topup_payments_php),
          Number(day.topup_payments_php) > 0 ? 'earnings-value' : 'earnings-zero',
        ),
        commissionCell,
      );
      tableBody.append(row);
    });
    ledgerTable.append(tableBody);
    tableWrap.append(ledgerTable);
    ledgerCard.append(tableWrap);
    ledgerCard.classList.add(
      'earnings-ledger',
      ledger.month === ledger.current_month ? 'current-month' : 'past-month',
    );

    earningsCard.append(
      element('p', 'Top-up payments and ride commissions by month.', 'muted'),
      ledgerCard,
    );

    return earningsCard;
  }

  async function renderSetter() {
    const settings = await request('admin/commission.php');
    function amountField(label, name, row) {
      const wrapper = field(`${label} (${currency} per ride)`, name, {type: 'number', placeholder: '0.00'});
      const input = wrapper.querySelector('input');
      input.min = '0';
      input.step = '0.01';
      input.value = row ? row.amount : '0.00';
      return wrapper;
    }

    const currency = settings.commission[0]?.currency || 'PHP';
    const commissionFields = settings.commission.map((row, index) =>
      amountField(row.vehicle_type, `commission_${index}`, row));
    const note = element(
      'p',
      'What each ride costs in points, by vehicle type. Both the commuter and the '
      + 'rider are charged this amount the moment a request is accepted, and it is '
      + 'not returned if the ride is later cancelled or completed. Zero means that '
      + 'type charges nothing.',
      'muted wide',
    );
    const saveForm = form(
      'Commission per ride',
      [note, ...commissionFields],
      'Save commission',
      async (data) => {
        await request('admin/commission/update.php', {
          method: 'POST',
          body: {
            commissions: settings.commission.map((row, index) => ({
              vehicle_type: row.vehicle_type,
              amount: value(data, `commission_${index}`),
            })),
          },
        });
        await showMessage('Ride commission saved.');
        await openModule('setter');
      },
    );
    const addTypeForm = form(
      'Add vehicle type',
      [field('Vehicle type name', 'name', {maxLength: 80})],
      'Add vehicle type',
      async (data) => {
        await request('admin/vehicle-types/create.php', {
          method: 'POST',
          body: {name: value(data, 'name').trim()},
        });
        await showMessage('Vehicle type added with a PHP 0.00 commission.');
        await openModule('setter');
      },
    );
    moduleContent.replaceChildren(
      saveForm,
      addTypeForm,
      card('Currently set', buildTable(
        ['Vehicle type', 'Commission per ride', 'Last change', 'Changed by'],
        settings.commission.map((row) => [
          row.vehicle_type, `${row.amount} ${row.currency}`, row.updated_at, row.updated_by,
        ]),
      )),
    );
  }

  function pointsCell(balance) {
    const text = Number(balance).toFixed(2);

    return Number(balance) < 0 ? element('span', `${text} in debt`, 'points-debt') : element('span', text);
  }

  async function renderTopup() {
    const [data, earnings] = await Promise.all([
      request('admin/points.php'),
      request('admin/earnings.php'),
    ]);
    const signed = (row) => `${row.entry_type === 'Credit' ? '+' : '-'}${row.amount}`;
    const holding = data.accounts.filter((account) => Number(account.balance) !== 0).length;
    const owing = data.accounts.filter((account) => Number(account.balance) < 0).length;
    const circulation = data.accounts.reduce((sum, account) => sum + Number(account.balance), 0);
    const metrics = element('div', undefined, 'dashboard-metrics');
    metrics.append(
      metricCard('Riders and commuters', data.accounts.length),
      metricCard('Accounts with points', holding),
      metricCard('Accounts in debt', owing),
      metricCard('Points in circulation', circulation.toFixed(2)),
    );

    const accountField = field('Account', 'user_id', {
      options: [
        ['', 'Choose a rider or commuter'],
        ...data.accounts.map((account) => [
          String(account.user_id),
          `${account.name} — ${account.role}, ${account.email} (${Number(account.balance).toFixed(2)} pts)`,
        ]),
      ],
    });
    const amountField = field('Points to add', 'amount', {
      type: 'number', placeholder: '0.00', min: '1', step: '0.01',
    });
    const noteField = field('Reason (optional)', 'note', {
      required: false,
      maxLength: 255,
      placeholder: 'Cash received at the terminal',
    });
    const topupForm = form(
      'Give points',
      [accountField, amountField, noteField],
      'Add points',
      async (values) => {
        await request('admin/points/topup.php', {
          method: 'POST',
          body: {
            user_id: Number(value(values, 'user_id')),
            amount: value(values, 'amount'),
            note: value(values, 'note') || 'Points topped up',
          },
        });
        await showMessage('Points added.');
        await openModule('topup');
      },
    );
    const deductionField = field('Deduction per approved top-up (points)', 'deduction_points', {
      type: 'number',
      min: '0',
      step: '0.01',
      value: earnings.settings.deduction_points,
    });
    const deductionForm = form(
      'Set points deduction',
      [
        element(
          'p',
          'Set the fixed number of points retained from each approved Rider or Commuter top-up. '
            + 'The remaining points are credited to the account. Zero disables the deduction.',
          'muted wide',
        ),
        deductionField,
        element(
          'p',
          earnings.settings.updated_at
            ? `Last updated ${earnings.settings.updated_at}${earnings.settings.updated_by ? ` by ${earnings.settings.updated_by}` : ''}.`
            : 'No custom deduction has been set.',
          'muted wide',
        ),
      ],
      'Save deduction',
      async (values) => {
        await request('admin/earnings/topup-settings.php', {
          method: 'POST',
          body: {deduction_points: value(values, 'deduction_points')},
        });
        await showMessage('Top-up points deduction saved.');
        await openModule('topup');
      },
    );

    const reasonField = (name) => field('Reason for the account (optional)', name, {
      required: false,
      maxLength: 255,
      placeholder: 'Entered in error',
    });

    // Every row carries its own three dialogs. They live in one host at the end
    // of the module so the table stays scrollable, and a reload drops them with
    // everything else in moduleContent.
    const dialogHost = element('div', undefined, 'ledger-dialogs');
    const rowActions = (row) => {
      const cell = element('div', undefined, 'row-actions');
      const register = (label, className, dialog) => {
        const trigger = element('button', label, `button ${className}`);
        trigger.type = 'button';
        trigger.addEventListener('click', () => dialog.showModal());
        cell.append(trigger);
        dialogHost.append(dialog);
      };
      const report = async (message) => {
        await showMessage(message);
        await openModule('topup');
      };

      if (!Number(row.reverts_transaction_id) && !Number(row.reverted)) {
        register('Revert', 'button-soft', modalForm(
          `Revert entry #${row.id}`,
          `This appends the opposite of ${signed(row)} points for ${row.name} and leaves `
          + 'the original entry on the ledger, so the history still shows both.',
          [reasonField('note')],
          'Revert entry',
          async (values) => {
            const result = await request('admin/points/revert.php', {
              method: 'POST',
              body: {transaction_id: row.id, note: value(values, 'note')},
            });
            await report(`Entry reverted. New balance: ${result.balance}.`);
          },
        ));
      }
      register('Edit', 'button-quiet', modalForm(
        `Edit entry #${row.id}`,
        `The ${row.kind.toLowerCase()} of ${signed(row)} points for ${row.name}. Changing the `
        + 'amount re-derives the balance shown on every later entry for this account.',
        [
          field('Points', 'amount', {type: 'number', value: row.amount, min: '0.01', step: '0.01'}),
          field('Reason', 'note', {value: row.note || '', required: false, maxLength: 255}),
        ],
        'Save entry',
        async (values) => {
          const result = await request('admin/points/update.php', {
            method: 'POST',
            body: {
              transaction_id: row.id,
              amount: value(values, 'amount'),
              note: value(values, 'note'),
            },
          });
          await report(`Entry updated. New balance: ${result.balance}.`);
        },
      ));
      register('Delete', 'button-danger', modalForm(
        `Delete entry #${row.id}`,
        'This removes the entry outright and re-derives the account balance from the rows that '
        + 'are left. Any reversal of it is deleted with it. The account is told what was removed.',
        [reasonField('note')],
        'Delete entry',
        async (values) => {
          const result = await request('admin/points/delete.php', {
            method: 'POST',
            body: {transaction_id: row.id, note: value(values, 'note')},
          });
          await report(`Entry deleted. New balance: ${result.balance}.`);
        },
      ));
      return cell;
    };

    moduleContent.replaceChildren(
      element(
        'p',
        'Every ride is charged to both the commuter and the rider the moment it is '
        + 'accepted, at the amount set in the Setter for the rider’s vehicle type. '
        + 'Accounts go into debt instead of blocking a ride, so top points up here '
        + 'before a rider starts work.',
        'muted dashboard-welcome',
      ),
      metrics,
      topupForm,
      deductionForm,
      card('Point balances', buildTable(
        ['Role', 'Account', 'Email', 'Balance', 'Last change'],
        data.accounts.map((account) => [
          account.role, account.name, account.email, pointsCell(account.balance), account.last_change,
        ]),
      )),
      card('Recent changes', buildTable(
        ['When', 'Account', 'Role', 'Change', 'Points', 'Balance after', 'By', 'Note', 'Actions'],
        data.transactions.map((row) => [
          row.created_at, row.name, row.role,
          row.reverted ? `${row.kind} · reverted` : row.kind,
          signed(row), pointsCell(row.balance_after),
          row.created_by, row.note, rowActions(row),
        ]),
      )),
      dialogHost,
    );
  }

  // ---------------------------------------------------------------------------
  // TOP-UP TRANSACTIONS: the user's proof arrives, the CEO decides, the photo
  // is deleted and the row stays behind as the printable receipt.
  // ---------------------------------------------------------------------------

  const peso = (amount) => `₱${Number(amount).toFixed(2)}`;

  function escapeHtml(text) {
    return String(text ?? '').replace(/[&<>"']/g, (ch) => (
      {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[ch]
    ));
  }

  /// The receipt in the same shape as the payment slips the proofs come from:
  /// a rounded card, label left / value right, a rule before the total. Opens
  /// in its own window so the browser's Print / Save as PDF produces it alone.
  function printReceipt(row) {
    const win = window.open('', '_blank');
    if (!win) {
      showMessage('Allow pop-ups for this site to print the receipt.', true);
      return;
    }
    const line = (label, value) => `<div class="row"><span>${escapeHtml(label)}</span><strong>${escapeHtml(value)}</strong></div>`;
    const html = `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Receipt ${escapeHtml(row.reference)}</title>
<style>
  body { font-family: system-ui, -apple-system, "Segoe UI", sans-serif; background: #f4f5f7; margin: 0; padding: 32px 16px; color: #1c1c1e; }
  .receipt { max-width: 430px; margin: 0 auto; background: #f8f9fb; border: 1px solid #c6c8cc; border-radius: 26px; padding: 30px 28px; }
  .row { display: flex; justify-content: space-between; gap: 18px; padding: 7px 0; font-size: 15px; }
  .row span { color: #2c2c2e; }
  .row strong { text-align: right; font-weight: 600; overflow-wrap: anywhere; }
  .total { border-top: 1px solid #d8dade; margin-top: 14px; padding-top: 14px; }
  .total strong { font-size: 17px; }
  .print-bar { max-width: 430px; margin: 0 auto 14px; text-align: right; }
  .print-bar button { font: inherit; padding: 8px 18px; border-radius: 10px; border: 1px solid #c6c8cc; background: #fff; cursor: pointer; }
  @media print { body { background: #fff; padding: 0; } .print-bar { display: none; } .receipt { border-color: #999; } }
</style>
</head>
<body>
<div class="print-bar"><button onclick="window.print()">Print / Save as PDF</button></div>
<div class="receipt">
  ${line('Order ID', row.reference)}
  ${line('Nickname', row.nickname)}
  ${line('Account ID', `#${row.user_id}`)}
  ${line('Email', row.email)}
  ${line('Item Name', 'Points top-up')}
  ${line('Status', row.status)}
  ${line('Amount Sent', peso(row.amount))}
  ${row.points_amount !== null && row.points_amount !== undefined ? line('Points Credited', peso(row.points_amount)) : ''}
  ${line('Transaction Time', row.created_at)}
  ${row.decided_at ? line(row.status === 'Completed' ? 'Points Sent At' : 'Decided At', row.decided_at) : ''}
  ${line('Payment Method', row.channel_name)}
  ${line('Send To', row.channel_account_number)}
  <div class="row total"><span>Total</span><strong>${escapeHtml(peso(row.amount))}</strong></div>
</div>
</body>
</html>`;
    win.document.write(html);
    win.document.close();
  }

  let pendingReviewId = null;

  function topupReviewDialog(row, report, settings) {
    const dialog = element('dialog', undefined, 'account-create-dialog');
    const header = element('div', undefined, 'account-create-header');
    const close = element('button', 'Close', 'button button-quiet');
    close.type = 'button';
    close.addEventListener('click', () => dialog.close());
    header.append(element('h2', `Top-up ${row.reference}`), close);
    dialog.append(header);
    dialog.append(element(
      'p',
      `${row.nickname} (${row.email}) sent ${peso(row.amount)} via ${row.channel_name} `
      + `· ${row.channel_account_number} at ${row.created_at}. The proof photo is deleted `
      + 'once you decide; the transaction row stays as the receipt.',
      'account-guidance',
    ));
    if (row.proof_path) {
      const proof = document.createElement('img');
      proof.src = `${apiBase}/${row.proof_path}`;
      proof.alt = 'Proof of payment';
      proof.style.maxWidth = '100%';
      proof.style.borderRadius = '12px';
      dialog.append(proof);
    }
    const deduction = Number(settings.deduction_points);
    const deductionNote = element(
      'p',
      `The current fixed deduction is ${deduction.toFixed(2)} points. The recipient will receive the amount you enter minus this deduction.`,
      'muted wide',
    );
    const approve = form(
      'Send points',
      [
        field('Points to award (before deduction)', 'amount', {type: 'number', value: row.amount, min: '0.01', step: '0.01'}),
        deductionNote,
        field('Note (optional)', 'note', {required: false, maxLength: 255, placeholder: 'Verified against the proof'}),
      ],
      'Approve & send points',
      async (values) => {
        await request('admin/topup/decide.php', {
          method: 'POST',
          body: {
            request_id: Number(row.id),
            decision: 'complete',
            amount: value(values, 'amount'),
            note: value(values, 'note'),
          },
        });
        dialog.close();
        const netPoints = Number(value(values, 'amount')) - deduction;
        await report(
          `${netPoints.toFixed(2)} points credited for ${row.reference}; `
          + `${deduction.toFixed(2)} points retained. The proof photo was deleted and the receipt kept.`,
        );
      },
    );
    approve.append(actionButton('Reject request', 'button button-danger', async () => {
      await request('admin/topup/decide.php', {
        method: 'POST',
        body: {request_id: Number(row.id), decision: 'reject', note: 'Rejected by administrator'},
      });
      dialog.close();
      await report(`Request ${row.reference} rejected. The account was told.`);
    }));
    dialog.append(approve);
    return dialog;
  }

  function topupChannelDialog(existing, onSaved) {
    return modalForm(
      existing ? `Edit ${existing.name}` : 'Add receive account',
      'The number riders and commuters see in the app and send their top-up to. '
      + 'Show it in full: it is the address money is sent to.',
      [
        field('Method', 'name', {value: existing?.name, placeholder: 'GCash', maxLength: 80}),
        field('Account name', 'account_name', {value: existing?.account_name, maxLength: 160}),
        field('Account number', 'account_number', {value: existing?.account_number, maxLength: 64}),
        field('Status', 'status', {
          options: [['Active', 'Active'], ['Inactive', 'Inactive']],
          value: existing?.status || 'Active',
        }),
      ],
      existing ? 'Save account' : 'Add account',
      async (values) => {
        await request('admin/topup/channel-save.php', {
          method: 'POST',
          body: {
            id: existing ? Number(existing.id) : undefined,
            name: value(values, 'name'),
            account_name: value(values, 'account_name'),
            account_number: value(values, 'account_number'),
            status: value(values, 'status'),
          },
        });
        await onSaved();
      },
    );
  }

  async function renderTransactions() {
    const [data, channelData, earnings, points] = await Promise.all([
      request('admin/topup/requests.php'),
      request('admin/topup/channels.php'),
      request('admin/earnings.php'),
      request('admin/points.php'),
    ]);
    const rows = data.requests;
    const channels = channelData.channels;
    const pending = rows.filter((row) => row.status === 'Pending');
    const completed = rows.filter((row) => row.status === 'Completed');
    const rejected = rows.filter((row) => row.status === 'Rejected');
    const remainingPoints = points.accounts
      .reduce((sum, account) => sum + Number(account.balance), 0);
    const metrics = element('div', undefined, 'dashboard-metrics');
    metrics.append(
      metricCard('Waiting for review', pending.length),
      metricCard('Completed', completed.length),
      metricCard('Rejected', rejected.length),
      metricCard('Rider/Commuter points remaining', `${remainingPoints.toFixed(2)} pts`),
    );

    const dialogHost = element('div', undefined, 'ledger-dialogs');
    const report = async (message) => {
      await showMessage(message);
      await openModule('transactions');
    };
    const rowActions = (row) => {
      const cell = element('div', undefined, 'row-actions');
      if (row.status === 'Pending') {
        const review = element('button', 'Review', 'button button-primary');
        review.type = 'button';
        const dialog = topupReviewDialog(row, report, earnings.settings);
        review.addEventListener('click', () => dialog.showModal());
        dialogHost.append(dialog);
        cell.append(review);
      } else {
        cell.append(actionButton('Receipt', 'button button-quiet', () => printReceipt(row)));
      }
      return cell;
    };

    const channelRows = channels.map((channel) => {
      const edit = element('button', 'Edit', 'button button-quiet');
      edit.type = 'button';
      const dialog = topupChannelDialog(channel, async () => {
        await showMessage('Receive account saved.');
        await openModule('transactions');
      });
      edit.addEventListener('click', () => dialog.showModal());
      dialogHost.append(dialog);
      return [
        channel.name, channel.account_name, channel.account_number,
        element('span', channel.status, `status ${channel.status}`), edit,
      ];
    });
    const addChannel = actionButton('Add receive account', 'button button-primary', async () => {
      const dialog = topupChannelDialog(null, async () => {
        await showMessage('Receive account added.');
        await openModule('transactions');
      });
      dialogHost.append(dialog);
      dialog.showModal();
    });
    const channelsCard = card('Receive accounts', buildTable(
      ['Method', 'Account name', 'Number', 'Status', 'Actions'], channelRows,
    ));
    channelsCard.append(addChannel);

    moduleContent.replaceChildren(
      element(
        'p',
        'Top-ups sent by riders and commuters with their proof of payment. Review the '
        + 'photo, send the points, and the photo is deleted while the row stays as the '
        + 'receipt — amount, the time it was sent, and the time you sent the points.',
        'muted dashboard-welcome',
      ),
      metrics,
      channelsCard,
      card('Top-up requests', buildTable(
        ['Order ID', 'Account', 'Amount sent', 'Points awarded', 'Points deducted', 'Points credited', 'Current points balance', 'Send to', 'Status', 'Sent at', 'Decided at', 'Actions'],
        rows.map((row) => [
          row.reference,
          `${row.nickname} · ${row.email}`,
          peso(row.amount),
          row.points_awarded === null || row.points_awarded === undefined ? '—' : `${row.points_awarded} pts`,
          row.points_deducted === null || row.points_deducted === undefined ? '—' : `${row.points_deducted} pts`,
          row.points_amount === null || row.points_amount === undefined ? '—' : `${row.points_amount} pts`,
          `${Number(row.current_points_balance ?? 0).toFixed(2)} pts`,
          `${row.channel_name} · ${row.channel_account_number}`,
          element('span', row.status, `status ${row.status}`),
          row.created_at,
          row.decided_at,
          rowActions(row),
        ]),
      )),
      dialogHost,
    );

    if (pendingReviewId !== null) {
      const row = rows.find((item) => Number(item.id) === pendingReviewId);
      pendingReviewId = null;
      if (row && row.status === 'Pending') {
        const dialog = topupReviewDialog(row, report, earnings.settings);
        dialogHost.append(dialog);
        dialog.showModal();
      }
    }
  }

  /// The CEO dashboard hears a new top-up by itself: a quiet 15-second watch
  /// that raises one popup per new request, with the proof photo and the
  /// amount, and hands the review straight to the transactions module.
  let topupWatchTimer = null;
  function startTopupWatch() {
    if (!user || user.role !== 'CEO' || topupWatchTimer !== null) return;
    const tick = async () => {
      try {
        const data = await request('admin/topup/requests.php');
        const pending = data.requests.filter((row) => row.status === 'Pending');
        const newest = pending.reduce((max, row) => Math.max(max, Number(row.id)), 0);
        const seenKey = 'ibs-topup-popup-seen';
        const stored = sessionStorage.getItem(seenKey);
        if (stored === null) {
          // What was already waiting when the session opened is on the table,
          // not news; only arrivals after this moment raise a popup.
          sessionStorage.setItem(seenKey, String(newest));
          return;
        }
        if (newest <= Number(stored)) return;
        if (document.querySelector('dialog[open]')) return;
        sessionStorage.setItem(seenKey, String(newest));
        const row = pending.find((item) => Number(item.id) === newest);
        if (!row) return;
        const answer = await alertDialog.fire({
          title: 'New top-up request',
          html: `<p>${escapeHtml(row.nickname)} sent <strong>${escapeHtml(peso(row.amount))}</strong> `
            + `via ${escapeHtml(row.channel_name)}.</p>`,
          imageUrl: row.proof_path ? `${apiBase}/${row.proof_path}` : undefined,
          imageAlt: 'Proof of payment',
          showCancelButton: true,
          confirmButtonText: 'Review',
          cancelButtonText: 'Later',
          didOpen: focusAlertContent,
        });
        if (answer.isConfirmed) {
          pendingReviewId = newest;
          await openModule('transactions');
        }
      } catch {
        // A failed watch tick must never take the workspace down with it.
      }
    };
    tick();
    topupWatchTimer = window.setInterval(tick, 15000);
  }

  function actionButton(label, className, action) {
    const button = element('button', label, `button ${className}`);
    button.type = 'button';
    button.addEventListener('click', async () => {
      button.disabled = true;
      try {
        await action();
      } catch (error) {
        await showMessage(error.message, true);
      } finally {
        button.disabled = false;
      }
    });
    return button;
  }

  function createAccountForm(onCreated, accountOptions, triggerLabel = 'Create account', radial = false) {
    const roles = user.role === 'CEO'
      ? [
        ['AXMA', 'AXMA — Organizational administrator'],
        ['AEX', 'AEX — Unit administrator'],
        ['NAV', 'NAV — Operational administrator'],
        ['BCS', 'BCS'],
        ['BNK', 'BNK'],
        ['CLP', 'CLP — Rider'],
        ['CLB', 'CLB — Commuter'],
      ]
      : user.role === 'AXMA'
        ? [['AEX', 'AEX — Unit administrator']]
        : [['CLP', 'CLP — Rider'], ['CLB', 'CLB — Commuter']];

    const roleField = field('Account type', 'role', {options: roles});
    const unitField = field('Organizational unit', 'organizational_unit_id', {
      options: [
        ['', 'Select an organizational unit'],
        ...accountOptions.units.map((unit) => [
          String(unit.id),
          `${unit.organization_name} — ${unit.name} (ID ${unit.id})`,
        ]),
      ],
    });
    const serviceAreaField = field('Rider service area (optional)', 'service_area_id', {
      required: false,
      options: [['', 'No service area assigned']],
    });
    const photoField = field('Profile photo', 'photo', {type: 'file', required: false});
    const photoInput = photoField.querySelector('input');
    photoInput.accept = 'image/jpeg,image/png,image/webp';
    const middleNameField = field('Middle name', 'middle_name');
    const birthdateField = field('Birthdate', 'birthdate', {type: 'date'});
    const addressField = field('Address', 'address', {maxLength: 255});
    const mobileField = field('Mobile number (11 digits)', 'phone', {
      type: 'tel',
      maxLength: 32,
    });
    const mobileInput = mobileField.querySelector('input');
    const vehicleTypeField = field('Vehicle type', 'vehicle_type', {
      options: [
        ['', 'Choose a vehicle type'],
        ...(accountOptions.vehicle_types || []).map((type) => [type, type]),
      ],
      value: accountOptions.vehicle_types?.[0] || '',
    });
    const vehicleMakeField = field('Vehicle brand', 'vehicle_make', {maxLength: 80});
    const vehicleModelField = field('Vehicle model', 'vehicle_model', {maxLength: 80});
    const vehicleYearField = field('Year model', 'year_model', {
      type: 'number',
      min: 1900,
      max: 2100,
      step: 1,
    });
    const vehiclePlateField = field('Plate number', 'plate_number', {maxLength: 32});
    const registrationExpiryField = field(
      'Registration valid until',
      'registration_valid_until',
      {type: 'date'},
    );
    const driversLicenseField = field(
      "Driver's license number",
      'drivers_license_number',
      {maxLength: 80},
    );
    const serialNumberField = field('Vehicle serial number', 'serial_number', {maxLength: 80});
    const riderDetailsFields = [
      middleNameField,
      birthdateField,
      addressField,
      mobileField,
      vehicleTypeField,
      vehicleMakeField,
      vehicleModelField,
      vehicleYearField,
      vehiclePlateField,
      registrationExpiryField,
      driversLicenseField,
      serialNumberField,
    ];
    const roleSelect = roleField.querySelector('select');
    const unitSelect = unitField.querySelector('select');
    const serviceAreaSelect = serviceAreaField.querySelector('select');

    function updateServiceAreaOptions(unitId) {
      serviceAreaSelect.replaceChildren();
      const placeholder = element('option', 'No service area assigned');
      placeholder.value = '';
      serviceAreaSelect.append(placeholder);
      accountOptions.service_areas
        .filter((area) => String(area.organizational_unit_id) === String(unitId))
        .forEach((area) => {
          const option = element('option', `${area.name} (ID ${area.id})`);
          option.value = String(area.id);
          serviceAreaSelect.append(option);
        });
    }

    if (user.role !== 'CEO') {
      updateServiceAreaOptions(accountOptions.organizational_unit_id);
    }

    function updateAccountFields() {
      const selectedRole = roleSelect.value;
      const isOperationalAccount = ['CLP', 'CLB'].includes(selectedRole);
      const isRider = selectedRole === 'CLP';
      // The API files an AEX account under a unit, so the unit picker has to
      // appear for it even though it is not a rider or commuter account.
      const needsUnit = isOperationalAccount || selectedRole === 'AEX';
      unitField.hidden = user.role !== 'CEO' || !needsUnit;
      unitSelect.required = user.role === 'CEO' && needsUnit;
      serviceAreaField.hidden = selectedRole !== 'CLP';
      serviceAreaSelect.required = false;
      photoInput.required = isRider;
      photoField.firstChild.textContent = isRider
        ? 'Profile photo (required)'
        : 'Profile photo (optional)';
      mobileField.firstChild.textContent = isRider
        ? 'Mobile number (11 digits)'
        : 'Phone (optional)';
      mobileInput.maxLength = isRider ? 11 : 32;
      mobileInput.pattern = isRider ? '[0-9]{11}' : '';
      mobileInput.inputMode = isRider ? 'numeric' : 'tel';
      riderDetailsFields.forEach((item) => {
        item.hidden = !isRider;
        item.querySelector('input, select').required = isRider;
      });
      if (user.role === 'CEO' && isOperationalAccount) {
        updateServiceAreaOptions(unitSelect.value);
      }

      if (!unitSelect.required) {
        unitSelect.setCustomValidity('');
      } else if (accountOptions.units.length === 0) {
        unitSelect.setCustomValidity(
          'No active organizational units are available. Ask an administrator to create or activate one.',
        );
      } else {
        unitSelect.setCustomValidity(
          unitSelect.value ? '' : 'Select an active organizational unit.',
        );
      }
    }

    roleSelect.addEventListener('change', updateAccountFields);
    unitSelect.addEventListener('change', updateAccountFields);
    updateAccountFields();

    const guidance = user.role === 'CEO'
      ? 'CEO administrators can create AXMA, AEX, NAV, BCS, BNK, Rider, and Commuter accounts. AEX, Rider, and Commuter accounts must be assigned to an active unit; AXMA and NAV administrators get a unit of their own. Rider and Commuter accounts remain pending until NAV approves them. Rider creation requires a profile photo, full name, birthdate, address, 11-digit mobile number, and complete vehicle and license details.'
      : user.role === 'AXMA'
        ? 'AXMA administrators can create AEX accounts within their organizational unit. Accounts are active immediately and can sign in with the password set here.'
        : `${user.role} administrators can create CLP Rider and CLB Commuter accounts within their assigned organizational unit. Rider creation requires a profile photo, full name, birthdate, address, 11-digit mobile number, and complete vehicle and license details. New accounts remain pending until NAV approves them; they can sign in afterward with the password set here.`;

    const accountForm = form('Account details', [
      element('p', guidance, 'muted account-guidance wide'),
      roleField,
      unitField,
      photoField,
      field('Email', 'email', {type: 'email'}),
      field('First name', 'first_name'),
      middleNameField,
      field('Last name', 'last_name'),
      birthdateField,
      addressField,
      mobileField,
      field('Initial password (12–200 characters)', 'password', {
        type: 'password',
        placeholder: 'Set the account password',
        minLength: 12,
        maxLength: 200,
      }),
      field('Confirm password', 'password_confirm', {
        type: 'password',
        placeholder: 'Re-enter the account password',
        minLength: 12,
        maxLength: 200,
      }),
      serviceAreaField,
      vehicleTypeField,
      vehicleMakeField,
      vehicleModelField,
      vehicleYearField,
      vehiclePlateField,
      registrationExpiryField,
      driversLicenseField,
      serialNumberField,
    ], 'Create account', async (data) => {
      const role = value(data, 'role');
      const password = String(data.get('password') || '');
      const passwordConfirm = String(data.get('password_confirm') || '');
      if (password.length < 12 || password.length > 200) {
        throw new Error('Password must contain between 12 and 200 characters.');
      }
      if (password !== passwordConfirm) {
        throw new Error('Passwords do not match.');
      }
      const payload = {
        role,
        email: value(data, 'email'),
        first_name: value(data, 'first_name'),
        last_name: value(data, 'last_name'),
        password,
      };
      if (role === 'CLP') {
        Object.assign(payload, {
          middle_name: value(data, 'middle_name'),
          birthdate: value(data, 'birthdate'),
          address: value(data, 'address'),
          phone: value(data, 'phone'),
          vehicle_type: value(data, 'vehicle_type'),
          vehicle_make: value(data, 'vehicle_make'),
          vehicle_model: value(data, 'vehicle_model'),
          year_model: value(data, 'year_model'),
          plate_number: value(data, 'plate_number'),
          registration_valid_until: value(data, 'registration_valid_until'),
          drivers_license_number: value(data, 'drivers_license_number'),
          serial_number: value(data, 'serial_number'),
        });
        if (!/^\d{11}$/.test(payload.phone)) {
          throw new Error('Mobile number must contain exactly 11 digits.');
        }
      }
      const photo = data.get('photo');
      if (photo instanceof File && photo.size > 0) {
        if (!['image/jpeg', 'image/png', 'image/webp'].includes(photo.type)) {
          throw new Error('The profile photo must be a JPEG, PNG, or WebP image.');
        }
        if (photo.size > 2 * 1024 * 1024) {
          throw new Error('The profile photo must be 2 MB or smaller.');
        }
        payload.photo_base64 = await readFileAsBase64(photo);
      }
      if (role === 'CLP' && value(data, 'service_area_id')) {
        payload.service_area_id = number(data, 'service_area_id');
      }
      if (user.role === 'CEO' && ['AEX', 'CLP', 'CLB'].includes(role)) {
        payload.organizational_unit_id = number(data, 'organizational_unit_id');
      }

      const created = await request('admin/accounts/create.php', {method: 'POST', body: payload});
      dialog.close();
      const unitMessage = created.account.organizational_unit_id
        ? ` Organizational unit ID: ${created.account.organizational_unit_id}.`
        : '';
      const accountMessage = created.account.status === 'Pending'
        ? ' It is pending NAV approval and cannot sign in until approved.'
        : ' It can sign in immediately with the password set here.';
      await showMessage(
        `${role} account created.${accountMessage}${unitMessage}`,
      );
      await onCreated();
    });

    const trigger = element('button', triggerLabel, 'button button-primary');
    trigger.setAttribute('aria-label', triggerLabel === '+' ? 'Create account' : triggerLabel);
    trigger.type = 'button';
    const dialog = document.createElement('dialog');
    dialog.className = 'account-create-dialog';
    dialog.setAttribute('aria-labelledby', 'account-create-title');
    const dialogHeader = element('div', undefined, 'account-create-header');
    const dialogTitle = element('h2', 'Create a subordinate account');
    dialogTitle.id = 'account-create-title';
    dialogHeader.append(dialogTitle);
    const closeButton = element('button', 'Close', 'button button-quiet');
    closeButton.type = 'button';
    closeButton.addEventListener('click', () => dialog.close());
    dialogHeader.append(closeButton);
    dialog.append(dialogHeader, accountForm);
    const container = element('div', undefined, 'account-create-control');
    if (radial) {
      trigger.setAttribute('aria-label', 'Create account');
      trigger.setAttribute('aria-expanded', 'false');
      trigger.setAttribute('aria-haspopup', 'true');
      const orbit = element('div', undefined, 'account-type-orbit');
      orbit.setAttribute('aria-label', 'Account types you can create');
      const shortNames = {
        AXMA: 'AXMA',
        AEX: 'AEX',
        NAV: 'NAV',
        BCS: 'BCS',
        BNK: 'BNK',
        CLP: 'Rider',
        CLB: 'Commuter',
      };
      roles.forEach(([role, title], index) => {
        const angle = roles.length === 1 ? -90 : -150 + (300 / (roles.length - 1)) * index;
        const radians = (angle * Math.PI) / 180;
        const option = element('button', undefined, 'account-type-option');
        option.type = 'button';
        option.title = title;
        option.setAttribute('aria-label', `Create ${title}`);
        option.style.setProperty('--orbit-x', `${(125 * Math.cos(radians)).toFixed(2)}px`);
        option.style.setProperty('--orbit-y', `${(125 * Math.sin(radians)).toFixed(2)}px`);
        option.style.setProperty('--reveal-delay', `${(index * 0.12).toFixed(2)}s`);
        option.append(element('span', shortNames[role] || role));
        option.addEventListener('click', () => {
          roleSelect.value = role;
          roleSelect.dispatchEvent(new Event('change'));
          roleField.hidden = true;
          dialogTitle.textContent = `Create ${shortNames[role] || role} account`;
          trigger.setAttribute('aria-expanded', 'false');
          container.classList.remove('open');
          dialog.showModal();
        });
        orbit.append(option);
      });
      const openAccountTypes = () => {
        container.classList.add('open');
        trigger.setAttribute('aria-expanded', 'true');
      };
      trigger.addEventListener('pointerenter', openAccountTypes);
      trigger.addEventListener('click', openAccountTypes);
      trigger.addEventListener('focus', () => {
        if (!container.matches(':hover')) {
          openAccountTypes();
        }
      });
      container.addEventListener('pointerleave', () => {
        container.classList.remove('open');
        trigger.setAttribute('aria-expanded', 'false');
      });
      container.addEventListener('focusout', (event) => {
        if (!container.contains(event.relatedTarget)) {
          container.classList.remove('open');
          trigger.setAttribute('aria-expanded', 'false');
        }
      });
      dialog.addEventListener('close', () => {
        roleField.hidden = false;
        dialogTitle.textContent = 'Create a subordinate account';
      });
      container.classList.add('account-create-giant-control');
      container.append(orbit, trigger, dialog);
    } else {
      trigger.addEventListener('click', () => dialog.showModal());
      container.append(trigger, dialog);
    }
    return container;
  }

  async function renderAccounts() {
    const [accounts, vehicleResponse, accountOptions] = await Promise.all([
      request('admin/accounts/list.php'),
      request('admin/vehicles.php'),
      request('admin/account-creation-options.php'),
    ]);
    const accountRows = accounts.accounts.map((account) => {
      const creator = account.creator
        ? `${account.creator.first_name} ${account.creator.last_name} (${account.creator.role})`
        : '—';
      const approvalLabel = account.approved
        ? `Approved${account.approver ? ` by ${account.approver.first_name} ${account.approver.last_name} (${account.approver.role})` : ''}`
        : (['Pending', 'Active'].includes(account.status)
            ? (account.role === 'CLP' ? 'Pending rider approval' : 'Pending approval')
            : 'Not approved');
      const actions = element('div', undefined, 'row-actions');
      const canApprove = account.status === 'Pending'
        || (account.role === 'CLP' && account.status === 'Active' && !account.rider_approved);
      if (canApprove) {
        actions.append(actionButton('Approve', 'button button-soft', async () => {
          await request('admin/accounts/approve.php', {
            method: 'POST', body: {user_id: Number(account.id)},
          });
          await showMessage(`${account.role} account approved.`);
          await openModule('accounts');
        }));
      }
      return [
        account.id, `${account.first_name} ${account.last_name}`, account.email,
        account.role, element('span', account.status, `status ${account.status.replaceAll(' ', '-')}`),
        account.organizational_unit_id, creator,
        element('span', approvalLabel, `status ${account.approved ? 'Approved' : 'Pending'}`),
        actions,
      ];
    });
    const vehicleRows = vehicleResponse.vehicles.map((vehicle) => {
      const actions = element('div', undefined, 'row-actions');
      if (vehicle.status === 'Pending Approval') {
        for (const status of ['Approved', 'Rejected']) {
          actions.append(actionButton(status, 'button button-soft', async () => {
            await request('admin/vehicles/status.php', {
              method: 'POST', body: {vehicle_id: Number(vehicle.id), status},
            });
            await showMessage(`Vehicle ${status.toLowerCase()}.`);
            await openModule('accounts');
          }));
        }
      }
      return [
        vehicle.id, `${vehicle.first_name} ${vehicle.last_name}`, vehicle.vehicle_type,
        vehicle.make, vehicle.model, vehicle.plate_number,
        element('span', vehicle.status, `status ${vehicle.status.replaceAll(' ', '-')}`), actions,
      ];
    });

    moduleContent.replaceChildren(
      card('Assigned accounts', buildTable(
        ['ID', 'Name', 'Email', 'Role', 'Status', 'Unit', 'Created by', 'Approval', 'Actions'],
        accountRows,
      )),
      card('Rider vehicles', buildTable(
        ['ID', 'Rider', 'Type', 'Make', 'Model', 'Plate', 'Status', 'Actions'], vehicleRows,
      )),
    );

    moduleContent.append(createAccountForm(() => openModule('accounts'), accountOptions));

    moduleContent.append(form('Change account status', [
      field('User ID', 'user_id', {type: 'number'}),
      field('New status', 'status', {options: [
        ['Active', 'Active'], ['Suspended', 'Suspended'], ['Disabled', 'Disabled'],
      ]}),
    ], 'Update status', async (data) => {
      await request('admin/accounts/status.php', {
        method: 'POST',
        body: {user_id: number(data, 'user_id'), status: value(data, 'status')},
      });
      await showMessage('Account status updated.');
      await openModule('accounts');
    }));

    moduleContent.append(form('Approve account', [
      field('User ID', 'user_id', {type: 'number'}),
    ], 'Approve account', async (data) => {
      await request('admin/accounts/approve.php', {
        method: 'POST', body: {user_id: number(data, 'user_id')},
      });
      await showMessage('Account approved.');
      await openModule('accounts');
    }));

    if (user.role === 'CEO') {
      moduleContent.append(form('Create organization', [field('Name', 'name')], 'Create organization', async (data) => {
        const result = await request('admin/organizations/create.php', {
          method: 'POST', body: {name: value(data, 'name')},
        });
        await showMessage(`Organization created. ID: ${result.id}`);
      }));
      moduleContent.append(form('Create organizational unit', [
        field('Organization ID', 'organization_id', {type: 'number'}),
        field('Unit name', 'name'),
        field('Parent unit ID (optional)', 'parent_unit_id', {required: false, type: 'number'}),
      ], 'Create unit', async (data) => {
        const payload = {
          organization_id: number(data, 'organization_id'),
          name: value(data, 'name'),
        };
        if (value(data, 'parent_unit_id')) payload.parent_unit_id = number(data, 'parent_unit_id');
        const result = await request('admin/units/create.php', {method: 'POST', body: payload});
        await showMessage(`Organizational unit created. ID: ${result.id}`);
        await openModule('accounts');
      }));
      moduleContent.append(form('Configure service area', [
        field('Name', 'name'),
        field('Unit ID (optional)', 'organizational_unit_id', {required: false, type: 'number'}),
        field('Minimum latitude', 'min_latitude', {type: 'number'}),
        field('Maximum latitude', 'max_latitude', {type: 'number'}),
        field('Minimum longitude', 'min_longitude', {type: 'number'}),
        field('Maximum longitude', 'max_longitude', {type: 'number'}),
        field('Matching radius (meters)', 'matching_radius_meters', {type: 'number'}),
      ], 'Create service area', async (data) => {
        const payload = {
          name: value(data, 'name'),
          min_latitude: number(data, 'min_latitude'),
          max_latitude: number(data, 'max_latitude'),
          min_longitude: number(data, 'min_longitude'),
          max_longitude: number(data, 'max_longitude'),
          matching_radius_meters: number(data, 'matching_radius_meters'),
        };
        if (value(data, 'organizational_unit_id')) {
          payload.organizational_unit_id = number(data, 'organizational_unit_id');
        }
        const result = await request('admin/service-areas/create.php', {method: 'POST', body: payload});
        await showMessage(`Service area created. ID: ${result.id}`);
        await openModule('accounts');
      }));
      moduleContent.append(form('Create financial ledger account', [
        field('Name', 'name'),
        field('Account type', 'account_type', {options: [
          ['BCS', 'BCS'], ['BNK', 'BNK'], ['Organization', 'Organization'], ['External', 'External'],
        ]}),
        field('Currency', 'currency', {placeholder: 'PHP'}),
        field('Approval threshold (0 means every transaction needs approval)', 'approval_threshold', {type: 'number'}),
        field('Owner user ID (optional)', 'owner_user_id', {required: false, type: 'number'}),
      ], 'Create ledger account', async (data) => {
        const payload = {
          name: value(data, 'name'),
          account_type: value(data, 'account_type'),
          currency: value(data, 'currency').toUpperCase(),
          approval_threshold: value(data, 'approval_threshold') || '0',
        };
        if (value(data, 'owner_user_id')) payload.owner_user_id = number(data, 'owner_user_id');
        const result = await request('admin/financial-accounts/create.php', {
          method: 'POST', body: payload,
        });
        await showMessage(`Financial account created. ID: ${result.id}`);
      }));
    }
  }

  async function renderReports() {
    const reports = await request('admin/reports.php');
    const cards = [
      card('Accounts in your scope', buildTable(
        ['Role', 'Status', 'Accounts'],
        reports.accounts.map((row) => [row.role, row.status, row.total]),
      )),
      card('Ride activity in your scope', buildTable(
        ['Status', 'Rides'], reports.rides.map((row) => [row.status, row.total]),
      )),
    ];
    if (user.role === 'CEO') {
      const audit = await request('admin/audit.php?limit=100');
      cards.push(
        card('Administrative audit log', buildTable(
          ['Date', 'Actor', 'Action', 'Entity', 'ID', 'Details'],
          audit.administrative.map((item) => [
            item.created_at, item.actor_email, item.action, item.entity_type,
            item.entity_id, item.details,
          ]),
        )),
        card('Financial audit log', buildTable(
          ['Date', 'Actor', 'Action', 'Transaction', 'Details'],
          audit.financial.map((item) => [
            item.created_at, item.actor_email, item.action, item.transaction_id, item.details,
          ]),
        )),
      );
    }
    moduleContent.replaceChildren(...cards);
  }

  function transactionForm(title, route, type) {
    return form(title, [
      field('Source account ID', 'source_account_id', {type: 'number'}),
      field('Destination account ID', 'destination_account_id', {type: 'number'}),
      field('Amount', 'amount', {type: 'number'}),
      field('Currency', 'currency', {placeholder: 'PHP'}),
      field('Purpose', 'purpose', {type: 'textarea'}),
      field('Idempotency key (unique per action)', 'idempotency_key'),
    ], 'Create transaction', async (data) => {
      const result = await request(route, {
        method: 'POST',
        body: {
          source_account_id: number(data, 'source_account_id'),
          destination_account_id: number(data, 'destination_account_id'),
          amount: value(data, 'amount'),
          currency: value(data, 'currency').toUpperCase(),
          purpose: value(data, 'purpose'),
          idempotency_key: value(data, 'idempotency_key'),
        },
      });
      await showMessage(`${type}: ${result.transaction.status}. Money is not moved until an authorized external confirmation is recorded.`);
      await openModule('bcs');
    });
  }

  async function renderBcs() {
    const [transactions, requests] = await Promise.all([
      request('bcs/transactions.php'), request('bcs/requests.php'),
    ]);
    moduleContent.replaceChildren(
      transactionForm('Send funds', 'bcs/send.php', 'Transaction'),
      transactionForm('Record a deposit', 'bcs/deposit.php', 'Deposit'),
      transactionForm('Record a withdrawal', 'bcs/withdraw.php', 'Withdrawal'),
      form('Request funds (does not transfer money)', [
        field('Requesting BCS account ID', 'requesting_account_id', {type: 'number'}),
        field('Intended source account ID', 'intended_source_account_id', {type: 'number'}),
        field('Amount', 'amount', {type: 'number'}),
        field('Currency', 'currency', {placeholder: 'PHP'}),
        field('Purpose', 'purpose', {type: 'textarea'}),
      ], 'Submit request', async (data) => {
        const result = await request('bcs/request.php', {
          method: 'POST',
          body: {
            requesting_account_id: number(data, 'requesting_account_id'),
            intended_source_account_id: number(data, 'intended_source_account_id'),
            amount: value(data, 'amount'),
            currency: value(data, 'currency').toUpperCase(),
            purpose: value(data, 'purpose'),
            idempotency_key: `${Date.now()}-${crypto.getRandomValues(new Uint32Array(1))[0]}`,
          },
        });
        await showMessage(`Fund request ${result.reference} submitted. No transfer was made.`);
        await openModule('bcs');
      }),
      form('Check BCS account balance', [
        field('BCS account ID', 'account_id', {type: 'number'}),
      ], 'Check balance', async (data) => {
        const result = await request(`bcs/balance.php?account_id=${number(data, 'account_id')}`);
        await showMessage(`Balance: ${result.balance} ${result.currency}`);
      }),
      card('Fund requests', buildTable(
        ['Reference', 'Amount', 'Currency', 'Status', 'Purpose', 'Actions'],
        requests.requests.map((item) => {
          const actions = element('div', undefined, 'row-actions');
          if (item.status === 'Pending' && item.requested_by !== user.id) {
            for (const decision of ['Approved', 'Rejected']) {
              actions.append(actionButton(decision, 'button button-soft', async () => {
                await request('bcs/request-decision.php', {
                  method: 'POST', body: {request_id: Number(item.id), decision},
                });
                await showMessage(`Fund request ${decision.toLowerCase()}. No transfer was made.`);
                await openModule('bcs');
              }));
            }
          }
          return [item.reference, item.amount, item.currency, item.status, item.purpose, actions];
        }),
      )),
      card('Transactions', transactionTable(transactions.transactions)),
    );
  }

  function transactionTable(transactions) {
    const rows = transactions.map((item) => {
      const actions = element('div', undefined, 'row-actions');
      if (item.status === 'Pending Approval' && item.initiated_by !== user.id) {
        for (const decision of ['Approved', 'Rejected']) {
          actions.append(actionButton(decision, 'button button-soft', async () => {
            await request('bcs/approve.php', {
              method: 'POST',
              body: {transaction_id: Number(item.id), decision},
            });
            await showMessage(`Transaction ${decision.toLowerCase()}.`);
            await openModule('bcs');
          }));
        }
      }
      if (item.status === 'Processing' && item.initiated_by !== user.id) {
        actions.append(actionButton('Confirm external transfer', 'button button-soft', async () => {
          const input = await alertDialog.fire({
            title: 'Confirm external transfer',
            text: 'Enter the verified external transfer reference.',
            input: 'text',
            inputAttributes: {maxlength: 120, 'aria-label': 'External transfer reference'},
            inputValidator: (reference) => reference.trim() ? undefined : 'Enter a transfer reference.',
            showCancelButton: true,
            confirmButtonText: 'Record confirmation',
            cancelButtonText: 'Cancel',
            didOpen: focusAlertContent,
          });
          if (!input.isConfirmed) return;
          await request('bcs/complete.php', {
            method: 'POST',
            body: {transaction_id: Number(item.id), external_reference: input.value.trim()},
          });
          await showMessage('External confirmation and ledger entries recorded.');
          await openModule('bcs');
        }));
      }
      return [
        item.reference, item.transaction_type, `${item.amount} ${item.currency}`,
        element('span', item.status, `status ${item.status.replaceAll(' ', '-')}`),
        item.purpose, actions,
      ];
    });
    return buildTable(['Reference', 'Type', 'Amount', 'Status', 'Purpose', 'Actions'], rows);
  }

  async function renderBnk() {
    const [accounts, transactions, debts, reports, reconciliations] = await Promise.all([
      request('bnk/accounts.php'),
      request('bnk/transactions.php'),
      request('bnk/debts.php'),
      request('bnk/reports.php'),
      request('bnk/reconciliations.php'),
    ]);
    moduleContent.replaceChildren(
      form('Register a masked bank account', [
        field('Bank name', 'bank_name'),
        field('Account name', 'account_name'),
        field('Masked account number only', 'account_number_masked', {placeholder: '••••1234'}),
        field('Currency', 'currency', {placeholder: 'PHP'}),
        field('Linked BNK financial account ID (optional)', 'financial_account_id', {required: false, type: 'number'}),
      ], 'Register account', async (data) => {
        const payload = {
          bank_name: value(data, 'bank_name'),
          account_name: value(data, 'account_name'),
          account_number_masked: value(data, 'account_number_masked'),
          currency: value(data, 'currency').toUpperCase(),
        };
        if (value(data, 'financial_account_id')) {
          payload.financial_account_id = number(data, 'financial_account_id');
        }
        const result = await request('bnk/accounts.php', {method: 'POST', body: payload});
        await showMessage(`Bank account registered. ID: ${result.id}`);
        await openModule('bnk');
      }),
      form('Reconcile a bank statement', [
        field('Registered bank account ID', 'bank_account_id', {type: 'number'}),
        field('Statement reference', 'statement_reference'),
        field('Statement balance', 'statement_balance', {type: 'number'}),
        field('Notes', 'notes', {required: false, type: 'textarea'}),
      ], 'Record reconciliation', async (data) => {
        const result = await request('bnk/reconcile.php', {
          method: 'POST',
          body: {
            bank_account_id: number(data, 'bank_account_id'),
            statement_reference: value(data, 'statement_reference'),
            statement_balance: value(data, 'statement_balance'),
            notes: value(data, 'notes'),
          },
        });
        await showMessage(`Reconciliation recorded. Discrepancy: ${result.discrepancy}`);
        await openModule('bnk');
      }),
      form('Record a debt', [
        field('Creditor', 'creditor'),
        field('Debtor', 'debtor'),
        field('Principal', 'principal', {type: 'number'}),
        field('Currency', 'currency', {placeholder: 'PHP'}),
        field('Annual interest rate (%) — enter 0 until policy is configured', 'interest_rate', {required: false, type: 'number'}),
        field('Due date', 'due_date', {required: false, type: 'date'}),
      ], 'Create debt', async (data) => {
        const payload = {
          creditor: value(data, 'creditor'),
          debtor: value(data, 'debtor'),
          principal: value(data, 'principal'),
          currency: value(data, 'currency').toUpperCase(),
          interest_rate: value(data, 'interest_rate') || '0',
        };
        if (value(data, 'due_date')) payload.due_date = value(data, 'due_date');
        const result = await request('bnk/debts/create.php', {method: 'POST', body: payload});
        await showMessage(`Debt created with reference ${result.reference}.`);
        await openModule('bnk');
      }),
      form('Record a debt payment', [
        field('Debt ID', 'debt_id', {type: 'number'}),
        field('Amount', 'amount', {type: 'number'}),
        field('Payment reference', 'reference'),
        field('Payment date', 'payment_date', {required: false, type: 'date'}),
      ], 'Record payment', async (data) => {
        const payload = {
          debt_id: number(data, 'debt_id'),
          amount: value(data, 'amount'),
          reference: value(data, 'reference'),
        };
        if (value(data, 'payment_date')) payload.payment_date = value(data, 'payment_date');
        await request('bnk/debts/payment.php', {method: 'POST', body: payload});
        await showMessage('Debt payment recorded. Outstanding principal is recalculated from payment entries.');
        await openModule('bnk');
      }),
      card('Bank accounts', buildTable(
        ['ID', 'Bank', 'Account', 'Masked number', 'Currency', 'Ledger account'],
        accounts.accounts.map((item) => [
          item.id, item.bank_name, item.account_name, item.account_number_masked,
          item.currency, item.financial_account_id,
        ]),
      )),
      card('Bank-linked transactions', buildTable(
        ['Reference', 'Type', 'Amount', 'Status', 'External reference'],
        transactions.transactions.map((item) => [
          item.reference, item.transaction_type, `${item.amount} ${item.currency}`,
          item.status, item.external_reference,
        ]),
      )),
      card('Debt portfolio', buildTable(
        ['Reference', 'Creditor', 'Debtor', 'Outstanding', 'Currency', 'Due', 'Status'],
        debts.debts.map((item) => [
          item.reference, item.creditor, item.debtor, item.outstanding_balance,
          item.currency, item.due_date, item.status,
        ]),
      )),
      card('Banking report', buildTable(
        ['Reconciliations', 'With discrepancies'],
        [[reports.reconciliations.count, reports.reconciliations.discrepancies]],
      )),
      card('Reconciliation history', buildTable(
        ['Statement reference', 'Bank account', 'Statement', 'Ledger', 'Difference', 'Date'],
        reconciliations.reconciliations.map((item) => [
          item.statement_reference, `${item.bank_name} · ${item.account_number_masked}`,
          item.statement_balance, item.ledger_balance, item.discrepancy, item.reconciled_at,
        ]),
      )),
    );
  }

  function enterWorkspace(profile, requestedModule = '') {
    user = profile;
    const modules = availableModules(user.role);
    if (!modules.length) {
      token = null;
      sessionStorage.removeItem('ibs-token');
      throw new Error('This role does not have administration portal access.');
    }
    if (loginPanel) loginPanel.hidden = true;
    if (registrationForm) registrationForm.hidden = true;
    workspace.hidden = false;
    accountArea.hidden = false;
    currentUser.textContent = `${user.first_name} ${user.last_name}`;
    roleBadge.textContent = user.role;
    // The address picks the screen; a module this role cannot open falls back to
    // the overview and the address is corrected.
    const start = modules.includes(requestedModule) ? requestedModule : modules[0];
    openModule(start);
    startTopupWatch();
  }

  roleButtons.forEach((button) => {
    button.addEventListener('click', () => {
      selectedLoginRole = button.dataset.loginRole;
      loginDialogTitle.textContent = `${button.textContent.trim()} sign in`;
      loginDialog.showModal();
      loginForm.elements.email.focus();
    });
  });

  closeLoginDialogButton?.addEventListener('click', () => loginDialog.close());
  loginDialog?.addEventListener('click', (event) => {
    if (event.target === loginDialog) loginDialog.close();
  });

  showRegistrationButton?.addEventListener('click', () => {
    rolePicker.hidden = true;
    registrationForm.hidden = false;
  });

  cancelRegistrationButton?.addEventListener('click', () => {
    registrationForm.hidden = true;
    rolePicker.hidden = false;
  });

  loginForm?.addEventListener('submit', async (event) => {
    event.preventDefault();
    const button = loginForm.querySelector('button[type="submit"]');
    button.disabled = true;
    try {
      const data = new FormData(loginForm);
      const result = await request('auth/login.php', {
        method: 'POST',
        anonymous: true,
        body: {
          email: value(data, 'email'),
          password: String(data.get('password') || ''),
          portal_role: selectedLoginRole,
        },
      });
      token = result.token;
      sessionStorage.setItem('ibs-token', token);
      window.location.assign(dashboardUrl(result.user.role));
    } catch (error) {
      if (!loginLockAlertPending && !loginAttemptAlertPending) {
        await showMessage(error.message, true);
      }
    } finally {
      if (!loginLockAlertPending) button.disabled = false;
    }
  });

  registrationForm?.addEventListener('submit', async (event) => {
    event.preventDefault();
    const button = registrationForm.querySelector('button[type="submit"]');
    button.disabled = true;
    try {
      const data = new FormData(registrationForm);
      const password = String(data.get('password') || '');
      if (password !== String(data.get('password_confirm') || '')) {
        throw new Error('Passwords do not match.');
      }
      const result = await request('auth/register-admin.php', {
        method: 'POST',
        anonymous: true,
        body: {
          first_name: value(data, 'first_name'),
          last_name: value(data, 'last_name'),
          email: value(data, 'email'),
          password,
        },
      });
      token = result.token;
      sessionStorage.setItem('ibs-token', token);
      window.location.assign(dashboardUrl('CEO'));
    } catch (error) {
      await showMessage(error.message, true);
    } finally {
      button.disabled = false;
    }
  });

  signOutButton.addEventListener('click', async () => {
    const confirmation = await alertDialog.fire({
      title: 'Sign out?',
      text: 'Your current session will be closed.',
      icon: 'question',
      showCancelButton: true,
      confirmButtonText: 'Sign out',
      cancelButtonText: 'Cancel',
      didOpen: focusAlertContent,
    });
    if (!confirmation.isConfirmed) return;
    try {
      if (token) await request('auth/logout.php', {method: 'POST'});
    } catch {
      await showMessage('The server could not revoke the session. The local session was cleared.', true);
    } finally {
      token = null;
      user = null;
      sessionStorage.removeItem('ibs-token');
      window.location.assign(adminRoot);
    }
  });

  if (token) {
    request('auth/me.php')
      .then((result) => {
        const directory = dashboardDirectories[result.user.role];
        const onRolePage = isWorkspacePage && directory
          && window.location.pathname.toLowerCase().includes(`/${directory.toLowerCase()}/`);
        if (onRolePage) {
          enterWorkspace(result.user, moduleFromPath(window.location.pathname));
        } else {
          window.location.replace(dashboardUrl(result.user.role));
        }
      })
      .catch(async (error) => {
        token = null;
        sessionStorage.removeItem('ibs-token');
        if (isWorkspacePage) {
          window.location.replace(adminRoot);
          return;
        }
        await showMessage(`Your session expired. ${error.message}`, true);
      });
  } else if (isWorkspacePage) {
    window.location.replace(adminRoot);
  }

  if (showRegistrationButton) request('auth/admin-registration-status.php', {anonymous: true})
    .then((result) => {
      showRegistrationButton.hidden = !result.available;
    })
    .catch((error) => {
      showRegistrationButton.hidden = false;
      showMessage(
        `Initial administrator registration status could not be checked. ${error.message} `
        + 'Verify the backend database settings and apply 004_admin_registration_state.sql if it is missing.',
        true,
      );
    });
})();
