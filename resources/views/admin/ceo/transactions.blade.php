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
       4. UI Components (Cards, Metrics, Buttons, Tables)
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

    .dashboard-metrics {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
      gap: 12px;
    }

    .metric-card { min-height: 0; padding: 14px 16px; }
    .metric-card strong { display: block; color: #0066cc; font-size: 28px; line-height: 1; }
    .metric-card span { display: block; margin-top: 6px; color: var(--muted); font-size: 13px; }

    .button {
      min-height: 36px;
      padding: 6px 14px;
      border: 1px solid transparent;
      border-radius: 4px;
      font-weight: 700;
    }

    .button-primary { background: #0066cc; border-color: #0066cc; color: #fff; }
    .button-primary:hover { background: #004c99; border-color: #004c99; }
    .button-quiet { border-color: #d2d2d2; background: #fff; color: #151515; }
    .button-quiet:hover { background: #f5f5f5; }
    .button-soft { border-color: #bfdbfe; background: #eff6ff; color: #0066cc; }
    .button-danger { border-color: #f0d2d2; background: #fff5f5; color: var(--danger); }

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

    .row-actions {
      display: flex;
      align-items: center;
      gap: 6px;
      flex-wrap: nowrap;
      width: max-content;
    }

    .row-actions .button {
      min-height: 24px;
      padding: 3px 8px;
      border-radius: 3px;
      font-size: 10px;
      white-space: nowrap;
    }

    .row-actions .badge { white-space: nowrap; }

    /* ==========================================================================
       5. Transactions Toolbar & Dropdown Menu (Date / Month / Year)
       ========================================================================== */
    .view-toolbar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      flex-wrap: wrap;
      margin: 0;
    }

    .view-dropdown {
      position: relative;
      display: inline-block;
    }

    .view-dropdown-trigger {
      display: inline-flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      min-width: 168px;
      padding: 7px 12px;
      border: 1px solid #d1d5db;
      border-bottom-color: #8a8d90;
      border-radius: 2px;
      background: #fff;
      color: #151515;
      font-size: 13px;
      font-weight: 700;
      box-shadow: none;
      transition: border-color .15s ease, color .15s ease, background .15s ease;
    }

    .view-dropdown-trigger:hover,
    .view-dropdown-trigger[aria-expanded="true"] {
      border-color: #cbd5e1;
      color: #3b82f6;
      background: #f8faff;
    }

    .view-dropdown-trigger svg {
      width: 14px;
      height: 14px;
      color: var(--muted);
      transition: transform .18s ease, color .15s ease;
    }

    .view-dropdown-trigger[aria-expanded="true"] svg {
      transform: rotate(180deg);
      color: #3b82f6;
    }

    .view-dropdown-menu {
      position: absolute;
      top: calc(100% + 6px);
      left: 0;
      z-index: 40;
      min-width: 210px;
      padding: 8px 0;
      border: 1px solid #eef2f6;
      border-radius: 10px;
      background: #fff;
      box-shadow: 0 14px 36px rgb(15 23 42 / 12%), 0 2px 8px rgb(15 23 42 / 5%);
    }

    .view-dropdown-item {
      display: flex;
      align-items: center;
      justify-content: space-between;
      width: 100%;
      padding: 12px 20px;
      border: 0;
      background: transparent;
      color: #475569;
      font-size: 13px;
      font-weight: 650;
      text-align: left;
      white-space: nowrap;
      transition: background .14s ease, color .14s ease;
    }

    .view-dropdown-item:hover,
    .view-dropdown-item:focus-visible {
      background: #f1f5fe;
      color: #3b82f6;
      outline: none;
    }

    .view-dropdown-item.active {
      background: #eff4ff;
      color: #3b82f6;
    }

    .view-filters {
      display: flex;
      align-items: center;
      gap: 10px;
      flex-wrap: wrap;
    }

    .view-date-field {
      display: flex;
      align-items: center;
      gap: 8px;
      color: var(--muted);
      font-size: 13px;
      font-weight: 700;
    }

    .view-date-field input {
      width: auto;
      padding: 6px 10px;
      border: 1px solid #d1d5db;
      border-bottom-color: #8a8d90;
      border-radius: 2px;
      background: #fff;
      color: #151515;
      font: inherit;
    }
    .view-date-field input:focus {
      outline: none;
      border-bottom: 2px solid #0066cc;
    }

    .filter-chip {
      display: inline-flex;
      align-items: center;
      gap: 8px;
      padding: 5px 6px 5px 12px;
      border: 1px solid #b8d7d1;
      border-radius: 999px;
      background: #eaf5f2;
      color: #14514b;
      font-size: 12px;
      font-weight: 750;
    }

    .filter-chip-clear {
      padding: 3px 9px;
      border: 0;
      border-radius: 999px;
      background: #fff;
      color: #14514b;
      font: inherit;
      font-size: 12px;
      font-weight: 750;
      cursor: pointer;
    }

    /* ==========================================================================
       6. Transaction Cells, Receipts & Dialogs
       ========================================================================== */
    .transaction-account-type {
      display: inline-flex;
      align-items: center;
      color: #0f172a;
      font-size: 12.5px;
      font-weight: 800;
    }

    .transaction-account-cell { display: grid; gap: 4px; }
    .transaction-account-cell .transaction-account-type { width: max-content; }
    .amount-cell { display: grid; gap: 2px; }
    .amount-reversed { color: var(--danger); font-size: 12px; font-weight: 700; white-space: nowrap; }

    .proof-trigger {
      width: auto;
      min-height: 0;
      padding: 6px 12px;
      line-height: 1.2;
      font-size: 13px;
      white-space: nowrap;
    }

    .transaction-dialog,
    .ceo-confirm-dialog {
      max-width: none;
      border: 1px solid #d2d2d2;
      background: #fff;
      color: #151515;
      box-shadow: 0 24px 80px rgb(15 23 42 / 25%);
    }

    .transaction-dialog {
      width: min(480px, calc(100vw - 32px));
      padding: 0;
      border-radius: 6px;
    }

    .transaction-dialog::backdrop { background: rgb(15 23 42 / 52%); backdrop-filter: blur(2px); }
    .transaction-dialog-form { margin: 0; padding: 22px; }

    .transaction-dialog-header {
      display: flex;
      align-items: flex-start;
      justify-content: space-between;
      gap: 16px;
      margin-bottom: 14px;
    }

    .transaction-dialog-header h2 { margin: 0; font-size: 20px; }

    .transaction-dialog-context {
      margin: 0 0 16px;
      padding: 12px 14px;
      border: 1px solid var(--line);
      border-radius: 10px;
      background: var(--canvas);
      color: var(--muted);
      font-size: 13px;
      line-height: 1.6;
    }

    .transaction-dialog-context strong { color: var(--ink); }

    .transaction-dialog-field {
      display: grid;
      gap: 7px;
      margin: 0 0 16px;
      color: var(--muted);
      font-size: 13px;
      font-weight: 700;
    }

    .transaction-confirm {
      display: flex;
      align-items: flex-start;
      gap: 9px;
      margin: 0 0 16px;
      color: var(--ink);
      font-size: 13px;
      font-weight: 650;
    }

    .transaction-confirm input { width: auto; accent-color: var(--danger); }

    .transaction-dialog-actions {
      display: flex;
      justify-content: flex-end;
      gap: 8px;
      margin-top: 18px;
    }

    .transaction-dialog-actions .button { min-width: 92px; }
    .transaction-dialog-actions .button-danger-solid {
      border-color: var(--danger);
      background: var(--danger);
      color: #fff;
    }
    .transaction-dialog-actions .button-danger-solid:hover { filter: brightness(.92); }

    .transaction-receipt {
      display: grid;
      gap: 0;
      margin: 0 0 16px;
      padding: 12px 14px;
      border: 1px solid var(--line);
      border-radius: 10px;
      background: var(--canvas);
      font-size: 13px;
    }

    .transaction-receipt-heading {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      margin-bottom: 8px;
      color: var(--ink);
      font-weight: 800;
    }

    .transaction-receipt-row {
      display: flex;
      justify-content: space-between;
      gap: 16px;
      padding: 5px 0;
      color: var(--muted);
    }

    .transaction-receipt-row span:last-child {
      text-align: right;
      color: var(--ink);
      font-weight: 650;
      overflow-wrap: anywhere;
    }

    .transaction-receipt-row.transaction-receipt-total {
      margin-top: 5px;
      padding-top: 10px;
      border-top: 1px solid var(--line);
      font-size: 15px;
    }

    .transaction-receipt-location { color: var(--primary) !important; }
    .transaction-receipt .transaction-account-type { margin: 2px 0 8px; }

    /* Proof Modal */
    .proof-dialog { width: min(760px, calc(100vw - 32px)); overflow: hidden; }
    .proof-shell { display: flex; flex-direction: column; max-height: calc(100vh - 48px); }
    .proof-header {
      display: flex;
      align-items: flex-start;
      justify-content: space-between;
      gap: 16px;
      padding: 18px 24px 14px;
      border-bottom: 1px solid #e2e8f0;
    }
    .proof-title h2 { margin: 0; font-size: 20px; font-weight: 700; color: #151515; }
    .proof-title p { margin: 4px 0 0; color: var(--muted); font-size: 13px; overflow-wrap: anywhere; }

    .proof-close {
      display: grid;
      flex: 0 0 auto;
      place-items: center;
      width: 32px;
      height: 32px;
      padding: 0;
      border: 0;
      border-radius: 4px;
      background: transparent;
      color: var(--muted);
      font-size: 22px;
      line-height: 1;
      transition: background .15s, color .15s;
    }
    .proof-close:hover, .proof-close:focus-visible { background: #f1f5f9; color: #151515; }

    .proof-meta {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(130px, 1fr));
      gap: 12px;
      margin: 0;
      padding: 12px 24px;
      border-bottom: 1px solid #e2e8f0;
      background: #fafafa;
    }

    .proof-meta-item { display: grid; gap: 3px; min-width: 0; }
    .proof-meta-item span:first-child {
      color: var(--muted);
      font-size: 10.5px;
      font-weight: 800;
      letter-spacing: .04em;
      text-transform: uppercase;
    }
    .proof-meta-item span:last-child {
      color: #151515;
      font-size: 13.5px;
      font-weight: 700;
      overflow-wrap: anywhere;
    }

    .proof-stage {
      position: relative;
      display: grid;
      place-items: center;
      min-height: 260px;
      max-height: 60vh;
      overflow: auto;
      padding: 18px;
      background: #f8fafc;
    }

    .proof-stage img {
      display: block;
      max-width: 100%;
      max-height: calc(60vh - 36px);
      border: 1px solid #e2e8f0;
      border-radius: 4px;
      box-shadow: 0 4px 16px rgb(15 23 42 / 8%);
      cursor: zoom-in;
    }
    .proof-stage img.zoomed { max-width: none; max-height: none; cursor: zoom-out; }
    .proof-stage iframe { display: block; width: 100%; height: 60vh; border: 1px solid #e2e8f0; border-radius: 4px; background: #fff; }

    .proof-spinner {
      width: 34px;
      height: 34px;
      border: 3px solid #cbd5e1;
      border-top-color: #0066cc;
      border-radius: 50%;
      animation: proof-spin .8s linear infinite;
    }
    @keyframes proof-spin { to { transform: rotate(360deg); } }

    .proof-message { margin: 0; color: var(--muted); font-size: 13px; text-align: center; }
    .proof-footer {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      padding: 14px 24px;
      border-top: 1px solid #e2e8f0;
      background: #fff;
    }
    .proof-hint { color: var(--muted); font-size: 12px; }
    .proof-footer-actions { display: flex; gap: 8px; margin-left: auto; }
    .proof-footer-actions .button {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      text-decoration: none;
      white-space: nowrap;
    }

    /* Confirm Sign Out Dialog */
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

    /* Toast & Floating Eye Toggle */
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
    .ceo-eye-toggle:hover, .ceo-eye-toggle:focus-visible {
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
    .ceo-eye-toggle .eye-closed { opacity: 1; transition: opacity .18s ease; }
    .ceo-eye-toggle:hover .eye-open,
    .ceo-eye-toggle:hover .eye-pupil,
    .ceo-eye-toggle:focus-visible .eye-open,
    .ceo-eye-toggle:focus-visible .eye-pupil,
    .ceo-eye-toggle:active .eye-open,
    .ceo-eye-toggle:active .eye-pupil { opacity: 1; transform: scaleY(1); }
    .ceo-eye-toggle:hover .eye-closed,
    .ceo-eye-toggle:focus-visible .eye-closed,
    .ceo-eye-toggle:active .eye-closed { opacity: 0; }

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
      .proof-footer { flex-direction: column; align-items: stretch; }
      .proof-footer-actions { flex-direction: column-reverse; margin-left: 0; }
      .proof-hint { text-align: center; }
      .transaction-dialog-actions { flex-direction: column-reverse; }
      .transaction-dialog-actions .button { width: 100%; }
    }

    @media (max-width: 480px) {
      .account-area { gap: 6px; font-size: 12px; }
      .account-area .button { padding: 7px 9px; }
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
          <h1>Transactions</h1>
        </div>
      </section>

      <nav class="navigation" aria-label="CEO pages">
        <a class="navigation-link" href="../CEO/dashboard">Dashboard</a>
        <a class="navigation-link" href="../CEO/accounts">Accounts</a>
        <a class="navigation-link" href="../CEO/reports">Reports</a>
        <a class="navigation-link" href="../CEO/top-up">Top-up</a>
        <a class="navigation-link active" href="../CEO/transactions">Transactions</a>
      </nav>

      <section id="ceo-content" class="module-content">
        <p class="empty">Loading top-up requests…</p>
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
         1. Configuration, State & DOM References
         ---------------------------------------------------------------------- */
      const TOKEN_KEY = 'ibs-token';
      const token = sessionStorage.getItem(TOKEN_KEY);
      const adminRoot = new URL('../', window.location.href);
      const apiRoot = new URL('../api/', adminRoot);

      const contentEl = document.getElementById('ceo-content');
      const toastEl = document.getElementById('ceo-toast');
      const userEl = document.getElementById('ceo-user');
      const signOutBtn = document.getElementById('ceo-sign-out');

      const VIEWS = ['Date', 'Month', 'Year'];
      const PERIOD_PATTERN = /^\d{4}(-\d{2}(-\d{2})?)?$/;
      const state = { view: 'Date', period: '' };
      const placeLookups = new Map();

      let allRows = [];
      let toastTimer = null;

      // Initialize view state from URL query params
      (() => {
        const params = new URLSearchParams(window.location.search);
        const view = params.get('view');
        const period = params.get('period') || '';
        if (VIEWS.includes(view)) state.view = view;
        if (state.view !== 'Year' && PERIOD_PATTERN.test(period)) state.period = period;
      })();

      /* ----------------------------------------------------------------------
         2. Helpers (Toast, API, DOM, Formatting)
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

      function metric(title, value) {
        const node = el('section', undefined, 'card metric-card');
        node.append(el('strong', value), el('span', title));
        return node;
      }

      function card(title, body) {
        const section = el('section', undefined, 'card');
        section.append(el('h3', title));
        if (body) section.append(body);
        return section;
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

      function actionButton(label, callback, className = 'button button-soft') {
        const btn = el('button', label, className);
        btn.type = 'button';
        btn.addEventListener('click', async () => {
          btn.disabled = true;
          try {
            await callback(btn);
          } catch (error) {
            showToast(error.message, true);
          } finally {
            btn.disabled = false;
          }
        });
        return btn;
      }

      function closeDialog(dialog, invoker) {
        dialog.close();
        if (invoker instanceof HTMLElement) {
          invoker.disabled = false;
          invoker.focus();
        }
      }

      const dayKey = (row) => String(row.created_at || '').slice(0, 10);
      const money = (value) =>
        Number(value || 0).toLocaleString('en-PH', {
          minimumFractionDigits: 2,
          maximumFractionDigits: 2,
        });

      function formatTransactionTime(value) {
        if (!value) return '—';
        const timestamp = new Date(`${String(value).replace(' ', 'T')}Z`);
        if (Number.isNaN(timestamp.getTime())) return value;
        return new Intl.DateTimeFormat('en-PH', {
          timeZone: 'Asia/Manila',
          day: 'numeric',
          month: 'long',
          year: 'numeric',
          hour: 'numeric',
          minute: '2-digit',
        }).format(timestamp);
      }

      function periodLabel(key) {
        let date;
        let options;
        if (/^\d{4}$/.test(key)) return key;
        if (/^\d{4}-\d{2}$/.test(key)) {
          date = new Date(`${key}-01T00:00:00Z`);
          options = { month: 'long', year: 'numeric' };
        } else if (/^\d{4}-\d{2}-\d{2}$/.test(key)) {
          date = new Date(`${key}T00:00:00Z`);
          options = { day: 'numeric', month: 'long', year: 'numeric' };
        } else {
          return 'Unknown date';
        }
        return Number.isNaN(date.getTime())
          ? key
          : new Intl.DateTimeFormat('en-PH', { timeZone: 'UTC', ...options }).format(date);
      }

      /* ----------------------------------------------------------------------
         3. Receipt & Location Helpers
         ---------------------------------------------------------------------- */
      function accountTypeBadge(row) {
        return el('span', row.account_type || 'Unknown account type', 'transaction-account-type');
      }

      function receiptRow(label, value, className = '') {
        const rowEl = el('div', undefined, `transaction-receipt-row ${className}`.trim());
        rowEl.append(el('span', label), el('span', value));
        return rowEl;
      }

      function topupReceipt(row) {
        const receipt = el('div', undefined, 'transaction-receipt');
        const heading = el('div', undefined, 'transaction-receipt-heading');
        heading.append(el('span', 'Top-up receipt'), el('span', row.status, 'badge'));

        receipt.append(
          heading,
          accountTypeBadge(row),
          receiptRow('Order ID', row.reference),
          receiptRow('Nickname', row.nickname),
          receiptRow('Account ID', `#${row.user_id}`),
          receiptRow('Email', row.email),
          receiptRow('Item Name', 'Points top-up'),
          receiptRow('Status', row.status),
          receiptRow('Amount sent', `₱${row.amount}`),
          receiptRow('Top-up deduction', `${row.points_deducted || '0.00'} pts`),
          receiptRow('Transaction time', formatTransactionTime(row.created_at)),
          receiptRow('Payment method', row.channel_name),
          receiptRow('Send to', row.channel_account_number),
          receiptRow(
            'Current location',
            row.has_current_location ? 'Loading place…' : 'Not shared',
            'transaction-receipt-location'
          ),
          receiptRow('Total', `₱${row.amount}`, 'transaction-receipt-total')
        );
        return receipt;
      }

      async function loadCurrentLocation(userId, labelEl, showErrors = false) {
        const key = String(userId);
        if (!placeLookups.has(key)) {
          placeLookups.set(
            key,
            request(`admin/topup/location.php?user_id=${encodeURIComponent(key)}`)
              .then((res) => res.label || 'Place unavailable')
              .catch((err) => {
                placeLookups.delete(key);
                throw err;
              })
          );
        }
        try {
          labelEl.textContent = await placeLookups.get(key);
        } catch (error) {
          labelEl.textContent = 'Place unavailable';
          if (showErrors) showToast(`Could not load the current place. ${error.message}`, true);
        }
      }

      function topupAccountCell(row) {
        const cell = el('div', undefined, 'transaction-account-cell');
        cell.append(el('span', `${row.nickname} · ${row.email}`), accountTypeBadge(row));
        return cell;
      }

      /* ----------------------------------------------------------------------
         4. Dialogs (Proof, Complete, Revert, Reject, Sign Out)
         ---------------------------------------------------------------------- */
      function openProofDialog(row, invoker) {
        return new Promise((resolve) => {
          const proofUrl = new URL(row.proof_path, apiRoot).toString();
          const isPdf = /\.pdf($|[?#])/i.test(String(row.proof_path));

          const dialog = el('dialog', undefined, 'transaction-dialog proof-dialog');
          dialog.setAttribute('aria-labelledby', 'transaction-proof-title');

          const shell = el('div', undefined, 'proof-shell');
          const header = el('div', undefined, 'proof-header');
          const title = el('div', undefined, 'proof-title');
          const heading = el('h2', 'Payment proof');
          heading.id = 'transaction-proof-title';
          title.append(heading, el('p', row.reference));

          const closeX = el('button', '×', 'proof-close');
          closeX.type = 'button';
          closeX.setAttribute('aria-label', 'Close proof');
          header.append(title, closeX);

          const meta = el('div', undefined, 'proof-meta');
          [
            ['Account', row.nickname],
            ['Amount', `₱${row.amount}`],
            ['Channel', row.channel_name],
            ['Status', row.status],
          ].forEach(([label, value]) => {
            const item = el('div', undefined, 'proof-meta-item');
            item.append(el('span', label), el('span', value || '—'));
            meta.append(item);
          });

          const stage = el('div', undefined, 'proof-stage');
          stage.append(el('div', undefined, 'proof-spinner'));

          if (isPdf) {
            const frame = document.createElement('iframe');
            frame.title = `Payment proof for ${row.reference}`;
            frame.style.display = 'none';
            frame.addEventListener('load', () => stage.replaceChildren(frame), { once: true });
            stage.append(frame);
            frame.src = proofUrl;
          } else {
            const img = document.createElement('img');
            img.alt = `Payment proof for ${row.reference}`;
            img.addEventListener('load', () => stage.replaceChildren(img), { once: true });
            img.addEventListener(
              'error',
              () =>
                stage.replaceChildren(
                  el('p', 'The proof could not be displayed. Try opening it in a new tab.', 'proof-message')
                ),
              { once: true }
            );
            img.addEventListener('click', () => img.classList.toggle('zoomed'));
            img.src = proofUrl;
          }

          const footer = el('div', undefined, 'proof-footer');
          footer.append(el('span', isPdf ? '' : 'Click the image to zoom in or out.', 'proof-hint'));

          const actions = el('div', undefined, 'proof-footer-actions');
          const openLink = el('a', 'Open in new tab', 'button button-soft');
          openLink.href = proofUrl;
          openLink.target = '_blank';
          openLink.rel = 'noopener noreferrer';

          const closeBtn = el('button', 'Close', 'button button-primary');
          closeBtn.type = 'button';
          actions.append(openLink, closeBtn);
          footer.append(actions);

          shell.append(header, meta, stage, footer);
          dialog.append(shell);
          document.body.append(dialog);

          closeX.addEventListener('click', () => dialog.close());
          closeBtn.addEventListener('click', () => dialog.close());
          dialog.addEventListener('click', (event) => {
            if (event.target === dialog) dialog.close();
          });
          dialog.addEventListener('close', () => {
            dialog.remove();
            if (invoker instanceof HTMLElement) invoker.focus();
            resolve();
          });

          dialog.showModal();
          closeBtn.focus();
        });
      }

      function openCompleteDialog(row, invoker) {
        return new Promise((resolve) => {
          const dialog = el('dialog', undefined, 'transaction-dialog');
          dialog.setAttribute('aria-labelledby', 'transaction-complete-title');
          dialog.setAttribute('aria-describedby', 'transaction-complete-context');

          const form = el('form', undefined, 'transaction-dialog-form');
          const header = el('div', undefined, 'transaction-dialog-header');
          const heading = el('h2', 'Complete top-up');
          heading.id = 'transaction-complete-title';
          header.append(heading);

          const context = el('div');
          context.id = 'transaction-complete-context';
          const receipt = topupReceipt(row);
          context.append(receipt);

          const locationLabel = receipt.querySelector('.transaction-receipt-location span:last-child');
          if (Number(row.has_current_location)) loadCurrentLocation(row.user_id, locationLabel, true);

          const field = el('label', undefined, 'transaction-dialog-field');
          field.append(document.createTextNode('Points awarded'));

          const input = el('input');
          input.type = 'number';
          input.name = 'amount';
          input.required = true;
          input.min = '0.01';
          input.step = '0.01';
          input.inputMode = 'decimal';
          input.value = String(row.points_awarded || row.amount);
          input.setAttribute('aria-describedby', 'transaction-complete-help');

          const help = el('span', 'Enter the positive points amount to credit.', 'muted');
          help.id = 'transaction-complete-help';
          field.append(input, help);

          const actions = el('div', undefined, 'transaction-dialog-actions');
          const cancelBtn = el('button', 'Cancel', 'button button-quiet');
          const submitBtn = el('button', 'Complete', 'button button-primary');
          cancelBtn.type = 'button';
          submitBtn.type = 'submit';
          actions.append(cancelBtn, submitBtn);

          form.append(header, context, field, actions);
          dialog.append(form);
          document.body.append(dialog);

          let settled = false;
          const finish = () => {
            if (settled) return;
            settled = true;
            closeDialog(dialog, invoker);
            dialog.addEventListener('close', () => {
              dialog.remove();
              resolve();
            }, { once: true });
          };

          cancelBtn.addEventListener('click', finish);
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

            try {
              const response = await request('admin/topup/decide.php', {
                method: 'POST',
                body: { request_id: Number(row.id), decision: 'complete', amount: input.value },
              });
              settled = true;
              closeDialog(dialog, invoker);
              dialog.addEventListener('close', () => {
                dialog.remove();
                resolve();
              }, { once: true });
              showToast(`Top-up completed. ${response.request.points_amount} points credited.`);
              await loadTransactions();
            } catch (error) {
              showToast(error.message, true);
              submitBtn.disabled = false;
              cancelBtn.disabled = false;
              settled = false;
            }
          });

          dialog.showModal();
          input.focus();
          input.select();
        });
      }

      function openRevertDialog(row, invoker) {
        return new Promise((resolve) => {
          const dialog = el('dialog', undefined, 'transaction-dialog');
          dialog.setAttribute('aria-labelledby', 'transaction-revert-title');
          dialog.setAttribute('aria-describedby', 'transaction-revert-context');

          const form = el('form', undefined, 'transaction-dialog-form');
          const header = el('div', undefined, 'transaction-dialog-header');
          const heading = el('h2', 'Reverse top-up points');
          heading.id = 'transaction-revert-title';
          header.append(heading);

          const context = el('div');
          context.id = 'transaction-revert-context';
          const receipt = topupReceipt(row);
          context.append(receipt);

          const locationLabel = receipt.querySelector('.transaction-receipt-location span:last-child');
          if (Number(row.has_current_location)) loadCurrentLocation(row.user_id, locationLabel, true);
          context.append(el('p', `This will debit ${row.points_amount} points from this account.`, 'transaction-dialog-context'));

          const confirmLabel = el('label', undefined, 'transaction-confirm');
          const checkbox = document.createElement('input');
          checkbox.type = 'checkbox';
          checkbox.required = true;
          confirmLabel.append(checkbox, document.createTextNode(`I confirm reversing the points for ${row.reference}.`));

          const field = el('label', undefined, 'transaction-dialog-field');
          field.append(document.createTextNode('Reason (optional)'));
          const reason = el('textarea');
          reason.name = 'note';
          reason.rows = 3;
          reason.maxLength = 255;
          reason.value = 'Reverted by administrator';
          reason.setAttribute('aria-describedby', 'transaction-revert-help');

          const help = el('span', 'Maximum 255 characters.', 'muted');
          help.id = 'transaction-revert-help';
          field.append(reason, help);

          const actions = el('div', undefined, 'transaction-dialog-actions');
          const cancelBtn = el('button', 'Cancel', 'button button-quiet');
          const submitBtn = el('button', 'Reverse points', 'button button-danger-solid');
          cancelBtn.type = 'button';
          submitBtn.type = 'submit';
          actions.append(cancelBtn, submitBtn);

          form.append(header, context, confirmLabel, field, actions);
          dialog.append(form);
          document.body.append(dialog);

          let settled = false;
          const finish = () => {
            if (settled) return;
            settled = true;
            closeDialog(dialog, invoker);
            dialog.addEventListener('close', () => {
              dialog.remove();
              resolve();
            }, { once: true });
          };

          cancelBtn.addEventListener('click', finish);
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

            try {
              const response = await request('admin/points/revert.php', {
                method: 'POST',
                body: { transaction_id: Number(row.point_transaction_id), note: reason.value },
              });
              settled = true;
              closeDialog(dialog, invoker);
              dialog.addEventListener('close', () => {
                dialog.remove();
                resolve();
              }, { once: true });
              showToast(`Top-up points reversed. New balance: ${response.balance}.`);
              await loadTransactions();
            } catch (error) {
              showToast(error.message, true);
              submitBtn.disabled = false;
              cancelBtn.disabled = false;
              settled = false;
            }
          });

          dialog.showModal();
          checkbox.focus();
        });
      }

      function openRejectDialog(row, invoker) {
        return new Promise((resolve) => {
          const dialog = el('dialog', undefined, 'transaction-dialog');
          dialog.setAttribute('aria-labelledby', 'transaction-reject-title');
          dialog.setAttribute('aria-describedby', 'transaction-reject-context');

          const form = el('form', undefined, 'transaction-dialog-form');
          const header = el('div', undefined, 'transaction-dialog-header');
          const heading = el('h2', 'Reject top-up');
          heading.id = 'transaction-reject-title';
          header.append(heading);

          const context = el('div');
          context.id = 'transaction-reject-context';
          const receipt = topupReceipt(row);
          context.append(receipt);

          const locationLabel = receipt.querySelector('.transaction-receipt-location span:last-child');
          if (Number(row.has_current_location)) loadCurrentLocation(row.user_id, locationLabel, true);

          const confirmLabel = el('label', undefined, 'transaction-confirm');
          const checkbox = document.createElement('input');
          checkbox.type = 'checkbox';
          checkbox.required = true;
          confirmLabel.append(checkbox, document.createTextNode(`I confirm rejection of ${row.reference}.`));

          const field = el('label', undefined, 'transaction-dialog-field');
          field.append(document.createTextNode('Reason (optional)'));
          const reason = el('textarea');
          reason.name = 'note';
          reason.rows = 3;
          reason.maxLength = 255;
          reason.value = 'Rejected by administrator';
          reason.setAttribute('aria-describedby', 'transaction-reject-help');

          const help = el('span', 'Maximum 255 characters.', 'muted');
          help.id = 'transaction-reject-help';
          field.append(reason, help);

          const actions = el('div', undefined, 'transaction-dialog-actions');
          const cancelBtn = el('button', 'Cancel', 'button button-quiet');
          const submitBtn = el('button', 'Reject', 'button button-danger-solid');
          cancelBtn.type = 'button';
          submitBtn.type = 'submit';
          actions.append(cancelBtn, submitBtn);

          form.append(header, context, confirmLabel, field, actions);
          dialog.append(form);
          document.body.append(dialog);

          let settled = false;
          const finish = () => {
            if (settled) return;
            settled = true;
            closeDialog(dialog, invoker);
            dialog.addEventListener('close', () => {
              dialog.remove();
              resolve();
            }, { once: true });
          };

          cancelBtn.addEventListener('click', finish);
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

            try {
              await request('admin/topup/decide.php', {
                method: 'POST',
                body: { request_id: Number(row.id), decision: 'reject', note: reason.value },
              });
              settled = true;
              closeDialog(dialog, invoker);
              dialog.addEventListener('close', () => {
                dialog.remove();
                resolve();
              }, { once: true });
              showToast('Top-up rejected.');
              await loadTransactions();
            } catch (error) {
              showToast(error.message, true);
              submitBtn.disabled = false;
              cancelBtn.disabled = false;
              settled = false;
            }
          });

          dialog.showModal();
          checkbox.focus();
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
         5. View Switching, Summary Calculations & Rendering
         ---------------------------------------------------------------------- */
      function syncUrl() {
        const url = new URL(window.location.href);
        url.searchParams.set('view', state.view);
        if (state.period) url.searchParams.set('period', state.period);
        else url.searchParams.delete('period');
        window.history.replaceState(null, '', url);
      }

      function setView(view, period = '') {
        state.view = view;
        state.period = period;
        syncUrl();
        render();
      }

      let activeDropdownCleanup = null;

      function viewToolbar() {
        if (activeDropdownCleanup) {
          activeDropdownCleanup();
          activeDropdownCleanup = null;
        }

        const bar = el('div', undefined, 'view-toolbar');

        // Floating Dropdown Menu (Date View / Month View / Year View)
        const dropdown = el('div', undefined, 'view-dropdown');
        const trigger = el('button', undefined, 'view-dropdown-trigger');
        trigger.type = 'button';
        trigger.setAttribute('aria-haspopup', 'menu');
        trigger.setAttribute('aria-expanded', 'false');
        trigger.innerHTML = `<span>${state.view} View</span><svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 7.5L10 12.5L15 7.5"/></svg>`;

        const menu = el('div', undefined, 'view-dropdown-menu');
        menu.setAttribute('role', 'menu');
        menu.hidden = true;

        VIEWS.forEach((view) => {
          const item = el('button', `${view} View`, `view-dropdown-item${view === state.view ? ' active' : ''}`);
          item.type = 'button';
          item.setAttribute('role', 'menuitemradio');
          item.setAttribute('aria-checked', String(view === state.view));
          item.addEventListener('click', () => {
            menu.hidden = true;
            trigger.setAttribute('aria-expanded', 'false');
            setView(view);
          });
          menu.append(item);
        });

        function toggleMenu(open) {
          const nextState = typeof open === 'boolean' ? open : menu.hidden;
          menu.hidden = !nextState;
          trigger.setAttribute('aria-expanded', String(nextState));
        }

        trigger.addEventListener('click', (event) => {
          event.stopPropagation();
          toggleMenu();
        });

        const handleOutsideClick = (event) => {
          if (!dropdown.contains(event.target)) toggleMenu(false);
        };
        const handleKeydown = (event) => {
          if (event.key === 'Escape' && !menu.hidden) {
            toggleMenu(false);
            trigger.focus();
          }
        };

        document.addEventListener('click', handleOutsideClick);
        document.addEventListener('keydown', handleKeydown);
        activeDropdownCleanup = () => {
          document.removeEventListener('click', handleOutsideClick);
          document.removeEventListener('keydown', handleKeydown);
        };

        dropdown.append(trigger, menu);

        // Date Filter & Active Period Chip
        const filters = el('div', undefined, 'view-filters');
        if (state.view === 'Date') {
          const label = el('label', undefined, 'view-date-field');
          label.append(document.createTextNode('Date'));
          const input = document.createElement('input');
          input.type = 'date';
          input.value = state.period.length === 10 ? state.period : '';
          input.addEventListener('change', () => {
            state.period = input.value;
            syncUrl();
            render();
          });
          label.append(input);
          filters.append(label);
        }

        if (state.period) {
          const chip = el('span', undefined, 'filter-chip');
          chip.append(document.createTextNode(`Showing ${periodLabel(state.period)}`));
          const clearBtn = el('button', 'Clear', 'filter-chip-clear');
          clearBtn.type = 'button';
          clearBtn.addEventListener('click', () => setView(state.view));
          chip.append(clearBtn);
          filters.append(chip);
        }

        bar.append(dropdown, filters);
        return bar;
      }

      const blankTotals = () => ({
        requests: 0,
        pending: 0,
        completed: 0,
        reversed: 0,
        rejected: 0,
        gross: 0,
        reversedAmount: 0,
        points: 0,
      });

      function tally(totals, row) {
        totals.requests++;
        const amount = Number(row.amount || 0);
        if (row.status === 'Pending') {
          totals.pending++;
        } else if (row.status === 'Rejected') {
          totals.rejected++;
        } else if (row.status === 'Completed') {
          totals.gross += amount;
          if (Number(row.points_reverted)) {
            totals.reversed++;
            totals.reversedAmount += amount;
          } else {
            totals.completed++;
            totals.points += Number(row.points_amount || 0);
          }
        }
      }

      const netAmount = (totals) => totals.gross - totals.reversedAmount;

      function amountCell(amount, reversed, bold = false) {
        const cell = el('div', undefined, 'amount-cell');
        cell.append(bold ? el('strong', `₱${money(amount)}`) : el('span', `₱${money(amount)}`));
        if (reversed > 0) cell.append(el('small', `₱${money(reversed)} reversed`, 'amount-reversed'));
        return cell;
      }

      function rowAmountCell(row) {
        const reversed = row.status === 'Completed' && Number(row.points_reverted);
        const cell = el('div', undefined, 'amount-cell');
        cell.append(el('span', row.amount));
        if (reversed) cell.append(el('small', 'Reversed', 'amount-reversed'));
        return cell;
      }

      function detailRows(rows) {
        return rows.map((row) => {
          const actions = el('div', undefined, 'row-actions');
          if (row.status === 'Pending') {
            actions.append(
              actionButton('Complete', (invoker) => openCompleteDialog(row, invoker), 'button button-primary'),
              actionButton('Reject', (invoker) => openRejectDialog(row, invoker), 'button button-danger')
            );
          } else if (row.status === 'Completed' && row.point_transaction_id && !Number(row.points_reverted)) {
            actions.append(
              actionButton('Reverse points', (invoker) => openRevertDialog(row, invoker), 'button button-danger')
            );
          } else if (row.status === 'Completed' && Number(row.points_reverted)) {
            actions.append(el('span', 'Reversed', 'badge'));
          }

          const proof = row.proof_path
            ? actionButton('View proof', (invoker) => openProofDialog(row, invoker), 'button button-soft proof-trigger')
            : '—';

          return [
            row.reference,
            topupAccountCell(row),
            rowAmountCell(row),
            row.points_amount ?? '—',
            row.channel_name,
            proof,
            row.status,
            row.created_at,
            actions,
          ];
        });
      }

      function summaryTable(rows, view) {
        const length = view === 'Month' ? 7 : 4;
        const groups = new Map();
        const total = blankTotals();

        rows.forEach((row) => {
          const key = dayKey(row).slice(0, length) || 'Unknown';
          const group = groups.get(key) || blankTotals();
          tally(group, row);
          tally(total, row);
          groups.set(key, group);
        });

        const buildLine = (label, g, drill, bold = false) => {
          const text = (v) => (bold ? el('strong', v) : v);
          return [
            text(label),
            text(g.requests),
            text(g.pending),
            text(g.completed),
            text(g.reversed),
            text(g.rejected),
            amountCell(g.gross, g.reversedAmount, bold),
            text(`₱${money(g.reversedAmount)}`),
            text(`₱${money(netAmount(g))}`),
            text(money(g.points)),
            drill,
          ];
        };

        const body = [...groups.entries()]
          .sort((a, b) => b[0].localeCompare(a[0]))
          .map(([key, g]) =>
            buildLine(
              periodLabel(key),
              g,
              key.length === length
                ? actionButton(view === 'Month' ? 'View days' : 'View months', () =>
                    setView(view === 'Month' ? 'Date' : 'Month', key)
                  )
                : '—'
            )
          );

        if (body.length) body.push(buildLine('Total', total, '—', true));

        return buildTable(
          [
            view === 'Month' ? 'Month' : 'Year',
            'Requests',
            'Pending',
            'Completed',
            'Reversed',
            'Rejected',
            'Completed amount',
            'Reversed amount',
            'Net total',
            'Net points credited',
            'Details',
          ],
          body
        );
      }

      function render() {
        const rows = state.period ? allRows.filter((row) => dayKey(row).startsWith(state.period)) : allRows;
        const totals = blankTotals();
        rows.forEach((row) => tally(totals, row));

        const counts = el('div', undefined, 'dashboard-metrics');
        counts.append(
          metric('Waiting for review', totals.pending),
          metric('Completed', totals.completed),
          metric(`Reversed · ₱${money(totals.reversedAmount)}`, totals.reversed),
          metric('Rejected', totals.rejected),
          metric(
            `Net total · ₱${money(totals.gross)} − ₱${money(totals.reversedAmount)} reversed`,
            `₱${money(netAmount(totals))}`
          )
        );

        const titles = { Date: 'Top-up requests', Month: 'Monthly summary', Year: 'Yearly summary' };
        const body =
          state.view === 'Date'
            ? buildTable(
                ['Reference', 'Account', 'Amount', 'Points credited', 'Receive account', 'Proof', 'Status', 'Sent at', 'Actions'],
                detailRows(rows)
              )
            : summaryTable(rows, state.view);

        contentEl.replaceChildren(viewToolbar(), counts, card(titles[state.view], body));
      }

      async function loadTransactions() {
        const result = await request('admin/topup/requests.php');
        allRows = result.requests;
        render();
      }

      /* ----------------------------------------------------------------------
         6. Navigation Layout Switcher (Sidebar vs. Header)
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
         7. Auth & Bootstrap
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
          await loadTransactions();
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