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
  padding: 0;
  border: 1px solid var(--line);
  border-radius: 16px;
  background: var(--surface);
  color: var(--ink);
  box-shadow: 0 24px 80px rgb(15 23 42 / 25%);
}
.account-create-dialog::backdrop { background: rgb(15 23 42 / 52%); backdrop-filter: blur(2px); }
.account-create-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  padding: 18px 22px 14px;
  border-bottom: 1px solid var(--line);
  margin: 0;
}
.account-create-header h2 { margin: 0; font-size: 18px; font-weight: 800; color: var(--ink); }
.account-create-dialog .ceo-dialog-form { padding: 18px 22px 22px; }
#ceo-account-info-dialog {
  width: min(640px, calc(100vw - 32px));
  border-radius: 6px;
  border: 1px solid #d2d2d2;
  background: #fff;
}
#ceo-account-info-dialog .account-create-header {
  padding: 20px 26px 8px;
  border-bottom: 0;
}
#ceo-account-info-dialog .account-create-header h2 {
  font-size: 20px;
  font-weight: 700;
}
#ceo-account-info-content {
  padding: 10px 26px 24px;
  display: grid;
  gap: 14px;
}
.ceo-info-value {
  width: 100%;
  padding: 7px 10px;
  border: 1px solid #d1d5db;
  border-bottom-color: #8a8d90;
  border-radius: 2px;
  background: #fafafa;
  color: #151515;
  font-size: 13.5px;
  overflow-wrap: anywhere;
}
#ceo-account-info-dialog .ceo-form-control input {
  width: 100%;
  padding: 7px 10px;
  border: 1px solid #d1d5db;
  border-bottom-color: #8a8d90;
  border-radius: 2px;
  background: #fff;
  color: #151515;
  font-size: 13.5px;
}
#ceo-account-info-dialog .ceo-form-control input:focus {
  outline: none;
  border-bottom: 2px solid #0066cc;
}
.account-profile-banner {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 12px 14px;
  border: 1px solid #d2d2d2;
  border-radius: 4px;
  background: #fafafa;
}
.account-profile-avatar {
  flex: 0 0 64px;
  width: 64px;
  height: 64px;
  border-radius: 50%;
  border: 2px solid #fff;
  box-shadow: 0 2px 8px rgb(15 23 42 / 12%);
  background: var(--soft);
  color: var(--primary);
  display: grid;
  place-items: center;
  font-size: 20px;
  font-weight: 800;
  overflow: hidden;
}
.account-profile-avatar img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}
.account-profile-meta {
  display: grid;
  gap: 3px;
  min-width: 0;
  flex: 1 1 auto;
}
.account-profile-name {
  color: var(--ink);
  font-size: 16px;
  font-weight: 800;
  overflow-wrap: anywhere;
}
.account-profile-sub {
  color: var(--muted);
  font-size: 12.5px;
  overflow-wrap: anywhere;
}
.account-profile-badges {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  margin-top: 4px;
}
.account-profile-pill {
  display: inline-flex;
  align-items: center;
  padding: 2px 9px;
  border-radius: 999px;
  background: #e2e8f0;
  color: var(--ink);
  font-size: 11px;
  font-weight: 800;
}
.account-profile-pill.is-role {
  background: var(--soft);
  color: var(--primary);
}
.account-profile-pill.is-active {
  background: #dcfce7;
  color: #166534;
}
.account-profile-pill.is-pending {
  background: #fef3c7;
  color: #92400e;
}
.account-info-cards {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 10px;
}
.account-info-item {
  display: grid;
  gap: 3px;
  padding: 10px 12px;
  border: 1px solid var(--line);
  border-radius: 10px;
  background: #fff;
}
.account-info-item.full { grid-column: 1 / -1; }
.account-info-item dt {
  color: var(--muted);
  font-size: 11px;
  font-weight: 700;
  letter-spacing: .04em;
  text-transform: uppercase;
}
.account-info-item dd {
  margin: 0;
  color: var(--ink);
  font-size: 13.5px;
  font-weight: 700;
  overflow-wrap: anywhere;
}
.ceo-form-rows {
  display: grid;
  gap: 14px;
}
.ceo-form-row {
  display: grid;
  grid-template-columns: 165px minmax(0, 1fr);
  align-items: center;
  gap: 16px;
}
.ceo-form-row[hidden] { display: none !important; }
.ceo-form-row.is-top { align-items: start; }
.ceo-form-row.is-top > label { padding-top: 8px; }
.ceo-form-row > label {
  display: block;
  margin: 0;
  color: #151515;
  font-size: 12px;
  font-weight: 800;
  letter-spacing: .04em;
  text-transform: uppercase;
}
.ceo-form-control {
  display: grid;
  gap: 6px;
  min-width: 0;
}
#ceo-account-dialog {
  width: min(640px, calc(100vw - 32px));
  border-radius: 6px;
}
#ceo-account-dialog .account-create-header {
  padding: 20px 26px 8px;
  border-bottom: 0;
}
#ceo-account-dialog .account-create-header h2 {
  font-size: 20px;
  font-weight: 700;
}
#ceo-account-dialog .ceo-dialog-form {
  padding: 10px 26px 24px;
}
#ceo-account-dialog .ceo-form-control input,
#ceo-account-dialog .ceo-form-control select {
  width: 100%;
  padding: 7px 10px;
  border: 1px solid #d1d5db;
  border-bottom-color: #8a8d90;
  border-radius: 2px;
  background: #fff;
  color: #151515;
  font-size: 13.5px;
}
#ceo-account-dialog .ceo-form-control input:focus,
#ceo-account-dialog .ceo-form-control select:focus {
  outline: none;
  border-bottom: 2px solid #0066cc;
}
.ceo-password-meter {
  width: 100%;
  height: 4px;
  border-radius: 2px;
  background: #fde68a;
  overflow: hidden;
}
.ceo-password-meter-fill {
  width: 0%;
  height: 100%;
  background: #f59e0b;
  transition: width .2s ease, background-color .2s ease;
}
.ceo-create-actions {
  display: flex;
  align-items: center;
  gap: 14px;
  padding-top: 10px;
}
.ceo-create-submit {
  min-height: 36px;
  padding: 7px 18px;
  border-radius: 4px;
  background: #0066cc;
  border-color: #0066cc;
  color: #fff;
  font-weight: 600;
}
.ceo-create-submit:hover {
  background: #004c99;
  border-color: #004c99;
}
.ceo-create-cancel {
  min-height: 36px;
  padding: 7px 10px;
  border: 0;
  border-radius: 4px;
  background: transparent;
  color: #0066cc;
  font-weight: 600;
}
.ceo-create-cancel:hover {
  background: #eff6ff;
  color: #004c99;
}
@media (max-width: 560px) {
  .ceo-form-row {
    grid-template-columns: 1fr;
    gap: 6px;
  }
  .ceo-form-row.is-top > label { padding-top: 0; }
}
@media (max-width: 520px) {
  .account-info-cards { grid-template-columns: 1fr; }
  .account-profile-banner { align-items: flex-start; }
}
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
        .ceo-rider-fields{display:grid;gap:14px}.ceo-rider-fields[hidden]{display:none}
        .account-grid{display:grid;gap:8px}.account-grid-toolbar,.account-grid-footer{display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap}
        .account-grid-toolbar label{display:flex;align-items:center;gap:8px}.account-grid-toolbar select{width:auto;min-width:76px;padding:5px 8px}
        .account-grid-search{display:flex;align-items:center;gap:8px}.account-grid-search input{width:min(280px,62vw);padding:6px 10px}
        .ceo-create-fab{position:fixed;right:20px;bottom:20px;z-index:80;display:grid;width:52px;height:52px;place-items:center;padding:0;border:0;border-radius:50%;background:var(--primary);color:#fff;cursor:pointer;box-shadow:0 8px 24px rgb(15 23 42 / 28%)}
        .ceo-create-fab:hover,.ceo-create-fab:focus-visible{background:var(--hover);transform:translateY(-2px)}
        .ceo-create-fab:focus-visible{outline:3px solid rgb(29 78 216 / 28%);outline-offset:3px}
        .ceo-create-fab svg{width:26px;height:26px}
        #ceo-content>.card{padding:16px 20px;border:1px solid #f1f5f9;border-radius:6px;background:#fff;box-shadow:0 4px 20px rgb(226 232 240 / 45%),0 1px 4px rgb(241 245 249 / 80%)}
        #ceo-content>.card>h3{margin:0 0 12px}
        .account-grid{display:grid;gap:12px}.account-grid-toolbar,.account-grid-footer{display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap}
        .account-grid-toolbar label{display:flex;align-items:center;gap:8px;color:#151515;font-weight:700}
        .account-grid-toolbar select,.account-grid-search input{padding:6px 10px;border:1px solid #d1d5db;border-bottom-color:#8a8d90;border-radius:2px;background:#fff;color:#151515}
        .account-grid-toolbar select:focus,.account-grid-search input:focus{outline:none;border-bottom:2px solid #0066cc}
        .account-grid-toolbar select{width:auto;min-width:72px}
        .account-grid-search{display:flex;align-items:center;gap:8px}.account-grid-search input{width:min(280px,62vw)}
        .swal-account-card{display:flex;align-items:center;gap:12px;padding:10px 12px;margin:0 auto 12px;border:1px solid #e2e8f0;border-radius:6px;background:#f8fafc;text-align:left}
        .swal-account-avatar{flex:0 0 46px;width:46px;height:46px;border-radius:50%;border:2px solid #fff;box-shadow:0 2px 6px rgb(15 23 42 / 12%);background:#eff6ff;color:#0066cc;display:grid;place-items:center;font-size:15px;font-weight:800;overflow:hidden}
        .swal-account-avatar img{width:100%;height:100%;object-fit:cover;display:block}
        .swal-account-meta{display:grid;gap:2px;min-width:0}
        .swal-account-name{color:#0f172a;font-size:14px;font-weight:800;overflow-wrap:anywhere}
        .swal-account-sub{color:#64748b;font-size:12px;overflow-wrap:anywhere}
        .swal-decision-text{margin:0;color:#475569;font-size:14px}
        .account-name-trigger{color:#2563eb;font-weight:600;cursor:pointer;background:transparent;border:0;padding:0;font:inherit;text-align:left}
        .account-name-trigger:hover,.account-name-trigger:focus-visible{text-decoration:underline;outline:none}
        .account-hover-card{position:fixed;z-index:120;min-width:265px;max-width:340px;padding:12px 14px;border:1px solid #e2e8f0;border-radius:8px;background:#fff;box-shadow:0 12px 32px rgb(15 23 42 / 16%);pointer-events:none}
        .account-hover-card::after{content:'';position:absolute;left:24px;bottom:-6px;width:10px;height:10px;background:#fff;border-right:1px solid #e2e8f0;border-bottom:1px solid #e2e8f0;transform:rotate(45deg)}
        .account-hover-card.is-below::after{bottom:auto;top:-6px;border-right:0;border-bottom:0;border-left:1px solid #e2e8f0;border-top:1px solid #e2e8f0}
        .account-hover-head{display:flex;align-items:center;gap:7px;margin-bottom:10px;font-size:13px;font-weight:800;color:#0f172a}
        .account-hover-icon{display:grid;place-items:center;width:16px;height:16px;border-radius:50%;background:#3b82f6;color:#fff;font-size:10px;font-weight:800;font-style:normal;flex:0 0 auto}
        .account-hover-body{display:flex;align-items:flex-start;gap:12px}
        .account-hover-photo{flex:0 0 68px;width:68px;height:68px;border:1px solid #cbd5e1;border-radius:4px;background:#eff6ff;color:#2563eb;display:grid;place-items:center;font-size:20px;font-weight:800;overflow:hidden}
        .account-hover-photo img{width:100%;height:100%;object-fit:cover;display:block}
        .account-hover-lines{display:grid;gap:2px;min-width:0;font-size:10.5px;line-height:1.4;color:#334155;text-transform:uppercase}
        .account-hover-lines strong{color:#0f172a;font-size:11px;font-weight:800}
        .account-grid .table-wrap{margin:0;border:1px solid #e2e8f0;border-radius:2px;box-shadow:none}
        .account-table{width:100%;min-width:960px;table-layout:fixed;border-collapse:collapse;border-spacing:0;font-size:11px;line-height:1.25;font-variant-numeric:tabular-nums;background:#fff}
        .account-table th{padding:5px 8px;border:1px solid #e2e8f0;background:#f8fafc;color:#151515;font-size:9px;font-weight:800;line-height:1.2;text-align:center;vertical-align:middle;white-space:normal;overflow-wrap:anywhere}
        .account-table td{padding:5px 8px;border:1px solid #e2e8f0;color:#151515;text-align:left;overflow-wrap:anywhere;vertical-align:middle}
        .account-table td:nth-child(1),.account-table td:nth-child(2),.account-table td:nth-child(6),.account-table td:nth-child(7){text-align:center}
        .account-table th:nth-child(1){width:4%}.account-table th:nth-child(2){width:8%}.account-table th:nth-child(3){width:14%}
        .account-table th:nth-child(4){width:15%}.account-table th:nth-child(5){width:17%}.account-table th:nth-child(6){width:8%}
        .account-table th:nth-child(7){width:8%}.account-table th:nth-child(8){width:26%}
        .account-table tbody tr:nth-child(even){background:#fafafa}.account-table tbody tr:hover{background:#f0f7ff}
        .account-table .row-actions{display:inline-flex;flex-wrap:nowrap;gap:4px;padding:0;border:0;background:transparent;max-width:100%}
        .account-table .row-actions .button{min-height:22px;padding:2px 7px;border:0;border-radius:3px;font-size:10px;font-weight:700;line-height:1.2;white-space:nowrap;color:#fff}
        .account-table .row-actions .button-action-info{background:#f59e0b}
        .account-table .row-actions .button-action-info:hover{background:#d97706}
        .account-table .row-actions .button-action-edit{background:#5b8def}
        .account-table .row-actions .button-action-edit:hover{background:#3b71df}
        .account-table .row-actions .button-action-danger{background:#f1556c}
        .account-table .row-actions .button-action-danger:hover{background:#dc3545}
        .account-table .row-actions .button-action-success{background:#10b981}
        .account-table .row-actions .button-action-success:hover{background:#059669}
        .account-pagination .button{min-height:32px;padding:5px 12px;border-radius:4px;border:1px solid #d2d2d2;background:#fff;color:#151515;font-weight:600}
        .account-pagination .button:hover:not(:disabled){background:#f5f5f5}
        .ceo-create-fab{background:#0066cc}
        .ceo-create-fab:hover,.ceo-create-fab:focus-visible{background:#004c99;transform:translateY(-2px)}
        .account-table .ceo-status-form{flex-wrap:wrap;gap:3px}
        .account-table .ceo-status-form select{width:78px;min-width:0;padding:3px 4px;font-size:10px}
        .account-sort{width:100%;padding:0;border:0;background:transparent;color:inherit;font-size:inherit;font-weight:800;letter-spacing:inherit;text-transform:inherit;text-align:center}
        .account-sort:focus-visible,.account-page-button:focus-visible{outline:3px solid rgb(29 78 216 / 28%);outline-offset:3px}
        .account-grid-count{margin:0;color:var(--muted);font-size:13px}.account-pagination{display:flex;align-items:center;gap:6px}.account-pagination .button{min-height:30px;padding:4px 10px}
        #ceo-account-info-dialog{width:min(620px,calc(100vw - 32px));max-height:88vh}.account-info-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px}.account-info-grid label{display:grid;gap:6px}.account-info-grid label.full{grid-column:1/-1}.account-info-grid input{width:100%;padding:9px 10px}.account-info-view{display:grid;grid-template-columns:160px minmax(0,1fr);gap:10px 14px}.account-info-view dt{font-weight:800}.account-info-view dd{margin:0;overflow-wrap:anywhere}@media(max-width:520px){.account-info-grid{grid-template-columns:1fr}.account-info-view{grid-template-columns:120px minmax(0,1fr)}}
        .account-pagination .button:disabled{cursor:not-allowed;opacity:.5}
        @media(max-width:760px){.account-grid-toolbar{align-items:stretch}.account-grid-search{width:100%}.account-grid-search input{width:100%}.account-grid-toolbar label{justify-content:space-between}}
        @media(max-width:760px){#workspace{grid-template-columns:1fr;grid-template-areas:"header" "nav" "main"}.welcome-row{padding:14px 0 8px}.module-content{padding-top:0}.topbar{top:0}.navigation{position:sticky;top:70px;flex-direction:row;max-height:none;overflow-x:auto;overflow-y:hidden;border-right:0;border-bottom:1px solid var(--line);padding:0 0 12px;background:var(--canvas)}.navigation-link{flex:0 0 auto}}
    </style>
<style>.navigation-link::first-letter { font-size: 16px; font-weight: 800; } .welcome-row h1 { font-size: 17px; letter-spacing: -.02em; text-transform: uppercase; } .welcome-row h1::first-letter { font-size: 1.15em; }</style><style>.ceo-eye-toggle .eye-open,.ceo-eye-toggle .eye-pupil{opacity:0;transform:scaleY(.1);transform-box:fill-box;transform-origin:center;transition:opacity .18s ease,transform .18s ease}.ceo-eye-toggle .eye-closed{opacity:1;transition:opacity .18s ease}.ceo-eye-toggle:hover .eye-open,.ceo-eye-toggle:hover .eye-pupil,.ceo-eye-toggle:focus-visible .eye-open,.ceo-eye-toggle:focus-visible .eye-pupil,.ceo-eye-toggle:active .eye-open,.ceo-eye-toggle:active .eye-pupil{opacity:1;transform:scaleY(1)}.ceo-eye-toggle:hover .eye-closed,.ceo-eye-toggle:focus-visible .eye-closed,.ceo-eye-toggle:active .eye-closed{opacity:0}</style><style>.ceo-nav-layout-switch{display:inline-flex;align-items:center;gap:4px}.ceo-nav-layout-switch button{display:grid;place-items:center;min-width:30px;height:30px;padding:0 6px;border:1px solid var(--line);border-radius:8px;background:var(--surface);color:var(--muted);font-size:13px;font-weight:800;line-height:1;cursor:pointer}.ceo-nav-layout-switch button[aria-pressed="true"]{border-color:var(--primary);background:var(--soft);color:var(--primary)}.ceo-nav-layout-switch button:focus-visible{outline:3px solid rgb(29 78 216 / 28%);outline-offset:2px}.topbar.has-ceo-header-navigation{flex-wrap:wrap;gap:8px 12px;padding-bottom:0}.topbar .navigation.ceo-header-navigation{order:3;flex:1 0 100%;display:flex;flex-direction:row;align-items:center;gap:6px;position:static;top:auto;max-width:none;max-height:none;overflow-x:auto;overflow-y:hidden;padding:0 0 10px;border-right:0;border-bottom:1px solid var(--line);background:transparent}.topbar .ceo-header-navigation .navigation-link{flex:0 0 auto}@media(max-width:760px){.topbar.has-ceo-header-navigation{gap:8px 6px}.topbar .navigation.ceo-header-navigation{width:100%;flex-basis:100%}.ceo-nav-layout-switch{gap:2px}.ceo-nav-layout-switch button{min-width:26px;height:28px;padding:0 5px}}</style><style>@media(max-width:760px){.topbar{flex-wrap:wrap;gap:8px 0;padding:8px 0}.topbar .brand{flex:0 0 100%}.topbar .account-area{width:100%;justify-content:flex-end;gap:6px;flex-wrap:wrap}}</style><style>.topbar.has-ceo-header-navigation{flex-wrap:nowrap;align-items:center;gap:12px;min-height:76px;padding:0;background:#0b1f4d;border-bottom-color:#0b1f4d}.topbar.has-ceo-header-navigation .brand{flex:0 0 auto;gap:8px;color:#fff;letter-spacing:0}.topbar.has-ceo-header-navigation .brand small{color:#cbd5e1}.topbar.has-ceo-header-navigation .brand-mark{width:32px;height:32px;border-radius:6px;background:#2563eb;color:#fff}.topbar .navigation.ceo-header-navigation{order:1;align-self:center;align-items:center;flex:1 1 auto;width:auto;min-width:0;justify-content:flex-start;gap:4px;overflow-x:auto;padding:0;border:0;background:transparent}.topbar.has-ceo-header-navigation .account-area{order:2;flex:0 0 auto;margin-left:auto;gap:8px;color:#dbeafe;font-size:12px;white-space:nowrap}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link{padding:5px 7px;border:0;border-radius:4px;background:transparent;color:#e2e8f0;font-size:11px;font-weight:700;white-space:nowrap}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:hover,.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:focus-visible{background:rgb(255 255 255 / 12%);color:#fff}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link.active{border-radius:0;background:transparent;color:#fff;box-shadow:inset 0 -2px #60a5fa}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{gap:3px}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{min-width:28px;height:28px;border-color:rgb(255 255 255 / 25%);background:transparent;color:#f8fafc}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border-color:#2563eb;background:#2563eb;color:#fff}.topbar.has-ceo-header-navigation .button-quiet{min-height:32px;padding:5px 10px;border-color:rgb(255 255 255 / 28%);background:transparent;color:#fff}.topbar.has-ceo-header-navigation .button-quiet:hover{border-color:#2563eb;background:#2563eb;color:#fff}@media(max-width:760px){.topbar.has-ceo-header-navigation{flex-wrap:wrap;gap:8px 0;min-height:0;padding:8px 0 0}.topbar.has-ceo-header-navigation .brand{order:0;flex:0 0 100%;padding:0 12px}.topbar.has-ceo-header-navigation .account-area{order:2;width:100%;flex:0 0 100%;justify-content:flex-end;flex-wrap:wrap;padding:0 12px}.topbar .navigation.ceo-header-navigation{order:3;width:100%;flex:0 0 100%;padding:0 12px 8px;border-bottom:1px solid rgb(255 255 255 / 18%)}}</style><style>.topbar.has-ceo-header-navigation .account-area{gap:10px}.topbar.has-ceo-header-navigation .account-area #ceo-user{color:#dbeafe;font-size:12px;line-height:1}.topbar.has-ceo-header-navigation .account-area .badge{padding:6px 10px;background:#dbeafe;color:#1e40af;line-height:1}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{gap:2px;padding:3px;border:1px solid rgb(255 255 255 / 20%);border-radius:9px;background:rgb(255 255 255 / 8%)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{width:30px;min-width:30px;height:28px;padding:0;border:0;border-radius:6px;background:transparent;color:#dbeafe;transition:background .15s ease,color .15s ease}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:hover{background:rgb(255 255 255 / 12%);color:#fff}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border:1px solid rgb(255 255 255 / 58%);background:transparent;color:#fff;box-shadow:none}.topbar.has-ceo-header-navigation .button-quiet{min-height:34px;padding:6px 12px;border-radius:8px;font-size:12px;font-weight:700;white-space:nowrap}.topbar.has-ceo-header-navigation .button-quiet:focus-visible,.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:focus-visible{outline:2px solid #93c5fd;outline-offset:2px}@media(max-width:760px){.topbar.has-ceo-header-navigation .account-area{gap:7px}}</style><style>.topbar.has-ceo-header-navigation{background:#fff;border-bottom-color:var(--line);color:var(--ink)}.topbar.has-ceo-header-navigation .brand{color:var(--ink)}.topbar.has-ceo-header-navigation .brand small{color:var(--muted)}.topbar.has-ceo-header-navigation .account-area,.topbar.has-ceo-header-navigation .account-area #ceo-user{color:var(--muted)}.topbar.has-ceo-header-navigation .account-area .badge{background:var(--soft);color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link{background:transparent;color:var(--ink)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:hover,.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:focus-visible{background:var(--canvas);color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link.active{border-radius:0;background:transparent;color:var(--primary);box-shadow:inset 0 -2px var(--primary)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch{border-color:var(--line);background:var(--canvas)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button{border-color:transparent;background:transparent;color:var(--muted)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:hover{background:#e8efff;color:var(--primary)}.topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"]{border:1px solid var(--primary);background:transparent;color:var(--primary);box-shadow:none}.topbar.has-ceo-header-navigation .button-quiet{border-color:var(--line);background:#fff;color:var(--ink)}.topbar.has-ceo-header-navigation .button-quiet:hover{border-color:var(--primary);background:var(--soft);color:var(--primary)}.topbar .navigation.ceo-header-navigation{border-bottom-color:var(--line)}@media(max-width:760px){.topbar .navigation.ceo-header-navigation{border-bottom-color:var(--line)}}</style><style>.topbar.has-ceo-header-navigation{gap:20px}.topbar.has-ceo-header-navigation .brand{gap:12px}.topbar .navigation.ceo-header-navigation{gap:12px}.topbar.has-ceo-header-navigation .account-area{gap:12px}@media(max-width:760px){.topbar.has-ceo-header-navigation{gap:8px 0}.topbar .navigation.ceo-header-navigation{gap:8px}.topbar.has-ceo-header-navigation .account-area{gap:7px}}</style><style>body.ceo-nav-in-header #workspace{grid-template-columns:178px minmax(0,1fr);grid-template-areas:"header main" "nav main";grid-template-rows:auto 1fr;column-gap:22px}.ceo-nav-placeholder{grid-area:nav;min-width:0}@media(max-width:760px){body.ceo-nav-in-header #workspace{grid-template-columns:1fr;grid-template-areas:"header" "main";column-gap:0}.ceo-nav-placeholder{display:none}}</style><style>.ceo-confirm-dialog{width:min(380px,calc(100vw - 32px));max-width:none;padding:22px;border:1px solid var(--line);border-radius:12px;background:var(--surface);color:var(--ink);box-shadow:0 24px 80px rgb(15 23 42 / 25%)}.ceo-confirm-dialog::backdrop{background:rgb(15 23 42 / 48%)}.ceo-confirm-dialog h2{margin:0 0 8px;font-size:18px}.ceo-confirm-dialog p{margin:0 0 18px;color:var(--muted);font-size:14px}.ceo-confirm-actions{display:flex;justify-content:flex-end;gap:8px}.ceo-confirm-actions .button{min-width:72px}</style><style>.topbar.has-ceo-header-navigation .brand,.topbar.has-ceo-header-navigation .brand>span,.topbar.has-ceo-header-navigation .account-area,.topbar.has-ceo-header-navigation .account-area>*,.topbar.has-ceo-header-navigation #ceo-user,.topbar.has-ceo-header-navigation .badge,.topbar.has-ceo-header-navigation .ceo-nav-layout-switch,.topbar.has-ceo-header-navigation #ceo-sign-out{flex-shrink:0}.topbar.has-ceo-header-navigation .brand,.topbar.has-ceo-header-navigation #ceo-user,.topbar.has-ceo-header-navigation #ceo-sign-out{white-space:nowrap}.topbar.has-ceo-header-navigation #ceo-sign-out{min-width:78px}.topbar .navigation.ceo-header-navigation{flex:1 1 0%;min-width:0;overflow-x:auto}</style><style>.topbar.has-ceo-header-navigation .brand{flex:0 0 auto;min-width:max-content;gap:12px;letter-spacing:.04em}.topbar.has-ceo-header-navigation .brand-mark{flex:0 0 40px;width:40px;height:40px;border-radius:12px}.topbar.has-ceo-header-navigation .brand>span:not(.brand-mark){flex:0 0 auto;white-space:nowrap}.topbar.has-ceo-header-navigation .account-area{flex:0 0 auto;gap:14px;font-size:14px}.topbar.has-ceo-header-navigation #ceo-user{font-size:14px}.topbar.has-ceo-header-navigation .badge{padding:8px 13px;font-size:12px}.topbar.has-ceo-header-navigation #ceo-sign-out{flex:0 0 auto;min-width:0;min-height:40px;padding:9px 14px;border-radius:9px;font-size:14px;line-height:normal}@media(max-width:760px){.topbar.has-ceo-header-navigation .brand{flex:0 0 100%;min-width:0}.topbar.has-ceo-header-navigation .account-area{flex:0 0 100%;width:100%;min-width:0;gap:7px}}</style><style>@media(min-width:761px){.topbar.has-ceo-header-navigation{display:grid;grid-template-columns:max-content minmax(0,1fr) max-content;grid-template-areas:"brand navigation account";align-items:center;gap:0 20px}.topbar.has-ceo-header-navigation .brand{grid-area:brand}.topbar .navigation.ceo-header-navigation{grid-area:navigation;order:0;justify-self:stretch;flex:none;width:100%;min-width:0}.topbar.has-ceo-header-navigation .account-area{grid-area:account;order:0;justify-self:end;flex:0 0 max-content;width:max-content;margin-left:0}}</style></head>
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
    <div class="account-create-header"><h2 id="ceo-account-title">Create new account</h2><button class="dialog-close" id="ceo-close-account" type="button" aria-label="Close dialog">&times;</button></div>
    <form id="ceo-account-form" class="ceo-dialog-form">
        <div class="ceo-form-rows">
            <div class="ceo-form-row">
                <label for="ceo-role">Account type</label>
                <div class="ceo-form-control"><select id="ceo-role" name="role" required><option value="AXMA">AXMA</option><option value="AEX">AEX</option><option value="NAV">NAV</option><option value="BCS">BCS Admin</option><option value="BNK">BNK Admin</option><option value="CLP">Rider</option><option value="CLB">Commuter</option></select></div>
            </div>
            <div class="ceo-form-row" id="ceo-unit-field" hidden>
                <label for="ceo-unit">Referral (optional)</label>
                <div class="ceo-form-control"><select id="ceo-unit" name="referral_user_id" disabled><option value="">No referral selected</option></select></div>
            </div>
            <div class="ceo-form-row">
                <label for="ceo-first-name">First name</label>
                <div class="ceo-form-control"><input id="ceo-first-name" name="first_name" maxlength="80" required></div>
            </div>
            <div class="ceo-form-row">
                <label for="ceo-last-name">Last name</label>
                <div class="ceo-form-control"><input id="ceo-last-name" name="last_name" maxlength="80" required></div>
            </div>
            <div class="ceo-form-row">
                <label for="ceo-username">User name</label>
                <div class="ceo-form-control"><input id="ceo-username" name="username" type="text" minlength="3" maxlength="32" pattern="[A-Za-z][A-Za-z0-9._-]{2,31}" autocomplete="username" placeholder="e.g. juan.delacruz" required></div>
            </div>
            <div class="ceo-form-row">
                <label for="ceo-phone">Mobile number</label>
                <div class="ceo-form-control"><input id="ceo-phone" name="phone" type="tel" inputmode="numeric" pattern="[0-9]{4}\s?[0-9]{3}\s?[0-9]{4}" maxlength="13" placeholder="09XX XXX XXXX"></div>
            </div>
            <div class="ceo-form-row">
                <label for="ceo-address">Address</label>
                <div class="ceo-form-control"><input id="ceo-address" name="address" maxlength="255" placeholder="Street, barangay, city"></div>
            </div>
            <div class="ceo-form-row is-top">
                <label for="ceo-password">Password</label>
                <div class="ceo-form-control">
                    <input id="ceo-password" name="password" type="password" minlength="6" maxlength="200" required>
                    <div class="ceo-password-meter" aria-hidden="true"><div class="ceo-password-meter-fill" id="ceo-password-meter-fill"></div></div>
                </div>
            </div>
            <div class="ceo-form-row is-top">
                <label for="ceo-password-confirm">Confirm password</label>
                <div class="ceo-form-control">
                    <input id="ceo-password-confirm" name="password_confirm" type="password" minlength="6" maxlength="200" required>
                    <div class="ceo-password-meter" aria-hidden="true"><div class="ceo-password-meter-fill" id="ceo-confirm-meter-fill"></div></div>
                </div>
            </div>
            <div class="ceo-rider-fields" id="ceo-rider-fields" hidden>
                <div class="ceo-form-row"><label for="ceo-photo">Profile photo (optional)</label><div class="ceo-form-control"><input id="ceo-photo" name="photo" type="file" accept="image/jpeg,image/png,image/webp" disabled></div></div>
                <div class="ceo-form-row"><label for="ceo-birthdate">Birthdate (optional)</label><div class="ceo-form-control"><input id="ceo-birthdate" name="birthdate" type="date" disabled></div></div>
                <div class="ceo-form-row"><label for="ceo-vehicle-type">Vehicle type (optional)</label><div class="ceo-form-control"><select id="ceo-vehicle-type" name="vehicle_type" disabled><option value="">Choose a vehicle type</option></select></div></div>
                <div class="ceo-form-row"><label for="ceo-vehicle-make">Vehicle brand</label><div class="ceo-form-control"><input id="ceo-vehicle-make" name="vehicle_make" maxlength="80" disabled></div></div>
                <div class="ceo-form-row"><label for="ceo-vehicle-model">Vehicle model</label><div class="ceo-form-control"><input id="ceo-vehicle-model" name="vehicle_model" maxlength="80" disabled></div></div>
                <div class="ceo-form-row"><label for="ceo-year-model">Year model</label><div class="ceo-form-control"><input id="ceo-year-model" name="year_model" type="number" min="1900" max="2100" disabled></div></div>
                <div class="ceo-form-row"><label for="ceo-plate-number">Plate number</label><div class="ceo-form-control"><input id="ceo-plate-number" name="plate_number" maxlength="32" disabled></div></div>
                <div class="ceo-form-row"><label for="ceo-reg-valid">Registration valid until</label><div class="ceo-form-control"><input id="ceo-reg-valid" name="registration_valid_until" type="date" disabled></div></div>
                <div class="ceo-form-row"><label for="ceo-license">Driver license number</label><div class="ceo-form-control"><input id="ceo-license" name="drivers_license_number" maxlength="80" disabled></div></div>
                <div class="ceo-form-row"><label for="ceo-serial">Vehicle serial number</label><div class="ceo-form-control"><input id="ceo-serial" name="serial_number" maxlength="80" disabled></div></div>
            </div>
            <div class="ceo-create-actions">
                <button class="button ceo-create-submit" type="submit">Create</button>
                <button class="button ceo-create-cancel" id="ceo-cancel-account" type="button">Cancel</button>
            </div>
        </div>
    </form>
</dialog>
<dialog class="account-create-dialog" id="ceo-account-info-dialog" aria-labelledby="ceo-account-info-title">
    <div class="account-create-header"><h2 id="ceo-account-info-title">Account information</h2><button class="dialog-close" id="ceo-close-account-info" type="button" aria-label="Close dialog">&times;</button></div>
    <div id="ceo-account-info-content"></div>
</dialog>
<div class="ceo-toast" id="ceo-toast" role="status" hidden></div>
<div class="account-hover-card" id="ceo-account-hover-card" role="tooltip" hidden></div>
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
 function showMessage(message,isError=false){
  if(typeof Swal!=='undefined'){
   Swal.fire({target:document.querySelector('dialog[open]')||document.body,icon:isError?'error':'success',title:isError?'Error':'Success',text:String(message||''),confirmButtonColor:'#1d4ed8'});
   return;
  }
  toast.textContent=message;toast.classList.toggle('error',isError);toast.hidden=false;clearTimeout(toastTimer);toastTimer=setTimeout(()=>{toast.hidden=true},6000)
 }
 async function request(path,options={}){const headers=new Headers(options.headers||{});headers.set('Accept','application/json');if(token)headers.set('Authorization',`Bearer ${token}`);if(options.body&&!(options.body instanceof FormData)){headers.set('Content-Type','application/json');options.body=JSON.stringify(options.body)}const response=await fetch(new URL(path,apiRoot),{...options,headers});let result;try{result=await response.json()}catch{throw new Error(`Unreadable server response (${response.status}).`)}if(!response.ok)throw new Error(result.message||result.error||`Request failed (${response.status}).`);return result}
 function element(tag,text,className){const node=document.createElement(tag);if(text!==undefined&&text!==null)node.textContent=String(text);if(className)node.className=className;return node}
 function table(headers,rows){const wrap=element('div',undefined,'table-wrap'), t=document.createElement('table'), thead=document.createElement('thead'), tr=document.createElement('tr');headers.forEach(h=>tr.append(element('th',h)));thead.append(tr);const tbody=document.createElement('tbody');if(!rows.length){const r=document.createElement('tr'),c=element('td','No records found.');c.colSpan=headers.length;r.append(c);tbody.append(r)}else rows.forEach(values=>{const r=document.createElement('tr');values.forEach(v=>{const c=document.createElement('td');if(v instanceof Node)c.append(v); else c.textContent=v===null||v===undefined||v===''?'—':String(v);r.append(c)});tbody.append(r)});t.append(thead,tbody);wrap.append(t);return wrap}
 function card(title,body){const s=element('section',undefined,'card');s.append(element('h3',title));if(body)s.append(body);return s}
 function actionButton(label,callback,className='button button-soft'){const b=element('button',label,className);b.type='button';b.addEventListener('click',async()=>{b.disabled=true;try{await callback()}catch(e){showMessage(e.message,true)}finally{b.disabled=false}});return b}
 function resolvePhotoUrl(photoPath){
  if(!photoPath||typeof photoPath!=='string')return null;
  if(photoPath.startsWith('http://')||photoPath.startsWith('https://')||photoPath.startsWith('/'))return photoPath;
  return photoPath.startsWith('uploads/')?`/api/${photoPath}`:`/${photoPath}`;
 }
 function accountProfileBanner(account){
  const banner=element('div',undefined,'account-profile-banner');
  const avatar=element('div',undefined,'account-profile-avatar');
  const fullName=[account.first_name,account.middle_name,account.last_name].filter(Boolean).join(' ')||'Unknown account';
  const initials=[account.first_name,account.last_name].filter(Boolean).map(p=>p.trim().charAt(0).toUpperCase()).join('')||'U';
  const photoUrl=resolvePhotoUrl(account.photo_path);
  const setInitials=()=>{avatar.replaceChildren(document.createTextNode(initials))};
  if(photoUrl){
   const img=document.createElement('img');
   img.src=photoUrl;
   img.alt=`${fullName} profile photo`;
   img.addEventListener('error',setInitials,{once:true});
   avatar.append(img);
  }else{
   setInitials();
  }
  const meta=element('div',undefined,'account-profile-meta');
  const identityLine=account.username?`@${account.username}`:(account.email||'—');
  meta.append(
   element('div',fullName,'account-profile-name'),
   element('div',`ID ${String(account.id).padStart(4,'0')} · ${identityLine}`,'account-profile-sub')
  );
  const badges=element('div',undefined,'account-profile-badges');
  const roleLabel=account.role==='CLP'?'Rider':account.role==='CLB'?'Commuter':(account.role||'—');
  badges.append(element('span',roleLabel,'account-profile-pill is-role'));
  if(account.status){
   const statusClass=account.status==='Active'?' is-active':account.status==='Pending'?' is-pending':'';
   badges.append(element('span',account.status,`account-profile-pill${statusClass}`));
  }
  meta.append(badges);
  banner.append(avatar,meta);
  return banner;
 }
 const hoverCard=document.getElementById('ceo-account-hover-card');
 function renderSwalAccountDecision(account,messageText){
  const container=Swal.getHtmlContainer();
  if(!container)return;
  const fullName=[account.first_name,account.middle_name,account.last_name].filter(Boolean).join(' ')||'Unknown account';
  const initials=[account.first_name,account.last_name].filter(Boolean).map(p=>p.trim().charAt(0).toUpperCase()).join('')||'U';
  const card=element('div',undefined,'swal-account-card');
  const avatar=element('div',undefined,'swal-account-avatar');
  const setInitials=()=>avatar.replaceChildren(document.createTextNode(initials));
  const photoUrl=resolvePhotoUrl(account.photo_path);
  if(photoUrl){
   const img=document.createElement('img');
   img.src=photoUrl;
   img.alt=`${fullName} profile photo`;
   img.addEventListener('error',setInitials,{once:true});
   avatar.append(img);
  }else{
   setInitials();
  }
  const meta=element('div',undefined,'swal-account-meta');
  const identity=account.username?`@${account.username}`:(account.email||'—');
  meta.append(
   element('div',fullName,'swal-account-name'),
   element('div',`ID ${String(account.id).padStart(4,'0')} · ${identity}`,'swal-account-sub')
  );
  card.append(avatar,meta);
  container.replaceChildren(card,element('p',messageText,'swal-decision-text'));
 }
 function calcAge(birthdate){
  if(!birthdate||typeof birthdate!=='string')return null;
  const d=new Date(birthdate);
  if(Number.isNaN(d.getTime()))return null;
  const now=new Date();
  let age=now.getFullYear()-d.getFullYear();
  const m=now.getMonth()-d.getMonth();
  if(m<0||(m===0&&now.getDate()<d.getDate()))age--;
  return age>=0&&age<150?age:null;
 }
 function showAccountHover(account,target){
  if(!hoverCard)return;
  const fullName=[account.first_name,account.middle_name,account.last_name].filter(Boolean).join(' ')||'Unknown account';
  const initials=[account.first_name,account.last_name].filter(Boolean).map(p=>p.trim().charAt(0).toUpperCase()).join('')||'U';
  const roleLabel=account.role==='CLP'?'Rider':account.role==='CLB'?'Commuter':(account.role||'—');
  const age=calcAge(account.birthdate);
  const roleLine=age!==null?`${age}, ${roleLabel}`:roleLabel;

  const head=element('div',undefined,'account-hover-head');
  head.append(element('i','i','account-hover-icon'),element('span','Account Information!'));

  const body=element('div',undefined,'account-hover-body');
  const photoBox=element('div',undefined,'account-hover-photo');
  const photoUrl=resolvePhotoUrl(account.photo_path);
  const setInitials=()=>photoBox.replaceChildren(document.createTextNode(initials));
  if(photoUrl){
   const img=document.createElement('img');
   img.src=photoUrl;
   img.alt=`${fullName} photo`;
   img.addEventListener('error',setInitials,{once:true});
   photoBox.append(img);
  }else{
   setInitials();
  }

  const lines=element('div',undefined,'account-hover-lines');
  lines.append(
   element('strong',fullName),
   element('span',roleLine),
   element('span',account.address||'—'),
   element('span',account.phone||'—')
  );
  body.append(photoBox,lines);
  hoverCard.replaceChildren(head,body);
  hoverCard.hidden=false;

  const rect=target.getBoundingClientRect();
  const cardRect=hoverCard.getBoundingClientRect();
  let top=rect.top-cardRect.height-10;
  let isBelow=false;
  if(top<8){
   top=rect.bottom+10;
   isBelow=true;
  }
  const left=Math.max(8,Math.min(window.innerWidth-cardRect.width-8,rect.left));
  hoverCard.classList.toggle('is-below',isBelow);
  hoverCard.style.top=`${top}px`;
  hoverCard.style.left=`${left}px`;
 }
 function hideAccountHover(){if(hoverCard)hoverCard.hidden=true}
 window.addEventListener('scroll',hideAccountHover,{passive:true});
 function viewAccountInfo(account){
  document.getElementById('ceo-account-info-title').textContent='Account information';
  const isRider=String(account.role||'').trim().toUpperCase()==='CLP'||Boolean(account.rider_approved);
  const fields=[['Mobile number',account.phone||'—'],['Birthdate',account.birthdate||'—']];
  if(isRider){
   const ref=account.parent_user_id?accountData.find(a=>Number(a.id)===Number(account.parent_user_id)&&(String(a.role||'').trim().toUpperCase()==='CLP'||Boolean(a.rider_approved))):null;
   const refLabel=ref?`${[ref.first_name,ref.last_name].filter(Boolean).join(' ')} (${ref.username?`@${ref.username}`:String(ref.id).padStart(4,'0')})`:'—';
   fields.push(['Referral',refLabel]);
  }
  fields.push(['Address',account.address||'—'],['Login PIN',account.login_pin||'—'],['Debit PIN',account.debit_pin||'—']);
  const rows=element('div',undefined,'ceo-form-rows');
  fields.forEach(([label,value])=>{
   const row=element('div',undefined,'ceo-form-row');
   const lbl=element('label',label);
   const ctrl=element('div',undefined,'ceo-form-control');
   ctrl.append(element('div',value,'ceo-info-value'));
   row.append(lbl,ctrl);
   rows.append(row);
  });
  const actions=element('div',undefined,'ceo-create-actions');
  const closeBtn=element('button','Close','button ceo-create-submit');
  closeBtn.type='button';
  closeBtn.addEventListener('click',()=>accountInfoDialog.close());
  actions.append(closeBtn);
  rows.append(actions);
  accountInfoContent.replaceChildren(accountProfileBanner(account),rows);
  accountInfoDialog.showModal();
 }
 function formatMobileInput(value){
  const digits=String(value||'').replace(/\D/g,'').slice(0,11);
  if(digits.length<=4)return digits;
  if(digits.length<=7)return `${digits.slice(0,4)} ${digits.slice(4)}`;
  return `${digits.slice(0,4)} ${digits.slice(4,7)} ${digits.slice(7)}`;
 }
 function updatePasswordMeterPair(passInput,confirmInput,passFill,confirmFill){
  const val=passInput.value||'';
  const confirmVal=confirmInput.value||'';
  const matches=val.length>0&&confirmVal===val;
  let score=0;
  if(val.length>=6)score++;
  if(val.length>=10)score++;
  if(/[a-z]/.test(val)&&/[A-Z]/.test(val))score++;
  if(/\d/.test(val))score++;
  if(/[^A-Za-z0-9]/.test(val))score++;
  const pct=val.length?Math.min(100,Math.max(15,score*20)):0;
  passFill.style.width=matches?'100%':`${pct}%`;
  passFill.style.backgroundColor=matches?'#10b981':(score<=1?'#ef4444':score<=3?'#f59e0b':'#10b981');
  if(!confirmVal.length){
   confirmFill.style.width='0%';
  }else if(matches){
   confirmFill.style.width='100%';
   confirmFill.style.backgroundColor='#10b981';
  }else{
   confirmFill.style.width='100%';
   confirmFill.style.backgroundColor='#ef4444';
  }
 }
 function editAccount(account){
  document.getElementById('ceo-account-info-title').textContent='Edit account';
  accountInfoDialog.queryContent=account;
  const formElement=document.createElement('form'),rows=element('div',undefined,'ceo-form-rows');
  const field=(label,name,value,type='text')=>{
   const row=element('div',undefined,'ceo-form-row');
   const id=`ceo-edit-${name}`;
   const lbl=element('label',label);lbl.setAttribute('for',id);
   const ctrl=element('div',undefined,'ceo-form-control');
   const input=document.createElement('input');input.id=id;input.name=name;input.type=type;input.value=value||'';input.required=name==='first_name'||name==='last_name'||name==='email';
   if(name==='username'){
    input.minLength=3;
    input.maxLength=32;
    input.pattern='[A-Za-z][A-Za-z0-9._-]{2,31}';
    input.placeholder='e.g. juan.delacruz';
   }
   if(name==='phone'){
    input.inputMode='numeric';
    input.pattern='[0-9]{4}\\s?[0-9]{3}\\s?[0-9]{4}';
    input.maxLength=13;
    input.placeholder='09XX XXX XXXX';
    input.value=formatMobileInput(value);
    input.addEventListener('input',()=>{input.value=formatMobileInput(input.value)});
   }
   ctrl.append(input);row.append(lbl,ctrl);return row;
  };
  const passRow=field('Password (optional)','password','','password');
  passRow.classList.add('is-top');
  const passInput=passRow.querySelector('input');
  passInput.minLength=6;passInput.maxLength=200;passInput.placeholder='Leave blank to keep current';
  const passMeter=element('div',undefined,'ceo-password-meter');
  const passFill=element('div',undefined,'ceo-password-meter-fill');
  passMeter.append(passFill);
  passRow.querySelector('.ceo-form-control').append(passMeter);

  const confirmRow=field('Confirm password','password_confirm','','password');
  confirmRow.classList.add('is-top');
  const confirmInput=confirmRow.querySelector('input');
  confirmInput.minLength=6;confirmInput.maxLength=200;confirmInput.placeholder='Confirm new password';
  const confirmMeter=element('div',undefined,'ceo-password-meter');
  const confirmFill=element('div',undefined,'ceo-password-meter-fill');
  confirmMeter.append(confirmFill);
  confirmRow.querySelector('.ceo-form-control').append(confirmMeter);

  const syncEditMeters=()=>updatePasswordMeterPair(passInput,confirmInput,passFill,confirmFill);
  passInput.addEventListener('input',syncEditMeters);
  confirmInput.addEventListener('input',syncEditMeters);

  rows.append(field('Username','username',account.username||''),field('Email','email',account.email,'email'),field('Mobile number','phone',account.phone,'tel'),field('First name','first_name',account.first_name),field('Last name','last_name',account.last_name),field('Birthdate','birthdate',account.birthdate,'date'),field('Address','address',account.address),passRow,confirmRow);
  const actions=element('div',undefined,'ceo-create-actions');
  const save=element('button','Save changes','button ceo-create-submit');save.type='submit';
  const cancel=element('button','Cancel','button ceo-create-cancel');cancel.type='button';
  cancel.addEventListener('click',()=>accountInfoDialog.close());
  actions.append(save,cancel);rows.append(actions);formElement.append(rows);
  formElement.addEventListener('submit',async event=>{
   event.preventDefault();
   const data=new FormData(formElement);
   const phoneVal=String(data.get('phone')||'').replace(/\D/g,'');
   if(phoneVal&&!/^\d{11}$/.test(phoneVal)){showMessage('Mobile number must contain exactly 11 digits.',true);return}
   const newPass=String(data.get('password')||'');
   const confirmPass=String(data.get('password_confirm')||'');
   if(newPass||confirmPass){
    if(newPass.length<6||newPass.length>200){showMessage('Password must contain between 6 and 200 characters.',true);return}
    if(newPass!==confirmPass){showMessage('Passwords do not match.',true);return}
   }
   const body={user_id:Number(account.id),username:String(data.get('username')||'').trim(),email:String(data.get('email')||''),phone:phoneVal,first_name:String(data.get('first_name')||''),middle_name:account.middle_name||'',last_name:String(data.get('last_name')||''),birthdate:String(data.get('birthdate')||''),address:String(data.get('address')||'')};
   if(newPass)body.password=newPass;
   save.disabled=true;
   try{await request('admin/accounts/update.php',{method:'POST',body});accountInfoDialog.close();showMessage('Account information updated.');window.dispatchEvent(new CustomEvent('ibs:profile-updated'));await load()}catch(error){showMessage(error.message,true)}finally{save.disabled=false}
  });
  accountInfoContent.replaceChildren(accountProfileBanner(account),formElement);accountInfoDialog.showModal();
 }
 function accountValue(account,key){switch(key){case'id':return Number(account.id);case'name':return`${account.first_name||''} ${account.last_name||''}`.trim();case'username':return account.username||account.email||'';case'address':return account.address||'';case'login_pin':return account.login_pin||'';case'debit_pin':return account.debit_pin||'';default:return account.created_at||''}}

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
  const haystack=fuzzyNormalize([String(account.id).padStart(4,'0'),account.id,firstLast,lastFirst,account.username,account.email,account.address,account.login_pin,account.debit_pin].filter(v=>v!==null&&v!==undefined&&v!=='').join(' '));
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
  const searchWrap=element('label','Search:','account-grid-search'),search=document.createElement('input');search.type='search';search.placeholder='Name, username, ID or PIN';search.value=accountSearch;search.setAttribute('aria-label','Search accounts');search.addEventListener('input',()=>{accountSearch=search.value;accountPage=1;const cursor=search.selectionStart;refreshAccountGrid(true,cursor)});searchWrap.append(search);toolbar.append(sizeLabel,searchWrap);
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
  const headers=[['No.',null],['Account ID','id'],['Account name','name'],['Username','username'],['Address','address'],['Login PIN','login_pin'],['Debit PIN','debit_pin'],['Actions',null]];
  const head=document.createElement('thead'),headRow=document.createElement('tr');
  headers.forEach(([label,key])=>{const th=document.createElement('th');if(key){const button=element('button',`${label}${activeSortKey===key?(accountSort.direction==='asc'?' ▲':' ▼'):''}`,'account-sort');button.type='button';button.setAttribute('aria-label',`Sort by ${label}`);th.setAttribute('aria-sort',activeSortKey===key?(accountSort.direction==='asc'?'ascending':'descending'):'none');button.addEventListener('click',()=>{accountSort=accountSort.key===key&&accountSort.chosen?{key,direction:accountSort.direction==='asc'?'desc':'asc',chosen:true}:{key,direction:'asc',chosen:true};refreshAccountGrid()});th.append(button)}else th.textContent=label;headRow.append(th)});head.append(headRow);
  const body=document.createElement('tbody');
  if(!visible.length){const row=document.createElement('tr'),cell=element('td',query?'No accounts match your search.':'No accounts found.');cell.colSpan=headers.length;row.append(cell);body.append(row)}
  visible.forEach((account,index)=>{
   const row=document.createElement('tr');
   const actions=element('div',undefined,'row-actions');
   actions.append(actionButton('View Info',()=>viewAccountInfo(account),'button button-action-info'));
   actions.append(actionButton('Reset PIN',async()=>{
    const choice=await Swal.fire({
     title:'Reset PIN',
     html:' ',
     icon:'question',
     showDenyButton:true,
     showCancelButton:true,
     confirmButtonText:'Login PIN',
     denyButtonText:'Debit PIN',
     cancelButtonText:'Cancel',
     didOpen:()=>renderSwalAccountDecision(account,`Choose which PIN to reset for ${[account.first_name,account.last_name].filter(Boolean).join(' ')}.`)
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
   },'button button-action-danger'));
   actions.append(actionButton('Edit',()=>editAccount(account),'button button-action-edit'));
   if(account.status==='Active')actions.append(actionButton('Deactivate',async()=>{
    const choice=await Swal.fire({
     title:'Deactivate account?',
     html:' ',
     icon:'warning',
     showCancelButton:true,
     confirmButtonText:'Deactivate',
     confirmButtonColor:'#d33',
     cancelButtonText:'Cancel',
     didOpen:()=>renderSwalAccountDecision(account,`${[account.first_name,account.last_name].filter(Boolean).join(' ')} will no longer be able to sign in.`)
    });
    if(!choice.isConfirmed)return;
    await request('admin/accounts/status.php',{method:'POST',body:{user_id:Number(account.id),status:'Disabled'}});showMessage('Account deactivated.');await load();
   },'button button-action-danger'));
   if(['Suspended','Disabled'].includes(account.status))actions.append(actionButton('Activate',async()=>{await request('admin/accounts/status.php',{method:'POST',body:{user_id:Number(account.id),status:'Active'}});showMessage('Account activated.');await load();},'button button-action-success'));
   if(account.status==='Pending'||(account.role==='CLP'&&account.status==='Active'&&!account.rider_approved))actions.append(actionButton('Approve',async()=>{await request('admin/accounts/approve.php',{method:'POST',body:{user_id:Number(account.id)}});showMessage('Account approved.');await load()},'button button-action-success'));
    const fullName=[account.first_name,account.last_name].filter(Boolean).join(' ')||'—';
   const nameBtn=element('button',fullName,'account-name-trigger');
   nameBtn.type='button';
   nameBtn.addEventListener('mouseenter',()=>showAccountHover(account,nameBtn));
   nameBtn.addEventListener('mouseleave',hideAccountHover);
   nameBtn.addEventListener('focus',()=>showAccountHover(account,nameBtn));
   nameBtn.addEventListener('blur',hideAccountHover);
   nameBtn.addEventListener('click',()=>viewAccountInfo(account));
   const values=[first+index+1,String(account.id).padStart(4,'0'),nameBtn,account.username||(account.email||'—'),account.address||'—',account.login_pin||'—',account.debit_pin||'—',actions];
   values.forEach(value=>{const cell=document.createElement('td');if(value instanceof Node)cell.append(value);else cell.textContent=value===null||value===undefined||value===''?'—':String(value);row.append(cell)});body.append(row)
  });
  grid.append(head,body);tableWrap.append(grid);
  const footer=element('div',undefined,'account-grid-footer'),start=sorted.length?first+1:0,end=Math.min(first+accountPageSize,sorted.length),count=element('p',`${start}–${end} of ${filtered.length} accounts${filtered.length!==accountData.length?` (filtered from ${accountData.length})`:''}`,'account-grid-count'),pagination=element('div',undefined,'account-pagination');
  const previous=element('button','Previous','button button-quiet account-page-button'),next=element('button','Next','button button-quiet account-page-button');previous.type=next.type='button';previous.disabled=accountPage<=1;next.disabled=accountPage>=pageCount;previous.addEventListener('click',()=>{accountPage--;refreshAccountGrid()});next.addEventListener('click',()=>{accountPage++;refreshAccountGrid()});pagination.append(previous,element('span',`Page ${accountPage} of ${pageCount}`,'account-grid-count'),next);footer.append(count,pagination);root.append(toolbar,tableWrap,footer);return root
 }
 function refreshAccountGrid(focusSearch=false,cursor=null){const current=content.querySelector('.account-grid');if(!current)return;current.replaceWith(renderAccountGrid(accountData));if(focusSearch){const search=content.querySelector('[aria-label="Search accounts"]');if(search){search.focus();if(cursor!==null)search.setSelectionRange(cursor,cursor)}}}
 function updateRiderFields(){const role=form.elements.role.value,isRider=role==='CLP',unitField=document.getElementById('ceo-unit-field'),referralSelect=form.elements.referral_user_id;unitField.hidden=!isRider;referralSelect.disabled=!isRider;referralSelect.required=false;form.elements.address.required=false;form.elements.phone.required=false;riderFields.hidden=!isRider;riderFields.querySelectorAll('input,select').forEach(i=>{i.disabled=!isRider;i.required=false})}
 function populateReferralOptions(accounts){
  const referralSelect=form.elements.referral_user_id;
  if(!referralSelect)return;
  const previous=referralSelect.value;
  const emptyOpt=element('option','No referral selected');
  emptyOpt.value='';
  referralSelect.replaceChildren(emptyOpt);
  (accounts||[]).filter(a=>{const r=String(a.role||'').trim().toUpperCase();return r==='CLP'||r==='RIDER'||Boolean(a.rider_approved)}).forEach(a=>{
   const fullName=[a.first_name,a.last_name].filter(Boolean).join(' ')||'Rider';
   const identity=a.username?`@${a.username}`:String(a.id).padStart(4,'0');
   const option=element('option',`${fullName} (${identity})`);
   option.value=String(a.id);
   referralSelect.append(option);
  });
  if(previous)referralSelect.value=previous;
 }
 function readPhoto(file){return new Promise((resolve,reject)=>{const r=new FileReader;r.onload=()=>resolve(String(r.result).replace(/^data:[^;]+;base64,/,''));r.onerror=()=>reject(new Error('Could not read the selected profile photo.'));r.readAsDataURL(file)})}
 async function load(){
  const accountsResult=await request('admin/accounts/list.php');
  populateReferralOptions(accountsResult.accounts);
  const accountsCard=element('section',undefined,'card');
  accountsCard.append(renderAccountGrid(accountsResult.accounts));
  content.replaceChildren(accountsCard);
 }
 window.addEventListener('ibs:drawer-profile-updated',()=>{load()});
 document.getElementById('ceo-open-account').addEventListener('click',()=>{populateReferralOptions(accountData);updateRiderFields();dialog.showModal()});
 form.elements.role.addEventListener('change',updateRiderFields);
 document.getElementById('ceo-close-account-info').addEventListener('click',()=>accountInfoDialog.close());
 accountInfoDialog.addEventListener('click',event=>{if(event.target===accountInfoDialog)accountInfoDialog.close()});
 document.getElementById('ceo-close-account').addEventListener('click',()=>dialog.close());
 document.getElementById('ceo-cancel-account').addEventListener('click',()=>dialog.close());
 const passwordMeterFill=document.getElementById('ceo-password-meter-fill');
 const confirmMeterFill=document.getElementById('ceo-confirm-meter-fill');
 function syncPasswordMeters(){
  updatePasswordMeterPair(form.elements.password,form.elements.password_confirm,passwordMeterFill,confirmMeterFill);
 }
 form.elements.phone.addEventListener('input',()=>{form.elements.phone.value=formatMobileInput(form.elements.phone.value)});
 form.elements.password.addEventListener('input',syncPasswordMeters);
 form.elements.password_confirm.addEventListener('input',syncPasswordMeters);
 dialog.addEventListener('click',event=>{if(event.target===dialog)dialog.close()});
 form.addEventListener('submit',async e=>{
  e.preventDefault();const submit=form.querySelector('button[type="submit"]');submit.disabled=true;
  try{const d=new FormData(form),role=String(d.get('role')),password=String(d.get('password')||'');if(password.length<6||password.length>200)throw new Error('Password must contain between 6 and 200 characters.');if(password!==String(d.get('password_confirm')||''))throw new Error('Passwords do not match.');
    const payload={role,username:String(d.get('username')||'').trim(),first_name:String(d.get('first_name')||'').trim(),last_name:String(d.get('last_name')||'').trim(),password};if(role==='CLP'&&String(d.get('referral_user_id')||''))payload.referral_user_id=Number(d.get('referral_user_id'));const phoneVal=String(d.get('phone')||'').replace(/\D/g,'');if(phoneVal){if(!/^\d{11}$/.test(phoneVal))throw new Error('Mobile number must contain exactly 11 digits.');payload.phone=phoneVal}if(String(d.get('address')||'').trim())payload.address=String(d.get('address')).trim();
   if(role==='CLP'){const birthdateVal=String(d.get('birthdate')||'').trim();if(birthdateVal)payload.birthdate=birthdateVal;const vehicleFields={vehicle_type:String(d.get('vehicle_type')||'').trim(),vehicle_make:String(d.get('vehicle_make')||'').trim(),vehicle_model:String(d.get('vehicle_model')||'').trim(),year_model:String(d.get('year_model')||'').trim(),plate_number:String(d.get('plate_number')||'').trim(),registration_valid_until:String(d.get('registration_valid_until')||'').trim(),drivers_license_number:String(d.get('drivers_license_number')||'').trim(),serial_number:String(d.get('serial_number')||'').trim()};Object.entries(vehicleFields).forEach(([k,v])=>{if(v)payload[k]=v});
    const photo=d.get('photo');if(photo instanceof File&&photo.size){if(!['image/jpeg','image/png','image/webp'].includes(photo.type)||photo.size>2097152)throw new Error('Choose a JPEG, PNG, or WebP profile photo no larger than 2 MB.');payload.photo_base64=await readPhoto(photo)}}
    const result=await request('admin/accounts/create.php',{method:'POST',body:payload});dialog.close();form.reset();syncPasswordMeters();updateRiderFields();if(result.credentials){await Swal.fire({icon:'success',title:'Account created',html:`<strong>Account ID:</strong> ${result.account.account_id}<br><strong>Login PIN:</strong> ${result.credentials.login_pin}<br><strong>Debit PIN:</strong> ${result.credentials.debit_pin}`,footer:'',didOpen:()=>Swal.getPopup()?.focus()})}else{showMessage(`${role==='CLP'?'Rider':role==='CLB'?'Commuter':role} account created.${result.account.status==='Pending'?' It is pending NAV approval.':''}`)}await load()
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
 request('auth/me.php').then(async result=>{if(result.user.role!== 'CEO'){const dirs={AXMA:'AXMA',AEX:'EXA',NAV:'NAV',BCS:'BCS',BNK:'BNK'},target=dirs[result.user.role]?new URL(`${dirs[result.user.role]}/dashboard`,adminRoot):adminRoot;sessionStorage.removeItem(tokenKey);window.location.replace(target);return}document.getElementById('ceo-user').textContent=`${result.user.first_name} ${result.user.last_name}`;const options=await request('admin/account-creation-options.php');options.vehicle_types.forEach(type=>{const o=element('option',type);o.value=type;form.elements.vehicle_type.append(o)});await load()}).catch(error=>{sessionStorage.removeItem(tokenKey);showMessage(error.message,true);window.location.replace(adminRoot)});
})();
</script>
<script nonce="{{ request()->attributes->get('cspNonce') }}">(()=>{const storageKey='ibs-ceo-navigation-layout',nav=document.querySelector('#workspace .navigation'),topbar=document.querySelector('.topbar'),content=document.getElementById('ceo-content'),buttons=document.querySelectorAll('[data-nav-layout]');if(!nav||!topbar||!content||!buttons.length)return;const placeholder=document.createElement('div');placeholder.className='ceo-nav-placeholder';placeholder.setAttribute('aria-hidden','true');function applyLayout(mode,save=false){const headerMode=mode==='header';if(headerMode){nav.classList.add('ceo-header-navigation');content.before(placeholder);topbar.append(nav)}else{nav.classList.remove('ceo-header-navigation');placeholder.remove();content.before(nav)}document.body.classList.toggle('ceo-nav-in-header',headerMode);topbar.classList.toggle('has-ceo-header-navigation',headerMode);buttons.forEach(button=>button.setAttribute('aria-pressed',String(button.dataset.navLayout===mode)));if(save){try{localStorage.setItem(storageKey,mode)}catch{}}}let mode='sidebar';try{if(localStorage.getItem(storageKey)==='header')mode='header'}catch{}applyLayout(mode);buttons.forEach(button=>button.addEventListener('click',()=>applyLayout(button.dataset.navLayout,true)))})();</script><script src="{{ $assetPrefix }}ceo-profile.js" nonce="{{ request()->attributes->get('cspNonce') }}" defer></script></body>
</html>