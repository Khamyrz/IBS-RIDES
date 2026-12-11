<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#f5f4ee">
    <meta name="description" content="IBS-RIDES is the community ride hailing service from Assurances & Communities. Commuters and riders moving together.">
    <title>IBS-RIDES — Community Ride Hailing by Assurances &amp; Communities</title>
    <style>
        :root {
            color-scheme: light;
            --ink: #102a3a;
            --ink-soft: #425764;
            --paper: #f5f4ee;
            --white: #fffefa;
            --blue: #1769e0;
            --blue-dark: #1252b4;
            --blue-tint: #e9f1fb;
            --green: #b7ee76;
            --green-tint: #e7f5d6;
            --line: #d9dedb;
            --font: Inter, "Segoe UI", "Helvetica Neue", Arial, sans-serif;
        }

        *, *::before, *::after { box-sizing: border-box; }

        html { scroll-behavior: smooth; scroll-padding-top: 90px; }

        body {
            margin: 0;
            background: var(--paper);
            color: var(--ink);
            font-family: var(--font);
            line-height: 1.5;
            -webkit-font-smoothing: antialiased;
        }

        a { color: inherit; }
        a:focus-visible, summary:focus-visible, button:focus-visible {
            outline: 3px solid #f0ad37;
            outline-offset: 4px;
        }

        img, svg { max-width: 100%; }

        .shell { width: min(1200px, calc(100% - 64px)); margin: 0 auto; }

        /* ---------- Buttons ---------- */
        .button {
            display: inline-flex;
            min-height: 52px;
            align-items: center;
            justify-content: center;
            padding: 0 24px;
            border: 2px solid var(--blue);
            border-radius: 8px;
            background: var(--blue);
            color: #fff;
            font-size: 14px;
            font-weight: 750;
            text-decoration: none;
            white-space: nowrap;
            transition: background-color 160ms ease, border-color 160ms ease, color 160ms ease;
        }
        .button:hover { background: var(--blue-dark); border-color: var(--blue-dark); }
        .button-outline { background: transparent; color: var(--blue-dark); }
        .button-outline:hover { background: var(--blue-tint); color: var(--blue-dark); border-color: var(--blue-dark); }
        .button-small { min-height: 42px; padding: 0 18px; font-size: 13px; }
        .button-light { background: var(--green); border-color: var(--green); color: var(--ink); }
        .button-light:hover { background: #c8f58e; border-color: #c8f58e; }

        /* ---------- Header ---------- */
        .site-header {
            position: sticky;
            top: 0;
            z-index: 50;
            border-bottom: 1px solid var(--line);
            background: rgb(245 244 238 / 94%);
            backdrop-filter: blur(10px);
        }
        .header-inner {
            min-height: 78px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 24px;
        }
        .brand { display: inline-flex; align-items: center; gap: 12px; text-decoration: none; }
        .brand-mark {
            display: grid;
            width: 42px;
            height: 42px;
            place-items: center;
            border-radius: 12px;
            background: var(--ink);
            color: var(--green);
            font-size: 14px;
            font-weight: 800;
            letter-spacing: -.5px;
        }
        .brand-name { display: block; font-size: 16px; font-weight: 800; letter-spacing: -.03em; }
        .brand-caption { display: block; color: var(--ink-soft); font-size: 11px; font-weight: 600; }

        .nav-links { display: flex; align-items: center; gap: 26px; margin: 0; padding: 0; list-style: none; }
        .nav-links a {
            color: var(--ink-soft);
            font-size: 13px;
            font-weight: 700;
            text-decoration: none;
            transition: color 160ms ease;
        }
        .nav-links a:hover { color: var(--blue); }
        .nav-actions { display: flex; align-items: center; gap: 10px; }

        .menu-toggle {
            display: none;
            width: 44px;
            height: 44px;
            padding: 0;
            border: 1px solid var(--line);
            border-radius: 8px;
            background: var(--white);
            cursor: pointer;
        }
        .menu-toggle span, .menu-toggle span::before, .menu-toggle span::after {
            display: block;
            width: 18px;
            height: 2px;
            margin: 0 auto;
            background: var(--ink);
            content: "";
            position: relative;
        }
        .menu-toggle span::before { position: absolute; top: -6px; left: 0; }
        .menu-toggle span::after { position: absolute; top: 6px; left: 0; }

        /* ---------- Hero ---------- */
        .hero {
            display: grid;
            grid-template-columns: minmax(0, 1.05fr) minmax(340px, .95fr);
            align-items: center;
            gap: clamp(40px, 7vw, 96px);
            padding: 72px 0 84px;
        }
        h1 {
            max-width: 650px;
            margin: 0;
            font-size: clamp(40px, 5.2vw, 68px);
            font-weight: 780;
            letter-spacing: -.06em;
            line-height: 1.02;
        }
        .hero-copy {
            max-width: 520px;
            margin: 24px 0 0;
            color: var(--ink-soft);
            font-size: 18px;
            line-height: 1.7;
        }
        .hero-actions { display: flex; flex-wrap: wrap; gap: 14px; margin-top: 32px; }

        .journey-art {
            position: relative;
            min-height: 420px;
            overflow: hidden;
            border-radius: 14px;
            background: #dce8e0;
            isolation: isolate;
        }
        .journey-art::before, .journey-art::after {
            position: absolute;
            z-index: -1;
            border: 1px solid rgb(16 42 58 / 12%);
            border-radius: 50%;
            content: "";
        }
        .journey-art::before { width: 430px; height: 430px; top: -160px; left: -102px; }
        .journey-art::after { width: 340px; height: 340px; right: -120px; bottom: -180px; }
        .route-map { position: absolute; inset: 20px 0 0; width: 100%; height: calc(100% - 20px); }
        .route-card {
            position: absolute;
            right: 24px;
            bottom: 24px;
            left: 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 18px;
            padding: 17px 19px;
            border: 1px solid rgb(255 255 255 / 75%);
            border-radius: 10px;
            background: rgb(255 254 250 / 95%);
            box-shadow: 0 12px 32px rgb(16 42 58 / 10%);
        }
        .route-card strong { display: block; font-size: 15px; letter-spacing: -.02em; }
        .route-card small { display: block; margin-top: 3px; color: var(--ink-soft); font-size: 12px; }
        .route-badge {
            flex: 0 0 auto;
            padding: 8px 12px;
            border-radius: 6px;
            background: var(--green-tint);
            color: #355b20;
            font-size: 12px;
            font-weight: 800;
        }

        /* ---------- Sections ---------- */
        section { scroll-margin-top: 90px; }
        .section { padding: 88px 0; }
        .section-white { background: var(--white); border-top: 1px solid var(--line); border-bottom: 1px solid var(--line); }
        h2 {
            margin: 0;
            font-size: clamp(30px, 3.8vw, 44px);
            font-weight: 770;
            letter-spacing: -.05em;
            line-height: 1.08;
        }
        .section-intro { max-width: 640px; margin: 16px 0 0; color: var(--ink-soft); font-size: 17px; line-height: 1.7; }
        .center { text-align: center; }
        .center .section-intro { margin-left: auto; margin-right: auto; }

        .split {
            display: grid;
            grid-template-columns: 1fr 1fr;
            align-items: center;
            gap: clamp(40px, 7vw, 96px);
        }
        .split p { color: var(--ink-soft); font-size: 17px; line-height: 1.75; margin: 18px 0 0; }
        .split p strong { color: var(--ink); }
        .split .button { margin-top: 28px; }

        .panel {
            padding: 36px;
            border-radius: 14px;
            background: var(--ink);
            color: #fff;
        }
        .panel h3 { margin: 0 0 18px; font-size: 22px; letter-spacing: -.03em; color: var(--green); }
        .panel ul { margin: 0; padding: 0; list-style: none; }
        .panel li { padding: 14px 0; border-top: 1px solid rgb(255 255 255 / 14%); font-size: 16px; }

        /* Pillar cards */
        .cards { display: grid; grid-template-columns: repeat(3, 1fr); gap: 22px; margin-top: 48px; }
        .card {
            padding: 32px;
            border: 1px solid var(--line);
            border-radius: 14px;
            background: var(--paper);
        }
        .card-icon {
            display: grid;
            width: 48px;
            height: 48px;
            place-items: center;
            margin-bottom: 20px;
            border-radius: 12px;
            background: var(--blue-tint);
            color: var(--blue);
        }
        .card h3 { margin: 0 0 10px; font-size: 20px; letter-spacing: -.03em; }
        .card p { margin: 0; color: var(--ink-soft); font-size: 15px; line-height: 1.7; }

        /* Highlight */
        .highlight {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: clamp(32px, 6vw, 80px);
            align-items: center;
        }
        .tags { display: flex; flex-wrap: wrap; gap: 10px; margin: 24px 0 0; padding: 0; list-style: none; }
        .tags li {
            padding: 9px 14px;
            border-radius: 999px;
            background: var(--green-tint);
            color: #355b20;
            font-size: 14px;
            font-weight: 700;
        }
        .phone {
            width: min(280px, 100%);
            margin: 0 auto;
            padding: 12px;
            border-radius: 36px;
            background: var(--ink);
            box-shadow: 0 24px 50px rgb(16 42 58 / 22%);
        }
        .phone-screen { overflow: hidden; border-radius: 26px; background: #dce8e0; }
        .phone-top { padding: 18px 18px 8px; font-size: 13px; font-weight: 800; }
        .phone-top span { display: block; margin-top: 2px; color: var(--ink-soft); font-size: 11px; font-weight: 600; }
        .phone-map { display: block; width: 100%; height: auto; }
        .phone-card { margin: 0 12px 14px; padding: 14px; border-radius: 12px; background: var(--white); }
        .phone-card strong { display: block; font-size: 13px; }
        .phone-card small { color: var(--ink-soft); font-size: 11px; }

        /* Membership */
        .member-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 22px; margin: 44px auto 0; max-width: 820px; text-align: left; }
        .check-list { margin: 0; padding: 28px 30px; border: 1px solid var(--line); border-radius: 14px; background: var(--paper); list-style: none; }
        .check-list li { position: relative; padding: 10px 0 10px 32px; font-size: 16px; font-weight: 650; }
        .check-list li::before {
            position: absolute;
            top: 12px;
            left: 0;
            width: 22px;
            height: 22px;
            border-radius: 50%;
            background: var(--blue) url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='white' stroke-width='3' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpath d='M6 12.5l4 4 8-9'/%3E%3C/svg%3E") center / 14px no-repeat;
            content: "";
        }
        .center .button { margin-top: 36px; }

        /* FAQ */
        .faq { max-width: 820px; margin: 44px auto 0; }
        .faq details { border-bottom: 1px solid var(--line); }
        .faq summary {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            padding: 22px 0;
            cursor: pointer;
            font-size: 18px;
            font-weight: 720;
            letter-spacing: -.02em;
            list-style: none;
        }
        .faq summary::-webkit-details-marker { display: none; }
        .faq summary::after {
            flex: 0 0 auto;
            width: 28px;
            height: 28px;
            border-radius: 50%;
            background: var(--blue-tint);
            color: var(--blue-dark);
            font-size: 20px;
            line-height: 28px;
            text-align: center;
            content: "+";
        }
        .faq details[open] summary::after { content: "–"; }
        .faq details p { margin: 0 0 24px; max-width: 720px; color: var(--ink-soft); font-size: 16px; line-height: 1.75; }

        /* CTA */
        .cta-band { padding: 88px 0; background: var(--ink); color: #fff; text-align: center; }
        .cta-band h2 { max-width: 760px; margin: 0 auto; }
        .cta-band p { max-width: 600px; margin: 18px auto 0; color: #c3d0d8; font-size: 17px; line-height: 1.7; }
        .cta-band .button { margin-top: 32px; }

        /* Footer */
        .site-footer { padding: 64px 0 28px; background: #0b1f2b; color: #c3d0d8; }
        .footer-grid { display: grid; grid-template-columns: 1.4fr 1fr 1fr 1.4fr; gap: 40px; }
        .site-footer .brand-name { color: #fff; }
        .site-footer .brand-caption { color: #9fb2bd; }
        .site-footer .brand-mark { background: var(--green); color: var(--ink); }
        .footer-about { max-width: 300px; margin: 18px 0 0; font-size: 14px; line-height: 1.7; }
        .site-footer h4 { margin: 0 0 16px; color: #fff; font-size: 15px; font-weight: 750; }
        .site-footer ul { margin: 0; padding: 0; list-style: none; }
        .site-footer li { margin-bottom: 10px; font-size: 14px; }
        .site-footer a { text-decoration: none; }
        .site-footer a:hover { color: var(--green); }
        .footer-bottom {
            display: flex;
            flex-wrap: wrap;
            justify-content: space-between;
            gap: 10px;
            margin-top: 48px;
            padding-top: 24px;
            border-top: 1px solid rgb(255 255 255 / 12%);
            font-size: 13px;
        }

        /* ---------- Responsive ---------- */
        @media (max-width: 960px) {
            .menu-toggle { display: block; }
            .nav-links {
                position: absolute;
                top: 100%;
                right: 0;
                left: 0;
                display: none;
                flex-direction: column;
                align-items: flex-start;
                gap: 0;
                padding: 8px 32px 20px;
                border-bottom: 1px solid var(--line);
                background: var(--paper);
            }
            .nav-links.open { display: flex; }
            .nav-links li { width: 100%; }
            .nav-links a { display: block; padding: 14px 0; border-bottom: 1px solid var(--line); font-size: 15px; }
            .nav-actions .button-outline { display: none; }
            .footer-grid { grid-template-columns: 1fr 1fr; }
        }

        @media (max-width: 800px) {
            .shell { width: min(100% - 40px, 640px); }
            .hero, .split, .highlight { grid-template-columns: 1fr; }
            .hero { gap: 40px; padding: 48px 0 56px; }
            .section { padding: 64px 0; }
            .cards { grid-template-columns: 1fr; }
            .member-grid { grid-template-columns: 1fr; }
            .journey-art { min-height: 340px; }
        }

        @media (max-width: 580px) {
            .shell { width: calc(100% - 36px); }
            .header-inner { min-height: 68px; }
            .nav-links { padding: 8px 18px 20px; }
            .nav-actions .button-small { display: none; }
            .brand-caption { display: none; }
            .hero-copy { font-size: 16px; }
            .hero-actions .button { width: 100%; }
            .route-badge { display: none; }
            .panel { padding: 26px; }
            .footer-grid { grid-template-columns: 1fr; gap: 32px; }
        }

        @media (prefers-reduced-motion: reduce) {
            html { scroll-behavior: auto; }
            *, *::before, *::after { transition-duration: .01ms !important; }
        }
    </style>
</head>
<body>
    <header class="site-header">
        <div class="shell header-inner">
            <a class="brand" href="/" aria-label="IBS-RIDES home">
                <span class="brand-mark" aria-hidden="true">IBS</span>
                <span>
                    <span class="brand-name">IBS-RIDES</span>
                    <span class="brand-caption">by Assurances &amp; Communities</span>
                </span>
            </a>

            <nav aria-label="Primary">
                <ul class="nav-links" id="nav-links">
                    <li><a href="#home">Home</a></li>
                    <li><a href="#about">About us</a></li>
                    <li><a href="#rides">Community rides</a></li>
                    <li><a href="#membership">Membership</a></li>
                    <li><a href="#how-it-works">How it works</a></li>
                    <li><a href="#faq">FAQ</a></li>
                    <li><a href="#contact">Contact us</a></li>
                </ul>
            </nav>

            <div class="nav-actions">
                <a class="button button-outline button-small" href="https://ibs-apps.com" target="_blank" rel="noopener noreferrer">Login</a>
                <a class="button button-small" href="https://ibs-apps.com" target="_blank" rel="noopener noreferrer">Become a member</a>
                <button class="menu-toggle" type="button" aria-label="Open menu" aria-expanded="false" aria-controls="nav-links"><span></span></button>
            </div>
        </div>
    </header>

    <main id="home">
        <!-- Hero -->
        <div class="shell">
            <section class="hero" aria-labelledby="hero-title">
                <div>
                    <h1 id="hero-title">A community that moves together, one ride at a time.</h1>
                    <p class="hero-copy">
                        IBS-RIDES is the ride hailing service of Assurances &amp; Communities. We bring commuters and riders into one community, so every trip is safer, fairer, and more connected.
                    </p>
                    <div class="hero-actions">
                        <a class="button" href="https://ibs-apps.com" target="_blank" rel="noopener noreferrer">Become a member</a>
                        <a class="button button-outline" href="#about">Learn more</a>
                    </div>
                </div>

                <div class="journey-art" role="img" aria-label="Illustrated route connecting a neighborhood to a shared destination">
                    <svg class="route-map" viewBox="0 0 520 360" aria-hidden="true" focusable="false">
                        <g fill="none" stroke="#fffefa" stroke-linecap="round" stroke-width="15">
                            <path d="M-25 80 C45 80 37 168 115 168 S183 80 255 80 S326 166 383 166 S454 73 548 73"/>
                            <path d="M-20 260 C65 260 65 213 130 213 S205 278 274 278 S350 203 413 203 S473 258 540 258"/>
                        </g>
                        <g fill="none" stroke="#bfd1c5" stroke-dasharray="2 12" stroke-linecap="round" stroke-width="2">
                            <path d="M-25 80 C45 80 37 168 115 168 S183 80 255 80 S326 166 383 166 S454 73 548 73"/>
                            <path d="M-20 260 C65 260 65 213 130 213 S205 278 274 278 S350 203 413 203 S473 258 540 258"/>
                        </g>
                        <path d="M93 266 C117 236 129 218 157 183 C191 141 222 155 258 124 C290 96 320 92 351 106 C379 119 390 149 417 164" fill="none" stroke="#1769e0" stroke-linecap="round" stroke-linejoin="round" stroke-width="5"/>
                        <circle cx="93" cy="266" r="13" fill="#fffefa"/>
                        <circle cx="93" cy="266" r="6" fill="#1769e0"/>
                        <circle cx="417" cy="164" r="20" fill="#b7ee76" opacity=".45"/>
                        <circle cx="417" cy="164" r="10" fill="#102a3a"/>
                        <path d="M411 164h12M417 158v12" stroke="#fffefa" stroke-linecap="round" stroke-width="2"/>
                        <g fill="#eaf1e9">
                            <circle cx="52" cy="128" r="6"/><circle cx="207" cy="236" r="5"/>
                            <circle cx="302" cy="182" r="6"/><circle cx="470" cy="113" r="5"/>
                        </g>
                    </svg>
                    <div class="route-card">
                        <span>
                            <strong>More than a ride. A connection.</strong>
                            <small>Commuters and riders, one community.</small>
                        </span>
                        <span class="route-badge">IBS-RIDES</span>
                    </div>
                </div>
            </section>
        </div>

        <!-- Why -->
        <section class="section section-white" id="about" aria-labelledby="why-title">
            <div class="shell split">
                <div>
                    <h2 id="why-title">Why do commuters and riders need IBS-RIDES?</h2>
                    <p><strong>Getting around should not be a struggle.</strong> Commuters wait too long, pay unpredictable prices, and never know who is behind the wheel. Riders work hard on the road and often feel like just another account number.</p>
                    <p>IBS-RIDES exists so both sides are treated as members of one community, with people at the center of every trip.</p>
                    <a class="button" href="https://ibs-apps.com" target="_blank" rel="noopener noreferrer">About IBS-RIDES</a>
                </div>
                <div class="panel">
                    <h3>Built around people</h3>
                    <ul>
                        <li>Commuters find a ride for everyday trips</li>
                        <li>Riders connect with ride requests</li>
                        <li>Members are part of the A&amp;C community</li>
                        <li>One online account for everything</li>
                    </ul>
                </div>
            </div>
        </section>

        <!-- Pillars -->
        <section class="section" id="rides" aria-labelledby="pillars-title">
            <div class="shell center">
                <h2 id="pillars-title">Moving people. Strengthening communities.</h2>
                <p class="section-intro">IBS-RIDES is built on dependable everyday rides, fair opportunity for riders, and transparent technology.</p>

                <div class="cards" style="text-align:left">
                    <article class="card">
                        <div class="card-icon" aria-hidden="true">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="7" r="4"/><path d="M4 21c0-4.4 3.6-8 8-8s8 3.6 8 8"/></svg>
                        </div>
                        <h3>For commuters</h3>
                        <p>Find a ride for the everyday trips that keep life moving: work, school, errands, and home.</p>
                    </article>
                    <article class="card">
                        <div class="card-icon" aria-hidden="true">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 16l1.5-5.5A2 2 0 0 1 8.4 9h7.2a2 2 0 0 1 1.9 1.5L19 16"/><path d="M3 16h18v3H3z"/><circle cx="7.5" cy="19" r="1"/><circle cx="16.5" cy="19" r="1"/></svg>
                        </div>
                        <h3>For riders</h3>
                        <p>Connect with ride requests and make every journey count as part of a community that backs you.</p>
                    </article>
                    <article class="card">
                        <div class="card-icon" aria-hidden="true">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="6" y="2" width="12" height="20" rx="3"/><path d="M11 18h2"/></svg>
                        </div>
                        <h3>IBS online platform</h3>
                        <p>One online account to manage your membership and rides, so everything stays simple, secure, and accountable.</p>
                    </article>
                </div>
            </div>
        </section>

        <!-- Highlight -->
        <section class="section section-white" aria-labelledby="highlight-title">
            <div class="shell highlight">
                <div>
                    <h2 id="highlight-title">Community rides that keep everyone moving</h2>
                    <p class="section-intro">Ride hailing is the core of IBS-RIDES. Members connect through the platform to request and take rides, built on the same community spirit as Assurances &amp; Communities.</p>
                    <ul class="tags">
                        <li>Everyday commutes</li>
                        <li>Ride requests for riders</li>
                        <li>Community-first service</li>
                    </ul>
                    <p style="margin-top:28px"><a class="button button-outline" href="https://ibs-apps.com" target="_blank" rel="noopener noreferrer">Learn more</a></p>
                </div>

                <div class="phone" aria-hidden="true">
                    <div class="phone-screen">
                        <div class="phone-top">IBS-RIDES<span>Your route today</span></div>
                        <svg class="phone-map" viewBox="0 0 260 220" focusable="false">
                            <rect width="260" height="220" fill="#dce8e0"/>
                            <g fill="none" stroke="#fffefa" stroke-linecap="round" stroke-width="10">
                                <path d="M-10 50 C30 50 40 100 80 100 S140 40 190 40 S240 80 270 70"/>
                                <path d="M-10 160 C40 160 60 130 100 140 S170 180 270 150"/>
                            </g>
                            <path d="M40 170 C70 130 90 120 120 100 C150 80 180 70 215 60" fill="none" stroke="#1769e0" stroke-linecap="round" stroke-width="4"/>
                            <circle cx="40" cy="170" r="9" fill="#fffefa"/><circle cx="40" cy="170" r="4" fill="#1769e0"/>
                            <circle cx="215" cy="60" r="12" fill="#b7ee76" opacity=".6"/><circle cx="215" cy="60" r="6" fill="#102a3a"/>
                        </svg>
                        <div class="phone-card">
                            <strong>Ride on its way</strong>
                            <small>Connected through your IBS account</small>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- Technology -->
        <section class="section" id="how-it-works" aria-labelledby="tech-title">
            <div class="shell center">
                <h2 id="tech-title">Technology that makes community rides possible</h2>
                <p class="section-intro">The IBS online platform is what powers IBS-RIDES. It manages member accounts, connects commuters with riders, and keeps every transaction clear and traceable, so community rides stay simple, efficient, and accountable.</p>
            </div>
        </section>

        <!-- Membership -->
        <section class="section section-white" id="membership" aria-labelledby="member-title">
            <div class="shell center">
                <h2 id="member-title">Membership made simple</h2>
                <p class="section-intro">Membership is open to commuters and riders who want to be part of a community built on mutual support and fair, people-first rides.</p>

                <div class="member-grid">
                    <ul class="check-list">
                        <li>Open to commuters and riders</li>
                        <li>Part of the A&amp;C community</li>
                        <li>One account for everything</li>
                    </ul>
                    <ul class="check-list">
                        <li>Quick online sign-up</li>
                        <li>Personal online account</li>
                        <li>Support when you need it</li>
                    </ul>
                </div>

                <a class="button" href="https://ibs-apps.com" target="_blank" rel="noopener noreferrer">Become a member</a>
            </div>
        </section>

        <!-- FAQ -->
        <section class="section" id="faq" aria-labelledby="faq-title">
            <div class="shell center">
                <h2 id="faq-title">Frequently asked questions</h2>
                <p class="section-intro">Everything you need to know about IBS-RIDES and Assurances &amp; Communities.</p>

                <div class="faq" style="text-align:left">
                    <details>
                        <summary>What is IBS-RIDES?</summary>
                        <p>IBS-RIDES is the community ride hailing service of Assurances &amp; Communities (A&amp;C). It connects commuters who need a ride with riders who provide one, all through the IBS online platform.</p>
                    </details>
                    <details>
                        <summary>What is A&amp;C?</summary>
                        <p>Assurances &amp; Communities is a non-profit community organization built on mutual support. IBS-RIDES brings that same community spirit to everyday transportation.</p>
                    </details>
                    <details>
                        <summary>Who can join IBS-RIDES?</summary>
                        <p>Commuters and riders who want to be part of the community can sign up as members through the IBS online platform.</p>
                    </details>
                    <details>
                        <summary>Why do I need an online account?</summary>
                        <p>Your personal account is how you join, request or take rides, and keep a record of your activity in one secure place.</p>
                    </details>
                    <details>
                        <summary>How do I become a member?</summary>
                        <p>Select Become a member on this page. You will be taken to the IBS online platform, where you can create your account and get started.</p>
                    </details>
                    <details>
                        <summary>Where can I get help?</summary>
                        <p>Reach out using the contact details at the bottom of this page and the team will point you in the right direction.</p>
                    </details>
                </div>
            </div>
        </section>

        <!-- CTA -->
        <section class="cta-band" aria-labelledby="cta-title">
            <div class="shell">
                <h2 id="cta-title">Your next journey starts with belonging</h2>
                <p>Join a community built on fair rides, shared effort, and people who look out for each other. Together, we move forward.</p>
                <a class="button button-light" href="https://ibs-apps.com" target="_blank" rel="noopener noreferrer">Become a member</a>
            </div>
        </section>
    </main>

    <footer class="site-footer" id="contact">
        <div class="shell">
            <div class="footer-grid">
                <div>
                    <a class="brand" href="/" aria-label="IBS-RIDES home">
                        <span class="brand-mark" aria-hidden="true">IBS</span>
                        <span>
                            <span class="brand-name">IBS-RIDES</span>
                            <span class="brand-caption">by Assurances &amp; Communities</span>
                        </span>
                    </a>
                    <p class="footer-about">Community ride hailing for commuters and riders, powered by the IBS online platform.</p>
                </div>

                <div>
                    <h4>Sitemap</h4>
                    <ul>
                        <li><a href="#home">Home</a></li>
                        <li><a href="#about">About us</a></li>
                        <li><a href="#rides">Community rides</a></li>
                        <li><a href="#membership">Membership</a></li>
                        <li><a href="#how-it-works">How it works</a></li>
                        <li><a href="#faq">FAQ</a></li>
                    </ul>
                </div>

                <div>
                    <h4>Members</h4>
                    <ul>
                        <li><a href="https://ibs-apps.com" target="_blank" rel="noopener noreferrer">Login</a></li>
                        <li><a href="https://ibs-apps.com" target="_blank" rel="noopener noreferrer">Become a member</a></li>
                        <li><a href="https://assurancesandcommunities.com/" target="_blank" rel="noopener noreferrer">Assurances &amp; Communities</a></li>
                    </ul>
                </div>

                <div>
                    <h4>Contact information</h4>
                    <ul>
                        <li>0956 031 1684</li>
                        <li><a href="mailto:hello@assurancesandcommunities.com">hello@assurancesandcommunities.com</a></li>
                        <li>Head Office, Highway, Basak, Cebu City 6000, Cebu</li>
                    </ul>
                </div>
            </div>

            <div class="footer-bottom">
                <span>&copy; {{ date('Y') }} IBS-RIDES. A service of Assurances &amp; Communities, Inc.</span>
                <span>Better journeys, together.</span>
            </div>
        </div>
    </footer>

    <script>
        (function () {
            var toggle = document.querySelector('.menu-toggle');
            var links = document.getElementById('nav-links');
            if (!toggle || !links) return;

            function setOpen(open) {
                links.classList.toggle('open', open);
                toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
                toggle.setAttribute('aria-label', open ? 'Close menu' : 'Open menu');
            }

            toggle.addEventListener('click', function () {
                setOpen(!links.classList.contains('open'));
            });

            links.addEventListener('click', function (e) {
                if (e.target.tagName === 'A') setOpen(false);
            });
        })();
    </script>
</body>
</html>