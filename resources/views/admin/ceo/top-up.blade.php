<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{{ $pageTitle }}</title>
  <link rel="stylesheet" href="{{ $assetPrefix }}fonts/nunito.css">
  <link rel="stylesheet" href="{{ $assetPrefix }}ceo-profile.css">
  <style>
    /* ==========================================================================
       1. Design Tokens & Base Reset
       ========================================================================== */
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

    * {
      box-sizing: border-box;
    }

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

    h1 {
      margin: 0;
      font-size: clamp(30px, 5vw, 48px);
      line-height: 1.12;
      letter-spacing: -.035em;
    }

    h2 {
      margin: 0 0 20px;
      font-size: 21px;
    }

    label {
      display: grid;
      gap: 7px;
      color: var(--muted);
      font-size: 13px;
      font-weight: 650;
    }

    input, select, textarea {
      width: 100%;
      padding: 11px 12px;
      border: 1px solid #cbd8d4;
      border-radius: 9px;
      background: #fff;
      color: var(--ink);
    }

    input[type="number"]::-webkit-outer-spin-button,
    input[type="number"]::-webkit-inner-spin-button {
      -webkit-appearance: none;
      margin: 0;
    }

    input[type="number"] {
      -moz-appearance: textfield;
      appearance: textfield;
    }

    input:focus, select:focus, textarea:focus {
      outline: 3px solid rgb(29 78 216 / 16%);
      border-color: var(--primary);
    }

    textarea {
      min-height: 80px;
      resize: vertical;
    }

    /* ==========================================================================
       2. Layout Shell, Topbar & Workspace
       ========================================================================== */
    .shell {
      width: 100%;
      max-width: none;
      margin: 0;
      padding: 0 14px 48px;
    }

    .topbar {
      position: sticky;
      top: 0;
      z-index: 60;
      min-height: 76px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      background: var(--canvas);
      border-bottom: 1px solid var(--line);
    }

    .brand {
      display: flex;
      align-items: center;
      gap: 12px;
      color: var(--ink);
      text-decoration: none;
      font-weight: 800;
      letter-spacing: .04em;
    }

    .brand small {
      display: block;
      color: var(--muted);
      font-size: 11px;
      font-weight: 500;
      letter-spacing: .02em;
    }

    .brand-mark {
      width: 40px;
      height: 40px;
      display: grid;
      place-items: center;
      border-radius: 12px;
      background: var(--primary);
      color: #fff;
      font-size: 13px;
    }

    .account-area {
      display: flex;
      align-items: center;
      gap: 14px;
      color: var(--muted);
      font-size: 14px;
    }

    .account-area .button:hover,
    .ceo-nav-layout-switch button:hover,
    .ceo-nav-layout-switch button:focus-visible {
      border-color: var(--hover);
      background: var(--hover);
      color: #fff;
    }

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

    .welcome-row {
      grid-area: header;
      display: flex;
      align-items: end;
      justify-content: space-between;
      gap: 16px;
      padding: 12px 10px 8px 0;
    }

    .welcome-row h1 {
      font-size: 17px;
      letter-spacing: -.02em;
      text-transform: uppercase;
    }

    .welcome-row h1::first-letter {
      font-size: 1.15em;
    }

    .eyebrow {
      margin: 0 0 4px;
      color: var(--primary);
      font-size: 11px;
      font-weight: 800;
      letter-spacing: .13em;
      text-transform: uppercase;
    }

    .badge {
      border-radius: 99px;
      padding: 8px 13px;
      background: var(--soft);
      color: var(--primary);
      font-size: 12px;
      font-weight: 800;
    }

    .module-content {
      grid-area: main;
      display: grid;
      gap: 12px;
      min-width: 0;
      padding: 12px 0 8px;
    }

    /* ==========================================================================
       3. Navigation (Sidebar & Header Modes)
       ========================================================================== */
    .navigation {
      grid-area: nav;
      display: flex;
      flex-direction: column;
      align-items: stretch;
      gap: 4px;
      position: sticky;
      top: 82px;
      align-self: start;
      max-width: 100%;
      max-height: calc(100vh - 100px);
      overflow-y: auto;
      padding: 2px 10px 18px 0;
      border-right: 1px solid var(--line);
      z-index: 50;
    }

    .navigation-link {
      display: block;
      padding: 7px 9px 7px 16px;
      border: 1px solid var(--line);
      border-radius: 8px;
      background: #fff;
      color: var(--muted);
      font-size: 13px;
      font-weight: 700;
      text-align: left;
      text-decoration: none;
    }

    .navigation-link::first-letter {
      font-size: 16px;
      font-weight: 800;
    }

    .navigation-link:hover,
    .navigation-link:focus-visible {
      border-color: var(--hover);
      background: var(--hover);
      color: #fff;
    }

    .navigation-link.active {
      border-color: var(--primary);
      background: var(--primary);
      color: #fff;
    }

    .ceo-nav-layout-switch {
      display: inline-flex;
      align-items: center;
      gap: 4px;
    }

    .ceo-nav-layout-switch button {
      display: grid;
      place-items: center;
      min-width: 30px;
      height: 30px;
      padding: 0 6px;
      border: 1px solid var(--line);
      border-radius: 8px;
      background: var(--surface);
      color: var(--muted);
      font-size: 13px;
      font-weight: 800;
      line-height: 1;
      cursor: pointer;
    }

    .ceo-nav-layout-switch button[aria-pressed="true"] {
      border-color: var(--primary);
      background: var(--soft);
      color: var(--primary);
    }

    .ceo-nav-layout-switch button:focus-visible {
      outline: 3px solid rgb(29 78 216 / 28%);
      outline-offset: 2px;
    }

    /* Header Navigation Mode */
    body.ceo-nav-in-header #workspace {
      grid-template-columns: 178px minmax(0, 1fr);
      grid-template-areas:
        "header main"
        "nav main";
      grid-template-rows: auto 1fr;
      column-gap: 22px;
    }

    .ceo-nav-placeholder {
      grid-area: nav;
      min-width: 0;
    }

    .topbar.has-ceo-header-navigation {
      flex-wrap: nowrap;
      align-items: center;
      gap: 20px;
      min-height: 76px;
      padding: 0;
      background: #fff;
      border-bottom-color: var(--line);
      color: var(--ink);
    }

    .topbar.has-ceo-header-navigation .brand {
      flex: 0 0 auto;
      min-width: max-content;
      gap: 12px;
      color: var(--ink);
      letter-spacing: .04em;
      white-space: nowrap;
    }

    .topbar.has-ceo-header-navigation .brand small { color: var(--muted); }
    .topbar.has-ceo-header-navigation .brand-mark {
      flex: 0 0 40px;
      width: 40px;
      height: 40px;
      border-radius: 12px;
      background: #2563eb;
      color: #fff;
    }

    .topbar.has-ceo-header-navigation .brand > span:not(.brand-mark) {
      flex: 0 0 auto;
      white-space: nowrap;
    }

    .topbar .navigation.ceo-header-navigation {
      order: 1;
      flex: 1 1 0%;
      align-self: center;
      align-items: center;
      flex-direction: row;
      justify-content: flex-start;
      gap: 12px;
      position: static;
      top: auto;
      width: auto;
      min-width: 0;
      max-width: none;
      max-height: none;
      overflow-x: auto;
      overflow-y: hidden;
      padding: 0;
      border: 0;
      background: transparent;
    }

    .topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link {
      flex: 0 0 auto;
      padding: 5px 7px;
      border: 0;
      border-radius: 4px;
      background: transparent;
      color: var(--ink);
      font-size: 11px;
      font-weight: 700;
      white-space: nowrap;
    }

    .topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:hover,
    .topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link:focus-visible {
      background: var(--canvas);
      color: var(--primary);
    }

    .topbar.has-ceo-header-navigation .ceo-header-navigation .navigation-link.active {
      border-radius: 0;
      background: transparent;
      color: var(--primary);
      box-shadow: inset 0 -2px var(--primary);
    }

    .topbar.has-ceo-header-navigation .account-area {
      order: 2;
      flex: 0 0 auto;
      margin-left: auto;
      gap: 14px;
      color: var(--muted);
      font-size: 14px;
      white-space: nowrap;
    }

    .topbar.has-ceo-header-navigation .account-area > *,
    .topbar.has-ceo-header-navigation .brand > span {
      flex-shrink: 0;
    }

    .topbar.has-ceo-header-navigation #ceo-user {
      color: var(--muted);
      font-size: 14px;
      line-height: 1;
      white-space: nowrap;
    }

    .topbar.has-ceo-header-navigation .badge {
      padding: 8px 13px;
      background: var(--soft);
      color: var(--primary);
      font-size: 12px;
      line-height: 1;
    }

    .topbar.has-ceo-header-navigation .ceo-nav-layout-switch {
      gap: 2px;
      padding: 3px;
      border: 1px solid var(--line);
      border-radius: 9px;
      background: var(--canvas);
    }

    .topbar.has-ceo-header-navigation .ceo-nav-layout-switch button {
      width: 30px;
      min-width: 30px;
      height: 28px;
      padding: 0;
      border: 1px solid transparent;
      border-radius: 6px;
      background: transparent;
      color: var(--muted);
      transition: background .15s ease, color .15s ease;
    }

    .topbar.has-ceo-header-navigation .ceo-nav-layout-switch button:hover {
      background: #e8efff;
      color: var(--primary);
    }

    .topbar.has-ceo-header-navigation .ceo-nav-layout-switch button[aria-pressed="true"] {
      border-color: var(--primary);
      background: transparent;
      color: var(--primary);
      box-shadow: none;
    }

    .topbar.has-ceo-header-navigation #ceo-sign-out {
      flex: 0 0 auto;
      min-width: 0;
      min-height: 40px;
      padding: 9px 14px;
      border-radius: 9px;
      border-color: var(--line);
      background: #fff;
      color: var(--ink);
      font-size: 14px;
      font-weight: 700;
      line-height: normal;
      white-space: nowrap;
    }

    .topbar.has-ceo-header-navigation #ceo-sign-out:hover {
      border-color: var(--primary);
      background: var(--soft);
      color: var(--primary);
    }

    /* ==========================================================================
       4. UI Components (Cards, Buttons, Tables, Badges)
       ========================================================================== */
    .panel, .card {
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

    .card {
      min-width: 0;
      padding: 16px 20px;
    }

    .card h3 {
      margin: 0 0 10px;
      font-size: 16px;
    }

    .muted { color: var(--muted); }

    .button {
      min-height: 36px;
      padding: 6px 14px;
      border: 1px solid transparent;
      border-radius: 4px;
      font-weight: 700;
    }

    .button-primary {
      background: #0066cc;
      border-color: #0066cc;
      color: #fff;
    }

    .button-primary:hover { background: #004c99; border-color: #004c99; }
    .button-quiet { border-color: #d2d2d2; background: #fff; color: #151515; }
    .button-quiet:hover { background: #f5f5f5; }
    .button-soft { border-color: #bfdbfe; background: #eff6ff; color: #0066cc; }
    .button-danger { border-color: #f0d2d2; background: #fff5f5; color: var(--danger); }

    .form-grid {
      display: grid;
      grid-template-columns: repeat(2, minmax(0, 1fr));
      gap: 12px;
    }

    .form-grid .wide { grid-column: 1 / -1; }
    .form-actions {
      grid-column: 1 / -1;
      display: flex;
      justify-content: start;
      padding-top: 4px;
    }

    .table-wrap { overflow: auto; }

    table {
      width: 100%;
      border-collapse: collapse;
      font-size: 11px;
      line-height: 1.25;
      background: #fff;
    }

    th, td {
      padding: 5px 8px;
      border: 1px solid #e2e8f0;
      color: #151515;
      text-align: left;
      vertical-align: middle;
    }

    th {
      background: #f8fafc;
      color: #151515;
      font-size: 9px;
      font-weight: 800;
      letter-spacing: .07em;
      text-align: center;
      text-transform: uppercase;
    }

    tbody tr:nth-child(even) { background: #fafafa; }
    tbody tr:hover { background: #f0f7ff; }

    .empty {
      padding: 20px;
      color: var(--muted);
      text-align: center;
    }

    /* ==========================================================================
       5. Top-up Module & Account Table
       ========================================================================== */
    .topup-stack {
      display: grid;
      gap: 12px;
    }

    .topup-stack > .card { margin: 0; }

    .topup-deduction {
      display: flex;
      justify-content: flex-start;
    }

    .topup-deduction .button {
      min-height: 36px;
      padding: 6px 14px;
      font-size: 13px;
    }

    .account-table-controls {
      display: flex;
      align-items: flex-start;
      justify-content: space-between;
      gap: 18px;
      margin: 2px 0 14px;
      color: var(--muted);
      font-size: 13px;
    }

    .account-table-controls label { display: grid; gap: 5px; }
    .account-table-controls select,
    .account-table-controls input {
      padding: 6px 10px;
      border: 1px solid #d1d5db;
      border-bottom-color: #8a8d90;
      border-radius: 2px;
      background: #fff;
      color: #151515;
    }
    .account-table-controls select:focus,
    .account-table-controls input:focus {
      outline: none;
      border-bottom: 2px solid #0066cc;
    }
    .account-table-controls select { width: 104px; }
    .account-table-controls input { width: min(220px, 55vw); }

    .account-results { margin-top: 14px; }
    .account-results .table-wrap { overflow-x: auto; border-radius: 2px; }
    .account-results .button { min-height: 24px; padding: 3px 9px; font-size: 11px; border-radius: 3px; }
    .account-results td:nth-child(1),
    .account-results td:nth-child(4),
    .account-results td:nth-child(5),
    .account-results td:nth-child(6) { text-align: center; }
    .account-results table { min-width: 700px; }
    .account-results th { white-space: nowrap; }

    .account-role {
      display: inline-flex;
      align-items: center;
      color: #0f172a;
      font-size: 13px;
      font-weight: 800;
    }

    .account-table-footer {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 14px;
      margin-top: 12px;
      color: var(--muted);
      font-size: 13px;
    }

    .account-page-actions { display: flex; align-items: center; gap: 10px; }
    .account-page-actions button { min-width: 72px; }

    /* ==========================================================================
       6. Dialogs, Toast & Floating Eye Toggle
       ========================================================================== */
    .topup-dialog,
    .ceo-confirm-dialog {
      max-width: none;
      border: 1px solid var(--line);
      background: var(--surface);
      color: var(--ink);
      box-shadow: 0 24px 80px rgb(15 23 42 / 25%);
    }

    .topup-dialog {
      width: min(460px, calc(100vw - 32px));
      padding: 0;
      border-radius: 16px;
      overflow: hidden;
    }

    .topup-dialog::backdrop {
      background: rgb(15 23 42 / 52%);
      backdrop-filter: blur(2px);
    }

    .topup-dialog-form { margin: 0; padding: 0; }

    .topup-dialog-header {
      display: flex;
      align-items: flex-start;
      justify-content: space-between;
      gap: 14px;
      padding: 18px 22px 14px;
      border-bottom: 1px solid var(--line);
    }

    .topup-dialog-title-wrap {
      display: grid;
      gap: 3px;
    }

    .topup-dialog-header h2 {
      margin: 0;
      font-size: 18px;
      font-weight: 800;
      color: var(--ink);
    }

    .topup-dialog-subtitle {
      margin: 0;
      color: var(--muted);
      font-size: 12.5px;
    }

    .topup-dialog-close {
      display: grid;
      flex: 0 0 auto;
      place-items: center;
      width: 32px;
      height: 32px;
      padding: 0;
      border: 1px solid var(--line);
      border-radius: 50%;
      background: var(--surface);
      color: var(--muted);
      font-size: 20px;
      line-height: 1;
      transition: background .15s ease, color .15s ease;
    }

    .topup-dialog-close:hover,
    .topup-dialog-close:focus-visible {
      background: var(--canvas);
      color: var(--ink);
    }

    .topup-dialog-body {
      display: grid;
      gap: 14px;
      padding: 18px 22px;
    }

    .topup-dialog-account {
      display: grid;
      gap: 12px;
      padding: 14px;
      border: 1px solid var(--line);
      border-radius: 12px;
      background: var(--canvas);
    }

    .topup-dialog-account-head {
      display: flex;
      align-items: flex-start;
      justify-content: space-between;
      gap: 10px;
    }

    .topup-dialog-account-identity {
      display: grid;
      gap: 2px;
      min-width: 0;
    }

    .topup-dialog-account-name {
      color: var(--ink);
      font-size: 14px;
      font-weight: 800;
      overflow-wrap: anywhere;
    }

    .topup-dialog-account-meta {
      color: var(--muted);
      font-size: 12px;
      overflow-wrap: anywhere;
    }

    .topup-dialog-balance-grid {
      display: grid;
      grid-template-columns: repeat(2, minmax(0, 1fr));
      gap: 10px;
      padding-top: 10px;
      border-top: 1px solid var(--line);
    }

    .topup-dialog-balance-item {
      display: grid;
      gap: 2px;
    }

    .topup-dialog-balance-item span {
      color: var(--muted);
      font-size: 11px;
      font-weight: 700;
      letter-spacing: .04em;
      text-transform: uppercase;
    }

    .topup-dialog-balance-item strong {
      color: var(--ink);
      font-size: 15px;
      font-weight: 800;
    }

    .topup-dialog-balance-item.is-preview strong {
      color: var(--primary);
    }

    .topup-dialog-form label {
      display: grid;
      gap: 6px;
      margin: 0;
      color: var(--ink);
      font-size: 13px;
      font-weight: 700;
    }

    .topup-amount-field {
      position: relative;
      display: flex;
      align-items: center;
    }

    .topup-amount-field input {
      padding-right: 48px;
      font-size: 16px;
      font-weight: 700;
    }

    .topup-amount-unit {
      position: absolute;
      right: 12px;
      color: var(--muted);
      font-size: 12px;
      font-weight: 800;
      text-transform: uppercase;
      pointer-events: none;
    }

    .topup-amount-presets {
      display: flex;
      flex-wrap: wrap;
      gap: 6px;
    }

    .topup-preset-btn {
      padding: 5px 10px;
      border: 1px solid var(--line);
      border-radius: 999px;
      background: #fff;
      color: var(--ink);
      font-size: 12px;
      font-weight: 700;
      transition: border-color .14s ease, background .14s ease, color .14s ease;
    }

    .topup-preset-btn:hover,
    .topup-preset-btn:focus-visible,
    .topup-preset-btn.active {
      border-color: var(--primary);
      background: var(--soft);
      color: var(--primary);
    }

    .topup-dialog-actions {
      display: flex;
      justify-content: flex-end;
      gap: 8px;
      padding: 14px 22px;
      border-top: 1px solid var(--line);
      background: var(--canvas);
    }

    .topup-dialog-actions .button { min-width: 96px; }

    .ceo-confirm-dialog {
      width: min(380px, calc(100vw - 32px));
      padding: 22px;
      border-radius: 12px;
    }

    .ceo-confirm-dialog::backdrop { background: rgb(15 23 42 / 48%); }
    .ceo-confirm-dialog h2 { margin: 0 0 8px; font-size: 18px; }
    .ceo-confirm-dialog p { margin: 0 0 18px; color: var(--muted); font-size: 14px; }
    .ceo-confirm-actions { display: flex; justify-content: flex-end; gap: 8px; }
    .ceo-confirm-actions .button { min-width: 72px; }

    .ceo-toast {
      position: fixed;
      z-index: 50;
      right: 18px;
      bottom: 18px;
      padding: 14px 18px;
      border-radius: 10px;
      background: var(--primary-dark);
      color: #fff;
    }

    .ceo-toast.error { background: var(--danger); }

    .ceo-eye-toggle {
      position: fixed;
      left: 20px;
      bottom: 20px;
      z-index: 80;
      display: grid;
      width: 52px;
      height: 52px;
      place-items: center;
      border: 0;
      border-radius: 50%;
      background: var(--primary);
      color: #fff;
      box-shadow: 0 8px 24px rgb(15 23 42 / 28%);
      text-decoration: none;
    }

    .ceo-eye-toggle:hover,
    .ceo-eye-toggle:focus-visible {
      background: var(--primary-dark);
      color: #fff;
      transform: translateY(-2px);
    }

    .ceo-eye-toggle svg { width: 25px; height: 25px; }

    .ceo-eye-toggle .eye-open,
    .ceo-eye-toggle .eye-pupil {
      opacity: 0;
      transform: scaleY(.1);
      transform-box: fill-box;
      transform-origin: center;
      transition: opacity .18s ease, transform .18s ease;
    }

    .ceo-eye-toggle .eye-closed {
      opacity: 1;
      transition: opacity .18s ease;
    }

    .ceo-eye-toggle:hover .eye-open,
    .ceo-eye-toggle:hover .eye-pupil,
    .ceo-eye-toggle:focus-visible .eye-open,
    .ceo-eye-toggle:focus-visible .eye-pupil,
    .ceo-eye-toggle:active .eye-open,
    .ceo-eye-toggle:active .eye-pupil {
      opacity: 1;
      transform: scaleY(1);
    }

    .ceo-eye-toggle:hover .eye-closed,
    .ceo-eye-toggle:focus-visible .eye-closed,
    .ceo-eye-toggle:active .eye-closed {
      opacity: 0;
    }

    /* ==========================================================================
       7. Responsive Breakpoints
       ========================================================================== */
    @media (min-width: 761px) {
      .topbar.has-ceo-header-navigation {
        display: grid;
        grid-template-columns: max-content minmax(0, 1fr) max-content;
        grid-template-areas: "brand navigation account";
        align-items: center;
        gap: 0 20px;
      }

      .topbar.has-ceo-header-navigation .brand { grid-area: brand; }
      .topbar .navigation.ceo-header-navigation {
        grid-area: navigation;
        order: 0;
        justify-self: stretch;
        flex: none;
        width: 100%;
        min-width: 0;
      }

      .topbar.has-ceo-header-navigation .account-area {
        grid-area: account;
        order: 0;
        justify-self: end;
        flex: 0 0 max-content;
        width: max-content;
        margin-left: 0;
      }
    }

    @media (max-width: 760px) {
      .shell { padding: 0 14px 32px; }
      .topbar { flex-wrap: wrap; gap: 8px 0; padding: 8px 0; }
      .topbar .brand { flex: 0 0 100%; }
      .topbar .account-area { width: 100%; justify-content: flex-end; gap: 6px; flex-wrap: wrap; }

      .welcome-row { align-items: center; padding: 14px 0 8px; }
      .module-content { padding-top: 0; }

      #workspace,
      body.ceo-nav-in-header #workspace {
        grid-template-columns: 1fr;
        grid-template-areas:
          "header"
          "nav"
          "main";
        column-gap: 0;
      }

      body.ceo-nav-in-header #workspace {
        grid-template-areas:
          "header"
          "main";
      }

      .ceo-nav-placeholder { display: none; }

      .navigation {
        position: sticky;
        top: 70px;
        flex-direction: row;
        align-items: center;
        max-height: none;
        overflow-x: auto;
        overflow-y: hidden;
        padding: 2px 0 16px;
        border-right: 0;
        background: var(--canvas);
      }

      .navigation-link { flex: 0 0 auto; }

      .topbar.has-ceo-header-navigation {
        flex-wrap: wrap;
        gap: 8px 0;
        min-height: 0;
        padding: 8px 0 0;
      }

      .topbar.has-ceo-header-navigation .brand {
        order: 0;
        flex: 0 0 100%;
        min-width: 0;
        padding: 0 12px;
      }

      .topbar.has-ceo-header-navigation .account-area {
        order: 2;
        flex: 0 0 100%;
        width: 100%;
        min-width: 0;
        justify-content: flex-end;
        flex-wrap: wrap;
        gap: 7px;
        padding: 0 12px;
      }

      .topbar .navigation.ceo-header-navigation {
        order: 3;
        width: 100%;
        flex: 0 0 100%;
        gap: 8px;
        padding: 0 12px 8px;
        border-bottom: 1px solid var(--line);
      }

      .ceo-nav-layout-switch { gap: 2px; }
      .ceo-nav-layout-switch button { min-width: 26px; height: 28px; padding: 0 5px; }
    }

    @media (max-width: 520px) {
      .account-table-controls { align-items: stretch; flex-direction: column; }
      .account-table-controls input { width: 100%; }
      .account-table-footer { align-items: flex-start; flex-direction: column; }
      .topup-dialog-actions { flex-direction: column-reverse; }
      .topup-dialog-actions .button { width: 100%; }
    }

    @media (max-width: 480px) {
      .account-area { gap: 6px; font-size: 12px; }
      .account-area .button { padding: 7px 9px; }
      .form-grid { grid-template-columns: 1fr; }
      .form-grid .wide, .form-actions { grid-column: 1; }
      .card { padding: 16px; }
      th, td { padding: 10px; }
    }

    @media (prefers-reduced-motion: reduce) {
      .ceo-eye-toggle svg { animation: none; }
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
        <span id="ceo-user">Loading account…</span>
        <span class="badge">CEO</span>
        <div class="ceo-nav-layout-switch" role="group" aria-label="Navigation layout">
          <button type="button" data-nav-layout="sidebar" aria-label="Show navigation in sidebar" title="Sidebar navigation" aria-pressed="true">II</button>
          <button type="button" data-nav-layout="header" aria-label="Show navigation in header" title="Header navigation" aria-pressed="false">=</button>
        </div>
        <button class="button button-quiet" id="ceo-sign-out" type="button">Sign out</button>
      </div>
    </header>

    <main id="workspace">
      <section class="welcome-row">
        <div>
          <p class="eyebrow">CEO portal</p>
          <h1>Top-up</h1>
        </div>
      </section>

      <nav class="navigation" aria-label="CEO pages">
        <a class="navigation-link" href="../CEO/dashboard">Dashboard</a>
        <a class="navigation-link" href="../CEO/accounts">Accounts</a>
        <a class="navigation-link" href="../CEO/reports">Reports</a>
        <a class="navigation-link active" href="../CEO/top-up">Top-up</a>
        <a class="navigation-link" href="../CEO/transactions">Transactions</a>
      </nav>

      <section id="ceo-content" class="module-content">
        <p class="empty">Loading point balances…</p>
      </section>
    </main>
  </div>

  <a class="ceo-eye-toggle" href="../CEO/setter" aria-label="Open Setter" title="Open Setter">
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
      <path class="eye-open" d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7-10-7-10-7Z"/>
      <circle class="eye-pupil" cx="12" cy="12" r="3"/>
      <path class="eye-closed" d="M3 12c2.2 2.5 5.2 3.8 9 3.8s6.8-1.3 9-3.8"/>
    </svg>
  </a>

  <div class="ceo-toast" id="ceo-toast" role="status" hidden></div>

  <script nonce="{{ request()->attributes->get('cspNonce') }}">
    (() => {
      'use strict';

      /* ----------------------------------------------------------------------
         1. Configuration & DOM References
         ---------------------------------------------------------------------- */
      const TOKEN_KEY = 'ibs-token';
      const token = sessionStorage.getItem(TOKEN_KEY);
      const adminRoot = new URL('../', window.location.href);
      const apiRoot = new URL('../api/', adminRoot);

      const contentEl = document.getElementById('ceo-content');
      const toastEl = document.getElementById('ceo-toast');
      const userEl = document.getElementById('ceo-user');
      const signOutBtn = document.getElementById('ceo-sign-out');

      let toastTimer = null;

      /* ----------------------------------------------------------------------
         2. Helpers (Toast, API, DOM, Fuzzy Search)
         ---------------------------------------------------------------------- */
      function showToast(text, isError = false) {
        toastEl.textContent = text;
        toastEl.classList.toggle('error', isError);
        toastEl.hidden = false;
        clearTimeout(toastTimer);
        toastTimer = setTimeout(() => {
          toastEl.hidden = true;
        }, 6000);
      }

      async function request(path, options = {}) {
        const headers = new Headers(options.headers || {});
        headers.set('Accept', 'application/json');
        if (token) headers.set('Authorization', `Bearer ${token}`);

        const fetchOptions = { ...options, headers };
        if (fetchOptions.body && !(fetchOptions.body instanceof FormData)) {
          headers.set('Content-Type', 'application/json');
          fetchOptions.body = JSON.stringify(fetchOptions.body);
        }

        const response = await fetch(new URL(path, apiRoot), fetchOptions);
        let data;
        try {
          data = await response.json();
        } catch {
          throw new Error(`Unreadable server response (${response.status}).`);
        }

        if (!response.ok) {
          throw new Error(data.message || data.error || `Request failed (${response.status}).`);
        }
        return data;
      }

      function el(tag, text, className) {
        const node = document.createElement(tag);
        if (text !== undefined) node.textContent = String(text);
        if (className) node.className = className;
        return node;
      }

      function buildTable(headers, rows) {
        const wrap = el('div', undefined, 'table-wrap');
        const table = document.createElement('table');
        const thead = document.createElement('thead');
        const headerRow = document.createElement('tr');

        headers.forEach((h) => headerRow.append(el('th', h)));
        thead.append(headerRow);

        const tbody = document.createElement('tbody');
        if (!rows.length) {
          const emptyRow = document.createElement('tr');
          const emptyCell = el('td', 'No records found.');
          emptyCell.colSpan = headers.length;
          emptyRow.append(emptyCell);
          tbody.append(emptyRow);
        } else {
          rows.forEach((cells) => {
            const tr = document.createElement('tr');
            cells.forEach((val) => {
              const td = document.createElement('td');
              if (val instanceof Node) {
                td.append(val);
              } else {
                td.textContent = val === null || val === undefined || val === '' ? '—' : String(val);
              }
              tr.append(td);
            });
            tbody.append(tr);
          });
        }

        table.append(thead, tbody);
        wrap.append(table);
        return wrap;
      }

      function normalize(value) {
        return String(value ?? '')
          .normalize('NFD')
          .replace(/[\u0300-\u036f]/g, '')
          .toLowerCase()
          .trim();
      }

      function editDistance(left, right) {
        const prev = Array.from({ length: right.length + 1 }, (_, i) => i);
        for (let i = 1; i <= left.length; i++) {
          let diag = prev[0];
          prev[0] = i;
          for (let j = 1; j <= right.length; j++) {
            const above = prev[j];
            prev[j] = Math.min(
              prev[j] + 1,
              prev[j - 1] + 1,
              diag + (left[i - 1] === right[j - 1] ? 0 : 1)
            );
            diag = above;
          }
        }
        return prev[right.length];
      }

      function accountSearchScore(account, query) {
        const terms = normalize(query).split(/[\s@._-]+/).filter(Boolean);
        if (!terms.length) return 0;

        const roleLabel = account.role === 'CLP' ? 'Rider' : account.role === 'CLB' ? 'Commuter' : account.role;
        const text = [account.name, account.email, roleLabel, account.role].map(normalize).join(' ');
        if (text.includes(normalize(query))) return 0;

        const candidates = text.split(/[\s@._-]+/).filter(Boolean);
        let score = 0;

        for (const term of terms) {
          let best = Infinity;
          for (const candidate of candidates) {
            if (candidate.startsWith(term)) {
              best = Math.min(best, 0);
              continue;
            }
            if (term.length < 3 || candidate.length < 3) continue;
            const distance = editDistance(term, candidate);
            const allowance = term.length < 5 ? 1 : Math.max(1, Math.floor(term.length * 0.3));
            if (distance <= allowance) best = Math.min(best, distance + 1);
          }
          if (!Number.isFinite(best)) return null;
          score += best;
        }
        return score;
      }

      /* ----------------------------------------------------------------------
         3. Dialogs (Add Load & Sign Out Confirmation)
         ---------------------------------------------------------------------- */
      function openAddLoadDialog(account, onSaved) {
        return new Promise((resolve) => {
          const dialog = el('dialog', undefined, 'topup-dialog');
          const form = el('form', undefined, 'topup-dialog-form');
          form.setAttribute('aria-labelledby', 'topup-dialog-title');

          const header = el('div', undefined, 'topup-dialog-header');
          const titleWrap = el('div', undefined, 'topup-dialog-title-wrap');
          const heading = el('h2', 'Add Load');
          heading.id = 'topup-dialog-title';
          const subtitle = el('p', 'Credit load points directly to this account.', 'topup-dialog-subtitle');
          titleWrap.append(heading, subtitle);

          const closeBtn = el('button', '×', 'topup-dialog-close');
          closeBtn.type = 'button';
          closeBtn.setAttribute('aria-label', 'Close dialog');
          header.append(titleWrap, closeBtn);

          const body = el('div', undefined, 'topup-dialog-body');

          const currentBalance = Number(account.balance || 0);
          const roleLabel = account.role === 'CLP' ? 'Rider' : 'Commuter';
          const accountIdLabel = String(account.user_id).padStart(4, '0');

          const accountCard = el('div', undefined, 'topup-dialog-account');
          const accountHead = el('div', undefined, 'topup-dialog-account-head');
          const identity = el('div', undefined, 'topup-dialog-account-identity');
          identity.append(
            el('div', account.name, 'topup-dialog-account-name'),
            el('div', `ID ${accountIdLabel} · ${account.email}`, 'topup-dialog-account-meta')
          );
          const roleBadge = el('span', roleLabel, 'account-role');
          accountHead.append(identity, roleBadge);

          const balanceGrid = el('div', undefined, 'topup-dialog-balance-grid');
          const currentItem = el('div', undefined, 'topup-dialog-balance-item');
          currentItem.append(el('span', 'Current balance'), el('strong', `${currentBalance.toFixed(2)} pts`));

          const previewItem = el('div', undefined, 'topup-dialog-balance-item is-preview');
          const previewValue = el('strong', `${currentBalance.toFixed(2)} pts`);
          previewItem.append(el('span', 'New balance'), previewValue);
          balanceGrid.append(currentItem, previewItem);

          accountCard.append(accountHead, balanceGrid);

          const amountLabel = el('label', 'Load amount');
          const amountWrap = el('div', undefined, 'topup-amount-field');
          const amountInput = document.createElement('input');
          amountInput.type = 'number';
          amountInput.name = 'amount';
          amountInput.min = '0.01';
          amountInput.step = '0.01';
          amountInput.required = true;
          amountInput.placeholder = '0.00';
          amountInput.inputMode = 'decimal';
          amountWrap.append(amountInput, el('span', 'pts', 'topup-amount-unit'));
          amountLabel.append(amountWrap);

          const presets = el('div', undefined, 'topup-amount-presets');
          const presetButtons = [50, 100, 200, 500, 1000].map((val) => {
            const btn = el('button', `+${val}`, 'topup-preset-btn');
            btn.type = 'button';
            btn.addEventListener('click', () => {
              amountInput.value = val.toFixed(2);
              syncPreview();
              amountInput.focus();
            });
            presets.append(btn);
            return { val, btn };
          });

          function syncPreview() {
            const added = Number(amountInput.value);
            const validAdd = Number.isFinite(added) && added > 0 ? added : 0;
            previewValue.textContent = `${(currentBalance + validAdd).toFixed(2)} pts`;
            presetButtons.forEach(({ val, btn }) => {
              btn.classList.toggle('active', validAdd === val);
            });
          }

          amountInput.addEventListener('input', syncPreview);

          const noteLabel = el('label', 'Reason (optional)');
          const noteInput = document.createElement('input');
          noteInput.name = 'note';
          noteInput.maxLength = 255;
          noteInput.placeholder = 'e.g. Manual cash top-up or promo credit';
          noteLabel.append(noteInput);

          body.append(accountCard, amountLabel, presets, noteLabel);

          const actions = el('div', undefined, 'topup-dialog-actions');
          const cancelBtn = el('button', 'Cancel', 'button button-quiet');
          const submitBtn = el('button', 'Confirm & Add Load', 'button button-primary');
          cancelBtn.type = 'button';
          submitBtn.type = 'submit';
          actions.append(cancelBtn, submitBtn);

          form.append(header, body, actions);
          dialog.append(form);
          document.body.append(dialog);

          let settled = false;
          const finish = () => {
            if (settled) return;
            settled = true;
            dialog.close();
            dialog.addEventListener('close', () => {
              dialog.remove();
              resolve();
            }, { once: true });
          };

          closeBtn.addEventListener('click', finish);
          cancelBtn.addEventListener('click', finish);
          dialog.addEventListener('click', (event) => {
            if (event.target === dialog) finish();
          });
          dialog.addEventListener('cancel', (event) => {
            event.preventDefault();
            finish();
          });
          dialog.addEventListener('close', () => {
            if (!settled) {
              settled = true;
              dialog.remove();
              resolve();
            }
          });

          form.addEventListener('submit', async (event) => {
            event.preventDefault();
            if (!form.reportValidity()) return;

            submitBtn.disabled = true;
            cancelBtn.disabled = true;
            closeBtn.disabled = true;
            submitBtn.textContent = 'Adding…';

            try {
              const result = await request('admin/points/topup.php', {
                method: 'POST',
                body: {
                  user_id: Number(account.user_id),
                  account_role: account.role,
                  amount: amountInput.value,
                  note: String(noteInput.value || '').trim() || 'Points topped up',
                },
              });
              settled = true;
              dialog.close();
              dialog.addEventListener('close', () => {
                dialog.remove();
                resolve();
              }, { once: true });
              showToast(`Load added. New balance: ${result.balance}.`);
              await onSaved();
            } catch (error) {
              showToast(error.message, true);
              submitBtn.disabled = false;
              cancelBtn.disabled = false;
              closeBtn.disabled = false;
              submitBtn.textContent = 'Confirm & Add Load';
            }
          });

          dialog.showModal();
          amountInput.focus();
        });
      }

      function openDeductionDialog(currentPoints, onSaved) {
        return new Promise((resolve) => {
          const dialog = el('dialog', undefined, 'topup-dialog');
          const form = el('form', undefined, 'topup-dialog-form');
          form.setAttribute('aria-labelledby', 'deduction-dialog-title');

          const header = el('div', undefined, 'topup-dialog-header');
          const titleWrap = el('div', undefined, 'topup-dialog-title-wrap');
          const heading = el('h2', 'Top-up points deduction');
          heading.id = 'deduction-dialog-title';
          const subtitle = el('p', 'Set points deducted per approved top-up.', 'topup-dialog-subtitle');
          titleWrap.append(heading, subtitle);

          const closeBtn = el('button', '×', 'topup-dialog-close');
          closeBtn.type = 'button';
          closeBtn.setAttribute('aria-label', 'Close dialog');
          header.append(titleWrap, closeBtn);

          const body = el('div', undefined, 'topup-dialog-body');
          const deductionLabel = el('label', 'Deduction per approved top-up');
          const amountWrap = el('div', undefined, 'topup-amount-field');
          const deductionInput = document.createElement('input');
          deductionInput.name = 'deduction_points';
          deductionInput.type = 'number';
          deductionInput.min = '0';
          deductionInput.step = '0.01';
          deductionInput.required = true;
          deductionInput.inputMode = 'decimal';
          deductionInput.value = Number(currentPoints || 0).toFixed(2);
          amountWrap.append(deductionInput, el('span', 'pts', 'topup-amount-unit'));
          deductionLabel.append(amountWrap);
          body.append(deductionLabel);

          const actions = el('div', undefined, 'topup-dialog-actions');
          const cancelBtn = el('button', 'Cancel', 'button button-quiet');
          const saveBtn = el('button', 'Save deduction', 'button button-primary');
          cancelBtn.type = 'button';
          saveBtn.type = 'submit';
          actions.append(cancelBtn, saveBtn);

          form.append(header, body, actions);
          dialog.append(form);
          document.body.append(dialog);

          let settled = false;
          const finish = () => {
            if (settled) return;
            settled = true;
            dialog.close();
            dialog.addEventListener('close', () => {
              dialog.remove();
              resolve();
            }, { once: true });
          };

          closeBtn.addEventListener('click', finish);
          cancelBtn.addEventListener('click', finish);
          dialog.addEventListener('click', (event) => {
            if (event.target === dialog) finish();
          });
          dialog.addEventListener('cancel', (event) => {
            event.preventDefault();
            finish();
          });
          dialog.addEventListener('close', () => {
            if (!settled) {
              settled = true;
              dialog.remove();
              resolve();
            }
          });

          form.addEventListener('submit', async (event) => {
            event.preventDefault();
            if (!form.reportValidity()) return;

            saveBtn.disabled = true;
            cancelBtn.disabled = true;
            closeBtn.disabled = true;
            saveBtn.textContent = 'Saving…';

            try {
              await request('admin/earnings/topup-settings.php', {
                method: 'POST',
                body: { deduction_points: deductionInput.value },
              });
              settled = true;
              dialog.close();
              dialog.addEventListener('close', () => {
                dialog.remove();
                resolve();
              }, { once: true });
              showToast('Top-up points deduction saved.');
              await onSaved();
            } catch (error) {
              showToast(error.message, true);
              saveBtn.disabled = false;
              cancelBtn.disabled = false;
              closeBtn.disabled = false;
              saveBtn.textContent = 'Save deduction';
            }
          });

          dialog.showModal();
          deductionInput.focus();
          deductionInput.select();
        });
      }

      function confirmSignOut() {
        const dialog = el('dialog', undefined, 'ceo-confirm-dialog');
        dialog.setAttribute('aria-labelledby', 'ceo-sign-out-title');

        const title = el('h2', 'Sign out?');
        title.id = 'ceo-sign-out-title';
        const message = el('p', 'Are you sure you want to sign out?');
        const actions = el('div', undefined, 'ceo-confirm-actions');

        const noBtn = el('button', 'No', 'button button-quiet');
        const yesBtn = el('button', 'Yes', 'button button-primary');
        noBtn.type = 'button';
        yesBtn.type = 'button';

        actions.append(noBtn, yesBtn);
        dialog.append(title, message, actions);
        document.body.append(dialog);

        return new Promise((resolve) => {
          let finished = false;
          const finish = (confirmed) => {
            if (finished) return;
            finished = true;
            dialog.close();
            dialog.remove();
            resolve(confirmed);
          };

          noBtn.addEventListener('click', () => finish(false));
          yesBtn.addEventListener('click', () => finish(true));
          dialog.addEventListener('cancel', (event) => {
            event.preventDefault();
            finish(false);
          });
          dialog.addEventListener('click', (event) => {
            if (event.target === dialog) finish(false);
          });

          dialog.showModal();
        });
      }

      /* ----------------------------------------------------------------------
         4. Main Top-up Module Loader
         ---------------------------------------------------------------------- */
      async function loadTopupModule() {
        const [points, earnings] = await Promise.all([
          request('admin/points.php'),
          request('admin/earnings.php'),
        ]);

        // Deduction Settings Button (opens modal on click)
        const deductionBar = el('div', undefined, 'topup-deduction');
        const editDeductionBtn = el('button', 'Top-up deduction', 'button button-primary');
        editDeductionBtn.type = 'button';
        editDeductionBtn.addEventListener('click', () =>
          openDeductionDialog(earnings.settings.deduction_points, loadTopupModule)
        );
        deductionBar.append(editDeductionBtn);

        // Accounts Table Card
        const accountsCard = el('section', undefined, 'card');
        accountsCard.append(el('h3', 'Give points'));

        const searchInput = document.createElement('input');
        searchInput.type = 'search';
        searchInput.placeholder = 'Search accounts';
        searchInput.autocomplete = 'off';
        searchInput.setAttribute('aria-label', 'Search rider and commuter accounts');

        const pageSizeSelect = document.createElement('select');
        pageSizeSelect.setAttribute('aria-label', 'Number of accounts to show');
        [10, 25, 50, 100].forEach((size) => {
          const option = el('option', String(size));
          option.value = String(size);
          pageSizeSelect.append(option);
        });
        pageSizeSelect.value = '100';

        const showControl = el('label', 'Show');
        showControl.append(pageSizeSelect);

        const searchControl = el('label', 'Search:');
        searchControl.append(searchInput);

        const controls = el('div', undefined, 'account-table-controls');
        controls.append(showControl, searchControl);

        const resultsContainer = el('div', undefined, 'account-results');
        const footerContainer = el('div', undefined, 'account-table-footer');
        accountsCard.append(controls, resultsContainer, footerContainer);

        let currentPage = 0;

        function renderAccounts() {
          const query = searchInput.value;
          const ranked = points.accounts
            .map((account) => ({ account, score: accountSearchScore(account, query) }))
            .filter((item) => item.score !== null)
            .sort((a, b) => a.score - b.score || a.account.name.localeCompare(b.account.name));

          const size = Number(pageSizeSelect.value);
          const pageCount = Math.max(1, Math.ceil(ranked.length / size));
          currentPage = Math.min(currentPage, pageCount - 1);

          const start = currentPage * size;
          const visible = ranked.slice(start, start + size);

          const rows = visible.map(({ account }, index) => {
            const roleBadge = el('span', account.role === 'CLP' ? 'Rider' : 'Commuter', 'account-role');
            const addLoadBtn = el('button', 'Add Load', 'button button-primary');
            addLoadBtn.type = 'button';
            addLoadBtn.addEventListener('click', () => openAddLoadDialog(account, loadTopupModule));

            return [
              String(account.user_id).padStart(4, '0'),
              account.name,
              account.email,
              roleBadge,
              el('strong', Number(account.balance).toFixed(2)),
              addLoadBtn,
            ];
          });

          resultsContainer.replaceChildren(
            buildTable(['Account ID', 'Account Name', 'Email', 'Account Type', 'Balance', 'Actions'], rows)
          );

          const first = ranked.length ? start + 1 : 0;
          const last = Math.min(start + visible.length, ranked.length);

          const paging = el('div', undefined, 'account-page-actions');
          const prevBtn = el('button', 'Previous', 'button button-quiet');
          const nextBtn = el('button', 'Next', 'button button-quiet');
          prevBtn.type = 'button';
          nextBtn.type = 'button';
          prevBtn.disabled = currentPage === 0;
          nextBtn.disabled = currentPage >= pageCount - 1;

          prevBtn.addEventListener('click', () => {
            currentPage--;
            renderAccounts();
          });
          nextBtn.addEventListener('click', () => {
            currentPage++;
            renderAccounts();
          });

          paging.append(prevBtn, el('span', `Page ${currentPage + 1} of ${pageCount}`), nextBtn);
          footerContainer.replaceChildren(
            el('span', `Showing ${first} to ${last} of ${ranked.length} accounts`),
            paging
          );
        }

        searchInput.addEventListener('input', () => {
          currentPage = 0;
          renderAccounts();
        });
        pageSizeSelect.addEventListener('change', () => {
          currentPage = 0;
          renderAccounts();
        });
        renderAccounts();

        const stack = el('div', undefined, 'topup-stack');
        stack.append(deductionBar, accountsCard);
        contentEl.replaceChildren(stack);
      }

      /* ----------------------------------------------------------------------
         5. Navigation Layout Switcher (Sidebar vs. Header)
         ---------------------------------------------------------------------- */
      function initNavLayoutSwitcher() {
        const storageKey = 'ibs-ceo-navigation-layout';
        const nav = document.querySelector('#workspace .navigation');
        const topbar = document.querySelector('.topbar');
        const buttons = document.querySelectorAll('[data-nav-layout]');
        if (!nav || !topbar || !contentEl || !buttons.length) return;

        const placeholder = el('div', undefined, 'ceo-nav-placeholder');
        placeholder.setAttribute('aria-hidden', 'true');

        function applyLayout(mode, save = false) {
          const isHeader = mode === 'header';
          if (isHeader) {
            nav.classList.add('ceo-header-navigation');
            contentEl.before(placeholder);
            topbar.append(nav);
          } else {
            nav.classList.remove('ceo-header-navigation');
            placeholder.remove();
            contentEl.before(nav);
          }

          document.body.classList.toggle('ceo-nav-in-header', isHeader);
          topbar.classList.toggle('has-ceo-header-navigation', isHeader);
          buttons.forEach((btn) => {
            btn.setAttribute('aria-pressed', String(btn.dataset.navLayout === mode));
          });

          if (save) {
            try {
              localStorage.setItem(storageKey, mode);
            } catch {}
          }
        }

        let savedMode = 'sidebar';
        try {
          if (localStorage.getItem(storageKey) === 'header') savedMode = 'header';
        } catch {}

        applyLayout(savedMode);
        buttons.forEach((btn) => {
          btn.addEventListener('click', () => applyLayout(btn.dataset.navLayout, true));
        });
      }

      /* ----------------------------------------------------------------------
         6. Auth & Bootstrap
         ---------------------------------------------------------------------- */
      initNavLayoutSwitcher();

      signOutBtn.addEventListener('click', async () => {
        if (!(await confirmSignOut())) return;
        try {
          if (token) await request('auth/logout.php', { method: 'POST' });
        } catch (error) {
          showToast(`Session revoke failed. ${error.message}`, true);
        } finally {
          sessionStorage.removeItem(TOKEN_KEY);
          window.location.assign(adminRoot);
        }
      });

      if (!token) {
        window.location.replace(adminRoot);
        return;
      }

      request('auth/me.php')
        .then(async (res) => {
          if (res.user.role !== 'CEO') {
            const roleDirs = { AXMA: 'AXMA', AEX: 'EXA', NAV: 'NAV', BCS: 'BCS', BNK: 'BNK' };
            sessionStorage.removeItem(TOKEN_KEY);
            const target = roleDirs[res.user.role]
              ? new URL(`${roleDirs[res.user.role]}/dashboard`, adminRoot)
              : adminRoot;
            window.location.replace(target);
            return;
          }
          userEl.textContent = `${res.user.first_name} ${res.user.last_name}`;
          await loadTopupModule();
        })
        .catch((error) => {
          sessionStorage.removeItem(TOKEN_KEY);
          showToast(error.message, true);
          window.location.replace(adminRoot);
        });
    })();
  </script>

  <script src="{{ $assetPrefix }}ceo-profile.js" nonce="{{ request()->attributes->get('cspNonce') }}" defer></script>
</body>
</html>