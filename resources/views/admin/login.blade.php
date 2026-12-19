<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1, minimum-scale=1, maximum-scale=1, user-scalable=no">
  <title>{{ $pageTitle }}</title>
  <link rel="stylesheet" href="{{ $assetPrefix }}fonts/nunito.css">
  <style nonce="{{ request()->attributes->get('cspNonce') }}">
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
#registrationForm { width: min(620px, calc(100vw - 28px)); grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 9px 16px; padding: 18px 22px; }
#registrationForm > h2, #registrationForm > .muted { grid-column: 1 / -1; }
#registrationForm > h2 { margin-bottom: 0; }
#registrationForm .muted { margin: 0; }
#registrationForm input { min-width: 0; padding: 9px 10px; }
.login-dialog {
  width: min(430px, calc(100vw - 32px));
  max-width: none;
  padding: 0;
  border: 1px solid #e2e8f0;
  border-radius: 18px;
  background: #fff;
  color: #0f172a;
  box-shadow: 0 28px 80px rgb(15 23 42 / 24%);
  font-family: "Nunito", "Segoe UI", Arial, sans-serif;
}
.login-dialog * {
  font-family: "Nunito", "Segoe UI", Arial, sans-serif;
}
.login-dialog::backdrop {
  background: rgb(15 23 42 / 48%);
  -webkit-backdrop-filter: blur(5px);
  backdrop-filter: blur(5px);
}
.login-dialog .login-form { padding: 30px 30px 28px; gap: 18px; }
.login-dialog-header { position: relative; display: flex; align-items: center; justify-content: center; text-align: center; padding: 2px 36px 4px; }
.login-dialog-eyebrow { margin: 0 0 4px; font-size: 11px; font-weight: 800; letter-spacing: .1em; text-transform: uppercase; color: #64748b; }
.login-dialog-header h2 { margin: 0; font-size: 22px; font-weight: 800; color: #0f172a; letter-spacing: -.02em; text-transform: uppercase; }
.login-dialog-header .dialog-close {
  position: absolute;
  top: 0;
  right: 0;
}
.dialog-close {
  display: grid;
  width: 32px;
  height: 32px;
  place-items: center;
  border: 0;
  border-radius: 8px;
  background: #f1f5f9;
  color: #64748b;
  font-size: 20px;
  line-height: 1;
  transition: background .15s ease, color .15s ease;
}
.dialog-close:hover { background: #e2e8f0; color: #0f172a; }
.login-dialog label { color: #334155; font-size: 13px; font-weight: 700; gap: 6px; }
.login-dialog input {
  padding: 12px 14px;
  border: 1.5px solid #cbd5e1;
  border-radius: 10px;
  background: #f8fafc;
  color: #0f172a;
  font-size: 14px;
  font-weight: 600;
  transition: border-color .15s ease, background .15s ease, box-shadow .15s ease;
}
.login-dialog input::placeholder { color: #94a3b8; font-weight: 500; }
.login-dialog input:focus {
  background: #fff;
  border-color: #334155;
  outline: none;
  box-shadow: 0 0 0 3px rgb(15 23 42 / 10%);
}
.login-password-wrap { position: relative; display: flex; align-items: center; }
.login-password-wrap input { padding-right: 42px; }
.login-password-toggle {
  position: absolute;
  right: 8px;
  display: grid;
  place-items: center;
  width: 30px;
  height: 30px;
  padding: 0;
  border: 0;
  border-radius: 7px;
  background: transparent;
  color: #64748b;
}
.login-password-toggle:hover, .login-password-toggle:focus-visible { background: #e2e8f0; color: #0f172a; outline: none; }
.login-password-toggle svg { width: 17px; height: 17px; }
.login-dialog .forgot-link { color: #475569; font-weight: 700; text-decoration: none; }
.login-dialog .forgot-link:hover { color: #111827; text-decoration: underline; }
.login-dialog .button-primary { min-height: 44px; border-radius: 10px; font-size: 14.5px; }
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
.button-primary { background: #1d4ed8; color: white; transition: background .15s ease; }
.button-primary:hover, .button-primary:focus-visible { background: #111827; color: white; }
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
  #registrationForm { padding: 16px; }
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
  #registrationForm { gap: 8px 10px; padding: 14px; }
  #registrationForm label { font-size: 12px; }
  #registrationForm input { padding: 8px; }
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

:root{--swal2-outline: 0 0 0 3px rgba(100, 150, 200, 0.5);--swal2-container-padding: 0.625em;--swal2-backdrop: rgba(0, 0, 0, 0.4);--swal2-backdrop-transition: background-color 0.15s;--swal2-width: 32em;--swal2-padding: 0 0 1.25em;--swal2-border: none;--swal2-border-radius: 0.3125rem;--swal2-background: white;--swal2-color: #545454;--swal2-show-animation: swal2-show 0.3s;--swal2-hide-animation: swal2-hide 0.15s forwards;--swal2-icon-zoom: 1;--swal2-title-padding: 0.8em 1em 0;--swal2-html-container-padding: 1em 1.6em 0.3em;--swal2-input-border: 1px solid #d9d9d9;--swal2-input-border-radius: 0.1875em;--swal2-input-box-shadow: inset 0 1px 1px rgba(0, 0, 0, 0.06), 0 0 0 3px transparent;--swal2-input-background: transparent;--swal2-input-transition: border-color 0.2s, box-shadow 0.2s;--swal2-input-hover-box-shadow: inset 0 1px 1px rgba(0, 0, 0, 0.06), 0 0 0 3px transparent;--swal2-input-focus-border: 1px solid #b4dbed;--swal2-input-focus-box-shadow: inset 0 1px 1px rgba(0, 0, 0, 0.06), 0 0 0 3px rgba(100, 150, 200, 0.5);--swal2-progress-step-background: #add8e6;--swal2-validation-message-background: #f0f0f0;--swal2-validation-message-color: #666;--swal2-footer-border-color: #eee;--swal2-footer-background: transparent;--swal2-footer-color: inherit;--swal2-timer-progress-bar-background: rgba(0, 0, 0, 0.3);--swal2-close-button-position: initial;--swal2-close-button-inset: auto;--swal2-close-button-font-size: 2.5em;--swal2-close-button-color: #ccc;--swal2-close-button-transition: color 0.2s, box-shadow 0.2s;--swal2-close-button-outline: initial;--swal2-close-button-box-shadow: inset 0 0 0 3px transparent;--swal2-close-button-focus-box-shadow: inset var(--swal2-outline);--swal2-close-button-hover-transform: none;--swal2-actions-justify-content: center;--swal2-actions-width: auto;--swal2-actions-margin: 1.25em auto 0;--swal2-actions-padding: 0;--swal2-actions-border-radius: 0;--swal2-actions-background: transparent;--swal2-action-button-transition: background-color 0.2s, box-shadow 0.2s;--swal2-action-button-hover: black 10%;--swal2-action-button-active: black 10%;--swal2-confirm-button-box-shadow: none;--swal2-confirm-button-border-radius: 0.25em;--swal2-confirm-button-background-color: #7066e0;--swal2-confirm-button-color: #fff;--swal2-deny-button-box-shadow: none;--swal2-deny-button-border-radius: 0.25em;--swal2-deny-button-background-color: #dc3741;--swal2-deny-button-color: #fff;--swal2-cancel-button-box-shadow: none;--swal2-cancel-button-border-radius: 0.25em;--swal2-cancel-button-background-color: #6e7881;--swal2-cancel-button-color: #fff;--swal2-toast-show-animation: swal2-toast-show 0.5s;--swal2-toast-hide-animation: swal2-toast-hide 0.1s forwards;--swal2-toast-border: none;--swal2-toast-box-shadow: 0 0 1px hsl(0deg 0% 0% / 0.075), 0 1px 2px hsl(0deg 0% 0% / 0.075), 1px 2px 4px hsl(0deg 0% 0% / 0.075), 1px 3px 8px hsl(0deg 0% 0% / 0.075), 2px 4px 16px hsl(0deg 0% 0% / 0.075)}[data-swal2-theme=dark]{--swal2-dark-theme-black: #19191a;--swal2-dark-theme-white: #e1e1e1;--swal2-background: var(--swal2-dark-theme-black);--swal2-color: var(--swal2-dark-theme-white);--swal2-footer-border-color: #555;--swal2-input-background: color-mix(in srgb, var(--swal2-dark-theme-black), var(--swal2-dark-theme-white) 10%);--swal2-validation-message-background: color-mix( in srgb, var(--swal2-dark-theme-black), var(--swal2-dark-theme-white) 10% );--swal2-validation-message-color: var(--swal2-dark-theme-white);--swal2-timer-progress-bar-background: rgba(255, 255, 255, 0.7)}@media(prefers-color-scheme: dark){[data-swal2-theme=auto]{--swal2-dark-theme-black: #19191a;--swal2-dark-theme-white: #e1e1e1;--swal2-background: var(--swal2-dark-theme-black);--swal2-color: var(--swal2-dark-theme-white);--swal2-footer-border-color: #555;--swal2-input-background: color-mix(in srgb, var(--swal2-dark-theme-black), var(--swal2-dark-theme-white) 10%);--swal2-validation-message-background: color-mix( in srgb, var(--swal2-dark-theme-black), var(--swal2-dark-theme-white) 10% );--swal2-validation-message-color: var(--swal2-dark-theme-white);--swal2-timer-progress-bar-background: rgba(255, 255, 255, 0.7)}}body.swal2-shown:not(.swal2-no-backdrop,.swal2-toast-shown){overflow:hidden}body.swal2-height-auto{height:auto !important}body.swal2-no-backdrop .swal2-container{background-color:rgba(0,0,0,0) !important;pointer-events:none}body.swal2-no-backdrop .swal2-container .swal2-popup{pointer-events:auto}body.swal2-no-backdrop .swal2-container .swal2-modal{box-shadow:0 0 10px var(--swal2-backdrop)}body.swal2-toast-shown .swal2-container{box-sizing:border-box;width:360px;max-width:100%;background-color:rgba(0,0,0,0);pointer-events:none}body.swal2-toast-shown .swal2-container.swal2-top{inset:0 auto auto 50%;transform:translateX(-50%)}body.swal2-toast-shown .swal2-container.swal2-top-end,body.swal2-toast-shown .swal2-container.swal2-top-right{inset:0 0 auto auto}body.swal2-toast-shown .swal2-container.swal2-top-start,body.swal2-toast-shown .swal2-container.swal2-top-left{inset:0 auto auto 0}body.swal2-toast-shown .swal2-container.swal2-center-start,body.swal2-toast-shown .swal2-container.swal2-center-left{inset:50% auto auto 0;transform:translateY(-50%)}body.swal2-toast-shown .swal2-container.swal2-center{inset:50% auto auto 50%;transform:translate(-50%, -50%)}body.swal2-toast-shown .swal2-container.swal2-center-end,body.swal2-toast-shown .swal2-container.swal2-center-right{inset:50% 0 auto auto;transform:translateY(-50%)}body.swal2-toast-shown .swal2-container.swal2-bottom-start,body.swal2-toast-shown .swal2-container.swal2-bottom-left{inset:auto auto 0 0}body.swal2-toast-shown .swal2-container.swal2-bottom{inset:auto auto 0 50%;transform:translateX(-50%)}body.swal2-toast-shown .swal2-container.swal2-bottom-end,body.swal2-toast-shown .swal2-container.swal2-bottom-right{inset:auto 0 0 auto}@media print{body.swal2-shown:not(.swal2-no-backdrop,.swal2-toast-shown){overflow-y:scroll !important}body.swal2-shown:not(.swal2-no-backdrop,.swal2-toast-shown)>[aria-hidden=true]{display:none}body.swal2-shown:not(.swal2-no-backdrop,.swal2-toast-shown) .swal2-container{position:static !important}}div:where(.swal2-container){display:grid;position:fixed;z-index:1060;inset:0;box-sizing:border-box;grid-template-areas:"top-start     top            top-end" "center-start  center         center-end" "bottom-start  bottom-center  bottom-end";grid-template-rows:minmax(min-content, auto) minmax(min-content, auto) minmax(min-content, auto);height:100%;padding:var(--swal2-container-padding);overflow-x:hidden;transition:var(--swal2-backdrop-transition);-webkit-overflow-scrolling:touch}div:where(.swal2-container).swal2-backdrop-show,div:where(.swal2-container).swal2-noanimation{background:var(--swal2-backdrop)}div:where(.swal2-container).swal2-backdrop-hide{background:rgba(0,0,0,0) !important}div:where(.swal2-container).swal2-top-start,div:where(.swal2-container).swal2-center-start,div:where(.swal2-container).swal2-bottom-start{grid-template-columns:minmax(0, 1fr) auto auto}div:where(.swal2-container).swal2-top,div:where(.swal2-container).swal2-center,div:where(.swal2-container).swal2-bottom{grid-template-columns:auto minmax(0, 1fr) auto}div:where(.swal2-container).swal2-top-end,div:where(.swal2-container).swal2-center-end,div:where(.swal2-container).swal2-bottom-end{grid-template-columns:auto auto minmax(0, 1fr)}div:where(.swal2-container).swal2-top-start>.swal2-popup{align-self:start}div:where(.swal2-container).swal2-top>.swal2-popup{grid-column:2;place-self:start center}div:where(.swal2-container).swal2-top-end>.swal2-popup,div:where(.swal2-container).swal2-top-right>.swal2-popup{grid-column:3;place-self:start end}div:where(.swal2-container).swal2-center-start>.swal2-popup,div:where(.swal2-container).swal2-center-left>.swal2-popup{grid-row:2;align-self:center}div:where(.swal2-container).swal2-center>.swal2-popup{grid-column:2;grid-row:2;place-self:center center}div:where(.swal2-container).swal2-center-end>.swal2-popup,div:where(.swal2-container).swal2-center-right>.swal2-popup{grid-column:3;grid-row:2;place-self:center end}div:where(.swal2-container).swal2-bottom-start>.swal2-popup,div:where(.swal2-container).swal2-bottom-left>.swal2-popup{grid-column:1;grid-row:3;align-self:end}div:where(.swal2-container).swal2-bottom>.swal2-popup{grid-column:2;grid-row:3;place-self:end center}div:where(.swal2-container).swal2-bottom-end>.swal2-popup,div:where(.swal2-container).swal2-bottom-right>.swal2-popup{grid-column:3;grid-row:3;place-self:end end}div:where(.swal2-container).swal2-grow-row>.swal2-popup,div:where(.swal2-container).swal2-grow-fullscreen>.swal2-popup{grid-column:1/4;width:100%}div:where(.swal2-container).swal2-grow-column>.swal2-popup,div:where(.swal2-container).swal2-grow-fullscreen>.swal2-popup{grid-row:1/4;align-self:stretch}div:where(.swal2-container).swal2-no-transition{transition:none !important}div:where(.swal2-container)[popover]{width:auto;border:0}div:where(.swal2-container) div:where(.swal2-popup){display:none;position:relative;box-sizing:border-box;grid-template-columns:minmax(0, 100%);width:var(--swal2-width);max-width:100%;padding:var(--swal2-padding);border:var(--swal2-border);border-radius:var(--swal2-border-radius);background:var(--swal2-background);color:var(--swal2-color);font-family:inherit;font-size:1rem}div:where(.swal2-container) div:where(.swal2-popup):focus{outline:none}div:where(.swal2-container) div:where(.swal2-popup).swal2-loading{overflow-y:hidden}div:where(.swal2-container) div:where(.swal2-popup).swal2-draggable{cursor:grab}div:where(.swal2-container) div:where(.swal2-popup).swal2-draggable div:where(.swal2-icon){cursor:grab}div:where(.swal2-container) div:where(.swal2-popup).swal2-dragging{cursor:grabbing}div:where(.swal2-container) div:where(.swal2-popup).swal2-dragging div:where(.swal2-icon){cursor:grabbing}div:where(.swal2-container) h2:where(.swal2-title){position:relative;max-width:100%;margin:0;padding:var(--swal2-title-padding);color:inherit;font-size:1.875em;font-weight:600;text-align:center;text-transform:none;overflow-wrap:break-word;cursor:initial}div:where(.swal2-container) div:where(.swal2-actions){display:flex;z-index:1;box-sizing:border-box;flex-wrap:wrap;align-items:center;justify-content:var(--swal2-actions-justify-content);width:var(--swal2-actions-width);margin:var(--swal2-actions-margin);padding:var(--swal2-actions-padding);border-radius:var(--swal2-actions-border-radius);background:var(--swal2-actions-background)}div:where(.swal2-container) div:where(.swal2-loader){display:none;align-items:center;justify-content:center;width:2.2em;height:2.2em;margin:0 1.875em;animation:swal2-rotate-loading 1.5s linear 0s infinite normal;border-width:.25em;border-style:solid;border-radius:100%;border-color:#2778c4 rgba(0,0,0,0) #2778c4 rgba(0,0,0,0)}div:where(.swal2-container) button:where(.swal2-styled){margin:.3125em;padding:.625em 1.1em;transition:var(--swal2-action-button-transition);border:none;box-shadow:0 0 0 3px rgba(0,0,0,0);font-weight:500}div:where(.swal2-container) button:where(.swal2-styled):not([disabled]){cursor:pointer}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-confirm){border-radius:var(--swal2-confirm-button-border-radius);background:initial;background-color:var(--swal2-confirm-button-background-color);box-shadow:var(--swal2-confirm-button-box-shadow);color:var(--swal2-confirm-button-color);font-size:1em}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-confirm):hover{background-color:color-mix(in srgb, var(--swal2-confirm-button-background-color), var(--swal2-action-button-hover))}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-confirm):active{background-color:color-mix(in srgb, var(--swal2-confirm-button-background-color), var(--swal2-action-button-active))}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-deny){border-radius:var(--swal2-deny-button-border-radius);background:initial;background-color:var(--swal2-deny-button-background-color);box-shadow:var(--swal2-deny-button-box-shadow);color:var(--swal2-deny-button-color);font-size:1em}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-deny):hover{background-color:color-mix(in srgb, var(--swal2-deny-button-background-color), var(--swal2-action-button-hover))}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-deny):active{background-color:color-mix(in srgb, var(--swal2-deny-button-background-color), var(--swal2-action-button-active))}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-cancel){border-radius:var(--swal2-cancel-button-border-radius);background:initial;background-color:var(--swal2-cancel-button-background-color);box-shadow:var(--swal2-cancel-button-box-shadow);color:var(--swal2-cancel-button-color);font-size:1em}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-cancel):hover{background-color:color-mix(in srgb, var(--swal2-cancel-button-background-color), var(--swal2-action-button-hover))}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-cancel):active{background-color:color-mix(in srgb, var(--swal2-cancel-button-background-color), var(--swal2-action-button-active))}div:where(.swal2-container) button:where(.swal2-styled):focus-visible{outline:none;box-shadow:var(--swal2-action-button-focus-box-shadow)}div:where(.swal2-container) button:where(.swal2-styled)[disabled]:not(.swal2-loading){opacity:.4}div:where(.swal2-container) button:where(.swal2-styled)::-moz-focus-inner{border:0}div:where(.swal2-container) div:where(.swal2-footer){margin:1em 0 0;padding:1em 1em 0;border-top:1px solid var(--swal2-footer-border-color);background:var(--swal2-footer-background);color:var(--swal2-footer-color);font-size:1em;text-align:center;cursor:initial}div:where(.swal2-container) .swal2-timer-progress-bar-container{position:absolute;right:0;bottom:0;left:0;grid-column:auto !important;overflow:hidden;border-bottom-right-radius:var(--swal2-border-radius);border-bottom-left-radius:var(--swal2-border-radius)}div:where(.swal2-container) div:where(.swal2-timer-progress-bar){width:100%;height:.25em;background:var(--swal2-timer-progress-bar-background)}div:where(.swal2-container) img:where(.swal2-image){max-width:100%;margin:2em auto 1em;cursor:initial}div:where(.swal2-container) button:where(.swal2-close){position:var(--swal2-close-button-position);inset:var(--swal2-close-button-inset);z-index:2;align-items:center;justify-content:center;width:1.2em;height:1.2em;margin-top:0;margin-right:0;margin-bottom:-1.2em;padding:0;overflow:hidden;transition:var(--swal2-close-button-transition);border:none;border-radius:var(--swal2-border-radius);outline:var(--swal2-close-button-outline);background:rgba(0,0,0,0);color:var(--swal2-close-button-color);font-family:monospace;font-size:var(--swal2-close-button-font-size);cursor:pointer;justify-self:end}div:where(.swal2-container) button:where(.swal2-close):hover{transform:var(--swal2-close-button-hover-transform);background:rgba(0,0,0,0);color:#f27474}div:where(.swal2-container) button:where(.swal2-close):focus-visible{outline:none;box-shadow:var(--swal2-close-button-focus-box-shadow)}div:where(.swal2-container) button:where(.swal2-close)::-moz-focus-inner{border:0}div:where(.swal2-container) div:where(.swal2-html-container){z-index:1;justify-content:center;margin:0;padding:var(--swal2-html-container-padding);overflow:auto;color:inherit;font-size:1.125em;font-weight:normal;line-height:normal;text-align:center;overflow-wrap:break-word;word-break:break-word;cursor:initial}div:where(.swal2-container) input:where(.swal2-input),div:where(.swal2-container) input:where(.swal2-file),div:where(.swal2-container) textarea:where(.swal2-textarea),div:where(.swal2-container) select:where(.swal2-select),div:where(.swal2-container) div:where(.swal2-radio),div:where(.swal2-container) label:where(.swal2-checkbox){margin:1em 2em 3px}div:where(.swal2-container) input:where(.swal2-input),div:where(.swal2-container) input:where(.swal2-file),div:where(.swal2-container) textarea:where(.swal2-textarea){box-sizing:border-box;width:auto;transition:var(--swal2-input-transition);border:var(--swal2-input-border);border-radius:var(--swal2-input-border-radius);background:var(--swal2-input-background);box-shadow:var(--swal2-input-box-shadow);color:inherit;font-size:1.125em}div:where(.swal2-container) input:where(.swal2-input).swal2-inputerror,div:where(.swal2-container) input:where(.swal2-file).swal2-inputerror,div:where(.swal2-container) textarea:where(.swal2-textarea).swal2-inputerror{border-color:#f27474 !important;box-shadow:0 0 2px #f27474 !important}div:where(.swal2-container) input:where(.swal2-input):hover,div:where(.swal2-container) input:where(.swal2-file):hover,div:where(.swal2-container) textarea:where(.swal2-textarea):hover{box-shadow:var(--swal2-input-hover-box-shadow)}div:where(.swal2-container) input:where(.swal2-input):focus,div:where(.swal2-container) input:where(.swal2-file):focus,div:where(.swal2-container) textarea:where(.swal2-textarea):focus{border:var(--swal2-input-focus-border);outline:none;box-shadow:var(--swal2-input-focus-box-shadow)}div:where(.swal2-container) input:where(.swal2-input)::placeholder,div:where(.swal2-container) input:where(.swal2-file)::placeholder,div:where(.swal2-container) textarea:where(.swal2-textarea)::placeholder{color:#ccc}div:where(.swal2-container) .swal2-range{margin:1em 2em 3px;background:var(--swal2-background)}div:where(.swal2-container) .swal2-range input{width:80%}div:where(.swal2-container) .swal2-range output{width:20%;color:inherit;font-weight:600;text-align:center}div:where(.swal2-container) .swal2-range input,div:where(.swal2-container) .swal2-range output{height:2.625em;padding:0;font-size:1.125em;line-height:2.625em}div:where(.swal2-container) .swal2-input{height:2.625em;padding:0 .75em}div:where(.swal2-container) .swal2-file{width:75%;margin-right:auto;margin-left:auto;background:var(--swal2-input-background);font-size:1.125em}div:where(.swal2-container) .swal2-textarea{height:6.75em;padding:.75em}div:where(.swal2-container) .swal2-select{min-width:50%;max-width:100%;padding:.375em .625em;background:var(--swal2-input-background);color:inherit;font-size:1.125em}div:where(.swal2-container) .swal2-radio,div:where(.swal2-container) .swal2-checkbox{align-items:center;justify-content:center;background:var(--swal2-background);color:inherit}div:where(.swal2-container) .swal2-radio label,div:where(.swal2-container) .swal2-checkbox label{margin:0 .6em;font-size:1.125em}div:where(.swal2-container) .swal2-radio input,div:where(.swal2-container) .swal2-checkbox input{flex-shrink:0;margin:0 .4em}div:where(.swal2-container) label:where(.swal2-input-label){display:flex;justify-content:center;margin:1em auto 0}div:where(.swal2-container) div:where(.swal2-validation-message){align-items:center;justify-content:center;margin:1em 0 0;padding:.625em;overflow:hidden;background:var(--swal2-validation-message-background);color:var(--swal2-validation-message-color);font-size:1em;font-weight:300}div:where(.swal2-container) div:where(.swal2-validation-message)::before{content:"!";display:inline-block;width:1.5em;min-width:1.5em;height:1.5em;margin:0 .625em;border-radius:50%;background-color:#f27474;color:#fff;font-weight:600;line-height:1.5em;text-align:center}div:where(.swal2-container) .swal2-progress-steps{flex-wrap:wrap;align-items:center;max-width:100%;margin:1.25em auto;padding:0;background:rgba(0,0,0,0);font-weight:600}div:where(.swal2-container) .swal2-progress-steps li{display:inline-block;position:relative}div:where(.swal2-container) .swal2-progress-steps .swal2-progress-step{z-index:20;flex-shrink:0;width:2em;height:2em;border-radius:2em;background:#2778c4;color:#fff;line-height:2em;text-align:center}div:where(.swal2-container) .swal2-progress-steps .swal2-progress-step.swal2-active-progress-step{background:#2778c4}div:where(.swal2-container) .swal2-progress-steps .swal2-progress-step.swal2-active-progress-step~.swal2-progress-step{background:var(--swal2-progress-step-background);color:#fff}div:where(.swal2-container) .swal2-progress-steps .swal2-progress-step.swal2-active-progress-step~.swal2-progress-step-line{background:var(--swal2-progress-step-background)}div:where(.swal2-container) .swal2-progress-steps .swal2-progress-step-line{z-index:10;flex-shrink:0;width:2.5em;height:.4em;margin:0 -1px;background:#2778c4}div:where(.swal2-icon){position:relative;box-sizing:content-box;justify-content:center;width:5em;height:5em;margin:2.5em auto .6em;zoom:var(--swal2-icon-zoom);border:.25em solid rgba(0,0,0,0);border-radius:50%;border-color:#000;font-family:inherit;line-height:5em;cursor:default;user-select:none}div:where(.swal2-icon) .swal2-icon-content{display:flex;align-items:center;font-size:3.75em}div:where(.swal2-icon).swal2-error{border-color:#f27474;color:#f27474}div:where(.swal2-icon).swal2-error .swal2-x-mark{position:relative;flex-grow:1}div:where(.swal2-icon).swal2-error [class^=swal2-x-mark-line]{display:block;position:absolute;top:2.3125em;width:2.9375em;height:.3125em;border-radius:.125em;background-color:#f27474}div:where(.swal2-icon).swal2-error [class^=swal2-x-mark-line][class$=left]{left:1.0625em;transform:rotate(45deg)}div:where(.swal2-icon).swal2-error [class^=swal2-x-mark-line][class$=right]{right:1em;transform:rotate(-45deg)}div:where(.swal2-icon).swal2-error.swal2-icon-show{animation:swal2-animate-error-icon .5s}div:where(.swal2-icon).swal2-error.swal2-icon-show .swal2-x-mark{animation:swal2-animate-error-x-mark .5s}div:where(.swal2-icon).swal2-warning{border-color:#f8bb86;color:#f8bb86}div:where(.swal2-icon).swal2-warning.swal2-icon-show{animation:swal2-animate-error-icon .5s}div:where(.swal2-icon).swal2-warning.swal2-icon-show .swal2-icon-content{animation:swal2-animate-i-mark .5s}div:where(.swal2-icon).swal2-info{border-color:#3fc3ee;color:#3fc3ee}div:where(.swal2-icon).swal2-info.swal2-icon-show{animation:swal2-animate-error-icon .5s}div:where(.swal2-icon).swal2-info.swal2-icon-show .swal2-icon-content{animation:swal2-animate-i-mark .8s}div:where(.swal2-icon).swal2-question{border-color:#87adbd;color:#87adbd}div:where(.swal2-icon).swal2-question.swal2-icon-show{animation:swal2-animate-error-icon .5s}div:where(.swal2-icon).swal2-question.swal2-icon-show .swal2-icon-content{animation:swal2-animate-question-mark .8s}div:where(.swal2-icon).swal2-success{border-color:#a5dc86;color:#a5dc86}div:where(.swal2-icon).swal2-success [class^=swal2-success-circular-line]{position:absolute;width:3.75em;height:7.5em;border-radius:50%}div:where(.swal2-icon).swal2-success [class^=swal2-success-circular-line][class$=left]{top:-0.4375em;left:-2.0635em;transform:rotate(-45deg);transform-origin:3.75em 3.75em;border-radius:7.5em 0 0 7.5em}div:where(.swal2-icon).swal2-success [class^=swal2-success-circular-line][class$=right]{top:-0.6875em;left:1.875em;transform:rotate(-45deg);transform-origin:0 3.75em;border-radius:0 7.5em 7.5em 0}div:where(.swal2-icon).swal2-success .swal2-success-ring{position:absolute;z-index:2;top:-0.25em;left:-0.25em;box-sizing:content-box;width:100%;height:100%;border:.25em solid rgba(165,220,134,.3);border-radius:50%}div:where(.swal2-icon).swal2-success .swal2-success-fix{position:absolute;z-index:1;top:.5em;left:1.625em;width:.4375em;height:5.625em;transform:rotate(-45deg)}div:where(.swal2-icon).swal2-success [class^=swal2-success-line]{display:block;position:absolute;z-index:2;height:.3125em;border-radius:.125em;background-color:#a5dc86}div:where(.swal2-icon).swal2-success [class^=swal2-success-line][class$=tip]{top:2.875em;left:.8125em;width:1.5625em;transform:rotate(45deg)}div:where(.swal2-icon).swal2-success [class^=swal2-success-line][class$=long]{top:2.375em;right:.5em;width:2.9375em;transform:rotate(-45deg)}div:where(.swal2-icon).swal2-success.swal2-icon-show .swal2-success-line-tip{animation:swal2-animate-success-line-tip .75s}div:where(.swal2-icon).swal2-success.swal2-icon-show .swal2-success-line-long{animation:swal2-animate-success-line-long .75s}div:where(.swal2-icon).swal2-success.swal2-icon-show .swal2-success-circular-line-right{animation:swal2-rotate-success-circular-line 4.25s ease-in}[class^=swal2]{-webkit-tap-highlight-color:rgba(0,0,0,0)}.swal2-show{animation:var(--swal2-show-animation)}.swal2-hide{animation:var(--swal2-hide-animation)}.swal2-noanimation{transition:none}.swal2-scrollbar-measure{position:absolute;top:-9999px;width:50px;height:50px;overflow:scroll}.swal2-rtl .swal2-close{margin-right:initial;margin-left:0}.swal2-rtl .swal2-timer-progress-bar{right:0;left:auto}.swal2-toast{box-sizing:border-box;grid-column:1/4 !important;grid-row:1/4 !important;grid-template-columns:min-content auto min-content;padding:1em;overflow-y:hidden;border:var(--swal2-toast-border);background:var(--swal2-background);box-shadow:var(--swal2-toast-box-shadow);pointer-events:auto}.swal2-toast>*{grid-column:2}.swal2-toast h2:where(.swal2-title){margin:.5em 1em;padding:0;font-size:1em;text-align:initial}.swal2-toast .swal2-loading{justify-content:center}.swal2-toast input:where(.swal2-input){height:2em;margin:.5em;font-size:1em}.swal2-toast .swal2-validation-message{font-size:1em}.swal2-toast div:where(.swal2-footer){margin:.5em 0 0;padding:.5em 0 0;font-size:.8em}.swal2-toast button:where(.swal2-close){grid-column:3/3;grid-row:1/99;align-self:center;width:.8em;height:.8em;margin:0;font-size:2em}.swal2-toast div:where(.swal2-html-container){margin:.5em 1em;padding:0;overflow:initial;font-size:1em;text-align:initial}.swal2-toast div:where(.swal2-html-container):empty{padding:0}.swal2-toast .swal2-loader{grid-column:1;grid-row:1/99;align-self:center;width:2em;height:2em;margin:.25em}.swal2-toast .swal2-icon{grid-column:1;grid-row:1/99;align-self:center;width:2em;min-width:2em;height:2em;margin:0 .5em 0 0}.swal2-toast .swal2-icon .swal2-icon-content{display:flex;align-items:center;font-size:1.8em;font-weight:bold}.swal2-toast .swal2-icon.swal2-success .swal2-success-ring{width:2em;height:2em}.swal2-toast .swal2-icon.swal2-error [class^=swal2-x-mark-line]{top:.875em;width:1.375em}.swal2-toast .swal2-icon.swal2-error [class^=swal2-x-mark-line][class$=left]{left:.3125em}.swal2-toast .swal2-icon.swal2-error [class^=swal2-x-mark-line][class$=right]{right:.3125em}.swal2-toast div:where(.swal2-actions){justify-content:flex-start;height:auto;margin:0;margin-top:.5em;padding:0 .5em}.swal2-toast button:where(.swal2-styled){margin:.25em .5em;padding:.4em .6em;font-size:1em}.swal2-toast .swal2-success{border-color:#a5dc86}.swal2-toast .swal2-success [class^=swal2-success-circular-line]{position:absolute;width:1.6em;height:3em;border-radius:50%}.swal2-toast .swal2-success [class^=swal2-success-circular-line][class$=left]{top:-0.8em;left:-0.5em;transform:rotate(-45deg);transform-origin:2em 2em;border-radius:4em 0 0 4em}.swal2-toast .swal2-success [class^=swal2-success-circular-line][class$=right]{top:-0.25em;left:.9375em;transform-origin:0 1.5em;border-radius:0 4em 4em 0}.swal2-toast .swal2-success .swal2-success-ring{width:2em;height:2em}.swal2-toast .swal2-success .swal2-success-fix{top:0;left:.4375em;width:.4375em;height:2.6875em}.swal2-toast .swal2-success [class^=swal2-success-line]{height:.3125em}.swal2-toast .swal2-success [class^=swal2-success-line][class$=tip]{top:1.125em;left:.1875em;width:.75em}.swal2-toast .swal2-success [class^=swal2-success-line][class$=long]{top:.9375em;right:.1875em;width:1.375em}.swal2-toast .swal2-success.swal2-icon-show .swal2-success-line-tip{animation:swal2-toast-animate-success-line-tip .75s}.swal2-toast .swal2-success.swal2-icon-show .swal2-success-line-long{animation:swal2-toast-animate-success-line-long .75s}.swal2-toast.swal2-show{animation:var(--swal2-toast-show-animation)}.swal2-toast.swal2-hide{animation:var(--swal2-toast-hide-animation)}@keyframes swal2-show{0%{transform:translate3d(0, -50px, 0) scale(0.9);opacity:0}100%{transform:translate3d(0, 0, 0) scale(1);opacity:1}}@keyframes swal2-hide{0%{transform:translate3d(0, 0, 0) scale(1);opacity:1}100%{transform:translate3d(0, -50px, 0) scale(0.9);opacity:0}}@keyframes swal2-animate-success-line-tip{0%{top:1.1875em;left:.0625em;width:0}54%{top:1.0625em;left:.125em;width:0}70%{top:2.1875em;left:-0.375em;width:3.125em}84%{top:3em;left:1.3125em;width:1.0625em}100%{top:2.8125em;left:.8125em;width:1.5625em}}@keyframes swal2-animate-success-line-long{0%{top:3.375em;right:2.875em;width:0}65%{top:3.375em;right:2.875em;width:0}84%{top:2.1875em;right:0;width:3.4375em}100%{top:2.375em;right:.5em;width:2.9375em}}@keyframes swal2-rotate-success-circular-line{0%{transform:rotate(-45deg)}5%{transform:rotate(-45deg)}12%{transform:rotate(-405deg)}100%{transform:rotate(-405deg)}}@keyframes swal2-animate-error-x-mark{0%{margin-top:1.625em;transform:scale(0.4);opacity:0}50%{margin-top:1.625em;transform:scale(0.4);opacity:0}80%{margin-top:-0.375em;transform:scale(1.15)}100%{margin-top:0;transform:scale(1);opacity:1}}@keyframes swal2-animate-error-icon{0%{transform:rotateX(100deg);opacity:0}100%{transform:rotateX(0deg);opacity:1}}@keyframes swal2-rotate-loading{0%{transform:rotate(0deg)}100%{transform:rotate(360deg)}}@keyframes swal2-animate-question-mark{0%{transform:rotateY(-360deg)}100%{transform:rotateY(0)}}@keyframes swal2-animate-i-mark{0%{transform:rotateZ(45deg);opacity:0}25%{transform:rotateZ(-25deg);opacity:.4}50%{transform:rotateZ(15deg);opacity:.8}75%{transform:rotateZ(-5deg);opacity:1}100%{transform:rotateX(0);opacity:1}}@keyframes swal2-toast-show{0%{transform:translateY(-0.625em) rotateZ(2deg)}33%{transform:translateY(0) rotateZ(-2deg)}66%{transform:translateY(0.3125em) rotateZ(2deg)}100%{transform:translateY(0) rotateZ(0deg)}}@keyframes swal2-toast-hide{100%{transform:rotateZ(1deg);opacity:0}}@keyframes swal2-toast-animate-success-line-tip{0%{top:.5625em;left:.0625em;width:0}54%{top:.125em;left:.125em;width:0}70%{top:.625em;left:-0.25em;width:1.625em}84%{top:1.0625em;left:.75em;width:.5em}100%{top:1.125em;left:.1875em;width:.75em}}@keyframes swal2-toast-animate-success-line-long{0%{top:1.625em;right:1.375em;width:0}65%{top:1.25em;right:.9375em;width:0}84%{top:.9375em;right:0;width:1.125em}100%{top:.9375em;right:.1875em;width:1.375em}}

</style>
  
  <style nonce="{{ request()->attributes->get('cspNonce') }}">
    #loginForm :disabled { cursor: not-allowed; opacity: .6; }
    .login-lockout-overlay { position: fixed; z-index: 1040; inset: 0; display: grid; place-items: center; padding: 24px; background: rgb(17 35 33 / 58%); -webkit-backdrop-filter: blur(7px); backdrop-filter: blur(7px); }
    .login-lockout-overlay[hidden] { display: none; }
    .login-lockout-card { width: min(390px, 100%); padding: 30px 26px; border: 1px solid rgb(255 255 255 / 70%); border-radius: 20px; background: #fff; color: #172a29; text-align: center; box-shadow: 0 24px 70px rgb(0 0 0 / 24%); }
    .login-lockout-icon { display: grid; width: 52px; height: 52px; place-items: center; margin: 0 auto 16px; border-radius: 50%; background: #fff1df; color: #9a5700; font-size: 25px; }
    .login-lockout-card h2 { margin: 0 0 8px; font-size: 20px; }
    .login-lockout-card p { margin: 0; color: #647773; font-size: 14px; line-height: 1.5; }
    .login-lockout-timer { display: block; margin-top: 18px; color: #124b48; font-size: clamp(42px, 12vw, 58px); font-variant-numeric: tabular-nums; font-weight: 800; letter-spacing: .04em; line-height: 1; }
    .forgot-row { display: flex; justify-content: flex-end; margin-top: -4px; }
    .forgot-link { padding: 0; border: 0; background: none; color: var(--primary); font: inherit; font-size: 13px; font-weight: 700; text-decoration: underline; cursor: pointer; }
    .forgot-link:hover, .forgot-link:focus-visible { color: var(--primary-dark); }
    .auth-status { margin: 0; padding: 10px 12px; border: 1px solid #b8d7d1; border-radius: 8px; background: #eaf5f2; color: #14514b; font-size: 13px; font-weight: 600; line-height: 1.45; }
    .auth-status.is-error { border-color: #f3b8b8; background: #fdecec; color: #9b1c1c; }
    .auth-status[hidden] { display: none; }
    @media (prefers-reduced-motion: reduce) { .login-lockout-overlay { -webkit-backdrop-filter: none; backdrop-filter: none; } }
  </style>
  <script nonce="{{ request()->attributes->get('cspNonce') }}">
  /* Login lockout: 3 unsuccessful sign-ins lock the form for 5 minutes.
     Every lockout after the first lasts 1 hour. A successful sign-in resets everything.
     Runs before admin.js (which is deferred) so it can watch the login request. */
  (() => {
    'use strict';
    const MAX_ATTEMPTS = 3;
    const FIRST_LOCK_MINUTES = 5;
    const REPEAT_LOCK_MINUTES = 60;
    const KEY = 'ibs-login-lock';
    let timer = null;
    let lockoutOverlayTimer = null;
    let announcedLockUntil = 0;

    const read = () => {
      try {
        const v = JSON.parse(localStorage.getItem(KEY) || '{}');
        return {fails: Number(v.fails) || 0, lockedUntil: Number(v.lockedUntil) || 0, lockouts: Number(v.lockouts) || 0};
      } catch { return {fails: 0, lockedUntil: 0, lockouts: 0}; }
    };
    const write = state => { try { localStorage.setItem(KEY, JSON.stringify(state)); } catch {} };
    const clear = () => { try { localStorage.removeItem(KEY); } catch {} };
    const remainingMs = () => Math.max(0, read().lockedUntil - Date.now());
    const format = ms => {
      const total = Math.ceil(ms / 1000);
      const hours = Math.floor(total / 3600);
      const minutes = Math.floor((total % 3600) / 60);
      const seconds = String(total % 60).padStart(2, '0');
      return hours > 0 ? `${hours}:${String(minutes).padStart(2, '0')}:${seconds}` : `${minutes}:${seconds}`;
    };
    const nextLockMinutes = lockouts => (lockouts === 0 ? FIRST_LOCK_MINUTES : REPEAT_LOCK_MINUTES);
    const lockMessage = () => `Too many unsuccessful sign-in attempts. Try again in ${format(remainingMs())}.`;

    function updateLockoutOverlay(locked, message) {
      const overlay = document.getElementById('loginLockoutOverlay');
      const countdown = document.getElementById('loginLockoutCountdown');
      const shell = document.querySelector('.shell');
      if (!overlay || !countdown) return;

      const wasHidden = overlay.hidden;
      overlay.hidden = !locked;
      if (shell) shell.inert = locked;
      if (locked) {
        countdown.textContent = format(remainingMs());
        overlay.setAttribute('aria-label', message);
        if (wasHidden) {
          overlay.focus({preventScroll: true});
        }
      } else {
        countdown.textContent = '';
      }
    }

    function registerFailure() {
      let state = read();
      if (state.lockedUntil && state.lockedUntil <= Date.now()) state = {fails: 0, lockedUntil: 0, lockouts: state.lockouts};
      state.fails += 1;
      if (state.fails >= MAX_ATTEMPTS) {
        state.lockedUntil = Date.now() + nextLockMinutes(state.lockouts) * 60 * 1000;
        state.lockouts += 1;
      }
      write(state);
      if (state.fails < MAX_ATTEMPTS) {
        const remaining = MAX_ATTEMPTS - state.fails;
        const minutes = nextLockMinutes(state.lockouts);
        const duration = minutes >= 60 ? `${minutes / 60} hour${minutes === 60 ? '' : 's'}` : `${minutes} minutes`;
        window.dispatchEvent(new CustomEvent('ibs:login-attempts', {
          detail: {
            message: `Incorrect credentials. ${remaining} attempt${remaining === 1 ? '' : 's'} remaining before sign-in is locked for ${duration}.`,
          },
        }));
      }
    }

    function refresh() {
      const form = document.getElementById('loginForm');
      if (!form) return;
      let state = read();
      const left = remainingMs();
      if (state.lockedUntil && !left) {
        write({fails: 0, lockedUntil: 0, lockouts: state.lockouts});
        state = read();
      }
      const locked = left > 0;
      form.querySelectorAll('input, button[type="submit"]').forEach(node => { node.disabled = locked; });
      updateLockoutOverlay(locked, lockMessage());
      if (locked && state.lockedUntil !== announcedLockUntil) {
        announcedLockUntil = state.lockedUntil;
        window.dispatchEvent(new CustomEvent('ibs:login-lock', {
          detail: {message: lockMessage(), lockedUntil: state.lockedUntil},
        }));
      }
      clearInterval(timer);
      timer = locked ? setInterval(refresh, 1000) : null;
      clearInterval(lockoutOverlayTimer);
      lockoutOverlayTimer = locked
        ? setInterval(() => updateLockoutOverlay(remainingMs() > 0, lockMessage()), 1000)
        : null;
    }

    const nativeFetch = window.fetch.bind(window);
    window.fetch = async (input, init) => {
      const url = typeof input === 'string' ? input : (input && input.url) || String(input || '');
      const method = String((init && init.method) || (input && input.method) || 'GET').toUpperCase();
      if (method !== 'POST' || !/auth\/login\.php/.test(url)) return nativeFetch(input, init);

      if (remainingMs() > 0) {
        refresh();
        return new Response(JSON.stringify({message: lockMessage()}), {status: 429, headers: {'Content-Type': 'application/json'}});
      }
      const response = await nativeFetch(input, init);
      if (response.ok) clear();
      else if ([400, 401, 403, 422].includes(response.status)) registerFailure();
      refresh();
      setTimeout(refresh, 50);
      return response;
    };

    window.addEventListener('storage', refresh);
    document.addEventListener('DOMContentLoaded', refresh);
  })();
  </script>
  <script nonce="{{ request()->attributes->get('cspNonce') }}">
  /* Forgot password: request a reset link, then set a new password from the emailed link.
     Needs POST /api/auth/forgot-password.php and POST /api/auth/reset-password.php. */
  (() => {
    'use strict';
    const COOLDOWN_SECONDS = 60;
    const MIN_PASSWORD = 12;
    let selectedRole = '';
    let cooldownTimer = null;

    const $ = id => document.getElementById(id);
    const api = path => new URL(`/api/${path}`, window.location.origin);

    document.addEventListener('click', event => {
      const button = event.target.closest('[data-login-role]');
      if (button) selectedRole = button.dataset.loginRole || '';
    }, true);

    async function post(path, body) {
      const response = await fetch(api(path), {
        method: 'POST',
        headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
        body: JSON.stringify(body),
      });
      let data = {};
      try { data = await response.json(); } catch {}
      if (!response.ok) throw new Error(data.message || data.error || `Request failed (${response.status}).`);
      return data;
    }

    function status(node, text, isError = false) {
      node.textContent = text;
      node.classList.toggle('is-error', isError);
      node.hidden = !text;
    }

    function startCooldown(button, label) {
      let left = COOLDOWN_SECONDS;
      clearInterval(cooldownTimer);
      button.disabled = true;
      const tick = () => {
        if (left <= 0) {
          clearInterval(cooldownTimer);
          button.disabled = false;
          button.textContent = label;
          return;
        }
        button.textContent = `Resend in ${left}s`;
        left -= 1;
      };
      tick();
      cooldownTimer = setInterval(tick, 1000);
    }

    document.addEventListener('DOMContentLoaded', () => {
      const forgotDialog = $('forgotDialog');
      const forgotForm = $('forgotForm');
      const forgotStatus = $('forgotStatus');
      const forgotSubmit = forgotForm.querySelector('button[type="submit"]');
      const resetDialog = $('resetDialog');
      const resetForm = $('resetForm');
      const resetStatus = $('resetStatus');
      const resetSubmit = resetForm.querySelector('button[type="submit"]');

      $('forgotPasswordLink').addEventListener('click', () => {
        const loginEmail = $('loginForm').elements.email.value.trim();
        if (loginEmail.includes('@')) forgotForm.elements.email.value = loginEmail;
        status(forgotStatus, '');
        forgotDialog.showModal();
        forgotForm.elements.email.focus();
      });
      $('closeForgotDialog').addEventListener('click', () => forgotDialog.close());
      $('forgotBack').addEventListener('click', () => forgotDialog.close());

      forgotForm.addEventListener('submit', async event => {
        event.preventDefault();
        if (!forgotForm.reportValidity()) return;
        forgotSubmit.disabled = true;
        status(forgotStatus, '');
        try {
          await post('auth/forgot-password.php', {email: forgotForm.elements.email.value.trim(), role: selectedRole});
          status(forgotStatus, 'If an administrator account exists for that email, a password reset link has been sent. The link expires shortly, so please use it soon.');
          startCooldown(forgotSubmit, 'Send reset link');
        } catch (error) {
          status(forgotStatus, error.message, true);
          forgotSubmit.disabled = false;
        }
      });

      const params = new URLSearchParams(window.location.search);
      const token = params.get('reset_token');
      const closeReset = () => {
        params.delete('reset_token');
        const query = params.toString();
        history.replaceState(null, '', window.location.pathname + (query ? `?${query}` : '') + window.location.hash);
        resetDialog.close();
      };
      if (token) {
        resetDialog.showModal();
        resetForm.elements.password.focus();
      }
      $('closeResetDialog').addEventListener('click', closeReset);
      resetDialog.addEventListener('cancel', event => { event.preventDefault(); closeReset(); });

      resetForm.addEventListener('submit', async event => {
        event.preventDefault();
        if (!resetForm.reportValidity()) return;
        const password = resetForm.elements.password.value;
        if (password.length < MIN_PASSWORD) { status(resetStatus, `Use at least ${MIN_PASSWORD} characters.`, true); return; }
        if (password !== resetForm.elements.password_confirm.value) { status(resetStatus, 'The passwords do not match.', true); return; }
        resetSubmit.disabled = true;
        status(resetStatus, '');
        try {
          await post('auth/reset-password.php', {token, password, password_confirm: resetForm.elements.password_confirm.value});
          status(resetStatus, 'Your password has been updated. You can now sign in with your new password.');
          resetForm.reset();
          setTimeout(closeReset, 2500);
        } catch (error) {
          status(resetStatus, error.message, true);
          resetSubmit.disabled = false;
        }
      });
    });
  })();
  </script>
  <script nonce="{{ request()->attributes->get('cspNonce') }}">
/*!
* sweetalert2 v11.26.25
* Released under the MIT License.
*/
!function(e,t){"object"==typeof exports&&"undefined"!=typeof module?module.exports=t():"function"==typeof define&&define.amd?define(t):(e="undefined"!=typeof globalThis?globalThis:e||self).Sweetalert2=t()}(this,function(){"use strict";function e(e,t,n){if("function"==typeof e?e===t:e.has(t))return arguments.length<3?t:n;throw new TypeError("Private element is not present on this object")}function t(t,n){return t.get(e(t,n))}function n(e,t,n){(function(e,t){if(t.has(e))throw new TypeError("Cannot initialize the same private elements twice on an object")})(e,t),t.set(e,n)}const o={},i=e=>new Promise(t=>{if(!e)return t();const n=window.scrollX,i=window.scrollY;o.restoreFocusTimeout=setTimeout(()=>{o.previousActiveElement instanceof HTMLElement?(o.previousActiveElement.focus(),o.previousActiveElement=null):document.body&&document.body.focus(),t()},100),window.scrollTo(n,i)}),s="swal2-",r=["container","shown","height-auto","iosfix","popup","modal","no-backdrop","no-transition","toast","toast-shown","show","hide","close","title","html-container","actions","confirm","deny","cancel","footer","icon","icon-content","image","input","file","range","select","radio","checkbox","label","textarea","inputerror","input-label","validation-message","progress-steps","active-progress-step","progress-step","progress-step-line","loader","loading","styled","top","top-start","top-end","top-left","top-right","center","center-start","center-end","center-left","center-right","bottom","bottom-start","bottom-end","bottom-left","bottom-right","grow-row","grow-column","grow-fullscreen","rtl","timer-progress-bar","timer-progress-bar-container","scrollbar-measure","icon-success","icon-warning","icon-info","icon-question","icon-error","draggable","dragging"].reduce((e,t)=>(e[t]=s+t,e),{}),a=["success","warning","info","question","error"].reduce((e,t)=>(e[t]=s+t,e),{}),l="SweetAlert2:",c=e=>e.charAt(0).toUpperCase()+e.slice(1),u=e=>{console.warn(`${l} ${"object"==typeof e?e.join(" "):e}`)},d=e=>{console.error(`${l} ${e}`)},p=[],m=(e,t=null)=>{var n;n=`"${e}" is deprecated and will be removed in the next major release.${t?` Use "${t}" instead.`:""}`,p.includes(n)||(p.push(n),u(n))},h=e=>"function"==typeof e?e():e,g=e=>e&&"function"==typeof e.toPromise,f=e=>g(e)?e.toPromise():Promise.resolve(e),b=e=>e&&Promise.resolve(e)===e,y=()=>document.body.querySelector(`.${r.container}`),v=e=>{const t=y();return t?t.querySelector(e):null},w=e=>v(`.${e}`),C=()=>w(r.popup),A=()=>w(r.icon),E=()=>w(r.title),k=()=>w(r["html-container"]),B=()=>w(r.image),$=()=>w(r["progress-steps"]),L=()=>w(r["validation-message"]),P=()=>v(`.${r.actions} .${r.confirm}`),x=()=>v(`.${r.actions} .${r.cancel}`),T=()=>v(`.${r.actions} .${r.deny}`),S=()=>v(`.${r.loader}`),O=()=>w(r.actions),M=()=>w(r.footer),H=()=>w(r["timer-progress-bar"]),j=()=>w(r.close),I=()=>{const e=C();if(!e)return[];const t=e.querySelectorAll('[tabindex]:not([tabindex="-1"]):not([tabindex="0"])'),n=Array.from(t).sort((e,t)=>{const n=parseInt(e.getAttribute("tabindex")||"0"),o=parseInt(t.getAttribute("tabindex")||"0");return n>o?1:n<o?-1:0}),o=e.querySelectorAll('\n  a[href],\n  area[href],\n  input:not([disabled]),\n  select:not([disabled]),\n  textarea:not([disabled]),\n  button:not([disabled]),\n  iframe,\n  object,\n  embed,\n  [tabindex="0"],\n  [contenteditable],\n  audio[controls],\n  video[controls],\n  summary\n'),i=Array.from(o).filter(e=>"-1"!==e.getAttribute("tabindex"));return[...new Set(n.concat(i))].filter(e=>ee(e))},D=()=>N(document.body,r.shown)&&!N(document.body,r["toast-shown"])&&!N(document.body,r["no-backdrop"]),V=()=>{const e=C();return!!e&&N(e,r.toast)},q=(e,t)=>{if(e.textContent="",t){const n=(new DOMParser).parseFromString(t,"text/html"),o=n.querySelector("head");o&&Array.from(o.childNodes).forEach(t=>{e.appendChild(t)});const i=n.querySelector("body");i&&Array.from(i.childNodes).forEach(t=>{t instanceof HTMLVideoElement||t instanceof HTMLAudioElement?e.appendChild(t.cloneNode(!0)):e.appendChild(t)})}},N=(e,t)=>!!t&&t.split(/\s+/).every(t=>e.classList.contains(t)),_=(e,t,n)=>{if(((e,t)=>{Array.from(e.classList).forEach(n=>{Object.values(r).includes(n)||Object.values(a).includes(n)||Object.values(t.showClass||{}).includes(n)||e.classList.remove(n)})})(e,t),!t.customClass)return;const o=t.customClass[n];o&&("string"==typeof o||o.forEach?z(e,o):u(`Invalid type of customClass.${n}! Expected string or iterable object, got "${typeof o}"`))},F=(e,t)=>{if(!t)return null;switch(t){case"select":case"textarea":case"file":return e.querySelector(`.${r.popup} > .${r[t]}`);case"checkbox":return e.querySelector(`.${r.popup} > .${r.checkbox} input`);case"radio":return e.querySelector(`.${r.popup} > .${r.radio} input:checked`)||e.querySelector(`.${r.popup} > .${r.radio} input:first-child`);case"range":return e.querySelector(`.${r.popup} > .${r.range} input`);default:return e.querySelector(`.${r.popup} > .${r.input}`)}},R=e=>{if(e.focus(),"file"!==e.type){const t=e.value;e.value="",e.value=t}},U=(e,t,n)=>{if(!e||!t)return;const o="string"==typeof t?t.split(/\s+/).filter(Boolean):t;(Array.isArray(e)?e:[e]).forEach(e=>{o.forEach(t=>{n?e.classList.add(t):e.classList.remove(t)})})},z=(e,t)=>{U(e,t,!0)},W=(e,t)=>{U(e,t,!1)},K=(e,t)=>Array.from(e.children).find(e=>e instanceof HTMLElement&&N(e,t)),Y=(e,t,n)=>{n===`${parseInt(`${n}`)}`&&(n=parseInt(n)),n||0===n?e.style.setProperty(t,"number"==typeof n?`${n}px`:n):e.style.removeProperty(t)},X=(e,t="flex")=>{e&&(e.style.display=t)},Z=e=>{e&&(e.style.display="none")},J=(e,t="block")=>{e&&new MutationObserver(()=>{Q(e,e.innerHTML,t)}).observe(e,{childList:!0,subtree:!0})},G=(e,t,n,o)=>{const i=e.querySelector(t);i&&i.style.setProperty(n,o)},Q=(e,t,n="flex")=>{t?X(e,n):Z(e)},ee=e=>Boolean(e&&(e.offsetWidth||e.offsetHeight||e.getClientRects().length)),te=e=>Boolean(e.scrollHeight>e.clientHeight),ne=e=>{const t=window.getComputedStyle(e),n=parseFloat(t.getPropertyValue("animation-duration")||"0"),o=parseFloat(t.getPropertyValue("transition-duration")||"0");return n>0||o>0},oe=(e,t=!1)=>{const n=H();n&&ee(n)&&(t&&(n.style.transition="none",n.style.width="100%"),setTimeout(()=>{n.style.transition=`width ${e/1e3}s linear`,n.style.width="0%"},10))},ie=`\n <div aria-labelledby="${r.title}" aria-describedby="${r["html-container"]}" class="${r.popup}" tabindex="-1">\n   <button type="button" class="${r.close}"></button>\n   <ul class="${r["progress-steps"]}"></ul>\n   <div class="${r.icon}"></div>\n   <img class="${r.image}" />\n   <h2 class="${r.title}" id="${r.title}"></h2>\n   <div class="${r["html-container"]}" id="${r["html-container"]}"></div>\n   <input class="${r.input}" id="${r.input}" />\n   <input type="file" class="${r.file}" />\n   <div class="${r.range}">\n     <input type="range" />\n     <output></output>\n   </div>\n   <select class="${r.select}" id="${r.select}"></select>\n   <div class="${r.radio}"></div>\n   <label class="${r.checkbox}">\n     <input type="checkbox" id="${r.checkbox}" />\n     <span class="${r.label}"></span>\n   </label>\n   <textarea class="${r.textarea}" id="${r.textarea}"></textarea>\n   <div class="${r["validation-message"]}" id="${r["validation-message"]}"></div>\n   <div class="${r.actions}">\n     <div class="${r.loader}"></div>\n     <button type="button" class="${r.confirm}"></button>\n     <button type="button" class="${r.deny}"></button>\n     <button type="button" class="${r.cancel}"></button>\n   </div>\n   <div class="${r.footer}"></div>\n   <div class="${r["timer-progress-bar-container"]}">\n     <div class="${r["timer-progress-bar"]}"></div>\n   </div>\n </div>\n`.replace(/(^|\n)\s*/g,""),se=()=>{o.currentInstance&&o.currentInstance.resetValidationMessage()},re=e=>{const t=(()=>{const e=y();return!!e&&(e.remove(),W([document.documentElement,document.body],[r["no-backdrop"],r["toast-shown"],r["has-column"]]),!0)})();if("undefined"==typeof window||"undefined"==typeof document)return void d("SweetAlert2 requires document to initialize");const n=document.createElement("div");n.className=r.container,t&&z(n,r["no-transition"]),q(n,ie),n.dataset.swal2Theme=e.theme;const i=(e=>{if("string"==typeof e){const t=document.querySelector(e);if(!t)throw new Error(`Target element "${e}" not found`);return t}return e})(e.target||"body");i.appendChild(n),e.topLayer&&(n.setAttribute("popover",""),n.showPopover()),(e=>{const t=C();t&&(t.setAttribute("role",e.toast?"alert":"dialog"),t.setAttribute("aria-live",e.toast?"polite":"assertive"),e.toast||t.setAttribute("aria-modal","true"))})(e),(e=>{"rtl"===window.getComputedStyle(e).direction&&(z(y(),r.rtl),o.isRTL=!0)})(i),(()=>{const e=C();if(!e)return;const t=K(e,r.input),n=K(e,r.file),o=e.querySelector(`.${r.range} input`),i=e.querySelector(`.${r.range} output`),s=K(e,r.select),a=e.querySelector(`.${r.checkbox} input`),l=K(e,r.textarea);t&&(t.oninput=se),n&&(n.onchange=se),s&&(s.onchange=se),a&&(a.onchange=se),l&&(l.oninput=se),o&&i&&(o.oninput=()=>{se(),i.value=o.value},o.onchange=()=>{se(),i.value=o.value})})()},ae=(e,t)=>{e instanceof HTMLElement?t.appendChild(e):"object"==typeof e?le(e,t):e&&q(t,e)},le=(e,t)=>{"jquery"in e?ce(t,e):q(t,e.toString())},ce=(e,t)=>{if(e.textContent="",0 in t)for(let n=0;n in t;n++)e.appendChild(t[n].cloneNode(!0));else e.appendChild(t.cloneNode(!0))},ue=(e,t)=>{const n=O(),o=S();n&&o&&(t.showConfirmButton||t.showDenyButton||t.showCancelButton?X(n):Z(n),_(n,t,"actions"),function(e,t,n){const o=P(),i=T(),s=x();if(!o||!i||!s)return;de(o,"confirm",n),de(i,"deny",n),de(s,"cancel",n),function(e,t,n,o){if(!o.buttonsStyling)return void W([e,t,n],r.styled);z([e,t,n],r.styled);const i=[[e,"confirm",o.confirmButtonColor],[t,"deny",o.denyButtonColor],[n,"cancel",o.cancelButtonColor]];i.forEach(([e,t,n])=>{n&&e.style.setProperty(`--swal2-${t}-button-background-color`,n),function(e){const t=window.getComputedStyle(e);if(t.getPropertyValue("--swal2-action-button-focus-box-shadow"))return;const n=t.backgroundColor.replace(/rgba?\((\d+), (\d+), (\d+).*/,"rgba($1, $2, $3, 0.5)");e.style.setProperty("--swal2-action-button-focus-box-shadow",t.getPropertyValue("--swal2-outline").replace(/ rgba\(.*/,` ${n}`))}(e)})}(o,i,s,n),n.reverseButtons&&(n.toast?(e.insertBefore(s,o),e.insertBefore(i,o)):(e.insertBefore(s,t),e.insertBefore(i,t),e.insertBefore(o,t)))}(n,o,t),q(o,t.loaderHtml||""),_(o,t,"loader"))};function de(e,t,n){const o=c(t);Q(e,n[`show${o}Button`],"inline-block"),q(e,n[`${t}ButtonText`]||""),e.setAttribute("aria-label",n[`${t}ButtonAriaLabel`]||""),e.className=r[t],_(e,n,`${t}Button`)}const pe=(e,t)=>{const n=y();n&&(!function(e,t){"string"==typeof t?e.style.background=t:t||z([document.documentElement,document.body],r["no-backdrop"])}(n,t.backdrop),function(e,t){if(!t)return;t in r?z(e,r[t]):(u('The "position" parameter is not valid, defaulting to "center"'),z(e,r.center))}(n,t.position),function(e,t){if(!t)return;z(e,r[`grow-${t}`])}(n,t.grow),_(n,t,"container"))};var me={innerParams:new WeakMap,domCache:new WeakMap,focusedElement:new WeakMap};const he=["input","file","range","select","radio","checkbox","textarea"],ge=e=>{if(!e.input)return;if(!Ae[e.input])return void d(`Unexpected type of input! Expected ${Object.keys(Ae).join(" | ")}, got "${e.input}"`);const t=we(e.input);if(!t)return;const n=Ae[e.input](t,e);X(t),e.inputAutoFocus&&setTimeout(()=>{R(n)})},fe=(e,t)=>{const n=C();if(!n)return;const o=F(n,e);if(o){(e=>{for(const{name:t}of Array.from(e.attributes))["id","type","value","style"].includes(t)||e.removeAttribute(t)})(o);for(const e in t)o.setAttribute(e,t[e])}},be=e=>{if(!e.input)return;const t=we(e.input);t&&_(t,e,"input")},ye=(e,t)=>{!e.placeholder&&t.inputPlaceholder&&(e.placeholder=t.inputPlaceholder)},ve=(e,t,n)=>{if(n.inputLabel){const o=document.createElement("label"),i=r["input-label"];o.setAttribute("for",e.id),o.className=i,"object"==typeof n.customClass&&z(o,n.customClass.inputLabel),o.innerText=n.inputLabel,t.insertAdjacentElement("beforebegin",o)}},we=e=>{const t=C();if(t)return K(t,r[e]||r.input)},Ce=(e,t)=>{["string","number"].includes(typeof t)?e.value=`${t}`:b(t)||u(`Unexpected type of inputValue! Expected "string", "number" or "Promise", got "${typeof t}"`)},Ae={};Ae.text=Ae.email=Ae.password=Ae.number=Ae.tel=Ae.url=Ae.search=Ae.date=Ae["datetime-local"]=Ae.time=Ae.week=Ae.month=(e,t)=>{const n=e;return Ce(n,t.inputValue),ve(n,n,t),ye(n,t),n.type=t.input,n},Ae.file=(e,t)=>{const n=e;return ve(n,n,t),ye(n,t),n},Ae.range=(e,t)=>{const n=e,o=n.querySelector("input"),i=n.querySelector("output");return o&&(Ce(o,t.inputValue),o.type=t.input,ve(o,e,t)),i&&Ce(i,t.inputValue),e},Ae.select=(e,t)=>{const n=e;if(n.textContent="",t.inputPlaceholder){const e=document.createElement("option");q(e,t.inputPlaceholder),e.value="",e.disabled=!0,e.selected=!0,n.appendChild(e)}return ve(n,n,t),n},Ae.radio=e=>(e.textContent="",e),Ae.checkbox=(e,t)=>{const n=C();if(!n)throw new Error("Popup not found");const o=F(n,"checkbox");if(!o)throw new Error("Checkbox input not found");o.value="1",o.checked=Boolean(t.inputValue);const i=e.querySelector("span");if(i){const e=t.inputPlaceholder||t.inputLabel;e&&q(i,e)}return o},Ae.textarea=(e,t)=>{const n=e;Ce(n,t.inputValue),ye(n,t),ve(n,n,t);return setTimeout(()=>{if("MutationObserver"in window){const e=C();if(!e)return;const o=parseInt(window.getComputedStyle(e).width);new MutationObserver(()=>{if(!document.body.contains(n))return;const e=n.offsetWidth+(i=n,parseInt(window.getComputedStyle(i).marginLeft)+parseInt(window.getComputedStyle(i).marginRight));var i;const s=C();s&&(e>o?s.style.width=`${e}px`:Y(s,"width",t.width))}).observe(n,{attributes:!0,attributeFilter:["style"]})}}),n};const Ee=(e,t)=>{const n=k();n&&(J(n),_(n,t,"htmlContainer"),t.html?(ae(t.html,n),X(n,"block")):t.text?(n.textContent=t.text,X(n,"block")):Z(n),((e,t)=>{const n=C();if(!n)return;const o=me.innerParams.get(e),i=!o||t.input!==o.input;he.forEach(e=>{const o=K(n,r[e]);o&&(fe(e,t.inputAttributes),o.className=r[e],i&&Z(o))}),t.input&&(i&&ge(t),be(t))})(e,t))},ke=(e,t)=>{for(const[n,o]of Object.entries(a))t.icon!==n&&W(e,o);z(e,t.icon&&a[t.icon]),Le(e,t),Be(),_(e,t,"icon")},Be=()=>{const e=C();if(!e)return;const t=window.getComputedStyle(e).getPropertyValue("background-color");e.querySelectorAll("[class^=swal2-success-circular-line], .swal2-success-fix").forEach(e=>{e.style.backgroundColor=t})},$e=(e,t)=>{if(!t.icon&&!t.iconHtml)return;let n=e.innerHTML,o="";if(t.iconHtml)o=Pe(t.iconHtml);else if("success"===t.icon)o=(e=>`\n  ${e.animation?'<div class="swal2-success-circular-line-left"></div>':""}\n  <span class="swal2-success-line-tip"></span> <span class="swal2-success-line-long"></span>\n  <div class="swal2-success-ring"></div>\n  ${e.animation?'<div class="swal2-success-fix"></div>':""}\n  ${e.animation?'<div class="swal2-success-circular-line-right"></div>':""}\n`)(t),n=n.replace(/ style=".*?"/g,"");else if("error"===t.icon)o='\n  <span class="swal2-x-mark">\n    <span class="swal2-x-mark-line-left"></span>\n    <span class="swal2-x-mark-line-right"></span>\n  </span>\n';else if(t.icon){o=Pe({question:"?",warning:"!",info:"i"}[t.icon])}n.trim()!==o.trim()&&q(e,o)},Le=(e,t)=>{if(t.iconColor){e.style.color=t.iconColor,e.style.borderColor=t.iconColor;for(const n of[".swal2-success-line-tip",".swal2-success-line-long",".swal2-x-mark-line-left",".swal2-x-mark-line-right"])G(e,n,"background-color",t.iconColor);G(e,".swal2-success-ring","border-color",t.iconColor)}},Pe=e=>`<div class="${r["icon-content"]}">${e}</div>`;let xe=!1,Te=0,Se=0,Oe=0,Me=0;const He=e=>{const t=C();if(!t)return;const n=A();if(e.target===t||n&&n.contains(e.target)){xe=!0;const n=De(e);Te=n.clientX,Se=n.clientY,Oe=parseInt(t.style.insetInlineStart)||0,Me=parseInt(t.style.insetBlockStart)||0,z(t,"swal2-dragging")}},je=e=>{const t=C();if(t&&xe){let{clientX:n,clientY:i}=De(e);const s=n-Te;t.style.insetInlineStart=`${Oe+(o.isRTL?-s:s)}px`,t.style.insetBlockStart=`${Me+(i-Se)}px`}},Ie=()=>{const e=C();xe=!1,W(e,"swal2-dragging")},De=e=>{const t=e.type.startsWith("touch")?e.touches[0]:e;return{clientX:t.clientX,clientY:t.clientY}},Ve=(e,t)=>{const n=y(),o=C();if(n&&o){if(t.toast){Y(n,"width",t.width),o.style.width="100%";const e=S();e&&o.insertBefore(e,A())}else Y(o,"width",t.width);Y(o,"padding",t.padding),t.color&&(o.style.color=t.color),t.background&&(o.style.background=t.background),Z(L()),qe(o,t),t.draggable&&!t.toast?(z(o,r.draggable),(e=>{e.addEventListener("mousedown",He),document.body.addEventListener("mousemove",je),e.addEventListener("mouseup",Ie),e.addEventListener("touchstart",He),document.body.addEventListener("touchmove",je),e.addEventListener("touchend",Ie)})(o)):(W(o,r.draggable),(e=>{e.removeEventListener("mousedown",He),document.body.removeEventListener("mousemove",je),e.removeEventListener("mouseup",Ie),e.removeEventListener("touchstart",He),document.body.removeEventListener("touchmove",je),e.removeEventListener("touchend",Ie)})(o))}},qe=(e,t)=>{const n=t.showClass||{};e.className=`${r.popup} ${ee(e)?n.popup:""}`,t.toast?(z([document.documentElement,document.body],r["toast-shown"]),z(e,r.toast)):z(e,r.modal),_(e,t,"popup"),"string"==typeof t.customClass&&z(e,t.customClass),t.icon&&z(e,r[`icon-${t.icon}`])},Ne=e=>{const t=document.createElement("li");return z(t,r["progress-step"]),q(t,e),t},_e=e=>{const t=document.createElement("li");return z(t,r["progress-step-line"]),e.progressStepsDistance&&Y(t,"width",e.progressStepsDistance),t},Fe=(e,t)=>{var n;Ve(0,t),pe(0,t),((e,t)=>{const n=$();if(!n)return;const{progressSteps:o,currentProgressStep:i}=t;o&&0!==o.length&&void 0!==i?(X(n),n.textContent="",i>=o.length&&u("Invalid currentProgressStep parameter, it should be less than progressSteps.length (currentProgressStep like JS arrays starts from 0)"),o.forEach((e,s)=>{const a=Ne(e);if(n.appendChild(a),s===i&&z(a,r["active-progress-step"]),s!==o.length-1){const e=_e(t);n.appendChild(e)}})):Z(n)})(0,t),((e,t)=>{const n=me.innerParams.get(e),o=A();if(!o)return;if(n&&t.icon===n.icon)return $e(o,t),void ke(o,t);if(!t.icon&&!t.iconHtml)return void Z(o);if(t.icon&&-1===Object.keys(a).indexOf(t.icon))return d(`Unknown icon! Expected "success", "error", "warning", "info" or "question", got "${t.icon}"`),void Z(o);X(o),$e(o,t),ke(o,t),z(o,t.showClass&&t.showClass.icon),window.matchMedia("(prefers-color-scheme: dark)").addEventListener("change",Be)})(e,t),((e,t)=>{const n=B();n&&(t.imageUrl?(X(n,""),n.setAttribute("src",t.imageUrl),n.setAttribute("alt",t.imageAlt||""),Y(n,"width",t.imageWidth),Y(n,"height",t.imageHeight),n.className=r.image,_(n,t,"image")):Z(n))})(0,t),((e,t)=>{const n=E();n&&(J(n),Q(n,Boolean(t.title||t.titleText),"block"),t.title&&ae(t.title,n),t.titleText&&(n.innerText=t.titleText),_(n,t,"title"))})(0,t),((e,t)=>{const n=j();n&&(q(n,t.closeButtonHtml||""),_(n,t,"closeButton"),Q(n,t.showCloseButton),n.setAttribute("aria-label",t.closeButtonAriaLabel||""))})(0,t),Ee(e,t),ue(0,t),((e,t)=>{const n=M();n&&(J(n),Q(n,Boolean(t.footer),"block"),t.footer&&ae(t.footer,n),_(n,t,"footer"))})(0,t);const i=C();"function"==typeof t.didRender&&i&&t.didRender(i),null===(n=o.eventEmitter)||void 0===n||n.emit("didRender",i)},Re=()=>{var e;return null===(e=P())||void 0===e?void 0:e.click()},Ue=Object.freeze({cancel:"cancel",backdrop:"backdrop",close:"close",esc:"esc",timer:"timer"}),ze=e=>{if(e.keydownTarget&&e.keydownHandlerAdded&&e.keydownHandler){const t=e.keydownHandler;e.keydownTarget.removeEventListener("keydown",t,{capture:e.keydownListenerCapture}),e.keydownHandlerAdded=!1}},We=(e,t)=>{var n;const o=I();return o.length?(-2===(e+=t)&&(e=o.length-1),e===o.length?e=0:-1===e&&(e=o.length-1),o[e].focus(),!(navigator.userAgent.includes("Firefox")&&o[e]instanceof HTMLIFrameElement)):(null===(n=C())||void 0===n||n.focus(),!0)},Ke=["ArrowRight","ArrowDown"],Ye=["ArrowLeft","ArrowUp"],Xe=(e,t,n)=>{e&&(t.isComposing||229===t.keyCode||(e.stopKeydownPropagation&&t.stopPropagation(),"Enter"===t.key?Ze(t,e):"Tab"===t.key?Je(t):[...Ke,...Ye].includes(t.key)?Ge(t.key):"Escape"===t.key&&Qe(t,e,n)))},Ze=(e,t)=>{if(!h(t.allowEnterKey))return;const n=C();if(!n||!t.input)return;const o=F(n,t.input);if(e.target&&o&&e.target instanceof HTMLElement&&e.target.outerHTML===o.outerHTML){if(["textarea","file"].includes(t.input))return;Re(),e.preventDefault()}},Je=e=>{const t=e.target,n=I().findIndex(e=>e===t);let o=!0;o=e.shiftKey?We(n,-1):We(n,1),e.stopPropagation(),o&&e.preventDefault()},Ge=e=>{const t=O(),n=P(),o=T(),i=x();if(!(t&&n&&o&&i))return;const s=[n,o,i];if(document.activeElement instanceof HTMLElement&&!s.includes(document.activeElement))return;const r=Ke.includes(e)?"nextElementSibling":"previousElementSibling";let a=document.activeElement;if(a){for(let e=0;e<t.children.length;e++){if(a=a[r],!a)return;if(a instanceof HTMLButtonElement&&ee(a))break}a instanceof HTMLButtonElement&&a.focus()}},Qe=(e,t,n)=>{e.preventDefault(),h(t.allowEscapeKey)&&n(Ue.esc)};var et={swalPromiseResolve:new WeakMap,swalPromiseReject:new WeakMap};const tt=()=>{Array.from(document.body.children).forEach(e=>{e.hasAttribute("data-previous-aria-hidden")?(e.setAttribute("aria-hidden",e.getAttribute("data-previous-aria-hidden")||""),e.removeAttribute("data-previous-aria-hidden")):e.removeAttribute("aria-hidden")})},nt="undefined"!=typeof window&&Boolean(window.GestureEvent),ot=nt&&/iPad|iPhone|iPod/.test(navigator.userAgent)&&!window.MSStream,it=()=>{const e=y();if(!e)return;let t;e.ontouchstart=e=>{t=st(e)},e.ontouchmove=e=>{t&&(e.preventDefault(),e.stopPropagation())}},st=e=>{const t=e.target,n=y(),o=k();return!(!n||!o)&&(!rt(e)&&!at(e)&&(t===n||!(te(n)||!(t instanceof HTMLElement)||((e,t)=>{let n=e;for(;n&&n!==t;){if(te(n))return!0;n=n.parentElement}return!1})(t,o)||"INPUT"===t.tagName||"TEXTAREA"===t.tagName||te(o)&&o.contains(t))))},rt=e=>Boolean(e.touches&&e.touches.length&&"stylus"===e.touches[0].touchType),at=e=>e.touches&&e.touches.length>1;let lt=null;const ct=e=>{null===lt&&(document.body.scrollHeight>window.innerHeight||"scroll"===e)&&(lt=parseInt(window.getComputedStyle(document.body).getPropertyValue("padding-right")),document.body.style.paddingRight=`${lt+(()=>{const e=document.createElement("div");e.className=r["scrollbar-measure"],document.body.appendChild(e);const t=e.getBoundingClientRect().width-e.clientWidth;return document.body.removeChild(e),t})()}px`)};function ut(e,t,n,s){V()?yt(e,s):(i(n).then(()=>yt(e,s)),ze(o)),nt?(t.setAttribute("style","display:none !important"),t.removeAttribute("class"),t.innerHTML=""):t.remove(),D()&&(null!==lt&&(document.body.style.paddingRight=`${lt}px`,lt=null),(()=>{if(N(document.body,r.iosfix)){const e=parseInt(document.body.style.top,10);W(document.body,r.iosfix),document.body.style.top="",document.body.scrollTop=-1*e}})(),tt()),W([document.documentElement,document.body],[r.shown,r["height-auto"],r["no-backdrop"],r["toast-shown"]])}function dt(e){e=gt(e);const t=et.swalPromiseResolve.get(this),n=pt(this);this.isAwaitingPromise?e.isDismissed||(ht(this),t(e)):n&&t(e)}const pt=e=>{const t=C();if(!t)return!1;const n=me.innerParams.get(e);if(!n||N(t,n.hideClass.popup))return!1;W(t,n.showClass.popup),z(t,n.hideClass.popup);const o=y();return W(o,n.showClass.backdrop),z(o,n.hideClass.backdrop),ft(e,t,n),!0};function mt(e){const t=et.swalPromiseReject.get(this);ht(this),t&&t(e)}const ht=e=>{e.isAwaitingPromise&&(delete e.isAwaitingPromise,me.innerParams.get(e)||e._destroy())},gt=e=>void 0===e?{isConfirmed:!1,isDenied:!1,isDismissed:!0}:Object.assign({isConfirmed:!1,isDenied:!1,isDismissed:!1},e),ft=(e,t,n)=>{var i;const s=y(),r=ne(t);"function"==typeof n.willClose&&n.willClose(t),null===(i=o.eventEmitter)||void 0===i||i.emit("willClose",t),r&&s?bt(e,t,s,Boolean(n.returnFocus),n.didClose):s&&ut(e,s,Boolean(n.returnFocus),n.didClose)},bt=(e,t,n,i,s)=>{o.swalCloseEventFinishedCallback=ut.bind(null,e,n,i,s);const r=function(e){var n;e.target===t&&(null===(n=o.swalCloseEventFinishedCallback)||void 0===n||n.call(o),delete o.swalCloseEventFinishedCallback,t.removeEventListener("animationend",r),t.removeEventListener("transitionend",r))};t.addEventListener("animationend",r),t.addEventListener("transitionend",r)},yt=(e,t)=>{setTimeout(()=>{var n;"function"==typeof t&&t.bind(e.params)(),null===(n=o.eventEmitter)||void 0===n||n.emit("didClose"),e._destroy&&e._destroy()})},vt=e=>{let t=C();if(t||new Gn,t=C(),!t)return;const n=S();V()?Z(A()):wt(t,e),X(n),t.setAttribute("data-loading","true"),t.setAttribute("aria-busy","true"),t.focus()},wt=(e,t)=>{const n=O(),o=S();n&&o&&(!t&&ee(P())&&(t=P()),X(n),t&&(Z(t),o.setAttribute("data-button-to-replace",t.className),n.insertBefore(o,t)),z([e,n],r.loading))},Ct=e=>e.checked?1:0,At=e=>e.checked?e.value:null,Et=e=>e.files&&e.files.length?null!==e.getAttribute("multiple")?e.files:e.files[0]:null,kt=(e,t)=>{const n=C();if(!n)return;const o=e=>{"select"===t.input?function(e,t,n){const o=K(e,r.select);if(!o)return;const i=(e,t,o)=>{const i=document.createElement("option");i.value=o,q(i,t),i.selected=Lt(o,n.inputValue),e.appendChild(i)};t.forEach(e=>{const t=e[0],n=e[1];if(Array.isArray(n)){const e=document.createElement("optgroup");e.label=t,e.disabled=!1,o.appendChild(e),n.forEach(t=>i(e,t[1],t[0]))}else i(o,n,t)}),o.focus()}(n,$t(e),t):"radio"===t.input&&function(e,t,n){const o=K(e,r.radio);if(!o)return;t.forEach(e=>{const t=e[0],i=e[1],s=document.createElement("input"),a=document.createElement("label");s.type="radio",s.name=r.radio,s.value=t,Lt(t,n.inputValue)&&(s.checked=!0);const l=document.createElement("span");q(l,i),l.className=r.label,a.appendChild(s),a.appendChild(l),o.appendChild(a)});const i=o.querySelectorAll("input");i.length&&i[0].focus()}(n,$t(e),t)};g(t.inputOptions)||b(t.inputOptions)?(vt(P()),f(t.inputOptions).then(t=>{e.hideLoading(),o(t)})):"object"==typeof t.inputOptions?o(t.inputOptions):d("Unexpected type of inputOptions! Expected object, Map or Promise, got "+typeof t.inputOptions)},Bt=(e,t)=>{const n=e.getInput();n&&(Z(n),f(t.inputValue).then(o=>{n.value="number"===t.input?`${parseFloat(o)||0}`:`${o}`,X(n),n.focus(),e.hideLoading()}).catch(t=>{d(`Error in inputValue promise: ${t}`),n.value="",X(n),n.focus(),e.hideLoading()}))};const $t=e=>(e instanceof Map?Array.from(e):Object.entries(e)).map(([e,t])=>[e,"object"==typeof t?$t(t):t]),Lt=(e,t)=>Boolean(t)&&null!=t&&t.toString()===e.toString(),Pt=(e,t)=>{const n=me.innerParams.get(e);if(!n.input)return void d(`The "input" parameter is needed to be set when using returnInputValueOn${c(t)}`);const o=e.getInput(),i=((e,t)=>{const n=e.getInput();if(!n)return null;switch(t.input){case"checkbox":return Ct(n);case"radio":return At(n);case"file":return Et(n);default:return t.inputAutoTrim?n.value.trim():n.value}})(e,n);n.inputValidator?xt(e,i,t):o&&!o.checkValidity()?(e.enableButtons(),e.showValidationMessage(n.validationMessage||o.validationMessage)):"deny"===t?Tt(e,i):Mt(e,i)},xt=(e,t,n)=>{const o=me.innerParams.get(e);e.disableInput();Promise.resolve().then(()=>f(o.inputValidator(t,o.validationMessage))).then(o=>{e.enableButtons(),e.enableInput(),o?e.showValidationMessage(o):"deny"===n?Tt(e,t):Mt(e,t)})},Tt=(e,t)=>{const n=me.innerParams.get(e);if(n.showLoaderOnDeny&&vt(T()),n.preDeny){e.isAwaitingPromise=!0;Promise.resolve().then(()=>f(n.preDeny(t,n.validationMessage))).then(n=>{!1===n?(e.hideLoading(),ht(e)):e.close({isDenied:!0,value:void 0===n?t:n})}).catch(t=>Ot(e,t))}else e.close({isDenied:!0,value:t})},St=(e,t)=>{e.close({isConfirmed:!0,value:t})},Ot=(e,t)=>{e.rejectPromise(t)},Mt=(e,t)=>{const n=me.innerParams.get(e);if(n.showLoaderOnConfirm&&vt(),n.preConfirm){e.resetValidationMessage(),e.isAwaitingPromise=!0;Promise.resolve().then(()=>f(n.preConfirm(t,n.validationMessage))).then(n=>{ee(L())||!1===n?(e.hideLoading(),ht(e)):St(e,void 0===n?t:n)}).catch(t=>Ot(e,t))}else St(e,t)};function Ht(){const e=me.innerParams.get(this);if(!e)return;const t=me.domCache.get(this);Z(t.loader),V()?e.icon&&X(A()):jt(t),W([t.popup,t.actions],r.loading),t.popup.removeAttribute("aria-busy"),t.popup.removeAttribute("data-loading"),this.enableButtons()}const jt=e=>{const t=e.loader.getAttribute("data-button-to-replace"),n=t?e.popup.getElementsByClassName(t):[];n.length?X(n[0],"inline-block"):ee(P())||ee(T())||ee(x())||Z(e.actions)};function It(){const e=me.innerParams.get(this),t=me.domCache.get(this);return t?F(t.popup,e.input):null}function Dt(e,t,n){const o=me.domCache.get(e);t.forEach(e=>{o[e].disabled=n})}function Vt(e,t){const n=C();if(n&&e)if("radio"===e.type){n.querySelectorAll(`[name="${r.radio}"]`).forEach(e=>{e.disabled=t})}else e.disabled=t}function qt(){Dt(this,["confirmButton","denyButton","cancelButton"],!1);const e=me.focusedElement.get(this);e instanceof HTMLElement&&document.activeElement===document.body&&e.focus(),me.focusedElement.delete(this)}function Nt(){me.focusedElement.set(this,document.activeElement),Dt(this,["confirmButton","denyButton","cancelButton"],!0)}function _t(){Vt(this.getInput(),!1)}function Ft(){Vt(this.getInput(),!0)}function Rt(e){const t=me.domCache.get(this),n=me.innerParams.get(this);q(t.validationMessage,e),t.validationMessage.className=r["validation-message"],n.customClass&&n.customClass.validationMessage&&z(t.validationMessage,n.customClass.validationMessage),X(t.validationMessage);const o=this.getInput();o&&(o.setAttribute("aria-invalid","true"),o.setAttribute("aria-describedby",r["validation-message"]),R(o),z(o,r.inputerror))}function Ut(){const e=me.domCache.get(this);e.validationMessage&&Z(e.validationMessage);const t=this.getInput();t&&(t.removeAttribute("aria-invalid"),t.removeAttribute("aria-describedby"),W(t,r.inputerror))}const zt={title:"",titleText:"",text:"",html:"",footer:"",icon:void 0,iconColor:void 0,iconHtml:void 0,template:void 0,toast:!1,draggable:!1,animation:!0,theme:"light",showClass:{popup:"swal2-show",backdrop:"swal2-backdrop-show",icon:"swal2-icon-show"},hideClass:{popup:"swal2-hide",backdrop:"swal2-backdrop-hide",icon:"swal2-icon-hide"},customClass:{},target:"body",color:void 0,backdrop:!0,heightAuto:!0,allowOutsideClick:!0,allowEscapeKey:!0,allowEnterKey:!0,stopKeydownPropagation:!0,keydownListenerCapture:!1,showConfirmButton:!0,showDenyButton:!1,showCancelButton:!1,preConfirm:void 0,preDeny:void 0,confirmButtonText:"OK",confirmButtonAriaLabel:"",confirmButtonColor:void 0,denyButtonText:"No",denyButtonAriaLabel:"",denyButtonColor:void 0,cancelButtonText:"Cancel",cancelButtonAriaLabel:"",cancelButtonColor:void 0,buttonsStyling:!0,reverseButtons:!1,focusConfirm:!0,focusDeny:!1,focusCancel:!1,returnFocus:!0,showCloseButton:!1,closeButtonHtml:"&times;",closeButtonAriaLabel:"Close this dialog",loaderHtml:"",showLoaderOnConfirm:!1,showLoaderOnDeny:!1,imageUrl:void 0,imageWidth:void 0,imageHeight:void 0,imageAlt:"",timer:void 0,timerProgressBar:!1,width:void 0,padding:void 0,background:void 0,input:void 0,inputPlaceholder:"",inputLabel:"",inputValue:"",inputOptions:{},inputAutoFocus:!0,inputAutoTrim:!0,inputAttributes:{},inputValidator:void 0,returnInputValueOnDeny:!1,validationMessage:void 0,grow:!1,position:"center",progressSteps:[],currentProgressStep:void 0,progressStepsDistance:void 0,willOpen:void 0,didOpen:void 0,didRender:void 0,willClose:void 0,didClose:void 0,didDestroy:void 0,scrollbarPadding:!0,topLayer:!1},Wt=["allowEscapeKey","allowOutsideClick","background","buttonsStyling","cancelButtonAriaLabel","cancelButtonColor","cancelButtonText","closeButtonAriaLabel","closeButtonHtml","color","confirmButtonAriaLabel","confirmButtonColor","confirmButtonText","currentProgressStep","customClass","denyButtonAriaLabel","denyButtonColor","denyButtonText","didClose","didDestroy","draggable","footer","hideClass","html","icon","iconColor","iconHtml","imageAlt","imageHeight","imageUrl","imageWidth","preConfirm","preDeny","progressSteps","returnFocus","reverseButtons","showCancelButton","showCloseButton","showConfirmButton","showDenyButton","text","title","titleText","theme","willClose"],Kt={allowEnterKey:void 0},Yt=["allowOutsideClick","allowEnterKey","backdrop","draggable","focusConfirm","focusDeny","focusCancel","returnFocus","heightAuto","keydownListenerCapture"],Xt=e=>Object.prototype.hasOwnProperty.call(zt,e),Zt=e=>-1!==Wt.indexOf(e),Jt=e=>Kt[e],Gt=e=>{Xt(e)||u(`Unknown parameter "${e}"`)},Qt=e=>{Yt.includes(e)&&u(`The parameter "${e}" is incompatible with toasts`)},en=e=>{const t=Jt(e);t&&m(e,t)},tn=e=>{!1===e.backdrop&&e.allowOutsideClick&&u('"allowOutsideClick" parameter requires `backdrop` parameter to be set to `true`'),e.theme&&!["light","dark","auto","minimal","borderless","bootstrap-4","bootstrap-4-light","bootstrap-4-dark","bootstrap-5","bootstrap-5-light","bootstrap-5-dark","material-ui","material-ui-light","material-ui-dark","embed-iframe","bulma","bulma-light","bulma-dark"].includes(e.theme)&&u(`Invalid theme "${e.theme}"`);for(const t in e)Gt(t),e.toast&&Qt(t),en(t)};function nn(e){const t=y(),n=C(),o=me.innerParams.get(this);if(!n||N(n,o.hideClass.popup))return void u("You're trying to update the closed or closing popup, that won't work. Use the update() method in preConfirm parameter or show a new popup.");const i=on(e),s=Object.assign({},o,i);tn(s),t&&(t.dataset.swal2Theme=s.theme),Fe(this,s),me.innerParams.set(this,s),Object.defineProperties(this,{params:{value:Object.assign({},this.params,e),writable:!1,enumerable:!0}})}const on=e=>{const t={};return Object.keys(e).forEach(n=>{if(Zt(n)){const o=e;t[n]=o[n]}else u(`Invalid parameter to update: ${n}`)}),t};function sn(){var e;const t=me.domCache.get(this),n=me.innerParams.get(this);n?(t.popup&&o.swalCloseEventFinishedCallback&&(o.swalCloseEventFinishedCallback(),delete o.swalCloseEventFinishedCallback),"function"==typeof n.didDestroy&&n.didDestroy(),null===(e=o.eventEmitter)||void 0===e||e.emit("didDestroy"),rn(this)):an(this)}const rn=e=>{an(e),delete e.params,delete o.keydownHandler,delete o.keydownTarget,delete o.currentInstance},an=e=>{e.isAwaitingPromise?(ln(me,e),e.isAwaitingPromise=!0):(ln(et,e),ln(me,e),delete e.isAwaitingPromise,delete e.disableButtons,delete e.enableButtons,delete e.getInput,delete e.disableInput,delete e.enableInput,delete e.hideLoading,delete e.disableLoading,delete e.showValidationMessage,delete e.resetValidationMessage,delete e.close,delete e.closePopup,delete e.closeModal,delete e.closeToast,delete e.rejectPromise,delete e.update,delete e._destroy)},ln=(e,t)=>{for(const n in e)e[n].delete(t)};var cn=Object.freeze({__proto__:null,_destroy:sn,close:dt,closeModal:dt,closePopup:dt,closeToast:dt,disableButtons:Nt,disableInput:Ft,disableLoading:Ht,enableButtons:qt,enableInput:_t,getInput:It,handleAwaitingPromise:ht,hideLoading:Ht,rejectPromise:mt,resetValidationMessage:Ut,showValidationMessage:Rt,update:nn});const un=(e,t,n)=>{t.popup.onclick=()=>{e&&(dn(e)||e.timer||e.input)||n(Ue.close)}},dn=e=>Boolean(e.showConfirmButton||e.showDenyButton||e.showCancelButton||e.showCloseButton);let pn=!1;const mn=e=>{e.popup.onmousedown=()=>{e.container.onmouseup=function(t){e.container.onmouseup=()=>{},t.target===e.container&&(pn=!0)}}},hn=e=>{e.container.onmousedown=t=>{t.target===e.container&&t.preventDefault(),e.popup.onmouseup=function(t){e.popup.onmouseup=()=>{},(t.target===e.popup||t.target instanceof HTMLElement&&e.popup.contains(t.target))&&(pn=!0)}}},gn=(e,t,n)=>{t.container.onclick=o=>{pn?pn=!1:o.target===t.container&&h(e.allowOutsideClick)&&n(Ue.backdrop)}},fn=e=>e instanceof Element||(e=>"object"==typeof e&&null!==e&&"jquery"in e)(e);const bn=()=>{if(o.timeout)return(()=>{const e=H();if(!e)return;const t=parseInt(window.getComputedStyle(e).width);e.style.removeProperty("transition"),e.style.width="100%";const n=t/parseInt(window.getComputedStyle(e).width)*100;e.style.width=`${n}%`})(),o.timeout.stop()},yn=()=>{if(o.timeout){const e=o.timeout.start();return oe(e),e}};let vn=!1;const wn={};const Cn=e=>{for(let t=e.target;t&&t!==document;t=t.parentNode)for(const e in wn){const n=t.getAttribute&&t.getAttribute(e);if(n)return void wn[e].fire({template:n})}};o.eventEmitter=new class{constructor(){this.events={}}_getHandlersByEventName(e){return void 0===this.events[e]&&(this.events[e]=[]),this.events[e]}on(e,t){const n=this._getHandlersByEventName(e);n.includes(t)||n.push(t)}once(e,t){const n=(...o)=>{this.removeListener(e,n),t.apply(this,o)};this.on(e,n)}emit(e,...t){this._getHandlersByEventName(e).forEach(e=>{try{e.apply(this,t)}catch(e){console.error(e)}})}removeListener(e,t){const n=this._getHandlersByEventName(e),o=n.indexOf(t);o>-1&&n.splice(o,1)}removeAllListeners(e){void 0!==this.events[e]&&(this.events[e].length=0)}reset(){this.events={}}};var An=Object.freeze({__proto__:null,argsToParams:e=>{const t={};return"object"!=typeof e[0]||fn(e[0])?["title","html","icon"].forEach((n,o)=>{const i=e[o];"string"==typeof i||fn(i)?t[n]=i:void 0!==i&&d(`Unexpected type of ${n}! Expected "string" or "Element", got ${typeof i}`)}):Object.assign(t,e[0]),t},bindClickHandler:function(e="data-swal-template"){wn[e]=this,vn||(document.body.addEventListener("click",Cn),vn=!0)},clickCancel:()=>{var e;return null===(e=x())||void 0===e?void 0:e.click()},clickConfirm:Re,clickDeny:()=>{var e;return null===(e=T())||void 0===e?void 0:e.click()},enableLoading:vt,fire:function(...e){return new this(...e)},getActions:O,getCancelButton:x,getCloseButton:j,getConfirmButton:P,getContainer:y,getDenyButton:T,getFocusableElements:I,getFooter:M,getHtmlContainer:k,getIcon:A,getIconContent:()=>w(r["icon-content"]),getImage:B,getInputLabel:()=>w(r["input-label"]),getLoader:S,getPopup:C,getProgressSteps:$,getTimerLeft:()=>o.timeout&&o.timeout.getTimerLeft(),getTimerProgressBar:H,getTitle:E,getValidationMessage:L,increaseTimer:e=>{if(o.timeout){const t=o.timeout.increase(e);return oe(t,!0),t}},isDeprecatedParameter:Jt,isLoading:()=>{const e=C();return!!e&&e.hasAttribute("data-loading")},isTimerRunning:()=>Boolean(o.timeout&&o.timeout.isRunning()),isUpdatableParameter:Zt,isValidParameter:Xt,isVisible:()=>ee(C()),mixin:function(e){return class extends(this){_main(t,n){return super._main(t,Object.assign({},e,n))}}},off:(e,t)=>{o.eventEmitter&&(e?t?o.eventEmitter.removeListener(e,t):o.eventEmitter.removeAllListeners(e):o.eventEmitter.reset())},on:(e,t)=>{o.eventEmitter&&o.eventEmitter.on(e,t)},once:(e,t)=>{o.eventEmitter&&o.eventEmitter.once(e,t)},resumeTimer:yn,showLoading:vt,stopTimer:bn,toggleTimer:()=>{const e=o.timeout;return e&&(e.running?bn():yn())}});class En{constructor(e,t){this.callback=e,this.remaining=t,this.running=!1,this.start()}start(){return this.running||(this.running=!0,this.started=new Date,this.id=setTimeout(this.callback,this.remaining)),this.remaining}stop(){return this.started&&this.running&&(this.running=!1,clearTimeout(this.id),this.remaining-=(new Date).getTime()-this.started.getTime()),this.remaining}increase(e){const t=this.running;return t&&this.stop(),this.remaining+=e,t&&this.start(),this.remaining}getTimerLeft(){return this.running&&(this.stop(),this.start()),this.remaining}isRunning(){return this.running}}const kn=["swal-title","swal-html","swal-footer"],Bn=e=>{const t={};return Array.from(e.querySelectorAll("swal-param")).forEach(e=>{Mn(e,["name","value"]);const n=e.getAttribute("name"),o=e.getAttribute("value");n&&o&&(t[n]=n in zt&&"boolean"==typeof zt[n]?"false"!==o:n in zt&&"object"==typeof zt[n]?JSON.parse(o):o)}),t},$n=e=>{const t={};return Array.from(e.querySelectorAll("swal-function-param")).forEach(e=>{const n=e.getAttribute("name"),o=e.getAttribute("value");n&&o&&(t[n]=new Function(`return ${o}`)())}),t},Ln=e=>{const t={};return Array.from(e.querySelectorAll("swal-button")).forEach(e=>{Mn(e,["type","color","aria-label"]);const n=e.getAttribute("type");if(!n||!["confirm","cancel","deny"].includes(n))return;t[`${n}ButtonText`]=e.innerHTML,t[`show${c(n)}Button`]=!0;const o=e.getAttribute("color");null!==o&&(t[`${n}ButtonColor`]=o);const i=e.getAttribute("aria-label");null!==i&&(t[`${n}ButtonAriaLabel`]=i)}),t},Pn=e=>{const t={},n=e.querySelector("swal-image");if(n){Mn(n,["src","width","height","alt"]);const e=n.getAttribute("src");null!==e&&(t.imageUrl=e||void 0);const o=n.getAttribute("width");null!==o&&(t.imageWidth=o||void 0);const i=n.getAttribute("height");null!==i&&(t.imageHeight=i||void 0);const s=n.getAttribute("alt");null!==s&&(t.imageAlt=s||void 0)}return t},xn=e=>{const t={},n=e.querySelector("swal-icon");return n&&(Mn(n,["type","color"]),n.hasAttribute("type")&&(t.icon=n.getAttribute("type")),n.hasAttribute("color")&&(t.iconColor=n.getAttribute("color")),t.iconHtml=n.innerHTML),t},Tn=e=>{const t={},n=e.querySelector("swal-input");n&&(Mn(n,["type","label","placeholder","value"]),t.input=n.getAttribute("type")||"text",n.hasAttribute("label")&&(t.inputLabel=n.getAttribute("label")),n.hasAttribute("placeholder")&&(t.inputPlaceholder=n.getAttribute("placeholder")),n.hasAttribute("value")&&(t.inputValue=n.getAttribute("value")));const o=Array.from(e.querySelectorAll("swal-input-option"));return o.length&&(t.inputOptions={},o.forEach(e=>{Mn(e,["value"]);const n=e.getAttribute("value");if(!n)return;const o=e.innerHTML;t.inputOptions[n]=o})),t},Sn=(e,t)=>{const n={};for(const o in t){const i=t[o],s=e.querySelector(i);s&&(Mn(s,[]),n[i.replace(/^swal-/,"")]=s.innerHTML.trim())}return n},On=e=>{const t=kn.concat(["swal-param","swal-function-param","swal-button","swal-image","swal-icon","swal-input","swal-input-option"]);Array.from(e.children).forEach(e=>{const n=e.tagName.toLowerCase();t.includes(n)||u(`Unrecognized element <${n}>`)})},Mn=(e,t)=>{Array.from(e.attributes).forEach(n=>{-1===t.indexOf(n.name)&&u([`Unrecognized attribute "${n.name}" on <${e.tagName.toLowerCase()}>.`,""+(t.length?`Allowed attributes are: ${t.join(", ")}`:"To set the value, use HTML within the element.")])})},Hn=e=>{var t,n;const i=y(),s=C();if(!i||!s)return;"function"==typeof e.willOpen&&e.willOpen(s),null===(t=o.eventEmitter)||void 0===t||t.emit("willOpen",s);const r=window.getComputedStyle(document.body).overflowY;if(Vn(i,s,e),setTimeout(()=>{In(i,s)},10),D()&&(Dn(i,void 0!==e.scrollbarPadding&&e.scrollbarPadding,r),(()=>{const e=y();Array.from(document.body.children).forEach(t=>{t.contains(e)||(t.hasAttribute("aria-hidden")&&t.setAttribute("data-previous-aria-hidden",t.getAttribute("aria-hidden")||""),t.setAttribute("aria-hidden","true"))})})()),ot&&!1===e.backdrop&&s.scrollHeight>i.clientHeight&&(i.style.pointerEvents="auto"),V()||o.previousActiveElement||(o.previousActiveElement=document.activeElement),"function"==typeof e.didOpen){const t=e.didOpen;setTimeout(()=>t(s))}null===(n=o.eventEmitter)||void 0===n||n.emit("didOpen",s)},jn=e=>{const t=C();if(!t||e.target!==t)return;const n=y();n&&(t.removeEventListener("animationend",jn),t.removeEventListener("transitionend",jn),n.style.overflowY="auto",W(n,r["no-transition"]))},In=(e,t)=>{ne(t)?(e.style.overflowY="hidden",t.addEventListener("animationend",jn),t.addEventListener("transitionend",jn)):e.style.overflowY="auto"},Dn=(e,t,n)=>{(()=>{if(nt&&!N(document.body,r.iosfix)){const e=document.body.scrollTop;document.body.style.top=-1*e+"px",z(document.body,r.iosfix),it()}})(),t&&"hidden"!==n&&ct(n),setTimeout(()=>{e.scrollTop=0})},Vn=(e,t,n)=>{var o;null!==(o=n.showClass)&&void 0!==o&&o.backdrop&&z(e,n.showClass.backdrop),n.animation?(t.style.setProperty("opacity","0","important"),X(t,"grid"),setTimeout(()=>{var e;null!==(e=n.showClass)&&void 0!==e&&e.popup&&z(t,n.showClass.popup),t.style.removeProperty("opacity")},10)):X(t,"grid"),z([document.documentElement,document.body],r.shown),n.heightAuto&&n.backdrop&&!n.toast&&z([document.documentElement,document.body],r["height-auto"])};var qn=(e,t)=>/^[a-zA-Z0-9.+_'-]+@[a-zA-Z0-9.-]+\.[a-zA-Z0-9-]+$/.test(e)?Promise.resolve():Promise.resolve(t||"Invalid email address"),Nn=(e,t)=>/^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._+~#=]{1,256}\.[a-z]{2,63}\b([-a-zA-Z0-9@:%_+.~#?&/=]*)$/.test(e)?Promise.resolve():Promise.resolve(t||"Invalid URL");function _n(e){!function(e){e.inputValidator||("email"===e.input&&(e.inputValidator=qn),"url"===e.input&&(e.inputValidator=Nn))}(e),e.showLoaderOnConfirm&&!e.preConfirm&&u("showLoaderOnConfirm is set to true, but preConfirm is not defined.\nshowLoaderOnConfirm should be used together with preConfirm, see usage example:\nhttps://sweetalert2.github.io/#ajax-request"),function(e){(!e.target||"string"==typeof e.target&&!document.querySelector(e.target)||"string"!=typeof e.target&&!e.target.appendChild)&&(u('Target parameter is not valid, defaulting to "body"'),e.target="body")}(e),"string"==typeof e.title&&(e.title=e.title.split("\n").join("<br />")),re(e)}let Fn;var Rn=new WeakMap;class Un{constructor(...t){if(n(this,Rn,Promise.resolve({isConfirmed:!1,isDenied:!1,isDismissed:!0})),"undefined"==typeof window)return;Fn=this;const o=Object.freeze(this.constructor.argsToParams(t));var i,s,r;this.params=o,this.isAwaitingPromise=!1,i=Rn,s=this,r=this._main(Fn.params),i.set(e(i,s),r)}_main(e,t={}){if(tn(Object.assign({},t,e)),o.currentInstance){const e=et.swalPromiseResolve.get(o.currentInstance),{isAwaitingPromise:t}=o.currentInstance;o.currentInstance._destroy(),t||e({isDismissed:!0}),D()&&tt()}o.currentInstance=Fn;const n=Wn(e,t);_n(n),Object.freeze(n),o.timeout&&(o.timeout.stop(),delete o.timeout),clearTimeout(o.restoreFocusTimeout);const i=Kn(Fn);return Fe(Fn,n),me.innerParams.set(Fn,n),zn(Fn,i,n)}then(e){return t(Rn,this).then(e)}finally(e){return t(Rn,this).finally(e)}}const zn=(e,t,n)=>new Promise((i,s)=>{const r=t=>{e.close({isDismissed:!0,dismiss:t,isConfirmed:!1,isDenied:!1})};et.swalPromiseResolve.set(e,i),et.swalPromiseReject.set(e,s),t.confirmButton.onclick=()=>{(e=>{const t=me.innerParams.get(e);e.disableButtons(),t.input?Pt(e,"confirm"):Mt(e,!0)})(e)},t.denyButton.onclick=()=>{(e=>{const t=me.innerParams.get(e);e.disableButtons(),t.returnInputValueOnDeny?Pt(e,"deny"):Tt(e,!1)})(e)},t.cancelButton.onclick=()=>{((e,t)=>{e.disableButtons(),t(Ue.cancel)})(e,r)},t.closeButton.onclick=()=>{r(Ue.close)},((e,t,n)=>{e.toast?un(e,t,n):(mn(t),hn(t),gn(e,t,n))})(n,t,r),((e,t,n)=>{if(ze(e),!t.toast){const o=e=>Xe(t,e,n);e.keydownHandler=o;const i=t.keydownListenerCapture?window:C();if(i){e.keydownTarget=i,e.keydownListenerCapture=t.keydownListenerCapture;const n=o;e.keydownTarget.addEventListener("keydown",n,{capture:e.keydownListenerCapture}),e.keydownHandlerAdded=!0}}})(o,n,r),((e,t)=>{"select"===t.input||"radio"===t.input?kt(e,t):["text","email","number","tel","textarea"].some(e=>e===t.input)&&(g(t.inputValue)||b(t.inputValue))&&(vt(P()),Bt(e,t))})(e,n),Hn(n),Yn(o,n,r),Xn(t,n),setTimeout(()=>{t.container.scrollTop=0})}),Wn=(e,t)=>{const n=(e=>{const t="string"==typeof e.template?document.querySelector(e.template):e.template;if(!t)return{};const n=t.content;return On(n),Object.assign(Bn(n),$n(n),Ln(n),Pn(n),xn(n),Tn(n),Sn(n,kn))})(e),o=Object.assign({},zt,t,n,e);return o.showClass=Object.assign({},zt.showClass,o.showClass),o.hideClass=Object.assign({},zt.hideClass,o.hideClass),!1===o.animation&&(o.showClass={backdrop:"swal2-noanimation"},o.hideClass={}),o},Kn=e=>{const t={popup:C(),container:y(),actions:O(),confirmButton:P(),denyButton:T(),cancelButton:x(),loader:S(),closeButton:j(),validationMessage:L(),progressSteps:$()};return me.domCache.set(e,t),t},Yn=(e,t,n)=>{const o=H();Z(o),t.timer&&(e.timeout=new En(()=>{n("timer"),delete e.timeout},t.timer),t.timerProgressBar&&o&&(X(o),_(o,t,"timerProgressBar"),setTimeout(()=>{e.timeout&&e.timeout.running&&oe(t.timer)})))},Xn=(e,t)=>{if(!t.toast)return h(t.allowEnterKey)?void(Zn(e)||Jn(e,t)||We(-1,1)):(m("allowEnterKey","preConfirm: () => false"),void e.popup.focus())},Zn=e=>{const t=Array.from(e.popup.querySelectorAll("[autofocus]"));for(const e of t)if(e instanceof HTMLElement&&ee(e))return e.focus(),!0;return!1},Jn=(e,t)=>t.focusDeny&&ee(e.denyButton)?(e.denyButton.focus(),!0):t.focusCancel&&ee(e.cancelButton)?(e.cancelButton.focus(),!0):!(!t.focusConfirm||!ee(e.confirmButton))&&(e.confirmButton.focus(),!0);Un.prototype.disableButtons=Nt,Un.prototype.enableButtons=qt,Un.prototype.getInput=It,Un.prototype.disableInput=Ft,Un.prototype.enableInput=_t,Un.prototype.hideLoading=Ht,Un.prototype.disableLoading=Ht,Un.prototype.showValidationMessage=Rt,Un.prototype.resetValidationMessage=Ut,Un.prototype.close=dt,Un.prototype.closePopup=dt,Un.prototype.closeModal=dt,Un.prototype.closeToast=dt,Un.prototype.rejectPromise=mt,Un.prototype.update=nn,Un.prototype._destroy=sn,Object.assign(Un,An),Object.keys(cn).forEach(e=>{Un[e]=function(...t){if(Fn&&Fn[e])return Fn[e](...t)}}),Un.DismissReason=Ue,Un.version="11.26.25";const Gn=Un;return Gn.default=Gn,Gn}),void 0!==this&&this.Sweetalert2&&(this.swal=this.sweetAlert=this.Swal=this.SweetAlert=this.Sweetalert2);
"undefined"!=typeof document&&function(e,t){var n=e.createElement("style");if(e.getElementsByTagName("head")[0].appendChild(n),n.styleSheet)n.styleSheet.disabled||(n.styleSheet.cssText=t);else try{n.innerHTML=t}catch(e){n.innerText=t}}(document,":root{--swal2-outline: 0 0 0 3px rgba(100, 150, 200, 0.5);--swal2-container-padding: 0.625em;--swal2-backdrop: rgba(0, 0, 0, 0.4);--swal2-backdrop-transition: background-color 0.15s;--swal2-width: 32em;--swal2-padding: 0 0 1.25em;--swal2-border: none;--swal2-border-radius: 0.3125rem;--swal2-background: white;--swal2-color: #545454;--swal2-show-animation: swal2-show 0.3s;--swal2-hide-animation: swal2-hide 0.15s forwards;--swal2-icon-zoom: 1;--swal2-title-padding: 0.8em 1em 0;--swal2-html-container-padding: 1em 1.6em 0.3em;--swal2-input-border: 1px solid #d9d9d9;--swal2-input-border-radius: 0.1875em;--swal2-input-box-shadow: inset 0 1px 1px rgba(0, 0, 0, 0.06), 0 0 0 3px transparent;--swal2-input-background: transparent;--swal2-input-transition: border-color 0.2s, box-shadow 0.2s;--swal2-input-hover-box-shadow: inset 0 1px 1px rgba(0, 0, 0, 0.06), 0 0 0 3px transparent;--swal2-input-focus-border: 1px solid #b4dbed;--swal2-input-focus-box-shadow: inset 0 1px 1px rgba(0, 0, 0, 0.06), 0 0 0 3px rgba(100, 150, 200, 0.5);--swal2-progress-step-background: #add8e6;--swal2-validation-message-background: #f0f0f0;--swal2-validation-message-color: #666;--swal2-footer-border-color: #eee;--swal2-footer-background: transparent;--swal2-footer-color: inherit;--swal2-timer-progress-bar-background: rgba(0, 0, 0, 0.3);--swal2-close-button-position: initial;--swal2-close-button-inset: auto;--swal2-close-button-font-size: 2.5em;--swal2-close-button-color: #ccc;--swal2-close-button-transition: color 0.2s, box-shadow 0.2s;--swal2-close-button-outline: initial;--swal2-close-button-box-shadow: inset 0 0 0 3px transparent;--swal2-close-button-focus-box-shadow: inset var(--swal2-outline);--swal2-close-button-hover-transform: none;--swal2-actions-justify-content: center;--swal2-actions-width: auto;--swal2-actions-margin: 1.25em auto 0;--swal2-actions-padding: 0;--swal2-actions-border-radius: 0;--swal2-actions-background: transparent;--swal2-action-button-transition: background-color 0.2s, box-shadow 0.2s;--swal2-action-button-hover: black 10%;--swal2-action-button-active: black 10%;--swal2-confirm-button-box-shadow: none;--swal2-confirm-button-border-radius: 0.25em;--swal2-confirm-button-background-color: #7066e0;--swal2-confirm-button-color: #fff;--swal2-deny-button-box-shadow: none;--swal2-deny-button-border-radius: 0.25em;--swal2-deny-button-background-color: #dc3741;--swal2-deny-button-color: #fff;--swal2-cancel-button-box-shadow: none;--swal2-cancel-button-border-radius: 0.25em;--swal2-cancel-button-background-color: #6e7881;--swal2-cancel-button-color: #fff;--swal2-toast-show-animation: swal2-toast-show 0.5s;--swal2-toast-hide-animation: swal2-toast-hide 0.1s forwards;--swal2-toast-border: none;--swal2-toast-box-shadow: 0 0 1px hsl(0deg 0% 0% / 0.075), 0 1px 2px hsl(0deg 0% 0% / 0.075), 1px 2px 4px hsl(0deg 0% 0% / 0.075), 1px 3px 8px hsl(0deg 0% 0% / 0.075), 2px 4px 16px hsl(0deg 0% 0% / 0.075)}[data-swal2-theme=dark]{--swal2-dark-theme-black: #19191a;--swal2-dark-theme-white: #e1e1e1;--swal2-background: var(--swal2-dark-theme-black);--swal2-color: var(--swal2-dark-theme-white);--swal2-footer-border-color: #555;--swal2-input-background: color-mix(in srgb, var(--swal2-dark-theme-black), var(--swal2-dark-theme-white) 10%);--swal2-validation-message-background: color-mix( in srgb, var(--swal2-dark-theme-black), var(--swal2-dark-theme-white) 10% );--swal2-validation-message-color: var(--swal2-dark-theme-white);--swal2-timer-progress-bar-background: rgba(255, 255, 255, 0.7)}@media(prefers-color-scheme: dark){[data-swal2-theme=auto]{--swal2-dark-theme-black: #19191a;--swal2-dark-theme-white: #e1e1e1;--swal2-background: var(--swal2-dark-theme-black);--swal2-color: var(--swal2-dark-theme-white);--swal2-footer-border-color: #555;--swal2-input-background: color-mix(in srgb, var(--swal2-dark-theme-black), var(--swal2-dark-theme-white) 10%);--swal2-validation-message-background: color-mix( in srgb, var(--swal2-dark-theme-black), var(--swal2-dark-theme-white) 10% );--swal2-validation-message-color: var(--swal2-dark-theme-white);--swal2-timer-progress-bar-background: rgba(255, 255, 255, 0.7)}}body.swal2-shown:not(.swal2-no-backdrop,.swal2-toast-shown){overflow:hidden}body.swal2-height-auto{height:auto !important}body.swal2-no-backdrop .swal2-container{background-color:rgba(0,0,0,0) !important;pointer-events:none}body.swal2-no-backdrop .swal2-container .swal2-popup{pointer-events:auto}body.swal2-no-backdrop .swal2-container .swal2-modal{box-shadow:0 0 10px var(--swal2-backdrop)}body.swal2-toast-shown .swal2-container{box-sizing:border-box;width:360px;max-width:100%;background-color:rgba(0,0,0,0);pointer-events:none}body.swal2-toast-shown .swal2-container.swal2-top{inset:0 auto auto 50%;transform:translateX(-50%)}body.swal2-toast-shown .swal2-container.swal2-top-end,body.swal2-toast-shown .swal2-container.swal2-top-right{inset:0 0 auto auto}body.swal2-toast-shown .swal2-container.swal2-top-start,body.swal2-toast-shown .swal2-container.swal2-top-left{inset:0 auto auto 0}body.swal2-toast-shown .swal2-container.swal2-center-start,body.swal2-toast-shown .swal2-container.swal2-center-left{inset:50% auto auto 0;transform:translateY(-50%)}body.swal2-toast-shown .swal2-container.swal2-center{inset:50% auto auto 50%;transform:translate(-50%, -50%)}body.swal2-toast-shown .swal2-container.swal2-center-end,body.swal2-toast-shown .swal2-container.swal2-center-right{inset:50% 0 auto auto;transform:translateY(-50%)}body.swal2-toast-shown .swal2-container.swal2-bottom-start,body.swal2-toast-shown .swal2-container.swal2-bottom-left{inset:auto auto 0 0}body.swal2-toast-shown .swal2-container.swal2-bottom{inset:auto auto 0 50%;transform:translateX(-50%)}body.swal2-toast-shown .swal2-container.swal2-bottom-end,body.swal2-toast-shown .swal2-container.swal2-bottom-right{inset:auto 0 0 auto}@media print{body.swal2-shown:not(.swal2-no-backdrop,.swal2-toast-shown){overflow-y:scroll !important}body.swal2-shown:not(.swal2-no-backdrop,.swal2-toast-shown)>[aria-hidden=true]{display:none}body.swal2-shown:not(.swal2-no-backdrop,.swal2-toast-shown) .swal2-container{position:static !important}}div:where(.swal2-container){display:grid;position:fixed;z-index:1060;inset:0;box-sizing:border-box;grid-template-areas:\"top-start     top            top-end\" \"center-start  center         center-end\" \"bottom-start  bottom-center  bottom-end\";grid-template-rows:minmax(min-content, auto) minmax(min-content, auto) minmax(min-content, auto);height:100%;padding:var(--swal2-container-padding);overflow-x:hidden;transition:var(--swal2-backdrop-transition);-webkit-overflow-scrolling:touch}div:where(.swal2-container).swal2-backdrop-show,div:where(.swal2-container).swal2-noanimation{background:var(--swal2-backdrop)}div:where(.swal2-container).swal2-backdrop-hide{background:rgba(0,0,0,0) !important}div:where(.swal2-container).swal2-top-start,div:where(.swal2-container).swal2-center-start,div:where(.swal2-container).swal2-bottom-start{grid-template-columns:minmax(0, 1fr) auto auto}div:where(.swal2-container).swal2-top,div:where(.swal2-container).swal2-center,div:where(.swal2-container).swal2-bottom{grid-template-columns:auto minmax(0, 1fr) auto}div:where(.swal2-container).swal2-top-end,div:where(.swal2-container).swal2-center-end,div:where(.swal2-container).swal2-bottom-end{grid-template-columns:auto auto minmax(0, 1fr)}div:where(.swal2-container).swal2-top-start>.swal2-popup{align-self:start}div:where(.swal2-container).swal2-top>.swal2-popup{grid-column:2;place-self:start center}div:where(.swal2-container).swal2-top-end>.swal2-popup,div:where(.swal2-container).swal2-top-right>.swal2-popup{grid-column:3;place-self:start end}div:where(.swal2-container).swal2-center-start>.swal2-popup,div:where(.swal2-container).swal2-center-left>.swal2-popup{grid-row:2;align-self:center}div:where(.swal2-container).swal2-center>.swal2-popup{grid-column:2;grid-row:2;place-self:center center}div:where(.swal2-container).swal2-center-end>.swal2-popup,div:where(.swal2-container).swal2-center-right>.swal2-popup{grid-column:3;grid-row:2;place-self:center end}div:where(.swal2-container).swal2-bottom-start>.swal2-popup,div:where(.swal2-container).swal2-bottom-left>.swal2-popup{grid-column:1;grid-row:3;align-self:end}div:where(.swal2-container).swal2-bottom>.swal2-popup{grid-column:2;grid-row:3;place-self:end center}div:where(.swal2-container).swal2-bottom-end>.swal2-popup,div:where(.swal2-container).swal2-bottom-right>.swal2-popup{grid-column:3;grid-row:3;place-self:end end}div:where(.swal2-container).swal2-grow-row>.swal2-popup,div:where(.swal2-container).swal2-grow-fullscreen>.swal2-popup{grid-column:1/4;width:100%}div:where(.swal2-container).swal2-grow-column>.swal2-popup,div:where(.swal2-container).swal2-grow-fullscreen>.swal2-popup{grid-row:1/4;align-self:stretch}div:where(.swal2-container).swal2-no-transition{transition:none !important}div:where(.swal2-container)[popover]{width:auto;border:0}div:where(.swal2-container) div:where(.swal2-popup){display:none;position:relative;box-sizing:border-box;grid-template-columns:minmax(0, 100%);width:var(--swal2-width);max-width:100%;padding:var(--swal2-padding);border:var(--swal2-border);border-radius:var(--swal2-border-radius);background:var(--swal2-background);color:var(--swal2-color);font-family:inherit;font-size:1rem}div:where(.swal2-container) div:where(.swal2-popup):focus{outline:none}div:where(.swal2-container) div:where(.swal2-popup).swal2-loading{overflow-y:hidden}div:where(.swal2-container) div:where(.swal2-popup).swal2-draggable{cursor:grab}div:where(.swal2-container) div:where(.swal2-popup).swal2-draggable div:where(.swal2-icon){cursor:grab}div:where(.swal2-container) div:where(.swal2-popup).swal2-dragging{cursor:grabbing}div:where(.swal2-container) div:where(.swal2-popup).swal2-dragging div:where(.swal2-icon){cursor:grabbing}div:where(.swal2-container) h2:where(.swal2-title){position:relative;max-width:100%;margin:0;padding:var(--swal2-title-padding);color:inherit;font-size:1.875em;font-weight:600;text-align:center;text-transform:none;overflow-wrap:break-word;cursor:initial}div:where(.swal2-container) div:where(.swal2-actions){display:flex;z-index:1;box-sizing:border-box;flex-wrap:wrap;align-items:center;justify-content:var(--swal2-actions-justify-content);width:var(--swal2-actions-width);margin:var(--swal2-actions-margin);padding:var(--swal2-actions-padding);border-radius:var(--swal2-actions-border-radius);background:var(--swal2-actions-background)}div:where(.swal2-container) div:where(.swal2-loader){display:none;align-items:center;justify-content:center;width:2.2em;height:2.2em;margin:0 1.875em;animation:swal2-rotate-loading 1.5s linear 0s infinite normal;border-width:.25em;border-style:solid;border-radius:100%;border-color:#2778c4 rgba(0,0,0,0) #2778c4 rgba(0,0,0,0)}div:where(.swal2-container) button:where(.swal2-styled){margin:.3125em;padding:.625em 1.1em;transition:var(--swal2-action-button-transition);border:none;box-shadow:0 0 0 3px rgba(0,0,0,0);font-weight:500}div:where(.swal2-container) button:where(.swal2-styled):not([disabled]){cursor:pointer}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-confirm){border-radius:var(--swal2-confirm-button-border-radius);background:initial;background-color:var(--swal2-confirm-button-background-color);box-shadow:var(--swal2-confirm-button-box-shadow);color:var(--swal2-confirm-button-color);font-size:1em}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-confirm):hover{background-color:color-mix(in srgb, var(--swal2-confirm-button-background-color), var(--swal2-action-button-hover))}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-confirm):active{background-color:color-mix(in srgb, var(--swal2-confirm-button-background-color), var(--swal2-action-button-active))}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-deny){border-radius:var(--swal2-deny-button-border-radius);background:initial;background-color:var(--swal2-deny-button-background-color);box-shadow:var(--swal2-deny-button-box-shadow);color:var(--swal2-deny-button-color);font-size:1em}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-deny):hover{background-color:color-mix(in srgb, var(--swal2-deny-button-background-color), var(--swal2-action-button-hover))}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-deny):active{background-color:color-mix(in srgb, var(--swal2-deny-button-background-color), var(--swal2-action-button-active))}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-cancel){border-radius:var(--swal2-cancel-button-border-radius);background:initial;background-color:var(--swal2-cancel-button-background-color);box-shadow:var(--swal2-cancel-button-box-shadow);color:var(--swal2-cancel-button-color);font-size:1em}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-cancel):hover{background-color:color-mix(in srgb, var(--swal2-cancel-button-background-color), var(--swal2-action-button-hover))}div:where(.swal2-container) button:where(.swal2-styled):where(.swal2-cancel):active{background-color:color-mix(in srgb, var(--swal2-cancel-button-background-color), var(--swal2-action-button-active))}div:where(.swal2-container) button:where(.swal2-styled):focus-visible{outline:none;box-shadow:var(--swal2-action-button-focus-box-shadow)}div:where(.swal2-container) button:where(.swal2-styled)[disabled]:not(.swal2-loading){opacity:.4}div:where(.swal2-container) button:where(.swal2-styled)::-moz-focus-inner{border:0}div:where(.swal2-container) div:where(.swal2-footer){margin:1em 0 0;padding:1em 1em 0;border-top:1px solid var(--swal2-footer-border-color);background:var(--swal2-footer-background);color:var(--swal2-footer-color);font-size:1em;text-align:center;cursor:initial}div:where(.swal2-container) .swal2-timer-progress-bar-container{position:absolute;right:0;bottom:0;left:0;grid-column:auto !important;overflow:hidden;border-bottom-right-radius:var(--swal2-border-radius);border-bottom-left-radius:var(--swal2-border-radius)}div:where(.swal2-container) div:where(.swal2-timer-progress-bar){width:100%;height:.25em;background:var(--swal2-timer-progress-bar-background)}div:where(.swal2-container) img:where(.swal2-image){max-width:100%;margin:2em auto 1em;cursor:initial}div:where(.swal2-container) button:where(.swal2-close){position:var(--swal2-close-button-position);inset:var(--swal2-close-button-inset);z-index:2;align-items:center;justify-content:center;width:1.2em;height:1.2em;margin-top:0;margin-right:0;margin-bottom:-1.2em;padding:0;overflow:hidden;transition:var(--swal2-close-button-transition);border:none;border-radius:var(--swal2-border-radius);outline:var(--swal2-close-button-outline);background:rgba(0,0,0,0);color:var(--swal2-close-button-color);font-family:monospace;font-size:var(--swal2-close-button-font-size);cursor:pointer;justify-self:end}div:where(.swal2-container) button:where(.swal2-close):hover{transform:var(--swal2-close-button-hover-transform);background:rgba(0,0,0,0);color:#f27474}div:where(.swal2-container) button:where(.swal2-close):focus-visible{outline:none;box-shadow:var(--swal2-close-button-focus-box-shadow)}div:where(.swal2-container) button:where(.swal2-close)::-moz-focus-inner{border:0}div:where(.swal2-container) div:where(.swal2-html-container){z-index:1;justify-content:center;margin:0;padding:var(--swal2-html-container-padding);overflow:auto;color:inherit;font-size:1.125em;font-weight:normal;line-height:normal;text-align:center;overflow-wrap:break-word;word-break:break-word;cursor:initial}div:where(.swal2-container) input:where(.swal2-input),div:where(.swal2-container) input:where(.swal2-file),div:where(.swal2-container) textarea:where(.swal2-textarea),div:where(.swal2-container) select:where(.swal2-select),div:where(.swal2-container) div:where(.swal2-radio),div:where(.swal2-container) label:where(.swal2-checkbox){margin:1em 2em 3px}div:where(.swal2-container) input:where(.swal2-input),div:where(.swal2-container) input:where(.swal2-file),div:where(.swal2-container) textarea:where(.swal2-textarea){box-sizing:border-box;width:auto;transition:var(--swal2-input-transition);border:var(--swal2-input-border);border-radius:var(--swal2-input-border-radius);background:var(--swal2-input-background);box-shadow:var(--swal2-input-box-shadow);color:inherit;font-size:1.125em}div:where(.swal2-container) input:where(.swal2-input).swal2-inputerror,div:where(.swal2-container) input:where(.swal2-file).swal2-inputerror,div:where(.swal2-container) textarea:where(.swal2-textarea).swal2-inputerror{border-color:#f27474 !important;box-shadow:0 0 2px #f27474 !important}div:where(.swal2-container) input:where(.swal2-input):hover,div:where(.swal2-container) input:where(.swal2-file):hover,div:where(.swal2-container) textarea:where(.swal2-textarea):hover{box-shadow:var(--swal2-input-hover-box-shadow)}div:where(.swal2-container) input:where(.swal2-input):focus,div:where(.swal2-container) input:where(.swal2-file):focus,div:where(.swal2-container) textarea:where(.swal2-textarea):focus{border:var(--swal2-input-focus-border);outline:none;box-shadow:var(--swal2-input-focus-box-shadow)}div:where(.swal2-container) input:where(.swal2-input)::placeholder,div:where(.swal2-container) input:where(.swal2-file)::placeholder,div:where(.swal2-container) textarea:where(.swal2-textarea)::placeholder{color:#ccc}div:where(.swal2-container) .swal2-range{margin:1em 2em 3px;background:var(--swal2-background)}div:where(.swal2-container) .swal2-range input{width:80%}div:where(.swal2-container) .swal2-range output{width:20%;color:inherit;font-weight:600;text-align:center}div:where(.swal2-container) .swal2-range input,div:where(.swal2-container) .swal2-range output{height:2.625em;padding:0;font-size:1.125em;line-height:2.625em}div:where(.swal2-container) .swal2-input{height:2.625em;padding:0 .75em}div:where(.swal2-container) .swal2-file{width:75%;margin-right:auto;margin-left:auto;background:var(--swal2-input-background);font-size:1.125em}div:where(.swal2-container) .swal2-textarea{height:6.75em;padding:.75em}div:where(.swal2-container) .swal2-select{min-width:50%;max-width:100%;padding:.375em .625em;background:var(--swal2-input-background);color:inherit;font-size:1.125em}div:where(.swal2-container) .swal2-radio,div:where(.swal2-container) .swal2-checkbox{align-items:center;justify-content:center;background:var(--swal2-background);color:inherit}div:where(.swal2-container) .swal2-radio label,div:where(.swal2-container) .swal2-checkbox label{margin:0 .6em;font-size:1.125em}div:where(.swal2-container) .swal2-radio input,div:where(.swal2-container) .swal2-checkbox input{flex-shrink:0;margin:0 .4em}div:where(.swal2-container) label:where(.swal2-input-label){display:flex;justify-content:center;margin:1em auto 0}div:where(.swal2-container) div:where(.swal2-validation-message){align-items:center;justify-content:center;margin:1em 0 0;padding:.625em;overflow:hidden;background:var(--swal2-validation-message-background);color:var(--swal2-validation-message-color);font-size:1em;font-weight:300}div:where(.swal2-container) div:where(.swal2-validation-message)::before{content:\"!\";display:inline-block;width:1.5em;min-width:1.5em;height:1.5em;margin:0 .625em;border-radius:50%;background-color:#f27474;color:#fff;font-weight:600;line-height:1.5em;text-align:center}div:where(.swal2-container) .swal2-progress-steps{flex-wrap:wrap;align-items:center;max-width:100%;margin:1.25em auto;padding:0;background:rgba(0,0,0,0);font-weight:600}div:where(.swal2-container) .swal2-progress-steps li{display:inline-block;position:relative}div:where(.swal2-container) .swal2-progress-steps .swal2-progress-step{z-index:20;flex-shrink:0;width:2em;height:2em;border-radius:2em;background:#2778c4;color:#fff;line-height:2em;text-align:center}div:where(.swal2-container) .swal2-progress-steps .swal2-progress-step.swal2-active-progress-step{background:#2778c4}div:where(.swal2-container) .swal2-progress-steps .swal2-progress-step.swal2-active-progress-step~.swal2-progress-step{background:var(--swal2-progress-step-background);color:#fff}div:where(.swal2-container) .swal2-progress-steps .swal2-progress-step.swal2-active-progress-step~.swal2-progress-step-line{background:var(--swal2-progress-step-background)}div:where(.swal2-container) .swal2-progress-steps .swal2-progress-step-line{z-index:10;flex-shrink:0;width:2.5em;height:.4em;margin:0 -1px;background:#2778c4}div:where(.swal2-icon){position:relative;box-sizing:content-box;justify-content:center;width:5em;height:5em;margin:2.5em auto .6em;zoom:var(--swal2-icon-zoom);border:.25em solid rgba(0,0,0,0);border-radius:50%;border-color:#000;font-family:inherit;line-height:5em;cursor:default;user-select:none}div:where(.swal2-icon) .swal2-icon-content{display:flex;align-items:center;font-size:3.75em}div:where(.swal2-icon).swal2-error{border-color:#f27474;color:#f27474}div:where(.swal2-icon).swal2-error .swal2-x-mark{position:relative;flex-grow:1}div:where(.swal2-icon).swal2-error [class^=swal2-x-mark-line]{display:block;position:absolute;top:2.3125em;width:2.9375em;height:.3125em;border-radius:.125em;background-color:#f27474}div:where(.swal2-icon).swal2-error [class^=swal2-x-mark-line][class$=left]{left:1.0625em;transform:rotate(45deg)}div:where(.swal2-icon).swal2-error [class^=swal2-x-mark-line][class$=right]{right:1em;transform:rotate(-45deg)}div:where(.swal2-icon).swal2-error.swal2-icon-show{animation:swal2-animate-error-icon .5s}div:where(.swal2-icon).swal2-error.swal2-icon-show .swal2-x-mark{animation:swal2-animate-error-x-mark .5s}div:where(.swal2-icon).swal2-warning{border-color:#f8bb86;color:#f8bb86}div:where(.swal2-icon).swal2-warning.swal2-icon-show{animation:swal2-animate-error-icon .5s}div:where(.swal2-icon).swal2-warning.swal2-icon-show .swal2-icon-content{animation:swal2-animate-i-mark .5s}div:where(.swal2-icon).swal2-info{border-color:#3fc3ee;color:#3fc3ee}div:where(.swal2-icon).swal2-info.swal2-icon-show{animation:swal2-animate-error-icon .5s}div:where(.swal2-icon).swal2-info.swal2-icon-show .swal2-icon-content{animation:swal2-animate-i-mark .8s}div:where(.swal2-icon).swal2-question{border-color:#87adbd;color:#87adbd}div:where(.swal2-icon).swal2-question.swal2-icon-show{animation:swal2-animate-error-icon .5s}div:where(.swal2-icon).swal2-question.swal2-icon-show .swal2-icon-content{animation:swal2-animate-question-mark .8s}div:where(.swal2-icon).swal2-success{border-color:#a5dc86;color:#a5dc86}div:where(.swal2-icon).swal2-success [class^=swal2-success-circular-line]{position:absolute;width:3.75em;height:7.5em;border-radius:50%}div:where(.swal2-icon).swal2-success [class^=swal2-success-circular-line][class$=left]{top:-0.4375em;left:-2.0635em;transform:rotate(-45deg);transform-origin:3.75em 3.75em;border-radius:7.5em 0 0 7.5em}div:where(.swal2-icon).swal2-success [class^=swal2-success-circular-line][class$=right]{top:-0.6875em;left:1.875em;transform:rotate(-45deg);transform-origin:0 3.75em;border-radius:0 7.5em 7.5em 0}div:where(.swal2-icon).swal2-success .swal2-success-ring{position:absolute;z-index:2;top:-0.25em;left:-0.25em;box-sizing:content-box;width:100%;height:100%;border:.25em solid rgba(165,220,134,.3);border-radius:50%}div:where(.swal2-icon).swal2-success .swal2-success-fix{position:absolute;z-index:1;top:.5em;left:1.625em;width:.4375em;height:5.625em;transform:rotate(-45deg)}div:where(.swal2-icon).swal2-success [class^=swal2-success-line]{display:block;position:absolute;z-index:2;height:.3125em;border-radius:.125em;background-color:#a5dc86}div:where(.swal2-icon).swal2-success [class^=swal2-success-line][class$=tip]{top:2.875em;left:.8125em;width:1.5625em;transform:rotate(45deg)}div:where(.swal2-icon).swal2-success [class^=swal2-success-line][class$=long]{top:2.375em;right:.5em;width:2.9375em;transform:rotate(-45deg)}div:where(.swal2-icon).swal2-success.swal2-icon-show .swal2-success-line-tip{animation:swal2-animate-success-line-tip .75s}div:where(.swal2-icon).swal2-success.swal2-icon-show .swal2-success-line-long{animation:swal2-animate-success-line-long .75s}div:where(.swal2-icon).swal2-success.swal2-icon-show .swal2-success-circular-line-right{animation:swal2-rotate-success-circular-line 4.25s ease-in}[class^=swal2]{-webkit-tap-highlight-color:rgba(0,0,0,0)}.swal2-show{animation:var(--swal2-show-animation)}.swal2-hide{animation:var(--swal2-hide-animation)}.swal2-noanimation{transition:none}.swal2-scrollbar-measure{position:absolute;top:-9999px;width:50px;height:50px;overflow:scroll}.swal2-rtl .swal2-close{margin-right:initial;margin-left:0}.swal2-rtl .swal2-timer-progress-bar{right:0;left:auto}.swal2-toast{box-sizing:border-box;grid-column:1/4 !important;grid-row:1/4 !important;grid-template-columns:min-content auto min-content;padding:1em;overflow-y:hidden;border:var(--swal2-toast-border);background:var(--swal2-background);box-shadow:var(--swal2-toast-box-shadow);pointer-events:auto}.swal2-toast>*{grid-column:2}.swal2-toast h2:where(.swal2-title){margin:.5em 1em;padding:0;font-size:1em;text-align:initial}.swal2-toast .swal2-loading{justify-content:center}.swal2-toast input:where(.swal2-input){height:2em;margin:.5em;font-size:1em}.swal2-toast .swal2-validation-message{font-size:1em}.swal2-toast div:where(.swal2-footer){margin:.5em 0 0;padding:.5em 0 0;font-size:.8em}.swal2-toast button:where(.swal2-close){grid-column:3/3;grid-row:1/99;align-self:center;width:.8em;height:.8em;margin:0;font-size:2em}.swal2-toast div:where(.swal2-html-container){margin:.5em 1em;padding:0;overflow:initial;font-size:1em;text-align:initial}.swal2-toast div:where(.swal2-html-container):empty{padding:0}.swal2-toast .swal2-loader{grid-column:1;grid-row:1/99;align-self:center;width:2em;height:2em;margin:.25em}.swal2-toast .swal2-icon{grid-column:1;grid-row:1/99;align-self:center;width:2em;min-width:2em;height:2em;margin:0 .5em 0 0}.swal2-toast .swal2-icon .swal2-icon-content{display:flex;align-items:center;font-size:1.8em;font-weight:bold}.swal2-toast .swal2-icon.swal2-success .swal2-success-ring{width:2em;height:2em}.swal2-toast .swal2-icon.swal2-error [class^=swal2-x-mark-line]{top:.875em;width:1.375em}.swal2-toast .swal2-icon.swal2-error [class^=swal2-x-mark-line][class$=left]{left:.3125em}.swal2-toast .swal2-icon.swal2-error [class^=swal2-x-mark-line][class$=right]{right:.3125em}.swal2-toast div:where(.swal2-actions){justify-content:flex-start;height:auto;margin:0;margin-top:.5em;padding:0 .5em}.swal2-toast button:where(.swal2-styled){margin:.25em .5em;padding:.4em .6em;font-size:1em}.swal2-toast .swal2-success{border-color:#a5dc86}.swal2-toast .swal2-success [class^=swal2-success-circular-line]{position:absolute;width:1.6em;height:3em;border-radius:50%}.swal2-toast .swal2-success [class^=swal2-success-circular-line][class$=left]{top:-0.8em;left:-0.5em;transform:rotate(-45deg);transform-origin:2em 2em;border-radius:4em 0 0 4em}.swal2-toast .swal2-success [class^=swal2-success-circular-line][class$=right]{top:-0.25em;left:.9375em;transform-origin:0 1.5em;border-radius:0 4em 4em 0}.swal2-toast .swal2-success .swal2-success-ring{width:2em;height:2em}.swal2-toast .swal2-success .swal2-success-fix{top:0;left:.4375em;width:.4375em;height:2.6875em}.swal2-toast .swal2-success [class^=swal2-success-line]{height:.3125em}.swal2-toast .swal2-success [class^=swal2-success-line][class$=tip]{top:1.125em;left:.1875em;width:.75em}.swal2-toast .swal2-success [class^=swal2-success-line][class$=long]{top:.9375em;right:.1875em;width:1.375em}.swal2-toast .swal2-success.swal2-icon-show .swal2-success-line-tip{animation:swal2-toast-animate-success-line-tip .75s}.swal2-toast .swal2-success.swal2-icon-show .swal2-success-line-long{animation:swal2-toast-animate-success-line-long .75s}.swal2-toast.swal2-show{animation:var(--swal2-toast-show-animation)}.swal2-toast.swal2-hide{animation:var(--swal2-toast-hide-animation)}@keyframes swal2-show{0%{transform:translate3d(0, -50px, 0) scale(0.9);opacity:0}100%{transform:translate3d(0, 0, 0) scale(1);opacity:1}}@keyframes swal2-hide{0%{transform:translate3d(0, 0, 0) scale(1);opacity:1}100%{transform:translate3d(0, -50px, 0) scale(0.9);opacity:0}}@keyframes swal2-animate-success-line-tip{0%{top:1.1875em;left:.0625em;width:0}54%{top:1.0625em;left:.125em;width:0}70%{top:2.1875em;left:-0.375em;width:3.125em}84%{top:3em;left:1.3125em;width:1.0625em}100%{top:2.8125em;left:.8125em;width:1.5625em}}@keyframes swal2-animate-success-line-long{0%{top:3.375em;right:2.875em;width:0}65%{top:3.375em;right:2.875em;width:0}84%{top:2.1875em;right:0;width:3.4375em}100%{top:2.375em;right:.5em;width:2.9375em}}@keyframes swal2-rotate-success-circular-line{0%{transform:rotate(-45deg)}5%{transform:rotate(-45deg)}12%{transform:rotate(-405deg)}100%{transform:rotate(-405deg)}}@keyframes swal2-animate-error-x-mark{0%{margin-top:1.625em;transform:scale(0.4);opacity:0}50%{margin-top:1.625em;transform:scale(0.4);opacity:0}80%{margin-top:-0.375em;transform:scale(1.15)}100%{margin-top:0;transform:scale(1);opacity:1}}@keyframes swal2-animate-error-icon{0%{transform:rotateX(100deg);opacity:0}100%{transform:rotateX(0deg);opacity:1}}@keyframes swal2-rotate-loading{0%{transform:rotate(0deg)}100%{transform:rotate(360deg)}}@keyframes swal2-animate-question-mark{0%{transform:rotateY(-360deg)}100%{transform:rotateY(0)}}@keyframes swal2-animate-i-mark{0%{transform:rotateZ(45deg);opacity:0}25%{transform:rotateZ(-25deg);opacity:.4}50%{transform:rotateZ(15deg);opacity:.8}75%{transform:rotateZ(-5deg);opacity:1}100%{transform:rotateX(0);opacity:1}}@keyframes swal2-toast-show{0%{transform:translateY(-0.625em) rotateZ(2deg)}33%{transform:translateY(0) rotateZ(-2deg)}66%{transform:translateY(0.3125em) rotateZ(2deg)}100%{transform:translateY(0) rotateZ(0deg)}}@keyframes swal2-toast-hide{100%{transform:rotateZ(1deg);opacity:0}}@keyframes swal2-toast-animate-success-line-tip{0%{top:.5625em;left:.0625em;width:0}54%{top:.125em;left:.125em;width:0}70%{top:.625em;left:-0.25em;width:1.625em}84%{top:1.0625em;left:.75em;width:.5em}100%{top:1.125em;left:.1875em;width:.75em}}@keyframes swal2-toast-animate-success-line-long{0%{top:1.625em;right:1.375em;width:0}65%{top:1.25em;right:.9375em;width:0}84%{top:.9375em;right:0;width:1.125em}100%{top:.9375em;right:.1875em;width:1.375em}}");
</script>
  <script nonce="{{ request()->attributes->get('cspNonce') }}">
document.addEventListener('DOMContentLoaded', () => {
  'use strict';

  const adminRoot = new URL('./', window.location.href);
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
    const isFormData = body instanceof FormData;
    const headers = {Accept: 'application/json'};
    if (body !== undefined && !isFormData) headers['Content-Type'] = 'application/json';
    if (!anonymous && token) headers.Authorization = `Bearer ${token}`;

    let response;
    try {
      response = await fetch(`${apiBase}/${path}`, {
        method,
        headers,
        body: body === undefined ? undefined : (isFormData ? body : JSON.stringify(body)),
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
        else td.textContent = cell === null || cell === undefined || cell === '' ? 'ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â' : String(cell);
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
    moduleContent.replaceChildren(element('p', 'LoadingÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¦', 'empty'));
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
    const ledgerCard = card(`Earnings calendar ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· ${ledger.month}`);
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
          `${account.name} ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ${account.role}, ${account.email} (${Number(account.balance).toFixed(2)} pts)`,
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
        + 'accepted, at the amount set in the Setter for the riderÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢s vehicle type. '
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
          row.reverted ? `${row.kind} ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· reverted` : row.kind,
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

  const peso = (amount) => `ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â±${Number(amount).toFixed(2)}`;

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
      + `ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· ${row.channel_account_number} at ${row.created_at}. The proof photo is deleted `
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
        + 'receipt ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â amount, the time it was sent, and the time you sent the points.',
        'muted dashboard-welcome',
      ),
      metrics,
      channelsCard,
      card('Top-up requests', buildTable(
        ['Order ID', 'Account', 'Amount sent', 'Points awarded', 'Points deducted', 'Points credited', 'Current points balance', 'Send to', 'Status', 'Sent at', 'Decided at', 'Actions'],
        rows.map((row) => [
          row.reference,
          `${row.nickname} ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· ${row.email}`,
          peso(row.amount),
          row.points_awarded === null || row.points_awarded === undefined ? 'ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â' : `${row.points_awarded} pts`,
          row.points_deducted === null || row.points_deducted === undefined ? 'ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â' : `${row.points_deducted} pts`,
          row.points_amount === null || row.points_amount === undefined ? 'ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â' : `${row.points_amount} pts`,
          `${Number(row.current_points_balance ?? 0).toFixed(2)} pts`,
          `${row.channel_name} ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· ${row.channel_account_number}`,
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
        ['AXMA', 'AXMA ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Organizational administrator'],
        ['AEX', 'AEX ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Unit administrator'],
        ['NAV', 'NAV ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Operational administrator'],
        ['BCS', 'BCS'],
        ['BNK', 'BNK'],
        ['CLP', 'CLP ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Rider'],
        ['CLB', 'CLB ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Commuter'],
      ]
      : user.role === 'AXMA'
        ? [['AEX', 'AEX ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Unit administrator']]
        : [['CLP', 'CLP ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Rider'], ['CLB', 'CLB ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Commuter']];

    const roleField = field('Account type', 'role', {options: roles});
    const unitField = field('Organizational unit', 'organizational_unit_id', {
      options: [
        ['', 'Select an organizational unit'],
        ...accountOptions.units.map((unit) => [
          String(unit.id),
          `${unit.organization_name} ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ${unit.name} (ID ${unit.id})`,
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
      field('Initial password (12ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œ200 characters)', 'password', {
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
        : 'ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â';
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
        field('Masked account number only', 'account_number_masked', {placeholder: 'ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¢1234'}),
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
        field('Annual interest rate (%) ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â enter 0 until policy is configured', 'interest_rate', {required: false, type: 'number'}),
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
          item.statement_reference, `${item.bank_name} ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· ${item.account_number_masked}`,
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
      loginDialogTitle.textContent = button.textContent.trim();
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

  document.getElementById('toggleLoginPassword')?.addEventListener('click', (event) => {
    const btn = event.currentTarget;
    const input = document.getElementById('loginPasswordInput');
    if (!input) return;
    const show = input.type === 'password';
    input.type = show ? 'text' : 'password';
    btn.setAttribute('aria-pressed', String(show));
    btn.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
  });

  loginForm?.addEventListener('submit', async (event) => {
    event.preventDefault();
    const button = loginForm.querySelector('button[type="submit"]');
    button.disabled = true;
    try {
      const data = new FormData(loginForm);
      const emailOrAccountId = String(data.get('email') || '').trim();
      const passwordOrLoginPin = String(data.get('password') || '').trim();
      const body = {
        portal_role: selectedLoginRole,
      };
      if (/^\d{4,20}$/.test(emailOrAccountId) && /^\d{6}$/.test(passwordOrLoginPin)) {
        body.account_id = emailOrAccountId;
        body.login_pin = passwordOrLoginPin;
      } else {
        body.email = emailOrAccountId.toLowerCase();
        body.password = passwordOrLoginPin;
      }
      const result = await request('auth/login.php', {
        method: 'POST',
        anonymous: true,
        body,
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
      const photoInput = registrationForm.querySelector('input[name="photo"]');
      const photoFile = photoInput && photoInput.files ? photoInput.files[0] : null;
      if (photoFile) {
        const lower = (photoFile.name || '').toLowerCase();
        const validExt = /\.(jpe?g|png)$/.test(lower) && !lower.includes('.php');
        const validMime = photoFile.type === 'image/jpeg' || photoFile.type === 'image/png';
        if (!validExt || !validMime) {
          throw new Error('Only JPG, JPEG, and PNG images are allowed.');
        }
      }
      const payload = new FormData();
      payload.append('first_name', value(data, 'first_name'));
      payload.append('last_name', value(data, 'last_name'));
      payload.append('username', value(data, 'username'));
      payload.append('email', value(data, 'email'));
      payload.append('password', password);
      if (photoFile) payload.append('photo', photoFile);
      const result = await request('auth/register-admin.php', {
        method: 'POST',
        anonymous: true,
        body: payload,
      });
      token = result.token;
      sessionStorage.setItem('ibs-token', token);
      await showMessage('Your CEO administrator account has been created successfully.', false, 'Account created', {
        resumeLogin: false,
      });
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
    .catch(() => {
      showRegistrationButton.hidden = false;
    });
});

</script>
</head>
<body>
  <main class="shell">
    <header class="topbar">
      <a class="brand" href="./" aria-label="IBS-RIDES home">
        <span class="brand-mark">IR</span>
        <span>IBS-RIDES <small>Administration</small></span>
      </a>
      <div id="accountArea" class="account-area" hidden>
        <span id="currentUser"></span>
        <button id="signOut" class="button button-quiet" type="button">Sign out</button>
      </div>
    </header>

    <section id="loginPanel" class="login-panel">
      <div class="login-copy">
        <p class="eyebrow">IBS-RIDES Administration</p>
        <h1>Choose your workspace</h1>
        <p>Select your administration portal to sign in.</p>
      </div>
      <div class="auth-forms">
        <div id="rolePicker">
          <div class="role-grid" aria-label="Choose an administration portal">
            <button class="role-button role-ceo" type="button" data-login-role="CEO">CEO</button>
            <button class="role-button role-axma" type="button" data-login-role="AXMA">AXMA</button>
            <button class="role-button role-exa" type="button" data-login-role="AEX">EXA</button>
            <button class="role-button role-nav" type="button" data-login-role="NAV">NAV</button>
            <button class="role-button role-bnk" type="button" data-login-role="BNK">BNK Admin</button>
            <button class="role-button role-bcs" type="button" data-login-role="BCS">BCS Admin</button>
          </div>
          <button id="showRegistration" class="button button-quiet registration-link" type="button" hidden>Register the first administrator</button>
        </div>
        <form id="registrationForm" class="panel login-form" hidden>
          <h2>Register the first administrator</h2>
          <p class="muted">Only one initial administrator account can be registered.</p>
          <label>First name
            <input name="first_name" autocomplete="given-name" required maxlength="80">
          </label>
          <label>Last name
            <input name="last_name" autocomplete="family-name" required maxlength="80">
          </label>
          <label>Username
            <input name="username" autocomplete="username" required minlength="3" maxlength="32" pattern="[A-Za-z][A-Za-z0-9._-]{2,31}">
          </label>
          <label>Email
            <input name="email" type="email" autocomplete="email" required maxlength="190">
          </label>
          <label>Password
            <input name="password" type="password" autocomplete="new-password" required minlength="6" maxlength="200">
          </label>
          <label>Confirm password
            <input name="password_confirm" type="password" autocomplete="new-password" required minlength="6" maxlength="200">
          </label>
          <label>Profile photo (JPG, JPEG, PNG)
            <input name="photo" type="file" accept=".jpg,.jpeg,.png,image/jpeg,image/png">
          </label>
          <button class="button button-primary" type="submit">Register administrator</button>
          <button id="cancelRegistration" class="button button-quiet" type="button">Back to sign in</button>
        </form>
      </div>
      <dialog id="loginDialog" class="login-dialog" aria-labelledby="loginDialogTitle">
        <form id="loginForm" class="login-form">
          <div class="login-dialog-header">
            <div>
              <p class="login-dialog-eyebrow">IBS-RIDES · Portal Access</p>
              <h2 id="loginDialogTitle">Administrator</h2>
            </div>
            <button id="closeLoginDialog" class="dialog-close" type="button" aria-label="Close sign in dialog">&times;</button>
          </div>
          <label>Account ID
            <input name="email" type="text" autocomplete="username" maxlength="190">
          </label>
          <label>Password
            <span class="login-password-wrap">
              <input id="loginPasswordInput" name="password" type="password" autocomplete="current-password">
              <button id="toggleLoginPassword" class="login-password-toggle" type="button" aria-label="Show password" aria-pressed="false">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7-10-7-10-7Z"/><circle cx="12" cy="12" r="3"/></svg>
              </button>
            </span>
          </label>
          <div class="forgot-row">
            <button id="forgotPasswordLink" class="forgot-link" type="button">Forgot password?</button>
          </div>
          <button class="button button-primary" type="submit">Sign in</button>
        </form>
      </dialog>
      <dialog id="forgotDialog" class="login-dialog" aria-labelledby="forgotDialogTitle">
        <form id="forgotForm" class="login-form">
          <div class="login-dialog-header">
            <h2 id="forgotDialogTitle">Reset your password</h2>
            <button id="closeForgotDialog" class="dialog-close" type="button" aria-label="Close reset password dialog">&times;</button>
          </div>
          <p class="muted">Enter the email address of your administrator account and we will send you a link to set a new password.</p>
          <label>Email
            <input name="email" type="email" autocomplete="username" required maxlength="190">
          </label>
          <p id="forgotStatus" class="auth-status" role="status" hidden></p>
          <button class="button button-primary" type="submit">Send reset link</button>
          <button id="forgotBack" class="button button-quiet" type="button">Back to sign in</button>
        </form>
      </dialog>
      <dialog id="resetDialog" class="login-dialog" aria-labelledby="resetDialogTitle">
        <form id="resetForm" class="login-form">
          <div class="login-dialog-header">
            <h2 id="resetDialogTitle">Set a new password</h2>
            <button id="closeResetDialog" class="dialog-close" type="button" aria-label="Close set password dialog">&times;</button>
          </div>
          <label>New password
            <input name="password" type="password" autocomplete="new-password" required minlength="12" maxlength="200">
          </label>
          <label>Confirm new password
            <input name="password_confirm" type="password" autocomplete="new-password" required minlength="12" maxlength="200">
          </label>
          <p id="resetStatus" class="auth-status" role="status" hidden></p>
          <button class="button button-primary" type="submit">Update password</button>
        </form>
      </dialog>
    </section>

    <section id="workspace" hidden>
      <div class="welcome-row">
        <div>
          <p class="eyebrow">Secure workspace</p>
          <h1 id="pageTitle">Dashboard</h1>
        </div>
        <span id="roleBadge" class="badge"></span>
      </div>
      <nav id="navigation" class="navigation" aria-label="Dashboard modules"></nav>
      <section id="moduleContent" class="module-content"></section>
    </section>
  </main>
  <section id="loginLockoutOverlay" class="login-lockout-overlay" role="alertdialog" aria-modal="true" aria-labelledby="loginLockoutTitle" tabindex="-1" hidden>
    <div class="login-lockout-card">
      <span class="login-lockout-icon" aria-hidden="true">!</span>
      <h2 id="loginLockoutTitle">Sign-in temporarily locked</h2>
      <p>Too many unsuccessful attempts. Please wait before trying again.</p>
      <time id="loginLockoutCountdown" class="login-lockout-timer" aria-live="off"></time>
    </div>
  </section>
  <script nonce="{{ request()->attributes->get('cspNonce') }}">
    (function () {
      document.addEventListener('contextmenu', function (event) {
        event.preventDefault();
      });

      document.addEventListener('keydown', function (event) {
        var key = event.key.toLowerCase();
        var modifier = event.ctrlKey || event.metaKey;
        var zoomKey = ['+', '=', '-', '0'].includes(key) || ['numpadadd', 'numpadsubtract', 'numpad0'].includes(event.code.toLowerCase());

        if (modifier && zoomKey) {
          event.preventDefault();
          event.stopPropagation();
        }
      }, true);

      document.addEventListener('wheel', function (event) {
        if (event.ctrlKey || event.metaKey) event.preventDefault();
      }, { passive: false });

      document.addEventListener('touchmove', function (event) {
        if (event.touches.length > 1) event.preventDefault();
      }, { passive: false });

      ['gesturestart', 'gesturechange'].forEach(function (gesture) {
        document.addEventListener(gesture, function (event) {
          event.preventDefault();
        });
      });
    })();
  </script>
</body>
</html>