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
.eyebrow { margin: 0 0 4px; color: var(--primary); font-size: 11px; font-weight: 800; letter-spacing: .13em; text-transform: uppercase; }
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
.metric-card { min-height: 0; padding: 14px 16px; }
.metric-card strong { display: block; color: var(--primary); font-size: 28px; line-height: 1; }
.metric-card span { display: block; margin-top: 6px; color: var(--muted); font-size: 13px; }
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
.welcome-row { display: flex; align-items: end; justify-content: space-between; gap: 16px; padding: 12px 10px 8px 0; grid-area: header; }
.welcome-row h1 { font-size: 17px; letter-spacing: -.02em; }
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
.navigation button:hover { border-color: var(--hover); background: var(--hover); color: #fff; }
.navigation button.active { border-color: var(--primary); background: var(--primary); color: white; }
.module-content { grid-area: main; display: grid; gap: 12px; min-width: 0; padding: 12px 0 8px; }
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
.earnings-ledger .earnings-zero { background: transparent; color: var(--ink); font-weight: 700; }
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
    <style>
        .navigation-link { display: block; padding: 7px 9px; border: 1px solid var(--line); border-radius: 8px; background: #fff; color: var(--muted); font-size: 13px; font-weight: 700; text-align: center; text-decoration: none; }
        .navigation .navigation-link:hover, .navigation .navigation-link:focus-visible { border-color: var(--hover); background: var(--hover); color: #fff; }
        .navigation-link.active { border-color: var(--hover); background: var(--hover); color: #fff; }
        .navigation-link::first-letter { font-size: 16px; font-weight: 800; }
        .welcome-row h1 { font-size: 17px; letter-spacing: -.02em; text-transform: uppercase; }
        .welcome-row h1::first-letter { font-size: 1.15em; }
        .topbar { position: sticky; top: 0; z-index: 60; background: var(--canvas); }
        .navigation { position: sticky; top: 82px; align-self: start; max-height: calc(100vh - 100px); overflow-y: auto; z-index: 50; }
        .ceo-eye-toggle { position: fixed; left: 20px; bottom: 20px; z-index: 80; display: grid; width: 52px; height: 52px; place-items: center; border: 0; border-radius: 50%; background: var(--primary); color: #fff; box-shadow: 0 8px 24px rgb(15 23 42 / 28%); text-decoration: none; }
        .ceo-eye-toggle:hover, .ceo-eye-toggle:focus-visible { background: var(--hover); color: #fff; transform: translateY(-2px); }
        .ceo-eye-toggle svg { width: 25px; height: 25px; }
        .ceo-toast { position: fixed; z-index: 50; right: 18px; bottom: 18px; max-width: min(460px, calc(100vw - 36px)); padding: 14px 18px; border-radius: 10px; background: var(--primary-dark); color: #fff; }
        .ceo-toast.error { background: var(--danger); }
        .topup-alert-dialog { width: min(480px, calc(100vw - 32px)); max-width: none; padding: 24px; border: 1px solid var(--line); border-radius: 18px; background: var(--surface); color: var(--ink); box-shadow: 0 24px 80px rgb(15 23 42 / 25%); }
        .topup-alert-dialog::backdrop { background: rgb(10 25 23 / 58%); }
        .topup-alert-dialog h2 { margin: 0; }
        .topup-alert-header, .topup-alert-actions { display: flex; align-items: center; justify-content: space-between; gap: 12px; }
        .topup-alert-details { margin: 18px 0; }
        .topup-alert-proof { display: block; max-width: 100%; max-height: 260px; margin: 16px auto 0; border-radius: 10px; object-fit: contain; }
        .topup-alert-actions { justify-content: flex-end; }
        .panel, .card, .table-wrap { border: 1px solid #d2d2d2; border-radius: 4px; background: #fff; box-shadow: none; }
        .earnings-calendar-header { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 12px 16px; border-bottom: 1px solid #d2d2d2; }
        .earnings-calendar-title { font-size: 16px; font-weight: 800; color: #151515; text-align: left; }
        .card.earnings-ledger { margin: 0 !important; padding: 0 !important; overflow: clip; }
        .card.earnings-ledger::before, .card.earnings-ledger::after { content: none !important; display: none !important; }
        .card.earnings-ledger > .table-wrap { margin: 0 !important; border: 0 !important; border-radius: 0 !important; box-shadow: none !important; }
        .card.earnings-ledger table { font-size: 12px; line-height: 1.3; border-collapse: collapse; }
        .card.earnings-ledger th, .card.earnings-ledger td { border: 0; border-bottom: 1px solid #d2d2d2; border-right: 1px solid #d2d2d2; padding: 7px 14px; }
        .card.earnings-ledger td:not(:first-child) { font-weight: 700; }
        .card.earnings-ledger th:last-child, .card.earnings-ledger td:last-child { border-right: 0; }
        .card.earnings-ledger tbody tr:last-child td { border-bottom: 0; }
        .card.earnings-ledger th { background: #f5f5f5; color: #151515; font-size: 10px; font-weight: 800; }
        .card.earnings-ledger thead tr:first-child th {
            position: sticky;
            top: 76px;
            z-index: 30;
            background: #f5f5f5;
            padding-top: 8px;
            padding-bottom: 8px;
            border-top: 0 !important;
            box-shadow: 0 1px 0 #d2d2d2;
        }
        .card.earnings-ledger.past-month thead tr:first-child th {
            top: 0;
        }
        .month-picker { position: relative; display: inline-block; }
        .month-picker-trigger {
            display: inline-flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            min-width: 176px;
            min-height: 36px;
            padding: 6px 10px;
            border: 1px solid #d1d5db;
            border-bottom-color: #8a8d90;
            border-radius: 2px;
            background: #fff;
            color: #151515;
            font-size: 13px;
            font-weight: 700;
            transition: border-color .15s ease;
        }
        .month-picker-trigger:hover,
        .month-picker-trigger:focus-visible {
            border-bottom: 2px solid #0066cc;
            box-shadow: none;
            outline: none;
        }
        .month-picker-trigger svg { width: 16px; height: 16px; color: var(--muted); flex-shrink: 0; }
        .month-picker-popover {
            position: absolute;
            top: calc(100% + 6px);
            right: 0;
            z-index: 90;
            width: 276px;
            padding: 14px;
            border: 1px solid #d2d2d2;
            border-radius: 4px;
            background: #fff;
            box-shadow: 0 8px 24px rgb(15 23 42 / 12%);
        }
        .month-picker-head {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 8px;
            margin-bottom: 12px;
            padding-bottom: 10px;
            border-bottom: 1px solid #f1f5f9;
        }
        .month-picker-year {
            font-size: 15px;
            font-weight: 800;
            color: #0f172a;
        }
        .month-picker-nav {
            display: grid;
            place-items: center;
            width: 30px;
            height: 30px;
            padding: 0;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            background: #f8fafc;
            color: #334155;
            font-size: 15px;
            font-weight: 800;
            line-height: 1;
        }
        .month-picker-nav:hover:not(:disabled) {
            border-color: var(--primary);
            background: #eff6ff;
            color: var(--primary);
        }
        .month-picker-nav:disabled { opacity: .4; cursor: not-allowed; }
        .month-picker-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 6px;
        }
        .month-picker-cell {
            height: 36px;
            padding: 0 6px;
            border: 1px solid transparent;
            border-radius: 9px;
            background: transparent;
            color: #334155;
            font-size: 13px;
            font-weight: 700;
            transition: background .12s ease, color .12s ease;
        }
        .month-picker-cell:hover:not(:disabled) {
            background: #eff6ff;
            color: var(--primary);
        }
        .month-picker-cell.selected {
            background: #0066cc;
            color: #fff;
            border-radius: 3px;
            box-shadow: none;
        }
        .month-picker-cell:disabled {
            color: #cbd5e1;
            cursor: not-allowed;
        }
        .month-picker-foot {
            display: flex;
            justify-content: flex-end;
            margin-top: 12px;
            padding-top: 10px;
            border-top: 1px solid #f1f5f9;
        }
        .month-picker-today {
            padding: 5px 10px;
            border: 0;
            border-radius: 7px;
            background: #eff6ff;
            color: var(--primary);
            font-size: 12px;
            font-weight: 700;
        }
        .month-picker-today:hover { background: #dbeafe; }
        .earnings-calendar-form .button-primary {
            min-height: 36px;
            padding: 6px 16px;
            font-size: 13px;
            font-weight: 700;
            background: #0066cc;
            color: #fff;
            border: 1px solid #0066cc;
            border-radius: 4px;
        }
        .earnings-calendar-form .button-primary:hover,
        .earnings-calendar-form .button-primary:focus-visible {
            background: #004c99;
            border-color: #004c99;
            color: #fff;
        }
        /* Ride commission: peso amount in green */
        .card.earnings-ledger .commission-highlight { color: #1d4ed8 !important; font-weight: 700; }
        @media (max-width: 760px) {
            #workspace { grid-template-columns: 1fr; grid-template-areas: "header" "nav" "main"; }
            .welcome-row { padding: 14px 0 8px; }
            .module-content { padding-top: 0; }
            .topbar { top: 0; }
            .navigation { position: sticky; top: 70px; flex-direction: row; max-height: none; overflow-x: auto; overflow-y: hidden; border-right: 0; border-bottom: 1px solid var(--line); padding: 0 0 12px; background: var(--canvas); }
            .navigation-link { flex: 0 0 auto; }
        }
    </style>
<style>.ceo-eye-toggle .eye-open,.ceo-eye-toggle .eye-pupil{opacity:0;transform:scaleY(.1);transform-box:fill-box;transform-origin:center;transition:opacity .18s ease,transform .18s ease}.ceo-eye-toggle .eye-closed{opacity:1;transition:opacity .18s ease}.ceo-eye-toggle:hover .eye-open,.ceo-eye-toggle:hover .eye-pupil,.ceo-eye-toggle:focus-visible .eye-open,.ceo-eye-toggle:focus-visible .eye-pupil,.ceo-eye-toggle:active .eye-open,.ceo-eye-toggle:active .eye-pupil{opacity:1;transform:scaleY(1)}.ceo-eye-toggle:hover .eye-closed,.ceo-eye-toggle:focus-visible .eye-closed,.ceo-eye-toggle:active .eye-closed{opacity:0}</style><style>.ceo-nav-layout-switch{display:inline-flex;align-items:center;gap:4px}.ceo-nav-layout-switch button{display:grid;place-items:center;min-width:30px;height:30px;padding:0 6px;border:1px solid var(--line);border-radius:8px;background:var(--surface);color:var(--muted);font-size:13px;font-weight:800;line-height:1;cursor:pointer}.ceo-nav-layout-switch button[aria-pressed="true"]{border-color:var(--primary);background:var(--soft);color:var(--primary)}.ceo-nav-layout-switch button:focus-visible{outline:3px solid rgb(29 78 216 / 28%);outline-offset:2px}.topbar.has-ceo-header-navigation{flex-wrap:wrap;gap:8px 12px;padding-bottom:0}.topbar .navigation.ceo-header-navigation{order:3;flex:1 0 100%;display:flex;flex-direction:row;align-items:center;gap:6px;position:static;top:auto;max-width:none;max-height:none;overflow-x:auto;overflow-y:hidden;padding:0 0 10px;border-right:0;border-bottom:1px solid var(--line);background:transparent}.topbar .ceo-header-navigation .navigation-link{flex:0 0 auto}@media(max-width:760px){.topbar.has-ceo-header-navigation{gap:8px 6px}.topbar .navigation.ceo-header-navigation{width:100%;flex-basis:100%}.ceo-nav-layout-switch{gap:2px}.ceo-nav-layout-switch button{min-width:26px;height:28px;padding:0 5px}}</style><style>@media(max-width:760px){.topbar{flex-wrap:wrap;gap:8px 0;padding:8px 0}.topbar .brand{flex:0 0 100%}.topbar .account-area{width:100%;justify-content:flex-end;gap:6px;flex-wrap:wrap}}</style><style>.topbar.has-ceo-header-navigation{flex-wrap:nowrap;align-items:center;gap:12px;min-height:76px;padding:0;background:#0b1f4d;border-bottom-color:#0b1f4d}.topbar.has-ceo-header-navigation .brand{flex:0 0 auto;gap:8px;color:#fff;letter-spacing:0}.topbar.has-ceo-header-navigation .brand small{color:#cbd5e1}.topbar.has-ceo-header-navigation .brand-mark{width:32px;height:32px;border-radius:6px;background:#2563eb;color:#fff}.topbar .navigation.ceo-header-navigation{order:1;align-self:center;align-items:center;flex:1 1 auto;width:auto;min-width:0;justify-content:flex-start;gap:4px;overflow-x:auto;padding:0;border:0;background:transparent}.topbar.has-ceo-header-navigation .account-area{order:2;flex:0 0 auto;margin-left:auto;gap:8px;color:#dbeafe;font-size:12px;white-space:nowrap}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link{padding:5px 7px;border:0;border-radius:4px;background:transparent;color:#e2e8f0;font-size:11px;font-weight:700;white-space:nowrap}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:hover,.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:focus-visible{background:rgb(255 255 255 / 12%);color:#fff}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link.active{border-radius:0;background:transparent;color:#fff;box-shadow:inset 0 -2px #60a5fa}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{gap:3px}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{min-width:28px;height:28px;border-color:rgb(255 255 255 / 25%);background:transparent;color:#f8fafc}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border-color:#2563eb;background:#2563eb;color:#fff}.topbar.has-ceo-header-navigation .button-quiet{min-height:32px;padding:5px 10px;border-color:rgb(255 255 255 / 28%);background:transparent;color:#fff}.topbar.has-ceo-header-navigation .button-quiet:hover{border-color:#2563eb;background:#2563eb;color:#fff}@media(max-width:760px){.topbar.has-ceo-header-navigation{flex-wrap:wrap;gap:8px 0;min-height:0;padding:8px 0 0}.topbar.has-ceo-header-navigation .brand{order:0;flex:0 0 100%;padding:0 12px}.topbar.has-ceo-header-navigation .account-area{order:2;width:100%;flex:0 0 100%;justify-content:flex-end;flex-wrap:wrap;padding:0 12px}.topbar .navigation.ceo-header-navigation{order:3;width:100%;flex:0 0 100%;padding:0 12px 8px;border-bottom:1px solid rgb(255 255 255 / 18%)}}</style><style>.topbar.has-ceo-header-navigation .account-area{gap:10px}.topbar.has-ceo-header-navigation .account-area #ceo-user{color:#dbeafe;font-size:12px;line-height:1}.topbar.has-ceo-header-navigation .account-area .badge{padding:6px 10px;background:#dbeafe;color:#1e40af;line-height:1}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{gap:2px;padding:3px;border:1px solid rgb(255 255 255 / 20%);border-radius:9px;background:rgb(255 255 255 / 8%)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{width:30px;min-width:30px;height:28px;padding:0;border:0;border-radius:6px;background:transparent;color:#dbeafe;transition:background .15s ease,color .15s ease}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:hover{background:rgb(255 255 255 / 12%);color:#fff}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border:1px solid rgb(255 255 255 / 58%);background:transparent;color:#fff;box-shadow:none}.topbar.has-ceo-header-navigation .button-quiet{min-height:34px;padding:6px 12px;border-radius:8px;font-size:12px;font-weight:700;white-space:nowrap}.topbar.has-ceo-header-navigation .button-quiet:focus-visible,.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:focus-visible{outline:2px solid #93c5fd;outline-offset:2px}@media(max-width:760px){.topbar.has-ceo-header-navigation .account-area{gap:7px}}</style><style>.topbar.has-ceo-header-navigation{background:#fff;border-bottom-color:var(--line);color:var(--ink)}.topbar.has-ceo-header-navigation .brand{color:var(--ink)}.topbar.has-ceo-header-navigation .brand small{color:var(--muted)}.topbar.has-ceo-header-navigation .account-area,.topbar.has-ceo-header-navigation .account-area #ceo-user{color:var(--muted)}.topbar.has-ceo-header-navigation .account-area .badge{background:var(--soft);color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link{background:transparent;color:var(--ink)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:hover,.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:focus-visible{background:var(--canvas);color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link.active{border-radius:0;background:transparent;color:var(--primary);box-shadow:inset 0 -2px var(--primary)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{border-color:var(--line);background:var(--canvas)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{border-color:transparent;background:transparent;color:var(--muted)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:hover{background:#e8efff;color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border:1px solid var(--primary);background:transparent;color:var(--primary);box-shadow:none}.topbar.has-ceo-header-navigation .button-quiet{border-color:var(--line);background:#fff;color:var(--ink)}.topbar.has-ceo-header-navigation .button-quiet:hover{border-color:var(--primary);background:var(--soft);color:var(--primary)}.topbar .navigation.ceo-header-navigation{border-bottom-color:var(--line)}@media(max-width:760px){.topbar .navigation.ceo-header-navigation{border-bottom-color:var(--line)}}</style><style>.topbar.has-ceo-header-navigation{gap:20px}.topbar.has-ceo-header-navigation .brand{gap:12px}.topbar .navigation.ceo-header-navigation{gap:12px}.topbar.has-ceo-header-navigation .account-area{gap:12px}@media(max-width:760px){.topbar.has-ceo-header-navigation{gap:8px 0}.topbar .navigation.ceo-header-navigation{gap:8px}.topbar.has-ceo-header-navigation .account-area{gap:7px}}</style><style>body.ceo-nav-in-header #workspace{grid-template-columns:178px minmax(0,1fr);grid-template-areas:"header main" "nav main";grid-template-rows:auto 1fr;column-gap:22px}.ceo-nav-placeholder{grid-area:nav;min-width:0}@media(max-width:760px){body.ceo-nav-in-header #workspace{grid-template-columns:1fr;grid-template-areas:"header" "main";column-gap:0}.ceo-nav-placeholder{display:none}}</style><style>.ceo-confirm-dialog{width:min(380px,calc(100vw - 32px));max-width:none;padding:22px;border:1px solid var(--line);border-radius:12px;background:var(--surface);color:var(--ink);box-shadow:0 24px 80px rgb(15 23 42 / 25%)}.ceo-confirm-dialog::backdrop{background:rgb(15 23 42 / 48%)}.ceo-confirm-dialog h2{margin:0 0 8px;font-size:18px}.ceo-confirm-dialog p{margin:0 0 18px;color:var(--muted);font-size:14px}.ceo-confirm-actions{display:flex;justify-content:flex-end;gap:8px}.ceo-confirm-actions .button{min-width:72px}</style><style>.topbar.has-ceo-header-navigation .brand,.topbar.has-ceo-header-navigation .brand>span,.topbar.has-ceo-header-navigation .account-area,.topbar.has-ceo-header-navigation .account-area>*,.topbar.has-ceo-header-navigation #ceo-user,.topbar.has-ceo-header-navigation .badge,.topbar.has-ceo-header-navigation .ceo-nav-layout-switch,.topbar.has-ceo-header-navigation #ceo-sign-out{flex-shrink:0}.topbar.has-ceo-header-navigation .brand,.topbar.has-ceo-header-navigation #ceo-user,.topbar.has-ceo-header-navigation #ceo-sign-out{white-space:nowrap}.topbar.has-ceo-header-navigation #ceo-sign-out{min-width:78px}.topbar .navigation.ceo-header-navigation{flex:1 1 0%;min-width:0;overflow-x:auto}</style><style>.topbar.has-ceo-header-navigation .brand{flex:0 0 auto;min-width:max-content;gap:12px;letter-spacing:.04em}.topbar.has-ceo-header-navigation .brand-mark{flex:0 0 40px;width:40px;height:40px;border-radius:12px}.topbar.has-ceo-header-navigation .brand>span:not(.brand-mark){flex:0 0 auto;white-space:nowrap}.topbar.has-ceo-header-navigation .account-area{flex:0 0 auto;gap:14px;font-size:14px}.topbar.has-ceo-header-navigation #ceo-user{font-size:14px}.topbar.has-ceo-header-navigation .badge{padding:8px 13px;font-size:12px}.topbar.has-ceo-header-navigation #ceo-sign-out{flex:0 0 auto;min-width:0;min-height:40px;padding:9px 14px;border-radius:9px;font-size:14px;line-height:normal}@media(max-width:760px){.topbar.has-ceo-header-navigation .brand{flex:0 0 100%;min-width:0}.topbar.has-ceo-header-navigation .account-area{flex:0 0 100%;width:100%;min-width:0;gap:7px}}</style><style>@media(min-width:761px){.topbar.has-ceo-header-navigation{display:grid;grid-template-columns:max-content minmax(0,1fr) max-content;grid-template-areas:"brand navigation account";align-items:center;gap:0 20px}.topbar.has-ceo-header-navigation .brand{grid-area:brand}.topbar .navigation.ceo-header-navigation{grid-area:navigation;order:0;justify-self:stretch;flex:none;width:100%;min-width:0}.topbar.has-ceo-header-navigation .account-area{grid-area:account;order:0;justify-self:end;flex:0 0 max-content;width:max-content;margin-left:0}}</style></head>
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
            <div class="ceo-nav-layout-switch" role="group" aria-label="Navigation layout"><button type="button" data-nav-layout="sidebar" aria-label="Show navigation in sidebar" title="Sidebar navigation" aria-pressed="true">II</button><button type="button" data-nav-layout="header" aria-label="Show navigation in header" title="Header navigation" aria-pressed="false">=</button></div><button class="button button-quiet" id="ceo-sign-out" type="button">Sign out</button>
        </div>
    </header>
    <main id="workspace">
        <section class="welcome-row">
            <div><p class="eyebrow">CEO portal</p><h1>DASHBOARD</h1></div>
        </section>
        <nav class="navigation" aria-label="CEO pages">
            <a class="navigation-link active" href="/admin/CEO/dashboard">Dashboard</a>
            <a class="navigation-link" href="/admin/CEO/accounts">Accounts</a>
            <a class="navigation-link" href="/admin/CEO/reports">Reports</a>
            
            <a class="navigation-link" href="/admin/CEO/top-up">Top-up</a>
            <a class="navigation-link" href="/admin/CEO/transactions">Transactions</a>
        </nav>
        <section id="ceo-content" class="module-content" aria-live="polite">
            <p class="empty">Checking your CEO session…</p>
        </section>
    </main>
</div>
<a class="ceo-eye-toggle" href="../CEO/setter" aria-label="Open Setter" title="Open Setter"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path class="eye-open" d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7-10-7-10-7Z"/><circle class="eye-pupil" cx="12" cy="12" r="3"/><path class="eye-closed" d="M3 12c2.2 2.5 5.2 3.8 9 3.8s6.8-1.3 9-3.8"/></svg></a>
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
        monthInput.type = 'hidden';
        monthInput.name = 'month';
        monthInput.value = ledger.month;

        const monthNamesFull = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
        const monthNamesShort = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        const [maxYear, maxMonthNum] = ledger.current_month.split('-').map(Number);

        function formatMonthLabel(ym) {
            const [y, m] = ym.split('-').map(Number);
            return `${monthNamesFull[m - 1] || ''} ${y}`;
        }

        const pickerWrap = element('div', undefined, 'month-picker');
        const pickerTrigger = document.createElement('button');
        pickerTrigger.type = 'button';
        pickerTrigger.className = 'month-picker-trigger';
        pickerTrigger.setAttribute('aria-haspopup', 'dialog');
        pickerTrigger.setAttribute('aria-expanded', 'false');
        pickerTrigger.setAttribute('aria-label', 'Select earnings calendar month');
        const pickerLabel = element('span', formatMonthLabel(ledger.month));
        const calSvg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
        calSvg.setAttribute('viewBox', '0 0 24 24');
        calSvg.setAttribute('fill', 'none');
        calSvg.setAttribute('stroke', 'currentColor');
        calSvg.setAttribute('stroke-width', '2');
        calSvg.setAttribute('stroke-linecap', 'round');
        calSvg.setAttribute('stroke-linejoin', 'round');
        calSvg.setAttribute('aria-hidden', 'true');
        for (const d of ['M8 2v4', 'M16 2v4', 'M3 10h18', 'M5 4h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2z']) {
            const p = document.createElementNS('http://www.w3.org/2000/svg', 'path');
            p.setAttribute('d', d);
            calSvg.appendChild(p);
        }
        pickerTrigger.append(pickerLabel, calSvg);

        const popover = element('div', undefined, 'month-picker-popover');
        popover.hidden = true;

        let viewYear = Number(monthInput.value.split('-')[0]) || maxYear;
        const headRow = element('div', undefined, 'month-picker-head');
        const prevYearBtn = element('button', '‹', 'month-picker-nav');
        prevYearBtn.type = 'button';
        prevYearBtn.setAttribute('aria-label', 'Previous year');
        const yearLabel = element('span', String(viewYear), 'month-picker-year');
        const nextYearBtn = element('button', '›', 'month-picker-nav');
        nextYearBtn.type = 'button';
        nextYearBtn.setAttribute('aria-label', 'Next year');
        headRow.append(prevYearBtn, yearLabel, nextYearBtn);

        const grid = element('div', undefined, 'month-picker-grid');
        const foot = element('div', undefined, 'month-picker-foot');
        const todayBtn = element('button', 'This month', 'month-picker-today');
        todayBtn.type = 'button';
        foot.append(todayBtn);
        popover.append(headRow, grid, foot);

        function renderMonthGrid() {
            yearLabel.textContent = String(viewYear);
            nextYearBtn.disabled = viewYear >= maxYear;
            prevYearBtn.disabled = viewYear <= 2020;
            grid.replaceChildren();
            for (let m = 1; m <= 12; m += 1) {
                const ym = `${viewYear}-${String(m).padStart(2, '0')}`;
                const cell = element('button', monthNamesShort[m - 1], 'month-picker-cell');
                cell.type = 'button';
                if (ym === monthInput.value) cell.classList.add('selected');
                if (viewYear > maxYear || (viewYear === maxYear && m > maxMonthNum)) {
                    cell.disabled = true;
                }
                cell.addEventListener('click', () => {
                    monthInput.value = ym;
                    pickerLabel.textContent = formatMonthLabel(ym);
                    closePopover();
                });
                grid.append(cell);
            }
        }

        function openPopover() {
            viewYear = Number(monthInput.value.split('-')[0]) || maxYear;
            renderMonthGrid();
            popover.hidden = false;
            pickerTrigger.setAttribute('aria-expanded', 'true');
        }

        function closePopover() {
            popover.hidden = true;
            pickerTrigger.setAttribute('aria-expanded', 'false');
        }

        prevYearBtn.addEventListener('click', () => {
            viewYear -= 1;
            renderMonthGrid();
        });
        nextYearBtn.addEventListener('click', () => {
            if (viewYear < maxYear) {
                viewYear += 1;
                renderMonthGrid();
            }
        });
        todayBtn.addEventListener('click', () => {
            monthInput.value = ledger.current_month;
            pickerLabel.textContent = formatMonthLabel(ledger.current_month);
            closePopover();
        });
        pickerTrigger.addEventListener('click', () => {
            if (popover.hidden) openPopover();
            else closePopover();
        });
        document.addEventListener('click', (e) => {
            if (!popover.hidden && !pickerWrap.contains(e.target)) closePopover();
        });
        document.addEventListener('keydown', (e) => {
            if (e.key === 'Escape' && !popover.hidden) closePopover();
        });

        pickerWrap.append(monthInput, pickerTrigger, popover);
        const selectButton = element('button', 'Select', 'button button-primary');
        selectButton.type = 'submit';
        form.append(pickerWrap, selectButton);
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

    async function confirmSignOut(){
 const dialog=document.createElement('dialog');dialog.className='ceo-confirm-dialog';dialog.setAttribute('aria-labelledby','ceo-sign-out-title');
 const title=document.createElement('h2');title.id='ceo-sign-out-title';title.textContent='Sign out?';
 const message=document.createElement('p');message.textContent='Are you sure you want to sign out?';
 const actions=document.createElement('div');actions.className='ceo-confirm-actions';
 const noButton=document.createElement('button');noButton.type='button';noButton.className='button button-quiet';noButton.textContent='No';
 const yesButton=document.createElement('button');yesButton.type='button';yesButton.className='button button-primary';yesButton.textContent='Yes';
 actions.append(noButton,yesButton);dialog.append(title,message,actions);document.body.append(dialog);
 return new Promise(resolve=>{let finished=false;const finish=confirmed=>{if(finished)return;finished=true;dialog.close();dialog.remove();resolve(confirmed)};noButton.addEventListener('click',()=>finish(false));yesButton.addEventListener('click',()=>finish(true));dialog.addEventListener('cancel',event=>{event.preventDefault();finish(false)});dialog.addEventListener('click',event=>{if(event.target===dialog)finish(false)});dialog.showModal()})
}document.getElementById('ceo-sign-out').addEventListener('click', async () => {if(!await confirmSignOut())return;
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
<script nonce="{{ request()->attributes->get('cspNonce') }}">(()=>{const storageKey='ibs-ceo-navigation-layout',nav=document.querySelector('#workspace .navigation'),topbar=document.querySelector('.topbar'),content=document.getElementById('ceo-content'),buttons=document.querySelectorAll('[data-nav-layout]');if(!nav||!topbar||!content||!buttons.length)return;const placeholder=document.createElement('div');placeholder.className='ceo-nav-placeholder';placeholder.setAttribute('aria-hidden','true');function applyLayout(mode,save=false){const headerMode=mode==='header';if(headerMode){nav.classList.add('ceo-header-navigation');content.before(placeholder);topbar.append(nav)}else{nav.classList.remove('ceo-header-navigation');placeholder.remove();content.before(nav)}document.body.classList.toggle('ceo-nav-in-header',headerMode);topbar.classList.toggle('has-ceo-header-navigation',headerMode);buttons.forEach(button=>button.setAttribute('aria-pressed',String(button.dataset.navLayout===mode)));if(save){try{localStorage.setItem(storageKey,mode)}catch{}}}let mode='sidebar';try{if(localStorage.getItem(storageKey)==='header')mode='header'}catch{}applyLayout(mode);buttons.forEach(button=>button.addEventListener('click',()=>applyLayout(button.dataset.navLayout,true)))})();</script><script src="{{ $assetPrefix }}ceo-profile.js" nonce="{{ request()->attributes->get('cspNonce') }}" defer></script></body>
</html>