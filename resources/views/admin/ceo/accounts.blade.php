<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $pageTitle }}</title>
    <link rel="stylesheet" href="{{ $assetPrefix }}fonts/nunito.css">
    <link rel="stylesheet" href="{{ $assetPrefix }}ceo-profile.css">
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
code, pre, kbd, samp, dialog, .swal2-popup { font-family: inherit; }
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
.account-area .button:hover, .ceo-nav-layout-switch button:hover, .ceo-nav-layout-switch button:focus-visible { border-color: var(--hover); background: var(--hover); color: #fff; }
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
  box-shadow: 0 8px 26px rgb(15 23 42 / 4%);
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
.role-button:focus-visible, .dialog-close:focus-visible { outline: 3px solid #1d4ed8; outline-offset: 3px; }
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
  box-shadow: 0 24px 80px rgb(15 23 42 / 25%);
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
input:focus, select:focus, textarea:focus { outline: 3px solid rgb(29 78 216 / 16%); border-color: var(--primary); }
textarea { min-height: 80px; resize: vertical; }
.button { min-height: 40px; padding: 9px 14px; border: 1px solid transparent; border-radius: 9px; font-weight: 700; }
.button-primary { background: var(--primary); color: white; }
.button-primary:hover { background: var(--hover); }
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
.navigation button:hover { border-color: var(--hover); background: var(--hover); color: #fff; }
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
  box-shadow: 0 8px 22px rgb(29 78 216 / 22%);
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
  box-shadow: 0 5px 16px rgb(15 23 42 / 22%);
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
  outline: 3px solid rgb(29 78 216 / 22%);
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
  box-shadow: 0 24px 80px rgb(15 23 42 / 25%);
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
.earnings-ledger .earnings-ledger-total, .earnings-ledger .earnings-value { color: #1d4ed8; font-weight: 800; }
.earnings-ledger .earnings-zero { background: transparent; color: var(--ink); font-weight: 500; }
.earnings-ledger thead tr:first-child th { background: #fff; }
.earnings-ledger .earnings-today td { background: #dbeafe; font-weight: 800; }
.commission-highlight { display: inline-block; padding: 3px 8px; border-radius: 6px; background: #dbeafe; color: #1d4ed8; font-weight: 800; }
/* Three actions share one column, so the row buttons are smaller than the page
   buttons they are built from. */
.row-actions { display: flex; flex-wrap: wrap; gap: 6px; }
.row-actions .button { min-height: 32px; padding: 5px 10px; font-size: 12px; }
/* Closed dialogs render nothing, so this host costs the layout nothing either. */
.ledger-dialogs { display: contents; }
.status.Pending, .status.Pending-Approval { background: #fff4d8; color: #745300; }
.status.Completed, .status.Active, .status.Approved { background: #dbeafe; color: #1e40af; }
.ibs-swal-popup { border: 1px solid var(--line); border-radius: 18px; font-family: "Nunito", "Segoe UI", Arial, sans-serif; }
.ibs-swal-title { color: var(--ink); }
.ibs-swal-message { color: var(--muted); }
.ibs-swal-message:focus { outline: 2px solid rgb(29 78 216 / 28%); outline-offset: 4px; }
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

.ceo-eye-toggle svg {
  animation: none;
}

@media (prefers-reduced-motion: reduce) {
  .ceo-eye-toggle svg { animation: none; }
}

</style>
    <link rel="stylesheet" href="{{ $assetPrefix }}vendor/sweetalert2.min.css">
    <style>
        .navigation-link{display:block;padding:7px 9px 7px 16px;border:1px solid var(--line);border-radius:8px;background:#fff;color:var(--muted);font-size:13px;font-weight:700;text-align:left;text-decoration:none}
        .navigation .navigation-link:hover,.navigation .navigation-link:focus-visible{border-color:var(--hover);background:var(--hover);color:#fff}
        .navigation-link.active{border-color:var(--hover);background:var(--hover);color:#fff}
        .row-actions{display:flex;flex-wrap:wrap;gap:6px}.ceo-status-form{display:flex;gap:6px;align-items:center}
        .ceo-toast{position:fixed;z-index:50;right:18px;bottom:84px;max-width:min(460px,calc(100vw - 36px));padding:14px 18px;border-radius:10px;background:var(--primary-dark);color:#fff}
        .ceo-toast.error{background:var(--danger)}
        .topbar{position:sticky;top:0;z-index:60;background:var(--canvas)}
        .navigation{position:sticky;top:82px;align-self:start;max-height:calc(100vh - 100px);overflow-y:auto;z-index:50}
        .ceo-eye-toggle{position:fixed;left:20px;bottom:20px;z-index:80;display:grid;width:52px;height:52px;place-items:center;border:0;border-radius:50%;background:var(--primary);color:#fff;box-shadow:0 8px 24px rgb(15 23 42 / 28%);text-decoration:none}
        .ceo-eye-toggle:hover,.ceo-eye-toggle:focus-visible{background:var(--hover);color:#fff;transform:translateY(-2px)}
        .ceo-eye-toggle svg{width:25px;height:25px}
        .ceo-rider-fields{display:contents}.ceo-rider-fields[hidden]{display:none}
        .account-grid{display:grid;gap:8px}.account-grid-toolbar,.account-grid-footer{display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap}
        .account-grid-toolbar label{display:flex;align-items:center;gap:8px}.account-grid-toolbar select{width:auto;min-width:76px;padding:5px 8px}
        .account-grid-search{display:flex;align-items:center;gap:8px}.account-grid-search input{width:min(280px,62vw);padding:6px 10px}
        .ceo-create-fab{position:fixed;right:20px;bottom:20px;z-index:80;display:grid;width:52px;height:52px;place-items:center;padding:0;border:0;border-radius:50%;background:var(--primary);color:#fff;cursor:pointer;box-shadow:0 8px 24px rgb(15 23 42 / 28%)}
        .ceo-create-fab:hover,.ceo-create-fab:focus-visible{background:var(--hover);transform:translateY(-2px)}
        .ceo-create-fab:focus-visible{outline:3px solid rgb(29 78 216 / 28%);outline-offset:3px}
        .ceo-create-fab svg{width:26px;height:26px}
        #ceo-content>.card{padding:10px 12px}
        #ceo-content>.card>h3{margin:0 0 8px}
        .account-grid .table-wrap{margin:0}
        .account-table{width:100%;min-width:900px;table-layout:fixed;border-collapse:collapse;border-spacing:0;font-size:11px;line-height:1.25;font-variant-numeric:tabular-nums}
        .account-table th{padding:4px 5px;background:#edf3f1;font-size:9px;line-height:1.2;white-space:normal;overflow-wrap:anywhere}
        .account-table td{padding:3px 5px;overflow-wrap:anywhere;vertical-align:middle}
        .account-table th:nth-child(1){width:4%}.account-table th:nth-child(2){width:10%}.account-table th:nth-child(3){width:18%}
        .account-table th:nth-child(4){width:24%}.account-table th:nth-child(5){width:12%}.account-table th:nth-child(6){width:12%}
        .account-table th:nth-child(7){width:20%}
        .account-table tbody tr:nth-child(even){background:#f7faf9}.account-table tbody tr:hover{background:#edf5f2}
        .account-table .row-actions{gap:3px}.account-table .row-actions .button{min-height:24px;padding:2px 6px;font-size:10px;line-height:1.2}
        .account-table .ceo-status-form{flex-wrap:wrap;gap:3px}
        .account-table .ceo-status-form select{width:78px;min-width:0;padding:3px 4px;font-size:10px}
        .account-sort{padding:0;border:0;background:transparent;color:inherit;font-size:inherit;font-weight:800;letter-spacing:inherit;text-transform:inherit}
        .account-sort:focus-visible,.account-page-button:focus-visible{outline:3px solid rgb(29 78 216 / 28%);outline-offset:3px}
        .account-grid-count{margin:0;color:var(--muted);font-size:13px}.account-pagination{display:flex;align-items:center;gap:6px}.account-pagination .button{min-height:30px;padding:4px 10px}
        #ceo-account-info-dialog{width:min(620px,calc(100vw - 32px));max-height:88vh}.account-info-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px}.account-info-grid label{display:grid;gap:6px}.account-info-grid label.full{grid-column:1/-1}.account-info-grid input{width:100%;padding:9px 10px}.account-info-view{display:grid;grid-template-columns:160px minmax(0,1fr);gap:10px 14px}.account-info-view dt{font-weight:800}.account-info-view dd{margin:0;overflow-wrap:anywhere}@media(max-width:520px){.account-info-grid{grid-template-columns:1fr}.account-info-view{grid-template-columns:120px minmax(0,1fr)}}
        .account-pagination .button:disabled{cursor:not-allowed;opacity:.5}
        @media(max-width:760px){.account-grid-toolbar{align-items:stretch}.account-grid-search{width:100%}.account-grid-search input{width:100%}.account-grid-toolbar label{justify-content:space-between}}
        @media(max-width:760px){#workspace{grid-template-columns:1fr;grid-template-areas:"header" "nav" "main"}.topbar{top:0}.navigation{position:sticky;top:70px;flex-direction:row;max-height:none;overflow-x:auto;overflow-y:hidden;border-right:0;border-bottom:1px solid var(--line);padding:0 0 12px;background:var(--canvas)}.navigation-link{flex:0 0 auto}}
    </style>
<style>.navigation-link::first-letter { font-size: 16px; font-weight: 800; } .welcome-row h1 { font-size: 28px; text-transform: uppercase; } .welcome-row h1::first-letter { font-size: 1.15em; }</style><style>.ceo-eye-toggle .eye-open,.ceo-eye-toggle .eye-pupil{opacity:0;transform:scaleY(.1);transform-box:fill-box;transform-origin:center;transition:opacity .18s ease,transform .18s ease}.ceo-eye-toggle .eye-closed{opacity:1;transition:opacity .18s ease}.ceo-eye-toggle:hover .eye-open,.ceo-eye-toggle:hover .eye-pupil,.ceo-eye-toggle:focus-visible .eye-open,.ceo-eye-toggle:focus-visible .eye-pupil,.ceo-eye-toggle:active .eye-open,.ceo-eye-toggle:active .eye-pupil{opacity:1;transform:scaleY(1)}.ceo-eye-toggle:hover .eye-closed,.ceo-eye-toggle:focus-visible .eye-closed,.ceo-eye-toggle:active .eye-closed{opacity:0}</style><style>.ceo-nav-layout-switch{display:inline-flex;align-items:center;gap:4px}.ceo-nav-layout-switch button{display:grid;place-items:center;min-width:30px;height:30px;padding:0 6px;border:1px solid var(--line);border-radius:8px;background:var(--surface);color:var(--muted);font-size:13px;font-weight:800;line-height:1;cursor:pointer}.ceo-nav-layout-switch button[aria-pressed="true"]{border-color:var(--primary);background:var(--soft);color:var(--primary)}.ceo-nav-layout-switch button:focus-visible{outline:3px solid rgb(29 78 216 / 28%);outline-offset:2px}.topbar.has-ceo-header-navigation{flex-wrap:wrap;gap:8px 12px;padding-bottom:0}.topbar .navigation.ceo-header-navigation{order:3;flex:1 0 100%;display:flex;flex-direction:row;align-items:center;gap:6px;position:static;top:auto;max-width:none;max-height:none;overflow-x:auto;overflow-y:hidden;padding:0 0 10px;border-right:0;border-bottom:1px solid var(--line);background:transparent}.topbar .ceo-header-navigation .navigation-link{flex:0 0 auto}@media(max-width:760px){.topbar.has-ceo-header-navigation{gap:8px 6px}.topbar .navigation.ceo-header-navigation{width:100%;flex-basis:100%}.ceo-nav-layout-switch{gap:2px}.ceo-nav-layout-switch button{min-width:26px;height:28px;padding:0 5px}}</style><style>@media(max-width:760px){.topbar{flex-wrap:wrap;gap:8px 0;padding:8px 0}.topbar .brand{flex:0 0 100%}.topbar .account-area{width:100%;justify-content:flex-end;gap:6px;flex-wrap:wrap}}</style><style>.topbar.has-ceo-header-navigation{flex-wrap:nowrap;align-items:center;gap:12px;min-height:76px;padding:0;background:#0b1f4d;border-bottom-color:#0b1f4d}.topbar.has-ceo-header-navigation .brand{flex:0 0 auto;gap:8px;color:#fff;letter-spacing:0}.topbar.has-ceo-header-navigation .brand small{color:#cbd5e1}.topbar.has-ceo-header-navigation .brand-mark{width:32px;height:32px;border-radius:6px;background:#2563eb;color:#fff}.topbar .navigation.ceo-header-navigation{order:1;align-self:center;align-items:center;flex:1 1 auto;width:auto;min-width:0;justify-content:flex-start;gap:4px;overflow-x:auto;padding:0;border:0;background:transparent}.topbar.has-ceo-header-navigation .account-area{order:2;flex:0 0 auto;margin-left:auto;gap:8px;color:#dbeafe;font-size:12px;white-space:nowrap}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link{padding:5px 7px;border:0;border-radius:4px;background:transparent;color:#e2e8f0;font-size:11px;font-weight:700;white-space:nowrap}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:hover,.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:focus-visible{background:rgb(255 255 255 / 12%);color:#fff}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link.active{border-radius:0;background:transparent;color:#fff;box-shadow:inset 0 -2px #60a5fa}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{gap:3px}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{min-width:28px;height:28px;border-color:rgb(255 255 255 / 25%);background:transparent;color:#f8fafc}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border-color:#2563eb;background:#2563eb;color:#fff}.topbar.has-ceo-header-navigation .button-quiet{min-height:32px;padding:5px 10px;border-color:rgb(255 255 255 / 28%);background:transparent;color:#fff}.topbar.has-ceo-header-navigation .button-quiet:hover{border-color:#2563eb;background:#2563eb;color:#fff}@media(max-width:760px){.topbar.has-ceo-header-navigation{flex-wrap:wrap;gap:8px 0;min-height:0;padding:8px 0 0}.topbar.has-ceo-header-navigation .brand{order:0;flex:0 0 100%;padding:0 12px}.topbar.has-ceo-header-navigation .account-area{order:2;width:100%;flex:0 0 100%;justify-content:flex-end;flex-wrap:wrap;padding:0 12px}.topbar .navigation.ceo-header-navigation{order:3;width:100%;flex:0 0 100%;padding:0 12px 8px;border-bottom:1px solid rgb(255 255 255 / 18%)}}</style><style>.topbar.has-ceo-header-navigation .account-area{gap:10px}.topbar.has-ceo-header-navigation .account-area #ceo-user{color:#dbeafe;font-size:12px;line-height:1}.topbar.has-ceo-header-navigation .account-area .badge{padding:6px 10px;background:#dbeafe;color:#1e40af;line-height:1}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{gap:2px;padding:3px;border:1px solid rgb(255 255 255 / 20%);border-radius:9px;background:rgb(255 255 255 / 8%)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{width:30px;min-width:30px;height:28px;padding:0;border:0;border-radius:6px;background:transparent;color:#dbeafe;transition:background .15s ease,color .15s ease}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:hover{background:rgb(255 255 255 / 12%);color:#fff}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border:1px solid rgb(255 255 255 / 58%);background:transparent;color:#fff;box-shadow:none}.topbar.has-ceo-header-navigation .button-quiet{min-height:34px;padding:6px 12px;border-radius:8px;font-size:12px;font-weight:700;white-space:nowrap}.topbar.has-ceo-header-navigation .button-quiet:focus-visible,.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:focus-visible{outline:2px solid #93c5fd;outline-offset:2px}@media(max-width:760px){.topbar.has-ceo-header-navigation .account-area{gap:7px}}</style><style>.topbar.has-ceo-header-navigation{background:#fff;border-bottom-color:var(--line);color:var(--ink)}.topbar.has-ceo-header-navigation .brand{color:var(--ink)}.topbar.has-ceo-header-navigation .brand small{color:var(--muted)}.topbar.has-ceo-header-navigation .account-area,.topbar.has-ceo-header-navigation .account-area #ceo-user{color:var(--muted)}.topbar.has-ceo-header-navigation .account-area .badge{background:var(--soft);color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link{background:transparent;color:var(--ink)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:hover,.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:focus-visible{background:var(--canvas);color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link.active{border-radius:0;background:transparent;color:var(--primary);box-shadow:inset 0 -2px var(--primary)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{border-color:var(--line);background:var(--canvas)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{border-color:transparent;background:transparent;color:var(--muted)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:hover{background:#e8efff;color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border:1px solid var(--primary);background:transparent;color:var(--primary);box-shadow:none}.topbar.has-ceo-header-navigation .button-quiet{border-color:var(--line);background:#fff;color:var(--ink)}.topbar.has-ceo-header-navigation .button-quiet:hover{border-color:var(--primary);background:var(--soft);color:var(--primary)}.topbar .navigation.ceo-header-navigation{border-bottom-color:var(--line)}@media(max-width:760px){.topbar .navigation.ceo-header-navigation{border-bottom-color:var(--line)}}</style><style>.topbar.has-ceo-header-navigation{gap:20px}.topbar.has-ceo-header-navigation .brand{gap:12px}.topbar .navigation.ceo-header-navigation{gap:12px}.topbar.has-ceo-header-navigation .account-area{gap:12px}@media(max-width:760px){.topbar.has-ceo-header-navigation{gap:8px 0}.topbar .navigation.ceo-header-navigation{gap:8px}.topbar.has-ceo-header-navigation .account-area{gap:7px}}</style><style>body.ceo-nav-in-header #workspace{grid-template-columns:178px minmax(0,1fr);grid-template-areas:"header header" "nav main";column-gap:22px}.ceo-nav-placeholder{grid-area:nav;min-width:0}@media(max-width:760px){body.ceo-nav-in-header #workspace{grid-template-columns:1fr;grid-template-areas:"header" "main";column-gap:0}.ceo-nav-placeholder{display:none}}</style><style>.ceo-confirm-dialog{width:min(380px,calc(100vw - 32px));max-width:none;padding:22px;border:1px solid var(--line);border-radius:12px;background:var(--surface);color:var(--ink);box-shadow:0 24px 80px rgb(15 23 42 / 25%)}.ceo-confirm-dialog::backdrop{background:rgb(15 23 42 / 48%)}.ceo-confirm-dialog h2{margin:0 0 8px;font-size:18px}.ceo-confirm-dialog p{margin:0 0 18px;color:var(--muted);font-size:14px}.ceo-confirm-actions{display:flex;justify-content:flex-end;gap:8px}.ceo-confirm-actions .button{min-width:72px}</style><style>.topbar.has-ceo-header-navigation .brand,.topbar.has-ceo-header-navigation .brand>span,.topbar.has-ceo-header-navigation .account-area,.topbar.has-ceo-header-navigation .account-area>*,.topbar.has-ceo-header-navigation #ceo-user,.topbar.has-ceo-header-navigation .badge,.topbar.has-ceo-header-navigation .ceo-nav-layout-switch,.topbar.has-ceo-header-navigation #ceo-sign-out{flex-shrink:0}.topbar.has-ceo-header-navigation .brand,.topbar.has-ceo-header-navigation #ceo-user,.topbar.has-ceo-header-navigation #ceo-sign-out{white-space:nowrap}.topbar.has-ceo-header-navigation #ceo-sign-out{min-width:78px}.topbar .navigation.ceo-header-navigation{flex:1 1 0%;min-width:0;overflow-x:auto}</style><style>.topbar.has-ceo-header-navigation .brand{flex:0 0 auto;min-width:max-content;gap:12px;letter-spacing:.04em}.topbar.has-ceo-header-navigation .brand-mark{flex:0 0 40px;width:40px;height:40px;border-radius:12px}.topbar.has-ceo-header-navigation .brand>span:not(.brand-mark){flex:0 0 auto;white-space:nowrap}.topbar.has-ceo-header-navigation .account-area{flex:0 0 auto;gap:14px;font-size:14px}.topbar.has-ceo-header-navigation #ceo-user{font-size:14px}.topbar.has-ceo-header-navigation .badge{padding:8px 13px;font-size:12px}.topbar.has-ceo-header-navigation #ceo-sign-out{flex:0 0 auto;min-width:0;min-height:40px;padding:9px 14px;border-radius:9px;font-size:14px;line-height:normal}@media(max-width:760px){.topbar.has-ceo-header-navigation .brand{flex:0 0 100%;min-width:0}.topbar.has-ceo-header-navigation .account-area{flex:0 0 100%;width:100%;min-width:0;gap:7px}}</style><style>@media(min-width:761px){.topbar.has-ceo-header-navigation{display:grid;grid-template-columns:max-content minmax(0,1fr) max-content;grid-template-areas:"brand navigation account";align-items:center;gap:0 20px}.topbar.has-ceo-header-navigation .brand{grid-area:brand}.topbar .navigation.ceo-header-navigation{grid-area:navigation;order:0;justify-self:stretch;flex:none;width:100%;min-width:0}.topbar.has-ceo-header-navigation .account-area{grid-area:account;order:0;justify-self:end;flex:0 0 max-content;width:max-content;margin-left:0}}</style></head>
<body>
<div class="shell">
<header class="topbar">
    <a class="brand" href="{{ $assetPrefix }}index"><span class="brand-mark">IBS</span><span>IBS-RIDES<small>Administration portal</small></span></a>
    <div class="account-area"><span id="ceo-user">Loading account…</span><span class="badge">CEO</span><div class="ceo-nav-layout-switch" role="group" aria-label="Navigation layout"><button type="button" data-nav-layout="sidebar" aria-label="Show navigation in sidebar" title="Sidebar navigation" aria-pressed="true">II</button><button type="button" data-nav-layout="header" aria-label="Show navigation in header" title="Header navigation" aria-pressed="false">=</button></div><button class="button button-quiet" id="ceo-sign-out" type="button">Sign out</button></div>
</header>
<main id="workspace">
    <section class="welcome-row"><div><p class="eyebrow">CEO portal</p><h1>Accounts</h1></div></section>
    <nav class="navigation" aria-label="CEO pages">
        <a class="navigation-link" href="../CEO/dashboard">Dashboard</a><a class="navigation-link active" href="../CEO/accounts">Accounts</a>
        <a class="navigation-link" href="../CEO/reports">Reports</a>
        <a class="navigation-link" href="../CEO/top-up">Top-up</a><a class="navigation-link" href="../CEO/transactions">Transactions</a>
    </nav>
    <section id="ceo-content" class="module-content" aria-live="polite"><p class="empty">Checking your CEO session…</p></section>
</main>
</div>
<a class="ceo-eye-toggle" href="../CEO/setter" aria-label="Open Setter" title="Open Setter"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path class="eye-open" d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7-10-7-10-7Z"/><circle class="eye-pupil" cx="12" cy="12" r="3"/><path class="eye-closed" d="M3 12c2.2 2.5 5.2 3.8 9 3.8s6.8-1.3 9-3.8"/></svg></a>
<button class="ceo-create-fab" id="ceo-open-account" type="button" aria-label="Create account" title="Create account"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg></button>
<dialog class="account-create-dialog" id="ceo-account-dialog" aria-labelledby="ceo-account-title">
    <div class="account-create-header"><h2 id="ceo-account-title">Create account</h2><button class="button button-quiet" id="ceo-close-account" type="button">Close</button></div>
    <form id="ceo-account-form" class="ceo-dialog-form">
        <p class="muted account-guidance">CEO administrators can create AXMA, AEX, NAV, BCS, BNK, Rider, and Commuter accounts.</p>
        <div class="form-grid">
            <label>Account type<select name="role" required><option value="AXMA">AXMA</option><option value="AEX">AEX</option><option value="NAV">NAV</option><option value="BCS">BCS Admin</option><option value="BNK">BNK Admin</option><option value="CLP">Rider</option><option value="CLB">Commuter</option></select></label>
            <label id="ceo-unit-field" hidden>Organizational unit (optional)<select name="organizational_unit_id" disabled><option value="">No unit assigned</option></select></label>
            <label>Email<input name="email" type="email" maxlength="190" required></label><label>First name<input name="first_name" maxlength="80" required></label>
            <label>Last name<input name="last_name" maxlength="80" required></label><label>Phone (optional)<input name="phone" type="tel" maxlength="32"></label>
            <label>Initial password (6–200 characters)<input name="password" type="password" minlength="6" maxlength="200" required></label>
            <label>Confirm password<input name="password_confirm" type="password" minlength="6" maxlength="200" required></label>
        </div>
        <div class="form-grid ceo-rider-fields" id="ceo-rider-fields" hidden>
            <label>Profile photo (JPEG, PNG, or WebP; max 2 MB)<input name="photo" type="file" accept="image/jpeg,image/png,image/webp" disabled></label>
            <label>Middle name<input name="middle_name" maxlength="80" disabled></label><label>Birthdate<input name="birthdate" type="date" disabled></label>
            <label>Address<input name="address" maxlength="255" disabled></label><label>Mobile number (11 digits)<input name="rider_phone" type="tel" inputmode="numeric" pattern="[0-9]{11}" maxlength="11" disabled></label>
            <label>Service area<select name="service_area_id" disabled><option value="">No service area selected</option></select></label>
            <label>Vehicle type<select name="vehicle_type" disabled required><option value="">Choose a vehicle type</option></select></label>
            <label>Vehicle brand<input name="vehicle_make" maxlength="80" disabled></label><label>Vehicle model<input name="vehicle_model" maxlength="80" disabled></label>
            <label>Year model<input name="year_model" type="number" min="1900" max="2100" disabled></label><label>Plate number<input name="plate_number" maxlength="32" disabled></label>
            <label>Registration valid until<input name="registration_valid_until" type="date" disabled></label><label>Driver license number<input name="drivers_license_number" maxlength="80" disabled></label>
            <label>Vehicle serial number<input name="serial_number" maxlength="80" disabled></label>
        </div>
        <div class="form-actions"><button class="button button-primary" type="submit">Create account</button></div>
    </form>
</dialog>
<dialog class="account-create-dialog" id="ceo-account-info-dialog" aria-labelledby="ceo-account-info-title">
    <div class="account-create-header"><h2 id="ceo-account-info-title">Account information</h2><button class="button button-quiet" id="ceo-close-account-info" type="button">Close</button></div>
    <div id="ceo-account-info-content"></div>
</dialog>
<div class="ceo-toast" id="ceo-toast" role="status" hidden></div>
<script src="{{ $assetPrefix }}vendor/sweetalert2.all.min.js"></script>
<script nonce="{{ request()->attributes->get('cspNonce') }}">
(() => {
 'use strict';
 const tokenKey='ibs-token', token=sessionStorage.getItem(tokenKey);
 const adminRoot=new URL('../',window.location.href), apiRoot=new URL('../api/',adminRoot);
 const content=document.getElementById('ceo-content'), toast=document.getElementById('ceo-toast');
 const dialog=document.getElementById('ceo-account-dialog'), form=document.getElementById('ceo-account-form');
 const riderFields=document.getElementById('ceo-rider-fields');
 const accountInfoDialog=document.getElementById('ceo-account-info-dialog'),accountInfoContent=document.getElementById('ceo-account-info-content');
 let toastTimer,accountData=[],accountPage=1,accountPageSize=25,accountSearch='',accountSort={key:'created_at',direction:'asc',chosen:false};
 function showMessage(message,isError=false){toast.textContent=message;toast.classList.toggle('error',isError);toast.hidden=false;clearTimeout(toastTimer);toastTimer=setTimeout(()=>{toast.hidden=true},6000)}
 async function request(path,options={}){const headers=new Headers(options.headers||{});headers.set('Accept','application/json');if(token)headers.set('Authorization',`Bearer ${token}`);if(options.body&&!(options.body instanceof FormData)){headers.set('Content-Type','application/json');options.body=JSON.stringify(options.body)}const response=await fetch(new URL(path,apiRoot),{...options,headers});let result;try{result=await response.json()}catch{throw new Error(`Unreadable server response (${response.status}).`)}if(!response.ok)throw new Error(result.message||result.error||`Request failed (${response.status}).`);return result}
 function element(tag,text,className){const node=document.createElement(tag);if(text!==undefined&&text!==null)node.textContent=String(text);if(className)node.className=className;return node}
 function table(headers,rows){const wrap=element('div',undefined,'table-wrap'), t=document.createElement('table'), thead=document.createElement('thead'), tr=document.createElement('tr');headers.forEach(h=>tr.append(element('th',h)));thead.append(tr);const tbody=document.createElement('tbody');if(!rows.length){const r=document.createElement('tr'),c=element('td','No records found.');c.colSpan=headers.length;r.append(c);tbody.append(r)}else rows.forEach(values=>{const r=document.createElement('tr');values.forEach(v=>{const c=document.createElement('td');if(v instanceof Node)c.append(v); else c.textContent=v===null||v===undefined||v===''?'—':String(v);r.append(c)});tbody.append(r)});t.append(thead,tbody);wrap.append(t);return wrap}
 function card(title,body){const s=element('section',undefined,'card');s.append(element('h3',title));if(body)s.append(body);return s}
 function actionButton(label,callback,className='button button-soft'){const b=element('button',label,className);b.type='button';b.addEventListener('click',async()=>{b.disabled=true;try{await callback()}catch(e){showMessage(e.message,true)}finally{b.disabled=false}});return b}
 function viewAccountInfo(account){
  const fields=[['Account ID',String(account.id).padStart(4,'0')],['Account name',[account.first_name,account.middle_name,account.last_name].filter(Boolean).join(' ')||'—'],['Email',account.email||'—'],['Phone',account.phone||'—'],['Birthdate',account.birthdate||'—'],['Address',account.address||'—'],['Role',account.role||'—'],['Status',account.status||'—'],['Organizational unit',account.organizational_unit_id?`Unit ${account.organizational_unit_id}`:'—'],['Login PIN',account.login_pin||'—'],['Debit PIN',account.debit_pin||'—']];
  const view=element('dl',undefined,'account-info-view');fields.forEach(([label,value])=>{view.append(element('dt',label),element('dd',value))});accountInfoContent.replaceChildren(view);accountInfoDialog.showModal();
 }
 function editAccount(account){
  accountInfoDialog.queryContent=account;
  const formElement=document.createElement('form'),grid=element('div',undefined,'account-info-grid');
  const field=(label,name,value,type='text')=>{const wrapper=element('label',label);const input=document.createElement('input');input.name=name;input.type=type;input.value=value||'';input.required=name==='first_name'||name==='last_name'||name==='email';wrapper.append(input);return wrapper};
  grid.append(field('Email','email',account.email,'email'),field('Phone','phone',account.phone,'tel'),field('First name','first_name',account.first_name),field('Middle name','middle_name',account.middle_name),field('Last name','last_name',account.last_name),field('Birthdate','birthdate',account.birthdate,'date'));const address=field('Address','address',account.address);address.classList.add('full');grid.append(address);
  const actions=element('div',undefined,'form-actions');const save=element('button','Save changes','button button-primary');save.type='submit';actions.append(save);formElement.append(grid,actions);
  formElement.addEventListener('submit',async event=>{event.preventDefault();const data=new FormData(formElement);save.disabled=true;try{await request('admin/accounts/update.php',{method:'POST',body:{user_id:Number(account.id),email:String(data.get('email')||''),phone:String(data.get('phone')||''),first_name:String(data.get('first_name')||''),middle_name:String(data.get('middle_name')||''),last_name:String(data.get('last_name')||''),birthdate:String(data.get('birthdate')||''),address:String(data.get('address')||'')}});accountInfoDialog.close();showMessage('Account information updated.');await load()}catch(error){showMessage(error.message,true)}finally{save.disabled=false}});
  accountInfoContent.replaceChildren(formElement);accountInfoDialog.showModal();
 }
 function accountValue(account,key){switch(key){case'id':return Number(account.id);case'name':return`${account.first_name||''} ${account.last_name||''}`.trim();case'email':return account.email||'';case'login_pin':return account.login_pin||'';case'debit_pin':return account.debit_pin||'';default:return account.created_at||''}}

 /* ---------- Fuzzy search ---------- */
 // Lowercase and strip diacritics so "José" matches "jose".
 function fuzzyNormalize(value){return String(value??'').normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLocaleLowerCase()}
 // Damerau-Levenshtein distance (handles typos, missing/extra letters, swapped letters) with an early-exit limit.
 function editDistance(a,b,limit){
  if(Math.abs(a.length-b.length)>limit)return limit+1;
  let prevPrev=null,prev=Array.from({length:b.length+1},(_,i)=>i);
  for(let i=1;i<=a.length;i++){
   const current=[i];let rowMin=i;
   for(let j=1;j<=b.length;j++){
    const cost=a[i-1]===b[j-1]?0:1;
    let value=Math.min(prev[j]+1,current[j-1]+1,prev[j-1]+cost);
    if(prevPrev&&i>1&&j>1&&a[i-1]===b[j-2]&&a[i-2]===b[j-1])value=Math.min(value,prevPrev[j-2]+1);
    current[j]=value;if(value<rowMin)rowMin=value;
   }
   if(rowMin>limit)return limit+1;
   prevPrev=prev;prev=current;
  }
  return prev[b.length];
 }
 // True when every character of needle appears in order inside haystack ("jsmth" -> "john smith").
 function isSubsequence(needle,haystack){let i=0;for(const ch of haystack){if(ch===needle[i]&&++i===needle.length)return true}return needle.length===0}
 // Score one search token against the account text. 0 = no match.
 function fuzzyTokenScore(token,haystack,words){
  if(haystack.includes(token))return words.some(word=>word.startsWith(token))?120:100;
  // Numbers (IDs, PINs) only match exactly; fuzzy matching them gives misleading results.
  if(token.length<3||!/\D/.test(token))return 0;
  const limit=token.length<=5?1:2;let best=0;
  for(const word of words){
   const distance=Math.min(editDistance(token,word,limit),editDistance(token,word.slice(0,token.length),limit));
   if(distance<=limit)best=Math.max(best,80-distance*15);
  }
  if(best)return best;
  return isSubsequence(token,haystack)?40:0;
 }
 // Every whitespace-separated token must match something; returns the average score (0 = not a match).
 function accountFuzzyScore(account,query){
  // Commas count as separators, so "Smith, John" and "Smith John" behave the same.
  const tokens=fuzzyNormalize(query).split(/[\s,]+/).filter(Boolean);
  if(!tokens.length)return 1;
  const firstLast=fuzzyNormalize([account.first_name,account.middle_name,account.last_name].filter(Boolean).join(' '));
  const lastFirst=fuzzyNormalize([account.last_name,account.first_name,account.middle_name].filter(Boolean).join(' '));
  // Both name orders are searchable: "John Smith" and "Smith John".
  const haystack=fuzzyNormalize([String(account.id).padStart(4,'0'),account.id,firstLast,lastFirst,account.email,account.login_pin,account.debit_pin].filter(v=>v!==null&&v!==undefined&&v!=='').join(' '));
  const words=haystack.split(/[^a-z0-9]+/).filter(Boolean);
  let total=0;
  for(const token of tokens){const score=fuzzyTokenScore(token,haystack,words);if(!score)return 0;total+=score}
  let average=total/tokens.length;
  // Rank exact name phrases (last name first or first name first) above scattered matches.
  if(tokens.length>1){const phrase=tokens.join(' ');if(lastFirst.startsWith(phrase)||firstLast.startsWith(phrase))average+=60;else if(lastFirst.includes(phrase)||firstLast.includes(phrase))average+=30}
  return average;
 }
 /* ---------- End fuzzy search ---------- */

 function renderAccountGrid(accounts){
  accountData=accounts;
  const root=element('div',undefined,'account-grid'),toolbar=element('div',undefined,'account-grid-toolbar'),sizeLabel=element('label','Show'),size=document.createElement('select');
  size.setAttribute('aria-label','Accounts per page');[10,25,50,100].forEach(value=>{const option=element('option',value);option.value=value;size.append(option)});size.value=String(accountPageSize);size.addEventListener('change',()=>{accountPageSize=Number(size.value);accountPage=1;refreshAccountGrid()});
  sizeLabel.append(size,element('span','entries'));
  const searchWrap=element('label','Search:','account-grid-search'),search=document.createElement('input');search.type='search';search.placeholder='Name, email, ID or PIN';search.value=accountSearch;search.setAttribute('aria-label','Search accounts');search.addEventListener('input',()=>{accountSearch=search.value;accountPage=1;const cursor=search.selectionStart;refreshAccountGrid(true,cursor)});searchWrap.append(search);toolbar.append(sizeLabel,searchWrap);
  const query=accountSearch.trim();
  // Fuzzy filter: keep accounts with a score above 0 and remember the score for relevance ranking.
  const scored=accountData.map(account=>({account,score:query?accountFuzzyScore(account,query):1})).filter(item=>item.score>0);
  const filtered=scored.map(item=>item.account);
  // While searching, best matches come first until the user clicks a column header to sort.
  const useRelevance=Boolean(query)&&!accountSort.chosen,activeSortKey=useRelevance?null:accountSort.key;
  const sorted=[...scored].sort((a,b)=>{
   if(useRelevance&&b.score!==a.score)return b.score-a.score;
   const left=accountValue(a.account,accountSort.key),right=accountValue(b.account,accountSort.key),comparison=typeof left==='number'&&typeof right==='number'?left-right:String(left).localeCompare(String(right),undefined,{numeric:true,sensitivity:'base'});
   return accountSort.direction==='asc'?comparison:-comparison;
  }).map(item=>item.account);
  const pageCount=Math.max(1,Math.ceil(sorted.length/accountPageSize));accountPage=Math.min(accountPage,pageCount);
  const first=(accountPage-1)*accountPageSize,visible=sorted.slice(first,first+accountPageSize),tableWrap=element('div',undefined,'table-wrap'),grid=document.createElement('table');grid.className='account-table';
  const headers=[['#',null],['Account ID','id'],['Account name','name'],['Email','email'],['Login PIN','login_pin'],['Debit PIN','debit_pin'],['Actions',null]];
  const head=document.createElement('thead'),headRow=document.createElement('tr');
  headers.forEach(([label,key])=>{const th=document.createElement('th');if(key){const button=element('button',`${label}${activeSortKey===key?(accountSort.direction==='asc'?' ▲':' ▼'):''}`,'account-sort');button.type='button';button.setAttribute('aria-label',`Sort by ${label}`);th.setAttribute('aria-sort',activeSortKey===key?(accountSort.direction==='asc'?'ascending':'descending'):'none');button.addEventListener('click',()=>{accountSort=accountSort.key===key&&accountSort.chosen?{key,direction:accountSort.direction==='asc'?'desc':'asc',chosen:true}:{key,direction:'asc',chosen:true};refreshAccountGrid()});th.append(button)}else th.textContent=label;headRow.append(th)});head.append(headRow);
  const body=document.createElement('tbody');
  if(!visible.length){const row=document.createElement('tr'),cell=element('td',query?'No accounts match your search.':'No accounts found.');cell.colSpan=headers.length;row.append(cell);body.append(row)}
  visible.forEach((account,index)=>{
   const row=document.createElement('tr');
   const actions=element('div',undefined,'row-actions');
   actions.append(actionButton('View Info',()=>viewAccountInfo(account),'button button-soft'));
   actions.append(actionButton('Edit',()=>editAccount(account),'button button-soft'));
   if(account.status==='Pending'||(account.role==='CLP'&&account.status==='Active'&&!account.rider_approved))actions.append(actionButton('Approve',async()=>{await request('admin/accounts/approve.php',{method:'POST',body:{user_id:Number(account.id)}});showMessage('Account approved.');await load()},'button button-primary'));
   if(account.status==='Active')actions.append(actionButton('Deactivate',async()=>{
    const choice=await Swal.fire({title:'Deactivate account?',text:`${account.first_name} ${account.last_name} will no longer be able to sign in.`,icon:'warning',showCancelButton:true,confirmButtonText:'Deactivate',confirmButtonColor:'#d33',cancelButtonText:'Cancel'});
    if(!choice.isConfirmed)return;
    await request('admin/accounts/status.php',{method:'POST',body:{user_id:Number(account.id),status:'Disabled'}});showMessage('Account deactivated.');await load();
   },'button button-quiet'));
   if(['Suspended','Disabled'].includes(account.status))actions.append(actionButton('Activate',async()=>{await request('admin/accounts/status.php',{method:'POST',body:{user_id:Number(account.id),status:'Active'}});showMessage('Account activated.');await load();},'button button-quiet'));
    actions.append(actionButton('Reset PIN',async()=>{
     const choice=await Swal.fire({
      title:'Reset PIN',
      text:`Choose which PIN to reset for ${account.first_name} ${account.last_name}.`,
      icon:'question',
      showDenyButton:true,
      showCancelButton:true,
      confirmButtonText:'Login PIN',
      denyButtonText:'Debit PIN',
      cancelButtonText:'Cancel'
     });
     if(!choice.isConfirmed&&!choice.isDenied)return;
     const pinType=choice.isConfirmed?'login':'debit';
     const issued=await request('admin/accounts/pins/reset.php',{method:'POST',body:{user_id:Number(account.id),pin_type:pinType}});
     await Swal.fire({
      icon:'success',
      title:`${pinType==='login'?'Login':'Debit'} PIN reset`,
      html:`<strong>Account ID:</strong> ${issued.account_id}<br><strong>${pinType==='login'?'Login':'Debit'} PIN:</strong> ${issued.credentials.pin}`,
      text:'Save this PIN now. It will not be shown again.'
     });
     await load();
    },'button button-quiet'));
    const values=[first+index+1,String(account.id).padStart(4,'0'),`${account.first_name||''} ${account.last_name||''}`.trim(),account.email,account.login_pin||'—',account.debit_pin||'—',actions];
   values.forEach(value=>{const cell=document.createElement('td');if(value instanceof Node)cell.append(value);else cell.textContent=value===null||value===undefined||value===''?'—':String(value);row.append(cell)});body.append(row)
  });
  grid.append(head,body);tableWrap.append(grid);
  const footer=element('div',undefined,'account-grid-footer'),start=sorted.length?first+1:0,end=Math.min(first+accountPageSize,sorted.length),count=element('p',`${start}–${end} of ${filtered.length} accounts${filtered.length!==accountData.length?` (filtered from ${accountData.length})`:''}`,'account-grid-count'),pagination=element('div',undefined,'account-pagination');
  const previous=element('button','Previous','button button-quiet account-page-button'),next=element('button','Next','button button-quiet account-page-button');previous.type=next.type='button';previous.disabled=accountPage<=1;next.disabled=accountPage>=pageCount;previous.addEventListener('click',()=>{accountPage--;refreshAccountGrid()});next.addEventListener('click',()=>{accountPage++;refreshAccountGrid()});pagination.append(previous,element('span',`Page ${accountPage} of ${pageCount}`,'account-grid-count'),next);footer.append(count,pagination);root.append(toolbar,tableWrap,footer);return root
 }
 function refreshAccountGrid(focusSearch=false,cursor=null){const current=content.querySelector('.account-grid');if(!current)return;current.replaceWith(renderAccountGrid(accountData));if(focusSearch){const search=content.querySelector('[aria-label="Search accounts"]');if(search){search.focus();if(cursor!==null)search.setSelectionRange(cursor,cursor)}}}
 function updateRiderFields(){const role=form.elements.role.value,isRider=role==='CLP',needsUnit=['AEX','CLP','CLB'].includes(role),unitField=document.getElementById('ceo-unit-field'),unit=form.elements.organizational_unit_id;unitField.hidden=!needsUnit;unit.disabled=!needsUnit;unit.required=false;riderFields.hidden=!isRider;riderFields.querySelectorAll('input,select').forEach(i=>{i.disabled=!isRider;i.required=isRider&&i.name!=='service_area_id'})}
 function readPhoto(file){return new Promise((resolve,reject)=>{const r=new FileReader;r.onload=()=>resolve(String(r.result).replace(/^data:[^;]+;base64,/,''));r.onerror=()=>reject(new Error('Could not read the selected profile photo.'));r.readAsDataURL(file)})}
 async function load(){
  const accountsResult=await request('admin/accounts/list.php');
  const accountsCard=element('section',undefined,'card');
  accountsCard.append(renderAccountGrid(accountsResult.accounts));
  content.replaceChildren(accountsCard);
 }
 document.getElementById('ceo-open-account').addEventListener('click',()=>dialog.showModal());
 form.elements.role.addEventListener('change',updateRiderFields);
 document.getElementById('ceo-close-account-info').addEventListener('click',()=>accountInfoDialog.close());
 document.getElementById('ceo-close-account').addEventListener('click',()=>dialog.close());
 form.addEventListener('submit',async e=>{
  e.preventDefault();const submit=form.querySelector('button[type="submit"]');submit.disabled=true;
  try{const d=new FormData(form),role=String(d.get('role')),password=String(d.get('password')||'');if(password.length<6||password.length>200)throw new Error('Password must contain between 6 and 200 characters.');if(password!==String(d.get('password_confirm')||''))throw new Error('Passwords do not match.');
    const payload={role,email:String(d.get('email')||'').trim(),first_name:String(d.get('first_name')||'').trim(),last_name:String(d.get('last_name')||'').trim(),password};if(['AEX','CLP','CLB'].includes(role)&&String(d.get('organizational_unit_id')||''))payload.organizational_unit_id=Number(d.get('organizational_unit_id'));if(String(d.get('phone')||'').trim())payload.phone=String(d.get('phone')).trim();
   if(role==='CLP'){Object.assign(payload,{middle_name:String(d.get('middle_name')||'').trim(),birthdate:String(d.get('birthdate')||''),address:String(d.get('address')||'').trim(),phone:String(d.get('rider_phone')||'').trim(),vehicle_type:String(d.get('vehicle_type')||''),vehicle_make:String(d.get('vehicle_make')||'').trim(),vehicle_model:String(d.get('vehicle_model')||'').trim(),year_model:String(d.get('year_model')||''),plate_number:String(d.get('plate_number')||'').trim(),registration_valid_until:String(d.get('registration_valid_until')||''),drivers_license_number:String(d.get('drivers_license_number')||'').trim(),serial_number:String(d.get('serial_number')||'').trim()});if(!/^\d{11}$/.test(payload.phone))throw new Error('Mobile number must contain exactly 11 digits.');
    const photo=d.get('photo');if(!(photo instanceof File)||!photo.size)throw new Error('A Rider profile photo is required.');if(!['image/jpeg','image/png','image/webp'].includes(photo.type)||photo.size>2097152)throw new Error('Choose a JPEG, PNG, or WebP profile photo no larger than 2 MB.');payload.photo_base64=await readPhoto(photo);if(String(d.get('service_area_id')||''))payload.service_area_id=Number(d.get('service_area_id'))}
    const result=await request('admin/accounts/create.php',{method:'POST',body:payload});dialog.close();form.reset();updateRiderFields();if(result.credentials)await Swal.fire({icon:'success',title:'Account created',html:`<strong>Account ID:</strong> ${result.account.account_id}<br><strong>Login PIN:</strong> ${result.credentials.login_pin}<br><strong>Debit PIN:</strong> ${result.credentials.debit_pin}`,footer:'',didOpen:()=>Swal.getPopup()?.focus()});showMessage(`${role==='CLP'?'Rider':role==='CLB'?'Commuter':role} account created.${result.account.status==='Pending'?' It is pending NAV approval.':''}`);await load()
  }catch(error){showMessage(error.message,true)}finally{submit.disabled=false}
 });
 async function confirmSignOut(){
 const dialog=document.createElement('dialog');dialog.className='ceo-confirm-dialog';dialog.setAttribute('aria-labelledby','ceo-sign-out-title');
 const title=document.createElement('h2');title.id='ceo-sign-out-title';title.textContent='Sign out?';
 const message=document.createElement('p');message.textContent='Are you sure you want to sign out?';
 const actions=document.createElement('div');actions.className='ceo-confirm-actions';
 const noButton=document.createElement('button');noButton.type='button';noButton.className='button button-quiet';noButton.textContent='No';
 const yesButton=document.createElement('button');yesButton.type='button';yesButton.className='button button-primary';yesButton.textContent='Yes';
 actions.append(noButton,yesButton);dialog.append(title,message,actions);document.body.append(dialog);
 return new Promise(resolve=>{let finished=false;const finish=confirmed=>{if(finished)return;finished=true;dialog.close();dialog.remove();resolve(confirmed)};noButton.addEventListener('click',()=>finish(false));yesButton.addEventListener('click',()=>finish(true));dialog.addEventListener('cancel',event=>{event.preventDefault();finish(false)});dialog.addEventListener('click',event=>{if(event.target===dialog)finish(false)});dialog.showModal()})
}document.getElementById('ceo-sign-out').addEventListener('click',async()=>{if(!await confirmSignOut())return;try{if(token)await request('auth/logout.php',{method:'POST'})}catch(error){showMessage(`Session revoke failed. ${error.message}`,true)}finally{sessionStorage.removeItem(tokenKey);window.location.assign(adminRoot)}});
 if(!token){window.location.replace(adminRoot);return}
 request('auth/me.php').then(async result=>{if(result.user.role!== 'CEO'){const dirs={AXMA:'AXMA',AEX:'EXA',NAV:'NAV',BCS:'BCS',BNK:'BNK'},target=dirs[result.user.role]?new URL(`${dirs[result.user.role]}/dashboard`,adminRoot):adminRoot;sessionStorage.removeItem(tokenKey);window.location.replace(target);return}document.getElementById('ceo-user').textContent=`${result.user.first_name} ${result.user.last_name}`;const options=await request('admin/account-creation-options.php');options.units.forEach(u=>{const o=element('option',`${u.organization_name} · ${u.name}`);o.value=u.id;form.elements.organizational_unit_id.append(o)});options.service_areas.forEach(a=>{const o=element('option',a.name);o.value=a.id;form.elements.service_area_id.append(o)});options.vehicle_types.forEach(type=>{const o=element('option',type);o.value=type;form.elements.vehicle_type.append(o)});await load()}).catch(error=>{sessionStorage.removeItem(tokenKey);showMessage(error.message,true);window.location.replace(adminRoot)});
})();
</script>
<script nonce="{{ request()->attributes->get('cspNonce') }}">(()=>{const storageKey='ibs-ceo-navigation-layout',nav=document.querySelector('#workspace .navigation'),topbar=document.querySelector('.topbar'),content=document.getElementById('ceo-content'),buttons=document.querySelectorAll('[data-nav-layout]');if(!nav||!topbar||!content||!buttons.length)return;const placeholder=document.createElement('div');placeholder.className='ceo-nav-placeholder';placeholder.setAttribute('aria-hidden','true');function applyLayout(mode,save=false){const headerMode=mode==='header';if(headerMode){nav.classList.add('ceo-header-navigation');content.before(placeholder);topbar.append(nav)}else{nav.classList.remove('ceo-header-navigation');placeholder.remove();content.before(nav)}document.body.classList.toggle('ceo-nav-in-header',headerMode);topbar.classList.toggle('has-ceo-header-navigation',headerMode);buttons.forEach(button=>button.setAttribute('aria-pressed',String(button.dataset.navLayout===mode)));if(save){try{localStorage.setItem(storageKey,mode)}catch{}}}let mode='sidebar';try{if(localStorage.getItem(storageKey)==='header')mode='header'}catch{}applyLayout(mode);buttons.forEach(button=>button.addEventListener('click',()=>applyLayout(button.dataset.navLayout,true)))})();</script><script src="{{ $assetPrefix }}ceo-profile.js" nonce="{{ request()->attributes->get('cspNonce') }}" defer></script></body>
</html>