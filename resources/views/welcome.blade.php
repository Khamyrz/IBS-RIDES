<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, minimum-scale=1, maximum-scale=1, user-scalable=no">
    <meta name="theme-color" content="#0a2342">
    <meta name="description" content="Ibs-Rides is the community ride hailing service from Assurances & Communities. Passengers and riders moving together.">
    <title>Ibs-Rides Community Ride Hailing by Assurances &amp; Communities</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Public+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            color-scheme: light;
            --ink: #111c28;
            --ink-soft: #4a5866;
            --navy: #0a2342;
            --navy-deep: #071a32;
            --paper: #f3f5f8;
            --white: #ffffff;
            --blue: #0f5bb5;
            --blue-dark: #0b4690;
            --blue-tint: #e6eef8;
            --amber: #f2b134;
            --amber-dark: #dc9c20;
            --line: #d6dce4;
            --font: "Public Sans", "Segoe UI", "Helvetica Neue", Arial, sans-serif;
            --radius: 4px;
        }

        *, *::before, *::after { box-sizing: border-box; }

        html { scroll-behavior: smooth; scroll-padding-top: 90px; }

        body {
            margin: 0;
            background: var(--white);
            color: var(--ink);
            font-family: var(--font);
            font-size: 16px;
            line-height: 1.6;
            -webkit-font-smoothing: antialiased;
        }

        a { color: inherit; }
        a:focus-visible, summary:focus-visible, button:focus-visible {
            outline: 3px solid var(--amber);
            outline-offset: 3px;
        }

        img, svg { max-width: 100%; }

        .shell { width: min(1160px, calc(100% - 64px)); margin: 0 auto; }

        /* ---------- Buttons ---------- */
        .button {
            display: inline-flex;
            min-height: 48px;
            align-items: center;
            justify-content: center;
            padding: 0 24px;
            border: 2px solid var(--blue);
            border-radius: var(--radius);
            background: var(--blue);
            color: #fff;
            font-size: 15px;
            font-weight: 600;
            text-decoration: none;
            white-space: nowrap;
            transition: background-color 150ms ease, border-color 150ms ease, color 150ms ease;
        }
        .button:hover { background: var(--blue-dark); border-color: var(--blue-dark); }
        .button-outline { background: transparent; color: var(--blue-dark); }
        .button-outline:hover { background: var(--blue-tint); color: var(--blue-dark); border-color: var(--blue-dark); }
        .button-small { min-height: 40px; padding: 0 18px; font-size: 14px; }
        .button-light { background: var(--amber); border-color: var(--amber); color: var(--navy-deep); }
        .button-light:hover { background: var(--amber-dark); border-color: var(--amber-dark); }

        /* ---------- Header ---------- */
        .site-header {
            position: sticky;
            top: 0;
            z-index: 50;
            border-bottom: 1px solid var(--line);
            background: var(--white);
        }
        .header-inner {
            width: min(1320px, calc(100% - 64px));
            min-height: 76px;
            display: grid;
            grid-template-columns: 1fr auto 1fr;
            align-items: center;
            gap: 24px;
        }
        .header-inner .brand { justify-self: start; }
        .header-inner nav { justify-self: center; }
        .brand { display: inline-flex; flex: 0 0 auto; align-items: center; gap: 12px; text-decoration: none; }
        .brand-mark {
            display: grid;
            width: 42px;
            height: 42px;
            place-items: center;
            border-bottom: 3px solid var(--amber);
            border-radius: var(--radius);
            background: var(--navy);
            color: #fff;
            font-size: 14px;
            font-weight: 800;
            letter-spacing: .02em;
        }
        .brand-name { display: block; font-size: 17px; font-weight: 800; letter-spacing: -.01em; line-height: 1.2; }
        .brand-caption { display: block; color: var(--ink-soft); font-size: 12px; font-weight: 500; white-space: nowrap; }

        .nav-links { display: flex; align-items: center; gap: 22px; margin: 0; padding: 0; list-style: none; }
        .nav-links a {
            white-space: nowrap;
            color: var(--ink-soft);
            font-size: 14px;
            font-weight: 500;
            text-decoration: none;
            transition: color 150ms ease;
        }
        .nav-links a:hover { color: var(--blue); }
        /* Only holds the mobile menu button now, so it is hidden on desktop */
        .nav-actions { display: none; flex: 0 0 auto; align-items: center; justify-content: flex-end; gap: 12px; justify-self: end; }
        .button svg { flex: 0 0 auto; margin-right: 8px; }

        .menu-toggle {
            display: none;
            width: 44px;
            height: 44px;
            padding: 0;
            border: 1px solid var(--line);
            border-radius: var(--radius);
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
        .hero-band { background: #1a1c1f; color: #fff; }
        .hero {
            display: grid;
            grid-template-columns: minmax(0, 1.05fr) minmax(340px, .95fr);
            align-items: center;
            gap: clamp(40px, 7vw, 88px);
            padding: 80px 0 88px;
        }
        h1 {
            max-width: 620px;
            margin: 0;
            font-size: clamp(36px, 4.8vw, 56px);
            font-weight: 800;
            letter-spacing: -.025em;
            line-height: 1.08;
        }
        .hero-copy {
            max-width: 500px;
            margin: 22px 0 0;
            color: #c4d2e2;
            font-size: 18px;
            line-height: 1.7;
        }
        .hero-actions { display: flex; flex-wrap: wrap; gap: 12px; margin-top: 32px; }
        .hero-band .button { background: var(--amber); border-color: var(--amber); color: var(--navy-deep); }
        .hero-band .button:hover { background: var(--amber-dark); border-color: var(--amber-dark); }
        .hero-band .button-outline { background: transparent; border-color: rgb(255 255 255 / 45%); color: #fff; }
        .hero-band .button-outline:hover { background: rgb(255 255 255 / 10%); border-color: #fff; color: #fff; }

        .hero-band .button-text { border-color: transparent; background: transparent; color: #fff; text-decoration: underline; text-decoration-thickness: 1px; text-underline-offset: 5px; padding: 0 12px; }
        .hero-band .button-text:hover { background: transparent; border-color: transparent; color: var(--amber); }

        .journey-art {
            position: relative;
            width: min(280px, 100%);
            margin: 0 auto;
            padding: 11px;
            border-radius: 46px;
            background: linear-gradient(145deg, #1a3f6b 0%, #07172b 42%, #050d18 100%);
            box-shadow: inset 0 0 0 1.5px #2f5a8c, 0 34px 60px -26px rgb(0 0 0 / 55%);
        }
        /* volume buttons (left) and power button (right) */
        .journey-art::before {
            position: absolute;
            top: 104px;
            left: -3px;
            width: 3px;
            height: 36px;
            border-radius: 2px 0 0 2px;
            background: #1a3f6b;
            box-shadow: 0 52px 0 #1a3f6b, 0 -44px 0 -8px #1a3f6b;
            content: "";
        }
        .journey-art::after {
            position: absolute;
            top: 140px;
            right: -3px;
            width: 3px;
            height: 66px;
            border-radius: 0 2px 2px 0;
            background: #1a3f6b;
            content: "";
        }
        .hero-screen {
            position: relative;
            display: flex;
            flex-direction: column;
            aspect-ratio: 9 / 19;
            overflow: hidden;
            border-radius: 36px;
            background: var(--white);
        }
        /* dynamic island */
        .hero-screen::before {
            position: absolute;
            top: 10px;
            left: 50%;
            z-index: 3;
            width: 82px;
            height: 24px;
            border-radius: 14px;
            background: #050d18;
            transform: translateX(-50%);
            content: "";
        }
        .hero-map { position: relative; flex: 1 1 auto; min-height: 0; overflow: hidden; background: #12345c; }
        .route-map { position: absolute; inset: 0; display: block; width: 100%; height: 100%; }
        .route-card {
            display: flex;
            flex: 0 0 auto;
            flex-direction: column;
            gap: 12px;
            padding: 14px 16px 12px;
            border-top: 3px solid var(--amber);
            background: var(--white);
            color: var(--ink);
        }
        .route-card strong { display: block; font-size: 14px; font-weight: 700; line-height: 1.3; }
        .route-card small { display: block; margin-top: 2px; color: var(--ink-soft); font-size: 12px; }

        /* "Request ride" button that the hand taps, then the chat, then the ride (25s loop, in step with the map) */
        .ride-btn {
            position: relative;
            display: block;
            height: 42px;
            overflow: hidden;
            border-radius: 8px;
            background: var(--amber);
            animation: btnState 25s infinite;
        }
        .ride-btn > span {
            position: absolute;
            inset: 0;
            display: grid;
            place-items: center;
            color: #fff;
            font-size: 14px;
            font-weight: 700;
            opacity: 0;
        }
        .ride-btn .s1 { color: var(--navy-deep); opacity: 1; animation: stateOne 25s infinite; }
        .ride-btn .s2 { animation: stateTwo 25s infinite; }
        .ride-btn .s3 { animation: stateThree 25s infinite; }
        .ride-btn .s4 { animation: stateFour 25s infinite; }
        .ride-btn .s5 { animation: stateFive 25s infinite; }
        .ride-btn::after {
            position: absolute;
            top: 50%;
            left: 50%;
            width: 44px;
            height: 44px;
            border-radius: 50%;
            background: rgb(10 35 66 / 30%);
            opacity: 0;
            transform: translate(-50%, -50%) scale(0);
            animation: btnRipple 25s infinite;
            content: "";
        }
        @keyframes btnState {
            0%, 7% { background: var(--amber); transform: scale(1); }
            7.6% { background: var(--amber); transform: scale(.95); }
            8.6%, 96% { background: var(--navy); transform: scale(1); }
            98%, 100% { background: var(--amber); transform: scale(1); }
        }
        @keyframes btnRipple {
            0%, 7.5% { opacity: 0; transform: translate(-50%, -50%) scale(0); }
            7.6% { opacity: .6; transform: translate(-50%, -50%) scale(.2); }
            12%, 100% { opacity: 0; transform: translate(-50%, -50%) scale(5); }
        }
        @keyframes stateOne   { 0%, 7.6% { opacity: 1; } 8.2%, 96.4% { opacity: 0; } 98%, 100% { opacity: 1; } }
        @keyframes stateTwo   { 0%, 8% { opacity: 0; } 8.8%, 33% { opacity: 1; } 33.8%, 100% { opacity: 0; } }
        @keyframes stateThree { 0%, 33.4% { opacity: 0; } 34.2%, 57.5% { opacity: 1; } 58.3%, 100% { opacity: 0; } }
        @keyframes stateFour  { 0%, 58% { opacity: 0; } 58.8%, 83.5% { opacity: 1; } 84.3%, 100% { opacity: 0; } }
        @keyframes stateFive  { 0%, 84.1% { opacity: 0; } 84.9%, 96% { opacity: 1; } 96.8%, 100% { opacity: 0; } }

        /* Hand that taps the button */
        .tap-hand {
            position: absolute;
            top: calc(100% - 56px);
            left: calc(50% - 17.5px);
            z-index: 4;
            width: 44px;
            height: 62px;
            opacity: 0;
            pointer-events: none;
            filter: drop-shadow(0 8px 8px rgb(0 0 0 / 28%));
            transform-origin: 17.5px 2px;
            animation: tapHand 25s infinite;
        }
        .tap-hand svg { display: block; }
        @keyframes tapHand {
            0% { opacity: 0; transform: translate(56px, 96px) scale(1); }
            2% { opacity: 1; }
            6.8% { opacity: 1; transform: translate(0, 0) scale(1); }
            7.6% { opacity: 1; transform: translate(0, 3px) scale(.9); }
            8.8%, 10.4% { opacity: 1; transform: translate(0, 0) scale(1); }
            13.6%, 100% { opacity: 0; transform: translate(56px, 96px) scale(1); }
        }

        /* Chat between you and the rider, slides up over the map after the request */
        .chat {
            position: absolute;
            right: 8px;
            bottom: 8px;
            left: 8px;
            z-index: 2;
            overflow: hidden;
            border-radius: 14px;
            background: var(--white);
            box-shadow: 0 10px 28px rgb(0 0 0 / 30%);
            color: var(--ink);
            opacity: 0;
            pointer-events: none;
            animation: chatPanel 25s infinite;
        }
        .chat-head { display: flex; align-items: center; gap: 10px; padding: 9px 12px; border-bottom: 1px solid var(--line); }
        .chat-avatar { display: grid; flex: 0 0 auto; width: 26px; height: 26px; place-items: center; border-radius: 50%; background: var(--navy); color: #fff; font-size: 12px; font-weight: 800; }
        .chat-head strong { display: block; font-size: 12px; font-weight: 700; line-height: 1.2; }
        .chat-head small { display: block; color: #2f8a4a; font-size: 11px; font-weight: 600; }
        .chat-body { display: flex; flex-direction: column; gap: 6px; padding: 10px 12px 12px; }
        .msg { display: grid; max-width: 86%; }
        .msg.rider { justify-self: start; }
        .msg.you { justify-self: end; }
        .msg > * { grid-area: 1 / 1; }
        .msg .bubble { padding: 7px 11px; border-radius: 14px; font-size: 12px; font-weight: 500; line-height: 1.35; opacity: 0; }
        .msg.rider .bubble { border-bottom-left-radius: 4px; background: #edf1f6; }
        .msg.you .bubble { border-bottom-right-radius: 4px; background: var(--blue); color: #fff; }
        .msg .typing { display: flex; align-items: center; gap: 4px; align-self: center; justify-self: start; width: 44px; height: 28px; padding: 0 12px; border-radius: 14px; border-bottom-left-radius: 4px; background: #edf1f6; opacity: 0; }
        .typing i { width: 5px; height: 5px; border-radius: 50%; background: #7d8b99; animation: typeDot 1s infinite; }
        .typing i:nth-child(2) { animation-delay: .15s; }
        .typing i:nth-child(3) { animation-delay: .3s; }
        .m1 .typing { animation: typingOne 25s infinite; }
        .m1 .bubble { animation: bubbleOne 25s infinite; }
        .m2 .bubble { animation: bubbleTwo 25s infinite; }
        .m3 .typing { animation: typingThree 25s infinite; }
        .m3 .bubble { animation: bubbleThree 25s infinite; }
        @keyframes typeDot { 0%, 60%, 100% { transform: translateY(0); opacity: .5; } 30% { transform: translateY(-3px); opacity: 1; } }
        @keyframes chatPanel {
            0%, 10.6% { opacity: 0; transform: translateY(24px); }
            12.6%, 32% { opacity: 1; transform: none; }
            34.4%, 100% { opacity: 0; transform: translateY(24px); }
        }
        @keyframes typingOne   { 0%, 12.6% { opacity: 0; } 13.2%, 15.2% { opacity: 1; } 15.8%, 100% { opacity: 0; } }
        @keyframes bubbleOne   { 0%, 15.4% { opacity: 0; transform: translateY(8px) scale(.96); } 16.4%, 100% { opacity: 1; transform: none; } }
        @keyframes bubbleTwo   { 0%, 20.6% { opacity: 0; transform: translateY(8px) scale(.96); } 21.6%, 100% { opacity: 1; transform: none; } }
        @keyframes typingThree { 0%, 22.6% { opacity: 0; } 23.2%, 25.6% { opacity: 1; } 26.2%, 100% { opacity: 0; } }
        @keyframes bubbleThree { 0%, 25.8% { opacity: 0; transform: translateY(8px) scale(.96); } 26.8%, 100% { opacity: 1; transform: none; } }

        @media (prefers-reduced-motion: reduce) {
            .tap-hand, .chat { display: none; }
            .ride-btn, .ride-btn > span, .ride-btn::after { animation: none; }
            .ride-btn { background: var(--navy); }
            .ride-btn .s1, .ride-btn .s2, .ride-btn .s4, .ride-btn .s5 { opacity: 0; }
            .ride-btn .s3 { opacity: 1; }
            .ride-btn::after { display: none; }
        }

        /* ---------- Sections ---------- */
        section { scroll-margin-top: 90px; }
        .section { padding: 96px 0; }
        .section-white { background: var(--paper); border-top: 1px solid var(--line); border-bottom: 1px solid var(--line); }
        h2 {
            margin: 0;
            font-size: clamp(28px, 3.4vw, 40px);
            font-weight: 800;
            letter-spacing: -.02em;
            line-height: 1.15;
        }
        .section-intro { max-width: 620px; margin: 16px 0 0; color: var(--ink-soft); font-size: 17px; line-height: 1.7; }
        .center { text-align: left; }

        .split {
            display: grid;
            grid-template-columns: 1fr 1fr;
            align-items: start;
            gap: clamp(40px, 7vw, 96px);
        }
        .split p { max-width: 560px; color: var(--ink-soft); font-size: 17px; line-height: 1.75; margin: 18px 0 0; }
        .split p strong { color: var(--ink); }
        .split .button { margin-top: 28px; }

        /* "Built around people" tablet */
        .panel { display: flex; justify-content: center; padding: 14px 0; }
        .tablet-device {
            position: relative;
            width: 100%;
            max-width: 520px;
            padding: 16px;
            border-radius: 30px;
            background: linear-gradient(145deg, #1a3f6b 0%, #07172b 42%, #050d18 100%);
            box-shadow: inset 0 0 0 1.5px #2f5a8c, 0 26px 48px -28px rgb(10 35 66 / 40%);
            transition: transform 520ms cubic-bezier(.2, .7, .2, 1), box-shadow 520ms ease;
        }
        /* front camera */
        .tablet-device::before {
            position: absolute;
            top: 5px;
            left: 50%;
            width: 6px;
            height: 6px;
            border-radius: 50%;
            background: #0b1a2e;
            box-shadow: inset 0 0 0 1.5px #2f5a8c;
            transform: translateX(-50%);
            content: "";
        }
        /* power button */
        .tablet-device::after {
            position: absolute;
            top: -3px;
            right: 84px;
            width: 44px;
            height: 3px;
            border-radius: 2px 2px 0 0;
            background: #1a3f6b;
            content: "";
        }
        .tablet-display {
            position: relative;
            display: flex;
            flex-direction: column;
            min-height: 340px;
            overflow: hidden;
            border-radius: 14px;
            background: var(--white);
        }
        .tablet-status {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex: 0 0 auto;
            height: 36px;
            padding: 8px 22px 0;
            color: var(--ink);
            font-size: 12px;
            font-weight: 700;
        }
        .tablet-status svg { display: block; }
        .tablet-body { flex: 1 1 auto; padding: 12px 30px 8px; }
        .tablet-body h3 { margin: 0 0 8px; color: var(--ink); font-size: 22px; font-weight: 800; letter-spacing: -.01em; }
        .tablet-body ul { margin: 0; padding: 0; list-style: none; }
        .tablet-body li {
            position: relative;
            padding: 15px 0 15px 36px;
            border-top: 1px solid var(--line);
            color: var(--ink);
            font-size: 16px;
            font-weight: 600;
            transition: opacity 420ms ease, transform 420ms ease;
        }
        .tablet-body li::before {
            position: absolute;
            top: 16px;
            left: 0;
            width: 22px;
            height: 22px;
            border-radius: 50%;
            background: var(--blue) url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='white' stroke-width='3' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpath d='M6 12.5l4 4 8-9'/%3E%3C/svg%3E") center / 14px no-repeat;
            content: "";
        }
        .tablet-home { flex: 0 0 auto; width: 120px; height: 4px; margin: 10px auto 12px; border-radius: 2px; background: var(--ink); opacity: .85; }
        /* screen asleep overlay */
        .tablet-dim { position: absolute; inset: 0; z-index: 2; background: rgb(5 13 24 / 62%); opacity: 0; pointer-events: none; transition: opacity 520ms ease; }

        /* Resting state on devices with a pointer: the tablet sits back and dimmed,
           and comes into focus while the pointer is anywhere over the About section. */
        @media (hover: hover) and (pointer: fine) {
            .tablet-device { transform: scale(.94); }
            .tablet-dim { opacity: 1; }
            .tablet-body li { opacity: .5; transform: translateX(-10px); }

            #about:hover .tablet-device,
            #about:focus-within .tablet-device {
                transform: scale(1.03);
                box-shadow: inset 0 0 0 1.5px #f2b134, 0 0 0 6px rgb(242 177 52 / 20%), 0 40px 64px -28px rgb(10 35 66 / 60%);
            }
            #about:hover .tablet-dim,
            #about:focus-within .tablet-dim { opacity: 0; }
            #about:hover .tablet-body li,
            #about:focus-within .tablet-body li { opacity: 1; transform: none; }
            #about:hover .tablet-body li:nth-child(1) { transition-delay: 160ms; }
            #about:hover .tablet-body li:nth-child(2) { transition-delay: 240ms; }
            #about:hover .tablet-body li:nth-child(3) { transition-delay: 320ms; }
            #about:hover .tablet-body li:nth-child(4) { transition-delay: 400ms; }
        }

        /* Pillars */
        .cards { display: grid; grid-template-columns: repeat(3, 1fr); gap: 40px; margin-top: 56px; text-align: left; }
        .card {
            padding: 24px 0 0;
            border-top: 3px solid var(--navy);
        }
        .card-icon {
            display: grid;
            width: 44px;
            height: 44px;
            place-items: center;
            margin-bottom: 20px;
            border-radius: var(--radius);
            background: var(--blue-tint);
            color: var(--blue-dark);
        }
        .card h3 { margin: 0 0 10px; font-size: 20px; font-weight: 700; letter-spacing: -.01em; }
        .card p { margin: 0; color: var(--ink-soft); font-size: 15px; line-height: 1.7; }

        /* Highlight */
        .highlight {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: clamp(32px, 6vw, 80px);
            align-items: center;
        }
        .tags { display: flex; flex-wrap: wrap; gap: 8px; margin: 24px 0 0; padding: 0; list-style: none; }
        .tags li {
            padding: 8px 14px;
            border: 1px solid var(--line);
            border-radius: var(--radius);
            background: var(--white);
            color: var(--ink);
            font-size: 14px;
            font-weight: 600;
        }
        .phone {
            position: relative;
            width: min(280px, 100%);
            margin: 0 auto;
            padding: 11px;
            border-radius: 46px;
            background: linear-gradient(145deg, #1a3f6b 0%, var(--navy) 38%, #06162b 100%);
            box-shadow: inset 0 0 0 1.5px #2f5a8c, 0 34px 60px -26px rgb(10 35 66 / 45%);
        }
        /* volume buttons (left) and power button (right) */
        .phone::before {
            position: absolute;
            top: 104px;
            left: -3px;
            width: 3px;
            height: 36px;
            border-radius: 2px 0 0 2px;
            background: #1a3f6b;
            box-shadow: 0 52px 0 #1a3f6b, 0 -44px 0 -8px #1a3f6b;
            content: "";
        }
        .phone::after {
            position: absolute;
            top: 140px;
            right: -3px;
            width: 3px;
            height: 66px;
            border-radius: 0 2px 2px 0;
            background: #1a3f6b;
            content: "";
        }
        .phone-screen {
            position: relative;
            display: flex;
            flex-direction: column;
            aspect-ratio: 9 / 19;
            overflow: hidden;
            border-radius: 36px;
            background: var(--white);
        }
        /* dynamic island */
        .phone-screen::before {
            position: absolute;
            top: 10px;
            left: 50%;
            z-index: 3;
            width: 82px;
            height: 24px;
            border-radius: 14px;
            background: #050d18;
            transform: translateX(-50%);
            content: "";
        }
        .phone-status {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex: 0 0 auto;
            height: 46px;
            padding: 6px 24px 0 28px;
            color: var(--ink);
            font-size: 12px;
            font-weight: 700;
        }
        .phone-status svg { display: block; }
        .phone-top { flex: 0 0 auto; padding: 8px 18px 12px; color: var(--ink); font-size: 14px; font-weight: 700; }
        .phone-top span { display: block; margin-top: 1px; color: var(--ink-soft); font-size: 12px; font-weight: 500; }
        .phone-map-wrap { position: relative; flex: 1 1 auto; min-height: 0; overflow: hidden; background: var(--blue-tint); }
        .phone-map { position: absolute; inset: 0; display: block; width: 100%; height: 100%; }
        .phone-card { flex: 0 0 auto; padding: 14px 18px 4px; border-top: 1px solid var(--line); background: var(--white); }
        .phone-card strong { display: block; font-size: 14px; }
        .phone-card small { color: var(--ink-soft); font-size: 12px; }
        .phone-home { flex: 0 0 auto; width: 92px; height: 4px; margin: 10px auto 9px; border-radius: 2px; background: var(--ink); }

        /* Rider's point of view phone: 24s loop, in step with its map */
        .phone-top.has-pill { display: flex; align-items: center; justify-content: space-between; gap: 10px; }
        .rd-pill { position: relative; flex: 0 0 auto; width: 78px; height: 24px; }
        .rd-pill b { position: absolute; inset: 0; display: grid; place-items: center; border-radius: 12px; font-size: 11px; font-weight: 700; opacity: 0; }
        .rd-pill .p1 { background: #e3f4e8; color: #1f7a3d; opacity: 1; animation: pillOnline 24s infinite; }
        .rd-pill .p2 { background: var(--blue-tint); color: var(--blue-dark); animation: pillPickup 24s infinite; }
        .rd-pill .p3 { background: var(--amber); color: var(--navy-deep); animation: pillTrip 24s infinite; }
        @keyframes pillOnline { 0%, 21% { opacity: 1; } 22%, 85% { opacity: 0; } 86.5%, 100% { opacity: 1; } }
        @keyframes pillPickup { 0%, 21% { opacity: 0; } 22%, 57% { opacity: 1; } 58%, 100% { opacity: 0; } }
        @keyframes pillTrip   { 0%, 57% { opacity: 0; } 58%, 84.5% { opacity: 1; } 85.5%, 100% { opacity: 0; } }

        .rd-card { position: relative; flex: 0 0 auto; height: 142px; border-top: 1px solid var(--line); background: var(--white); }
        .rd-state { position: absolute; inset: 0; padding: 12px 16px 0; opacity: 0; transform: translateY(10px); }
        .rd-s1 { opacity: 1; transform: none; animation: rdOne 24s infinite; }
        .rd-s2 { animation: rdTwo 24s infinite; }
        .rd-s3 { animation: rdThree 24s infinite; }
        .rd-s4 { animation: rdFour 24s infinite; }
        @keyframes rdOne   { 0%, 20.5% { opacity: 1; transform: none; } 21.5%, 98% { opacity: 0; transform: translateY(10px); } 99.5%, 100% { opacity: 1; transform: none; } }
        @keyframes rdTwo   { 0%, 21% { opacity: 0; transform: translateY(10px); } 22.5%, 57% { opacity: 1; transform: none; } 58.5%, 100% { opacity: 0; transform: translateY(10px); } }
        @keyframes rdThree { 0%, 58% { opacity: 0; transform: translateY(10px); } 59.5%, 84.5% { opacity: 1; transform: none; } 86%, 100% { opacity: 0; transform: translateY(10px); } }
        @keyframes rdFour  { 0%, 85.5% { opacity: 0; transform: translateY(10px); } 87%, 97% { opacity: 1; transform: none; } 98.5%, 100% { opacity: 0; transform: translateY(10px); } }

        .rd-row { display: flex; align-items: center; justify-content: space-between; gap: 8px; }
        .rd-tag { color: #b37a0a; font-size: 10.5px; font-weight: 800; letter-spacing: .06em; text-transform: uppercase; }
        .rd-tag-blue { color: var(--blue); }
        .rd-tag-amber { color: #b37a0a; }
        .rd-dist { color: var(--ink-soft); font-size: 11px; font-weight: 600; }
        .rd-pax { display: flex; align-items: center; gap: 10px; margin-top: 9px; }
        .rd-av { display: grid; flex: 0 0 auto; width: 32px; height: 32px; place-items: center; border-radius: 50%; background: var(--amber); color: var(--navy-deep); font-size: 14px; font-weight: 800; }
        .rd-who { min-width: 0; flex: 1 1 auto; }
        .rd-who strong { display: block; color: var(--ink); font-size: 13px; font-weight: 700; line-height: 1.25; }
        .rd-who small { display: block; color: var(--ink-soft); font-size: 11px; line-height: 1.3; }
        .rd-fare { color: var(--ink); font-size: 16px; font-weight: 800; }
        .rd-actions { display: grid; grid-template-columns: 1fr 1.5fr; gap: 8px; margin-top: 11px; }
        .rd-actions span { display: grid; height: 34px; place-items: center; border-radius: 8px; font-size: 12.5px; font-weight: 700; }
        .rd-decline { border: 1.5px solid var(--line); color: var(--ink-soft); }
        .rd-accept { background: var(--blue); color: #fff; animation: rdAccept 24s infinite; }
        @keyframes rdAccept {
            0%, 17.5% { background: var(--blue); transform: scale(1); }
            18.3% { background: var(--blue); transform: scale(.93); }
            19.2%, 97% { background: #1f7a3d; transform: scale(1); }
            98%, 100% { background: var(--blue); transform: scale(1); }
        }
        .rd-bar { height: 6px; margin-top: 16px; overflow: hidden; border-radius: 3px; background: #e6ebf1; }
        .rd-bar i { display: block; width: 0; height: 100%; border-radius: 3px; background: var(--blue); }
        .rd-s2 .rd-bar i { animation: rdBarOne 24s linear infinite; }
        .rd-s3 .rd-bar i { background: var(--amber); animation: rdBarTwo 24s linear infinite; }
        @keyframes rdBarOne { 0%, 22% { width: 0; } 52%, 100% { width: 100%; } }
        @keyframes rdBarTwo { 0%, 58% { width: 0; } 84%, 100% { width: 100%; } }
        .rd-done { display: flex; flex-direction: column; align-items: center; padding-top: 6px; text-align: center; }
        .rd-done strong { margin-top: 8px; color: var(--ink); font-size: 15px; font-weight: 800; }
        .rd-done small { max-width: 200px; margin-top: 3px; color: var(--ink-soft); font-size: 11.5px; line-height: 1.4; }
        .rd-check { width: 30px; height: 30px; border-radius: 50%; background: #1f7a3d url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='white' stroke-width='3' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpath d='M6 12.5l4 4 8-9'/%3E%3C/svg%3E") center / 18px no-repeat; }

        @media (prefers-reduced-motion: reduce) {
            .rd-pill b, .rd-state, .rd-accept, .rd-bar i { animation: none; }
            .rd-pill .p1, .rd-pill .p3, .rd-s1, .rd-s3, .rd-s4 { opacity: 0; }
            .rd-pill .p2, .rd-s2 { opacity: 1; transform: none; }
            .rd-s2 .rd-bar i { width: 60%; }
        }

        /* Parallax */
        [data-speed] { will-change: transform; }
        .hero-band { position: relative; overflow: hidden; }
        .hero-band > .shell { position: relative; z-index: 1; }

        /* Technology */
        #how-it-works .shell {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: clamp(32px, 7vw, 96px);
            align-items: start;
        }
        #how-it-works .section-intro { margin: 0; max-width: none; }

        /* Membership */
        .member-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 24px; margin: 44px 0 0; max-width: 820px; text-align: left; }
        .check-list { margin: 0; padding: 8px 28px; border: 1px solid var(--line); border-radius: var(--radius); background: var(--white); list-style: none; }
        .check-list li { position: relative; padding: 14px 0 14px 34px; font-size: 16px; font-weight: 600; }
        .check-list li + li { border-top: 1px solid var(--line); }
        .check-list li::before {
            position: absolute;
            top: 16px;
            left: 0;
            width: 22px;
            height: 22px;
            border-radius: 50%;
            background: var(--blue) url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='white' stroke-width='3' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpath d='M6 12.5l4 4 8-9'/%3E%3C/svg%3E") center / 14px no-repeat;
            content: "";
        }
        .center .button { margin-top: 36px; }

        /* FAQ */
        .faq { max-width: 820px; margin: 40px 0 0; border-top: 1px solid var(--line); text-align: left; }
        .faq details { border-bottom: 1px solid var(--line); }
        .faq summary {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            padding: 22px 0;
            cursor: pointer;
            font-size: 18px;
            font-weight: 600;
            list-style: none;
        }
        .faq summary:hover { color: var(--blue); }
        .faq summary::-webkit-details-marker { display: none; }
        .faq summary::after {
            flex: 0 0 auto;
            width: 28px;
            height: 28px;
            border-radius: var(--radius);
            background: var(--blue-tint);
            color: var(--blue-dark);
            font-size: 20px;
            line-height: 28px;
            text-align: center;
            content: "+";
        }
        .faq details[open] summary::after { content: "–"; }
        .faq details p { margin: 0 0 24px; max-width: 700px; color: var(--ink-soft); font-size: 16px; line-height: 1.75; }

        /* CTA */
        .cta-band { padding: 88px 0; background: var(--navy); color: #fff; text-align: left; }
        .cta-band .shell { display: grid; grid-template-columns: 1.3fr auto; gap: 24px 64px; align-items: center; }
        .cta-band h2 { max-width: 640px; margin: 0; }
        .cta-band p { grid-column: 1; max-width: 560px; margin: 0; color: #c4d2e2; font-size: 17px; line-height: 1.7; }
        .cta-band .button { grid-column: 2; grid-row: 1 / span 2; margin: 0; }

        /* Footer */
        .site-footer { padding: 64px 0 28px; background: var(--navy-deep); color: #b6c4d4; }
        .footer-grid { display: grid; grid-template-columns: 1.4fr 1fr 1fr 1.4fr; gap: 40px; }
        .site-footer .brand-name { color: #fff; }
        .site-footer .brand-caption { color: #93a6ba; }
        .site-footer .brand-mark { background: #12345c; }
        .footer-about { max-width: 300px; margin: 18px 0 0; font-size: 14px; line-height: 1.7; }
        .site-footer h4 { margin: 0 0 16px; color: #fff; font-size: 15px; font-weight: 700; }
        .site-footer ul { margin: 0; padding: 0; list-style: none; }
        .site-footer li { margin-bottom: 10px; font-size: 14px; }
        .site-footer a { text-decoration: none; }
        .site-footer a:hover { color: var(--amber); }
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
        @media (max-width: 1199px) {
            .nav-actions { display: flex; }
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
                background: var(--white);
            }
            .nav-links.open { display: flex; }
            .nav-links li { width: 100%; }
            .nav-links a { display: block; padding: 14px 0; border-bottom: 1px solid var(--line); font-size: 15px; }
        }

        @media (max-width: 960px) {
            .footer-grid { grid-template-columns: 1fr 1fr; }
        }

        @media (max-width: 800px) {
            .shell { width: min(100% - 40px, 640px); }
            .hero, .split, .highlight, #how-it-works .shell { grid-template-columns: 1fr; }
            .hero { gap: 40px; padding: 56px 0 64px; }
            .section { padding: 64px 0; }
            .cards { grid-template-columns: 1fr; gap: 32px; margin-top: 40px; }
            .member-grid { grid-template-columns: 1fr; }
            .cta-band .shell { grid-template-columns: 1fr; }
            .cta-band .button { grid-column: 1; grid-row: auto; justify-self: start; margin-top: 8px; }
        }

        @media (max-width: 580px) {
            .shell { width: calc(100% - 36px); }
            .header-inner { min-height: 68px; }
            .nav-links { padding: 8px 18px 20px; }
            .brand-caption { display: none; }
            .hero-copy { font-size: 16px; }
            .hero-actions .button { width: 100%; }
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
            <a class="brand" href="/" aria-label="Ibs-Rides home">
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
                <button class="menu-toggle" type="button" aria-label="Open menu" aria-expanded="false" aria-controls="nav-links"><span></span></button>
            </div>
        </div>
    </header>

    <main id="home">
        <!-- Hero -->
        <div class="hero-band">
            <div class="shell">
                <section class="hero" aria-labelledby="hero-title">
                    <div data-speed="0.1" data-origin="top">
                        <h1 id="hero-title">A community that moves together, one ride at a time.</h1>
                        <p class="hero-copy">
                            Ibs-Rides is the ride hailing service of Assurances &amp; Communities. We bring passengers and riders into one community, so every trip is safer, fairer, and more connected.
                        </p>
                        <div class="hero-actions">
                            <a class="button" href="https://ibs-apps.com" target="_blank" rel="noopener noreferrer">Become a member</a>
                            <a class="button button-outline" href="{{ asset('downloads/ibs-rides.apk') }}" download="Ibs-Rides.apk"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3v12m0 0l-5-5m5 5l5-5"/><path d="M4 20h16"/></svg>Download APK</a>
                            <a class="button button-text" href="#about">Learn more</a>
                        </div>
                    </div>

                    <div class="journey-art" data-speed="-0.04" data-origin="top" role="img" aria-label="Phone showing a passenger requesting a ride, a rider picking them up, and both heading to the destination">
                        <div class="hero-screen">
                            <div class="phone-status" aria-hidden="true">
                                <span class="live-time">9:41</span>
                                <svg width="52" height="12" viewBox="0 0 52 12" fill="currentColor">
                                    <rect x="0" y="8" width="3" height="4" rx="1"/><rect x="5" y="5.5" width="3" height="6.5" rx="1"/><rect x="10" y="3" width="3" height="9" rx="1"/><rect x="15" y="0" width="3" height="12" rx="1"/>
                                    <path d="M25 4.2a7 7 0 0 1 10 0M27.2 6.6a4 4 0 0 1 5.6 0" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/><circle cx="30" cy="9.6" r="1.4"/>
                                    <rect x="39" y="1.5" width="12" height="9" rx="2.4" fill="none" stroke="currentColor" stroke-width="1.2"/><rect x="40.6" y="3.1" width="8" height="5.8" rx="1.2"/>
                                </svg>
                            </div>
                            <div class="phone-top" aria-hidden="true">Ibs-Rides<span>Community rides</span></div>
                            <div class="hero-map">
                                <svg class="route-map" viewBox="0 0 260 300" preserveAspectRatio="xMidYMid slice" aria-hidden="true" focusable="false">
                                <animate attributeName="viewBox" values="0 0 260 300;0 0 260 300;-40 -183 560 646;-40 -183 560 646;0 0 260 300;0 0 260 300" keyTimes="0;0.58;0.66;0.884;0.964;1" calcMode="spline" keySplines="0 0 1 1;.5 0 .2 1;0 0 1 1;.5 0 .2 1;0 0 1 1" dur="25s" repeatCount="indefinite"/>
                                <g fill="#16406b"><rect x="-109" y="-289" width="58" height="58" rx="4"/><rect x="-109" y="-209" width="58" height="58" rx="4"/><rect x="-109" y="-129" width="58" height="58" rx="4"/><rect x="-109" y="31" width="58" height="58" rx="4"/><rect x="-109" y="111" width="58" height="58" rx="4"/><rect x="-109" y="191" width="58" height="58" rx="4"/><rect x="-109" y="271" width="58" height="58" rx="4"/><rect x="-109" y="431" width="58" height="58" rx="4"/><rect x="-29" y="-289" width="58" height="58" rx="4"/><rect x="-29" y="-209" width="58" height="58" rx="4"/><rect x="-29" y="-129" width="58" height="58" rx="4"/><rect x="-29" y="31" width="58" height="58" rx="4"/><rect x="-29" y="111" width="58" height="58" rx="4"/><rect x="-29" y="191" width="58" height="58" rx="4"/><rect x="-29" y="271" width="58" height="58" rx="4"/><rect x="-29" y="431" width="58" height="58" rx="4"/><rect x="131" y="-289" width="58" height="58" rx="4"/><rect x="131" y="-209" width="58" height="58" rx="4"/><rect x="131" y="-129" width="58" height="58" rx="4"/><rect x="131" y="31" width="58" height="58" rx="4"/><rect x="131" y="111" width="58" height="58" rx="4"/><rect x="131" y="191" width="58" height="58" rx="4"/><rect x="131" y="271" width="58" height="58" rx="4"/><rect x="131" y="431" width="58" height="58" rx="4"/><rect x="211" y="-289" width="58" height="58" rx="4"/><rect x="211" y="-209" width="58" height="58" rx="4"/><rect x="211" y="-129" width="58" height="58" rx="4"/><rect x="211" y="31" width="58" height="58" rx="4"/><rect x="211" y="111" width="58" height="58" rx="4"/><rect x="211" y="191" width="58" height="58" rx="4"/><rect x="211" y="271" width="58" height="58" rx="4"/><rect x="211" y="431" width="58" height="58" rx="4"/><rect x="291" y="-289" width="58" height="58" rx="4"/><rect x="291" y="-209" width="58" height="58" rx="4"/><rect x="291" y="-129" width="58" height="58" rx="4"/><rect x="291" y="31" width="58" height="58" rx="4"/><rect x="291" y="111" width="58" height="58" rx="4"/><rect x="291" y="191" width="58" height="58" rx="4"/><rect x="291" y="271" width="58" height="58" rx="4"/><rect x="291" y="431" width="58" height="58" rx="4"/><rect x="371" y="-289" width="58" height="58" rx="4"/><rect x="371" y="-209" width="58" height="58" rx="4"/><rect x="371" y="-129" width="58" height="58" rx="4"/><rect x="371" y="31" width="58" height="58" rx="4"/><rect x="371" y="111" width="58" height="58" rx="4"/><rect x="371" y="191" width="58" height="58" rx="4"/><rect x="371" y="271" width="58" height="58" rx="4"/><rect x="371" y="431" width="58" height="58" rx="4"/><rect x="531" y="-289" width="58" height="58" rx="4"/><rect x="531" y="-209" width="58" height="58" rx="4"/><rect x="531" y="-129" width="58" height="58" rx="4"/><rect x="531" y="31" width="58" height="58" rx="4"/><rect x="531" y="111" width="58" height="58" rx="4"/><rect x="531" y="191" width="58" height="58" rx="4"/><rect x="531" y="271" width="58" height="58" rx="4"/><rect x="531" y="431" width="58" height="58" rx="4"/></g>
                                <g fill="none" stroke="#1f4f82" stroke-linecap="round" stroke-width="10">
                                    <path d="M-300 -300H800M-300 -220H800M-300 -140H800M-300 -60H800M-300 20H800M-300 100H800M-300 180H800M-300 260H800M-300 340H800M-300 420H800M-300 500H800"/>
                                    <path d="M-120 -400V700M-40 -400V700M40 -400V700M120 -400V700M200 -400V700M280 -400V700M360 -400V700M440 -400V700M520 -400V700M600 -400V700"/>
                                </g>
                                <path id="route-hero" d="M40 260 L108 260 Q120 260 120 248 L120 192 Q120 180 132 180 L188 180 Q200 180 200 168 L200 100 L200 32 Q200 20 212 20 L348 20 Q360 20 360 32 L360 168 Q360 180 372 180 L428 180" fill="none" stroke="none"/>
                                <!-- pickup route (solid) and trip to destination (dotted); both appear after the tap -->
                                <path d="M40 260 L108 260 Q120 260 120 248 L120 192 Q120 180 132 180 L188 180 Q200 180 200 168 L200 100" fill="none" stroke="#f2b134" stroke-linecap="round" stroke-linejoin="round" stroke-width="6" opacity="0"><animate attributeName="stroke-width" values="6;6;11;11;6;6" keyTimes="0;0.58;0.66;0.884;0.964;1" dur="25s" repeatCount="indefinite"/><animate attributeName="opacity" values="0;0;1;1;0;0" keyTimes="0;0.328;0.344;0.964;0.992;1" dur="25s" repeatCount="indefinite"/></path>
                                <path d="M200 100 L200 32 Q200 20 212 20 L348 20 Q360 20 360 32 L360 168 Q360 180 372 180 L428 180" fill="none" stroke="#f2b134" stroke-linecap="round" stroke-linejoin="round" stroke-dasharray="0.1 13" stroke-width="6" opacity="0"><animate attributeName="stroke-width" values="6;6;11;11;6;6" keyTimes="0;0.58;0.66;0.884;0.964;1" dur="25s" repeatCount="indefinite"/><animate attributeName="opacity" values="0;0;1;1;0;0" keyTimes="0;0.328;0.344;0.964;0.992;1" dur="25s" repeatCount="indefinite"/></path>

                                <!-- Destination -->
                                <g transform="translate(440 180) scale(2)" font-family="'Public Sans', 'Segoe UI', Arial, sans-serif">
                                    <circle r="6" fill="#ffffff" opacity=".5"><animate attributeName="r" values="6;30" dur="2.4s" repeatCount="indefinite"/><animate attributeName="opacity" values=".5;0" dur="2.4s" repeatCount="indefinite"/></circle>
                                    <circle r="6" fill="#ffffff" opacity=".5"><animate attributeName="r" values="6;30" dur="2.4s" begin="1.2s" repeatCount="indefinite"/><animate attributeName="opacity" values=".5;0" dur="2.4s" begin="1.2s" repeatCount="indefinite"/></circle>
                                    <g>
                                        <animateTransform attributeName="transform" type="translate" values="0 0;0 -4;0 0" dur="1.6s" repeatCount="indefinite"/>
                                        <path d="M0 0C-5 -9 -16 -17 -16 -28A16 16 0 1 1 16 -28C16 -17 5 -9 0 0Z" fill="#ffffff"/>
                                        <path d="M-4 -19V-37" stroke="#0a2342" stroke-linecap="round" stroke-width="2.2"/>
                                        <path d="M-3 -37L9 -33L-3 -29Z" fill="#0a2342"/>
                                    </g>
                                    <g transform="translate(-34 8)">
                                        <rect width="68" height="18" rx="9" fill="#ffffff" stroke="#c9d3de"/>
                                        <text x="34" y="12.5" text-anchor="middle" font-size="10" font-weight="700" fill="#0a2342">Destination</text>
                                    </g>
                                </g>

                                <!-- Pickup burst -->
                                <circle cx="200" cy="100" r="8" fill="none" stroke="#f2b134" stroke-width="3" opacity="0">
                                    <animate attributeName="r" values="8;8;40;40" keyTimes="0;0.56;0.6;1" dur="25s" repeatCount="indefinite"/>
                                    <animate attributeName="opacity" values="0;0.9;0;0" keyTimes="0;0.56;0.6;1" dur="25s" repeatCount="indefinite"/>
                                </circle>

                                <!-- "You" pin -->
                                <g transform="translate(200 100)" font-family="'Public Sans', 'Segoe UI', Arial, sans-serif">
                                    <animate attributeName="opacity" values="1;1;0;0;1;1" keyTimes="0;0.56;0.58;0.964;0.984;1" dur="25s" repeatCount="indefinite"/>
                                    <circle r="6" fill="#f2b134" opacity=".55"><animate attributeName="r" values="6;32" dur="2.4s" repeatCount="indefinite"/><animate attributeName="opacity" values=".55;0" dur="2.4s" repeatCount="indefinite"/></circle>
                                    <circle r="6" fill="#f2b134" opacity=".55"><animate attributeName="r" values="6;32" dur="2.4s" begin="1.2s" repeatCount="indefinite"/><animate attributeName="opacity" values=".55;0" dur="2.4s" begin="1.2s" repeatCount="indefinite"/></circle>
                                    <g>
                                        <animateTransform attributeName="transform" type="translate" values="0 0;0 -4;0 0" dur="1.6s" repeatCount="indefinite"/>
                                        <path d="M0 0C-5 -9 -16 -17 -16 -28A16 16 0 1 1 16 -28C16 -17 5 -9 0 0Z" fill="#f2b134" stroke="#ffffff" stroke-width="2"/>
                                        <text x="0" y="-24" text-anchor="middle" font-size="10.5" font-weight="800" fill="#0a2342">You</text>
                                    </g>
                                </g>

                                <!-- Rider arrow -->
                                <g opacity="0">
                                    <animateMotion dur="25s" repeatCount="indefinite" rotate="auto" calcMode="linear" keyPoints="0;0;0.4027;0.4027;1;1" keyTimes="0;0.344;0.56;0.58;0.84;1"><mpath href="#route-hero"/></animateMotion>
                                    <animate attributeName="opacity" values="0;0;1;1;0;0" keyTimes="0;0.344;0.364;0.868;0.892;1" dur="25s" repeatCount="indefinite"/>
                                    <g>
                                        <animateTransform attributeName="transform" type="scale" values="1;1;2;2;1;1" keyTimes="0;0.58;0.66;0.884;0.964;1" calcMode="linear" dur="25s" repeatCount="indefinite"/>
                                        <circle r="12" fill="#ffffff" opacity=".5"><animate attributeName="r" values="12;30" dur="1.8s" repeatCount="indefinite"/><animate attributeName="opacity" values=".55;0" dur="1.8s" repeatCount="indefinite"/></circle>
                                        <circle r="12" fill="#ffffff" stroke="#0f5bb5" stroke-width="2"/>
                                        <path d="M6.5 0L-4.5 -6L-2 0L-4.5 6Z" fill="#0f5bb5"/>
                                    </g>
                                </g>
                                <!-- Label "Rider" -->
                                <g font-family="'Public Sans', 'Segoe UI', Arial, sans-serif" opacity="0">
                                    <animateMotion dur="25s" repeatCount="indefinite" calcMode="linear" keyPoints="0;0;0.4027;0.4027;1;1" keyTimes="0;0.344;0.56;0.58;0.84;1"><mpath href="#route-hero"/></animateMotion>
                                    <animate attributeName="opacity" values="0;0;1;1;0;0" keyTimes="0;0.344;0.364;0.56;0.58;1" dur="25s" repeatCount="indefinite"/>
                                    <g>
                                        <animateTransform attributeName="transform" type="scale" values="1;1;2;2;1;1" keyTimes="0;0.58;0.66;0.884;0.964;1" calcMode="linear" dur="25s" repeatCount="indefinite"/>
                                        <g transform="translate(18 -9)">
                                            <rect width="42" height="18" rx="9" fill="#ffffff" stroke="#c9d3de"/>
                                            <text x="21" y="12.5" text-anchor="middle" font-size="10" font-weight="700" fill="#0a2342">Rider</text>
                                        </g>
                                    </g>
                                </g>
                                <!-- Label "Rider & You" -->
                                <g font-family="'Public Sans', 'Segoe UI', Arial, sans-serif" opacity="0">
                                    <animateMotion dur="25s" repeatCount="indefinite" calcMode="linear" keyPoints="0;0;0.4027;0.4027;1;1" keyTimes="0;0.344;0.56;0.58;0.84;1"><mpath href="#route-hero"/></animateMotion>
                                    <animate attributeName="opacity" values="0;0;1;1;0;0" keyTimes="0;0.58;0.604;0.868;0.892;1" dur="25s" repeatCount="indefinite"/>
                                    <g>
                                        <animateTransform attributeName="transform" type="scale" values="1;1;2;2;1;1" keyTimes="0;0.58;0.66;0.884;0.964;1" calcMode="linear" dur="25s" repeatCount="indefinite"/>
                                        <g transform="translate(18 -9)">
                                            <rect width="74" height="18" rx="9" fill="#f2b134"/>
                                            <text x="37" y="12.5" text-anchor="middle" font-size="10" font-weight="700" fill="#0a2342">Rider &amp; You</text>
                                        </g>
                                    </g>
                                </g>
                            </svg>
                                <div class="chat" aria-hidden="true">
                                    <div class="chat-head">
                                        <span class="chat-avatar">R</span>
                                        <span><strong>Your rider</strong><small>Online</small></span>
                                    </div>
                                    <div class="chat-body">
                                        <div class="msg rider m1"><span class="typing"><i></i><i></i><i></i></span><span class="bubble">Hi! I accepted your ride request.</span></div>
                                        <div class="msg you m2"><span class="bubble">Thanks! I'm at the pin on the map.</span></div>
                                        <div class="msg rider m3"><span class="typing"><i></i><i></i><i></i></span><span class="bubble">Got it. On my way now!</span></div>
                                    </div>
                                </div>
                            </div>
                            <div class="route-card">
                                <span>
                                    <strong>More than a ride. A connection.</strong>
                                    <small>Passengers and riders, one community.</small>
                                </span>
                                <span class="ride-btn" aria-hidden="true">
                                    <span class="s1">Request ride</span>
                                    <span class="s2">Rider accepted</span>
                                    <span class="s3">Rider is on the way</span>
                                    <span class="s4">On trip: Rider &amp; You</span>
                                    <span class="s5">You have arrived</span>
                                </span>
                            </div>
                            <div class="phone-home" aria-hidden="true"></div>
                            <div class="tap-hand" aria-hidden="true">
                        <svg viewBox="0 0 44 62" width="44" height="62" aria-hidden="true" focusable="false">
                            <rect x="13" y="1" width="9" height="32" rx="4.5" fill="#f2c6a0"/>
                            <path d="M6 35a7 7 0 0 1 7-7h20a7 7 0 0 1 7 7v10a9 9 0 0 1-9 9H15a9 9 0 0 1-9-9z" fill="#f2c6a0"/>
                            <rect x="22" y="24" width="8" height="14" rx="4" fill="#f2c6a0"/>
                            <rect x="29" y="26" width="8" height="13" rx="4" fill="#f2c6a0"/>
                            <path d="M9 38c-4-2-7 1-5 5l6 8z" fill="#f2c6a0"/>
                            <path d="M22 31v8M29.5 32v8M13 31h9" stroke="#d9a47c" stroke-width="1.2" stroke-linecap="round" fill="none"/>
                            <path d="M10 54h24l2 8H8z" fill="#0a2342"/>
                        </svg>
                            </div>
                        </div>
                    </div>
                </section>
            </div>
        </div>

        <!-- Why -->
        <section class="section section-white" id="about" aria-labelledby="why-title">
            <div class="shell split">
                <div>
                    <h2 id="why-title">Why do passengers and riders need Ibs-Rides?</h2>
                    <p><strong>Getting around should not be a struggle.</strong> Passengers wait too long, pay unpredictable prices, and never know who is behind the wheel. Riders work hard on the road and often feel like just another account number.</p>
                    <p>IBS-RIDES exists so both sides are treated as members of one community, with people at the center of every trip.</p>
                 
                </div>
                <div class="panel" data-speed="-0.05" aria-label="Built around people">
                    <div class="tablet-device">
                        <div class="tablet-display">
                            <div class="tablet-status" aria-hidden="true">
                                <span class="live-time">9:41</span>
                                <svg width="52" height="12" viewBox="0 0 52 12" fill="currentColor">
                                    <rect x="0" y="8" width="3" height="4" rx="1"/><rect x="5" y="5.5" width="3" height="6.5" rx="1"/><rect x="10" y="3" width="3" height="9" rx="1"/><rect x="15" y="0" width="3" height="12" rx="1"/>
                                    <path d="M25 4.2a7 7 0 0 1 10 0M27.2 6.6a4 4 0 0 1 5.6 0" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/><circle cx="30" cy="9.6" r="1.4"/>
                                    <rect x="39" y="1.5" width="12" height="9" rx="2.4" fill="none" stroke="currentColor" stroke-width="1.2"/><rect x="40.6" y="3.1" width="8" height="5.8" rx="1.2"/>
                                </svg>
                            </div>
                            <div class="tablet-body">
                                <h3>Built around people</h3>
                                <ul>
                                    <li>Commuters find a ride for everyday trips</li>
                                    <li>Riders connect with ride requests</li>
                                    <li>Members are part of the A&amp;C community</li>
                                    <li>One online account for everything</li>
                                </ul>
                            </div>
                            <div class="tablet-home" aria-hidden="true"></div>
                            <div class="tablet-dim" aria-hidden="true"></div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- Pillars -->
        <section class="section" id="rides" aria-labelledby="pillars-title">
            <div class="shell center">
                <h2 id="pillars-title">Moving people. Strengthening communities.</h2>
                <p class="section-intro">Ibs-Rides is built on dependable everyday rides, fair opportunity for riders, and transparent technology.</p>

                <div class="cards">
                    <article class="card" data-speed="0">
                        <div class="card-icon" aria-hidden="true">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="7" r="4"/><path d="M4 21c0-4.4 3.6-8 8-8s8 3.6 8 8"/></svg>
                        </div>
                        <h3>For commuters</h3>
                        <p>Find a ride for the everyday trips that keep life moving: work, school, errands, and home.</p>
                    </article>
                    <article class="card" data-speed="-0.04">
                        <div class="card-icon" aria-hidden="true">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 16l1.5-5.5A2 2 0 0 1 8.4 9h7.2a2 2 0 0 1 1.9 1.5L19 16"/><path d="M3 16h18v3H3z"/><circle cx="7.5" cy="19" r="1"/><circle cx="16.5" cy="19" r="1"/></svg>
                        </div>
                        <h3>For riders</h3>
                        <p>Connect with ride requests and make every journey count as part of a community that backs you.</p>
                    </article>
                    <article class="card" data-speed="-0.08">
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
                    <p class="section-intro">Ride hailing is the core of Ibs-Rides. Members connect through the platform to request and take rides, built on the same community spirit as Assurances &amp; Communities. See it from the rider's seat: get a request, accept it, pick up your passenger, and get them where they are going.</p>
                    <ul class="tags">
                        <li>Everyday commutes</li>
                        <li>Ride requests for riders</li>
                        <li>Community-first service</li>
                    </ul>
                    <p style="margin-top:28px"><a class="button button-outline" href="https://ibs-apps.com" target="_blank" rel="noopener noreferrer">Learn more</a></p>
                </div>

                <div class="phone" aria-hidden="true" data-speed="-0.06">
                    <div class="phone-screen">
                        <div class="phone-status">
                            <span class="live-time">9:41</span>
                            <svg width="52" height="12" viewBox="0 0 52 12" fill="currentColor" aria-hidden="true">
                                <rect x="0" y="8" width="3" height="4" rx="1"/><rect x="5" y="5.5" width="3" height="6.5" rx="1"/><rect x="10" y="3" width="3" height="9" rx="1"/><rect x="15" y="0" width="3" height="12" rx="1"/>
                                <path d="M25 4.2a7 7 0 0 1 10 0M27.2 6.6a4 4 0 0 1 5.6 0" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/><circle cx="30" cy="9.6" r="1.4"/>
                                <rect x="39" y="1.5" width="12" height="9" rx="2.4" fill="none" stroke="currentColor" stroke-width="1.2"/><rect x="40.6" y="3.1" width="8" height="5.8" rx="1.2"/>
                            </svg>
                        </div>
                        <div class="phone-top has-pill">
                            <div>Ibs-Rides<span>Rider mode</span></div>
                            <div class="rd-pill"><b class="p1">Online</b><b class="p2">To pickup</b><b class="p3">On trip</b></div>
                        </div>
                        <div class="phone-map-wrap">
                            <svg class="phone-map" viewBox="0 0 258 350" preserveAspectRatio="xMidYMid slice" focusable="false">
                                <rect width="258" height="350" fill="#e6eef8"/>
                                <g fill="#d3e3f4">
                                    <rect x="66" y="80" width="52" height="60" rx="4"/><rect x="139" y="80" width="52" height="60" rx="4"/>
                                    <rect x="66" y="160" width="52" height="60" rx="4"/><rect x="212" y="160" width="40" height="60" rx="4"/>
                                    <rect x="139" y="240" width="52" height="40" rx="4"/><rect x="6" y="240" width="44" height="40" rx="4"/>
                                </g>
                                <g fill="none" stroke="#ffffff" stroke-linecap="round" stroke-width="9">
                                    <path d="M-10 70H270M-10 150H270M-10 230H270M-10 290H270"/>
                                    <path d="M56 -10V360M129 -10V360M202 -10V360"/>
                                </g>

                                <!-- full rider path (invisible), used to move the rider -->
                                <path id="route-phone" d="M56 300 L56 242 Q56 230 68 230 L117 230 Q129 230 129 218 L129 162 Q129 150 141 150 L190 150 Q202 150 202 138 L202 100" fill="none" stroke="none"/>

                                <!-- trip to drop-off (dotted amber) -->
                                <path d="M129 190 L129 162 Q129 150 141 150 L190 150 Q202 150 202 138 L202 100" fill="none" stroke="#f2b134" stroke-linecap="round" stroke-linejoin="round" stroke-dasharray="0.1 11" stroke-width="5"/>
                                <!-- route to the passenger (solid blue), drawn after the ride is accepted -->
                                <path d="M56 300 L56 242 Q56 230 68 230 L117 230 Q129 230 129 218 L129 190" fill="none" stroke="#0f5bb5" stroke-linecap="round" stroke-linejoin="round" stroke-width="5" opacity="0">
                                    <animate attributeName="opacity" values="0;0;1;1;0;0" keyTimes="0;0.21;0.23;0.58;0.6;1" dur="24s" repeatCount="indefinite"/>
                                </path>

                                <!-- Drop-off pin -->
                                <g transform="translate(202 100)" font-family="'Public Sans', 'Segoe UI', Arial, sans-serif">
                                    <circle r="6" fill="#0a2342" opacity=".35"><animate attributeName="r" values="6;28" dur="2.4s" repeatCount="indefinite"/><animate attributeName="opacity" values=".35;0" dur="2.4s" repeatCount="indefinite"/></circle>
                                    <g>
                                        <animateTransform attributeName="transform" type="translate" values="0 0;0 -4;0 0" dur="1.6s" repeatCount="indefinite"/>
                                        <path d="M0 0C-5 -9 -16 -17 -16 -28A16 16 0 1 1 16 -28C16 -17 5 -9 0 0Z" fill="#0a2342" stroke="#ffffff" stroke-width="2"/>
                                        <path d="M-4 -19V-35" stroke="#ffffff" stroke-linecap="round" stroke-width="2"/>
                                        <path d="M-3 -35L8 -31L-3 -27Z" fill="#f2b134"/>
                                    </g>
                                    <g transform="translate(-27 8)">
                                        <rect width="54" height="16" rx="8" fill="#ffffff" stroke="#c9d3de"/>
                                        <text x="27" y="11.3" text-anchor="middle" font-size="9" font-weight="700" fill="#0a2342">Drop-off</text>
                                    </g>
                                </g>

                                <!-- Passenger pin (disappears once the passenger is on board) -->
                                <g transform="translate(129 190)" font-family="'Public Sans', 'Segoe UI', Arial, sans-serif">
                                    <animate attributeName="opacity" values="1;1;0;0" keyTimes="0;0.58;0.595;1" dur="24s" repeatCount="indefinite"/>
                                    <circle r="6" fill="#f2b134" opacity=".55"><animate attributeName="r" values="6;30" dur="2.4s" repeatCount="indefinite"/><animate attributeName="opacity" values=".55;0" dur="2.4s" repeatCount="indefinite"/></circle>
                                    <circle r="6" fill="#f2b134" opacity=".55"><animate attributeName="r" values="6;30" dur="2.4s" begin="1.2s" repeatCount="indefinite"/><animate attributeName="opacity" values=".55;0" dur="2.4s" begin="1.2s" repeatCount="indefinite"/></circle>
                                    <g>
                                        <animateTransform attributeName="transform" type="translate" values="0 0;0 -4;0 0" dur="1.6s" repeatCount="indefinite"/>
                                        <path d="M0 0C-5 -9 -16 -17 -16 -28A16 16 0 1 1 16 -28C16 -17 5 -9 0 0Z" fill="#f2b134" stroke="#ffffff" stroke-width="2"/>
                                        <text x="0" y="-24" text-anchor="middle" font-size="11" font-weight="800" fill="#0a2342">M</text>
                                    </g>
                                </g>

                                <!-- Pickup burst -->
                                <circle cx="129" cy="190" r="8" fill="none" stroke="#f2b134" stroke-width="3" opacity="0">
                                    <animate attributeName="r" values="8;8;40;40" keyTimes="0;0.52;0.56;1" dur="24s" repeatCount="indefinite"/>
                                    <animate attributeName="opacity" values="0;0.9;0;0" keyTimes="0;0.52;0.56;1" dur="24s" repeatCount="indefinite"/>
                                </circle>
                                <!-- Drop-off burst -->
                                <circle cx="202" cy="100" r="8" fill="none" stroke="#0f5bb5" stroke-width="3" opacity="0">
                                    <animate attributeName="r" values="8;8;40;40" keyTimes="0;0.84;0.88;1" dur="24s" repeatCount="indefinite"/>
                                    <animate attributeName="opacity" values="0;0.9;0;0" keyTimes="0;0.84;0.88;1" dur="24s" repeatCount="indefinite"/>
                                </circle>

                                <!-- You (the rider) -->
                                <g>
                                    <animateMotion dur="24s" repeatCount="indefinite" rotate="auto" calcMode="linear" keyPoints="0;0;0.531;0.531;1;1" keyTimes="0;0.22;0.52;0.58;0.84;1"><mpath href="#route-phone"/></animateMotion>
                                    <animate attributeName="opacity" values="1;1;0;0" keyTimes="0;0.97;0.985;1" dur="24s" repeatCount="indefinite"/>
                                    <circle r="12" fill="#0f5bb5" opacity=".5">
                                        <animate attributeName="r" values="12;30" dur="1.8s" repeatCount="indefinite"/>
                                        <animate attributeName="opacity" values=".55;0" dur="1.8s" repeatCount="indefinite"/>
                                    </circle>
                                    <circle r="12" fill="#ffffff" stroke="#0f5bb5" stroke-width="2"/>
                                    <path d="M6.5 0L-4.5 -6L-2 0L-4.5 6Z" fill="#0f5bb5"/>
                                </g>
                                <g font-family="'Public Sans', 'Segoe UI', Arial, sans-serif">
                                    <animateMotion dur="24s" repeatCount="indefinite" calcMode="linear" keyPoints="0;0;0.531;0.531;1;1" keyTimes="0;0.22;0.52;0.58;0.84;1"><mpath href="#route-phone"/></animateMotion>
                                    <animate attributeName="opacity" values="1;1;0;0" keyTimes="0;0.97;0.985;1" dur="24s" repeatCount="indefinite"/>
                                    <g transform="translate(17 -8)">
                                        <rect width="34" height="16" rx="8" fill="#0a2342"/>
                                        <text x="17" y="11.3" text-anchor="middle" font-size="9.5" font-weight="700" fill="#ffffff">You</text>
                                    </g>
                                </g>
                            </svg>
                        </div>
                        <div class="rd-card">
                            <!-- 1. Incoming request -->
                            <div class="rd-state rd-s1">
                                <div class="rd-row"><span class="rd-tag">New ride request</span><span class="rd-dist">0.8 km away</span></div>
                                <div class="rd-pax">
                                    <span class="rd-av">M</span>
                                    <span class="rd-who"><strong>Maria S.</strong><small>Member · Basak to Colon St.</small></span>
                                    <span class="rd-fare">₱85</span>
                                </div>
                                <div class="rd-actions"><span class="rd-decline">Decline</span><span class="rd-accept">Accept ride</span></div>
                            </div>
                            <!-- 2. Heading to pickup -->
                            <div class="rd-state rd-s2">
                                <div class="rd-row"><span class="rd-tag rd-tag-blue">Heading to pickup</span><span class="rd-dist">3 min</span></div>
                                <div class="rd-pax">
                                    <span class="rd-av">M</span>
                                    <span class="rd-who"><strong>Maria S. is waiting</strong><small>Pickup: Basak Highway</small></span>
                                </div>
                                <div class="rd-bar"><i></i></div>
                            </div>
                            <!-- 3. On trip -->
                            <div class="rd-state rd-s3">
                                <div class="rd-row"><span class="rd-tag rd-tag-amber">On trip</span><span class="rd-dist">6 min</span></div>
                                <div class="rd-pax">
                                    <span class="rd-av">M</span>
                                    <span class="rd-who"><strong>Riding with Maria S.</strong><small>Drop-off: Colon Street</small></span>
                                </div>
                                <div class="rd-bar"><i></i></div>
                            </div>
                            <!-- 4. Done -->
                            <div class="rd-state rd-s4">
                                <div class="rd-done">
                                    <span class="rd-check"></span>
                                    <strong>Trip completed</strong>
                                    <small>You earned ₱85. Thanks for moving the community.</small>
                                </div>
                            </div>
                        </div>
                        <div class="phone-home"></div>
                    </div>
                </div>
            </div>
        </section>

        <!-- Technology -->
        <section class="section" id="how-it-works" aria-labelledby="tech-title">
            <div class="shell center">
                <h2 id="tech-title">Technology that makes community rides possible</h2>
                <p class="section-intro">The Ibs-Rides online platform is what powers Ibs-Rides. It manages member accounts, connects commuters with riders, and keeps every transaction clear and traceable, so community rides stay simple, efficient, and accountable.</p>
            </div>
        </section>

        <!-- Membership -->
        <section class="section section-white" id="membership" aria-labelledby="member-title">
            <div class="shell center">
                <h2 id="member-title">Membership made simple</h2>
                <p class="section-intro">Membership is open to passengers and riders who want to be part of a community built on mutual support and fair, people-first rides.</p>

                <div class="member-grid">
                    <ul class="check-list">
                        <li>Open to passengers and riders</li>
                        <li>Part of the A&amp;C community</li>
                        <li>Passengers can also be riders</li>
                        <li>Support when you need it</li>
                    </ul>
                    <ul class="check-list">
                        <li>One account for everything</li>
                        <li>Quick online sign-up</li>
                        <li>Personal online account</li>
                    </ul>
                </div>

                <a class="button" href="https://ibs-apps.com" target="_blank" rel="noopener noreferrer">Become a member</a>
            </div>
        </section>

        <!-- FAQ -->
        <section class="section" id="faq" aria-labelledby="faq-title">
            <div class="shell center">
                <h2 id="faq-title">Frequently asked questions</h2>
                <p class="section-intro">Everything you need to know about Ibs-Rides and Assurances &amp; Communities.</p>

                <div class="faq">
                    <details>
                        <summary>What is Ibs-Rides?</summary>
                        <p>Ibs-Rides is the community ride hailing service of Assurances &amp; Communities (A&amp;C). It connects commuters who need a ride with riders who provide one, all through the IBS online platform.</p>
                    </details>
                    <details>
                        <summary>What is A&amp;C?</summary>
                        <p>Assurances &amp; Communities is a non-profit community organization built on mutual support. Ibs-Rides brings that same community spirit to everyday transportation.</p>
                    </details>
                    <details>
                        <summary>Who can join Ibs-Rides?</summary>
                        <p>Passengers and Riders who want to be part of the community can sign up as members through the IBS online platform.</p>
                    </details>
                    <details>
                        <summary>Can a passenger also be a rider?</summary>
                        <p>Yes. A passenger can also become a rider through the same IBS online account. There is no need to sign up again: log in to the IBS online platform, choose to take rides as a rider, and you can request rides as a passenger and take rides as a rider from one account.</p>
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
                        <summary>How do I install the Ibs-Rides app on Android?</summary>
                        <p>Select Download APK, then open the downloaded file. If Android asks, allow installs from your browser for this one time, then tap Install. APK files work on Android phones only.</p>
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
                    <a class="brand" href="/" aria-label="Ibs-Rides home">
                        <span class="brand-mark" aria-hidden="true">IBS</span>
                        <span>
                            <span class="brand-name">Ibs-Rides</span>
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
                        <li><a href="{{ asset('downloads/ibs-rides.apk') }}" download="IBS-RIDES.apk">Download APK</a></li>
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
                <span>&copy; {{ date('Y') }} Ibs-Rides. A service of Assurances &amp; Communities, Inc.</span>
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

    <script>
        /* Scroll parallax: data-speed (+ = drifts slower than the page, - = faster),
           data-origin="top" measures from page top, data-scale zooms the element so inner drift never shows gaps. */
        (function () {
            if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
            var items = Array.prototype.slice.call(document.querySelectorAll('[data-speed]')).map(function (el) {
                return {
                    el: el,
                    speed: parseFloat(el.getAttribute('data-speed')) || 0,
                    scale: parseFloat(el.getAttribute('data-scale')) || 1,
                    top: el.getAttribute('data-origin') === 'top',
                    center: 0
                };
            });
            var ticking = false;

            function measure() {
                items.forEach(function (i) { i.el.style.transform = 'none'; });
                items.forEach(function (i) {
                    var r = i.el.getBoundingClientRect();
                    i.center = r.top + window.pageYOffset + r.height / 2;
                });
                update();
            }

            function update() {
                ticking = false;
                var y = window.pageYOffset, vh = window.innerHeight;
                var k = window.innerWidth < 800 ? 0.5 : 1;
                items.forEach(function (i) {
                    var delta = i.top ? y : (y + vh / 2) - i.center;
                    var ty = Math.round(delta * i.speed * k * 10) / 10;
                    i.el.style.transform = 'translate3d(0,' + ty + 'px,0)' + (i.scale !== 1 ? ' scale(' + i.scale + ')' : '');
                });
            }

            function onScroll() {
                if (!ticking) { ticking = true; window.requestAnimationFrame(update); }
            }

            window.addEventListener('scroll', onScroll, { passive: true });
            window.addEventListener('resize', measure);
            window.addEventListener('load', measure);
            measure();
        })();
    </script>

    <script>
        (function () {
            document.addEventListener('contextmenu', function (event) {
                event.preventDefault();
            });

            document.addEventListener('keydown', function (event) {
                var key = event.key.toLowerCase();
                var modifier = event.ctrlKey || event.metaKey;
                var devToolsShortcut = modifier && event.shiftKey && ['i', 'j', 'c', 'k'].includes(key);
                var viewSourceShortcut = modifier && key === 'u';
                var zoomKey = ['+', '=', '-', '0'].includes(key) || ['numpadadd', 'numpadsubtract', 'numpad0'].includes(event.code.toLowerCase());
                var zoomShortcut = modifier && zoomKey;

                if (event.key === 'F12' || devToolsShortcut || viewSourceShortcut || zoomShortcut) {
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

    <script>
        /* Phone status bar clocks show the visitor's current time */
        (function () {
            var clocks = document.querySelectorAll('.live-time');
            if (!clocks.length) return;
            function tick() {
                var d = new Date();
                var h = d.getHours() % 12 || 12;
                var m = ('0' + d.getMinutes()).slice(-2);
                var text = h + ':' + m;
                clocks.forEach(function (el) { el.textContent = text; });
            }
            tick();
            setInterval(tick, 10000);
        })();
    </script>

    <script>
        (function () {
            if (!window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
            document.querySelectorAll('svg').forEach(function (svg) {
                if (svg.pauseAnimations) { svg.setCurrentTime(11); svg.pauseAnimations(); }
            });
        })();
    </script>
</body>
</html>