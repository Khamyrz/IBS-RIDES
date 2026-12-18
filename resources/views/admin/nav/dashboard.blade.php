<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $pageTitle }}</title>
    <style>
:root {
  color-scheme: light;
  --ink: #172a29;
  --muted: #647773;
  --line: #dce5e2;
  --surface: #fff;
  --canvas: #f3f7f5;
  --primary: #124b48;
  --primary-dark: #0b3936;
  --soft: #e7f1ee;
  --danger: #8d2929;
  font-family: "Segoe UI", Arial, sans-serif;
}

* { box-sizing: border-box; }

body {
  margin: 0;
  background: var(--canvas);
  color: var(--ink);
}

button, input, select, textarea { font: inherit; }
button { cursor: pointer; }
[hidden] { display: none !important; }

.shell { width: 100%; max-width: none; margin: 0; padding: 0 14px 48px; }
.topbar {
  min-height: 76px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  border-bottom: 1px solid var(--line);
}
.brand { display: flex; align-items: center; gap: 12px; color: var(--ink); text-decoration: none; font-weight: 800; letter-spacing: .04em; }
.brand small { display: block; color: var(--muted); font-size: 11px; font-weight: 500; letter-spacing: .02em; }
.brand-mark { width: 40px; height: 40px; display: grid; place-items: center; border-radius: 12px; background: var(--primary); color: white; font-size: 13px; }
.account-area { display: flex; align-items: center; gap: 14px; color: var(--muted); font-size: 14px; }
.login-panel { min-height: calc(100vh - 77px); display: grid; grid-template-columns: 1fr auto; align-items: center; gap: 64px; }
.auth-forms { min-width: 0; }
.login-copy { max-width: 580px; }
h1 { margin: 0; font-size: clamp(30px, 5vw, 48px); line-height: 1.12; letter-spacing: -.035em; }
h2 { margin: 0 0 20px; font-size: 21px; }
.login-copy p:not(.eyebrow) { max-width: 480px; color: var(--muted); font-size: 17px; line-height: 1.6; }
.eyebrow { margin: 0 0 10px; color: var(--primary); font-size: 11px; font-weight: 800; letter-spacing: .13em; text-transform: uppercase; }
.panel, .card, .table-wrap {
  border: 1px solid var(--line);
  border-radius: 16px;
  background: var(--surface);
  box-shadow: 0 8px 26px rgb(22 53 47 / 4%);
}
.role-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(160px, 190px));
  grid-template-rows: repeat(3, 46px);
  gap: 5px 25px;
}
.role-button {
  border: 0;
  border-radius: 5px;
  color: #fff;
  font-size: 14px;
  font-weight: 700;
  box-shadow: 0 8px 16px rgb(25 54 100 / 12%);
  transition: filter .15s ease, transform .15s ease;
}
.role-button:hover { filter: brightness(.96); transform: translateY(-1px); }
.role-button:focus-visible, .dialog-close:focus-visible { outline: 3px solid #124b48; outline-offset: 3px; }
.role-ceo { grid-column: 1; grid-row: 1; background: #e4e6ef; color: #172a48; }
.role-axma { grid-column: 1; grid-row: 2; background: #19bdb6; }
.role-exa { grid-column: 1; grid-row: 3; background: #6489f4; }
.role-nav { grid-column: 2; grid-row: 3; background: #6489f4; }
.role-bnk { grid-column: 2; grid-row: 1; background: #8748f6; }
.role-bcs { grid-column: 2; grid-row: 2; background: #ffa500; }
.registration-link { display: block; margin: 16px auto 0; }
.login-dialog {
  width: min(420px, calc(100vw - 32px));
  max-width: none;
  padding: 0;
  border: 1px solid var(--line);
  border-radius: 16px;
  background: var(--surface);
  color: var(--ink);
  box-shadow: 0 24px 80px rgb(22 53 47 / 25%);
}
.login-dialog::backdrop { background: rgb(10 25 23 / 58%); }
.login-dialog .login-form { padding: 28px; }
.login-dialog-header { display: flex; align-items: center; justify-content: space-between; gap: 12px; }
.login-dialog-header h2 { margin: 0; }
.dialog-close {
  display: grid;
  width: 34px;
  height: 34px;
  place-items: center;
  border: 0;
  border-radius: 8px;
  background: transparent;
  color: var(--muted);
  font-size: 26px;
  line-height: 1;
}
.dialog-close:hover { background: var(--canvas); color: var(--ink); }
.login-form { display: grid; gap: 16px; padding: 28px; }
.login-form .muted { margin: -8px 0 0; font-size: 13px; line-height: 1.5; }
.metric-card { min-height: 118px; }
.metric-card strong { display: block; color: var(--primary); font-size: 32px; line-height: 1; }
.metric-card span { display: block; margin-top: 12px; color: var(--muted); font-size: 13px; }
label { display: grid; gap: 7px; color: var(--muted); font-size: 13px; font-weight: 650; }
input, select, textarea { width: 100%; padding: 11px 12px; border: 1px solid #cbd8d4; border-radius: 9px; background: #fff; color: var(--ink); }
input:focus, select:focus, textarea:focus { outline: 3px solid rgb(18 75 72 / 16%); border-color: var(--primary); }
textarea { min-height: 80px; resize: vertical; }
.button { min-height: 40px; padding: 9px 14px; border: 1px solid transparent; border-radius: 9px; font-weight: 700; }
.button-primary { background: var(--primary); color: white; }
.button-primary:hover { background: var(--primary-dark); }
.button-quiet { border-color: var(--line); background: white; color: var(--ink); }
.button-soft { border-color: #c9ded8; background: var(--soft); color: var(--primary-dark); }
.button-danger { border-color: #f0d2d2; background: #fff5f5; color: var(--danger); }
.welcome-row { display: flex; align-items: end; justify-content: space-between; gap: 16px; padding: 32px 0 22px; grid-area: header; }
.welcome-row h1 { font-size: clamp(28px, 4vw, 38px); }
.badge { border-radius: 99px; padding: 8px 13px; background: var(--soft); color: var(--primary); font-size: 12px; font-weight: 800; }
/* Sidebar layout: named areas keep the module list in the left column no matter
   how the content beside it is sized. Auto-placement alone pushed it right. */
#workspace {
  display: grid;
  grid-template-columns: 178px minmax(0, 1fr);
  grid-template-areas:
    "header header"
    "nav main";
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
  top: 18px;
  max-width: 100%;
  max-height: calc(100vh - 130px);
  overflow-y: auto;
  padding: 2px 10px 18px 0;
  border-right: 1px solid var(--line);
}
.navigation button { text-align: left; white-space: normal; border: 1px solid var(--line); border-radius: 8px; padding: 5px 8px; font-size: 13px; background: white; color: var(--muted); font-weight: 700; }
.navigation button:hover { border-color: var(--primary); color: var(--primary); }
.navigation button.active { border-color: var(--primary); background: var(--primary); color: white; }
.module-content { grid-area: main; display: grid; gap: 18px; min-width: 0; padding-bottom: 8px; }
.dashboard-welcome { margin: 0; }
.account-create-giant-control {
  position: fixed;
  z-index: 20;
  left: 8px;
  bottom: 100px;
  width: 330px;
  height: 220px;
}
.account-create-giant-control > button {
  position: absolute;
  z-index: 2;
  bottom: 79px;
  left: 109px;
  display: grid;
  width: 82px;
  height: 82px;
  min-height: 82px;
  place-items: center;
  padding: 0 0 8px;
  border-radius: 50%;
  font-size: 60px;
  font-weight: 400;
  line-height: 1;
  box-shadow: 0 8px 22px rgb(18 75 72 / 22%);
}
.account-type-orbit {
  position: absolute;
  bottom: 120px;
  left: 150px;
  z-index: 1;
  width: 0;
  height: 0;
  visibility: hidden;
  opacity: 0;
  pointer-events: none;
}
.account-create-giant-control.open .account-type-orbit {
  visibility: visible;
  opacity: 1;
  pointer-events: auto;
  animation: account-orbit-turn 1.2s cubic-bezier(.2, .75, .3, 1) 1 both;
}
.account-create-giant-control.open .account-type-option {
  animation: account-option-reveal .28s ease-out var(--reveal-delay, 0s) 1 both;
}
.account-type-option {
  position: absolute;
  top: 0;
  left: 0;
  display: grid;
  width: 66px;
  height: 66px;
  min-height: 66px;
  place-items: center;
  padding: 4px;
  border: 2px solid #fff;
  border-radius: 50%;
  background: var(--soft);
  color: var(--primary-dark);
  font-size: 12px;
  font-weight: 800;
  box-shadow: 0 5px 16px rgb(22 53 47 / 22%);
  opacity: 0;
  scale: 0;
  transform: translate(var(--orbit-x), var(--orbit-y)) translate(-50%, -50%);
}
.account-type-option span {
  display: block;
  max-width: 100%;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  animation: account-option-counterspin 1.2s linear 1 both;
}
.account-type-option:hover,
.account-type-option:focus-visible {
  background: var(--primary);
  color: #fff;
  outline: 3px solid rgb(18 75 72 / 22%);
}
@keyframes account-orbit-turn {
  from { rotate: 0deg; }
  to { rotate: 360deg; }
}
@keyframes account-option-reveal {
  to { opacity: 1; scale: 1; }
}
@keyframes account-option-counterspin {
  from { rotate: 0deg; }
  to { rotate: -360deg; }
}
.account-type-option[aria-label^="Create CLB"] span {
  font-size: 10px;
  letter-spacing: -.04em;
}
.account-guidance { margin: 0; font-size: 13px; line-height: 1.5; }
.dashboard-metrics { display: grid; grid-template-columns: repeat(auto-fit, minmax(170px, 1fr)); gap: 14px; }
.dashboard-actions { display: flex; flex-wrap: wrap; gap: 10px; }
.account-create-control { display: inline-flex; }
.account-create-dialog {
  width: min(680px, calc(100vw - 32px));
  max-width: none;
  max-height: min(90vh, 820px);
  overflow: auto;
  padding: 24px;
  border: 1px solid var(--line);
  border-radius: 18px;
  background: var(--canvas);
  color: var(--ink);
  box-shadow: 0 24px 80px rgb(22 53 47 / 25%);
}
.account-create-dialog::backdrop { background: rgb(10 25 23 / 58%); }
.account-create-header { display: flex; align-items: center; justify-content: space-between; gap: 16px; margin-bottom: 16px; }
.account-create-header h2 { margin: 0; }
.account-create-dialog > .card { box-shadow: none; }
.module-heading { display: flex; justify-content: space-between; align-items: start; gap: 16px; }
.module-heading h2 { margin: 0 0 6px; }
.module-heading p, .muted { color: var(--muted); }
.module-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 16px; }
.card { min-width: 0; padding: 20px; }
.card h3 { margin: 0 0 14px; font-size: 16px; }
.form-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px; }
.form-grid .wide { grid-column: 1 / -1; }
.form-actions { grid-column: 1 / -1; display: flex; justify-content: start; padding-top: 4px; }
.table-wrap { overflow: auto; }
table { width: 100%; border-collapse: collapse; font-size: 13px; }
th, td { padding: 12px 14px; border-bottom: 1px solid #edf1ef; text-align: left; vertical-align: top; }
th { background: #f8faf9; color: var(--muted); font-size: 11px; letter-spacing: .07em; text-transform: uppercase; }
tr:last-child td { border-bottom: 0; }
.empty { padding: 20px; color: var(--muted); text-align: center; }
.row-actions { display: flex; flex-wrap: wrap; gap: 6px; }
.row-actions .button { min-height: 32px; padding: 5px 9px; font-size: 12px; }
.status { display: inline-block; border-radius: 99px; padding: 4px 8px; background: #eef2f1; font-size: 11px; font-weight: 700; }
.points-debt { color: var(--danger); font-weight: 800; }
.earnings-calendar-controls { display: flex; justify-content: flex-end; align-items: center; gap: 8px; }
.earnings-calendar-controls .button { min-width: 40px; }
.earnings-calendar-controls .button:disabled { cursor: not-allowed; opacity: .45; }
.earnings-calendar-form { display: flex; align-items: center; gap: 8px; }
.earnings-calendar-form input { width: auto; min-width: 160px; }
.earnings-ledger.past-month .table-wrap { max-height: 65vh; overflow-y: auto; }
.earnings-ledger.current-month .table-wrap { max-height: none; overflow: visible; }
.earnings-ledger table { min-width: 600px; font-variant-numeric: tabular-nums; }
.earnings-ledger tbody tr:nth-child(odd) td { background: #edf0f6; }
.earnings-ledger td:not(:first-child), .earnings-ledger th:not(:first-child) { text-align: right; white-space: nowrap; }
.earnings-ledger .earnings-ledger-total, .earnings-ledger .earnings-value { color: #167a27; font-weight: 800; }
.earnings-ledger .earnings-zero { background: transparent; color: var(--ink); font-weight: 500; }
.earnings-ledger thead tr:first-child th { background: #fff; }
.earnings-ledger .earnings-today td { background: #e4efe9; font-weight: 800; }
.commission-highlight { display: inline-block; padding: 3px 8px; border-radius: 6px; background: #e5f4ec; color: #167a27; font-weight: 800; }
/* Three actions share one column, so the row buttons are smaller than the page
   buttons they are built from. */
.row-actions { display: flex; flex-wrap: wrap; gap: 6px; }
.row-actions .button { min-height: 32px; padding: 5px 10px; font-size: 12px; }
/* Closed dialogs render nothing, so this host costs the layout nothing either. */
.ledger-dialogs { display: contents; }
.status.Pending, .status.Pending-Approval { background: #fff4d8; color: #745300; }
.status.Completed, .status.Active, .status.Approved { background: #e5f4ec; color: #17613d; }
.ibs-swal-popup { border: 1px solid var(--line); border-radius: 18px; font-family: "Segoe UI", Arial, sans-serif; }
.ibs-swal-title { color: var(--ink); }
.ibs-swal-message { color: var(--muted); }
.ibs-swal-message:focus { outline: 2px solid rgb(18 75 72 / 28%); outline-offset: 4px; }
.ibs-swal-button { margin: 0 4px; }
.swal2-container.swal2-backdrop-show { -webkit-backdrop-filter: blur(5px); backdrop-filter: blur(5px); }

@media (max-width: 760px) {
  .shell { padding: 0 14px 32px; }
  .login-panel { grid-template-columns: 1fr; justify-items: center; gap: 26px; align-content: center; padding: 28px 0; }
  .login-copy { padding: 0 4px; text-align: center; }
  .login-copy p:not(.eyebrow) { font-size: 15px; }
  .login-form { padding: 22px; }
  .role-grid { grid-template-columns: repeat(2, minmax(130px, 190px)); gap: 5px 14px; }
  .module-grid { grid-template-columns: 1fr; }
  .welcome-row { align-items: center; padding-top: 24px; }
  #workspace { grid-template-columns: 1fr; grid-template-areas: "header" "nav" "main"; column-gap: 0; }
  .navigation {
    flex-direction: row;
    align-items: center;
    position: static;
    max-height: none;
    overflow-x: auto;
    padding: 2px 0 16px;
    border-right: 0;
  }
  .navigation button { flex: 0 0 auto; white-space: nowrap; padding: 5px 11px; border-radius: 99px; }
  .earnings-calendar-form input { min-width: 0; width: 145px; }
  .account-create-giant-control { left: 4px; bottom: 95px; scale: .82; transform-origin: left bottom; }
}

@media (max-width: 760px) and (min-height: 400px) {
  .topbar { min-height: 56px; }
  .brand-mark { width: 36px; height: 36px; }
  .login-panel { min-height: calc(100vh - 56px); transform: translateY(-29px); }
}

@media (min-width: 761px) and (min-height: 500px) {
  .shell { padding-bottom: 0; }
  .login-panel { min-height: calc(100vh - 76px); }
  .login-panel {
    grid-template-columns: 1fr;
    justify-items: center;
    align-content: center;
    gap: 20px;
    transform: translateY(-75px);
  }
  .login-copy { text-align: center; }
  .login-copy p:not(.eyebrow) { margin-right: auto; margin-left: auto; }
}

@media (max-width: 480px) {
  .account-area { gap: 6px; font-size: 12px;   }

  .account-area .button { padding: 7px 9px; }
  .role-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
  .login-dialog .login-form { padding: 22px; }
  .form-grid { grid-template-columns: 1fr; }
  .form-grid .wide, .form-actions { grid-column: 1; }
  .card { padding: 16px; }
  .account-create-dialog { padding: 16px; }
  th, td { padding: 10px; }
}

.ceo-setter-shortcut svg {
  animation: ceo-gear-rotate 8s linear infinite;
}

@keyframes ceo-gear-rotate {
  to { transform: rotate(360deg); }
}

@media (prefers-reduced-motion: reduce) {
  .ceo-setter-shortcut svg { animation: none; }
}

</style>
    <style>
        .nav-actions { display: flex; flex-wrap: wrap; gap: 10px; }
        .nav-status-form { display: flex; min-width: 190px; gap: 6px; align-items: center; }
        .nav-status-form select { min-width: 110px; padding: 7px; }
        .nav-toast { position: fixed; z-index: 50; right: 18px; bottom: 18px; max-width: min(460px, calc(100vw - 36px)); padding: 14px 18px; border-radius: 10px; background: var(--primary-dark); color: #fff; box-shadow: 0 12px 32px rgb(22 53 47 / 20%); }
        .nav-toast.error { background: var(--danger); }
        .nav-dialog-form { display: grid; gap: 14px; }
        .nav-dialog-form .form-grid { margin: 0; }
        .nav-rider-fields { display: contents; }
        .nav-rider-fields[hidden] { display: none; }
        .nav-application-photos { display: flex; flex-wrap: wrap; gap: 12px; }
        .nav-application-photos figure { margin: 0; }
        .nav-application-photos img { display: block; object-fit: cover; border-radius: 8px; }
        .nav-application-photos figcaption { margin-top: 4px; font-size: 13px; }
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
            <span id="nav-user">Loading account…</span>
            <span class="badge">NAV</span>
            <button class="button button-quiet" id="nav-sign-out" type="button">Sign out</button>
        </div>
    </header>

    <main id="workspace">
        <section class="welcome-row">
            <div>
                <p class="eyebrow">NAV portal</p>
                <h1 id="nav-page-title">Dashboard</h1>
            </div>
        </section>
        <nav class="navigation" aria-label="NAV dashboard sections">
            <button class="active" type="button" data-module="dashboard">Dashboard</button>
            <button type="button" data-module="accounts">Accounts</button>
            <button type="button" data-module="reports">Reports</button>
            <a class="button button-quiet" href="For-Approval">For-Approval</a>
        </nav>
        <section id="nav-content" class="module-content" aria-live="polite">
            <p class="empty">Checking your NAV session…</p>
        </section>
    </main>
</div>

<dialog class="account-create-dialog" id="nav-account-dialog" aria-labelledby="nav-account-title">
    <div class="account-create-header">
        <h2 id="nav-account-title">Create Rider or Commuter account</h2>
        <button class="button button-quiet" id="nav-close-account" type="button">Close</button>
    </div>
    <form class="nav-dialog-form" id="nav-account-form">
        <p class="muted account-guidance">
            Commuter accounts are active immediately after creation. Rider accounts remain pending until NAV approval.
            Riders must provide a profile photo, personal details, an 11-digit mobile number, vehicle information,
            and driver’s license details.
        </p>
        <div class="form-grid">
            <label>Account type
                <select name="role" required>
                    <option value="CLP">Rider</option>
                    <option value="CLB">Commuter</option>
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
        <div class="form-grid nav-rider-fields" id="nav-rider-fields" hidden>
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
<dialog class="account-create-dialog" id="nav-rider-review-dialog" aria-labelledby="nav-rider-review-title">
    <div class="account-create-header">
        <h2 id="nav-rider-review-title">Rider registration application</h2>
        <button class="button button-quiet" id="nav-close-rider-review" type="button">Close</button>
    </div>
    <div id="nav-rider-review-content"></div>
    <div class="form-actions">
        <button class="button button-primary" id="nav-approve-rider-application" type="button">
            Approve Rider registration
        </button>
    </div>
</dialog>
<div class="nav-toast" id="nav-toast" role="status" hidden></div>

<script nonce="{{ request()->attributes->get('cspNonce') }}">
(() => {
    'use strict';

    const tokenKey = 'ibs-token';
    const token = sessionStorage.getItem(tokenKey);
    const adminRoot = new URL('../', window.location.href);
    const apiRoot = new URL('../api/', adminRoot);
    const uploadsRoot = new URL(@json(url('/api/')), window.location.href);
    const content = document.getElementById('nav-content');
    const pageTitle = document.getElementById('nav-page-title');
    const userLabel = document.getElementById('nav-user');
    const toast = document.getElementById('nav-toast');
    const dialog = document.getElementById('nav-account-dialog');
    const riderReviewDialog = document.getElementById('nav-rider-review-dialog');
    const riderReviewContent = document.getElementById('nav-rider-review-content');
    const approveRiderButton = document.getElementById('nav-approve-rider-application');
    const accountForm = document.getElementById('nav-account-form');
    const riderFields = document.getElementById('nav-rider-fields');
    const moduleNames = {dashboard: 'Dashboard', accounts: 'Accounts', reports: 'Reports'};
    let activeModule = 'dashboard';
    let currentUser = null;
    let activeRiderApplication = null;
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
        const url = new URL('NAV/dashboard', adminRoot);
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

    function createAccountControl(label = 'Create Rider / Commuter account') {
        return actionButton(label, openAccountDialog, 'button button-primary');
    }

    function accountApproval(account) {
        if (account.approved) {
            const approver = account.approver
                ? ` by ${account.approver.first_name} ${account.approver.last_name} (${account.approver.role})`
                : '';
            return `Approved${approver}`;
        }
        if (account.role === 'CLP' && ['Pending', 'Active'].includes(account.status)) {
            return 'Pending Rider approval';
        }
        if (account.role === 'CLB' && account.status === 'Active') {
            return 'Active';
        }
        return 'Not approved';
    }

    function riderApplicationsCard(applications) {
        return card('Rider applications awaiting NAV approval', table(
            ['User ID', 'Applicant', 'Email', 'Vehicle', 'Plate', 'Review'],
            applications.map((application) => [
                application.user_id,
                `${application.first_name} ${application.last_name}`,
                application.email,
                `${application.vehicle_type} · ${application.vehicle_make} ${application.vehicle_model}`,
                application.plate_number,
                actionButton('Review', () => showRiderApplication(application)),
            ]),
        ));
    }

    function showRiderApplication(application) {
        activeRiderApplication = application;
        const details = table(
            ['Registration detail', 'Submitted information'],
            [
                ['Application address', application.application_address || '—'],
                ['Application age', application.application_age || '—'],
                ['Application mobile number', application.application_phone || '—'],
                ['Vehicle type', application.vehicle_type],
                ['Vehicle brand / model', `${application.vehicle_make} ${application.vehicle_model}`],
                ['Year model', application.year_model],
                ['Plate number', application.plate_number],
                ['Vehicle registration valid until', application.registration_valid_until],
                ['Driver’s license number', application.drivers_license_number],
                ['Driver’s license valid until', application.drivers_license_valid_until],
                ['Franchise number', application.franchise_number],
                ['Franchise valid until', application.franchise_valid_until],
                ['Primary service', application.primary_service],
                ['Secondary services', application.secondary_services],
                ['Passenger count', application.passenger_count],
                ['Fare type', application.fare_type],
            ],
        );
        const photos = element('div', undefined, 'nav-application-photos');
        [
            ['Front', application.photo_front_path],
            ['Left side', application.photo_left_path],
            ['Right side', application.photo_right_path],
            ['Back', application.photo_back_path],
        ].forEach(([label, path]) => {
            const figure = element('figure');
            const image = document.createElement('img');
            image.src = new URL(path, uploadsRoot).toString();
            image.alt = `Vehicle ${label.toLowerCase()} view`;
            image.width = 120;
            image.height = 90;
            figure.append(image, element('figcaption', label));
            photos.append(figure);
        });
        riderReviewContent.replaceChildren(
            element(
                'p',
                `${application.first_name} ${application.last_name} · ${application.email}`,
                'muted',
            ),
            details,
            photos,
        );
        riderReviewDialog.showModal();
    }

    async function approveRiderApplication() {
        if (!activeRiderApplication) return;
        approveRiderButton.disabled = true;
        try {
            await request('admin/rider-applications/approve.php', {
                method: 'POST',
                body: {user_id: Number(activeRiderApplication.user_id)},
            });
            riderReviewDialog.close();
            activeRiderApplication = null;
            showMessage('Rider registration approved. The applicant can now switch to Rider.');
            await openModule(activeModule);
        } finally {
            approveRiderButton.disabled = false;
        }
    }

    async function renderDashboard() {
        const [reports, accountResponse, vehicleResponse, applicationResponse] = await Promise.all([
            request('admin/reports.php'),
            request('admin/accounts/list.php'),
            request('admin/vehicles.php'),
            request('admin/rider-applications.php'),
        ]);
        const accounts = accountResponse.accounts;
        const vehicles = vehicleResponse.vehicles;
        const applications = applicationResponse.applications
            .filter((application) => application.status === 'Pending');
        const total = reports.accounts.reduce((sum, row) => sum + Number(row.total), 0);
        const countStatus = (status) => reports.accounts
            .filter((row) => row.status === status)
            .reduce((sum, row) => sum + Number(row.total), 0);
        const activeRides = reports.rides
            .filter((row) => ['Accepted', 'Arriving', 'In Progress'].includes(row.status))
            .reduce((sum, row) => sum + Number(row.total), 0);
        const waitingApproval = accounts.filter((account) =>
            account.role === 'CLP'
            && !account.approved
            && ['Pending', 'Active'].includes(account.status)).length;
        const pendingVehicles = vehicles.filter((vehicle) => vehicle.status === 'Pending Approval');
        const metrics = element('div', undefined, 'dashboard-metrics');
        metrics.append(
            metric('Accounts in scope', total),
            metric('Active accounts', countStatus('Active')),
            metric('Pending accounts', countStatus('Pending')),
            metric('Rider accounts awaiting NAV approval', waitingApproval),
            metric('Rider applications awaiting NAV approval', applications.length),
            metric('Active rides', activeRides),
            metric('Vehicles awaiting review', pendingVehicles.length),
        );
        const actions = element('div', undefined, 'nav-actions');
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
            riderApplicationsCard(applications),
        );
    }

    async function renderAccounts() {
        const [accountResponse, vehicleResponse, applicationResponse] = await Promise.all([
            request('admin/accounts/list.php'),
            request('admin/vehicles.php'),
            request('admin/rider-applications.php'),
        ]);
        const accountRows = accountResponse.accounts.map((account) => {
            const creator = account.creator
                ? `${account.creator.first_name} ${account.creator.last_name} (${account.creator.role})`
                : '—';
            const approval = element('span', accountApproval(account), `status ${account.approved ? 'Approved' : 'Pending'}`);
            const actions = element('div', undefined, 'row-actions');
            const canApprove = account.role === 'CLP'
                && (account.status === 'Pending'
                    || (account.status === 'Active' && !account.rider_approved));
            if (canApprove) {
                actions.append(actionButton('Approve', async () => {
                    await request('admin/accounts/approve.php', {
                        method: 'POST',
                        body: {user_id: Number(account.id)},
                    });
                    showMessage(`${account.role === 'CLP' ? 'Rider' : 'Commuter'} account approved.`);
                    await openModule('accounts');
                }, 'button button-primary'));
            }
            if (account.status === 'Active' || ['Suspended', 'Disabled'].includes(account.status)) {
                const statusForm = document.createElement('form');
                statusForm.className = 'nav-status-form';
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
        const actions = element('div', undefined, 'nav-actions');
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
            riderApplicationsCard(
                applicationResponse.applications
                    .filter((application) => application.status === 'Pending'),
            ),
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
            if (result.credentials) window.alert(`Account ID: ${result.account.account_id}\nLogin PIN: ${result.credentials.login_pin}\nDebit PIN: ${result.credentials.debit_pin}\n\nSave these credentials now. They will not be shown again.`);
            dialog.close();
            accountForm.reset();
            updateRiderFields();
            showMessage(role === 'CLP'
                ? 'Rider account created. It is pending NAV approval and cannot sign in until approved.'
                : 'Commuter account created and active. The account can sign in immediately.');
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
    document.getElementById('nav-close-account').addEventListener('click', () => dialog.close());
    document.getElementById('nav-close-rider-review').addEventListener('click', () => riderReviewDialog.close());
    approveRiderButton.addEventListener('click', () => {
        approveRiderApplication().catch((error) => showMessage(error.message, true));
    });
    accountForm.elements.role.addEventListener('change', updateRiderFields);
    accountForm.addEventListener('submit', submitAccount);

    document.getElementById('nav-sign-out').addEventListener('click', async () => {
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
        if (currentUser.role !== 'NAV') {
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