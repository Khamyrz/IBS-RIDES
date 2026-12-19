<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>{{ $pageTitle }}</title><link rel="stylesheet" href="{{ $assetPrefix }}fonts/nunito.css"><link rel="stylesheet" href="{{ $assetPrefix }}ceo-profile.css"><style>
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
.navigation .navigation-link:hover, .navigation .navigation-link:focus-visible { border-color: var(--hover); background: var(--hover); color: #fff; }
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

</style><style>.navigation-link{display:block;padding:7px 9px;border:1px solid var(--line);border-radius:8px;background:#fff;color:var(--muted);font-size:13px;font-weight:700;text-decoration:none}.navigation-link.active{border-color:var(--primary);background:var(--primary);color:#fff}.ceo-toast{position:fixed;z-index:50;right:18px;bottom:18px;padding:14px 18px;border-radius:10px;background:var(--primary-dark);color:#fff}.ceo-toast.error{background:var(--danger)}.topbar{position:sticky;top:0;z-index:60;background:var(--canvas)}.navigation{position:sticky;top:82px;align-self:start;max-height:calc(100vh - 100px);overflow-y:auto;z-index:50}.ceo-eye-toggle{position:fixed;left:20px;bottom:20px;z-index:80;display:grid;width:52px;height:52px;place-items:center;border:0;border-radius:50%;background:var(--primary);color:#fff;box-shadow:0 8px 24px rgb(15 23 42 / 28%);text-decoration:none}.ceo-eye-toggle:hover,.ceo-eye-toggle:focus-visible{background:var(--primary-dark);color:#fff;transform:translateY(-2px)}.ceo-eye-toggle svg{width:25px;height:25px}.topup-stack{display:grid;gap:20px}.topup-stack>.card{margin:0}.topup-deduction{display:flex!important;flex-wrap:wrap;align-items:flex-end;gap:14px 16px}.topup-deduction h3,.topup-deduction>p{flex:0 0 100%;margin:0}.topup-deduction label{flex:1 1 280px;max-width:420px;margin:0}.topup-deduction .form-actions{margin:0}.topup-deduction .button{min-height:42px;min-width:150px}.topup-stack .account-results .table-wrap{border-radius:12px}.account-results{margin-top:14px}.account-table-controls{display:flex;align-items:flex-start;justify-content:space-between;gap:18px;margin:2px 0 14px;color:var(--muted);font-size:13px}.account-table-controls label{display:grid;gap:5px}.account-table-controls select{width:104px}.account-table-controls input{width:min(220px,55vw)}.account-results .table-wrap{overflow-x:auto}.account-results table{min-width:700px}.account-results th{white-space:nowrap}.account-role{display:inline-flex;padding:3px 8px;border:1px solid #b8d7d1;border-radius:999px;background:#eaf5f2;color:#14514b;font-size:12px;font-weight:750}.account-table-footer{display:flex;align-items:center;justify-content:space-between;gap:14px;margin-top:12px;color:var(--muted);font-size:13px}.account-page-actions{display:flex;gap:6px}.account-page-actions button{min-width:72px}.topup-dialog{width:min(440px,calc(100vw - 32px));max-width:none;padding:0;border:1px solid var(--line);border-radius:16px;background:var(--surface);color:var(--ink);box-shadow:0 24px 80px rgb(15 23 42 / 25%)}.topup-dialog::backdrop{background:rgb(10 25 23 / 58%)}.topup-dialog-form{margin:0;padding:22px}.topup-dialog-form h2{margin:0 0 8px}.topup-dialog-context{margin:0 0 16px;padding:12px;border:1px solid var(--line);border-radius:10px;background:var(--canvas);color:var(--muted);font-size:13px;line-height:1.55}.topup-dialog-form label{display:grid;gap:7px;margin:0 0 14px;color:var(--muted);font-size:13px;font-weight:700}.topup-dialog-form input{font:inherit}.topup-dialog-actions{display:flex;justify-content:flex-end;gap:8px;margin-top:18px}.topup-dialog-actions .button{min-width:92px}@media(max-width:520px){.account-table-controls{align-items:stretch;flex-direction:column}.account-table-controls input{width:100%}.account-table-footer{align-items:flex-start;flex-direction:column}.topup-dialog-actions{flex-direction:column-reverse}.topup-dialog-actions .button{width:100%}}@media(max-width:760px){#workspace{grid-template-columns:1fr;grid-template-areas:"header" "nav" "main"}.topbar{top:0}.navigation{position:sticky;top:70px;flex-direction:row;max-height:none;overflow-x:auto;overflow-y:hidden;border-right:0;background:var(--canvas)}.navigation-link{flex:0 0 auto}}</style><style>.navigation-link::first-letter { font-size: 16px; font-weight: 800; } .welcome-row h1 { font-size: 28px; text-transform: uppercase; } .welcome-row h1::first-letter { font-size: 1.15em; }</style><style>.ceo-eye-toggle .eye-open,.ceo-eye-toggle .eye-pupil{opacity:0;transform:scaleY(.1);transform-box:fill-box;transform-origin:center;transition:opacity .18s ease,transform .18s ease}.ceo-eye-toggle .eye-closed{opacity:1;transition:opacity .18s ease}.ceo-eye-toggle:hover .eye-open,.ceo-eye-toggle:hover .eye-pupil,.ceo-eye-toggle:focus-visible .eye-open,.ceo-eye-toggle:focus-visible .eye-pupil,.ceo-eye-toggle:active .eye-open,.ceo-eye-toggle:active .eye-pupil{opacity:1;transform:scaleY(1)}.ceo-eye-toggle:hover .eye-closed,.ceo-eye-toggle:focus-visible .eye-closed,.ceo-eye-toggle:active .eye-closed{opacity:0}</style><style>.ceo-nav-layout-switch{display:inline-flex;align-items:center;gap:4px}.ceo-nav-layout-switch button{display:grid;place-items:center;min-width:30px;height:30px;padding:0 6px;border:1px solid var(--line);border-radius:8px;background:var(--surface);color:var(--muted);font-size:13px;font-weight:800;line-height:1;cursor:pointer}.ceo-nav-layout-switch button[aria-pressed="true"]{border-color:var(--primary);background:var(--soft);color:var(--primary)}.ceo-nav-layout-switch button:focus-visible{outline:3px solid rgb(29 78 216 / 28%);outline-offset:2px}.topbar.has-ceo-header-navigation{flex-wrap:wrap;gap:8px 12px;padding-bottom:0}.topbar .navigation.ceo-header-navigation{order:3;flex:1 0 100%;display:flex;flex-direction:row;align-items:center;gap:6px;position:static;top:auto;max-width:none;max-height:none;overflow-x:auto;overflow-y:hidden;padding:0 0 10px;border-right:0;border-bottom:1px solid var(--line);background:transparent}.topbar .ceo-header-navigation .navigation-link{flex:0 0 auto}@media(max-width:760px){.topbar.has-ceo-header-navigation{gap:8px 6px}.topbar .navigation.ceo-header-navigation{width:100%;flex-basis:100%}.ceo-nav-layout-switch{gap:2px}.ceo-nav-layout-switch button{min-width:26px;height:28px;padding:0 5px}}</style><style>@media(max-width:760px){.topbar{flex-wrap:wrap;gap:8px 0;padding:8px 0}.topbar .brand{flex:0 0 100%}.topbar .account-area{width:100%;justify-content:flex-end;gap:6px;flex-wrap:wrap}}</style><style>.topbar.has-ceo-header-navigation{flex-wrap:nowrap;align-items:center;gap:12px;min-height:76px;padding:0;background:#0b1f4d;border-bottom-color:#0b1f4d}.topbar.has-ceo-header-navigation .brand{flex:0 0 auto;gap:8px;color:#fff;letter-spacing:0}.topbar.has-ceo-header-navigation .brand small{color:#cbd5e1}.topbar.has-ceo-header-navigation .brand-mark{width:32px;height:32px;border-radius:6px;background:#2563eb;color:#fff}.topbar .navigation.ceo-header-navigation{order:1;align-self:center;align-items:center;flex:1 1 auto;width:auto;min-width:0;justify-content:flex-start;gap:4px;overflow-x:auto;padding:0;border:0;background:transparent}.topbar.has-ceo-header-navigation .account-area{order:2;flex:0 0 auto;margin-left:auto;gap:8px;color:#dbeafe;font-size:12px;white-space:nowrap}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link{padding:5px 7px;border:0;border-radius:4px;background:transparent;color:#e2e8f0;font-size:11px;font-weight:700;white-space:nowrap}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:hover,.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:focus-visible{background:rgb(255 255 255 / 12%);color:#fff}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link.active{border-radius:0;background:transparent;color:#fff;box-shadow:inset 0 -2px #60a5fa}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{gap:3px}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{min-width:28px;height:28px;border-color:rgb(255 255 255 / 25%);background:transparent;color:#f8fafc}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border-color:#2563eb;background:#2563eb;color:#fff}.topbar.has-ceo-header-navigation .button-quiet{min-height:32px;padding:5px 10px;border-color:rgb(255 255 255 / 28%);background:transparent;color:#fff}.topbar.has-ceo-header-navigation .button-quiet:hover{border-color:#2563eb;background:#2563eb;color:#fff}@media(max-width:760px){.topbar.has-ceo-header-navigation{flex-wrap:wrap;gap:8px 0;min-height:0;padding:8px 0 0}.topbar.has-ceo-header-navigation .brand{order:0;flex:0 0 100%;padding:0 12px}.topbar.has-ceo-header-navigation .account-area{order:2;width:100%;flex:0 0 100%;justify-content:flex-end;flex-wrap:wrap;padding:0 12px}.topbar .navigation.ceo-header-navigation{order:3;width:100%;flex:0 0 100%;padding:0 12px 8px;border-bottom:1px solid rgb(255 255 255 / 18%)}}</style><style>.topbar.has-ceo-header-navigation .account-area{gap:10px}.topbar.has-ceo-header-navigation .account-area #ceo-user{color:#dbeafe;font-size:12px;line-height:1}.topbar.has-ceo-header-navigation .account-area .badge{padding:6px 10px;background:#dbeafe;color:#1e40af;line-height:1}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{gap:2px;padding:3px;border:1px solid rgb(255 255 255 / 20%);border-radius:9px;background:rgb(255 255 255 / 8%)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{width:30px;min-width:30px;height:28px;padding:0;border:0;border-radius:6px;background:transparent;color:#dbeafe;transition:background .15s ease,color .15s ease}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:hover{background:rgb(255 255 255 / 12%);color:#fff}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border:1px solid rgb(255 255 255 / 58%);background:transparent;color:#fff;box-shadow:none}.topbar.has-ceo-header-navigation .button-quiet{min-height:34px;padding:6px 12px;border-radius:8px;font-size:12px;font-weight:700;white-space:nowrap}.topbar.has-ceo-header-navigation .button-quiet:focus-visible,.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:focus-visible{outline:2px solid #93c5fd;outline-offset:2px}@media(max-width:760px){.topbar.has-ceo-header-navigation .account-area{gap:7px}}</style><style>.topbar.has-ceo-header-navigation{background:#fff;border-bottom-color:var(--line);color:var(--ink)}.topbar.has-ceo-header-navigation .brand{color:var(--ink)}.topbar.has-ceo-header-navigation .brand small{color:var(--muted)}.topbar.has-ceo-header-navigation .account-area,.topbar.has-ceo-header-navigation .account-area #ceo-user{color:var(--muted)}.topbar.has-ceo-header-navigation .account-area .badge{background:var(--soft);color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link{background:transparent;color:var(--ink)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:hover,.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:focus-visible{background:var(--canvas);color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link.active{border-radius:0;background:transparent;color:var(--primary);box-shadow:inset 0 -2px var(--primary)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{border-color:var(--line);background:var(--canvas)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{border-color:transparent;background:transparent;color:var(--muted)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:hover{background:#e8efff;color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border:1px solid var(--primary);background:transparent;color:var(--primary);box-shadow:none}.topbar.has-ceo-header-navigation .button-quiet{border-color:var(--line);background:#fff;color:var(--ink)}.topbar.has-ceo-header-navigation .button-quiet:hover{border-color:var(--primary);background:var(--soft);color:var(--primary)}.topbar .navigation.ceo-header-navigation{border-bottom-color:var(--line)}@media(max-width:760px){.topbar .navigation.ceo-header-navigation{border-bottom-color:var(--line)}}</style><style>.topbar.has-ceo-header-navigation{gap:20px}.topbar.has-ceo-header-navigation .brand{gap:12px}.topbar .navigation.ceo-header-navigation{gap:12px}.topbar.has-ceo-header-navigation .account-area{gap:12px}@media(max-width:760px){.topbar.has-ceo-header-navigation{gap:8px 0}.topbar .navigation.ceo-header-navigation{gap:8px}.topbar.has-ceo-header-navigation .account-area{gap:7px}}</style><style>body.ceo-nav-in-header #workspace{grid-template-columns:178px minmax(0,1fr);grid-template-areas:"header header" "nav main";column-gap:22px}.ceo-nav-placeholder{grid-area:nav;min-width:0}@media(max-width:760px){body.ceo-nav-in-header #workspace{grid-template-columns:1fr;grid-template-areas:"header" "main";column-gap:0}.ceo-nav-placeholder{display:none}}</style><style>.ceo-confirm-dialog{width:min(380px,calc(100vw - 32px));max-width:none;padding:22px;border:1px solid var(--line);border-radius:12px;background:var(--surface);color:var(--ink);box-shadow:0 24px 80px rgb(15 23 42 / 25%)}.ceo-confirm-dialog::backdrop{background:rgb(15 23 42 / 48%)}.ceo-confirm-dialog h2{margin:0 0 8px;font-size:18px}.ceo-confirm-dialog p{margin:0 0 18px;color:var(--muted);font-size:14px}.ceo-confirm-actions{display:flex;justify-content:flex-end;gap:8px}.ceo-confirm-actions .button{min-width:72px}</style><style>.topbar.has-ceo-header-navigation .brand,.topbar.has-ceo-header-navigation .brand>span,.topbar.has-ceo-header-navigation .account-area,.topbar.has-ceo-header-navigation .account-area>*,.topbar.has-ceo-header-navigation #ceo-user,.topbar.has-ceo-header-navigation .badge,.topbar.has-ceo-header-navigation .ceo-nav-layout-switch,.topbar.has-ceo-header-navigation #ceo-sign-out{flex-shrink:0}.topbar.has-ceo-header-navigation .brand,.topbar.has-ceo-header-navigation #ceo-user,.topbar.has-ceo-header-navigation #ceo-sign-out{white-space:nowrap}.topbar.has-ceo-header-navigation #ceo-sign-out{min-width:78px}.topbar .navigation.ceo-header-navigation{flex:1 1 0%;min-width:0;overflow-x:auto}</style><style>.topbar.has-ceo-header-navigation .brand{flex:0 0 auto;min-width:max-content;gap:12px;letter-spacing:.04em}.topbar.has-ceo-header-navigation .brand-mark{flex:0 0 40px;width:40px;height:40px;border-radius:12px}.topbar.has-ceo-header-navigation .brand>span:not(.brand-mark){flex:0 0 auto;white-space:nowrap}.topbar.has-ceo-header-navigation .account-area{flex:0 0 auto;gap:14px;font-size:14px}.topbar.has-ceo-header-navigation #ceo-user{font-size:14px}.topbar.has-ceo-header-navigation .badge{padding:8px 13px;font-size:12px}.topbar.has-ceo-header-navigation #ceo-sign-out{flex:0 0 auto;min-width:0;min-height:40px;padding:9px 14px;border-radius:9px;font-size:14px;line-height:normal}@media(max-width:760px){.topbar.has-ceo-header-navigation .brand{flex:0 0 100%;min-width:0}.topbar.has-ceo-header-navigation .account-area{flex:0 0 100%;width:100%;min-width:0;gap:7px}}</style><style>@media(min-width:761px){.topbar.has-ceo-header-navigation{display:grid;grid-template-columns:max-content minmax(0,1fr) max-content;grid-template-areas:"brand navigation account";align-items:center;gap:0 20px}.topbar.has-ceo-header-navigation .brand{grid-area:brand}.topbar .navigation.ceo-header-navigation{grid-area:navigation;order:0;justify-self:stretch;flex:none;width:100%;min-width:0}.topbar.has-ceo-header-navigation .account-area{grid-area:account;order:0;justify-self:end;flex:0 0 max-content;width:max-content;margin-left:0}}</style></head>
<body><div class="shell"><header class="topbar"><a class="brand" href="{{ $assetPrefix }}index"><span class="brand-mark">IBS</span><span>IBS-RIDES<small>Administration portal</small></span></a><div class="account-area"><span id="ceo-user">Loading account…</span><span class="badge">CEO</span><div class="ceo-nav-layout-switch" role="group" aria-label="Navigation layout"><button type="button" data-nav-layout="sidebar" aria-label="Show navigation in sidebar" title="Sidebar navigation" aria-pressed="true">II</button><button type="button" data-nav-layout="header" aria-label="Show navigation in header" title="Header navigation" aria-pressed="false">=</button></div><button class="button button-quiet" id="ceo-sign-out" type="button">Sign out</button></div></header>
<main id="workspace"><section class="welcome-row"><div><p class="eyebrow">CEO portal</p><h1>Top-up</h1></div></section><nav class="navigation" aria-label="CEO pages"><a class="navigation-link" href="../CEO/dashboard">Dashboard</a><a class="navigation-link" href="../CEO/accounts">Accounts</a><a class="navigation-link" href="../CEO/reports">Reports</a><a class="navigation-link active" href="../CEO/top-up">Top-up</a><a class="navigation-link" href="../CEO/transactions">Transactions</a></nav><section id="ceo-content" class="module-content"><p class="empty">Loading point balances…</p></section></main></div><a class="ceo-eye-toggle" href="../CEO/setter" aria-label="Open Setter" title="Open Setter"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path class="eye-open" d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7-10-7-10-7Z"/><circle class="eye-pupil" cx="12" cy="12" r="3"/><path class="eye-closed" d="M3 12c2.2 2.5 5.2 3.8 9 3.8s6.8-1.3 9-3.8"/></svg></a><div class="ceo-toast" id="ceo-toast" role="status" hidden></div>
<script nonce="{{ request()->attributes->get('cspNonce') }}">
(()=>{'use strict';const tokenKey='ibs-token',token=sessionStorage.getItem(tokenKey),adminRoot=new URL('../',window.location.href),apiRoot=new URL('../api/',adminRoot),content=document.getElementById('ceo-content'),toast=document.getElementById('ceo-toast');let timer;
function msg(text,error=false){toast.textContent=text;toast.classList.toggle('error',error);toast.hidden=false;clearTimeout(timer);timer=setTimeout(()=>toast.hidden=true,6000)}
async function request(path,options={}){const h=new Headers(options.headers||{});h.set('Accept','application/json');if(token)h.set('Authorization',`Bearer ${token}`);if(options.body&&!(options.body instanceof FormData)){h.set('Content-Type','application/json');options.body=JSON.stringify(options.body)}const r=await fetch(new URL(path,apiRoot),{...options,headers:h});let d;try{d=await r.json()}catch{throw new Error(`Unreadable server response (${r.status}).`)}if(!r.ok)throw new Error(d.message||d.error||`Request failed (${r.status}).`);return d}
function el(tag,text,className){const n=document.createElement(tag);if(text!==undefined)n.textContent=String(text);if(className)n.className=className;return n}
function table(headers,rows){const wrap=el('div',undefined,'table-wrap'),t=document.createElement('table'),head=document.createElement('thead'),hr=document.createElement('tr');headers.forEach(h=>hr.append(el('th',h)));head.append(hr);const body=document.createElement('tbody');rows.forEach(vs=>{const tr=document.createElement('tr');vs.forEach(v=>{const td=document.createElement('td');if(v instanceof Node)td.append(v);else td.textContent=v===null||v===undefined||v===''?'—':String(v);tr.append(td)});body.append(tr)});if(!rows.length){const tr=document.createElement('tr'),td=el('td','No records found.');td.colSpan=headers.length;tr.append(td);body.append(tr)}t.append(head,body);wrap.append(t);return wrap}
function normalize(value){return String(value??'').normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase().trim()}
function editDistance(left,right){const previous=Array.from({length:right.length+1},(_,index)=>index);for(let i=1;i<=left.length;i++){let diagonal=previous[0];previous[0]=i;for(let j=1;j<=right.length;j++){const above=previous[j];previous[j]=Math.min(previous[j]+1,previous[j-1]+1,diagonal+(left[i-1]===right[j-1]?0:1));diagonal=above}}return previous[right.length]}
function accountSearchScore(account,query){
const terms=normalize(query).split(/[\s@._-]+/).filter(Boolean);if(!terms.length)return 0;
const role=account.role==='CLP'?'Rider':account.role==='CLB'?'Commuter':account.role;
const fields=[account.name,account.email,role,account.role].map(normalize),text=fields.join(' ');
if(text.includes(normalize(query)))return 0;
const candidates=text.split(/[\s@._-]+/).filter(Boolean);let score=0;
for(const term of terms){let best=Infinity;for(const candidate of candidates){if(candidate.startsWith(term)){best=Math.min(best,0);continue}if(term.length<3||candidate.length<3)continue;const distance=editDistance(term,candidate);const allowance=term.length<5?1:Math.max(1,Math.floor(term.length*.3));if(distance<=allowance)best=Math.min(best,distance+1)}if(!Number.isFinite(best))return null;score+=best}
return score
}
function openAddPointsDialog(account,onSaved){return new Promise(resolve=>{
const dialog=el('dialog',undefined,'topup-dialog'),form=el('form',undefined,'topup-dialog-form');form.setAttribute('aria-labelledby','topup-dialog-title');
const heading=el('h2','Add points');heading.id='topup-dialog-title';
const context=el('p',`${account.name} · ${account.email} · ${account.role==='CLP'?'Rider':'Commuter'} · Current balance: ${Number(account.balance).toFixed(2)} pts`,'topup-dialog-context');
const amountLabel=el('label','Points to add'),amount=document.createElement('input');amount.type='number';amount.name='amount';amount.min='0.01';amount.step='0.01';amount.required=true;amount.inputMode='decimal';amountLabel.append(amount);
const noteLabel=el('label','Reason (optional)'),note=document.createElement('input');note.name='note';note.maxLength=255;noteLabel.append(note);
const actions=el('div',undefined,'topup-dialog-actions'),cancel=el('button','Cancel','button button-quiet'),submit=el('button','Add points','button button-primary');cancel.type='button';submit.type='submit';actions.append(cancel,submit);form.append(heading,context,amountLabel,noteLabel,actions);dialog.append(form);document.body.append(dialog);
let settled=false;const finish=()=>{if(settled)return;settled=true;dialog.close();dialog.addEventListener('close',()=>{dialog.remove();resolve()}, {once:true})};
cancel.addEventListener('click',finish);dialog.addEventListener('cancel',event=>{event.preventDefault();finish()});dialog.addEventListener('close',()=>{if(!settled){settled=true;dialog.remove();resolve()}});
form.addEventListener('submit',async event=>{event.preventDefault();if(!form.reportValidity())return;submit.disabled=true;cancel.disabled=true;try{const result=await request('admin/points/topup.php',{method:'POST',body:{user_id:Number(account.user_id),account_role:account.role,amount:amount.value,note:String(note.value||'').trim()||'Points topped up'}});settled=true;dialog.close();dialog.addEventListener('close',()=>{dialog.remove();resolve()}, {once:true});msg(`Points added. New balance: ${result.balance}.`);await onSaved()}catch(error){msg(error.message,true);submit.disabled=false;cancel.disabled=false}});
dialog.showModal();amount.focus()
})}
async function load(){const [points,earnings]=await Promise.all([request('admin/points.php'),request('admin/earnings.php')]);
const top=el('section',undefined,'card');top.append(el('h3','Give points'));
const search=document.createElement('input');search.type='search';search.placeholder='Search accounts';search.autocomplete='off';search.setAttribute('aria-label','Search rider and commuter accounts');
const pageSize=document.createElement('select');pageSize.setAttribute('aria-label','Number of accounts to show');[10,25,50,100].forEach(size=>{const option=el('option',String(size));option.value=String(size);pageSize.append(option)});pageSize.value='100';
const showControl=el('label','Show');showControl.append(pageSize);
const searchControl=el('label','Search:');searchControl.append(search);
const controls=el('div',undefined,'account-table-controls');controls.append(showControl,searchControl);
const results=el('div',undefined,'account-results'),footer=el('div',undefined,'account-table-footer');top.append(controls,results,footer);
let currentPage=0;
function renderAccounts(){const query=search.value,ranked=points.accounts.map(account=>({account,score:accountSearchScore(account,query)})).filter(item=>item.score!==null).sort((a,b)=>a.score-b.score||a.account.name.localeCompare(b.account.name)),size=Number(pageSize.value),pageCount=Math.max(1,Math.ceil(ranked.length/size));currentPage=Math.min(currentPage,pageCount-1);const start=currentPage*size,visible=ranked.slice(start,start+size),rows=visible.map(({account},index)=>{const role=el('span',account.role==='CLP'?'Rider':'Commuter','account-role'),add=el('button','Add points','button button-primary');add.type='button';add.addEventListener('click',()=>openAddPointsDialog(account,load));return[start+index+1,String(account.user_id).padStart(4,'0'),account.name,account.email,role,`${Number(account.balance).toFixed(2)} pts`,add]});results.replaceChildren(table(['No','Account ID','Account Name','Email','Account Type','Balance','Actions'],rows));const first=ranked.length?start+1:0,last=Math.min(start+visible.length,ranked.length);footer.replaceChildren(el('span',`Showing ${first} to ${last} of ${ranked.length} accounts`));const paging=el('div',undefined,'account-page-actions'),previous=el('button','Previous','button button-quiet'),next=el('button','Next','button button-quiet');previous.type=next.type='button';previous.disabled=currentPage===0;next.disabled=currentPage>=pageCount-1;previous.addEventListener('click',()=>{currentPage--;renderAccounts()});next.addEventListener('click',()=>{currentPage++;renderAccounts()});paging.append(previous,el('span',`Page ${currentPage+1} of ${pageCount}`),next);footer.append(paging)}
search.addEventListener('input',()=>{currentPage=0;renderAccounts()});pageSize.addEventListener('change',()=>{currentPage=0;renderAccounts()});renderAccounts();
const deduction=el('form',undefined,'card form-grid topup-deduction');deduction.append(el('h3','Top-up points deduction'),el('p','This fixed number of points is retained from each approved Rider or Commuter top-up.','muted'));const df=el('label','Deduction per approved top-up (points)'),di=document.createElement('input');di.name='deduction_points';di.type='number';di.min='0';di.step='0.01';di.required=true;di.value=earnings.settings.deduction_points;df.append(di);deduction.append(df);const da=el('div',undefined,'form-actions'),ds=el('button','Save deduction','button button-primary');ds.type='submit';da.append(ds);deduction.append(da);deduction.addEventListener('submit',async e=>{e.preventDefault();ds.disabled=true;try{await request('admin/earnings/topup-settings.php',{method:'POST',body:{deduction_points:di.value}});msg('Top-up points deduction saved.');await load()}catch(error){msg(error.message,true)}finally{ds.disabled=false}});
const stack=el('div',undefined,'topup-stack');stack.append(deduction,top);content.replaceChildren(stack)}
async function confirmSignOut(){
 const dialog=document.createElement('dialog');dialog.className='ceo-confirm-dialog';dialog.setAttribute('aria-labelledby','ceo-sign-out-title');
 const title=document.createElement('h2');title.id='ceo-sign-out-title';title.textContent='Sign out?';
 const message=document.createElement('p');message.textContent='Are you sure you want to sign out?';
 const actions=document.createElement('div');actions.className='ceo-confirm-actions';
 const noButton=document.createElement('button');noButton.type='button';noButton.className='button button-quiet';noButton.textContent='No';
 const yesButton=document.createElement('button');yesButton.type='button';yesButton.className='button button-primary';yesButton.textContent='Yes';
 actions.append(noButton,yesButton);dialog.append(title,message,actions);document.body.append(dialog);
 return new Promise(resolve=>{let finished=false;const finish=confirmed=>{if(finished)return;finished=true;dialog.close();dialog.remove();resolve(confirmed)};noButton.addEventListener('click',()=>finish(false));yesButton.addEventListener('click',()=>finish(true));dialog.addEventListener('cancel',event=>{event.preventDefault();finish(false)});dialog.addEventListener('click',event=>{if(event.target===dialog)finish(false)});dialog.showModal()})
}document.getElementById('ceo-sign-out').addEventListener('click',async()=>{if(!await confirmSignOut())return;try{if(token)await request('auth/logout.php',{method:'POST'})}catch(error){msg(`Session revoke failed. ${error.message}`,true)}finally{sessionStorage.removeItem(tokenKey);window.location.assign(adminRoot)}});if(!token){window.location.replace(adminRoot);return}request('auth/me.php').then(async r=>{if(r.user.role!== 'CEO'){const dirs={AXMA:'AXMA',AEX:'EXA',NAV:'NAV',BCS:'BCS',BNK:'BNK'};sessionStorage.removeItem(tokenKey);window.location.replace(dirs[r.user.role]?new URL(`${dirs[r.user.role]}/dashboard`,adminRoot):adminRoot);return}document.getElementById('ceo-user').textContent=`${r.user.first_name} ${r.user.last_name}`;await load()}).catch(e=>{sessionStorage.removeItem(tokenKey);msg(e.message,true);window.location.replace(adminRoot)});
})();</script><script nonce="{{ request()->attributes->get('cspNonce') }}">(()=>{const storageKey='ibs-ceo-navigation-layout',nav=document.querySelector('#workspace .navigation'),topbar=document.querySelector('.topbar'),content=document.getElementById('ceo-content'),buttons=document.querySelectorAll('[data-nav-layout]');if(!nav||!topbar||!content||!buttons.length)return;const placeholder=document.createElement('div');placeholder.className='ceo-nav-placeholder';placeholder.setAttribute('aria-hidden','true');function applyLayout(mode,save=false){const headerMode=mode==='header';if(headerMode){nav.classList.add('ceo-header-navigation');content.before(placeholder);topbar.append(nav)}else{nav.classList.remove('ceo-header-navigation');placeholder.remove();content.before(nav)}document.body.classList.toggle('ceo-nav-in-header',headerMode);topbar.classList.toggle('has-ceo-header-navigation',headerMode);buttons.forEach(button=>button.setAttribute('aria-pressed',String(button.dataset.navLayout===mode)));if(save){try{localStorage.setItem(storageKey,mode)}catch{}}}let mode='sidebar';try{if(localStorage.getItem(storageKey)==='header')mode='header'}catch{}applyLayout(mode);buttons.forEach(button=>button.addEventListener('click',()=>applyLayout(button.dataset.navLayout,true)))})();</script><script src="{{ $assetPrefix }}ceo-profile.js" nonce="{{ request()->attributes->get('cspNonce') }}" defer></script></body></html>