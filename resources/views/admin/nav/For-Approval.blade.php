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
        .approval-nav-link { display: block; text-decoration: none; }
        .approval-nav-link[aria-current="page"] { border-color: var(--primary); background: var(--primary); color: #fff; }
        .approval-heading { display: flex; flex-wrap: wrap; align-items: end; justify-content: space-between; gap: 16px; }
        .approval-heading p { max-width: 620px; margin: 10px 0 0; color: var(--muted); line-height: 1.55; }
        .approval-count { color: var(--primary); font-weight: 800; }
        .module-content { grid-area: main; display: grid; gap: 10px; min-width: 0; padding: 12px 0 8px; }
        .module-content > .card { padding: 16px 14px; border: 1px solid #eef2f6; border-radius: 10px; background: #fff; box-shadow: 0 4px 20px rgb(226 232 240 / 45%), 0 1px 4px rgb(241 245 249 / 80%); }
        #workspace .welcome-row { margin-bottom: 0; }
        .approval-card-head { display: flex; flex-wrap: wrap; align-items: baseline; gap: 2px 12px; margin: 0 0 2px; }
        .approval-card-head h2 { margin: 0; color: #1e296b; font-size: 16px; font-weight: 800; }
        .approval-card-head p { margin: 0; font-size: 12.5px; color: var(--muted); }

        /* Let the table scroll sideways inside the card instead of stretching the page */
        #workspace > *, .module-content, .module-content > .card { min-width: 0; }

        /* Stat tiles + CEO-style grid toolbar */
        .approval-toolbar { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 10px 16px; margin: 0; }
        .approval-tiles { display: flex; flex-wrap: wrap; gap: 10px; }
        .approval-tile { display: grid; place-items: center; align-content: center; width: 148px; height: 46px; border: 1px solid rgb(0 0 0 / 5%); border-radius: 6px; color: var(--ink); margin: 0; font: inherit; text-align: center; }
        .approval-tile strong { font-size: 15px; line-height: 1.2; }
        .approval-tile span { font-size: 12px; font-weight: 700; }
        .approval-tile.verify { background: linear-gradient(135deg, #d8f4f8 0%, #84f2bd 100%); }
        .approval-tile.decline { background: linear-gradient(135deg, #e2e9f6 0%, #f98f8f 100%); }
        .approval-filters { display: flex; flex-wrap: wrap; align-items: center; gap: 12px; margin-left: auto; }
        .approval-filters label { display: flex; align-items: center; gap: 8px; color: #151515; font-weight: 700; font-size: 13px; }
        .approval-filters select { min-width: 72px; width: auto; padding: 6px 10px; border: 1px solid #d1d5db; border-bottom-color: #8a8d90; border-radius: 2px; background: #fff; color: #151515; font: inherit; font-size: 13px; }
        .approval-filters #approval-region { min-width: 170px; }
        .approval-filters select:focus { outline: none; border-bottom: 2px solid #0066cc; }

        .account-grid { display: grid; gap: 12px; }
        .account-grid-toolbar, .account-grid-footer { display: flex; align-items: center; justify-content: space-between; gap: 10px; flex-wrap: wrap; }
        .account-grid-toolbar label { display: flex; align-items: center; gap: 8px; color: #151515; font-weight: 700; font-size: 13px; }
        .account-grid-toolbar select, .account-grid-search input { padding: 6px 10px; border: 1px solid #d1d5db; border-bottom-color: #8a8d90; border-radius: 2px; background: #fff; color: #151515; font-size: 13px; }
        .account-grid-toolbar select:focus, .account-grid-search input:focus { outline: none; border-bottom: 2px solid #0066cc; }
        .account-grid-toolbar select { width: auto; min-width: 72px; }
        .account-grid-search { display: flex; align-items: center; gap: 8px; }
        .account-grid-search input { width: min(260px, 62vw); }
        .account-grid-count { margin: 0; color: var(--muted); font-size: 13px; }
        .account-pagination { display: flex; align-items: center; gap: 6px; }
        .account-pagination .button { min-height: 32px; padding: 5px 12px; border-radius: 4px; border: 1px solid #d2d2d2; background: #fff; color: #151515; font-weight: 600; font-size: 13px; }
        .account-pagination .button:hover:not(:disabled) { background: #f5f5f5; }
        .account-pagination .button:disabled { cursor: not-allowed; opacity: .5; }

        /* Table (matches ceo/accounts.blade.php .account-table) */
        .approval-table-wrap { overflow-x: auto; margin: 0; border: 1px solid #e2e8f0; border-radius: 2px; background: #fff; }
        .approval-table { width: 100%; min-width: 0; border-collapse: collapse; border-spacing: 0; font-size: 11px; line-height: 1.25; font-variant-numeric: tabular-nums; background: #fff; }
        .approval-table thead th { position: relative; padding: 6px 13px 6px 6px; border: 1px solid #e2e8f0; border-top: 0; background: #f8fafc; color: #151515; font-size: 9px; font-weight: 800; line-height: 1.15; text-align: center; vertical-align: middle; text-transform: uppercase; white-space: normal; cursor: pointer; user-select: none; }
        .approval-table thead th:first-child { border-left: 0; }
        .approval-table thead th:last-child { border-right: 0; }
        .approval-table thead th.blue { color: #2563eb; }
        .approval-table thead th.nosort { padding: 6px 6px; cursor: default; }
        .approval-sort { position: absolute; right: 3px; top: 50%; display: grid; gap: 2px; transform: translateY(-50%); }
        .approval-sort i { display: block; width: 0; height: 0; border-left: 3.5px solid transparent; border-right: 3.5px solid transparent; }
        .approval-sort .up { border-bottom: 4.5px solid #cbd5e1; }
        .approval-sort .down { border-top: 4.5px solid #cbd5e1; }
        .approval-table th.sorted-asc .approval-sort .up { border-bottom-color: var(--primary); }
        .approval-table th.sorted-desc .approval-sort .down { border-top-color: var(--primary); }
        .approval-table tbody td { padding: 5px 5px; border: 1px solid #e2e8f0; border-bottom: 0; color: #151515; background: #fff; text-align: center; vertical-align: middle; white-space: normal; overflow-wrap: anywhere; }
        .approval-table tbody td:nth-child(1),
        .approval-table tbody td:nth-child(2),
        .approval-table tbody td:nth-child(4),
        .approval-table tbody td:nth-child(10) { white-space: nowrap; }
        .approval-table tbody td:first-child { border-left: 0; }
        .approval-table tbody td:last-child { border-right: 0; }
        .approval-table tbody td:nth-child(9) { font-weight: 800; }
        .approval-table tbody tr:nth-child(even) td { background: #fafafa; }
        .approval-table tbody tr:hover td { background: #f0f7ff; }
        .approval-table td.trunc { max-width: 150px; overflow: hidden; text-overflow: ellipsis; }
        .approval-table td.approval-empty, .approval-table td.approval-state { padding: 24px; border-left: 0; border-right: 0; color: var(--muted); text-align: center; background: #fff !important; font-size: 13px; }
        .approval-table td.approval-state.error { color: var(--danger); background: #fff8f8 !important; }
        .approval-row-actions { display: inline-flex; flex-wrap: nowrap; gap: 4px; }
        .approval-row-actions .button { min-height: 22px; padding: 2px 9px; border: 0; border-radius: 3px; font-size: 10px; font-weight: 700; line-height: 1.2; white-space: nowrap; color: #fff; background: #5b8def; }
        .approval-row-actions .button:hover { background: #3b71df; }
        .approval-row-actions .button.button-reverify { background: #f97316; color: #fff; }
        .approval-row-actions .button.button-reverify:hover { background: #ea580c; }
        .approval-phone { display: inline-flex; align-items: center; gap: 4px; padding: 2px 6px; border: 1px solid #cbd5e1; border-radius: 3px; background: #f8fafc; color: #2563eb; text-decoration: none; font-size: 10px; font-weight: 600; white-space: nowrap; cursor: pointer; font-family: inherit; }
        .approval-phone:hover { background: #eff6ff; border-color: #93c5fd; }
        .approval-phone svg { width: 11px; height: 11px; fill: currentColor; }
        .nav-call-dialog { width: min(360px, calc(100vw - 32px)); padding: 22px; border: 1px solid #e2e8f0; border-radius: 20px; background: #fff; color: #0f172a; box-shadow: 0 24px 64px rgb(15 23 42 / 26%); text-align: center; }
        .nav-call-dialog::backdrop { background: rgb(15 23 42 / 55%); backdrop-filter: blur(4px); }
        .nav-call-head { display: flex; align-items: center; justify-content: space-between; margin-bottom: 12px; font-size: 12px; font-weight: 700; color: #64748b; }
        .nav-call-hide { border: 0; background: transparent; color: #64748b; font-size: 12px; font-weight: 700; cursor: pointer; padding: 4px 8px; border-radius: 6px; }
        .nav-call-hide:hover { background: #f1f5f9; color: #0f172a; }
        .nav-call-avatar { width: 74px; height: 74px; margin: 0 auto 12px; border-radius: 50%; background: #eff6ff; color: #1d4ed8; border: 3px solid #dbeafe; display: grid; place-items: center; font-size: 24px; font-weight: 800; overflow: hidden; }
        .nav-call-avatar img { width: 100%; height: 100%; object-fit: cover; display: block; }
        .nav-call-name { margin: 0; font-size: 18px; font-weight: 800; color: #0f172a; }
        .nav-call-sub { margin: 4px 0 10px; font-size: 12.5px; font-weight: 600; color: #64748b; }
        .nav-call-status { display: inline-flex; align-items: center; gap: 6px; padding: 5px 12px; border-radius: 999px; background: #eff6ff; color: #1d4ed8; font-size: 12px; font-weight: 700; margin-bottom: 18px; }
        .nav-call-status.is-connected { background: #dcfce7; color: #059669; }
        .nav-call-status.is-error { background: #fee2e2; color: #dc2626; }
        .nav-call-controls { display: flex; align-items: center; justify-content: center; gap: 18px; }
        .nav-call-btn { width: 52px; height: 52px; border: 0; border-radius: 50%; display: grid; place-items: center; cursor: pointer; font-size: 11px; font-weight: 800; transition: transform .12s ease, opacity .12s ease; }
        .nav-call-btn:hover:not(:disabled) { transform: translateY(-1px); }
        .nav-call-btn:disabled { opacity: .45; cursor: not-allowed; }
        .nav-call-btn.is-mute { background: #f1f5f9; color: #0f172a; }
        .nav-call-btn.is-mute.active { background: #1d4ed8; color: #fff; }
        .nav-call-btn.is-end { background: #ef4444; color: #fff; }
        .nav-call-btn-wrap { display: flex; flex-direction: column; align-items: center; gap: 5px; font-size: 11.5px; font-weight: 700; color: #475569; }
        .nav-call-audio-sink { position: fixed; left: -9999px; top: 0; width: 1px; height: 1px; opacity: 0; pointer-events: none; }
        .nav-call-unlock { margin: -8px auto 14px; padding: 6px 14px; border: 0; border-radius: 999px; background: #f59e0b; color: #fff; font-size: 12px; font-weight: 800; cursor: pointer; }
        .nav-call-unlock:hover { background: #d97706; }
        .nav-call-banner { position: fixed; top: 12px; left: 50%; transform: translateX(-50%); z-index: 200; display: flex; align-items: center; gap: 12px; padding: 9px 16px; border: 0; border-radius: 999px; background: #059669; color: #fff; font-size: 13px; font-weight: 700; box-shadow: 0 12px 30px rgb(5 150 105 / 35%); cursor: pointer; }
        .nav-call-banner:hover { background: #047857; }
        .nav-call-banner-time { padding: 2px 8px; border-radius: 999px; background: rgb(255 255 255 / 22%); font-variant-numeric: tabular-nums; font-size: 12px; font-weight: 800; }
        .approval-fb-link { color: #2563eb; font-weight: 700; text-decoration: none; }
        .approval-fb-link:hover, .approval-fb-link:focus-visible { text-decoration: underline; }
        .account-name-trigger { color: #151515; font-weight: 600; cursor: pointer; background: transparent; border: 0; padding: 0; font: inherit; text-align: center; }
        .account-name-trigger:hover, .account-name-trigger:focus-visible { text-decoration: underline; outline: none; }
        .approval-table tbody td:nth-child(9) .account-name-trigger { font-weight: 800; }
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
        #approval-person-dialog { width: min(560px, calc(100vw - 32px)); max-height: 88vh; border-radius: 6px; padding: 20px 24px; }
        #approval-person-dialog .account-create-header { display: flex; align-items: center; justify-content: space-between; gap: 16px; margin-bottom: 14px; }
        #approval-person-dialog .account-create-header h2 { margin: 0; font-size: 18px; }
        #approval-person-content { display: grid; gap: 14px; }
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
        .ceo-form-rows { display: grid; gap: 12px; }
        .ceo-form-row { display: grid; grid-template-columns: 155px minmax(0, 1fr); align-items: center; gap: 14px; }
        .ceo-form-row > label { display: block; margin: 0; color: #151515; font-size: 11.5px; font-weight: 800; letter-spacing: .04em; text-transform: uppercase; }
        .ceo-form-control { display: grid; gap: 6px; min-width: 0; }
        .ceo-info-value { padding: 7px 10px; border: 1px solid #e2e8f0; border-radius: 4px; background: #fff; color: #151515; font-size: 13.5px; overflow-wrap: anywhere; }
        .ceo-create-actions { display: flex; align-items: center; justify-content: flex-end; gap: 12px; padding-top: 6px; }
        .ceo-create-submit { min-height: 36px; padding: 7px 18px; border-radius: 4px; background: #0066cc; border-color: #0066cc; color: #fff; font-weight: 600; }
        .ceo-create-submit:hover { background: #004c99; border-color: #004c99; }
        .ceo-confirm-dialog { width: min(380px, calc(100vw - 32px)); max-width: none; padding: 22px; border: 1px solid var(--line); border-radius: 12px; background: var(--surface); color: var(--ink); box-shadow: 0 24px 80px rgb(15 23 42 / 25%); }
        .ceo-confirm-dialog::backdrop { background: rgb(15 23 42 / 48%); }
        .ceo-confirm-dialog h2 { margin: 0 0 8px; font-size: 18px; }
        .ceo-confirm-dialog p { margin: 0 0 18px; color: var(--muted); font-size: 14px; }
        .ceo-confirm-actions { display: flex; justify-content: flex-end; gap: 8px; }
        .ceo-confirm-actions .button { min-width: 72px; }

        /* Dialog */
        .approval-dialog { width: min(840px, calc(100vw - 32px)); max-width: none; max-height: min(88vh, 900px); overflow: auto; padding: 22px; border: 1px solid var(--line); border-radius: 16px; background: var(--surface); color: var(--ink); box-shadow: 0 24px 80px rgb(22 53 47 / 25%); }
        .approval-dialog::backdrop { background: rgb(10 25 23 / 58%); }
        .approval-dialog-header { position: sticky; top: -22px; z-index: 1; display: flex; align-items: center; justify-content: space-between; gap: 12px; margin: -22px -22px 18px; padding: 18px 22px 14px; border-bottom: 1px solid var(--line); background: var(--surface); }
        .approval-dialog-header h2 { margin: 0; }
        #approval-decline-dialog { width: min(480px, calc(100vw - 32px)); }
        #approval-decline-dialog p { margin: 0 0 12px; color: var(--muted); line-height: 1.5; }
        #approval-decline-dialog label { display: block; margin: 10px 0 6px; font-size: 13px; font-weight: 700; }
        #approval-decline-phase { display: block; width: 100%; padding: 9px 12px; border: 1px solid var(--line); border-radius: 8px; background: var(--surface); color: var(--ink); font: inherit; }
        #approval-decline-reason { display: block; width: 100%; min-height: 96px; padding: 10px 12px; border: 1px solid var(--line); border-radius: 8px; background: var(--surface); color: var(--ink); font: inherit; resize: vertical; }
        /* Review modal (Account Information layout) */
        #approval-review-dialog { width: min(900px, calc(100vw - 32px)); padding: 0; border-radius: 12px; }
        #approval-review-dialog .approval-dialog-header { top: 0; margin: 0; padding: 18px 24px; }
        #approval-review-dialog .approval-dialog-header h2 { font-size: 17px; font-weight: 600; }
        #approval-close-review { padding: 2px 10px; border: 0; background: none; color: var(--ink); font-size: 22px; line-height: 1; cursor: pointer; }
        #approval-review-content { padding: 24px 28px 28px; }
        #approval-review-dialog .approval-dialog-actions { margin: 0; padding: 16px 24px; }
        #approval-approve { border-color: #2f8f0a; background: #2f8f0a; color: #fff; font-weight: 700; }
        #approval-decline, #approval-final-decline { border-color: #fde8ea; background: #fde8ea; color: #e5566b; font-weight: 600; }
        #approval-decline:hover:not(:disabled), #approval-final-decline:hover:not(:disabled) { border-color: #f6c3ca; background: #fbd5da; }
        #approval-approve:hover:not(:disabled) { border-color: #277a08; background: #277a08; }
        .approval-details { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); grid-auto-flow: column; grid-template-rows: repeat(var(--rows, 8), auto); gap: 10px 36px; margin: 0; }
        .approval-details div { display: grid; grid-template-columns: 140px minmax(0, 1fr); align-items: center; gap: 12px; padding: 0; border: 0; }
        .approval-details dt { color: var(--ink); font-size: 13px; font-weight: 500; line-height: 1.3; }
        .approval-details dd { min-height: 20px; margin: 0; padding: 10px 12px; border: 1px solid var(--line); border-radius: 6px; background: #f1f4f8; overflow-wrap: anywhere; font-size: 13px; font-weight: 500; }
        .approval-details dd.editable { min-height: 0; padding: 0; border: 0; background: none; }
        .approval-details input { display: block; box-sizing: border-box; width: 100%; padding: 10px 12px; border: 1px solid var(--line); border-radius: 6px; background: #fff; color: var(--ink); font: inherit; font-size: 13px; }
        .approval-details input:focus { border-color: var(--primary); outline: 2px solid var(--primary); outline-offset: 0; }
        .approval-details input.changed { border-color: #2f8f0a; background: #f4fbf0; }
        .approval-photos { display: flex; flex-wrap: wrap; justify-content: center; gap: 20px; margin: 0 0 30px; }
        .approval-photo { display: grid; gap: 8px; width: 110px; min-width: 0; padding: 0; border: 0; background: none; color: var(--ink); font: inherit; font-size: 11px; font-weight: 700; text-align: center; cursor: zoom-in; }
        .approval-photo .photo-frame { position: relative; display: grid; place-items: center; aspect-ratio: 1 / 1; overflow: hidden; border: 1px solid var(--line); border-radius: 8px; background: var(--canvas); color: var(--muted); transition: border-color .15s, box-shadow .15s; }
        .approval-photo:hover .photo-frame, .approval-photo:focus-visible .photo-frame { border-color: var(--primary); box-shadow: 0 4px 14px rgb(22 53 47 / 18%); }
        .approval-photo:disabled { cursor: default; }
        .approval-photo img { display: block; width: 100%; height: 100%; object-fit: cover; }
        .approval-photo .photo-note { padding: 6px; font-size: 12px; text-align: center; }
        @media (max-width: 760px) { .approval-details { grid-auto-flow: row; grid-template-rows: none; grid-template-columns: 1fr; } }

        /* Photo viewer: floating photo over a dimmed page, black caption, edge arrows */
        dialog.photo-lightbox { position: fixed; inset: 0; width: 100%; height: 100%; max-width: none; max-height: none; margin: 0; padding: 0; overflow: hidden; border: 0; background: transparent; color: #fff; }
        dialog.photo-lightbox[open] { display: flex; flex-direction: column; align-items: center; justify-content: center; }
        dialog.photo-lightbox::backdrop { background: rgb(30 35 45 / 45%); }
        .lightbox-stage { position: relative; flex: none; width: min(88vw, 540px); height: min(68vh, 540px); overflow: hidden; touch-action: none; background: transparent; }
        .lightbox-stage img { display: block; width: 100%; height: 100%; object-fit: contain; transform: scale(1); transform-origin: 0 0; transition: transform .12s ease-out; will-change: transform; cursor: zoom-in; user-select: none; -webkit-user-drag: none; }
        .lightbox-stage.dragging img { transition: none; cursor: grabbing !important; }
        .lightbox-message { position: absolute; inset: 0; display: grid; place-items: center; padding: 24px; background: rgb(0 0 0 / 70%); color: #fff; font-size: 14px; line-height: 1.5; text-align: center; overflow-wrap: anywhere; }
        .lightbox-message.error { color: #ffb3b3; }
        .lightbox-caption { flex: none; margin-top: 2px; padding: 6px 14px; background: #000; color: #fff; font-size: 15px; font-weight: 600; line-height: 1.3; text-align: center; }
        .lightbox-close { position: fixed; top: 22px; right: 30px; z-index: 3; padding: 4px 10px; border: 0; background: none; color: #fff; font: inherit; font-size: 28px; font-weight: 700; line-height: 1; cursor: pointer; text-shadow: 0 1px 6px rgb(0 0 0 / 55%); }
        .lightbox-close:hover { opacity: .75; }
        .lightbox-arrow { position: fixed; top: 50%; z-index: 3; display: grid; place-items: center; width: 64px; height: 90px; filter: drop-shadow(0 0 3px rgb(255 255 255 / 85%)); padding: 0; transform: translateY(-50%); border: 0; background: none; color: #000; cursor: pointer; }
        .lightbox-arrow:hover:not(:disabled) { transform: translateY(-50%) scale(1.15); }
        .lightbox-arrow:disabled { opacity: .35; cursor: default; }
        .lightbox-arrow.prev { left: 40px; }
        .lightbox-arrow.next { right: 40px; }
        .lightbox-arrow svg { width: 44px; height: 44px; fill: none; stroke: currentColor; stroke-width: 4.5; stroke-linecap: round; stroke-linejoin: round; }
        .approval-dialog-actions { display: flex; justify-content: flex-end; gap: 10px; padding-top: 14px; border-top: 1px solid var(--line); }
        .approval-toast { position: fixed; z-index: 50; right: 18px; bottom: 18px; max-width: min(460px, calc(100vw - 36px)); padding: 14px 18px; border-radius: 10px; background: var(--primary-dark); color: #fff; box-shadow: 0 12px 32px rgb(22 53 47 / 20%); }
        .approval-toast.error { background: var(--danger); }
        @media (max-width: 760px) {
            #workspace { grid-template-columns: 1fr; grid-template-areas: "header" "nav" "main"; }
            .navigation { position: static; flex-direction: row; max-height: none; overflow-x: auto; border-right: 0; border-bottom: 1px solid var(--line); padding: 0 0 12px; }
            .navigation .button { flex: 0 0 auto; white-space: nowrap; }
        }
        @media (max-width: 520px) {
            .approval-tile { flex: 1 1 140px; }
            .approval-filters { flex-wrap: wrap; }
            .approval-filters, .approval-filters select { width: 100%; }
            .approval-details div { grid-template-columns: 1fr; gap: 4px; }
            .account-area { gap: 8px; font-size: 12px; }
        }
        .welcome-row h1 { font-size: 17px; letter-spacing: -.02em; text-transform: uppercase; }
        .welcome-row h1::first-letter { font-size: 1.15em; }
    </style>
</head>
<body>
<div class="shell">
    @include('Header.header', [
        'brandHref' => 'dashboard',
        'userElementId' => 'approval-user',
        'roleBadge' => 'NAV',
        'signOutId' => 'approval-sign-out',
    ])

    <main id="workspace">
        <section class="welcome-row">
            <div>
                <p class="eyebrow">NAV portal</p>
                <h1>For-Approval</h1>
            </div>
        </section>
        @include('Sidebar.sidebar', [
            'navAriaLabel' => 'NAV dashboard sections',
            'activeNav' => 'for-approval',
            'navItems' => [
                ['key' => 'dashboard', 'label' => 'Dashboard', 'href' => 'dashboard'],
                ['key' => 'for-approval', 'label' => 'For-Approval', 'href' => 'For-Approval'],
            ],
        ])
        <section class="module-content" aria-live="polite">
            <div class="approval-card-head">
                <h2 id="approval-list-title">Rider applications awaiting NAV approval</h2>
                <p class="muted">Only applications within your authorized organizational scope are shown.</p>
            </div>
            <section class="card" aria-labelledby="approval-list-title">
                <div class="account-grid">
                    <div class="approval-toolbar">
                        <div class="approval-tiles">
                            <div class="approval-tile verify">
                                <strong id="approval-count">—</strong>
                                <span>Needs Verify</span>
                            </div>
                            <div class="approval-tile decline">
                                <strong id="approval-declined">—</strong>
                                <span>Initial Decline</span>
                            </div>
                        </div>
                        <div class="approval-filters">
                            <label>
                                Show
                                <select id="approval-page-size" aria-label="Entries per page">
                                    <option value="10">10</option>
                                    <option value="25">25</option>
                                    <option value="50">50</option>
                                    <option value="100" selected>100</option>
                                </select>
                                <span>entries</span>
                            </label>
                            <select id="approval-region" aria-label="Filter by region">
                                <option value="">All Regions</option>
                            </select>
                        </div>
                    </div>

                    <div class="approval-table-wrap">
                        <table class="approval-table">
                            <thead><tr id="approval-head"></tr></thead>
                            <tbody id="approval-list" aria-busy="true">
                                <tr><td class="approval-state" colspan="10">Loading pending Rider applications…</td></tr>
                            </tbody>
                        </table>
                    </div>

                    <div class="account-grid-footer">
                        <p class="account-grid-count" id="approval-entries" aria-live="polite">Loading…</p>
                        <div class="account-pagination">
                            <button class="button button-quiet account-page-button" id="approval-prev" type="button" disabled>Previous</button>
                            <span class="account-grid-count" id="approval-page-label">Page 1 of 1</span>
                            <button class="button button-quiet account-page-button" id="approval-next" type="button" disabled>Next</button>
                        </div>
                    </div>
                </div>
            </section>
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

<dialog class="approval-dialog" id="approval-review-dialog" aria-labelledby="approval-review-title">
    <div class="approval-dialog-header">
        <h2 id="approval-review-title">Account Information</h2>
        <button id="approval-close-review" type="button" aria-label="Close">&times;</button>
    </div>
    <div id="approval-review-content"></div>
    <div class="approval-dialog-actions">
        <button class="button button-primary" id="approval-approve" type="button">Update &amp; Approve</button>
        <button class="button button-quiet" id="approval-decline" type="button">Initial Decline</button>
        <button class="button button-quiet" id="approval-final-decline" type="button" hidden>Decline</button>
    </div>
</dialog>
<dialog class="approval-dialog" id="approval-decline-dialog" aria-labelledby="approval-decline-title">
    <div class="approval-dialog-header">
        <h2 id="approval-decline-title">Initial decline application</h2>
        <button class="button button-quiet" id="approval-close-decline" type="button">Close</button>
    </div>
    <p id="approval-decline-summary"></p>
    <label for="approval-decline-phase" class="muted">Phase to resubmit</label>
    <select id="approval-decline-phase" required>
        <option value="personal">Phase 1 · Personal information</option>
        <option value="vehicle">Phase 2 · Vehicle details</option>
        <option value="services_photos">Phase 3 · Services &amp; photos</option>
    </select>
    <label for="approval-decline-reason" class="muted">Reason (optional)</label>
    <textarea id="approval-decline-reason" maxlength="500" placeholder="Tell the applicant why this application received an initial decline"></textarea>
    <div class="approval-dialog-actions">
        <button class="button button-quiet" id="approval-cancel-decline" type="button">Cancel</button>
        <button class="button button-primary approval-decline-confirm" id="approval-confirm-decline" type="button">Confirm initial decline</button>
    </div>
</dialog>
<dialog class="photo-lightbox" id="approval-lightbox" aria-label="Vehicle photo viewer">
    <button class="lightbox-close" id="lightbox-close" type="button" aria-label="Close photo viewer">&#10005;</button>
    <button class="lightbox-arrow prev" id="lightbox-prev" type="button" aria-label="Previous photo"></button>
    <button class="lightbox-arrow next" id="lightbox-next" type="button" aria-label="Next photo"></button>
    <div class="lightbox-stage" id="lightbox-stage">
        <div id="lightbox-view" style="display:contents"></div>
    </div>
    <div class="lightbox-caption">
        <strong id="lightbox-title">Photo</strong>
        <span id="lightbox-count" hidden></span>
        <span id="lightbox-zoom" hidden aria-live="polite">1×</span>
    </div>
</dialog>
<dialog class="account-create-dialog" id="approval-person-dialog" aria-labelledby="approval-person-title">
    <div class="account-create-header">
        <h2 id="approval-person-title">Account Information</h2>
        <button class="dialog-close" id="approval-close-person" type="button" aria-label="Close dialog">&times;</button>
    </div>
    <div id="approval-person-content"></div>
</dialog>
<div class="account-hover-card" id="approval-hover-card" role="tooltip" hidden></div>
<div class="approval-toast" id="approval-toast" role="status" hidden></div>
<dialog class="nav-call-dialog" id="nav-call-dialog" aria-labelledby="nav-call-name">
    <div class="nav-call-head">
        <span id="nav-call-caller-label">Nav Voice Call</span>
        <button type="button" class="nav-call-hide" id="nav-call-hide">Hide</button>
    </div>
    <div class="nav-call-avatar" id="nav-call-avatar">U</div>
    <h3 class="nav-call-name" id="nav-call-name">Calling…</h3>
    <p class="nav-call-sub" id="nav-call-sub"></p>
    <div class="nav-call-status" id="nav-call-status">Connecting…</div>
    <button type="button" class="nav-call-unlock" id="nav-call-unlock" hidden>Tap to enable audio</button>
    <div class="nav-call-controls">
        <div class="nav-call-btn-wrap">
            <button type="button" class="nav-call-btn is-mute" id="nav-call-mute" disabled aria-label="Mute microphone">Mic</button>
            <span id="nav-call-mute-label">Mute</span>
        </div>
        <div class="nav-call-btn-wrap">
            <button type="button" class="nav-call-btn is-end" id="nav-call-end" aria-label="End call">End</button>
            <span>End call</span>
        </div>
    </div>
</dialog>
<button type="button" class="nav-call-banner" id="nav-call-banner" hidden>
    <span id="nav-call-banner-text">In call</span>
    <span class="nav-call-banner-time" id="nav-call-banner-time">00:00</span>
</button>
<div id="nav-call-audio-sink" class="nav-call-audio-sink" aria-hidden="true"></div>
<script src="{{ $assetPrefix }}vendor/sweetalert2.all.min.js"></script>
<script src="{{ $assetPrefix }}vendor/livekit-client.umd.min.js"></script>

<script nonce="{{ request()->attributes->get('cspNonce') }}">
(() => {
    'use strict';

    const tokenKey = 'ibs-token';
    const token = sessionStorage.getItem(tokenKey);
    const adminRoot = new URL('../', window.location.href);
    const apiRoot = new URL('../api/', adminRoot);
    const uploadsRoot = apiRoot;
    const userLabel = document.getElementById('approval-user');
    const head = document.getElementById('approval-head');
    const list = document.getElementById('approval-list');
    const count = document.getElementById('approval-count');
    const declined = document.getElementById('approval-declined');
    const entries = document.getElementById('approval-entries');
    const regionSelect = document.getElementById('approval-region');
    const reviewDialog = document.getElementById('approval-review-dialog');
    const reviewContent = document.getElementById('approval-review-content');
    const approveButton = document.getElementById('approval-approve');
    const declineButton = document.getElementById('approval-decline');
    const finalDeclineButton = document.getElementById('approval-final-decline');
    const declineDialog = document.getElementById('approval-decline-dialog');
    const declinePhase = document.getElementById('approval-decline-phase');
    const declineReason = document.getElementById('approval-decline-reason');
    const declineSummary = document.getElementById('approval-decline-summary');
    const confirmDeclineButton = document.getElementById('approval-confirm-decline');
    const toast = document.getElementById('approval-toast');
    const pageSizeSelect = document.getElementById('approval-page-size');
    const prevButton = document.getElementById('approval-prev');
    const nextButton = document.getElementById('approval-next');
    const pageLabel = document.getElementById('approval-page-label');
    const personDialog = document.getElementById('approval-person-dialog');
    const personContent = document.getElementById('approval-person-content');
    const hoverCard = document.getElementById('approval-hover-card');
    const phoneIcon = 'M6.6 10.8a15.1 15.1 0 0 0 6.6 6.6l2.2-2.2a1 1 0 0 1 1-.25 11.4 11.4 0 0 0 3.6.57 1 1 0 0 1 1 1V20a1 1 0 0 1-1 1A17 17 0 0 1 3 4a1 1 0 0 1 1-1h3.5a1 1 0 0 1 1 1c0 1.25.2 2.45.57 3.58a1 1 0 0 1-.25 1z';
    let pending = [];
    let declinedList = [];
    let activeApplication = null;
    let decliningApplication = null;
    let sort = {key: 0, dir: 'desc'};
    let page = 1;
    let pageSize = 100;
    let toastTimer;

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
            const error = new Error(`The server returned an unreadable response (${response.status}).`);
            error.status = response.status;
            throw error;
        }
        if (!response.ok) {
            const error = new Error(result.message || result.error || `Request failed (${response.status}).`);
            error.status = response.status;
            throw error;
        }
        return result;
    }

    function node(tag, text, className) {
        const element = document.createElement(tag);
        if (text !== undefined && text !== null) element.textContent = String(text);
        if (className) element.className = className;
        return element;
    }

    /* ---------- Column helpers ---------- */
    const pad = (value) => String(value).padStart(2, '0');
    const monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    function appliedAt(application) {
        const raw = application.created_at || application.submitted_at
            || application.applied_at || application.application_date;
        if (!raw) return null;
        const iso = String(raw).trim().replace(' ', 'T');
        const hasZone = /(?:Z|[+-]\d{2}:?\d{2})$/i.test(iso);
        const date = new Date(hasZone ? iso : `${iso}Z`);
        return Number.isNaN(date.getTime()) ? null : date;
    }

    const formatDate = (date) => date ? `${monthNames[date.getMonth()]}-${pad(date.getDate())}-${date.getFullYear()}` : '—';
    const formatTime = (date) => {
        if (!date) return '—';
        const hours = date.getHours();
        const h12 = hours % 12 || 12;
        return `${pad(h12)}:${pad(date.getMinutes())} ${hours >= 12 ? 'PM' : 'AM'}`;
    };
    const fullName = (a) => `${a.first_name || ''} ${a.last_name || ''}`.trim();
    const vehicleText = (a) => [a.vehicle_type, `${a.vehicle_make || ''} ${a.vehicle_model || ''}`.trim()].filter(Boolean).join(' · ');
    const phoneOf = (a) => a.application_phone || a.phone || '';
    const regionOf = (a) => a.region || a.region_name || '';
    const isDeclined = (a) => ['Declined', 'Rejected'].includes(a.status);

    function phoneButton(number, targetUserId, targetName, targetPhotoPath) {
        if (!number) return '—';
        const btn = node('button', undefined, 'approval-phone');
        btn.type = 'button';
        btn.title = `Call ${targetName || number} via LiveKit`;
        const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
        svg.setAttribute('viewBox', '0 0 24 24');
        svg.setAttribute('aria-hidden', 'true');
        const path = document.createElementNS('http://www.w3.org/2000/svg', 'path');
        path.setAttribute('d', phoneIcon);
        svg.append(path);
        btn.append(svg, document.createTextNode(String(number)));
        btn.addEventListener('click', () => startNavLiveKitCall({
            targetUserId: targetUserId ? Number(targetUserId) : null,
            phone: String(number),
            targetName: targetName || String(number),
            targetPhotoPath: targetPhotoPath || null,
        }));
        return btn;
    }

    const navCallDialog = document.getElementById('nav-call-dialog');
    const navCallBanner = document.getElementById('nav-call-banner');
    const navCallBannerText = document.getElementById('nav-call-banner-text');
    const navCallBannerTime = document.getElementById('nav-call-banner-time');
    const navCallCallerLabel = document.getElementById('nav-call-caller-label');
    const navCallAvatar = document.getElementById('nav-call-avatar');
    const navCallNameEl = document.getElementById('nav-call-name');
    const navCallSubEl = document.getElementById('nav-call-sub');
    const navCallStatusEl = document.getElementById('nav-call-status');
    const navCallHideBtn = document.getElementById('nav-call-hide');
    const navCallMuteBtn = document.getElementById('nav-call-mute');
    const navCallMuteLabel = document.getElementById('nav-call-mute-label');
    const navCallEndBtn = document.getElementById('nav-call-end');
    const navCallUnlockBtn = document.getElementById('nav-call-unlock');
    const navCallAudioSink = document.getElementById('nav-call-audio-sink');

    navCallUnlockBtn.addEventListener('click', async () => {
        if (!navCallState || !navCallState.room) return;
        try {
            await navCallState.room.startAudio();
        } catch {}
        navCallAudioSink.querySelectorAll('audio').forEach((audioEl) => {
            audioEl.muted = false;
            audioEl.volume = 1.0;
            audioEl.play().catch(() => {});
        });
        navCallUnlockBtn.hidden = true;
    });

    let navCallState = null;

    function formatCallTimer(sec) {
        const m = String(Math.floor(sec / 60)).padStart(2, '0');
        const s = String(sec % 60).padStart(2, '0');
        return `${m}:${s}`;
    }

    function setNavCallStatus(text, cls = '') {
        navCallStatusEl.textContent = text;
        navCallStatusEl.className = `nav-call-status${cls ? ` ${cls}` : ''}`;
    }

    async function cleanupNavCall(sendAction = null) {
        const current = navCallState;
        if (!current || current.closing) return;
        current.closing = true;
        clearInterval(current.ringTimer);
        clearInterval(current.elapsedTimer);
        clearInterval(current.pollTimer);
        if (sendAction && current.targetUserId) {
            request('calls/direct-signal.php', {
                method: 'POST',
                body: {target_user_id: current.targetUserId, action: sendAction},
            }).catch(() => {});
        }
        if (current.room) {
            try { await current.room.disconnect(); } catch {}
        }
        navCallAudioSink.replaceChildren();
        navCallUnlockBtn.hidden = true;
        navCallBanner.hidden = true;
        if (navCallDialog.open) navCallDialog.close();
        navCallState = null;
    }

    navCallHideBtn.addEventListener('click', () => {
        if (!navCallState) return;
        if (navCallDialog.open) navCallDialog.close();
        navCallBanner.hidden = false;
    });

    navCallBanner.addEventListener('click', () => {
        if (!navCallState) return;
        navCallBanner.hidden = true;
        if (!navCallDialog.open) navCallDialog.showModal();
    });

    navCallDialog.addEventListener('cancel', (event) => {
        event.preventDefault();
        if (navCallState) {
            navCallDialog.close();
            navCallBanner.hidden = false;
        }
    });

    navCallMuteBtn.addEventListener('click', async () => {
        if (!navCallState || !navCallState.room) return;
        const nextMuted = !navCallState.muted;
        try {
            await navCallState.room.localParticipant.setMicrophoneEnabled(!nextMuted);
            navCallState.muted = nextMuted;
            navCallMuteBtn.classList.toggle('active', nextMuted);
            navCallMuteLabel.textContent = nextMuted ? 'Unmute' : 'Mute';
        } catch {}
    });

    navCallEndBtn.addEventListener('click', () => {
        if (!navCallState) return;
        const action = navCallState.everConnected ? 'end' : 'end';
        cleanupNavCall(action);
    });

    function renderNavCallAvatar(name, photoPath) {
        const initials = String(name || 'U').split(/\s+/).filter(Boolean).slice(0, 2).map((p) => p[0].toUpperCase()).join('') || 'U';
        const setInitials = () => navCallAvatar.replaceChildren(document.createTextNode(initials));
        const photoUrl = resolvePhotoUrl(photoPath);
        if (photoUrl) {
            const img = document.createElement('img');
            img.src = photoUrl;
            img.alt = `${name || 'User'} photo`;
            img.addEventListener('error', setInitials, {once: true});
            navCallAvatar.replaceChildren(img);
        } else {
            setInitials();
        }
    }

    async function startNavLiveKitCall({targetUserId, phone, targetName, targetPhotoPath}) {
        if (navCallState) {
            showMessage('A voice call is already in progress.', true);
            return;
        }
        const LivekitClient = window.LivekitClient;
        if (!LivekitClient || !LivekitClient.Room) {
            showMessage('LiveKit voice SDK failed to load. Refresh the page and try again.', true);
            return;
        }
        const callerText = userLabel.textContent && userLabel.textContent !== 'Loading account…'
            ? `Nav: ${userLabel.textContent}`
            : 'Nav: Voice Call';
        navCallCallerLabel.textContent = callerText;
        renderNavCallAvatar(targetName, targetPhotoPath);
        navCallNameEl.textContent = targetName || phone;
        navCallSubEl.textContent = phone || '';
        navCallMuteBtn.disabled = true;
        navCallMuteBtn.classList.remove('active');
        navCallMuteLabel.textContent = 'Mute';
        setNavCallStatus('Connecting…');
        navCallBannerText.textContent = `Calling ${targetName || phone}…`;
        navCallBannerTime.textContent = '20s';
        navCallBanner.hidden = true;
        if (!navCallDialog.open) navCallDialog.showModal();

        const state = {
            targetUserId: targetUserId || null,
            room: null,
            muted: false,
            everConnected: false,
            closing: false,
            ringSecondsLeft: 20,
            elapsedSeconds: 0,
            ringTimer: null,
            elapsedTimer: null,
            pollTimer: null,
        };
        navCallState = state;

        try {
            const creds = await request('calls/direct-token.php', {
                method: 'POST',
                body: {
                    target_user_id: targetUserId || undefined,
                    phone: phone || undefined,
                    action: 'start',
                },
            });
            if (!navCallState || navCallState !== state || state.closing) return;
            state.targetUserId = Number(creds.target_user_id || targetUserId || 0);
            if (creds.target_name) navCallNameEl.textContent = creds.target_name;
            if (creds.target_photo_path) renderNavCallAvatar(creds.target_name || targetName, creds.target_photo_path);

            const room = new LivekitClient.Room({
                adaptiveStream: true,
                dynacast: true,
                audioCaptureDefaults: {
                    echoCancellation: true,
                    noiseSuppression: true,
                    autoGainControl: true,
                    voiceIsolation: true,
                    channelCount: 1,
                    sampleRate: 48000,
                },
                publishDefaults: {
                    audioPreset: LivekitClient.AudioPresets ? LivekitClient.AudioPresets.speech : undefined,
                    dtx: false,
                    red: true,
                },
            });
            state.room = room;

            const markConnected = () => {
                if (state.closing || state.everConnected) return;
                state.everConnected = true;
                clearInterval(state.ringTimer);
                setNavCallStatus('In call · 00:00', 'is-connected');
                navCallBannerText.textContent = `In call · ${navCallNameEl.textContent}`;
                navCallBannerTime.textContent = '00:00';
                state.elapsedTimer = setInterval(() => {
                    if (state.closing) return;
                    state.elapsedSeconds += 1;
                    const t = formatCallTimer(state.elapsedSeconds);
                    setNavCallStatus(`In call · ${t}`, 'is-connected');
                    navCallBannerTime.textContent = t;
                }, 1000);
            };

            const attachRemoteAudio = (track) => {
                if (!track || track.kind !== LivekitClient.Track.Kind.Audio) return;
                const el = track.attach();
                el.autoplay = true;
                el.playsInline = true;
                el.muted = false;
                el.volume = 1.0;
                navCallAudioSink.append(el);
                const playPromise = el.play();
                if (playPromise && typeof playPromise.catch === 'function') {
                    playPromise.catch(() => {
                        navCallUnlockBtn.hidden = false;
                    });
                }
            };

            room.on(LivekitClient.RoomEvent.TrackSubscribed, (track) => {
                attachRemoteAudio(track);
                if (typeof room.startAudio === 'function') {
                    room.startAudio().catch(() => {
                        navCallUnlockBtn.hidden = false;
                    });
                }
            });
            room.on(LivekitClient.RoomEvent.TrackUnsubscribed, (track) => {
                if (track && typeof track.detach === 'function') {
                    track.detach().forEach((el) => el.remove());
                }
            });
            room.on(LivekitClient.RoomEvent.AudioPlaybackStatusChanged, () => {
                navCallUnlockBtn.hidden = room.canPlaybackAudio !== false;
            });
            room.on(LivekitClient.RoomEvent.ParticipantConnected, () => markConnected());
            room.on(LivekitClient.RoomEvent.ParticipantDisconnected, () => {
                if (state.everConnected && room.remoteParticipants.size === 0) {
                    setNavCallStatus('Call ended', 'is-error');
                    setTimeout(() => cleanupNavCall(null), 700);
                }
            });

            await room.connect(creds.url, creds.token, {autoSubscribe: true});
            if (state.closing) {
                try { await room.disconnect(); } catch {}
                return;
            }
            if (typeof room.startAudio === 'function') {
                try {
                    await room.startAudio();
                } catch {
                    navCallUnlockBtn.hidden = false;
                }
            }
            room.remoteParticipants.forEach((participant) => {
                participant.trackPublications.forEach((pub) => {
                    if (pub.isSubscribed && pub.track) {
                        attachRemoteAudio(pub.track);
                    }
                });
            });
            let micPublished = false;
            try {
                const pub = await room.localParticipant.setMicrophoneEnabled(
                    true,
                    {
                        echoCancellation: true,
                        noiseSuppression: true,
                        autoGainControl: true,
                        voiceIsolation: true,
                        channelCount: 1,
                        sampleRate: 48000,
                    },
                    {
                        audioPreset: LivekitClient.AudioPresets ? LivekitClient.AudioPresets.speech : undefined,
                        dtx: false,
                        red: true,
                    },
                );
                micPublished = Boolean(pub) || room.localParticipant.audioTrackPublications.size > 0;
            } catch {}
            if (!micPublished) {
                try {
                    const localAudioTrack = await LivekitClient.createLocalAudioTrack({
                        echoCancellation: true,
                        noiseSuppression: true,
                        autoGainControl: true,
                    });
                    await room.localParticipant.publishTrack(localAudioTrack, {
                        name: 'microphone',
                        dtx: false,
                        red: true,
                    });
                    micPublished = true;
                } catch {
                    try {
                        await room.localParticipant.setMicrophoneEnabled(true);
                        micPublished = room.localParticipant.audioTrackPublications.size > 0;
                    } catch {}
                }
            }
            if (!micPublished) {
                state.muted = true;
                navCallMuteBtn.classList.add('active');
                navCallMuteLabel.textContent = 'Unmute';
                showMessage('Microphone permission was blocked or no microphone was detected.', true);
            }
            navCallMuteBtn.disabled = false;

            if (room.remoteParticipants.size > 0) {
                markConnected();
            } else {
                setNavCallStatus(`Ringing… (${state.ringSecondsLeft}s)`);
                state.ringTimer = setInterval(() => {
                    if (state.closing || state.everConnected) return;
                    state.ringSecondsLeft -= 1;
                    if (state.ringSecondsLeft <= 0) {
                        clearInterval(state.ringTimer);
                        setNavCallStatus('No answer · Missed call', 'is-error');
                        setTimeout(() => cleanupNavCall('missed'), 900);
                        return;
                    }
                    setNavCallStatus(`Ringing… (${state.ringSecondsLeft}s)`);
                    navCallBannerTime.textContent = `${state.ringSecondsLeft}s`;
                }, 1000);
            }

            state.pollTimer = setInterval(async () => {
                if (state.closing || !state.targetUserId) return;
                try {
                    const res = await request(`calls/direct-status.php?target_user_id=${encodeURIComponent(state.targetUserId)}`);
                    const call = res.call;
                    if (!call || state.closing) return;
                    if (call.status === 'declined' && !state.everConnected) {
                        clearInterval(state.ringTimer);
                        setNavCallStatus('Call declined', 'is-error');
                        setTimeout(() => cleanupNavCall(null), 900);
                    } else if (call.status === 'missed' && !state.everConnected) {
                        clearInterval(state.ringTimer);
                        setNavCallStatus('No answer · Missed call', 'is-error');
                        setTimeout(() => cleanupNavCall(null), 900);
                    } else if (call.status === 'ended' && state.everConnected) {
                        setNavCallStatus('Call ended', 'is-error');
                        setTimeout(() => cleanupNavCall(null), 700);
                    }
                } catch {}
            }, 2000);
        } catch (error) {
            setNavCallStatus(error.message || 'Could not start call', 'is-error');
            setTimeout(() => cleanupNavCall(null), 1600);
        }
    }

    function resolvePhotoUrl(photoPath) {
        if (!photoPath || typeof photoPath !== 'string') return null;
        if (photoPath.startsWith('http://') || photoPath.startsWith('https://') || photoPath.startsWith('/')) return photoPath;
        return photoPath.startsWith('uploads/') ? `/api/${photoPath}` : `/${photoPath}`;
    }

    function formatMobileDisplay(value) {
        const digits = String(value || '').replace(/\D/g, '').slice(0, 11);
        if (digits.length <= 4) return digits;
        if (digits.length <= 7) return `${digits.slice(0, 4)} ${digits.slice(4)}`;
        return `${digits.slice(0, 4)} ${digits.slice(4, 7)} ${digits.slice(7)}`;
    }

    function applicantPerson(a) {
        return {
            id: a.user_id,
            name: fullName(a) || 'Unknown applicant',
            roleLabel: 'Passenger',
            status: a.status || 'Pending',
            username: a.username || '',
            email: a.email && !String(a.email).endsWith('@users.ibs-rides.local') ? a.email : '',
            phone: phoneOf(a),
            address: a.application_address || a.address || '',
            photoPath: a.photo_path || a.photo_front_path || null,
            extraFields: [
                ['Age', a.application_age || '—'],
                ['Facebook', a.facebook_name || '—'],
            ],
        };
    }

    function aexPerson(a) {
        return {
            id: a.referral_user_id || '',
            name: a.referral_rider_name || 'Unknown Rider',
            roleLabel: 'AEX / Rider',
            status: 'Active',
            username: a.referral_rider_username || '',
            email: a.referral_rider_email && !String(a.referral_rider_email).endsWith('@users.ibs-rides.local')
                ? a.referral_rider_email
                : '',
            phone: a.referral_rider_phone || '',
            address: a.referral_rider_address || '',
            photoPath: a.referral_rider_photo_path || null,
            extraFields: [],
        };
    }

    function showPersonHover(person, target) {
        if (!hoverCard) return;
        const initials = person.name.split(/\s+/).filter(Boolean).slice(0, 2).map((p) => p.charAt(0).toUpperCase()).join('') || 'U';
        const head = node('div', undefined, 'account-hover-head');
        head.append(node('span', 'i', 'account-hover-icon'), document.createTextNode('Account Information!'));

        const body = node('div', undefined, 'account-hover-body');
        const photoBox = node('div', undefined, 'account-hover-photo');
        const photoUrl = resolvePhotoUrl(person.photoPath);
        const setInitials = () => photoBox.replaceChildren(document.createTextNode(initials));
        if (photoUrl) {
            const img = document.createElement('img');
            img.src = photoUrl;
            img.alt = `${person.name} photo`;
            img.addEventListener('error', setInitials, {once: true});
            photoBox.append(img);
        } else {
            setInitials();
        }
        const idPart = person.id ? ` · ID ${String(person.id).padStart(4, '0')}` : '';
        const lines = node('div', undefined, 'account-hover-lines');
        lines.append(
            node('strong', person.name),
            node('span', `${person.roleLabel}${idPart}`),
            node('span', person.address || '—'),
            node('span', person.phone ? formatMobileDisplay(person.phone) : '—'),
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

    function hidePersonHover() {
        if (hoverCard) hoverCard.hidden = true;
    }
    window.addEventListener('scroll', hidePersonHover, {passive: true});

    function showPersonModal(person) {
        hidePersonHover();
        document.getElementById('approval-person-title').textContent = `${person.roleLabel} Information`;
        const banner = node('div', undefined, 'account-profile-banner');
        const avatar = node('div', undefined, 'account-profile-avatar');
        const initials = person.name.split(/\s+/).filter(Boolean).slice(0, 2).map((p) => p.charAt(0).toUpperCase()).join('') || 'U';
        const photoUrl = resolvePhotoUrl(person.photoPath);
        const setInitials = () => avatar.replaceChildren(document.createTextNode(initials));
        if (photoUrl) {
            const img = document.createElement('img');
            img.src = photoUrl;
            img.alt = `${person.name} photo`;
            img.addEventListener('error', setInitials, {once: true});
            avatar.append(img);
        } else {
            setInitials();
        }
        const meta = node('div', undefined, 'account-profile-meta');
        const idStr = person.id ? `ID ${String(person.id).padStart(4, '0')}` : 'Account';
        meta.append(
            node('div', person.name, 'account-profile-name'),
            node('div', idStr, 'account-profile-sub'),
        );
        const badges = node('div', undefined, 'account-profile-badges');
        badges.append(node('span', person.roleLabel, 'account-profile-pill is-role'));
        if (person.status) {
            const statusCls = person.status === 'Active' ? ' is-active' : person.status === 'Pending' ? ' is-pending' : '';
            badges.append(node('span', person.status, `account-profile-pill${statusCls}`));
        }
        meta.append(badges);
        banner.append(avatar, meta);

        const rows = node('div', undefined, 'ceo-form-rows');
        const fields = [
            ['Mobile number', person.phone ? formatMobileDisplay(person.phone) : '—'],
            ['Address', person.address || '—'],
            ...(person.email ? [['Email', person.email]] : []),
            ...person.extraFields,
        ];
        fields.forEach(([label, value]) => {
            const row = node('div', undefined, 'ceo-form-row');
            const ctrl = node('div', undefined, 'ceo-form-control');
            ctrl.append(node('div', value, 'ceo-info-value'));
            row.append(node('label', label), ctrl);
            rows.append(row);
        });
        const actions = node('div', undefined, 'ceo-create-actions');
        const closeBtn = node('button', 'Close', 'button ceo-create-submit');
        closeBtn.type = 'button';
        closeBtn.addEventListener('click', () => personDialog.close());
        actions.append(closeBtn);
        rows.append(actions);

        personContent.replaceChildren(banner, rows);
        personDialog.showModal();
    }

    function personTrigger(label, getPerson) {
        const btn = node('button', label, 'account-name-trigger');
        btn.type = 'button';
        btn.addEventListener('mouseenter', () => showPersonHover(getPerson(), btn));
        btn.addEventListener('mouseleave', hidePersonHover);
        btn.addEventListener('focus', () => showPersonHover(getPerson(), btn));
        btn.addEventListener('blur', hidePersonHover);
        btn.addEventListener('click', () => showPersonModal(getPerson()));
        return btn;
    }

    function facebookCell(application) {
        const fbName = String(application.facebook_name || '').trim();
        const fbLinkRaw = String(application.facebook_link || '').trim();
        if (!fbName && !fbLinkRaw) return '—';
        if (!fbLinkRaw) return fbName;
        const href = /^https?:\/\//i.test(fbLinkRaw) ? fbLinkRaw : `https://${fbLinkRaw}`;
        const link = node('a', fbName || 'Facebook Profile', 'approval-fb-link');
        link.href = href;
        link.target = '_blank';
        link.rel = 'noopener noreferrer';
        return link;
    }

    /*
     * Column configuration. To add a column (e.g. AEX Contact or FB Messenger)
     * once the API returns that field, add one line here.
     */
    const columns = [
        {label: 'Date', cls: 'blue', sortValue: (a) => appliedAt(a)?.getTime() ?? 0, cell: (a) => formatDate(appliedAt(a))},
        {label: 'Time', cls: 'blue', sortValue: (a) => appliedAt(a)?.getTime() ?? 0, cell: (a) => formatTime(appliedAt(a))},
        {label: 'Applicant Name', sortValue: (a) => fullName(a).toLowerCase(), cell: (a) => personTrigger(fullName(a) || '—', () => applicantPerson(a))},
        {label: 'Age', sortValue: (a) => Number(a.application_age) || 0, cell: (a) => a.application_age},
        {label: 'General Address', cls: 'trunc', sortValue: (a) => String(a.application_address || '').toLowerCase(), cell: (a) => a.application_address},
        {label: 'AEX Contact No.', sortValue: (a) => String(a.referral_rider_phone || ''), cell: (a) => phoneButton(a.referral_rider_phone, a.referral_user_id, a.referral_rider_name, a.referral_rider_photo_path)},
        {label: 'Contact No.', sortValue: (a) => String(phoneOf(a)), cell: (a) => phoneButton(phoneOf(a), a.user_id, fullName(a), a.photo_path || a.photo_front_path)},
        {label: 'Facebook', sortValue: (a) => String(a.facebook_name || '').toLowerCase(), cell: facebookCell},
        {label: 'AEX', sortValue: (a) => String(a.referral_rider_name || '').toLowerCase(), cell: (a) => a.referral_rider_name ? personTrigger(a.referral_rider_name, () => aexPerson(a)) : '—'},
        {label: 'Action', nosort: true, cell: (a) => {
            const actions = node('div', undefined, 'approval-row-actions');
            const declinedRow = isDeclined(a);
            const review = node('button', declinedRow ? 'Reverify' : 'Verify', declinedRow ? 'button button-reverify' : 'button button-primary');
            review.type = 'button';
            review.addEventListener('click', () => showApplication(a));
            actions.append(review);
            return actions;
        }},
    ];

    function renderHead() {
        const cells = columns.map((column, index) => {
            const th = node('th', column.label);
            if (column.cls === 'blue') th.classList.add('blue');
            if (column.nosort) {
                th.classList.add('nosort');
            } else {
                const arrows = node('span', undefined, 'approval-sort');
                arrows.append(node('i', undefined, 'up'), node('i', undefined, 'down'));
                th.append(arrows);
                th.setAttribute('aria-sort', 'none');
                th.addEventListener('click', () => {
                    sort = {key: index, dir: sort.key === index && sort.dir === 'asc' ? 'desc' : 'asc'};
                    renderRows();
                });
            }
            return th;
        });
        head.replaceChildren(...cells);
    }

    function updateSortIndicators() {
        [...head.children].forEach((th, index) => {
            th.classList.remove('sorted-asc', 'sorted-desc');
            if (columns[index].nosort) return;
            const active = sort.key === index;
            th.setAttribute('aria-sort', active ? (sort.dir === 'asc' ? 'ascending' : 'descending') : 'none');
            if (active) th.classList.add(sort.dir === 'asc' ? 'sorted-asc' : 'sorted-desc');
        });
    }

    function messageRow(text, className) {
        const row = document.createElement('tr');
        const cell = node('td', text, className);
        cell.colSpan = columns.length;
        row.append(cell);
        return row;
    }

    function renderRows() {
        const region = regionSelect.value;
        const source = [...pending, ...declinedList];
        const rows = source.filter((application) => !region || regionOf(application) === region);
        const column = columns[sort.key];
        const direction = sort.dir === 'asc' ? 1 : -1;
        rows.sort((a, b) => {
            const left = column.sortValue(a);
            const right = column.sortValue(b);
            return (left > right ? 1 : left < right ? -1 : 0) * direction;
        });
        updateSortIndicators();

        const pageCount = Math.max(1, Math.ceil(rows.length / pageSize));
        page = Math.min(page, pageCount);
        const first = (page - 1) * pageSize;
        const visible = rows.slice(first, first + pageSize);

        prevButton.disabled = page <= 1;
        nextButton.disabled = page >= pageCount;
        pageLabel.textContent = `Page ${page} of ${pageCount}`;

        if (!visible.length) {
            list.replaceChildren(messageRow(
                'No Rider applications are awaiting approval.',
                'approval-empty',
            ));
            entries.textContent = `0–0 of 0 applications${source.length ? ` (filtered from ${source.length})` : ''}`;
            return;
        }
        list.replaceChildren(...visible.map((application) => {
            const row = document.createElement('tr');
            columns.forEach((definition) => {
                const cell = document.createElement('td');
                if (definition.cls === 'trunc') cell.className = 'trunc';
                const value = definition.cell(application);
                if (value instanceof Node) {
                    cell.append(value);
                } else {
                    const text = value === null || value === undefined || value === '' ? '—' : String(value);
                    cell.textContent = text;
                    if (definition.cls === 'trunc') cell.title = text;
                }
                row.append(cell);
            });
            return row;
        }));
        const start = first + 1;
        const end = Math.min(first + pageSize, rows.length);
        entries.textContent = `${start}–${end} of ${rows.length} applications${rows.length !== source.length ? ` (filtered from ${source.length})` : ''}`;
    }

    function renderApplications(applications) {
        pending = applications.filter((application) => application.status === 'Pending');
        declinedList = applications.filter(isDeclined);
        count.textContent = String(pending.length);
        declined.textContent = String(declinedList.length);

        const current = regionSelect.value;
        const regions = [...new Set([...pending, ...declinedList].map(regionOf).filter(Boolean))].sort();
        regionSelect.replaceChildren(new Option('All Regions', ''));
        regions.forEach((region) => regionSelect.append(new Option(region, region)));
        regionSelect.value = regions.includes(current) ? current : '';
        regionSelect.disabled = !regions.length;
        renderRows();
    }

    /* ---------- Initial decline (table action only) ---------- */
    function openDecline(application) {
        decliningApplication = application;
        declineSummary.textContent = `You are about to mark ${fullName(application)}'s Rider application (${application.email}) as an initial decline. Choose which registration phase they need to resubmit.`;
        declinePhase.value = ['personal', 'vehicle', 'services_photos'].includes(application.resubmit_phase)
            ? application.resubmit_phase
            : 'personal';
        declineReason.value = '';
        declineDialog.showModal();
        declinePhase.focus();
    }

    async function confirmDecline() {
        if (!decliningApplication) return;
        confirmDeclineButton.disabled = true;
        try {
            const body = {
                user_id: Number(decliningApplication.user_id),
                resubmit_phase: declinePhase.value,
            };
            const reason = declineReason.value.trim();
            if (reason) body.reason = reason;
            await request('admin/rider-applications/decline.php', {method: 'POST', body});
            declineDialog.close();
            decliningApplication = null;
            if (reviewDialog.open) reviewDialog.close();
            activeApplication = null;
            showMessage('Initial decline recorded. The Commuter will be directed to resubmit the selected phase.');
            await loadApplications();
        } catch (error) {
            showMessage(error.message, true);
        } finally {
            confirmDeclineButton.disabled = false;
        }
    }

    /* ---------- Review dialog ---------- */
    /*
     * Account Information fields. `key` is the API field the NAV user may edit;
     * fields without a key (name, email, status) are shown read-only.
     */
    let detailInputs = [];

    const dateValue = (value) => String(value ?? '').slice(0, 10);

    function detailsGrid(application, editable) {
        const fields = [
            ['Applicant name', null, 'text', fullName(application)],
            ['Email', null, 'text', application.email],
            ['Application address', 'application_address'],
            ['Application age', 'application_age', 'number'],
            ['Application mobile number', 'application_phone', 'tel'],
            ['Facebook name', 'facebook_name'],
            ['Facebook link', 'facebook_link', 'url'],
            ['AEX (Recruiter)', null, 'text', application.referral_rider_name || '—'],
            ['AEX Contact No.', null, 'tel', application.referral_rider_phone || '—'],
            ['Vehicle type', 'vehicle_type'],
            ['Vehicle brand', 'vehicle_make'],
            ['Vehicle model', 'vehicle_model'],
            ['Year model', 'year_model'],
            ['Plate number', 'plate_number'],
            ['Vehicle registration valid until', 'registration_valid_until', 'date'],
            ['Driver’s license number', 'drivers_license_number'],
            ['Driver’s license valid until', 'drivers_license_valid_until', 'date'],
            ['Franchise number', 'franchise_number'],
            ['Franchise valid until', 'franchise_valid_until', 'date'],
            ['Primary service', 'primary_service'],
            ['Secondary services', 'secondary_services'],
            ['Passenger count', 'passenger_count', 'number'],
            ['Fare type', 'fare_type'],
        ];
        if (application.status !== 'Pending') fields.push(['Status', null, 'text', application.status]);

        detailInputs = [];
        const grid = node('dl', undefined, 'approval-details');
        grid.style.setProperty('--rows', String(Math.ceil(fields.length / 2)));
        fields.forEach(([label, key, type = 'text', fixed]) => {
            const item = document.createElement('div');
            const term = node('dt', label);
            let definition;
            const raw = key ? application[key] : fixed;
            if (!key || !editable || Array.isArray(raw)) {
                const shown = Array.isArray(raw) ? raw.join(', ') : raw;
                definition = node('dd', shown || '—');
            } else {
                const original = type === 'date' ? dateValue(raw) : String(raw ?? '');
                const input = document.createElement('input');
                input.type = type;
                input.value = original;
                input.autocomplete = 'off';
                input.setAttribute('aria-label', label);
                if (type === 'number') { input.min = '0'; input.step = '1'; }
                if (key === 'application_phone') input.inputMode = 'tel';
                const entry = {key, input, original, type};
                input.addEventListener('input', () => {
                    input.classList.toggle('changed', input.value.trim() !== entry.original);
                    updateApproveLabel();
                });
                detailInputs.push(entry);
                definition = node('dd', undefined, 'editable');
                definition.append(input);
            }
            item.append(term, definition);
            grid.append(item);
        });
        return grid;
    }

    /* Returns the edited fields only, or null if an input is invalid. */
    function collectChanges() {
        const changes = {};
        for (const entry of detailInputs) {
            if (!entry.input.reportValidity()) return null;
            const value = entry.input.value.trim();
            if (value === entry.original) continue;
            changes[entry.key] = entry.type === 'number' && value !== '' ? Number(value) : value;
        }
        return changes;
    }

    function updateApproveLabel() {
        approveButton.textContent = 'Update & Approve';
    }

    /* ---------- Photo loading ---------- */
    let photoSession = 0;
    let photoUrls = [];

    function releasePhotos() {
        photoSession += 1;
        if (typeof lightbox !== 'undefined' && lightbox.open) lightbox.close();
        photoUrls.forEach((url) => URL.revokeObjectURL(url));
        photoUrls = [];
    }

    function photoCandidates(path) {
        const raw = String(path || '').trim();
        if (!raw) return [];
        if (/^(https?:)?\/\//i.test(raw) || raw.startsWith('data:') || raw.startsWith('blob:')) {
            return [new URL(raw, window.location.href).toString()];
        }
        const clean = raw.replace(/^\/+/, '');
        const candidates = [
            new URL(raw, uploadsRoot),
            new URL(clean, uploadsRoot),
            new URL(clean, adminRoot),
            new URL(`storage/${clean}`, adminRoot),
            new URL(`/${clean}`, window.location.origin),
        ].map((url) => url.toString());
        return [...new Set(candidates)];
    }

    /*
     * The images are fetched with the sign-in token (an <img src> cannot send
     * one) and tried against several likely locations, so protected uploads and
     * differently-rooted paths both work.
     */
    async function fetchPhoto(path, session) {
        const candidates = photoCandidates(path);
        for (const url of candidates) {
            try {
                const headers = {Accept: 'image/*'};
                if (token && new URL(url).origin === window.location.origin) {
                    headers.Authorization = `Bearer ${token}`;
                }
                const response = await fetch(url, {headers});
                if (!response.ok) continue;
                const blob = await response.blob();
                if (!blob.type.startsWith('image/')) continue;
                const objectUrl = URL.createObjectURL(blob);
                if (session !== photoSession) {
                    URL.revokeObjectURL(objectUrl);
                    return null;
                }
                photoUrls.push(objectUrl);
                return {src: objectUrl, tried: candidates};
            } catch {
                // try the next candidate
            }
        }
        // Last resort: let the browser request the first candidate itself.
        return candidates.length ? {src: candidates[0], tried: candidates, direct: true} : null;
    }

    /* ---------- Photo grid + viewer ---------- */
    const lightbox = document.getElementById('approval-lightbox');
    const lightboxStage = document.getElementById('lightbox-stage');
    const lightboxView = document.getElementById('lightbox-view');
    const lightboxTitle = document.getElementById('lightbox-title');
    const lightboxCount = document.getElementById('lightbox-count');
    const lightboxZoomLabel = document.getElementById('lightbox-zoom');
    const lightboxPrev = document.getElementById('lightbox-prev');
    const lightboxNext = document.getElementById('lightbox-next');
    const ZOOM_DEFAULT = 2.5;
    const ZOOM_MIN = 1.5;
    const ZOOM_MAX = 6;
    let activeSlides = [];
    let lightboxIndex = 0;
    let lightboxImage = null;
    let zoomed = false;
    let zoomLevel = ZOOM_DEFAULT;
    let panX = 0;
    let panY = 0;
    let drag = null;
    let dragMoved = false;

    const chevron = (direction) => {
        const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
        svg.setAttribute('viewBox', '0 0 24 24');
        svg.setAttribute('aria-hidden', 'true');
        const path = document.createElementNS('http://www.w3.org/2000/svg', 'path');
        path.setAttribute('d', direction === 'prev' ? 'M15 5l-7 7 7 7' : 'M9 5l7 7-7 7');
        svg.append(path);
        return svg;
    };
    lightboxPrev.append(chevron('prev'));
    lightboxNext.append(chevron('next'));

    /*
     * Zoom + pan. The image fills the stage and is scaled from its top-left
     * corner, so the on-screen position of a point is: pan + zoom * point.
     * Zooming keeps the point under the cursor fixed, and dragging changes pan.
     */
    function clampPan() {
        const w = lightboxStage.clientWidth;
        const h = lightboxStage.clientHeight;
        panX = Math.min(0, Math.max(w - w * zoomLevel, panX));
        panY = Math.min(0, Math.max(h - h * zoomLevel, panY));
    }

    function zoomAt(event, newLevel) {
        const rect = lightboxStage.getBoundingClientRect();
        const x = event.clientX - rect.left;
        const y = event.clientY - rect.top;
        const old = zoomed ? zoomLevel : 1;
        const px = (x - panX) / old;
        const py = (y - panY) / old;
        zoomLevel = newLevel;
        zoomed = true;
        panX = x - newLevel * px;
        panY = y - newLevel * py;
        clampPan();
    }

    function resetZoom() {
        zoomed = false;
        panX = 0;
        panY = 0;
        drag = null;
        dragMoved = false;
        lightboxStage.classList.remove('dragging');
    }

    function applyZoom() {
        if (lightboxImage) {
            lightboxImage.style.transform = zoomed ? `translate(${panX}px, ${panY}px) scale(${zoomLevel})` : 'none';
            lightboxImage.style.cursor = zoomed ? 'grab' : 'zoom-in';
        }
        lightboxZoomLabel.textContent = zoomed ? `${zoomLevel.toFixed(1)}×` : '1×';
    }

    function renderLightbox() {
        const slide = activeSlides[lightboxIndex];
        if (!slide) return;
        resetZoom();
        lightboxImage = null;
        lightboxTitle.textContent = `${slide.label} Photo`;
        lightboxCount.textContent = `${lightboxIndex + 1} / ${activeSlides.length}`;
        lightboxPrev.disabled = lightboxIndex === 0;
        lightboxNext.disabled = lightboxIndex === activeSlides.length - 1;
        if (slide.status === 'ready') {
            const image = document.createElement('img');
            image.alt = `Vehicle ${slide.label.toLowerCase()} view`;
            image.draggable = false;
            image.src = slide.src;
            image.addEventListener('error', () => {
                slide.status = 'error';
                slide.src = '';
                renderLightbox();
                renderGrid();
            }, {once: true});
            lightboxImage = image;
            lightboxView.replaceChildren(image);
        } else {
            const text = slide.status === 'loading' ? 'Loading photo…'
                : slide.status === 'missing' ? `No ${slide.label.toLowerCase()} photo was uploaded.`
                : `The ${slide.label.toLowerCase()} photo could not be loaded. Stored path: ${slide.path}`;
            lightboxView.replaceChildren(node('p', text, `lightbox-message${slide.status === 'error' ? ' error' : ''}`));
        }
        applyZoom();
    }

    function showLightboxPhoto(position) {
        lightboxIndex = Math.max(0, Math.min(activeSlides.length - 1, position));
        renderLightbox();
    }

    function openLightbox(position) {
        lightboxIndex = position;
        if (!lightbox.open) lightbox.showModal();
        renderLightbox();
    }

    lightboxStage.addEventListener('click', (event) => {
        if (!lightboxImage || event.target !== lightboxImage) return;
        if (dragMoved) { dragMoved = false; return; } // finished a drag, not a click
        if (zoomed) {
            resetZoom();
        } else {
            zoomAt(event, zoomLevel);
        }
        applyZoom();
    });
    lightboxStage.addEventListener('wheel', (event) => {
        if (!lightboxImage || !zoomed || event.target.closest('.lightbox-arrow')) return;
        event.preventDefault();
        zoomAt(event, Math.min(ZOOM_MAX, Math.max(ZOOM_MIN, zoomLevel + (event.deltaY < 0 ? 0.5 : -0.5))));
        applyZoom();
    }, {passive: false});

    /* Drag to pan while zoomed in */
    lightboxStage.addEventListener('pointerdown', (event) => {
        dragMoved = false;
        if (!zoomed || !lightboxImage || event.target !== lightboxImage || event.button > 0) return;
        drag = {x: event.clientX, y: event.clientY, panX, panY};
        lightboxStage.classList.add('dragging');
        event.preventDefault();
    });
    window.addEventListener('pointermove', (event) => {
        if (!drag) return;
        const dx = event.clientX - drag.x;
        const dy = event.clientY - drag.y;
        if (Math.abs(dx) > 4 || Math.abs(dy) > 4) dragMoved = true;
        if (!dragMoved) return;
        panX = drag.panX + dx;
        panY = drag.panY + dy;
        clampPan();
        applyZoom();
    });
    const endDrag = () => {
        if (!drag) return;
        drag = null;
        lightboxStage.classList.remove('dragging');
    };
    window.addEventListener('pointerup', endDrag);
    window.addEventListener('pointercancel', endDrag);

    lightboxPrev.addEventListener('click', () => showLightboxPhoto(lightboxIndex - 1));
    lightboxNext.addEventListener('click', () => showLightboxPhoto(lightboxIndex + 1));
    document.getElementById('lightbox-close').addEventListener('click', () => lightbox.close());
    lightbox.addEventListener('click', (event) => {
        if (dragMoved) { dragMoved = false; return; } // a drag that ended over the backdrop
        if (event.target === lightbox) lightbox.close();
    });
    lightbox.addEventListener('keydown', (event) => {
        if (event.key === 'ArrowLeft') { event.preventDefault(); showLightboxPhoto(lightboxIndex - 1); }
        if (event.key === 'ArrowRight') { event.preventDefault(); showLightboxPhoto(lightboxIndex + 1); }
    });
    lightbox.addEventListener('close', () => {
        resetZoom();
        zoomLevel = ZOOM_DEFAULT;
        lightboxImage = null;
        lightboxView.replaceChildren();
    });

    let photoButtons = [];

    function renderGrid() {
        photoButtons.forEach((button, position) => {
            const slide = activeSlides[position];
            const frame = button.firstElementChild;
            if (slide.status === 'ready') {
                const image = document.createElement('img');
                image.alt = `Vehicle ${slide.label.toLowerCase()} view`;
                image.loading = 'lazy';
                image.src = slide.src;
                image.addEventListener('error', () => {
                    slide.status = 'error';
                    slide.src = '';
                    renderGrid();
                }, {once: true});
                frame.replaceChildren(image);
                button.disabled = false;
            } else {
                const text = slide.status === 'loading' ? 'Loading…'
                    : slide.status === 'missing' ? 'No photo uploaded'
                    : 'Photo could not be loaded';
                frame.replaceChildren(node('span', text, 'photo-note'));
                button.disabled = slide.status !== 'error';
            }
        });
    }

    function applicationPhotos(application) {
        activeSlides = [
            ['Front', application.photo_front_path],
            ['Left side', application.photo_left_path],
            ['Right side', application.photo_right_path],
            ['Back', application.photo_back_path],
        ].map(([label, path]) => ({label, path, status: path ? 'loading' : 'missing', src: ''}));
        const session = photoSession;
        const slides = activeSlides;

        const grid = node('div', undefined, 'approval-photos');
        photoButtons = slides.map((slide, position) => {
            const button = node('button', undefined, 'approval-photo');
            button.type = 'button';
            button.setAttribute('aria-label', `Enlarge ${slide.label.toLowerCase()} photo`);
            button.append(node('span', undefined, 'photo-frame'), node('span', slide.label));
            button.addEventListener('click', () => openLightbox(position));
            grid.append(button);
            return button;
        });
        renderGrid();

        slides.forEach((slide, position) => {
            if (!slide.path) return;
            fetchPhoto(slide.path, session).then((result) => {
                if (session !== photoSession) return;
                if (result) {
                    slide.status = 'ready';
                    slide.src = result.src;
                } else {
                    slide.status = 'error';
                }
                renderGrid();
                if (lightbox.open && lightboxIndex === position) renderLightbox();
            });
        });
        return grid;
    }

    function showApplication(application) {
        releasePhotos();
        activeApplication = application;
        const canVerify = application.status === 'Pending' || isDeclined(application);
        approveButton.hidden = !canVerify;
        declineButton.hidden = application.status !== 'Pending';
        finalDeclineButton.hidden = !isDeclined(application);
        reviewContent.replaceChildren(
            applicationPhotos(application),
            detailsGrid(application, canVerify),
        );
        updateApproveLabel();
        reviewDialog.showModal();
    }

    async function loadApplications() {
        list.setAttribute('aria-busy', 'true');
        entries.textContent = 'Loading…';
        list.replaceChildren(messageRow('Loading pending Rider applications…', 'approval-state'));
        try {
            const result = await request('admin/rider-applications.php');
            renderApplications(Array.isArray(result.applications) ? result.applications : []);
        } catch (error) {
            if (error.status === 401) {
                sessionStorage.removeItem(tokenKey);
                window.location.replace(adminRoot);
                return;
            }
            entries.textContent = 'Could not load entries';
            list.replaceChildren(messageRow(error.message, 'approval-state error'));
            showMessage(error.message, true);
        } finally {
            list.setAttribute('aria-busy', 'false');
        }
    }

    async function approveApplication() {
        if (!activeApplication) return;
        const changes = collectChanges();
        if (changes === null) return;
        approveButton.disabled = true;
        try {
            const userId = Number(activeApplication.user_id);
            if (Object.keys(changes).length) {
                await request('admin/rider-applications/update.php', {
                    method: 'POST',
                    body: {user_id: userId, ...changes},
                });
                // Saved: treat the new values as the baseline so a retry does not resend them.
                Object.assign(activeApplication, changes);
                detailInputs.forEach((entry) => {
                    if (entry.key in changes) {
                        entry.original = entry.input.value.trim();
                        entry.input.classList.remove('changed');
                    }
                });
            }
            await request('admin/rider-applications/approve.php', {
                method: 'POST',
                body: {user_id: userId},
            });
            reviewDialog.close();
            activeApplication = null;
            showMessage(Object.keys(changes).length
                ? 'Account information updated and Rider registration approved. The applicant can now switch to Rider.'
                : 'Rider registration approved. The applicant can now switch to Rider.');
            await loadApplications();
        } catch (error) {
            showMessage(error.message, true);
        } finally {
            approveButton.disabled = false;
        }
    }

    renderHead();
    regionSelect.addEventListener('change', () => { page = 1; renderRows(); });
    pageSizeSelect.addEventListener('change', () => {
        pageSize = Number(pageSizeSelect.value) || 100;
        page = 1;
        renderRows();
    });
    prevButton.addEventListener('click', () => {
        if (page > 1) { page--; renderRows(); }
    });
    nextButton.addEventListener('click', () => {
        page++;
        renderRows();
    });
    reviewDialog.addEventListener('close', releasePhotos);

    /* Click on the dimmed area outside the review modal closes it.
       The press must also start outside, so selecting text and releasing outside does not close it. */
    let backdropPress = false;
    const isOutsideReview = (event) => {
        const box = reviewDialog.getBoundingClientRect();
        return event.clientX < box.left || event.clientX > box.right
            || event.clientY < box.top || event.clientY > box.bottom;
    };
    reviewDialog.addEventListener('mousedown', (event) => { backdropPress = isOutsideReview(event); });
    reviewDialog.addEventListener('click', (event) => {
        if (backdropPress && isOutsideReview(event)) reviewDialog.close();
        backdropPress = false;
    });
    document.getElementById('approval-close-review').addEventListener('click', () => reviewDialog.close());
    document.getElementById('approval-close-person').addEventListener('click', () => personDialog.close());
    personDialog.addEventListener('click', (event) => {
        if (event.target === personDialog) personDialog.close();
    });
    async function confirmSignOut() {
        const confirmDialog = document.createElement('dialog');
        confirmDialog.className = 'ceo-confirm-dialog';
        confirmDialog.setAttribute('aria-labelledby', 'approval-sign-out-title');
        const title = document.createElement('h2');
        title.id = 'approval-sign-out-title';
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
    document.getElementById('approval-sign-out').addEventListener('click', async () => {
        if (!await confirmSignOut()) return;
        try {
            await request('auth/logout.php', {method: 'POST'});
        } finally {
            sessionStorage.removeItem(tokenKey);
            window.location.assign(adminRoot);
        }
    });
    confirmDeclineButton.addEventListener('click', confirmDecline);
    document.getElementById('approval-close-decline').addEventListener('click', () => declineDialog.close());
    document.getElementById('approval-cancel-decline').addEventListener('click', () => declineDialog.close());
    async function finalDeclineApplication() {
        if (!activeApplication || !isDeclined(activeApplication)) return;
        const applicant = fullName(activeApplication) || activeApplication.email || 'this applicant';
        if (typeof Swal !== 'undefined') {
            const choice = await Swal.fire({
                target: reviewDialog,
                title: 'Decline Rider application?',
                text: `${applicant}'s application was already initially declined. Declining it now will clear the application so the commuter must fill up from the start again.`,
                icon: 'warning',
                showCancelButton: true,
                confirmButtonText: 'Decline',
                confirmButtonColor: '#e5566b',
                cancelButtonText: 'Cancel',
            });
            if (!choice.isConfirmed) return;
        }
        finalDeclineButton.disabled = true;
        try {
            await request('admin/rider-applications/decline.php', {
                method: 'POST',
                body: {user_id: Number(activeApplication.user_id), final_decline: true},
            });
            reviewDialog.close();
            activeApplication = null;
            showMessage('Application declined. The Commuter will need to fill up the Rider registration from the start.');
            await loadApplications();
        } catch (error) {
            showMessage(error.message, true);
        } finally {
            finalDeclineButton.disabled = false;
        }
    }

    approveButton.addEventListener('click', approveApplication);
    declineButton.addEventListener('click', () => { if (activeApplication) openDecline(activeApplication); });
    finalDeclineButton.addEventListener('click', finalDeclineApplication);

    if (!token) {
        window.location.replace(adminRoot);
        return;
    }
    request('auth/me.php').then((result) => {
        if (result.user.role !== 'NAV') {
            window.location.replace(adminRoot);
            return;
        }
        userLabel.textContent = `${result.user.first_name} ${result.user.last_name}`;
        return loadApplications();
    }).catch((error) => {
        sessionStorage.removeItem(tokenKey);
        showMessage(error.message, true);
        window.location.replace(adminRoot);
    });
})();
</script>
</body>
</html>