<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $pageTitle }}</title>
    <link rel="stylesheet" href="{{ $assetPrefix }}fonts/nunito.css">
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
.welcome-row { display: flex; align-items: end; justify-content: space-between; gap: 16px; padding: 12px 10px 8px 0; grid-area: header; }
.welcome-row h1 { font-size: clamp(28px, 4vw, 38px); }
.badge { border-radius: 99px; padding: 8px 13px; background: var(--soft); color: var(--primary); font-size: 12px; font-weight: 800; }
/* Sidebar layout: named areas keep the module list in the left column no matter
   how the content beside it is sized. Auto-placement alone pushed it right. */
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
.module-content { grid-area: main; display: grid; gap: 18px; min-width: 0; padding: 12px 0 8px; }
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
        /* CEO Accounts UI styles */
        .welcome-row h1 { font-size: 17px; letter-spacing: -.02em; text-transform: uppercase; }
        .welcome-row h1::first-letter { font-size: 1.15em; }
        #nav-content > .card { padding: 16px 20px; border: 1px solid #f1f5f9; border-radius: 6px; background: #fff; box-shadow: 0 4px 20px rgb(226 232 240 / 45%), 0 1px 4px rgb(241 245 249 / 80%); }
        #nav-content > .card > h3 { margin: 0 0 12px; }
        .ceo-create-fab { position: fixed; right: 20px; bottom: 20px; z-index: 80; display: grid; width: 52px; height: 52px; place-items: center; padding: 0; border: 0; border-radius: 50%; background: #0066cc; color: #fff; cursor: pointer; box-shadow: 0 8px 24px rgb(15 23 42 / 28%); }
        .ceo-create-fab:hover, .ceo-create-fab:focus-visible { background: #004c99; transform: translateY(-2px); }
        .ceo-create-fab:focus-visible { outline: 3px solid rgb(29 78 216 / 28%); outline-offset: 3px; }
        .ceo-create-fab svg { width: 26px; height: 26px; }
        .account-grid { display: grid; gap: 12px; }
        .account-grid-toolbar, .account-grid-footer { display: flex; align-items: center; justify-content: space-between; gap: 10px; flex-wrap: wrap; }
        .account-grid-toolbar label { display: flex; align-items: center; gap: 8px; color: #151515; font-weight: 700; }
        .account-grid-toolbar select, .account-grid-search input { padding: 6px 10px; border: 1px solid #d1d5db; border-bottom-color: #8a8d90; border-radius: 2px; background: #fff; color: #151515; }
        .account-grid-toolbar select:focus, .account-grid-search input:focus { outline: none; border-bottom: 2px solid #0066cc; }
        .account-grid-toolbar select { width: auto; min-width: 72px; }
        .account-grid-search { display: flex; align-items: center; gap: 8px; }
        .account-grid-search input { width: min(280px, 62vw); }
        .account-grid .table-wrap { margin: 0; border: 1px solid #e2e8f0; border-radius: 2px; box-shadow: none; }
        .account-table { width: 100%; min-width: 960px; table-layout: fixed; border-collapse: collapse; border-spacing: 0; font-size: 11px; line-height: 1.25; font-variant-numeric: tabular-nums; background: #fff; }
        .account-table th { padding: 5px 8px; border: 1px solid #e2e8f0; background: #f8fafc; color: #151515; font-size: 9px; font-weight: 800; line-height: 1.2; text-align: center; vertical-align: middle; white-space: normal; overflow-wrap: anywhere; }
        .account-table td { padding: 5px 8px; border: 1px solid #e2e8f0; color: #151515; text-align: left; overflow-wrap: anywhere; vertical-align: middle; }
        .account-table td:nth-child(1), .account-table td:nth-child(2), .account-table td:nth-child(6), .account-table td:nth-child(7) { text-align: center; }
        .account-table th:nth-child(1) { width: 4%; } .account-table th:nth-child(2) { width: 8%; } .account-table th:nth-child(3) { width: 14%; }
        .account-table th:nth-child(4) { width: 15%; } .account-table th:nth-child(5) { width: 17%; } .account-table th:nth-child(6) { width: 8%; }
        .account-table th:nth-child(7) { width: 8%; } .account-table th:nth-child(8) { width: 26%; }
        .account-table tbody tr:nth-child(even) { background: #fafafa; }
        .account-table tbody tr:hover { background: #f0f7ff; }
        .account-table .row-actions { display: inline-flex; flex-wrap: nowrap; gap: 4px; padding: 0; border: 0; background: transparent; max-width: 100%; }
        .account-table .row-actions .button { min-height: 22px; padding: 2px 7px; border: 0; border-radius: 3px; font-size: 10px; font-weight: 700; line-height: 1.2; white-space: nowrap; color: #fff; }
        .account-table .row-actions .button-action-info { background: #f59e0b; }
        .account-table .row-actions .button-action-info:hover { background: #d97706; }
        .account-table .row-actions .button-action-edit { background: #5b8def; }
        .account-table .row-actions .button-action-edit:hover { background: #3b71df; }
        .account-table .row-actions .button-action-danger { background: #f1556c; }
        .account-table .row-actions .button-action-danger:hover { background: #dc3545; }
        .account-table .row-actions .button-action-success { background: #10b981; }
        .account-table .row-actions .button-action-success:hover { background: #059669; }
        .account-sort { width: 100%; padding: 0; border: 0; background: transparent; color: inherit; font-size: inherit; font-weight: 800; letter-spacing: inherit; text-transform: inherit; text-align: center; }
        .account-sort:focus-visible, .account-page-button:focus-visible { outline: 3px solid rgb(29 78 216 / 28%); outline-offset: 3px; }
        .account-grid-count { margin: 0; color: var(--muted); font-size: 13px; }
        .account-pagination { display: flex; align-items: center; gap: 6px; }
        .account-pagination .button { min-height: 32px; padding: 5px 12px; border-radius: 4px; border: 1px solid #d2d2d2; background: #fff; color: #151515; font-weight: 600; }
        .account-pagination .button:hover:not(:disabled) { background: #f5f5f5; }
        .account-pagination .button:disabled { cursor: not-allowed; opacity: .5; }
        .account-name-trigger { color: #2563eb; font-weight: 600; cursor: pointer; background: transparent; border: 0; padding: 0; font: inherit; text-align: left; }
        .account-name-trigger:hover, .account-name-trigger:focus-visible { text-decoration: underline; outline: none; }
        .account-hover-card { position: fixed; z-index: 120; min-width: 265px; max-width: 340px; padding: 12px 14px; border: 1px solid #e2e8f0; border-radius: 8px; background: #fff; box-shadow: 0 12px 32px rgb(15 23 42 / 16%); pointer-events: none; }
        .account-hover-card::after { content: ''; position: absolute; left: 24px; bottom: -6px; width: 10px; height: 10px; background: #fff; border-right: 1px solid #e2e8f0; border-bottom: 1px solid #e2e8f0; transform: rotate(45deg); }
        .account-hover-card.is-below::after { bottom: auto; top: -6px; border-right: 0; border-bottom: 0; border-left: 1px solid #e2e8f0; border-top: 1px solid #e2e8f0; }
        .account-hover-head { display: flex; align-items: center; gap: 7px; margin-bottom: 10px; font-size: 13px; font-weight: 800; color: #0f172a; }
        .account-hover-icon { display: grid; place-items: center; width: 16px; height: 16px; border-radius: 50%; background: #3b82f6; color: #fff; font-size: 10px; font-weight: 800; font-style: normal; flex: 0 0 auto; }
        .account-hover-body { display: flex; align-items: flex-start; gap: 12px; }
        .account-hover-photo { flex: 0 0 68px; width: 68px; height: 68px; border: 1px solid #cbd5e1; border-radius: 4px; background: #eff6ff; color: #2563eb; display: grid; place-items: center; font-size: 20px; font-weight: 800; overflow: hidden; }
        .account-hover-photo img { width: 100%; height: 100%; object-fit: cover; display: block; }
        .account-hover-lines { display: grid; gap: 2px; min-width: 0; font-size: 10.5px; line-height: 1.4; color: #334155; text-transform: uppercase; }
        .account-hover-lines strong { color: #0f172a; font-size: 11px; font-weight: 800; }
        .swal-account-card { display: flex; align-items: center; gap: 12px; padding: 10px 12px; margin: 0 auto 12px; border: 1px solid #e2e8f0; border-radius: 6px; background: #f8fafc; text-align: left; }
        .swal-account-avatar { flex: 0 0 46px; width: 46px; height: 46px; border-radius: 50%; border: 2px solid #fff; box-shadow: 0 2px 6px rgb(15 23 42 / 12%); background: #eff6ff; color: #0066cc; display: grid; place-items: center; font-size: 15px; font-weight: 800; overflow: hidden; }
        .swal-account-avatar img { width: 100%; height: 100%; object-fit: cover; display: block; }
        .swal-account-meta { display: grid; gap: 2px; min-width: 0; }
        .swal-account-name { color: #0f172a; font-size: 14px; font-weight: 800; overflow-wrap: anywhere; }
        .swal-account-sub { color: #64748b; font-size: 12px; overflow-wrap: anywhere; }
        .swal-decision-text { margin: 0; color: #475569; font-size: 14px; }
        #nav-account-info-dialog { width: min(620px, calc(100vw - 32px)); max-height: 88vh; border-radius: 6px; }
        #nav-account-info-content { display: grid; gap: 14px; }
        .account-profile-banner { display: flex; align-items: center; gap: 14px; padding: 12px 14px; border: 1px solid #d2d2d2; border-radius: 4px; background: #fafafa; }
        .account-profile-avatar { flex: 0 0 64px; width: 64px; height: 64px; border-radius: 50%; border: 2px solid #fff; box-shadow: 0 2px 8px rgb(15 23 42 / 12%); background: var(--soft); color: var(--primary); display: grid; place-items: center; font-size: 20px; font-weight: 800; overflow: hidden; }
        .account-profile-avatar img { width: 100%; height: 100%; object-fit: cover; display: block; }
        .account-profile-meta { display: grid; gap: 3px; min-width: 0; flex: 1 1 auto; }
        .account-profile-name { color: var(--ink); font-size: 16px; font-weight: 800; overflow-wrap: anywhere; }
        .account-profile-sub { color: var(--muted); font-size: 12.5px; overflow-wrap: anywhere; }
        .account-profile-badges { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 4px; }
        .account-profile-pill { display: inline-flex; align-items: center; padding: 2px 9px; border-radius: 999px; background: #e2e8f0; color: var(--ink); font-size: 11px; font-weight: 800; }
        .account-profile-pill.is-role { background: var(--soft); color: var(--primary); }
        .account-profile-pill.is-active { background: #dcfce7; color: #166534; }
        .account-profile-pill.is-pending { background: #fef3c7; color: #92400e; }
        .ceo-form-rows { display: grid; gap: 14px; }
        .ceo-form-row { display: grid; grid-template-columns: 165px minmax(0, 1fr); align-items: center; gap: 16px; }
        .ceo-form-row[hidden] { display: none !important; }
        .ceo-form-row.is-top { align-items: start; }
        .ceo-form-row.is-top > label { padding-top: 8px; }
        .ceo-form-row > label { display: block; margin: 0; color: #151515; font-size: 12px; font-weight: 800; letter-spacing: .04em; text-transform: uppercase; }
        .ceo-form-control { display: grid; gap: 6px; min-width: 0; }
        .ceo-info-value { padding: 7px 10px; border: 1px solid #e2e8f0; border-radius: 4px; background: #fff; color: #151515; font-size: 13.5px; overflow-wrap: anywhere; }
        #nav-account-info-dialog .ceo-form-control input { width: 100%; padding: 7px 10px; border: 1px solid #d1d5db; border-bottom-color: #8a8d90; border-radius: 2px; background: #fff; color: #151515; font-size: 13.5px; }
        #nav-account-info-dialog .ceo-form-control input:focus { outline: none; border-bottom: 2px solid #0066cc; }
        .ceo-password-meter { width: 100%; height: 4px; border-radius: 2px; background: #fde68a; overflow: hidden; }
        .ceo-password-meter-fill { width: 0%; height: 100%; background: #f59e0b; transition: width .2s ease, background-color .2s ease; }
        .ceo-create-actions { display: flex; align-items: center; gap: 14px; padding-top: 10px; }
        .ceo-create-submit { min-height: 36px; padding: 7px 18px; border-radius: 4px; background: #0066cc; border-color: #0066cc; color: #fff; font-weight: 600; }
        .ceo-create-submit:hover { background: #004c99; border-color: #004c99; }
        .ceo-create-cancel { min-height: 36px; padding: 7px 10px; border: 0; border-radius: 4px; background: transparent; color: #0066cc; font-weight: 600; }
        .ceo-create-cancel:hover { background: #eff6ff; color: #004c99; }
        .ceo-confirm-dialog { width: min(380px, calc(100vw - 32px)); max-width: none; padding: 22px; border: 1px solid var(--line); border-radius: 12px; background: var(--surface); color: var(--ink); box-shadow: 0 24px 80px rgb(15 23 42 / 25%); }
        .ceo-confirm-dialog::backdrop { background: rgb(15 23 42 / 48%); }
        .ceo-confirm-dialog h2 { margin: 0 0 8px; font-size: 18px; }
        .ceo-confirm-dialog p { margin: 0 0 18px; color: var(--muted); font-size: 14px; }
        .ceo-confirm-actions { display: flex; justify-content: flex-end; gap: 8px; }
        .ceo-confirm-actions .button { min-width: 72px; }
        /* NAV profile summary card (Dashboard) */
        .nav-verification-heading { margin: 0 0 10px; color: #1e296b; font-size: 16px; font-weight: 800; }
        .nav-profile-summary-card { padding: 24px 28px; border: 1px solid #eef2f6; border-radius: 10px; background: #fff; box-shadow: 0 4px 20px rgb(226 232 240 / 45%), 0 1px 4px rgb(241 245 249 / 80%); }
        .nav-profile-summary-inner { display: flex; align-items: flex-start; gap: 24px; padding-bottom: 18px; border-bottom: 1px solid #eef2f6; }
        .nav-summary-avatar { flex: 0 0 84px; width: 84px; height: 84px; border-radius: 10px; background: #5b8def; color: #fff; display: grid; place-items: center; font-size: 28px; font-weight: 800; overflow: hidden; }
        .nav-summary-avatar img { width: 100%; height: 100%; object-fit: cover; display: block; }
        .nav-summary-details { display: grid; gap: 8px; min-width: 0; font-size: 13.5px; }
        .nav-summary-line { display: flex; align-items: center; gap: 8px; color: #2bb5a0; font-weight: 600; overflow-wrap: anywhere; }
        .nav-summary-line svg { width: 16px; height: 16px; flex-shrink: 0; color: #94a3b8; }
        .nav-summary-kv { color: #1e296b; font-weight: 700; overflow-wrap: anywhere; }
        .nav-summary-kv span { color: #2bb5a0; font-weight: 600; }
        @media (max-width: 560px) { .nav-profile-summary-inner { flex-direction: column; gap: 16px; } }
        @media (max-width: 760px) { .account-grid-toolbar { align-items: stretch; } .account-grid-search { width: 100%; } .account-grid-search input { width: 100%; } .account-grid-toolbar label { justify-content: space-between; } }
        @media (max-width: 560px) { .ceo-form-row { grid-template-columns: 1fr; gap: 6px; } .ceo-form-row.is-top > label { padding-top: 0; } }
        @media (max-width: 520px) { .account-profile-banner { align-items: flex-start; } }
    </style>
</head>
<body>
<div class="shell">
    @include('Header.header', [
        'brandHref' => ($assetPrefix ?? '') . 'index',
        'userElementId' => 'nav-user',
        'roleBadge' => 'NAV',
        'signOutId' => 'nav-sign-out',
    ])

    <main id="workspace">
        <section class="welcome-row">
            <div>
                <p class="eyebrow">NAV portal</p>
                <h1 id="nav-page-title">Dashboard</h1>
            </div>
        </section>
        @include('Sidebar.sidebar', [
            'navAriaLabel' => 'NAV dashboard sections',
            'activeNav' => 'dashboard',
            'navItems' => [
                ['key' => 'dashboard', 'label' => 'Dashboard', 'type' => 'button', 'module' => 'dashboard'],
                ['key' => 'for-approval', 'label' => 'For-Approval', 'href' => 'For-Approval'],
            ],
        ])
        <section id="nav-content" class="module-content" aria-live="polite">
            <p class="empty">Checking your NAV session…</p>
        </section>
    </main>
</div>
@include('Drawer.drawer', [
    'drawerId' => 'nav-profile-drawer',
    'drawerTitle' => 'Account Profile',
    'drawerRole' => 'NAV',
    'drawerAvatarInitial' => 'N',
    'drawerItems' => [
        ['label' => 'Dashboard', 'href' => 'dashboard'],
        ['label' => 'For-Approval', 'href' => 'For-Approval'],
    ],
])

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
<dialog class="account-create-dialog" id="nav-account-info-dialog" aria-labelledby="nav-account-info-title">
    <div class="account-create-header">
        <h2 id="nav-account-info-title">Account information</h2>
        <button class="dialog-close" id="nav-close-account-info" type="button" aria-label="Close dialog">&times;</button>
    </div>
    <div id="nav-account-info-content"></div>
</dialog>
<div class="nav-toast" id="nav-toast" role="status" hidden></div>
<div class="account-hover-card" id="nav-account-hover-card" role="tooltip" hidden></div>
<script src="{{ $assetPrefix }}vendor/sweetalert2.all.min.js"></script>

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
    const riderReviewDialog = document.getElementById('nav-rider-review-dialog');
    const riderReviewContent = document.getElementById('nav-rider-review-content');
    const approveRiderButton = document.getElementById('nav-approve-rider-application');
    const accountInfoDialog = document.getElementById('nav-account-info-dialog');
    const accountInfoContent = document.getElementById('nav-account-info-content');
    const hoverCard = document.getElementById('nav-account-hover-card');
    const moduleNames = {dashboard: 'Dashboard'};
    let activeModule = 'dashboard';
    let currentUser = null;
    let activeRiderApplication = null;
    let toastTimer;
    let accountData = [];
    let accountPage = 1;
    let accountPageSize = 25;
    let accountSearch = '';
    let accountSort = {key: 'created_at', direction: 'asc', chosen: false};

    function showMessage(message, isError = false) {
        if (typeof Swal !== 'undefined') {
            Swal.fire({
                target: document.querySelector('dialog[open]') || document.body,
                icon: isError ? 'error' : 'success',
                title: isError ? 'Error' : 'Success',
                text: String(message || ''),
                confirmButtonColor: '#1d4ed8',
            });
            return;
        }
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

    function resolvePhotoUrl(photoPath) {
        if (!photoPath || typeof photoPath !== 'string') return null;
        if (photoPath.startsWith('http://') || photoPath.startsWith('https://') || photoPath.startsWith('/')) return photoPath;
        return photoPath.startsWith('uploads/') ? `/api/${photoPath}` : `/${photoPath}`;
    }

    function formatMobileInput(value) {
        const digits = String(value || '').replace(/\D/g, '').slice(0, 11);
        if (digits.length <= 4) return digits;
        if (digits.length <= 7) return `${digits.slice(0, 4)} ${digits.slice(4)}`;
        return `${digits.slice(0, 4)} ${digits.slice(4, 7)} ${digits.slice(7)}`;
    }

    function accountProfileBanner(account) {
        const banner = element('div', undefined, 'account-profile-banner');
        const avatar = element('div', undefined, 'account-profile-avatar');
        const fullName = [account.first_name, account.middle_name, account.last_name].filter(Boolean).join(' ') || 'Unknown account';
        const initials = [account.first_name, account.last_name].filter(Boolean).map((p) => p.trim().charAt(0).toUpperCase()).join('') || 'U';
        const photoUrl = resolvePhotoUrl(account.photo_path);
        const setInitials = () => avatar.replaceChildren(document.createTextNode(initials));
        if (photoUrl) {
            const img = document.createElement('img');
            img.src = photoUrl;
            img.alt = `${fullName} profile photo`;
            img.addEventListener('error', setInitials, {once: true});
            avatar.append(img);
        } else {
            setInitials();
        }
        const meta = element('div', undefined, 'account-profile-meta');
        const identityLine = account.username || (account.email || '—');
        meta.append(
            element('div', fullName, 'account-profile-name'),
            element('div', `ID ${String(account.id).padStart(4, '0')} · ${identityLine}`, 'account-profile-sub'),
        );
        const badges = element('div', undefined, 'account-profile-badges');
        const roleLabel = account.role === 'CLP' ? 'Rider' : account.role === 'CLB' ? 'Commuter' : (account.role || '—');
        badges.append(element('span', roleLabel, 'account-profile-pill is-role'));
        if (account.status) {
            const statusClass = account.status === 'Active' ? ' is-active' : account.status === 'Pending' ? ' is-pending' : '';
            badges.append(element('span', account.status, `account-profile-pill${statusClass}`));
        }
        meta.append(badges);
        banner.append(avatar, meta);
        return banner;
    }

    function renderSwalAccountDecision(account, messageText) {
        const container = Swal.getHtmlContainer();
        if (!container) return;
        const fullName = [account.first_name, account.middle_name, account.last_name].filter(Boolean).join(' ') || 'Unknown account';
        const initials = [account.first_name, account.last_name].filter(Boolean).map((p) => p.trim().charAt(0).toUpperCase()).join('') || 'U';
        const roleLabel = account.role === 'CLP' ? 'Rider' : account.role === 'CLB' ? 'Commuter' : (account.role || '—');
        const idStr = String(account.id).padStart(4, '0');
        const cardNode = element('div', undefined, 'swal-account-card');
        const avatar = element('div', undefined, 'swal-account-avatar');
        const photoUrl = resolvePhotoUrl(account.photo_path);
        const setInitials = () => avatar.replaceChildren(document.createTextNode(initials));
        if (photoUrl) {
            const img = document.createElement('img');
            img.src = photoUrl;
            img.alt = `${fullName} photo`;
            img.addEventListener('error', setInitials, {once: true});
            avatar.append(img);
        } else {
            setInitials();
        }
        const meta = element('div', undefined, 'swal-account-meta');
        meta.append(
            element('div', fullName, 'swal-account-name'),
            element('div', `ID ${idStr} · ${roleLabel}`, 'swal-account-sub'),
        );
        cardNode.append(avatar, meta);
        container.replaceChildren(cardNode, element('p', messageText, 'swal-decision-text'));
    }

    function showAccountHover(account, target) {
        if (!hoverCard) return;
        const fullName = [account.first_name, account.last_name].filter(Boolean).join(' ') || 'Unknown account';
        const initials = [account.first_name, account.last_name].filter(Boolean).map((p) => p.trim().charAt(0).toUpperCase()).join('') || 'U';
        const roleLabel = account.role === 'CLP' ? 'Rider' : account.role === 'CLB' ? 'Commuter' : (account.role || '—');
        const head = element('div', undefined, 'account-hover-head');
        const icon = element('span', 'i', 'account-hover-icon');
        head.append(icon, document.createTextNode('Account Details'));

        const body = element('div', undefined, 'account-hover-body');
        const photoBox = element('div', undefined, 'account-hover-photo');
        const photoUrl = resolvePhotoUrl(account.photo_path);
        const setInitials = () => photoBox.replaceChildren(document.createTextNode(initials));
        if (photoUrl) {
            const img = document.createElement('img');
            img.src = photoUrl;
            img.alt = `${fullName} photo`;
            img.addEventListener('error', setInitials, {once: true});
            photoBox.append(img);
        } else {
            setInitials();
        }
        const lines = element('div', undefined, 'account-hover-lines');
        lines.append(
            element('strong', fullName),
            element('span', `${roleLabel} · ID ${String(account.id).padStart(4, '0')}`),
            element('span', account.address || '—'),
            element('span', account.phone ? formatMobileInput(account.phone) : '—'),
        );
        body.append(photoBox, lines);
        hoverCard.replaceChildren(head, body);
        hoverCard.hidden = false;

        const rect = target.getBoundingClientRect();
        const cardRect = hoverCard.getBoundingClientRect();
        let top = rect.top - cardRect.height - 10;
        let isBelow = false;
        if (top < 8) {
            top = rect.bottom + 10;
            isBelow = true;
        }
        const left = Math.max(8, Math.min(window.innerWidth - cardRect.width - 8, rect.left));
        hoverCard.classList.toggle('is-below', isBelow);
        hoverCard.style.top = `${top}px`;
        hoverCard.style.left = `${left}px`;
    }

    function hideAccountHover() {
        if (hoverCard) hoverCard.hidden = true;
    }
    window.addEventListener('scroll', hideAccountHover, {passive: true});

    function viewAccountInfo(account) {
        document.getElementById('nav-account-info-title').textContent = 'Account information';
        const fields = [
            ['Mobile number', account.phone ? formatMobileInput(account.phone) : '—'],
            ['Birthdate', account.birthdate || '—'],
            ['Address', account.address || '—'],
            ['Approval', accountApproval(account)],
            ['Login PIN', account.login_pin || '—'],
            ['Debit PIN', account.debit_pin || '—'],
        ];
        const rows = element('div', undefined, 'ceo-form-rows');
        fields.forEach(([label, value]) => {
            const row = element('div', undefined, 'ceo-form-row');
            const lbl = element('label', label);
            const ctrl = element('div', undefined, 'ceo-form-control');
            ctrl.append(element('div', value, 'ceo-info-value'));
            row.append(lbl, ctrl);
            rows.append(row);
        });
        const actions = element('div', undefined, 'ceo-create-actions');
        const closeBtn = element('button', 'Close', 'button ceo-create-submit');
        closeBtn.type = 'button';
        closeBtn.addEventListener('click', () => accountInfoDialog.close());
        actions.append(closeBtn);
        rows.append(actions);
        accountInfoContent.replaceChildren(accountProfileBanner(account), rows);
        accountInfoDialog.showModal();
    }

    function updatePasswordMeterPair(passInput, confirmInput, passFill, confirmFill) {
        const val = passInput.value || '';
        const confirmVal = confirmInput.value || '';
        const matches = val.length > 0 && confirmVal === val;
        let score = 0;
        if (val.length >= 6) score++;
        if (val.length >= 10) score++;
        if (/[a-z]/.test(val) && /[A-Z]/.test(val)) score++;
        if (/\d/.test(val)) score++;
        if (/[^A-Za-z0-9]/.test(val)) score++;
        const pct = val.length ? Math.min(100, Math.max(15, score * 20)) : 0;
        passFill.style.width = matches ? '100%' : `${pct}%`;
        passFill.style.backgroundColor = matches ? '#10b981' : (score <= 1 ? '#ef4444' : score <= 3 ? '#f59e0b' : '#10b981');
        if (!confirmVal.length) {
            confirmFill.style.width = '0%';
        } else if (matches) {
            confirmFill.style.width = '100%';
            confirmFill.style.backgroundColor = '#10b981';
        } else {
            confirmFill.style.width = '100%';
            confirmFill.style.backgroundColor = '#ef4444';
        }
    }

    function editAccount(account) {
        document.getElementById('nav-account-info-title').textContent = 'Edit account';
        const formElement = document.createElement('form');
        const rows = element('div', undefined, 'ceo-form-rows');
        const field = (label, name, value, type = 'text') => {
            const row = element('div', undefined, 'ceo-form-row');
            const id = `nav-edit-${name}`;
            const lbl = element('label', label);
            lbl.setAttribute('for', id);
            const ctrl = element('div', undefined, 'ceo-form-control');
            const input = document.createElement('input');
            input.id = id;
            input.name = name;
            input.type = type;
            input.value = value || '';
            input.required = name === 'first_name' || name === 'last_name' || name === 'email';
            if (name === 'username') {
                input.minLength = 3;
                input.maxLength = 32;
                input.pattern = '[A-Za-z][A-Za-z0-9._-]{2,31}';
                input.placeholder = 'e.g. juan.delacruz';
            }
            if (name === 'phone') {
                input.inputMode = 'numeric';
                input.pattern = '[0-9]{4}\\s?[0-9]{3}\\s?[0-9]{4}';
                input.maxLength = 13;
                input.placeholder = '09XX XXX XXXX';
                input.value = formatMobileInput(value);
                input.addEventListener('input', () => { input.value = formatMobileInput(input.value); });
            }
            ctrl.append(input);
            row.append(lbl, ctrl);
            return row;
        };
        const passRow = field('Password (optional)', 'password', '', 'password');
        passRow.classList.add('is-top');
        const passInput = passRow.querySelector('input');
        passInput.minLength = 6;
        passInput.maxLength = 200;
        passInput.placeholder = 'Leave blank to keep current';
        const passMeter = element('div', undefined, 'ceo-password-meter');
        const passFill = element('div', undefined, 'ceo-password-meter-fill');
        passMeter.append(passFill);
        passRow.querySelector('.ceo-form-control').append(passMeter);

        const confirmRow = field('Confirm password', 'password_confirm', '', 'password');
        confirmRow.classList.add('is-top');
        const confirmInput = confirmRow.querySelector('input');
        confirmInput.minLength = 6;
        confirmInput.maxLength = 200;
        confirmInput.placeholder = 'Confirm new password';
        const confirmMeter = element('div', undefined, 'ceo-password-meter');
        const confirmFill = element('div', undefined, 'ceo-password-meter-fill');
        confirmMeter.append(confirmFill);
        confirmRow.querySelector('.ceo-form-control').append(confirmMeter);

        const syncEditMeters = () => updatePasswordMeterPair(passInput, confirmInput, passFill, confirmFill);
        passInput.addEventListener('input', syncEditMeters);
        confirmInput.addEventListener('input', syncEditMeters);

        rows.append(
            field('Username', 'username', account.username || ''),
            field('Email', 'email', account.email, 'email'),
            field('Mobile number', 'phone', account.phone, 'tel'),
            field('First name', 'first_name', account.first_name),
            field('Last name', 'last_name', account.last_name),
            field('Birthdate', 'birthdate', account.birthdate, 'date'),
            field('Address', 'address', account.address),
            passRow,
            confirmRow,
        );
        const actions = element('div', undefined, 'ceo-create-actions');
        const save = element('button', 'Save changes', 'button ceo-create-submit');
        save.type = 'submit';
        const cancel = element('button', 'Cancel', 'button ceo-create-cancel');
        cancel.type = 'button';
        cancel.addEventListener('click', () => accountInfoDialog.close());
        actions.append(save, cancel);
        rows.append(actions);
        formElement.append(rows);
        formElement.addEventListener('submit', async (event) => {
            event.preventDefault();
            const data = new FormData(formElement);
            const phoneVal = String(data.get('phone') || '').replace(/\D/g, '');
            if (phoneVal && !/^\d{11}$/.test(phoneVal)) {
                showMessage('Mobile number must contain exactly 11 digits.', true);
                return;
            }
            const newPass = String(data.get('password') || '');
            const confirmPass = String(data.get('password_confirm') || '');
            if (newPass || confirmPass) {
                if (newPass.length < 6 || newPass.length > 200) {
                    showMessage('Password must contain between 6 and 200 characters.', true);
                    return;
                }
                if (newPass !== confirmPass) {
                    showMessage('Passwords do not match.', true);
                    return;
                }
            }
            const body = {
                user_id: Number(account.id),
                username: String(data.get('username') || '').trim(),
                email: String(data.get('email') || ''),
                phone: phoneVal,
                first_name: String(data.get('first_name') || ''),
                middle_name: account.middle_name || '',
                last_name: String(data.get('last_name') || ''),
                birthdate: String(data.get('birthdate') || ''),
                address: String(data.get('address') || ''),
            };
            if (newPass) body.password = newPass;
            save.disabled = true;
            try {
                await request('admin/accounts/update.php', {method: 'POST', body});
                accountInfoDialog.close();
                showMessage('Account information updated.');
                await openModule('accounts');
            } catch (error) {
                showMessage(error.message, true);
            } finally {
                save.disabled = false;
            }
        });
        accountInfoContent.replaceChildren(accountProfileBanner(account), formElement);
        accountInfoDialog.showModal();
    }

    function accountValue(account, key) {
        switch (key) {
            case 'id': return Number(account.id);
            case 'name': return `${account.first_name || ''} ${account.last_name || ''}`.trim();
            case 'username': return account.username || account.email || '';
            case 'address': return account.address || '';
            case 'login_pin': return account.login_pin || '';
            case 'debit_pin': return account.debit_pin || '';
            default: return account.created_at || '';
        }
    }

    function fuzzyNormalize(value) {
        return String(value ?? '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLocaleLowerCase();
    }

    function editDistance(a, b, limit) {
        if (Math.abs(a.length - b.length) > limit) return limit + 1;
        let prevPrev = null;
        let prev = Array.from({length: b.length + 1}, (_, i) => i);
        for (let i = 1; i <= a.length; i++) {
            const current = [i];
            let rowMin = i;
            for (let j = 1; j <= b.length; j++) {
                const cost = a[i - 1] === b[j - 1] ? 0 : 1;
                let value = Math.min(prev[j] + 1, current[j - 1] + 1, prev[j - 1] + cost);
                if (prevPrev && i > 1 && j > 1 && a[i - 1] === b[j - 2] && a[i - 2] === b[j - 1]) {
                    value = Math.min(value, prevPrev[j - 2] + 1);
                }
                current[j] = value;
                if (value < rowMin) rowMin = value;
            }
            if (rowMin > limit) return limit + 1;
            prevPrev = prev;
            prev = current;
        }
        return prev[b.length];
    }

    function isSubsequence(needle, haystack) {
        let i = 0;
        for (const ch of haystack) {
            if (ch === needle[i] && ++i === needle.length) return true;
        }
        return needle.length === 0;
    }

    function fuzzyTokenScore(tokenText, haystack, words) {
        if (haystack.includes(tokenText)) return words.some((word) => word.startsWith(tokenText)) ? 120 : 100;
        if (tokenText.length < 3 || !/\D/.test(tokenText)) return 0;
        const limit = tokenText.length <= 5 ? 1 : 2;
        let best = 0;
        for (const word of words) {
            const distance = Math.min(editDistance(tokenText, word, limit), editDistance(tokenText, word.slice(0, tokenText.length), limit));
            if (distance <= limit) best = Math.max(best, 80 - distance * 15);
        }
        if (best) return best;
        return isSubsequence(tokenText, haystack) ? 40 : 0;
    }

    function accountFuzzyScore(account, query) {
        const tokens = fuzzyNormalize(query).split(/[\s,]+/).filter(Boolean);
        if (!tokens.length) return 1;
        const firstLast = fuzzyNormalize([account.first_name, account.middle_name, account.last_name].filter(Boolean).join(' '));
        const lastFirst = fuzzyNormalize([account.last_name, account.first_name, account.middle_name].filter(Boolean).join(' '));
        const haystack = fuzzyNormalize([String(account.id).padStart(4, '0'), account.id, firstLast, lastFirst, account.username, account.email, account.address, account.login_pin, account.debit_pin].filter((v) => v !== null && v !== undefined && v !== '').join(' '));
        const words = haystack.split(/[^a-z0-9]+/).filter(Boolean);
        let total = 0;
        for (const tokenText of tokens) {
            const score = fuzzyTokenScore(tokenText, haystack, words);
            if (!score) return 0;
            total += score;
        }
        let average = total / tokens.length;
        if (tokens.length > 1) {
            const phrase = tokens.join(' ');
            if (lastFirst.startsWith(phrase) || firstLast.startsWith(phrase)) average += 60;
            else if (lastFirst.includes(phrase) || firstLast.includes(phrase)) average += 30;
        }
        return average;
    }

    function renderAccountGrid(accounts) {
        accountData = accounts;
        const root = element('div', undefined, 'account-grid');
        const toolbar = element('div', undefined, 'account-grid-toolbar');
        const sizeLabel = element('label', 'Show');
        const size = document.createElement('select');
        size.setAttribute('aria-label', 'Accounts per page');
        [10, 25, 50, 100].forEach((value) => {
            const option = element('option', value);
            option.value = value;
            size.append(option);
        });
        size.value = String(accountPageSize);
        size.addEventListener('change', () => {
            accountPageSize = Number(size.value);
            accountPage = 1;
            refreshAccountGrid();
        });
        sizeLabel.append(size, element('span', 'entries'));

        const searchWrap = element('label', 'Search:', 'account-grid-search');
        const search = document.createElement('input');
        search.type = 'search';
        search.value = accountSearch;
        search.setAttribute('aria-label', 'Search accounts');
        search.addEventListener('input', () => {
            accountSearch = search.value;
            accountPage = 1;
            const cursor = search.selectionStart;
            refreshAccountGrid(true, cursor);
        });
        searchWrap.append(search);
        toolbar.append(sizeLabel, searchWrap);

        const query = accountSearch.trim();
        const scored = accountData.map((account) => ({account, score: query ? accountFuzzyScore(account, query) : 1})).filter((item) => item.score > 0);
        const filtered = scored.map((item) => item.account);
        const useRelevance = Boolean(query) && !accountSort.chosen;
        const activeSortKey = useRelevance ? null : accountSort.key;
        const sorted = [...scored].sort((a, b) => {
            if (useRelevance && b.score !== a.score) return b.score - a.score;
            const left = accountValue(a.account, accountSort.key);
            const right = accountValue(b.account, accountSort.key);
            const comparison = typeof left === 'number' && typeof right === 'number'
                ? left - right
                : String(left).localeCompare(String(right), undefined, {numeric: true, sensitivity: 'base'});
            return accountSort.direction === 'asc' ? comparison : -comparison;
        }).map((item) => item.account);

        const pageCount = Math.max(1, Math.ceil(sorted.length / accountPageSize));
        accountPage = Math.min(accountPage, pageCount);
        const first = (accountPage - 1) * accountPageSize;
        const visible = sorted.slice(first, first + accountPageSize);

        const tableWrap = element('div', undefined, 'table-wrap');
        const grid = document.createElement('table');
        grid.className = 'account-table';
        const headers = [
            ['No.', null],
            ['Account ID', 'id'],
            ['Account name', 'name'],
            ['Username', 'username'],
            ['Address', 'address'],
            ['Login PIN', 'login_pin'],
            ['Debit PIN', 'debit_pin'],
            ['Actions', null],
        ];
        const head = document.createElement('thead');
        const headRow = document.createElement('tr');
        headers.forEach(([label, key]) => {
            const th = document.createElement('th');
            if (key) {
                const button = element('button', `${label}${activeSortKey === key ? (accountSort.direction === 'asc' ? ' ▲' : ' ▼') : ''}`, 'account-sort');
                button.type = 'button';
                button.setAttribute('aria-label', `Sort by ${label}`);
                th.setAttribute('aria-sort', activeSortKey === key ? (accountSort.direction === 'asc' ? 'ascending' : 'descending') : 'none');
                button.addEventListener('click', () => {
                    accountSort = accountSort.key === key && accountSort.chosen
                        ? {key, direction: accountSort.direction === 'asc' ? 'desc' : 'asc', chosen: true}
                        : {key, direction: 'asc', chosen: true};
                    refreshAccountGrid();
                });
                th.append(button);
            } else {
                th.textContent = label;
            }
            headRow.append(th);
        });
        head.append(headRow);

        const body = document.createElement('tbody');
        if (!visible.length) {
            const row = document.createElement('tr');
            const cell = element('td', query ? 'No accounts match your search.' : 'No accounts found.');
            cell.colSpan = headers.length;
            row.append(cell);
            body.append(row);
        }
        visible.forEach((account, index) => {
            const row = document.createElement('tr');
            const actions = element('div', undefined, 'row-actions');
            actions.append(actionButton('View Info', () => viewAccountInfo(account), 'button button-action-info'));
            actions.append(actionButton('Reset PIN', async () => {
                if (typeof Swal !== 'undefined') {
                    const choice = await Swal.fire({
                        title: 'Reset PIN',
                        html: ' ',
                        icon: 'question',
                        showDenyButton: true,
                        showCancelButton: true,
                        confirmButtonText: 'Login PIN',
                        denyButtonText: 'Debit PIN',
                        cancelButtonText: 'Cancel',
                        didOpen: () => renderSwalAccountDecision(account, `Choose which PIN to reset for ${[account.first_name, account.last_name].filter(Boolean).join(' ')}.`),
                    });
                    if (!choice.isConfirmed && !choice.isDenied) return;
                    const pinType = choice.isConfirmed ? 'login' : 'debit';
                    const issued = await request('admin/accounts/pins/reset.php', {method: 'POST', body: {user_id: Number(account.id), pin_type: pinType}});
                    await Swal.fire({
                        icon: 'success',
                        title: `${pinType === 'login' ? 'Login' : 'Debit'} PIN reset`,
                        html: `<strong>Account ID:</strong> ${issued.account_id}<br><strong>${pinType === 'login' ? 'Login' : 'Debit'} PIN:</strong> ${issued.credentials.pin}`,
                        text: 'Save this PIN now. It will not be shown again.',
                    });
                    await openModule('accounts');
                }
            }, 'button button-action-danger'));
            actions.append(actionButton('Edit', () => editAccount(account), 'button button-action-edit'));
            if (account.status === 'Active') {
                actions.append(actionButton('Deactivate', async () => {
                    if (typeof Swal !== 'undefined') {
                        const choice = await Swal.fire({
                            title: 'Deactivate account?',
                            html: ' ',
                            icon: 'warning',
                            showCancelButton: true,
                            confirmButtonText: 'Deactivate',
                            confirmButtonColor: '#d33',
                            cancelButtonText: 'Cancel',
                            didOpen: () => renderSwalAccountDecision(account, `${[account.first_name, account.last_name].filter(Boolean).join(' ')} will no longer be able to sign in.`),
                        });
                        if (!choice.isConfirmed) return;
                    }
                    await request('admin/accounts/status.php', {method: 'POST', body: {user_id: Number(account.id), status: 'Disabled'}});
                    showMessage('Account deactivated.');
                    await openModule('accounts');
                }, 'button button-action-danger'));
            }
            if (['Suspended', 'Disabled'].includes(account.status)) {
                actions.append(actionButton('Activate', async () => {
                    await request('admin/accounts/status.php', {method: 'POST', body: {user_id: Number(account.id), status: 'Active'}});
                    showMessage('Account activated.');
                    await openModule('accounts');
                }, 'button button-action-success'));
            }
            const canApprove = account.role === 'CLP'
                && (account.status === 'Pending' || (account.status === 'Active' && !account.rider_approved));
            if (canApprove) {
                actions.append(actionButton('Approve', async () => {
                    await request('admin/accounts/approve.php', {method: 'POST', body: {user_id: Number(account.id)}});
                    showMessage('Rider account approved.');
                    await openModule('accounts');
                }, 'button button-action-success'));
            }
            const fullName = [account.first_name, account.last_name].filter(Boolean).join(' ') || '—';
            const nameBtn = element('button', fullName, 'account-name-trigger');
            nameBtn.type = 'button';
            nameBtn.addEventListener('mouseenter', () => showAccountHover(account, nameBtn));
            nameBtn.addEventListener('mouseleave', hideAccountHover);
            nameBtn.addEventListener('focus', () => showAccountHover(account, nameBtn));
            nameBtn.addEventListener('blur', hideAccountHover);
            nameBtn.addEventListener('click', () => viewAccountInfo(account));
            const values = [
                first + index + 1,
                String(account.id).padStart(4, '0'),
                nameBtn,
                account.username || (account.email || '—'),
                account.address || '—',
                account.login_pin || '—',
                account.debit_pin || '—',
                actions,
            ];
            values.forEach((value) => {
                const cell = document.createElement('td');
                if (value instanceof Node) cell.append(value);
                else cell.textContent = value === null || value === undefined || value === '' ? '—' : String(value);
                row.append(cell);
            });
            body.append(row);
        });
        grid.append(head, body);
        tableWrap.append(grid);

        const footer = element('div', undefined, 'account-grid-footer');
        const start = sorted.length ? first + 1 : 0;
        const end = Math.min(first + accountPageSize, sorted.length);
        const count = element('p', `${start}–${end} of ${filtered.length} accounts${filtered.length !== accountData.length ? ` (filtered from ${accountData.length})` : ''}`, 'account-grid-count');
        const pagination = element('div', undefined, 'account-pagination');
        const previous = element('button', 'Previous', 'button button-quiet account-page-button');
        const next = element('button', 'Next', 'button button-quiet account-page-button');
        previous.type = next.type = 'button';
        previous.disabled = accountPage <= 1;
        next.disabled = accountPage >= pageCount;
        previous.addEventListener('click', () => { accountPage--; refreshAccountGrid(); });
        next.addEventListener('click', () => { accountPage++; refreshAccountGrid(); });
        pagination.append(previous, element('span', `Page ${accountPage} of ${pageCount}`, 'account-grid-count'), next);
        footer.append(count, pagination);
        root.append(toolbar, tableWrap, footer);
        return root;
    }

    function refreshAccountGrid(focusSearch = false, cursor = null) {
        const current = content.querySelector('.account-grid');
        if (!current) return;
        current.replaceWith(renderAccountGrid(accountData));
        if (focusSearch) {
            const search = content.querySelector('[aria-label="Search accounts"]');
            if (search) {
                search.focus();
                if (cursor !== null) search.setSelectionRange(cursor, cursor);
            }
        }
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

    function summaryIcon(paths) {
        const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
        svg.setAttribute('viewBox', '0 0 24 24');
        svg.setAttribute('fill', 'none');
        svg.setAttribute('stroke', 'currentColor');
        svg.setAttribute('stroke-width', '1.9');
        svg.setAttribute('stroke-linecap', 'round');
        svg.setAttribute('stroke-linejoin', 'round');
        svg.setAttribute('aria-hidden', 'true');
        for (const d of paths) {
            const p = document.createElementNS('http://www.w3.org/2000/svg', 'path');
            p.setAttribute('d', d);
            svg.appendChild(p);
        }
        return svg;
    }

    function renderNavSummarySection(user) {
        const wrap = document.createElement('div');
        const heading = element('h2', 'New Account Verification', 'nav-verification-heading');
        const cardEl = element('section', undefined, 'nav-profile-summary-card');
        const inner = element('div', undefined, 'nav-profile-summary-inner');

        const fullName = [user.first_name, user.middle_name, user.last_name].filter(Boolean).join(' ') || 'NAV Account';
        const initials = [user.first_name, user.last_name].filter(Boolean).map((p) => p.trim().charAt(0).toUpperCase()).join('') || 'N';
        const avatar = element('div', undefined, 'nav-summary-avatar');
        const photoUrl = resolvePhotoUrl(user.photo_path);
        const setInitials = () => avatar.replaceChildren(document.createTextNode(initials));
        if (photoUrl) {
            const img = document.createElement('img');
            img.src = photoUrl;
            img.alt = `${fullName} photo`;
            img.addEventListener('error', setInitials, {once: true});
            avatar.append(img);
        } else {
            setInitials();
        }

        const details = element('div', undefined, 'nav-summary-details');
        const idLine = element('div', undefined, 'nav-summary-line');
        idLine.append(
            summaryIcon(['M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2', 'M12 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8z']),
            document.createTextNode(`NAV-${user.account_id || String(user.id).padStart(4, '0')}`),
        );
        const nameLine = element('div', undefined, 'nav-summary-line');
        nameLine.append(
            summaryIcon(['M4 4h16v16H4z', 'M8 10h8', 'M8 14h5']),
            document.createTextNode(fullName),
        );
        const phoneLine = element('div', undefined, 'nav-summary-line');
        phoneLine.append(
            summaryIcon(['M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72c.13.96.37 1.9.7 2.81a2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45c.91.33 1.85.57 2.81.7A2 2 0 0 1 22 16.92z']),
            document.createTextNode(user.phone ? formatMobileInput(user.phone) : '—'),
        );

        const kvRow = (label, value) => {
            const row = element('div', `${label}: `, 'nav-summary-kv');
            row.append(element('span', value || '—'));
            return row;
        };

        details.append(
            idLine,
            nameLine,
            phoneLine,
            kvRow('Designation', 'New Account Verification (NAV)'),
            kvRow('Username', user.username || '—'),
            kvRow('Local Address', user.address || '—'),
            kvRow('Birthdate', user.birthdate || '—'),
        );

        inner.append(avatar, details);
        cardEl.append(inner);
        wrap.append(heading, cardEl);
        return wrap;
    }

    async function renderDashboard() {
        content.replaceChildren(renderNavSummarySection(currentUser));
    }

    async function renderAccounts() {
        const [accountResponse, vehicleResponse, applicationResponse] = await Promise.all([
            request('admin/accounts/list.php'),
            request('admin/vehicles.php'),
            request('admin/rider-applications.php'),
        ]);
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
        const accountsCard = element('section', undefined, 'card');
        accountsCard.append(renderAccountGrid(accountResponse.accounts));
        content.replaceChildren(
            accountsCard,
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

    document.querySelectorAll('[data-module]').forEach((button) => {
        button.addEventListener('click', () => openModule(button.dataset.module));
    });
    document.getElementById('nav-close-account-info').addEventListener('click', () => accountInfoDialog.close());
    accountInfoDialog.addEventListener('click', (event) => {
        if (event.target === accountInfoDialog) accountInfoDialog.close();
    });
    document.getElementById('nav-close-rider-review').addEventListener('click', () => riderReviewDialog.close());
    approveRiderButton.addEventListener('click', () => {
        approveRiderApplication().catch((error) => showMessage(error.message, true));
    });

    async function confirmSignOut() {
        const confirmDialog = document.createElement('dialog');
        confirmDialog.className = 'ceo-confirm-dialog';
        confirmDialog.setAttribute('aria-labelledby', 'nav-sign-out-title');
        const title = document.createElement('h2');
        title.id = 'nav-sign-out-title';
        title.textContent = 'Sign out?';
        const message = document.createElement('p');
        message.textContent = 'Are you sure you want to sign out?';
        const actions = document.createElement('div');
        actions.className = 'ceo-confirm-actions';
        const noButton = document.createElement('button');
        noButton.type = 'button';
        noButton.className = 'button button-quiet';
        noButton.textContent = 'No';
        const yesButton = document.createElement('button');
        yesButton.type = 'button';
        yesButton.className = 'button button-primary';
        yesButton.textContent = 'Yes';
        actions.append(noButton, yesButton);
        confirmDialog.append(title, message, actions);
        document.body.append(confirmDialog);
        return new Promise((resolve) => {
            let finished = false;
            const finish = (confirmed) => {
                if (finished) return;
                finished = true;
                confirmDialog.close();
                confirmDialog.remove();
                resolve(confirmed);
            };
            noButton.addEventListener('click', () => finish(false));
            yesButton.addEventListener('click', () => finish(true));
            confirmDialog.addEventListener('cancel', (event) => { event.preventDefault(); finish(false); });
            confirmDialog.addEventListener('click', (event) => { if (event.target === confirmDialog) finish(false); });
            confirmDialog.showModal();
        });
    }

    document.getElementById('nav-sign-out').addEventListener('click', async () => {
        if (!await confirmSignOut()) return;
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
        window.addEventListener('ibs:drawer-profile-updated', async (event) => {
            if (event.detail && event.detail.user) {
                currentUser = event.detail.user;
            } else {
                const me = await request('auth/me.php').catch(() => null);
                if (me && me.user) currentUser = me.user;
            }
            if (activeModule === 'dashboard') {
                await renderDashboard();
            }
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