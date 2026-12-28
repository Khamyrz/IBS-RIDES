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
.navigation-link:not(.active):hover, .navigation-link:not(.active):focus-visible { border-color: var(--hover); color: var(--hover); }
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
    .navigation-link { display: block; padding: 7px 9px; border: 1px solid var(--line); border-radius: 8px; background: #fff; color: var(--muted); font-size: 13px; font-weight: 700; text-decoration: none; }
    .navigation .navigation-link:hover, .navigation .navigation-link:focus-visible { border-color: var(--hover); background: var(--hover); color: #fff; }
    .navigation-link.active { border-color: var(--primary); background: var(--primary); color: #fff; }
    .topbar { position: sticky; top: 0; z-index: 60; background: var(--canvas); }
    .navigation { position: sticky; top: 82px; align-self: start; max-height: calc(100vh - 100px); overflow-y: auto; z-index: 50; }
    .ceo-toast { position: fixed; z-index: 90; right: 18px; bottom: 18px; max-width: min(460px, calc(100vw - 36px)); padding: 14px 18px; border-radius: 10px; background: var(--primary-dark); color: #fff; font-size: 14px; box-shadow: 0 8px 24px rgb(15 23 42 / 25%); }
    .ceo-toast.error { background: var(--danger); }
    .ceo-eye-toggle { position: fixed; left: 20px; bottom: 20px; z-index: 80; display: grid; width: 52px; height: 52px; place-items: center; border: 0; border-radius: 50%; background: var(--primary); color: #fff; box-shadow: 0 8px 24px rgb(15 23 42 / 28%); text-decoration: none; }
    .ceo-eye-toggle:hover, .ceo-eye-toggle:focus-visible { background: var(--primary-dark); color: #fff; transform: translateY(-2px); }
    .ceo-eye-toggle svg { width: 25px; height: 25px; }

    /* Consistent, professional button sizing */
    #ceo-content .button, .setter-dialog .button { display: inline-flex; align-items: center; justify-content: center; gap: 8px; min-height: 42px; min-width: 130px; padding: 0 20px; border-radius: 10px; font-size: 14px; font-weight: 700; line-height: 1; cursor: pointer; transition: background .15s, border-color .15s, color .15s, opacity .15s; }
    #ceo-content .button:disabled, .setter-dialog .button:disabled { opacity: .55; cursor: not-allowed; }
    #ceo-content .button-soft, .setter-dialog .button-soft, .setter-dialog .button-quiet { border: 1px solid var(--line); background: #fff; color: var(--primary); }
    #ceo-content .button-soft:hover, .setter-dialog .button-soft:hover, .setter-dialog .button-quiet:hover { border-color: var(--primary); }
    #ceo-content .button svg { width: 16px; height: 16px; }

    /* Dashboard preview (used inside the customization modal) */
    .customization-dashboard-preview { position: relative; height: 300px; overflow: hidden; border: 1px solid var(--line); border-radius: 14px; background: #edf1f5; transition: background .2s; }
    .customization-dashboard-preview.dark { background: #202833; color: #fff; }
    .customization-dashboard-preview-map { position: absolute; inset: 0; background-image: linear-gradient(28deg, transparent 48%, rgb(160 173 188 / 42%) 49%, rgb(160 173 188 / 42%) 51%, transparent 52%), linear-gradient(145deg, transparent 48%, rgb(160 173 188 / 28%) 49%, rgb(160 173 188 / 28%) 51%, transparent 52%); background-size: 52px 52px, 70px 70px; }
    .customization-dashboard-preview.dark .customization-dashboard-preview-map { background-image: linear-gradient(28deg, transparent 48%, rgb(101 119 139 / 36%) 49%, rgb(101 119 139 / 36%) 51%, transparent 52%), linear-gradient(145deg, transparent 48%, rgb(101 119 139 / 24%) 49%, rgb(101 119 139 / 24%) 51%, transparent 52%); }
    .customization-dashboard-preview-bar { position: absolute; top: 12px; left: 12px; right: 12px; height: 36px; display: flex; align-items: center; justify-content: space-between; padding: 0 12px; border-radius: 9px; background: rgb(255 255 255 / 92%); color: #1b2633; font-size: 11px; font-weight: 800; box-shadow: 0 4px 12px rgb(15 23 42 / 10%); }
    .customization-dashboard-preview.dark .customization-dashboard-preview-bar { background: rgb(18 24 32 / 92%); color: #fff; }
    .customization-dashboard-preview-marker { position: absolute; left: 46%; top: 44%; width: 46px; height: 46px; transform: translate(-50%, -50%); display: grid; place-items: center; }
    .customization-dashboard-preview-marker img { width: 46px; height: 46px; object-fit: contain; }
    .customization-dashboard-preview-marker-default { width: 28px; height: 28px; border: 6px solid currentColor; border-radius: 50% 50% 50% 4px; transform: rotate(-45deg); background: #fff; }
    .customization-dashboard-preview-card { position: absolute; left: 12px; right: 12px; bottom: 12px; padding: 11px 12px 12px; border-radius: 11px; background: rgb(255 255 255 / 94%); color: #1b2633; box-shadow: 0 6px 16px rgb(15 23 42 / 14%); }
    .customization-dashboard-preview.dark .customization-dashboard-preview-card { background: rgb(18 24 32 / 94%); color: #fff; }
    .customization-dashboard-preview-card span { display: block; font-size: 10px; font-weight: 700; opacity: .65; }
    .customization-dashboard-preview-card strong { display: block; margin: 3px 0 9px; font-size: 13px; }
    .customization-dashboard-preview-action { display: grid; place-items: center; height: 28px; border-radius: 8px; color: #fff; font-size: 11px; font-weight: 800; transition: background .2s; }

    /* Pull the content up: tighter page heading and less space above the cards */
    /* Setter layout */
    .setter-stack { display: grid; gap: 12px; width: 100%; max-width: none; margin-left: 0; }
    .setter-card-compact .setter-card-header { flex-wrap: nowrap; gap: 24px; }
    .setter-card-compact .setter-header-actions { flex: none; }
    .setter-card { padding: 24px; }
    .setter-card-compact { padding: 14px 18px; }
    .setter-card-compact .setter-card-header h3 { font-size: 16px; }
    .setter-card-compact .setter-card-meta { margin-top: 6px; }
    .setter-card-header { display: flex; flex-wrap: wrap; align-items: flex-start; justify-content: space-between; gap: 12px; margin-bottom: 20px; padding-bottom: 16px; border-bottom: 1px solid var(--line); }
    .setter-card-compact .setter-card-header { margin: 0; padding: 0; border: 0; align-items: center; }
    .setter-card-header h3 { margin: 0 0 4px; font-size: 18px; }
    .setter-card-header p { margin: 0; max-width: 560px; font-size: 14px; color: var(--muted); }
    .setter-card-meta { display: inline-block; margin-top: 10px; padding: 3px 10px; border: 1px solid var(--line); border-radius: 999px; background: var(--canvas); color: var(--muted); font-size: 12px; font-weight: 700; }
    .setter-header-actions { display: flex; flex-wrap: wrap; align-items: center; gap: 10px; }
    .commission-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(220px, 1fr)); gap: 10px; }
    .commission-field { display: grid; gap: 8px; padding: 10px 12px; border: 1px solid var(--line); border-radius: 12px; background: #fff; }
    .commission-field-heading { display: flex; align-items: center; justify-content: space-between; gap: 8px; }
    .commission-field-heading > span { font-size: 13px; font-weight: 700; color: var(--ink); }
    .setter-row-actions { display: flex; flex-wrap: wrap; align-items: center; gap: 6px; }
    .setter-row-actions .button { min-width: 0 !important; min-height: 34px !important; padding: 0 12px !important; }
    .setter-row-actions .button-danger { border-color: #e4b7b7; color: var(--danger); }
    .setter-row-actions .button-danger:hover:not(:disabled) { border-color: var(--danger); background: #fff5f5; }
    .setter-swal-field { display: grid; gap: 6px; margin: 0 0 12px; color: var(--ink); font-size: 13px; font-weight: 700; text-align: left; }
    .setter-swal-field input, .setter-swal-field select { width: 100%; min-height: 42px; padding: 8px 10px; border: 1px solid var(--line); border-radius: 8px; background: #fff; color: var(--ink); font: inherit; }
    .commission-input { display: flex; align-items: stretch; overflow: hidden; border: 1px solid var(--line); border-radius: 8px; background: #fff; }
    .commission-input:focus-within { border-color: var(--primary); box-shadow: 0 0 0 3px rgb(15 23 42 / 12%); }
    .commission-input b { display: grid; place-items: center; padding: 0 12px; background: var(--canvas); color: var(--muted); font-size: 12px; letter-spacing: .04em; }
    .commission-input input, .setter-dialog .commission-input input, .setter-dialog .commission-input input:focus { flex: 1; min-width: 0; height: 40px; padding: 0 12px; border: 0; outline: 0; box-shadow: none; background: transparent; font-size: 15px; font-weight: 700; text-align: right; }
    .commission-input input[type="number"] { -moz-appearance: textfield; appearance: textfield; }
    .commission-input input[type="number"]::-webkit-outer-spin-button,
    .commission-input input[type="number"]::-webkit-inner-spin-button { -webkit-appearance: none; margin: 0; }
    .setter-actions { display: flex; flex-wrap: wrap; justify-content: flex-end; gap: 12px; margin-top: 24px; padding-top: 20px; border-top: 1px solid var(--line); }
    .setter-hint { margin: 0 auto 0 0; align-self: center; font-size: 13px; color: var(--muted); }

    /* Dialogs (form dialogs and archive dialogs) */
    .setter-dialog { width: min(440px, calc(100vw - 32px)); max-height: 88vh; padding: 28px; border: 1px solid var(--line); border-radius: 18px; background: var(--surface, #fff); color: var(--ink); box-shadow: 0 24px 80px rgb(15 23 42 / 25%); }
    .setter-dialog::backdrop { background: rgb(10 25 23 / 58%); }
    .setter-dialog h2 { margin: 0 0 6px; font-size: 20px; }
    .setter-dialog label { display: grid; gap: 6px; margin-top: 18px; font-size: 13px; font-weight: 700; }
    .setter-dialog input { height: 42px; padding: 0 12px; border: 1px solid var(--line); border-radius: 8px; font-size: 14px; }
    .setter-dialog input:focus { border-color: var(--primary); outline: 0; box-shadow: 0 0 0 3px rgb(15 23 42 / 12%); }
    .setter-dialog .form-actions { display: flex; justify-content: flex-end; gap: 12px; margin-top: 24px; }
    .setter-dialog-error { margin: 0 0 14px; padding: 10px 12px; border-radius: 8px; background: #fff5f5; color: var(--danger); font-size: 13px; font-weight: 600; }
    .setter-dialog .form-actions + .setter-dialog-error { margin-top: 14px; }
    .setter-dialog-error[hidden] { display: none; }

    .setter-dialog-wide { width: min(860px, calc(100vw - 32px)); padding: 0; overflow: auto; }
    .setter-dialog-head { position: sticky; top: 0; z-index: 1; display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 18px 24px; border-bottom: 1px solid var(--line); background: var(--surface, #fff); }
    .setter-dialog-head h2 { margin: 0; font-size: 18px; }
    .setter-dialog-close { padding: 2px 10px; border: 0; background: none; color: var(--ink); font-size: 24px; line-height: 1; cursor: pointer; }
    .setter-dialog-close:hover { color: var(--primary); }
    .setter-dialog-body { padding: 20px 24px 24px; }

    /* ---------- Shared "workbench" modal (customization, commission, top-up accounts) ---------- */
    .cz-dialog { max-height: 92vh; overflow: hidden; }
    .cz-dialog[open] { display: flex; flex-direction: column; }
    .cz-dialog > form { display: flex; flex: 1; flex-direction: column; min-height: 0; }
    .cz-dialog .setter-dialog-head { position: static; padding: 12px 18px; }
    #customization-dialog,
    #mobile-app-control-dialog,
    #passenger-features-dialog { width: min(760px, calc(100vw - 32px)); }
    #mobile-app-control-dialog { height: min(720px, 92vh); }
    #commission-dialog { width: min(580px, calc(100vw - 32px)); }
    #accounts-dialog { width: min(720px, calc(100vw - 32px)); }
    .cz-title { display: flex; align-items: center; gap: 12px; }
    .cz-title-icon { display: grid; flex: none; width: 34px; height: 34px; place-items: center; border-radius: 11px; background: var(--primary); color: #fff; }
    .cz-title-icon svg { width: 18px; height: 18px; }
    .cz-title h2 { margin: 0; font-size: 18px; }
    .cz-title p { margin: 2px 0 0; font-size: 13px; color: var(--muted); }
    .cz-body { flex: 1; min-height: 0; overflow-y: auto; padding: 14px 18px 4px; background: var(--canvas); }
    .cz-body > :last-child { margin-bottom: 12px; }
    .cz-foot { display: flex; flex-wrap: wrap; align-items: center; justify-content: flex-end; gap: 10px; padding: 10px 18px; border-top: 1px solid var(--line); background: var(--surface, #fff); }
    .cz-foot-hint { margin: 0 auto 0 0; font-size: 13px; color: var(--muted); }
    .cz-toolbar { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 10px; margin-bottom: 12px; }
    .cz-toolbar-text { margin: 0; max-width: 420px; font-size: 13px; color: var(--muted); }
    .cz-notice { margin: 0 0 14px; padding: 10px 12px; border: 1px solid #cfe5d6; border-radius: 10px; background: #eef7f1; color: var(--primary-dark); font-size: 13px; font-weight: 700; }
    .cz-notice[hidden] { display: none; }
    .cz-panel { overflow: auto; border: 1px solid var(--line); border-radius: 14px; background: #fff; }
    .cz-panel .table-wrap { margin: 0; }

    /* Passenger feature toggle rows */
    .pf-row { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 14px 16px; }
    .pf-row + .pf-row { border-top: 1px solid var(--line); }
    .pf-info h3 { margin: 0; font-size: 14px; font-weight: 700; }
    .pf-info p { margin: 4px 0 0; font-size: 13px; color: var(--muted); }
    .pf-switch-wrap { display: inline-flex; align-items: center; gap: 10px; flex: none; cursor: pointer; }
    .pf-switch-state { min-width: 24px; font-size: 12px; font-weight: 700; color: var(--muted); text-align: right; }
    .pf-switch-state.is-on { color: var(--primary); }
    .pf-switch { position: relative; display: inline-block; width: 46px; height: 26px; }
    .pf-switch input { position: absolute; opacity: 0; width: 0; height: 0; }
    .pf-slider { position: absolute; inset: 0; border-radius: 999px; background: #cbd5e1; transition: background .18s ease; }
    .pf-slider::before { content: ''; position: absolute; left: 3px; top: 3px; width: 20px; height: 20px; border-radius: 50%; background: #fff; box-shadow: 0 1px 3px rgba(15, 23, 42, .25); transition: transform .18s ease; }
    .pf-switch input:checked + .pf-slider { background: var(--primary); }
    .pf-switch input:checked + .pf-slider::before { transform: translateX(20px); }
    .pf-switch input:focus-visible + .pf-slider { outline: 2px solid var(--primary); outline-offset: 2px; }

    .cz-tabs { display: inline-flex; gap: 4px; padding: 4px; border: 1px solid var(--line); border-radius: 12px; background: #fff; }
    .cz-tab { display: inline-flex; align-items: center; gap: 8px; min-width: 120px; min-height: 38px; padding: 0 16px; justify-content: center; border: 0; border-radius: 9px; background: transparent; color: var(--muted); font: inherit; font-size: 14px; font-weight: 700; cursor: pointer; transition: background .15s, color .15s; }
    .cz-tab:hover { color: var(--primary); }
    .cz-tab[aria-selected="true"] { background: var(--primary); color: #fff; }
    .cz-tab-dot { width: 10px; height: 10px; border-radius: 50%; background: var(--dot, #1D63D8); box-shadow: 0 0 0 2px #fff; }
    .cz-layout { display: grid; grid-template-columns: minmax(0, 1.05fr) minmax(0, 1fr); gap: 14px; margin-top: 12px; align-items: start; }
    .cz-controls { display: grid; gap: 10px; }
    .cz-section { padding: 12px 14px; border: 1px solid var(--line); border-radius: 14px; background: #fff; }
    .cz-section-head { display: flex; align-items: baseline; justify-content: space-between; gap: 10px; margin-bottom: 12px; }
    .cz-section-head strong { font-size: 14px; }
    .cz-section-head span { font-size: 12px; color: var(--muted); }
    .cz-swatches { display: grid; grid-template-columns: repeat(6, 1fr); gap: 10px; }
    .cz-swatch { position: relative; display: grid; aspect-ratio: 1; width: 100%; max-width: 44px; padding: 0; place-items: center; border: 3px solid #fff; border-radius: 50%; box-shadow: 0 0 0 1px var(--line); color: #fff; cursor: pointer; transition: transform .12s, box-shadow .12s; }
    .cz-swatch:hover { transform: scale(1.08); }
    .cz-swatch:focus-visible { outline: 2px solid var(--primary); outline-offset: 3px; }
    .cz-swatch svg { width: 16px; height: 16px; opacity: 0; transform: scale(.5); transition: opacity .12s, transform .12s; }
    .cz-swatch.selected { box-shadow: 0 0 0 2px var(--ink); }
    .cz-swatch.selected svg { opacity: 1; transform: scale(1); }
    .cz-custom { display: flex; align-items: center; gap: 12px; margin-top: 14px; padding-top: 14px; border-top: 1px dashed var(--line); }
    .setter-dialog .cz-custom { margin-top: 14px; display: flex; }
    .cz-custom input[type="color"] { width: 42px; height: 42px; padding: 3px; border: 1px solid var(--line); border-radius: 10px; background: #fff; cursor: pointer; }
    .cz-custom input[type="color"].selected { border-color: var(--ink); box-shadow: 0 0 0 2px var(--ink); }
    .cz-custom-text { display: grid; gap: 2px; font-size: 13px; }
    .cz-custom-text strong { font-size: 13px; }
    .cz-custom-text code { color: var(--muted); font-size: 12px; }
    .cz-modes { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
    .cz-mode { display: grid; gap: 4px; justify-items: center; padding: 10px 6px 9px; border: 1px solid var(--line); border-radius: 11px; background: #fff; color: var(--ink); font: inherit; font-size: 13px; font-weight: 700; cursor: pointer; transition: border-color .15s, background .15s; }
    .cz-mode:hover { border-color: var(--primary); }
    .cz-mode[aria-pressed="true"] { border-color: var(--primary); background: var(--primary); color: #fff; }
    .cz-mode-chip { display: block; width: 34px; height: 22px; border: 1px solid rgb(0 0 0 / 15%); border-radius: 6px; }
    .cz-mode-chip.light { background: linear-gradient(#fff 0 35%, #e8edf2 35%); }
    .cz-mode-chip.dark { background: linear-gradient(#2a3441 0 35%, #1a212b 35%); }
    .cz-mode-chip.auto { background: linear-gradient(90deg, #f4f6f9 50%, #1f2833 50%); }
    .cz-mode small { font-size: 11px; font-weight: 600; opacity: .7; }
    .cz-drop { display: flex; align-items: center; gap: 14px; margin: 0; padding: 12px; border: 1.5px dashed var(--line); border-radius: 12px; background: var(--canvas); cursor: pointer; transition: border-color .15s, background .15s; }
    .setter-dialog .cz-drop { display: flex; margin-top: 0; gap: 14px; }
    .cz-drop:hover, .cz-drop:focus-within { border-color: var(--primary); background: #fff; }
    .cz-drop input { position: absolute; width: 1px; height: 1px; padding: 0; border: 0; opacity: 0; overflow: hidden; clip: rect(0 0 0 0); }
    .cz-drop-preview { display: grid; flex: none; width: 64px; height: 64px; place-items: center; overflow: hidden; border: 1px solid var(--line); border-radius: 12px; background: #fff; }
    .cz-drop-preview img { width: 100%; height: 100%; object-fit: contain; }
    .cz-drop-preview span { font-size: 11px; font-weight: 700; color: var(--muted); }
    .cz-drop-text { display: grid; gap: 3px; font-size: 13px; }
    .cz-drop-text strong { font-size: 13px; color: var(--primary); }
    .cz-drop-text span { font-size: 12px; font-weight: 500; color: var(--muted); }
    .cz-marker-reset { margin-top: 10px; min-height: 34px !important; min-width: 0 !important; padding: 0 12px !important; font-size: 13px !important; }
    .cz-preview-col { position: sticky; top: 0; display: grid; gap: 10px; }
    .cz-preview-col .cz-caption { display: flex; align-items: center; justify-content: space-between; font-size: 13px; font-weight: 700; }
    .cz-preview-col .cz-caption span { font-size: 12px; font-weight: 600; color: var(--muted); }
    @media (max-width: 760px) {
        .cz-layout { grid-template-columns: 1fr; }
        .cz-preview-col { position: static; order: -1; }
        .cz-body { padding: 12px 12px 4px; }
        .cz-dialog .setter-dialog-head, .cz-foot { padding-left: 12px; padding-right: 12px; }
        .cz-tabs { display: flex; }
        .cz-tab { flex: 1; min-width: 0; }
        .cz-foot .button { flex: 1 1 100%; }
        .cz-foot-hint { flex: 1 1 100%; }
        .cz-toolbar .setter-header-actions { width: 100%; }
        .cz-toolbar .setter-header-actions .button { flex: 1 1 auto; }
    }
    @media (prefers-reduced-motion: reduce) {
        .cz-swatch, .cz-swatch svg, .customization-dashboard-preview, .customization-dashboard-preview-action { transition: none; }
    }

    @media (max-width: 760px) {
        .setter-card-compact .setter-card-header { flex-wrap: wrap; }
        .setter-stack { max-width: none; margin-left: 0; }
        #workspace { grid-template-columns: 1fr; grid-template-areas: "header" "nav" "main"; }
        .welcome-row { padding: 14px 0 8px; }
        .module-content { padding-top: 0; }
        .topbar { top: 0; }
        .navigation { position: sticky; top: 70px; flex-direction: row; max-height: none; overflow-x: auto; overflow-y: hidden; border-right: 0; background: var(--canvas); }
        .navigation-link { flex: 0 0 auto; }
        .setter-card { padding: 18px; }
        .setter-actions .button, .setter-dialog .form-actions .button { flex: 1 1 100%; }
        .setter-hint { flex: 1 1 100%; }
    }

    /* Accounts design alignment (clean flat surfaces, slate-white borders, #0066cc actions) */
    .panel, .card, .setter-card {
        border: 1px solid #f1f5f9;
        border-radius: 6px;
        background: #fff;
        box-shadow: 0 4px 20px rgb(226 232 240 / 45%), 0 1px 4px rgb(241 245 249 / 80%);
    }
    .table-wrap {
        border: 1px solid #e2e8f0;
        border-radius: 2px;
        background: #fff;
        box-shadow: none;
    }
    table {
        font-size: 11px;
        line-height: 1.25;
        background: #fff;
    }
    th, td {
        padding: 5px 8px;
        border: 1px solid #e2e8f0;
        color: #151515;
        vertical-align: middle;
    }
    th {
        background: #f8fafc;
        color: #151515;
        font-size: 9px;
        font-weight: 800;
        text-align: center;
    }
    tbody tr:nth-child(even) { background: #fafafa; }
    tbody tr:hover { background: #f0f7ff; }
    .button { min-height: 36px; padding: 6px 14px; border-radius: 4px; }
    .button-primary { background: #0066cc; border-color: #0066cc; color: #fff; }
    .button-primary:hover { background: #004c99; border-color: #004c99; }
    .button-quiet { border-color: #d2d2d2; background: #fff; color: #151515; }
    .button-quiet:hover { background: #f5f5f5; }
    .button-soft { border-color: #bfdbfe; background: #eff6ff; color: #0066cc; }
    .setter-dialog { border-radius: 6px; border: 1px solid #d2d2d2; background: #fff; }
    .setter-dialog input,
    .setter-swal-field input,
    .setter-swal-field select,
    .commission-input {
        border: 1px solid #d1d5db;
        border-bottom-color: #8a8d90;
        border-radius: 2px;
        background: #fff;
    }
    .setter-dialog input:focus,
    .setter-swal-field input:focus,
    .setter-swal-field select:focus,
    .commission-input:focus-within {
        outline: none;
        box-shadow: none;
        border-bottom: 2px solid #0066cc;
    }
</style>
<style>.navigation-link::first-letter { font-size: 16px; font-weight: 800; } .welcome-row h1 { font-size: 17px; letter-spacing: -.02em; text-transform: uppercase; } .welcome-row h1::first-letter { font-size: 1.15em; }</style><style>.ceo-eye-toggle .eye-open,.ceo-eye-toggle .eye-pupil{opacity:0;transform:scaleY(.1);transform-box:fill-box;transform-origin:center;transition:opacity .18s ease,transform .18s ease}.ceo-eye-toggle .eye-closed{opacity:1;transition:opacity .18s ease}.ceo-eye-toggle:hover .eye-open,.ceo-eye-toggle:hover .eye-pupil,.ceo-eye-toggle:focus-visible .eye-open,.ceo-eye-toggle:focus-visible .eye-pupil,.ceo-eye-toggle:active .eye-open,.ceo-eye-toggle:active .eye-pupil{opacity:1;transform:scaleY(1)}.ceo-eye-toggle:hover .eye-closed,.ceo-eye-toggle:focus-visible .eye-closed,.ceo-eye-toggle:active .eye-closed{opacity:0}</style><style>.ceo-nav-layout-switch{display:inline-flex;align-items:center;gap:4px}.ceo-nav-layout-switch button{display:grid;place-items:center;min-width:30px;height:30px;padding:0 6px;border:1px solid var(--line);border-radius:8px;background:var(--surface);color:var(--muted);font-size:13px;font-weight:800;line-height:1;cursor:pointer}.ceo-nav-layout-switch button[aria-pressed="true"]{border-color:var(--primary);background:var(--soft);color:var(--primary)}.ceo-nav-layout-switch button:focus-visible{outline:3px solid rgb(29 78 216 / 28%);outline-offset:2px}.topbar.has-ceo-header-navigation{flex-wrap:wrap;gap:8px 12px;padding-bottom:0}.topbar .navigation.ceo-header-navigation{order:3;flex:1 0 100%;display:flex;flex-direction:row;align-items:center;gap:6px;position:static;top:auto;max-width:none;max-height:none;overflow-x:auto;overflow-y:hidden;padding:0 0 10px;border-right:0;border-bottom:1px solid var(--line);background:transparent}.topbar .ceo-header-navigation .navigation-link{flex:0 0 auto}@media(max-width:760px){.topbar.has-ceo-header-navigation{gap:8px 6px}.topbar .navigation.ceo-header-navigation{width:100%;flex-basis:100%}.ceo-nav-layout-switch{gap:2px}.ceo-nav-layout-switch button{min-width:26px;height:28px;padding:0 5px}}</style><style>@media(max-width:760px){.topbar{flex-wrap:wrap;gap:8px 0;padding:8px 0}.topbar .brand{flex:0 0 100%}.topbar .account-area{width:100%;justify-content:flex-end;gap:6px;flex-wrap:wrap}}</style><style>.topbar.has-ceo-header-navigation{flex-wrap:nowrap;align-items:center;gap:12px;min-height:76px;padding:0;background:#0b1f4d;border-bottom-color:#0b1f4d}.topbar.has-ceo-header-navigation .brand{flex:0 0 auto;gap:8px;color:#fff;letter-spacing:0}.topbar.has-ceo-header-navigation .brand small{color:#cbd5e1}.topbar.has-ceo-header-navigation .brand-mark{width:32px;height:32px;border-radius:6px;background:#2563eb;color:#fff}.topbar .navigation.ceo-header-navigation{order:1;align-self:center;align-items:center;flex:1 1 auto;width:auto;min-width:0;justify-content:flex-start;gap:4px;overflow-x:auto;padding:0;border:0;background:transparent}.topbar.has-ceo-header-navigation .account-area{order:2;flex:0 0 auto;margin-left:auto;gap:8px;color:#dbeafe;font-size:12px;white-space:nowrap}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link{padding:5px 7px;border:0;border-radius:4px;background:transparent;color:#e2e8f0;font-size:11px;font-weight:700;white-space:nowrap}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:hover,.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:focus-visible{background:rgb(255 255 255 / 12%);color:#fff}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link.active{border-radius:0;background:transparent;color:#fff;box-shadow:inset 0 -2px #60a5fa}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{gap:3px}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{min-width:28px;height:28px;border-color:rgb(255 255 255 / 25%);background:transparent;color:#f8fafc}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border-color:#2563eb;background:#2563eb;color:#fff}.topbar.has-ceo-header-navigation .button-quiet{min-height:32px;padding:5px 10px;border-color:rgb(255 255 255 / 28%);background:transparent;color:#fff}.topbar.has-ceo-header-navigation .button-quiet:hover{border-color:#2563eb;background:#2563eb;color:#fff}@media(max-width:760px){.topbar.has-ceo-header-navigation{flex-wrap:wrap;gap:8px 0;min-height:0;padding:8px 0 0}.topbar.has-ceo-header-navigation .brand{order:0;flex:0 0 100%;padding:0 12px}.topbar.has-ceo-header-navigation .account-area{order:2;width:100%;flex:0 0 100%;justify-content:flex-end;flex-wrap:wrap;padding:0 12px}.topbar .navigation.ceo-header-navigation{order:3;width:100%;flex:0 0 100%;padding:0 12px 8px;border-bottom:1px solid rgb(255 255 255 / 18%)}}</style><style>.topbar.has-ceo-header-navigation .account-area{gap:10px}.topbar.has-ceo-header-navigation .account-area #ceo-user{color:#dbeafe;font-size:12px;line-height:1}.topbar.has-ceo-header-navigation .account-area .badge{padding:6px 10px;background:#dbeafe;color:#1e40af;line-height:1}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{gap:2px;padding:3px;border:1px solid rgb(255 255 255 / 20%);border-radius:9px;background:rgb(255 255 255 / 8%)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{width:30px;min-width:30px;height:28px;padding:0;border:0;border-radius:6px;background:transparent;color:#dbeafe;transition:background .15s ease,color .15s ease}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:hover{background:rgb(255 255 255 / 12%);color:#fff}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border:1px solid rgb(255 255 255 / 58%);background:transparent;color:#fff;box-shadow:none}.topbar.has-ceo-header-navigation .button-quiet{min-height:34px;padding:6px 12px;border-radius:8px;font-size:12px;font-weight:700;white-space:nowrap}.topbar.has-ceo-header-navigation .button-quiet:focus-visible,.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:focus-visible{outline:2px solid #93c5fd;outline-offset:2px}@media(max-width:760px){.topbar.has-ceo-header-navigation .account-area{gap:7px}}</style><style>.topbar.has-ceo-header-navigation{background:#fff;border-bottom-color:var(--line);color:var(--ink)}.topbar.has-ceo-header-navigation .brand{color:var(--ink)}.topbar.has-ceo-header-navigation .brand small{color:var(--muted)}.topbar.has-ceo-header-navigation .account-area,.topbar.has-ceo-header-navigation .account-area #ceo-user{color:var(--muted)}.topbar.has-ceo-header-navigation .account-area .badge{background:var(--soft);color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link{background:transparent;color:var(--ink)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:hover,.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:focus-visible{background:var(--canvas);color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link.active{border-radius:0;background:transparent;color:var(--primary);box-shadow:inset 0 -2px var(--primary)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{border-color:var(--line);background:var(--canvas)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{border-color:transparent;background:transparent;color:var(--muted)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:hover{background:#e8efff;color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border:1px solid var(--primary);background:transparent;color:var(--primary);box-shadow:none}.topbar.has-ceo-header-navigation .button-quiet{border-color:var(--line);background:#fff;color:var(--ink)}.topbar.has-ceo-header-navigation .button-quiet:hover{border-color:var(--primary);background:var(--soft);color:var(--primary)}.topbar .navigation.ceo-header-navigation{border-bottom-color:var(--line)}@media(max-width:760px){.topbar .navigation.ceo-header-navigation{border-bottom-color:var(--line)}}</style><style>.topbar.has-ceo-header-navigation{gap:20px}.topbar.has-ceo-header-navigation .brand{gap:12px}.topbar .navigation.ceo-header-navigation{gap:12px}.topbar.has-ceo-header-navigation .account-area{gap:12px}@media(max-width:760px){.topbar.has-ceo-header-navigation{gap:8px 0}.topbar .navigation.ceo-header-navigation{gap:8px}.topbar.has-ceo-header-navigation .account-area{gap:7px}}</style><style>body.ceo-nav-in-header #workspace{grid-template-columns:178px minmax(0,1fr);grid-template-areas:"header main" "nav main";grid-template-rows:auto 1fr;column-gap:22px}.ceo-nav-placeholder{grid-area:nav;min-width:0}@media(max-width:760px){body.ceo-nav-in-header #workspace{grid-template-columns:1fr;grid-template-areas:"header" "main";column-gap:0}.ceo-nav-placeholder{display:none}}</style><style>.ceo-confirm-dialog{width:min(380px,calc(100vw - 32px));max-width:none;padding:22px;border:1px solid var(--line);border-radius:12px;background:var(--surface);color:var(--ink);box-shadow:0 24px 80px rgb(15 23 42 / 25%)}.ceo-confirm-dialog::backdrop{background:rgb(15 23 42 / 48%)}.ceo-confirm-dialog h2{margin:0 0 8px;font-size:18px}.ceo-confirm-dialog p{margin:0 0 18px;color:var(--muted);font-size:14px}.ceo-confirm-actions{display:flex;justify-content:flex-end;gap:8px}.ceo-confirm-actions .button{min-width:72px}</style><style>.topbar.has-ceo-header-navigation .brand,.topbar.has-ceo-header-navigation .brand>span,.topbar.has-ceo-header-navigation .account-area,.topbar.has-ceo-header-navigation .account-area>*,.topbar.has-ceo-header-navigation #ceo-user,.topbar.has-ceo-header-navigation .badge,.topbar.has-ceo-header-navigation .ceo-nav-layout-switch,.topbar.has-ceo-header-navigation #ceo-sign-out{flex-shrink:0}.topbar.has-ceo-header-navigation .brand,.topbar.has-ceo-header-navigation #ceo-user,.topbar.has-ceo-header-navigation #ceo-sign-out{white-space:nowrap}.topbar.has-ceo-header-navigation #ceo-sign-out{min-width:78px}.topbar .navigation.ceo-header-navigation{flex:1 1 0%;min-width:0;overflow-x:auto}</style><style>.topbar.has-ceo-header-navigation .brand{flex:0 0 auto;min-width:max-content;gap:12px;letter-spacing:.04em}.topbar.has-ceo-header-navigation .brand-mark{flex:0 0 40px;width:40px;height:40px;border-radius:12px}.topbar.has-ceo-header-navigation .brand>span:not(.brand-mark){flex:0 0 auto;white-space:nowrap}.topbar.has-ceo-header-navigation .account-area{flex:0 0 auto;gap:14px;font-size:14px}.topbar.has-ceo-header-navigation #ceo-user{font-size:14px}.topbar.has-ceo-header-navigation .badge{padding:8px 13px;font-size:12px}.topbar.has-ceo-header-navigation #ceo-sign-out{flex:0 0 auto;min-width:0;min-height:40px;padding:9px 14px;border-radius:9px;font-size:14px;line-height:normal}@media(max-width:760px){.topbar.has-ceo-header-navigation .brand{flex:0 0 100%;min-width:0}.topbar.has-ceo-header-navigation .account-area{flex:0 0 100%;width:100%;min-width:0;gap:7px}}</style><style>@media(min-width:761px){.topbar.has-ceo-header-navigation{display:grid;grid-template-columns:max-content minmax(0,1fr) max-content;grid-template-areas:"brand navigation account";align-items:center;gap:0 20px}.topbar.has-ceo-header-navigation .brand{grid-area:brand}.topbar .navigation.ceo-header-navigation{grid-area:navigation;order:0;justify-self:stretch;flex:none;width:100%;min-width:0}.topbar.has-ceo-header-navigation .account-area{grid-area:account;order:0;justify-self:end;flex:0 0 max-content;width:max-content;margin-left:0}}</style></head>
<body>
<div class="shell">
    <header class="topbar">
        <a class="brand" href="{{ $assetPrefix }}index">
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
            <div><p class="eyebrow">CEO portal</p><h1>Setter</h1></div>
        </section>
        <nav class="navigation" aria-label="CEO pages">
            <a class="navigation-link" href="../CEO/dashboard">Dashboard</a>
            <a class="navigation-link" href="../CEO/accounts">Accounts</a>
            <a class="navigation-link" href="../CEO/cms">CMS</a>
            
            <a class="navigation-link" href="../CEO/top-up">Top-up</a>
            <a class="navigation-link" href="../CEO/transactions">Transactions</a>
        </nav>
        <section id="ceo-content" class="module-content">
            <p class="empty">Loading commission settings…</p>
        </section>
    </main>
</div>
<a class="ceo-eye-toggle" href="../CEO/setter" aria-label="Open Setter" title="Open Setter"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path class="eye-open" d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7-10-7-10-7Z"/><circle class="eye-pupil" cx="12" cy="12" r="3"/><path class="eye-closed" d="M3 12c2.2 2.5 5.2 3.8 9 3.8s6.8-1.3 9-3.8"/></svg></a>

<!-- Commission per ride -->
<dialog id="commission-dialog" class="setter-dialog setter-dialog-wide cz-dialog" aria-labelledby="commission-title">
    <form id="commission-form">
        <div class="setter-dialog-head">
            <div class="cz-title">
                <span class="cz-title-icon" aria-hidden="true">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="6" width="18" height="12" rx="2"/><circle cx="12" cy="12" r="2.6"/><path d="M6.5 9.5v.01M17.5 14.5v.01"/></svg>
                </span>
                <div>
                    <h2 id="commission-title">Commission per ride</h2>
                    <p>Both the Rider and Commuter are charged this amount when a ride is accepted.</p>
                </div>
            </div>
            <button class="setter-dialog-close" type="button" data-close-dialog aria-label="Close">&times;</button>
        </div>
        <div class="cz-body">
            <div class="cz-toolbar">
                <p class="cz-toolbar-text">Set the amount charged for each vehicle type.</p>
                <div class="setter-header-actions">
                    <button class="button button-soft" id="commission-archive-open" type="button">Currently set</button>
                    <button class="button button-soft" id="vehicle-type-open" type="button">+ Add vehicle type</button>
                </div>
            </div>
            <p class="cz-notice" id="commission-notice" role="status" hidden></p>
            <p class="setter-dialog-error" role="alert" hidden></p>
            <div class="commission-grid" id="commission-grid"></div>
        </div>
        <div class="cz-foot">
            <p class="cz-foot-hint">Changes apply to rides accepted after saving.</p>
            <button class="button button-soft" id="commission-reset" type="button">Reset</button>
            <button class="button button-primary" id="commission-save" type="submit">Save commission</button>
        </div>
    </form>
</dialog>

<!-- Top-up receive accounts -->
<dialog id="accounts-dialog" class="setter-dialog setter-dialog-wide cz-dialog" data-backdrop-close aria-labelledby="accounts-title">
    <div class="setter-dialog-head">
        <div class="cz-title">
            <span class="cz-title-icon" aria-hidden="true">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M3 10 12 4l9 6"/><path d="M5 10v7M9.5 10v7M14.5 10v7M19 10v7"/><path d="M3 20h18"/></svg>
            </span>
            <div>
                <h2 id="accounts-title">Top-up receive accounts</h2>
                <p>Accounts saved here appear in the Rider and Commuter top-up forms.</p>
            </div>
        </div>
        <button class="setter-dialog-close" type="button" data-close-dialog aria-label="Close">&times;</button>
    </div>
    <div class="cz-body">
        <div class="cz-toolbar">
            <p class="cz-toolbar-text">Deactivating an account hides it from new top-ups. Existing requests are kept.</p>
            <div class="setter-header-actions">
                <button class="button button-soft" id="account-add-open" type="button">+ Add account</button>
            </div>
        </div>
        <p class="cz-notice" id="accounts-notice" role="status" hidden></p>
        <div class="cz-panel" id="accounts-body"></div>
    </div>
    <div class="cz-foot">
        <button class="button button-soft" type="button" data-close-dialog>Close</button>
    </div>
</dialog>

<!-- Mobile App Control -->
<dialog id="mobile-app-control-dialog" class="setter-dialog setter-dialog-wide cz-dialog" data-backdrop-close aria-labelledby="mobile-app-control-title">
    <div class="setter-dialog-head">
        <div class="cz-title">
            <span class="cz-title-icon" aria-hidden="true">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="7" y="2" width="10" height="20" rx="2"/><path d="M12 18h.01"/></svg>
            </span>
            <div>
                <h2 id="mobile-app-control-title">Mobile App Control</h2>
                <p>Manage mobile app controls for the Rider and Commuter apps.</p>
            </div>
        </div>
        <button class="setter-dialog-close" type="button" data-close-dialog aria-label="Close">&times;</button>
    </div>
    <div class="cz-body">
        <div class="setter-stack" id="mobile-app-control-body">
            <section class="card setter-card setter-card-compact">
                <div class="setter-card-header">
                    <div>
                        <h3>Dashboard customization</h3>
                        <p>Choose how the Rider and Commuter dashboards look.</p>
                    </div>
                    <div class="setter-header-actions">
                        <button class="button button-soft" id="mobile-app-customization-open" type="button">Customize</button>
                    </div>
                </div>
            </section>
            <section class="card setter-card setter-card-compact">
                <div class="setter-card-header">
                    <div>
                        <h3>Passenger Features</h3>
                        <p>Manage features available to Commuters in the mobile app.</p>
                    </div>
                    <div class="setter-header-actions">
                        <button class="button button-soft" id="mobile-app-passenger-features-open" type="button">Manage</button>
                    </div>
                </div>
            </section>
        </div>
    </div>
    <div class="cz-foot">
        <button class="button button-soft" type="button" data-close-dialog>Close</button>
    </div>
</dialog>

<!-- Dashboard customization (stacked inside Mobile App Control) -->
<dialog id="customization-dialog" class="setter-dialog setter-dialog-wide cz-dialog" data-backdrop-close aria-labelledby="customization-title">
    <div class="setter-dialog-head">
        <div class="cz-title">
            <span class="cz-title-icon" aria-hidden="true">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3a9 9 0 1 0 0 18c1.1 0 2-.9 2-2 0-.5-.2-1-.5-1.3-.3-.4-.5-.8-.5-1.3 0-1.1.9-2 2-2h2.4A3.6 3.6 0 0 0 21 11C21 6.6 17 3 12 3Z"/><circle cx="7.5" cy="11" r="1"/><circle cx="10.5" cy="7" r="1"/><circle cx="15" cy="7.5" r="1"/></svg>
            </span>
            <div>
                <h2 id="customization-title">Dashboard customization</h2>
                <p>Choose how the Rider and Commuter dashboards look.</p>
            </div>
        </div>
        <button class="setter-dialog-close" type="button" data-close-dialog aria-label="Close">&times;</button>
    </div>
    <div class="cz-body">
        <div class="cz-tabs" id="customization-tabs" role="tablist" aria-label="Dashboard"></div>
        <div id="customization-preview"></div>
    </div>
    <div class="cz-foot">
        <p class="cz-foot-hint">Changes apply to both apps after you save.</p>
        <button class="button button-soft" id="customization-reset" type="button">Reset both</button>
        <button class="button button-primary" id="customization-save" type="button">Save customization</button>
    </div>
</dialog>

<!-- Passenger Features (stacked inside Mobile App Control) -->
<dialog id="passenger-features-dialog" class="setter-dialog setter-dialog-wide cz-dialog" data-backdrop-close aria-labelledby="passenger-features-title">
    <div class="setter-dialog-head">
        <div class="cz-title">
            <span class="cz-title-icon" aria-hidden="true">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
            </span>
            <div>
                <h2 id="passenger-features-title">Passenger Features</h2>
                <p>Manage features available to Commuters in the mobile app.</p>
            </div>
        </div>
        <button class="setter-dialog-close" type="button" data-close-dialog aria-label="Close">&times;</button>
    </div>
    <div class="cz-body">
        <div class="cz-panel" id="passenger-features-body">
            <div class="pf-row">
                <div class="pf-info">
                    <h3>Direct Search</h3>
                    <p>Allow Commuters to type and search a destination in the "To location" field.</p>
                </div>
                <label class="pf-switch-wrap" for="passenger-feature-direct-search">
                    <span class="pf-switch-state" id="passenger-feature-direct-search-state">On</span>
                    <span class="pf-switch">
                        <input id="passenger-feature-direct-search" type="checkbox" checked>
                        <span class="pf-slider" aria-hidden="true"></span>
                    </span>
                </label>
            </div>
        </div>
    </div>
    <div class="cz-foot">
        <p class="cz-foot-hint">Changes apply to the Commuter app after you save.</p>
        <button class="button button-soft" type="button" data-close-dialog>Close</button>
        <button class="button button-primary" id="passenger-features-save" type="button">Save features</button>
    </div>
</dialog>

<!-- Add vehicle type -->
<dialog id="vehicle-type-dialog" class="account-create-dialog setter-dialog" aria-labelledby="vehicle-type-title">
    <form id="vehicle-type-form">
        <h2 id="vehicle-type-title">Add vehicle type</h2>
        <p class="muted">New types start with a commission of PHP 0.00 per ride. You can update it afterwards.</p>
        <label>Vehicle type name
            <input name="name" maxlength="80" required autocomplete="off" placeholder="E-Bike">
        </label>
        <p class="setter-dialog-error" role="alert" hidden></p>
        <div class="form-actions">
            <button class="button button-quiet" id="vehicle-type-cancel" type="button">Cancel</button>
            <button class="button button-primary" type="submit">Add vehicle type</button>
        </div>
    </form>
</dialog>

<!-- Add top-up receive account -->
<dialog id="account-add-dialog" class="account-create-dialog setter-dialog" aria-labelledby="account-add-title">
    <form id="account-add-form">
        <h2 id="account-add-title">Add top-up account</h2>
        <p class="muted">Accounts saved here appear in the Rider and Commuter top-up forms.</p>
        <label>Bank / service name
            <input name="name" maxlength="80" required autocomplete="off" placeholder="e.g. BDO or GCash">
        </label>
        <label>Account holder
            <input name="account_name" maxlength="160" required autocomplete="off" placeholder="Account holder">
        </label>
        <label>Account number
            <input name="account_number" maxlength="11" minlength="11" pattern="[0-9]{11}" inputmode="numeric" required autocomplete="off" placeholder="11-digit account number" title="Enter exactly 11 digits">
        </label>
        <p class="setter-dialog-error" role="alert" hidden></p>
        <div class="form-actions">
            <button class="button button-quiet" id="account-add-cancel" type="button">Cancel</button>
            <button class="button button-primary" type="submit">Add account</button>
        </div>
    </form>
</dialog>

<!-- Commission: currently set -->
<dialog id="commission-archive-dialog" class="setter-dialog setter-dialog-wide" data-backdrop-close aria-labelledby="commission-archive-title">
    <div class="setter-dialog-head">
        <h2 id="commission-archive-title">Currently set</h2>
        <button class="setter-dialog-close" type="button" data-close-dialog aria-label="Close">&times;</button>
    </div>
    <div class="setter-dialog-body" id="commission-archive-body"></div>
</dialog>

<div class="ceo-toast" id="ceo-toast" role="status" hidden></div>
<script src="{{ $assetPrefix }}vendor/sweetalert2.all.min.js"></script>
<script nonce="{{ request()->attributes->get('cspNonce') }}">
(() => {
    'use strict';
    const tokenKey = 'ibs-token';
    const token = sessionStorage.getItem(tokenKey);
    const adminRoot = new URL('../', window.location.href);
    const apiRoot = new URL('../api/', adminRoot);
    const content = document.getElementById('ceo-content');
    const toast = document.getElementById('ceo-toast');
    const vehicleTypeDialog = document.getElementById('vehicle-type-dialog');
    const vehicleTypeForm = document.getElementById('vehicle-type-form');
    const accountAddDialog = document.getElementById('account-add-dialog');
    const accountAddForm = document.getElementById('account-add-form');
    const commissionDialog = document.getElementById('commission-dialog');
    const commissionForm = document.getElementById('commission-form');
    const commissionGrid = document.getElementById('commission-grid');
    const commissionNotice = document.getElementById('commission-notice');
    const commissionReset = document.getElementById('commission-reset');
    const commissionSave = document.getElementById('commission-save');
    const commissionArchiveDialog = document.getElementById('commission-archive-dialog');
    const commissionArchiveBody = document.getElementById('commission-archive-body');
    const accountsDialog = document.getElementById('accounts-dialog');
    const accountsBody = document.getElementById('accounts-body');
    const accountsNotice = document.getElementById('accounts-notice');
    const customizationDialog = document.getElementById('customization-dialog');
    const customizationPreview = document.getElementById('customization-preview');
    const customizationTabs = document.getElementById('customization-tabs');
    const mobileAppControlDialog = document.getElementById('mobile-app-control-dialog');
    const passengerFeaturesDialog = document.getElementById('passenger-features-dialog');
    let timer;

    function msg(text, error = false) {
        toast.textContent = text;
        toast.classList.toggle('error', error);
        toast.hidden = false;
        clearTimeout(timer);
        timer = setTimeout(() => { toast.hidden = true; }, 6000);
    }

    /* Errors inside an open dialog are shown in the dialog, because a toast would sit behind it. */
    function dialogError(form, message) {
        const box = form.querySelector('.setter-dialog-error');
        if (!box) { if (message) msg(message, true); return; }
        box.textContent = message || '';
        box.hidden = !message;
    }

    /* Success messages inside a modal, for the same reason. */
    function flashNotice(node, text) {
        node.textContent = text;
        node.hidden = false;
        clearTimeout(node._timer);
        node._timer = setTimeout(() => { node.hidden = true; }, 6000);
    }

    function openFormDialog(dialog, form) {
        dialogError(form, '');
        dialog.showModal();
        const first = form.querySelector('input');
        if (first) first.focus();
    }

    /*
     * SweetAlert pop-ups cannot appear above an open <dialog>, so the modal
     * is closed while the pop-up runs and opened again afterwards.
     */
    async function runOutside(dialog, action) {
        dialog.close();
        try { await action(); }
        finally { dialog.showModal(); }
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
        let data;
        try { data = await response.json(); }
        catch {
            const error = new Error(`Unreadable server response (${response.status}).`);
            error.status = response.status;
            throw error;
        }
        if (!response.ok) {
            const error = new Error(data.message || data.error || `Request failed (${response.status}).`);
            error.status = response.status;
            throw error;
        }
        return data;
    }

    function el(tag, text, className) {
        const node = document.createElement(tag);
        if (text !== undefined) node.textContent = String(text);
        if (className) node.className = className;
        return node;
    }

    function table(headers, rows) {
        const wrap = el('div', undefined, 'table-wrap');
        const tableNode = document.createElement('table');
        const head = document.createElement('thead');
        const headRow = document.createElement('tr');
        headers.forEach(label => headRow.append(el('th', label)));
        head.append(headRow);
        const body = document.createElement('tbody');
        if (!rows.length) {
            const row = document.createElement('tr');
            const cell = el('td', 'No records found.');
            cell.colSpan = headers.length;
            row.append(cell);
            body.append(row);
        } else {
            rows.forEach(values => {
                const row = document.createElement('tr');
                values.forEach(value => {
                    const cell = el('td');
                    if (value instanceof Node) cell.append(value);
                    else cell.textContent = value === null || value === undefined || value === '' ? '—' : String(value);
                    row.append(cell);
                });
                body.append(row);
            });
        }
        tableNode.append(head, body);
        wrap.append(tableNode);
        return wrap;
    }

    function money(amount, currency) {
        const number = Number(amount);
        return `${currency || 'PHP'} ${Number.isFinite(number) ? number.toFixed(2) : '0.00'}`;
    }

    const ACCOUNT_NUMBER_PATTERN = /^\d{11}$/;
    const ACCOUNT_NUMBER_MESSAGE = 'Account number must be exactly 11 digits.';
    const digitsOnly = value => String(value ?? '').replace(/\D/g, '').slice(0, 11);

    function escapeHtml(value) {
        return String(value ?? '').replace(/[&<>"']/g, character => ({
            '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
        })[character]);
    }

    async function editVehicleType(name) {
        const result = await Swal.fire({
            title: 'Edit vehicle type',
            input: 'text',
            inputValue: name,
            inputAttributes: {maxlength: 80, autocapitalize: 'words'},
            showCancelButton: true,
            confirmButtonText: 'Save changes',
            inputValidator: value => value.trim() ? undefined : 'Enter a vehicle type name.',
        });
        if (!result.isConfirmed) return;

        try {
            const newName = result.value.trim();
            await request('admin/vehicle-types/update.php', {
                method: 'POST',
                body: {name, new_name: newName},
            });
            await Swal.fire({icon: 'success', title: 'Vehicle type updated', text: `${name} is now ${newName}.`});
            await load({keepEdits: true});
        } catch (error) {
            await Swal.fire({icon: 'error', title: 'Could not update vehicle type', text: error.message});
        }
    }

    async function deleteVehicleType(name) {
        const result = await Swal.fire({
            icon: 'warning',
            title: 'Delete vehicle type?',
            text: `Remove ${name}? A type already used by a vehicle, application, or point history cannot be deleted.`,
            showCancelButton: true,
            confirmButtonText: 'Delete type',
            cancelButtonText: 'Keep type',
            confirmButtonColor: '#b42318',
        });
        if (!result.isConfirmed) return;

        try {
            await request('admin/vehicle-types/delete.php', {method: 'POST', body: {name}});
            await Swal.fire({icon: 'success', title: 'Vehicle type deleted', text: `${name} was removed.`});
            await load({keepEdits: true});
        } catch (error) {
            await Swal.fire({icon: 'error', title: 'Could not delete vehicle type', text: error.message});
        }
    }

    async function editReceiveAccount(channel) {
        const result = await Swal.fire({
            title: 'Edit top-up account',
            html: `
                <label class="setter-swal-field">Bank / service name<input id="setter-account-name" maxlength="80" value="${escapeHtml(channel.name)}"></label>
                <label class="setter-swal-field">Account holder<input id="setter-account-holder" maxlength="160" value="${escapeHtml(channel.account_name)}"></label>
                <label class="setter-swal-field">Account number<input id="setter-account-number" maxlength="11" inputmode="numeric" pattern="[0-9]{11}" placeholder="11-digit account number" value="${escapeHtml(channel.account_number)}"></label>
                <label class="setter-swal-field">Status<select id="setter-account-status"><option value="Active">Active</option><option value="Inactive">Inactive</option></select></label>
            `,
            didOpen: () => {
                const popup = Swal.getPopup();
                popup.querySelector('#setter-account-status').value = channel.status;
                const number = popup.querySelector('#setter-account-number');
                number.addEventListener('input', () => { number.value = digitsOnly(number.value); });
            },
            showCancelButton: true,
            confirmButtonText: 'Save changes',
            preConfirm: () => {
                const popup = Swal.getPopup();
                const account = {
                    name: popup.querySelector('#setter-account-name').value.trim(),
                    account_name: popup.querySelector('#setter-account-holder').value.trim(),
                    account_number: popup.querySelector('#setter-account-number').value.trim(),
                    status: popup.querySelector('#setter-account-status').value,
                };
                if (!account.name || !account.account_name || !account.account_number) {
                    Swal.showValidationMessage('Complete all account fields.');
                    return false;
                }
                if (!ACCOUNT_NUMBER_PATTERN.test(account.account_number)) {
                    Swal.showValidationMessage(ACCOUNT_NUMBER_MESSAGE);
                    return false;
                }
                return account;
            },
        });
        if (!result.isConfirmed) return;

        try {
            await request('admin/topup/channel-save.php', {
                method: 'POST',
                body: {id: Number(channel.id), ...result.value},
            });
            await Swal.fire({icon: 'success', title: 'Top-up account updated', text: `${result.value.name} was saved.`});
            await load({keepEdits: true});
        } catch (error) {
            await Swal.fire({icon: 'error', title: 'Could not update top-up account', text: error.message});
        }
    }

    async function deleteReceiveAccount(channel) {
        const result = await Swal.fire({
            icon: 'warning',
            title: 'Deactivate top-up account?',
            text: `${channel.name} will no longer appear in Rider or Commuter top-up forms. Existing requests will be preserved.`,
            showCancelButton: true,
            confirmButtonText: 'Deactivate account',
            cancelButtonText: 'Keep account',
            confirmButtonColor: '#b42318',
        });
        if (!result.isConfirmed) return;

        try {
            await request('admin/topup/channel-save.php', {
                method: 'POST',
                body: {
                    id: Number(channel.id),
                    name: channel.name,
                    account_name: channel.account_name,
                    account_number: channel.account_number,
                    status: 'Inactive',
                },
            });
            await Swal.fire({icon: 'success', title: 'Top-up account deactivated', text: `${channel.name} is hidden from new top-up forms.`});
            await load({keepEdits: true});
        } catch (error) {
            await Swal.fire({icon: 'error', title: 'Could not deactivate top-up account', text: error.message});
        }
    }

    /* ---------- Commission modal ---------- */
    let commissionRows = [];
    let commissionInitial = new Map();
    const commissionInputs = () => [...commissionGrid.querySelectorAll('input[data-vehicle-type]')];

    function refreshCommission() {
        const changed = commissionInputs().some(input => input.value !== commissionInitial.get(input.dataset.vehicleType));
        commissionSave.disabled = !changed;
        commissionReset.disabled = !changed;
    }

    function renderCommission(rows, keepEdits = false) {
        // When the list is refreshed while the modal is in use (add, rename, delete), keep unsaved amounts.
        const pending = keepEdits
            ? new Map(commissionInputs().map(input => [input.dataset.vehicleType, input.value]))
            : new Map();
        commissionRows = rows;
        commissionInitial = new Map();
        commissionGrid.replaceChildren();

        rows.forEach((row, index) => {
            const field = el('div', undefined, 'commission-field');
            const fieldHeading = el('div', undefined, 'commission-field-heading');
            fieldHeading.append(el('span', row.vehicle_type));
            const typeActions = el('div', undefined, 'setter-row-actions');
            const editType = el('button', 'Edit', 'button button-soft');
            editType.type = 'button';
            editType.addEventListener('click', () => runOutside(commissionDialog, () => editVehicleType(row.vehicle_type)));
            const deleteType = el('button', 'Delete', 'button button-danger');
            deleteType.type = 'button';
            deleteType.addEventListener('click', () => runOutside(commissionDialog, () => deleteVehicleType(row.vehicle_type)));
            typeActions.append(editType, deleteType);
            fieldHeading.append(typeActions);

            const input = document.createElement('input');
            input.type = 'number';
            input.min = '0';
            input.step = '0.01';
            input.required = true;
            input.value = row.amount || '0.00';
            input.dataset.vehicleType = row.vehicle_type;
            input.name = `commission-${index}`;
            input.setAttribute('aria-label', `${row.vehicle_type} commission per ride`);
            input.setAttribute('inputmode', 'decimal');
            commissionInitial.set(row.vehicle_type, input.value);
            if (pending.has(row.vehicle_type)) input.value = pending.get(row.vehicle_type);

            const group = el('div', undefined, 'commission-input');
            group.append(el('b', row.currency || 'PHP'), input);
            field.append(fieldHeading, group);
            commissionGrid.append(field);
        });

        if (!rows.length) {
            commissionGrid.append(el('p', 'No vehicle types yet. Add one to set its commission.', 'empty'));
        }
        refreshCommission();
    }

    function openCommission() {
        renderCommission(commissionRows, false); // discard edits left over from an earlier visit
        commissionNotice.hidden = true;
        dialogError(commissionForm, '');
        commissionDialog.showModal();
    }

    commissionForm.addEventListener('input', refreshCommission);
    commissionReset.addEventListener('click', () => {
        commissionInputs().forEach(input => { input.value = commissionInitial.get(input.dataset.vehicleType); });
        refreshCommission();
    });
    document.getElementById('commission-archive-open').addEventListener('click', () => commissionArchiveDialog.showModal());
    document.getElementById('vehicle-type-open').addEventListener('click', () => openFormDialog(vehicleTypeDialog, vehicleTypeForm));
    commissionForm.addEventListener('submit', async event => {
        event.preventDefault();
        commissionSave.disabled = true;
        dialogError(commissionForm, '');
        try {
            const commissions = commissionInputs().map(input => ({vehicle_type: input.dataset.vehicleType, amount: input.value}));
            await request('admin/commission/update.php', {method: 'POST', body: {commissions}});
        } catch (error) {
            dialogError(commissionForm, error.message);
            refreshCommission();
            await Swal.fire({target: commissionDialog.open ? commissionDialog : document.body, icon: 'error', title: 'Could not save commission', text: error.message});
            return;
        }
        commissionDialog.close();
        await Swal.fire({icon: 'success', title: 'Ride commission saved', text: 'Commission per ride has been updated.'});
        try { await load(); }
        catch (error) { await Swal.fire({icon: 'error', title: 'Setter could not refresh', text: error.message}); }
    });

    /* ---------- Dashboard customization ---------- */
    const customizationSwatches = [
        ['FF1D63D8', 'Blue'], ['FF4338CA', 'Indigo'], ['FF7C3AED', 'Violet'],
        ['FFDB2777', 'Pink'], ['FFE11D48', 'Rose'], ['FFEA580C', 'Orange'],
        ['FFD97706', 'Amber'], ['FF16A34A', 'Green'], ['FF0D9488', 'Teal'],
        ['FF0891B2', 'Cyan'], ['FF0284C7', 'Sky'], ['FF475569', 'Slate'],
    ];
    const customizationRoles = [['CLP', 'Rider'], ['CLB', 'Commuter']];
    const customizationModes = [['light', 'Light', 'Always bright'], ['dark', 'Dark', 'Always dark'], ['auto', 'Auto', 'Follow device']];
    const CHECK_SVG = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m5 12.5 4.5 4.5L19 7.5"/></svg>';
    let customizationState = {};
    let customizationActiveRole = 'CLP';

    const hexToCss = hex => `#${String(hex).slice(-6)}`;
    const defaultCustomization = () => ({
        accent_hex: 'FF1D63D8', appearance: 'auto',
        marker_path: null, marker_base64: null, reset_marker: false,
        destination_marker_path: null, destination_marker_base64: null, reset_destination_marker: false,
    });

    function makeTransparentMarker(file) {
        return new Promise((resolve, reject) => {
            const image = new Image();
            const url = URL.createObjectURL(file);
            image.onload = () => {
                const maxSize = 512;
                const scale = Math.min(1, maxSize / Math.max(image.width, image.height));
                const width = Math.max(1, Math.round(image.width * scale));
                const height = Math.max(1, Math.round(image.height * scale));
                const canvas = document.createElement('canvas');
                canvas.width = width;
                canvas.height = height;
                const context = canvas.getContext('2d', {willReadFrequently: true});
                context.drawImage(image, 0, 0, width, height);

                const imageData = context.getImageData(0, 0, width, height);
                const pixels = imageData.data;
                const visited = new Uint8Array(width * height);
                const queue = new Int32Array(width * height);

                const similar = (index, red, green, blue) => {
                    const offset = index * 4;
                    if (pixels[offset + 3] === 0) return false;
                    return Math.abs(pixels[offset] - red) <= 28
                        && Math.abs(pixels[offset + 1] - green) <= 28
                        && Math.abs(pixels[offset + 2] - blue) <= 28;
                };

                const floodCorner = (startX, startY) => {
                    const start = startY * width + startX;
                    if (visited[start]) return;
                    const offset = start * 4;
                    const red = pixels[offset], green = pixels[offset + 1], blue = pixels[offset + 2];
                    let head = 0, tail = 0;
                    queue[tail++] = start;
                    visited[start] = 1;
                    while (head < tail) {
                        const index = queue[head++];
                        const x = index % width;
                        const y = Math.floor(index / width);
                        if (!similar(index, red, green, blue)) continue;
                        pixels[index * 4 + 3] = 0;
                        if (x > 0 && !visited[index - 1]) { visited[index - 1] = 1; queue[tail++] = index - 1; }
                        if (x + 1 < width && !visited[index + 1]) { visited[index + 1] = 1; queue[tail++] = index + 1; }
                        if (y > 0 && !visited[index - width]) { visited[index - width] = 1; queue[tail++] = index - width; }
                        if (y + 1 < height && !visited[index + width]) { visited[index + width] = 1; queue[tail++] = index + width; }
                    }
                };

                floodCorner(0, 0);
                floodCorner(width - 1, 0);
                floodCorner(0, height - 1);
                floodCorner(width - 1, height - 1);
                context.putImageData(imageData, 0, 0);
                canvas.toBlob(blob => {
                    URL.revokeObjectURL(url);
                    if (!blob) { reject(new Error('Could not process the marker image.')); return; }
                    const reader = new FileReader();
                    reader.onload = () => resolve(String(reader.result || ''));
                    reader.onerror = () => reject(new Error('Could not read the marker image.'));
                    reader.readAsDataURL(blob);
                }, 'image/png');
            };
            image.onerror = () => {
                URL.revokeObjectURL(url);
                reject(new Error('Could not load the marker image.'));
            };
            image.src = url;
        });
    }

    function customizationSection(title, hint) {
        const section = el('div', undefined, 'cz-section');
        const head = el('div', undefined, 'cz-section-head');
        head.append(el('strong', title));
        if (hint) head.append(el('span', hint));
        section.append(head);
        return section;
    }

    function renderCustomization(rows) {
        customizationState = {};
        (rows || []).forEach(row => {
            customizationState[row.role] = {
                ...defaultCustomization(),
                accent_hex: row.accent_hex || 'FF1D63D8',
                appearance: row.appearance || 'auto',
                marker_path: row.marker_path || null,
                destination_marker_path: row.destination_marker_path || null,
            };
        });
        customizationRoles.forEach(([role]) => {
            customizationState[role] ??= defaultCustomization();
        });
        customizationActiveRole = 'CLP';
        drawCustomization();
    }

    function drawCustomization() {
        const role = customizationActiveRole;
        const label = customizationRoles.find(([key]) => key === role)[1];
        const state = customizationState[role];

        /* Tabs */
        customizationTabs.replaceChildren();
        customizationRoles.forEach(([key, tabLabel]) => {
            const tab = el('button', undefined, 'cz-tab');
            tab.type = 'button';
            tab.setAttribute('role', 'tab');
            tab.setAttribute('aria-selected', String(key === role));
            const dot = el('span', undefined, 'cz-tab-dot');
            dot.style.setProperty('--dot', hexToCss(customizationState[key].accent_hex));
            tab.append(dot, document.createTextNode(tabLabel));
            tab.addEventListener('click', () => {
                if (key === customizationActiveRole) return;
                customizationActiveRole = key;
                drawCustomization();
            });
            customizationTabs.append(tab);
        });

        /* Live preview column */
        const previewCol = el('div', undefined, 'cz-preview-col');
        const caption = el('div', undefined, 'cz-caption');
        caption.append(el('strong', `${label} dashboard`), el('span', 'Live preview'));
        const mockup = el('div', undefined, 'customization-dashboard-preview');
        mockup.setAttribute('aria-hidden', 'true');
        mockup.append(el('div', undefined, 'customization-dashboard-preview-map'));
        const mockBar = el('div', undefined, 'customization-dashboard-preview-bar');
        mockBar.append(el('span', label), el('span', '•••'));
        const mockMarker = el('div', undefined, 'customization-dashboard-preview-marker');
        const mockCard = el('div', undefined, 'customization-dashboard-preview-card');
        const mockAction = el('div', 'Accept ride', 'customization-dashboard-preview-action');
        mockCard.append(el('span', 'Active destination'), el('strong', 'Cebu City'), mockAction);
        mockup.append(mockBar, mockMarker, mockCard);
        previewCol.append(caption, mockup);

        /* Controls */
        const controls = el('div', undefined, 'cz-controls');

        // Accent
        const accent = customizationSection('Accent color', 'Buttons, highlights and links');
        const swatchGrid = el('div', undefined, 'cz-swatches');
        const swatchButtons = [];
        customizationSwatches.forEach(([hex, name]) => {
            const button = el('button', undefined, 'cz-swatch');
            button.type = 'button';
            button.title = name;
            button.setAttribute('aria-label', `${label} accent: ${name}`);
            button.style.backgroundColor = hexToCss(hex);
            button.innerHTML = CHECK_SVG;
            button.addEventListener('click', () => {
                state.accent_hex = hex;
                syncAccent();
                updatePreview();
            });
            swatchButtons.push([hex, button]);
            swatchGrid.append(button);
        });
        const custom = el('div', undefined, 'cz-custom');
        const colorInput = document.createElement('input');
        colorInput.type = 'color';
        colorInput.setAttribute('aria-label', `${label} custom accent color`);
        colorInput.addEventListener('input', () => {
            state.accent_hex = `FF${colorInput.value.slice(1).toUpperCase()}`;
            syncAccent();
            updatePreview();
        });
        const customText = el('div', undefined, 'cz-custom-text');
        const customCode = el('code');
        customText.append(el('strong', 'Custom color'), customCode);
        custom.append(colorInput, customText);
        accent.append(swatchGrid, custom);

        const syncAccent = () => {
            const current = state.accent_hex.toUpperCase();
            let matched = false;
            swatchButtons.forEach(([hex, button]) => {
                const selected = hex === current;
                matched = matched || selected;
                button.classList.toggle('selected', selected);
                button.setAttribute('aria-pressed', String(selected));
            });
            colorInput.value = hexToCss(current).toLowerCase();
            colorInput.classList.toggle('selected', !matched);
            customCode.textContent = hexToCss(current).toUpperCase();
            const tabDot = customizationTabs.querySelector('.cz-tab[aria-selected="true"] .cz-tab-dot');
            if (tabDot) tabDot.style.setProperty('--dot', hexToCss(current));
        };

        // Appearance
        const appearance = customizationSection('Appearance', 'Light, dark or follow the device');
        const modeGrid = el('div', undefined, 'cz-modes');
        const modeButtons = [];
        customizationModes.forEach(([mode, modeLabel, modeHint]) => {
            const button = el('button', undefined, 'cz-mode');
            button.type = 'button';
            button.append(el('span', undefined, `cz-mode-chip ${mode}`), el('span', modeLabel), el('small', modeHint));
            button.addEventListener('click', () => {
                state.appearance = mode;
                syncModes();
                updatePreview();
            });
            modeButtons.push([mode, button]);
            modeGrid.append(button);
        });
        appearance.append(modeGrid);
        const syncModes = () => {
            modeButtons.forEach(([mode, button]) => button.setAttribute('aria-pressed', String(state.appearance === mode)));
        };

        // Marker
        const marker = customizationSection('Dashboard marker', 'Shown on the map for this role');
        const drop = el('label', undefined, 'cz-drop');
        const dropPreview = el('div', undefined, 'cz-drop-preview');
        const dropText = el('div', undefined, 'cz-drop-text');
        const dropTitle = el('strong', 'Upload marker');
        dropText.append(dropTitle, el('span', 'PNG, JPG or WebP, up to 2 MB'));
        const file = document.createElement('input');
        file.type = 'file';
        file.accept = 'image/jpeg,image/png,image/webp';
        file.setAttribute('aria-label', `${label} dashboard marker image`);
        drop.append(dropPreview, dropText, file);
        const resetMarker = el('button', 'Use default marker', 'button button-quiet cz-marker-reset');
        resetMarker.type = 'button';
        marker.append(drop, resetMarker);

        const markerSource = () => {
            if (state.marker_base64) return state.marker_base64;
            if (!state.reset_marker && state.marker_path) return new URL(state.marker_path, apiRoot).href;
            return null;
        };
        const syncMarker = () => {
            const source = markerSource();
            dropPreview.replaceChildren();
            if (source) {
                const image = document.createElement('img');
                image.src = source;
                image.alt = '';
                dropPreview.append(image);
            } else {
                dropPreview.append(el('span', 'Default'));
            }
            dropTitle.textContent = source ? 'Replace marker' : 'Upload marker';
            resetMarker.disabled = !source;
        };

        file.addEventListener('change', () => {
            const selected = file.files && file.files[0];
            if (!selected) return;
            if (selected.size > 2 * 1024 * 1024) {
                Swal.fire({icon: 'error', title: 'Marker too large', text: 'Choose an image no larger than 2 MB.'});
                file.value = '';
                return;
            }
            const reader = new FileReader();
            reader.onload = () => {
                state.marker_base64 = String(reader.result || '');
                state.reset_marker = false;
                syncMarker();
                updatePreview();
            };
            reader.readAsDataURL(selected);
        });
        resetMarker.addEventListener('click', () => {
            state.marker_base64 = null;
            state.reset_marker = true;
            file.value = '';
            syncMarker();
            updatePreview();
        });

        controls.append(accent, appearance, marker);

        /* Preview painter */
        function updatePreview() {
            const dark = state.appearance === 'dark'
                || (state.appearance === 'auto' && window.matchMedia('(prefers-color-scheme: dark)').matches);
            const color = hexToCss(state.accent_hex);
            mockup.classList.toggle('dark', dark);
            mockBar.style.borderLeft = `4px solid ${color}`;
            mockAction.style.background = color;
            mockMarker.replaceChildren();
            const source = markerSource();
            if (source) {
                const image = document.createElement('img');
                image.src = source;
                image.alt = '';
                mockMarker.append(image);
            } else {
                const fallback = el('div', undefined, 'customization-dashboard-preview-marker-default');
                fallback.style.color = color;
                mockMarker.append(fallback);
            }
        }

        syncAccent();
        syncModes();
        syncMarker();
        updatePreview();

        const layout = el('div', undefined, 'cz-layout');
        layout.append(controls, previewCol);
        customizationPreview.replaceChildren(layout);
    }

    document.getElementById('customization-reset').addEventListener('click', () => {
        customizationRoles.forEach(([role]) => {
            customizationState[role] = {...defaultCustomization(), reset_marker: true};
        });
        drawCustomization();
    });

    document.getElementById('customization-save').addEventListener('click', async () => {
        const save = document.getElementById('customization-save');
        save.disabled = true;
        try {
            for (const [role] of customizationRoles) {
                const state = customizationState[role];
                await request('admin/dashboard-customization/update.php', {
                    method: 'POST',
                    body: {role, accent_hex: state.accent_hex, appearance: state.appearance},
                });
                if (state.reset_marker) {
                    await request('admin/dashboard-customization/marker.php', {
                        method: 'POST',
                        body: {role, reset: true},
                    });
                } else if (state.marker_base64) {
                    await request('admin/dashboard-customization/marker.php', {
                        method: 'POST',
                        body: {role, marker_base64: state.marker_base64},
                    });
                }
            }
            const reopenMobileControl = mobileAppControlDialog.open;
            customizationDialog.close();
            if (reopenMobileControl) mobileAppControlDialog.close();
            await Swal.fire({icon: 'success', title: 'Dashboard customization saved', text: 'Rider and Commuter dashboards will use these settings.'});
            await load();
            if (reopenMobileControl) mobileAppControlDialog.showModal();
        } catch (error) {
            // Close open modals first: SweetAlert cannot appear above an open <dialog>.
            const reopenMobileControl = mobileAppControlDialog.open;
            customizationDialog.close();
            if (reopenMobileControl) mobileAppControlDialog.close();
            await Swal.fire({icon: 'error', title: 'Could not save customization', text: error.message});
            if (reopenMobileControl) mobileAppControlDialog.showModal();
            customizationDialog.showModal();
        } finally {
            save.disabled = false;
        }
    });

    let latestDashboardCustomization = [];
    let latestPassengerFeatures = {direct_search: true};
    const directSearchInput = document.getElementById('passenger-feature-direct-search');
    const directSearchState = document.getElementById('passenger-feature-direct-search-state');

    function syncDirectSearchLabel() {
        const enabled = directSearchInput.checked;
        directSearchState.textContent = enabled ? 'On' : 'Off';
        directSearchState.classList.toggle('is-on', enabled);
    }
    directSearchInput.addEventListener('change', syncDirectSearchLabel);

    document.getElementById('mobile-app-customization-open').addEventListener('click', () => {
        renderCustomization(latestDashboardCustomization);
        customizationDialog.showModal();
    });
    document.getElementById('mobile-app-passenger-features-open').addEventListener('click', () => {
        directSearchInput.checked = latestPassengerFeatures.direct_search !== false;
        syncDirectSearchLabel();
        passengerFeaturesDialog.showModal();
    });
    document.getElementById('passenger-features-save').addEventListener('click', async () => {
        const save = document.getElementById('passenger-features-save');
        save.disabled = true;
        const reopenMobileControl = mobileAppControlDialog.open;
        try {
            const response = await request('admin/passenger-features/update.php', {
                method: 'POST',
                body: {direct_search: directSearchInput.checked},
            });
            latestPassengerFeatures = response.features || {direct_search: directSearchInput.checked};
            passengerFeaturesDialog.close();
            if (reopenMobileControl) mobileAppControlDialog.close();
            await Swal.fire({
                icon: 'success',
                title: 'Passenger features saved',
                text: `Direct Search is now ${latestPassengerFeatures.direct_search !== false ? 'On' : 'Off'} for Commuters.`,
            });
            await load();
            if (reopenMobileControl) mobileAppControlDialog.showModal();
        } catch (error) {
            passengerFeaturesDialog.close();
            if (reopenMobileControl) mobileAppControlDialog.close();
            await Swal.fire({icon: 'error', title: 'Could not save passenger features', text: error.message});
            if (reopenMobileControl) mobileAppControlDialog.showModal();
            passengerFeaturesDialog.showModal();
        } finally {
            save.disabled = false;
        }
    });

    /* ---------- Page cards ---------- */
    function summaryCard(title, description, meta, buttonLabel, onOpen) {
        const section = el('section', undefined, 'card setter-card setter-card-compact');
        const header = el('div', undefined, 'setter-card-header');
        const heading = el('div');
        heading.append(el('h3', title), el('p', description));
        if (meta) heading.append(el('span', meta, 'setter-card-meta'));
        const actions = el('div', undefined, 'setter-header-actions');
        const button = el('button', buttonLabel, 'button button-soft');
        button.type = 'button';
        button.addEventListener('click', onOpen);
        actions.append(button);
        header.append(heading, actions);
        section.append(header);
        return section;
    }

    async function load({keepEdits = false} = {}) {
        const [settings, receiveAccounts, dashboardCustomization, passengerFeatures] = await Promise.all([
            request('admin/commission.php'),
            request('admin/topup/channels.php'),
            request('admin/dashboard-customization.php'),
            request('admin/passenger-features.php'),
        ]);
        const channels = receiveAccounts.channels || [];
        latestDashboardCustomization = dashboardCustomization.customization || [];
        latestPassengerFeatures = passengerFeatures.features || {direct_search: true};

        /* ---------- Commission modal content ---------- */
        renderCommission(settings.commission, keepEdits);
        commissionArchiveBody.replaceChildren(
            table(
                ['Vehicle type', 'Commission per ride', 'Last change', 'Changed by'],
                settings.commission.map(row => [row.vehicle_type, money(row.amount, row.currency), row.updated_at, row.updated_by])
            )
        );

        /* ---------- Top-up accounts modal content ---------- */
        accountsBody.replaceChildren(
            table(
                ['Bank / service', 'Account holder', 'Account number', 'Status', 'Actions'],
                channels.map(channel => {
                    const rowActions = el('div', undefined, 'setter-row-actions');
                    const edit = el('button', 'Edit', 'button button-soft');
                    edit.type = 'button';
                    edit.addEventListener('click', () => runOutside(accountsDialog, () => editReceiveAccount(channel)));
                    const remove = el('button', 'Delete', 'button button-danger');
                    remove.type = 'button';
                    remove.disabled = channel.status !== 'Active';
                    remove.title = remove.disabled ? 'This account is already inactive' : 'Deactivate account';
                    remove.addEventListener('click', () => runOutside(accountsDialog, () => deleteReceiveAccount(channel)));
                    rowActions.append(edit, remove);
                    return [channel.name, channel.account_name, channel.account_number, channel.status, rowActions];
                })
            )
        );

        /* ---------- Cards on the page ---------- */
        const typeCount = settings.commission.length;
        const activeCount = channels.filter(channel => channel.status === 'Active').length;

        const mobileAppControlCard = summaryCard(
            'Mobile App Control',
            'Manage mobile app controls and dashboard customization for the Rider and Commuter apps.',
            '',
            'Mobile App Control',
            () => {
                mobileAppControlDialog.showModal();
            }
        );
        const commissionCard = summaryCard(
            'Commission per ride',
            'Both the Rider and Commuter are charged this amount when a ride is accepted.',
            `${typeCount} vehicle ${typeCount === 1 ? 'type' : 'types'}`,
            'Set commission',
            openCommission
        );
        const accountsCard = summaryCard(
            'Top-up receive accounts',
            'Accounts saved here appear in the Rider and Commuter top-up forms.',
            `${activeCount} active of ${channels.length} ${channels.length === 1 ? 'account' : 'accounts'}`,
            'Manage accounts',
            () => {
                accountsNotice.hidden = true;
                accountsDialog.showModal();
            }
        );

        const stack = el('div', undefined, 'setter-stack');
        stack.append(mobileAppControlCard, commissionCard, accountsCard);
        content.replaceChildren(stack);
    }

    /* ---------- Dialog wiring ---------- */
    document.querySelectorAll('[data-close-dialog]').forEach(button => {
        button.addEventListener('click', () => button.closest('dialog').close());
    });

    // Dialogs marked data-backdrop-close close when the dimmed area outside them is clicked.
    document.querySelectorAll('dialog[data-backdrop-close]').forEach(dialog => {
        let pressedOutside = false;
        const isOutside = event => {
            const box = dialog.getBoundingClientRect();
            return event.clientX < box.left || event.clientX > box.right
                || event.clientY < box.top || event.clientY > box.bottom;
        };
        dialog.addEventListener('mousedown', event => { pressedOutside = isOutside(event); });
        dialog.addEventListener('click', event => {
            if (pressedOutside && isOutside(event)) dialog.close();
            pressedOutside = false;
        });
    });

    document.getElementById('vehicle-type-cancel').addEventListener('click', () => vehicleTypeDialog.close());
    vehicleTypeForm.addEventListener('submit', async event => {
        event.preventDefault();
        const button = vehicleTypeForm.querySelector('button[type="submit"]');
        button.disabled = true;
        dialogError(vehicleTypeForm, '');
        try {
            const data = new FormData(vehicleTypeForm);
            await request('admin/vehicle-types/create.php', {method: 'POST', body: {name: String(data.get('name') || '').trim()}});
            vehicleTypeForm.reset();
            vehicleTypeDialog.close();
            flashNotice(commissionNotice, 'Vehicle type added with a PHP 0.00 commission.');
            await load({keepEdits: true});
            await Swal.fire({target: commissionDialog.open ? commissionDialog : document.body, icon: 'success', title: 'Vehicle type added', text: 'Vehicle type added with a PHP 0.00 commission.'});
        } catch (error) {
            dialogError(vehicleTypeForm, error.message);
            await Swal.fire({target: vehicleTypeDialog.open ? vehicleTypeDialog : document.body, icon: 'error', title: 'Could not add vehicle type', text: error.message});
        } finally {
            button.disabled = false;
        }
    });

    const accountNumberInput = accountAddForm.elements.account_number;
    accountNumberInput.addEventListener('input', () => { accountNumberInput.value = digitsOnly(accountNumberInput.value); });
    document.getElementById('account-add-open').addEventListener('click', () => openFormDialog(accountAddDialog, accountAddForm));
    document.getElementById('account-add-cancel').addEventListener('click', () => accountAddDialog.close());
    accountAddForm.addEventListener('submit', async event => {
        event.preventDefault();
        const button = accountAddForm.querySelector('button[type="submit"]');
        button.disabled = true;
        dialogError(accountAddForm, '');
        try {
            const data = new FormData(accountAddForm);
            if (!ACCOUNT_NUMBER_PATTERN.test(String(data.get('account_number') || '').trim())) {
                throw new Error(ACCOUNT_NUMBER_MESSAGE);
            }
            await request('admin/topup/channel-save.php', {
                method: 'POST',
                body: {
                    name: String(data.get('name') || '').trim(),
                    account_name: String(data.get('account_name') || '').trim(),
                    account_number: String(data.get('account_number') || '').trim(),
                    status: 'Active',
                },
            });
            accountAddForm.reset();
            accountAddDialog.close();
            flashNotice(accountsNotice, 'Top-up account added and made available to Riders and Commuters.');
            await load({keepEdits: true});
            await Swal.fire({target: accountsDialog.open ? accountsDialog : document.body, icon: 'success', title: 'Top-up account added', text: 'Top-up account added and made available to Riders and Commuters.'});
        } catch (error) {
            dialogError(accountAddForm, error.message);
            await Swal.fire({target: accountAddDialog.open ? accountAddDialog : document.body, icon: 'error', title: 'Could not add top-up account', text: error.message});
        } finally {
            button.disabled = false;
        }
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
}document.getElementById('ceo-sign-out').addEventListener('click', async () => {if(!await confirmSignOut())return;
        try {
            if (token) await request('auth/logout.php', {method: 'POST'});
        } finally {
            sessionStorage.removeItem(tokenKey);
            window.location.assign(adminRoot);
        }
    });

    if (!token) {
        window.location.replace(adminRoot);
        return;
    }

    (async () => {
        try {
            const result = await request('auth/me.php');
            if (result.user.role !== 'CEO') {
                const dirs = {AXMA: 'AXMA', AEX: 'EXA', NAV: 'NAV', BCS: 'BCS', BNK: 'BNK'};
                sessionStorage.removeItem(tokenKey);
                window.location.replace(dirs[result.user.role] ? new URL(`${dirs[result.user.role]}/dashboard`, adminRoot) : adminRoot);
                return;
            }
            document.getElementById('ceo-user').textContent = `${result.user.first_name} ${result.user.last_name}`;
            try { await load(); }
            catch (error) { msg(`Setter could not load: ${error.message}`, true); }
        } catch (error) {
            msg(error.message, true);
            if (error.status === 401) {
                sessionStorage.removeItem(tokenKey);
                window.location.replace(adminRoot);
            }
        }
    })();
})();
</script>
<script nonce="{{ request()->attributes->get('cspNonce') }}">(()=>{const storageKey='ibs-ceo-navigation-layout',nav=document.querySelector('#workspace .navigation'),topbar=document.querySelector('.topbar'),content=document.getElementById('ceo-content'),buttons=document.querySelectorAll('[data-nav-layout]');if(!nav||!topbar||!content||!buttons.length)return;const placeholder=document.createElement('div');placeholder.className='ceo-nav-placeholder';placeholder.setAttribute('aria-hidden','true');function applyLayout(mode,save=false){const headerMode=mode==='header';if(headerMode){nav.classList.add('ceo-header-navigation');content.before(placeholder);topbar.append(nav)}else{nav.classList.remove('ceo-header-navigation');placeholder.remove();content.before(nav)}document.body.classList.toggle('ceo-nav-in-header',headerMode);topbar.classList.toggle('has-ceo-header-navigation',headerMode);buttons.forEach(button=>button.setAttribute('aria-pressed',String(button.dataset.navLayout===mode)));if(save){try{localStorage.setItem(storageKey,mode)}catch{}}}let mode='sidebar';try{if(localStorage.getItem(storageKey)==='header')mode='header'}catch{}applyLayout(mode);buttons.forEach(button=>button.addEventListener('click',()=>applyLayout(button.dataset.navLayout,true)))})();</script><script src="{{ $assetPrefix }}ceo-profile.js" nonce="{{ request()->attributes->get('cspNonce') }}" defer></script></body>
</html>