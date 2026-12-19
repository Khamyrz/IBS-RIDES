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

</style><style>.navigation-link{display:block;padding:7px 9px;border:1px solid var(--line);border-radius:8px;background:#fff;color:var(--muted);font-size:13px;font-weight:700;text-decoration:none}.navigation-link.active{border-color:var(--primary);background:var(--primary);color:#fff}.ceo-toast{position:fixed;z-index:50;right:18px;bottom:18px;padding:14px 18px;border-radius:10px;background:var(--primary-dark);color:#fff}.ceo-toast.error{background:var(--danger)}.row-actions{display:flex;align-items:center;gap:6px;flex-wrap:nowrap;width:max-content}.row-actions .button,.row-actions .badge{white-space:nowrap}.topbar{position:sticky;top:0;z-index:60;background:var(--canvas)}.navigation{position:sticky;top:82px;align-self:start;max-height:calc(100vh - 100px);overflow-y:auto;z-index:50}.ceo-eye-toggle{position:fixed;left:20px;bottom:20px;z-index:80;display:grid;width:52px;height:52px;place-items:center;border:0;border-radius:50%;background:var(--primary);color:#fff;box-shadow:0 8px 24px rgb(15 23 42 / 28%);text-decoration:none}.ceo-eye-toggle:hover,.ceo-eye-toggle:focus-visible{background:var(--primary-dark);color:#fff;transform:translateY(-2px)}.ceo-eye-toggle svg{width:25px;height:25px}@media(max-width:760px){#workspace{grid-template-columns:1fr;grid-template-areas:"header" "nav" "main"}.topbar{top:0}.navigation{position:sticky;top:70px;flex-direction:row;max-height:none;overflow-x:auto;overflow-y:hidden;border-right:0;background:var(--canvas)}.navigation-link{flex:0 0 auto}}</style><style>.navigation-link::first-letter { font-size: 16px; font-weight: 800; } .welcome-row h1 { font-size: 28px; text-transform: uppercase; } .welcome-row h1::first-letter { font-size: 1.15em; }</style><style>.ceo-eye-toggle .eye-open,.ceo-eye-toggle .eye-pupil{opacity:0;transform:scaleY(.1);transform-box:fill-box;transform-origin:center;transition:opacity .18s ease,transform .18s ease}.ceo-eye-toggle .eye-closed{opacity:1;transition:opacity .18s ease}.ceo-eye-toggle:hover .eye-open,.ceo-eye-toggle:hover .eye-pupil,.ceo-eye-toggle:focus-visible .eye-open,.ceo-eye-toggle:focus-visible .eye-pupil,.ceo-eye-toggle:active .eye-open,.ceo-eye-toggle:active .eye-pupil{opacity:1;transform:scaleY(1)}.ceo-eye-toggle:hover .eye-closed,.ceo-eye-toggle:focus-visible .eye-closed,.ceo-eye-toggle:active .eye-closed{opacity:0}</style><style>.ceo-nav-layout-switch{display:inline-flex;align-items:center;gap:4px}.ceo-nav-layout-switch button{display:grid;place-items:center;min-width:30px;height:30px;padding:0 6px;border:1px solid var(--line);border-radius:8px;background:var(--surface);color:var(--muted);font-size:13px;font-weight:800;line-height:1;cursor:pointer}.ceo-nav-layout-switch button[aria-pressed="true"]{border-color:var(--primary);background:var(--soft);color:var(--primary)}.ceo-nav-layout-switch button:focus-visible{outline:3px solid rgb(29 78 216 / 28%);outline-offset:2px}.topbar.has-ceo-header-navigation{flex-wrap:wrap;gap:8px 12px;padding-bottom:0}.topbar .navigation.ceo-header-navigation{order:3;flex:1 0 100%;display:flex;flex-direction:row;align-items:center;gap:6px;position:static;top:auto;max-width:none;max-height:none;overflow-x:auto;overflow-y:hidden;padding:0 0 10px;border-right:0;border-bottom:1px solid var(--line);background:transparent}.topbar .ceo-header-navigation .navigation-link{flex:0 0 auto}@media(max-width:760px){.topbar.has-ceo-header-navigation{gap:8px 6px}.topbar .navigation.ceo-header-navigation{width:100%;flex-basis:100%}.ceo-nav-layout-switch{gap:2px}.ceo-nav-layout-switch button{min-width:26px;height:28px;padding:0 5px}}</style><style>@media(max-width:760px){.topbar{flex-wrap:wrap;gap:8px 0;padding:8px 0}.topbar .brand{flex:0 0 100%}.topbar .account-area{width:100%;justify-content:flex-end;gap:6px;flex-wrap:wrap}}</style><style>.topbar.has-ceo-header-navigation{flex-wrap:nowrap;align-items:center;gap:12px;min-height:76px;padding:0;background:#0b1f4d;border-bottom-color:#0b1f4d}.topbar.has-ceo-header-navigation .brand{flex:0 0 auto;gap:8px;color:#fff;letter-spacing:0}.topbar.has-ceo-header-navigation .brand small{color:#cbd5e1}.topbar.has-ceo-header-navigation .brand-mark{width:32px;height:32px;border-radius:6px;background:#2563eb;color:#fff}.topbar .navigation.ceo-header-navigation{order:1;align-self:center;align-items:center;flex:1 1 auto;width:auto;min-width:0;justify-content:flex-start;gap:4px;overflow-x:auto;padding:0;border:0;background:transparent}.topbar.has-ceo-header-navigation .account-area{order:2;flex:0 0 auto;margin-left:auto;gap:8px;color:#dbeafe;font-size:12px;white-space:nowrap}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link{padding:5px 7px;border:0;border-radius:4px;background:transparent;color:#e2e8f0;font-size:11px;font-weight:700;white-space:nowrap}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:hover,.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:focus-visible{background:rgb(255 255 255 / 12%);color:#fff}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link.active{border-radius:0;background:transparent;color:#fff;box-shadow:inset 0 -2px #60a5fa}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{gap:3px}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{min-width:28px;height:28px;border-color:rgb(255 255 255 / 25%);background:transparent;color:#f8fafc}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border-color:#2563eb;background:#2563eb;color:#fff}.topbar.has-ceo-header-navigation .button-quiet{min-height:32px;padding:5px 10px;border-color:rgb(255 255 255 / 28%);background:transparent;color:#fff}.topbar.has-ceo-header-navigation .button-quiet:hover{border-color:#2563eb;background:#2563eb;color:#fff}@media(max-width:760px){.topbar.has-ceo-header-navigation{flex-wrap:wrap;gap:8px 0;min-height:0;padding:8px 0 0}.topbar.has-ceo-header-navigation .brand{order:0;flex:0 0 100%;padding:0 12px}.topbar.has-ceo-header-navigation .account-area{order:2;width:100%;flex:0 0 100%;justify-content:flex-end;flex-wrap:wrap;padding:0 12px}.topbar .navigation.ceo-header-navigation{order:3;width:100%;flex:0 0 100%;padding:0 12px 8px;border-bottom:1px solid rgb(255 255 255 / 18%)}}</style><style>.topbar.has-ceo-header-navigation .account-area{gap:10px}.topbar.has-ceo-header-navigation .account-area #ceo-user{color:#dbeafe;font-size:12px;line-height:1}.topbar.has-ceo-header-navigation .account-area .badge{padding:6px 10px;background:#dbeafe;color:#1e40af;line-height:1}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{gap:2px;padding:3px;border:1px solid rgb(255 255 255 / 20%);border-radius:9px;background:rgb(255 255 255 / 8%)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{width:30px;min-width:30px;height:28px;padding:0;border:0;border-radius:6px;background:transparent;color:#dbeafe;transition:background .15s ease,color .15s ease}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:hover{background:rgb(255 255 255 / 12%);color:#fff}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border:1px solid rgb(255 255 255 / 58%);background:transparent;color:#fff;box-shadow:none}.topbar.has-ceo-header-navigation .button-quiet{min-height:34px;padding:6px 12px;border-radius:8px;font-size:12px;font-weight:700;white-space:nowrap}.topbar.has-ceo-header-navigation .button-quiet:focus-visible,.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:focus-visible{outline:2px solid #93c5fd;outline-offset:2px}@media(max-width:760px){.topbar.has-ceo-header-navigation .account-area{gap:7px}}</style><style>.topbar.has-ceo-header-navigation{background:#fff;border-bottom-color:var(--line);color:var(--ink)}.topbar.has-ceo-header-navigation .brand{color:var(--ink)}.topbar.has-ceo-header-navigation .brand small{color:var(--muted)}.topbar.has-ceo-header-navigation .account-area,.topbar.has-ceo-header-navigation .account-area #ceo-user{color:var(--muted)}.topbar.has-ceo-header-navigation .account-area .badge{background:var(--soft);color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link{background:transparent;color:var(--ink)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:hover,.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:focus-visible{background:var(--canvas);color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link.active{border-radius:0;background:transparent;color:var(--primary);box-shadow:inset 0 -2px var(--primary)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{border-color:var(--line);background:var(--canvas)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{border-color:transparent;background:transparent;color:var(--muted)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:hover{background:#e8efff;color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border:1px solid var(--primary);background:transparent;color:var(--primary);box-shadow:none}.topbar.has-ceo-header-navigation .button-quiet{border-color:var(--line);background:#fff;color:var(--ink)}.topbar.has-ceo-header-navigation .button-quiet:hover{border-color:var(--primary);background:var(--soft);color:var(--primary)}.topbar .navigation.ceo-header-navigation{border-bottom-color:var(--line)}@media(max-width:760px){.topbar .navigation.ceo-header-navigation{border-bottom-color:var(--line)}}</style><style>.topbar.has-ceo-header-navigation{gap:20px}.topbar.has-ceo-header-navigation .brand{gap:12px}.topbar .navigation.ceo-header-navigation{gap:12px}.topbar.has-ceo-header-navigation .account-area{gap:12px}@media(max-width:760px){.topbar.has-ceo-header-navigation{gap:8px 0}.topbar .navigation.ceo-header-navigation{gap:8px}.topbar.has-ceo-header-navigation .account-area{gap:7px}}</style><style>body.ceo-nav-in-header #workspace{grid-template-columns:178px minmax(0,1fr);grid-template-areas:"header header" "nav main";column-gap:22px}.ceo-nav-placeholder{grid-area:nav;min-width:0}@media(max-width:760px){body.ceo-nav-in-header #workspace{grid-template-columns:1fr;grid-template-areas:"header" "main";column-gap:0}.ceo-nav-placeholder{display:none}}</style><style>.ceo-confirm-dialog{width:min(380px,calc(100vw - 32px));max-width:none;padding:22px;border:1px solid var(--line);border-radius:12px;background:var(--surface);color:var(--ink);box-shadow:0 24px 80px rgb(15 23 42 / 25%)}.ceo-confirm-dialog::backdrop{background:rgb(15 23 42 / 48%)}.ceo-confirm-dialog h2{margin:0 0 8px;font-size:18px}.ceo-confirm-dialog p{margin:0 0 18px;color:var(--muted);font-size:14px}.ceo-confirm-actions{display:flex;justify-content:flex-end;gap:8px}.ceo-confirm-actions .button{min-width:72px}</style><style>.topbar.has-ceo-header-navigation .brand,.topbar.has-ceo-header-navigation .brand>span,.topbar.has-ceo-header-navigation .account-area,.topbar.has-ceo-header-navigation .account-area>*,.topbar.has-ceo-header-navigation #ceo-user,.topbar.has-ceo-header-navigation .badge,.topbar.has-ceo-header-navigation .ceo-nav-layout-switch,.topbar.has-ceo-header-navigation #ceo-sign-out{flex-shrink:0}.topbar.has-ceo-header-navigation .brand,.topbar.has-ceo-header-navigation #ceo-user,.topbar.has-ceo-header-navigation #ceo-sign-out{white-space:nowrap}.topbar.has-ceo-header-navigation #ceo-sign-out{min-width:78px}.topbar .navigation.ceo-header-navigation{flex:1 1 0%;min-width:0;overflow-x:auto}</style><style>.topbar.has-ceo-header-navigation .brand{flex:0 0 auto;min-width:max-content;gap:12px;letter-spacing:.04em}.topbar.has-ceo-header-navigation .brand-mark{flex:0 0 40px;width:40px;height:40px;border-radius:12px}.topbar.has-ceo-header-navigation .brand>span:not(.brand-mark){flex:0 0 auto;white-space:nowrap}.topbar.has-ceo-header-navigation .account-area{flex:0 0 auto;gap:14px;font-size:14px}.topbar.has-ceo-header-navigation #ceo-user{font-size:14px}.topbar.has-ceo-header-navigation .badge{padding:8px 13px;font-size:12px}.topbar.has-ceo-header-navigation #ceo-sign-out{flex:0 0 auto;min-width:0;min-height:40px;padding:9px 14px;border-radius:9px;font-size:14px;line-height:normal}@media(max-width:760px){.topbar.has-ceo-header-navigation .brand{flex:0 0 100%;min-width:0}.topbar.has-ceo-header-navigation .account-area{flex:0 0 100%;width:100%;min-width:0;gap:7px}}</style><style>@media(min-width:761px){.topbar.has-ceo-header-navigation{display:grid;grid-template-columns:max-content minmax(0,1fr) max-content;grid-template-areas:"brand navigation account";align-items:center;gap:0 20px}.topbar.has-ceo-header-navigation .brand{grid-area:brand}.topbar .navigation.ceo-header-navigation{grid-area:navigation;order:0;justify-self:stretch;flex:none;width:100%;min-width:0}.topbar.has-ceo-header-navigation .account-area{grid-area:account;order:0;justify-self:end;flex:0 0 max-content;width:max-content;margin-left:0}}</style></head>
<body><div class="shell"><header class="topbar"><a class="brand" href="{{ $assetPrefix }}index"><span class="brand-mark">IBS</span><span>IBS-RIDES<small>Administration portal</small></span></a><div class="account-area"><span id="ceo-user">Loading account…</span><span class="badge">CEO</span><div class="ceo-nav-layout-switch" role="group" aria-label="Navigation layout"><button type="button" data-nav-layout="sidebar" aria-label="Show navigation in sidebar" title="Sidebar navigation" aria-pressed="true">II</button><button type="button" data-nav-layout="header" aria-label="Show navigation in header" title="Header navigation" aria-pressed="false">=</button></div><button class="button button-quiet" id="ceo-sign-out" type="button">Sign out</button></div></header>
<main id="workspace"><section class="welcome-row"><div><p class="eyebrow">CEO portal</p><h1>Transactions</h1></div></section><nav class="navigation" aria-label="CEO pages"><a class="navigation-link" href="../CEO/dashboard">Dashboard</a><a class="navigation-link" href="../CEO/accounts">Accounts</a><a class="navigation-link" href="../CEO/reports">Reports</a><a class="navigation-link" href="../CEO/top-up">Top-up</a><a class="navigation-link active" href="../CEO/transactions">Transactions</a></nav><section id="ceo-content" class="module-content"><p class="empty">Loading top-up requests…</p></section></main></div><a class="ceo-eye-toggle" href="../CEO/setter" aria-label="Open Setter" title="Open Setter"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path class="eye-open" d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7-10-7-10-7Z"/><circle class="eye-pupil" cx="12" cy="12" r="3"/><path class="eye-closed" d="M3 12c2.2 2.5 5.2 3.8 9 3.8s6.8-1.3 9-3.8"/></svg></a><div class="ceo-toast" id="ceo-toast" role="status" hidden></div>
<style>
.transaction-dialog{width:min(480px,calc(100vw - 32px));max-width:none;padding:0;border:1px solid var(--line);border-radius:16px;background:var(--surface);color:var(--ink);box-shadow:0 24px 80px rgb(15 23 42 / 25%)}
.transaction-dialog::backdrop{background:rgb(10 25 23 / 58%)}
.transaction-dialog-form{margin:0;padding:22px}
.transaction-dialog-header{display:flex;align-items:flex-start;justify-content:space-between;gap:16px;margin-bottom:14px}
.transaction-dialog-header h2{margin:0;font-size:20px}
.transaction-dialog-context{margin:0 0 16px;padding:12px 14px;border:1px solid var(--line);border-radius:10px;background:var(--canvas);color:var(--muted);font-size:13px;line-height:1.6}
.transaction-dialog-context strong{color:var(--ink)}
.transaction-dialog-field{display:grid;gap:7px;margin:0 0 16px;color:var(--muted);font-size:13px;font-weight:700}
.transaction-dialog-field input,.transaction-dialog-field textarea{font:inherit}
.transaction-confirm{display:flex;align-items:flex-start;gap:9px;margin:0 0 16px;color:var(--ink);font-size:13px;font-weight:650}
.transaction-confirm input{width:auto;accent-color:var(--danger)}
.transaction-dialog-actions{display:flex;justify-content:flex-end;gap:8px;margin-top:18px}
.transaction-dialog-actions .button{min-width:92px}
.transaction-dialog-actions .button-danger-solid{border-color:var(--danger);background:var(--danger);color:#fff}
.transaction-dialog-actions .button-danger-solid:hover{filter:brightness(.92)}
.transaction-account-meta{display:flex;align-items:center;gap:8px;flex-wrap:wrap;margin-top:8px}
.transaction-account-type{display:inline-flex;align-items:center;padding:3px 8px;border:1px solid #b8d7d1;border-radius:999px;background:#eaf5f2;color:#14514b;font-size:12px;font-weight:750}
.transaction-account-cell{display:grid;gap:4px}
.transaction-account-cell .transaction-account-type{width:max-content}
.transaction-location-label{color:var(--ink);font-weight:650}
.transaction-receipt{display:grid;gap:0;margin:0 0 16px;padding:12px 14px;border:1px solid var(--line);border-radius:10px;background:var(--canvas);font-size:13px}
.transaction-receipt-heading{display:flex;align-items:center;justify-content:space-between;gap:12px;margin-bottom:8px;color:var(--ink);font-weight:800}
.transaction-receipt-row{display:flex;justify-content:space-between;gap:16px;padding:5px 0;color:var(--muted)}
.transaction-receipt-row span:last-child{text-align:right;color:var(--ink);font-weight:650;overflow-wrap:anywhere}
.transaction-receipt-row.transaction-receipt-total{margin-top:5px;padding-top:10px;border-top:1px solid var(--line);font-size:15px}
.transaction-receipt-location{color:var(--primary)!important}
.transaction-receipt .transaction-account-type{margin:2px 0 8px}
.dashboard-metrics{grid-template-columns:repeat(auto-fit,minmax(180px,1fr))}
.amount-cell{display:grid;gap:2px}.amount-reversed{color:var(--danger);font-size:12px;font-weight:700;white-space:nowrap}
/* View switcher: Date / Month / Year */
.view-toolbar{display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap;margin:0 0 16px}
.view-switch{display:inline-flex;gap:6px;padding:4px;border:1px solid var(--line);border-radius:10px;background:#fff}
.view-tab{padding:7px 14px;border:0;border-radius:7px;background:transparent;color:var(--muted);font:inherit;font-size:13px;font-weight:700;white-space:nowrap;cursor:pointer}
.view-tab:hover{background:var(--canvas)}
.view-tab.active,.view-tab.active:hover{background:var(--primary);color:#fff}
.view-filters{display:flex;align-items:center;gap:10px;flex-wrap:wrap}
.view-date-field{display:flex;align-items:center;gap:8px;color:var(--muted);font-size:13px;font-weight:700}
.view-date-field input{width:auto;font:inherit}
.filter-chip{display:inline-flex;align-items:center;gap:8px;padding:5px 6px 5px 12px;border:1px solid #b8d7d1;border-radius:999px;background:#eaf5f2;color:#14514b;font-size:12px;font-weight:750}
.filter-chip-clear{padding:3px 9px;border:0;border-radius:999px;background:#fff;color:#14514b;font:inherit;font-size:12px;font-weight:750;cursor:pointer}
/* Proof trigger: stays one compact line inside the table cell */
.proof-trigger{width:auto;min-height:0;padding:6px 12px;line-height:1.2;font-size:13px;white-space:nowrap}
/* Proof modal */
.proof-dialog{width:min(820px,calc(100vw - 32px));overflow:hidden}
.proof-shell{display:flex;flex-direction:column;max-height:calc(100vh - 48px)}
.proof-header{display:flex;align-items:flex-start;justify-content:space-between;gap:16px;padding:18px 22px;border-bottom:1px solid var(--line)}
.proof-title h2{margin:0;font-size:19px}
.proof-title p{margin:4px 0 0;color:var(--muted);font-size:13px;overflow-wrap:anywhere}
.proof-close{display:grid;flex:0 0 auto;place-items:center;width:36px;height:36px;padding:0;border:1px solid var(--line);border-radius:50%;background:var(--surface);color:var(--ink);font-size:22px;line-height:1;cursor:pointer;transition:background .15s}
.proof-close:hover,.proof-close:focus-visible{background:var(--canvas)}
.proof-meta{display:grid;grid-template-columns:repeat(auto-fit,minmax(130px,1fr));gap:12px;margin:0;padding:14px 22px;border-bottom:1px solid var(--line);background:var(--canvas)}
.proof-meta-item{display:grid;gap:3px;min-width:0}
.proof-meta-item span:first-child{color:var(--muted);font-size:11px;font-weight:750;letter-spacing:.04em;text-transform:uppercase}
.proof-meta-item span:last-child{color:var(--ink);font-size:14px;font-weight:700;overflow-wrap:anywhere}
.proof-stage{position:relative;display:grid;place-items:center;min-height:260px;max-height:60vh;overflow:auto;padding:16px;background:#0f1b19}
.proof-stage img{display:block;max-width:100%;max-height:calc(60vh - 32px);border-radius:8px;box-shadow:0 8px 28px rgb(0 0 0 / 40%);cursor:zoom-in}
.proof-stage img.zoomed{max-width:none;max-height:none;cursor:zoom-out}
.proof-stage iframe{display:block;width:100%;height:60vh;border:0;border-radius:8px;background:#fff}
.proof-spinner{width:34px;height:34px;border:3px solid rgb(255 255 255 / 25%);border-top-color:#fff;border-radius:50%;animation:proof-spin .8s linear infinite}
@keyframes proof-spin{to{transform:rotate(360deg)}}
.proof-message{margin:0;color:#d6e5e1;font-size:13px;text-align:center}
.proof-footer{display:flex;align-items:center;justify-content:space-between;gap:12px;padding:14px 22px;border-top:1px solid var(--line)}
.proof-hint{color:var(--muted);font-size:12px}
.proof-footer-actions{display:flex;gap:8px;margin-left:auto}
.proof-footer-actions .button{display:inline-flex;align-items:center;justify-content:center;text-decoration:none;white-space:nowrap}
@media(max-width:520px){.proof-footer{flex-direction:column;align-items:stretch}.proof-footer-actions{flex-direction:column-reverse;margin-left:0}.proof-hint{text-align:center}}
@media(max-width:520px){.transaction-dialog-actions{flex-direction:column-reverse}.transaction-dialog-actions .button{width:100%}}
</style>
<script nonce="{{ request()->attributes->get('cspNonce') }}">
(()=>{'use strict';const tokenKey='ibs-token',token=sessionStorage.getItem(tokenKey),adminRoot=new URL('../',window.location.href),apiRoot=new URL('../api/',adminRoot),content=document.getElementById('ceo-content'),toast=document.getElementById('ceo-toast'),placeLookups=new Map();let timer;
function msg(text,error=false){toast.textContent=text;toast.classList.toggle('error',error);toast.hidden=false;clearTimeout(timer);timer=setTimeout(()=>toast.hidden=true,6000)}
async function request(path,options={}){const h=new Headers(options.headers||{});h.set('Accept','application/json');if(token)h.set('Authorization',`Bearer ${token}`);if(options.body&&!(options.body instanceof FormData)){h.set('Content-Type','application/json');options.body=JSON.stringify(options.body)}const r=await fetch(new URL(path,apiRoot),{...options,headers:h});let d;try{d=await r.json()}catch{throw new Error(`Unreadable server response (${r.status}).`)}if(!r.ok)throw new Error(d.message||d.error||`Request failed (${r.status}).`);return d}
function el(tag,text,className){const n=document.createElement(tag);if(text!==undefined)n.textContent=String(text);if(className)n.className=className;return n}function metric(title,value){const n=el('section',undefined,'card metric-card');n.append(el('strong',value),el('span',title));return n}function card(title,body){const s=el('section',undefined,'card');s.append(el('h3',title));if(body)s.append(body);return s}
function table(headers,rows){const wrap=el('div',undefined,'table-wrap'),t=document.createElement('table'),head=document.createElement('thead'),hr=document.createElement('tr');headers.forEach(h=>hr.append(el('th',h)));head.append(hr);const body=document.createElement('tbody');if(!rows.length){const tr=document.createElement('tr'),td=el('td','No records found.');td.colSpan=headers.length;tr.append(td);body.append(tr)}else rows.forEach(vs=>{const tr=document.createElement('tr');vs.forEach(v=>{const td=document.createElement('td');if(v instanceof Node)td.append(v);else td.textContent=v===null||v===undefined||v===''?'—':String(v);tr.append(td)});body.append(tr)});t.append(head,body);wrap.append(t);return wrap}
function action(label,callback,className='button button-soft'){const b=el('button',label,className);b.type='button';b.addEventListener('click',async()=>{b.disabled=true;try{await callback(b)}catch(e){msg(e.message,true)}finally{b.disabled=false}});return b}
function closeDialog(dialog,invoker){dialog.close();if(invoker instanceof HTMLElement){invoker.disabled=false;invoker.focus()}}
function accountTypeBadge(row){return el('span',row.account_type||'Unknown account type','transaction-account-type')}
function receiptRow(label,value,className=''){
const rowElement=el('div',undefined,`transaction-receipt-row ${className}`.trim());
rowElement.append(el('span',label),el('span',value));return rowElement
}
function formatTransactionTime(value){
if(!value)return '—';
const timestamp=new Date(`${String(value).replace(' ','T')}Z`);
if(Number.isNaN(timestamp.getTime()))return value;
return new Intl.DateTimeFormat('en-PH',{timeZone:'Asia/Manila',day:'numeric',month:'long',year:'numeric',hour:'numeric',minute:'2-digit'}).format(timestamp)
}
function topupReceipt(row){
const receipt=el('div',undefined,'transaction-receipt');
const heading=el('div',undefined,'transaction-receipt-heading');heading.append(el('span','Top-up receipt'),el('span',row.status,'badge'));receipt.append(heading);
receipt.append(accountTypeBadge(row));
receipt.append(
receiptRow('Order ID',row.reference),
receiptRow('Nickname',row.nickname),
receiptRow('Account ID',`#${row.user_id}`),
receiptRow('Email',row.email),
receiptRow('Item Name','Points top-up'),
receiptRow('Status',row.status),
receiptRow('Amount sent',`₱${row.amount}`),
receiptRow('Top-up deduction',`${row.points_deducted||'0.00'} pts`),
receiptRow('Transaction time',formatTransactionTime(row.created_at)),
receiptRow('Payment method',row.channel_name),
receiptRow('Send to',row.channel_account_number),
receiptRow('Current location',row.has_current_location?'Loading place…':'Not shared','transaction-receipt-location'),
receiptRow('Total',`₱${row.amount}`,'transaction-receipt-total')
);
return receipt
}
async function loadCurrentLocation(userId,label,showErrors=false){
const key=String(userId);
if(!placeLookups.has(key)){
placeLookups.set(key,request(`admin/topup/location.php?user_id=${encodeURIComponent(key)}`).then(result=>result.label||'Place unavailable').catch(error=>{placeLookups.delete(key);throw error}))
}
try{
label.textContent=await placeLookups.get(key);
}catch(error){
label.textContent='Place unavailable';
if(showErrors)msg(`Could not load the current place. ${error.message}`,true)
}
}
const locationObserver=typeof IntersectionObserver==='undefined'?null:new IntersectionObserver(entries=>entries.forEach(entry=>{if(entry.isIntersecting){locationObserver.unobserve(entry.target);loadCurrentLocation(entry.target.dataset.userId,entry.target)}}),{rootMargin:'120px'});
function topupAccountCell(row){const cell=el('div',undefined,'transaction-account-cell');cell.append(el('span',`${row.nickname} · ${row.email}`),accountTypeBadge(row));return cell}
function openProofDialog(row,invoker){return new Promise(resolve=>{
const proofUrl=new URL(row.proof_path,apiRoot).toString(),isPdf=/\.pdf($|[?#])/i.test(String(row.proof_path));
const dialog=el('dialog',undefined,'transaction-dialog proof-dialog');dialog.setAttribute('aria-labelledby','transaction-proof-title');
const shell=el('div',undefined,'proof-shell');
const header=el('div',undefined,'proof-header'),title=el('div',undefined,'proof-title'),heading=el('h2','Payment proof');heading.id='transaction-proof-title';title.append(heading,el('p',row.reference));
const closeX=el('button','×','proof-close');closeX.type='button';closeX.setAttribute('aria-label','Close proof');header.append(title,closeX);
const meta=el('div',undefined,'proof-meta');
[['Account',row.nickname],['Amount',`₱${row.amount}`],['Channel',row.channel_name],['Status',row.status]].forEach(([label,value])=>{const item=el('div',undefined,'proof-meta-item');item.append(el('span',label),el('span',value||'—'));meta.append(item)});
const stage=el('div',undefined,'proof-stage');stage.append(el('div',undefined,'proof-spinner'));
if(isPdf){const frame=document.createElement('iframe');frame.title=`Payment proof for ${row.reference}`;frame.addEventListener('load',()=>stage.replaceChildren(frame),{once:true});frame.style.display='none';stage.append(frame);frame.src=proofUrl}
else{const img=document.createElement('img');img.alt=`Payment proof for ${row.reference}`;img.addEventListener('load',()=>stage.replaceChildren(img),{once:true});img.addEventListener('error',()=>stage.replaceChildren(el('p','The proof could not be displayed. Try opening it in a new tab.','proof-message')),{once:true});img.addEventListener('click',()=>img.classList.toggle('zoomed'));img.src=proofUrl}
const footer=el('div',undefined,'proof-footer');footer.append(el('span',isPdf?'':'Click the image to zoom in or out.','proof-hint'));
const actions=el('div',undefined,'proof-footer-actions'),openLink=el('a','Open in new tab','button button-soft'),closeBtn=el('button','Close','button button-primary');openLink.href=proofUrl;openLink.target='_blank';openLink.rel='noopener noreferrer';closeBtn.type='button';actions.append(openLink,closeBtn);footer.append(actions);
shell.append(header,meta,stage,footer);dialog.append(shell);document.body.append(dialog);
closeX.addEventListener('click',()=>dialog.close());closeBtn.addEventListener('click',()=>dialog.close());
dialog.addEventListener('click',event=>{if(event.target===dialog)dialog.close()});
dialog.addEventListener('close',()=>{dialog.remove();if(invoker instanceof HTMLElement)invoker.focus();resolve()});
dialog.showModal();closeBtn.focus()
})}
function openCompleteDialog(row,invoker){return new Promise(resolve=>{
const dialog=el('dialog',undefined,'transaction-dialog');dialog.setAttribute('aria-labelledby','transaction-complete-title');dialog.setAttribute('aria-describedby','transaction-complete-context');
const form=el('form',undefined,'transaction-dialog-form');form.noValidate=false;
const header=el('div',undefined,'transaction-dialog-header'),heading=el('h2','Complete top-up','');heading.id='transaction-complete-title';header.append(heading);
const context=el('div');context.id='transaction-complete-context';const receipt=topupReceipt(row);context.append(receipt);const locationLabel=receipt.querySelector('.transaction-receipt-location span:last-child');if(Number(row.has_current_location))loadCurrentLocation(row.user_id,locationLabel,true);
const field=el('label',undefined,'transaction-dialog-field');field.append(document.createTextNode('Points awarded'));const input=el('input');input.type='number';input.name='amount';input.required=true;input.min='0.01';input.step='0.01';input.inputMode='decimal';input.value=String(row.points_awarded||row.amount);input.setAttribute('aria-describedby','transaction-complete-help');field.append(input,el('span','Enter the positive points amount to credit.','muted'));field.querySelector('.muted').id='transaction-complete-help';
const actions=el('div',undefined,'transaction-dialog-actions'),cancel=el('button','Cancel','button button-quiet'),submit=el('button','Complete','button button-primary');cancel.type='button';submit.type='submit';actions.append(cancel,submit);form.append(header,context,field,actions);dialog.append(form);document.body.append(dialog);
let settled=false;const finish=()=>{if(settled)return;settled=true;closeDialog(dialog,invoker);dialog.addEventListener('close',()=>{dialog.remove();resolve()}, {once:true})};
cancel.addEventListener('click',finish);
dialog.addEventListener('cancel',event=>{event.preventDefault();finish()});
dialog.addEventListener('close',()=>{if(!settled){settled=true;dialog.remove();resolve()}});
form.addEventListener('submit',async event=>{event.preventDefault();if(!form.reportValidity())return;submit.disabled=true;cancel.disabled=true;try{const response=await request('admin/topup/decide.php',{method:'POST',body:{request_id:Number(row.id),decision:'complete',amount:input.value}});settled=true;closeDialog(dialog,invoker);dialog.addEventListener('close',()=>{dialog.remove();resolve()}, {once:true});msg(`Top-up completed. ${response.request.points_amount} points credited.`);await load()}catch(e){msg(e.message,true);submit.disabled=false;cancel.disabled=false;settled=false}});
dialog.showModal();input.focus();input.select()
})}
function openRevertDialog(row,invoker){return new Promise(resolve=>{
const dialog=el('dialog',undefined,'transaction-dialog');dialog.setAttribute('aria-labelledby','transaction-revert-title');dialog.setAttribute('aria-describedby','transaction-revert-context');
const form=el('form',undefined,'transaction-dialog-form');
const header=el('div',undefined,'transaction-dialog-header'),heading=el('h2','Reverse top-up points','');heading.id='transaction-revert-title';header.append(heading);
const context=el('div');context.id='transaction-revert-context';const receipt=topupReceipt(row);context.append(receipt);const locationLabel=receipt.querySelector('.transaction-receipt-location span:last-child');if(Number(row.has_current_location))loadCurrentLocation(row.user_id,locationLabel,true);
context.append(el('p',`This will debit ${row.points_amount} points from this account.`,'transaction-dialog-context'));
const confirm=el('label',undefined,'transaction-confirm'),checkbox=document.createElement('input');checkbox.type='checkbox';checkbox.required=true;confirm.append(checkbox,document.createTextNode(`I confirm reversing the points for ${row.reference}.`));
const field=el('label',undefined,'transaction-dialog-field');field.append(document.createTextNode('Reason (optional)'));const reason=el('textarea');reason.name='note';reason.rows=3;reason.maxLength=255;reason.value='Reverted by administrator';reason.setAttribute('aria-describedby','transaction-revert-help');field.append(reason,el('span','Maximum 255 characters.','muted'));field.querySelector('.muted').id='transaction-revert-help';
const actions=el('div',undefined,'transaction-dialog-actions'),cancel=el('button','Cancel','button button-quiet'),submit=el('button','Reverse points','button button-danger-solid');cancel.type='button';submit.type='submit';actions.append(cancel,submit);form.append(header,context,confirm,field,actions);dialog.append(form);document.body.append(dialog);
let settled=false;const finish=()=>{if(settled)return;settled=true;closeDialog(dialog,invoker);dialog.addEventListener('close',()=>{dialog.remove();resolve()}, {once:true})};
cancel.addEventListener('click',finish);
dialog.addEventListener('cancel',event=>{event.preventDefault();finish()});
dialog.addEventListener('close',()=>{if(!settled){settled=true;dialog.remove();resolve()}});
form.addEventListener('submit',async event=>{event.preventDefault();if(!form.reportValidity())return;submit.disabled=true;cancel.disabled=true;try{const response=await request('admin/points/revert.php',{method:'POST',body:{transaction_id:Number(row.point_transaction_id),note:reason.value}});settled=true;closeDialog(dialog,invoker);dialog.addEventListener('close',()=>{dialog.remove();resolve()}, {once:true});msg(`Top-up points reversed. New balance: ${response.balance}.`);await load()}catch(e){msg(e.message,true);submit.disabled=false;cancel.disabled=false;settled=false}});
dialog.showModal();checkbox.focus()
})}
function openRejectDialog(row,invoker){return new Promise(resolve=>{
const dialog=el('dialog',undefined,'transaction-dialog');dialog.setAttribute('aria-labelledby','transaction-reject-title');dialog.setAttribute('aria-describedby','transaction-reject-context');
const form=el('form',undefined,'transaction-dialog-form');
const header=el('div',undefined,'transaction-dialog-header'),heading=el('h2','Reject top-up','');heading.id='transaction-reject-title';header.append(heading);
const context=el('div');context.id='transaction-reject-context';const receipt=topupReceipt(row);context.append(receipt);const locationLabel=receipt.querySelector('.transaction-receipt-location span:last-child');if(Number(row.has_current_location))loadCurrentLocation(row.user_id,locationLabel,true);
const confirm=el('label',undefined,'transaction-confirm'),checkbox=document.createElement('input');checkbox.type='checkbox';checkbox.required=true;confirm.append(checkbox,document.createTextNode(`I confirm rejection of ${row.reference}.`));
const field=el('label',undefined,'transaction-dialog-field');field.append(document.createTextNode('Reason (optional)'));const reason=el('textarea');reason.name='note';reason.rows=3;reason.maxLength=255;reason.value='Rejected by administrator';reason.setAttribute('aria-describedby','transaction-reject-help');field.append(reason,el('span','Maximum 255 characters.','muted'));field.querySelector('.muted').id='transaction-reject-help';
const actions=el('div',undefined,'transaction-dialog-actions'),cancel=el('button','Cancel','button button-quiet'),submit=el('button','Reject','button button-danger-solid');cancel.type='button';submit.type='submit';actions.append(cancel,submit);form.append(header,context,confirm,field,actions);dialog.append(form);document.body.append(dialog);
let settled=false;const finish=()=>{if(settled)return;settled=true;closeDialog(dialog,invoker);dialog.addEventListener('close',()=>{dialog.remove();resolve()}, {once:true})};
cancel.addEventListener('click',finish);
dialog.addEventListener('cancel',event=>{event.preventDefault();finish()});
dialog.addEventListener('close',()=>{if(!settled){settled=true;dialog.remove();resolve()}});
form.addEventListener('submit',async event=>{event.preventDefault();if(!form.reportValidity())return;submit.disabled=true;cancel.disabled=true;try{await request('admin/topup/decide.php',{method:'POST',body:{request_id:Number(row.id),decision:'reject',note:reason.value}});settled=true;closeDialog(dialog,invoker);dialog.addEventListener('close',()=>{dialog.remove();resolve()}, {once:true});msg('Top-up rejected.');await load()}catch(e){msg(e.message,true);submit.disabled=false;cancel.disabled=false;settled=false}});
dialog.showModal();checkbox.focus()
})}
const views=['Date','Month','Year'],periodPattern=/^\d{4}(-\d{2}(-\d{2})?)?$/,state={view:'Date',period:''};let allRows=[];
(()=>{const params=new URLSearchParams(window.location.search),view=params.get('view'),period=params.get('period')||'';if(views.includes(view))state.view=view;if(state.view!=='Year'&&periodPattern.test(period))state.period=period})();
function syncUrl(){const url=new URL(window.location.href);url.searchParams.set('view',state.view);if(state.period)url.searchParams.set('period',state.period);else url.searchParams.delete('period');window.history.replaceState(null,'',url)}
function setView(view,period=''){state.view=view;state.period=period;syncUrl();render()}
const dayKey=row=>String(row.created_at||'').slice(0,10);
const money=value=>Number(value||0).toLocaleString('en-PH',{minimumFractionDigits:2,maximumFractionDigits:2});
function periodLabel(key){
let date,options;
if(/^\d{4}$/.test(key))return key;
if(/^\d{4}-\d{2}$/.test(key)){date=new Date(`${key}-01T00:00:00Z`);options={month:'long',year:'numeric'}}
else if(/^\d{4}-\d{2}-\d{2}$/.test(key)){date=new Date(`${key}T00:00:00Z`);options={day:'numeric',month:'long',year:'numeric'}}
else return 'Unknown date';
return Number.isNaN(date.getTime())?key:new Intl.DateTimeFormat('en-PH',{timeZone:'UTC',...options}).format(date)
}
function viewToolbar(){
const bar=el('div',undefined,'view-toolbar'),tabs=el('div',undefined,'view-switch');tabs.setAttribute('role','group');tabs.setAttribute('aria-label','Transaction views');
views.forEach(view=>{const tab=el('button',`${view} View`,`view-tab${view===state.view?' active':''}`);tab.type='button';tab.setAttribute('aria-pressed',String(view===state.view));tab.addEventListener('click',()=>setView(view));tabs.append(tab)});
const filters=el('div',undefined,'view-filters');
if(state.view==='Date'){const label=el('label',undefined,'view-date-field'),input=document.createElement('input');label.append(document.createTextNode('Date'));input.type='date';input.value=state.period.length===10?state.period:'';input.addEventListener('change',()=>{state.period=input.value;syncUrl();render()});label.append(input);filters.append(label)}
if(state.period){const chip=el('span',undefined,'filter-chip'),clear=el('button','Clear','filter-chip-clear');chip.append(document.createTextNode(`Showing ${periodLabel(state.period)}`));clear.type='button';clear.addEventListener('click',()=>setView(state.view));chip.append(clear);filters.append(chip)}
bar.append(tabs,filters);return bar
}
function detailRows(rows){return rows.map(row=>{const actions=el('div',undefined,'row-actions');if(row.status==='Pending'){actions.append(action('Complete',invoker=>openCompleteDialog(row,invoker),'button button-primary'));actions.append(action('Reject',invoker=>openRejectDialog(row,invoker),'button button-danger'))}else if(row.status==='Completed'&&row.point_transaction_id&&!Number(row.points_reverted)){actions.append(action('Reverse points',invoker=>openRevertDialog(row,invoker),'button button-danger'))}else if(row.status==='Completed'&&Number(row.points_reverted)){actions.append(el('span','Reversed','badge'))}const proof=row.proof_path?action('View proof',invoker=>openProofDialog(row,invoker),'button button-soft proof-trigger'):'—';return[row.reference,topupAccountCell(row),rowAmountCell(row),row.points_amount??'—',row.channel_name,proof,row.status,row.created_at,actions]})}
const blankTotals=()=>({requests:0,pending:0,completed:0,reversed:0,rejected:0,gross:0,reversedAmount:0,points:0});
function tally(t,row){
t.requests++;const amount=Number(row.amount||0);
if(row.status==='Pending')t.pending++;
else if(row.status==='Rejected')t.rejected++;
else if(row.status==='Completed'){t.gross+=amount;if(Number(row.points_reverted)){t.reversed++;t.reversedAmount+=amount}else{t.completed++;t.points+=Number(row.points_amount||0)}}
}
const netAmount=t=>t.gross-t.reversedAmount;
function amountCell(amount,reversed,bold=false){const cell=el('div',undefined,'amount-cell');cell.append(bold?el('strong',`₱${money(amount)}`):el('span',`₱${money(amount)}`));if(reversed>0)cell.append(el('small',`₱${money(reversed)} reversed`,'amount-reversed'));return cell}
function rowAmountCell(row){const reversed=row.status==='Completed'&&Number(row.points_reverted);const cell=el('div',undefined,'amount-cell');cell.append(el('span',row.amount));if(reversed)cell.append(el('small','Reversed','amount-reversed'));return cell}
function summaryTable(rows,view){
const length=view==='Month'?7:4,groups=new Map(),total=blankTotals();
rows.forEach(row=>{const key=dayKey(row).slice(0,length)||'Unknown',g=groups.get(key)||blankTotals();tally(g,row);tally(total,row);groups.set(key,g)});
const line=(label,g,drill,bold=false)=>{const text=v=>bold?el('strong',v):v;return[text(label),text(g.requests),text(g.pending),text(g.completed),text(g.reversed),text(g.rejected),amountCell(g.gross,g.reversedAmount,bold),text(`₱${money(g.reversedAmount)}`),text(`₱${money(netAmount(g))}`),text(money(g.points)),drill]};
const body=[...groups.entries()].sort((a,b)=>b[0].localeCompare(a[0])).map(([key,g])=>line(periodLabel(key),g,key.length===length?action(view==='Month'?'View days':'View months',()=>setView(view==='Month'?'Date':'Month',key)):'—'));
if(body.length)body.push(line('Total',total,'—',true));
return table([view==='Month'?'Month':'Year','Requests','Pending','Completed','Reversed','Rejected','Completed amount','Reversed amount','Net total','Net points credited','Details'],body)
}
function render(){
const rows=state.period?allRows.filter(row=>dayKey(row).startsWith(state.period)):allRows,totals=blankTotals(),counts=el('div',undefined,'dashboard-metrics');
rows.forEach(row=>tally(totals,row));
counts.append(metric('Waiting for review',totals.pending),metric('Completed',totals.completed),metric(`Reversed · ₱${money(totals.reversedAmount)}`,totals.reversed),metric('Rejected',totals.rejected),metric(`Net total · ₱${money(totals.gross)} − ₱${money(totals.reversedAmount)} reversed`,`₱${money(netAmount(totals))}`));
const titles={Date:'Top-up requests',Month:'Monthly summary',Year:'Yearly summary'};
const body=state.view==='Date'?table(['Reference','Account','Amount','Points credited','Receive account','Proof','Status','Sent at','Actions'],detailRows(rows)):summaryTable(rows,state.view);
content.replaceChildren(viewToolbar(),counts,card(titles[state.view],body))
}
async function load(){const result=await request('admin/topup/requests.php');allRows=result.requests;render()}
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