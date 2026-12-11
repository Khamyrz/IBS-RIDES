import 'dart:async';
import 'dart:convert';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/api_client.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:frontend/main.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lottie/lottie.dart';

void main() {
  /// The drop-off pin loops for as long as it is on the map, so once a
  /// destination exists pumpAndSettle has no steady frame to stop at. A
  /// bounded pump covers the real transitions without waiting for a loop to
  /// end, which is what these tests actually need.
  Future<void> settle(WidgetTester tester) async {
    for (var attempt = 0; attempt < 24; attempt++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Finder riderPerspectiveTransform() => find
      .descendant(
        of: find.byKey(const ValueKey('rider-navigation-perspective-map')),
        matching: find.byType(Transform),
      )
      .first;

  /// The place search and the reverse-geocode it triggers keep an
  /// indeterminate bar on screen while they are in flight, and a bar that
  /// never stops animating never lets pumpAndSettle settle. Pump until the
  /// bar has been gone for a few frames instead of asking for a steady state
  /// the app deliberately never reaches.
  Future<void> settleRequest(WidgetTester tester) async {
    var quietFrames = 0;
    for (var attempt = 0; attempt < 60 && quietFrames < 4; attempt++) {
      await tester.pump(const Duration(milliseconds: 50));
      quietFrames = find.byType(LinearProgressIndicator).evaluate().isEmpty
          ? quietFrames + 1
          : 0;
    }
    await tester.pump(const Duration(milliseconds: 300));
  }

  // A sign-in lands on the Home overview; the map is opened from its booking
  // or trip action. The key distinguishes the map stage from other views.
  Future<void> showMapStage(WidgetTester tester) async {
    bool hasMapStage() =>
        find
            .byKey(const ValueKey('rider-ride-progress'))
            .hitTestable()
            .evaluate()
            .isNotEmpty ||
        find
            .byKey(const ValueKey('rider-active-ride-map-card'))
            .hitTestable()
            .evaluate()
            .isNotEmpty ||
        find
            .byKey(const ValueKey('sheet-grabber'))
            .hitTestable()
            .evaluate()
            .isNotEmpty ||
        (find.text('Set a destination').evaluate().isNotEmpty &&
            find.byType(FlutterMap).hitTestable().evaluate().isNotEmpty);
    if (hasMapStage()) return;
    await tester.tap(find.byTooltip('Home'));
    await settle(tester);
    if (hasMapStage()) return;
    final serviceCard = find.byKey(
      const ValueKey('commuter-ride-service-card'),
    );
    final bookingAction = find.text('Book Ride');
    if (serviceCard.evaluate().isNotEmpty) {
      await tester.ensureVisible(serviceCard);
      await tester.tap(serviceCard);
    } else if (bookingAction.evaluate().isNotEmpty) {
      await tester.ensureVisible(bookingAction.first);
      await tester.tap(bookingAction.first);
    } else {
      final mapAction =
          [
            find.text('Track on map'),
            find.text('Open the map'),
            find.text('Go Online'),
          ].firstWhere(
            (finder) => finder.hitTestable().evaluate().isNotEmpty,
            orElse: () => find.byType(FlutterMap),
          );
      await tester.tap(mapAction.first);
    }
    // A saved drop-off puts a looping pin on the map, so there is no steady
    // frame for pumpAndSettle to stop at.
    await settle(tester);
    expect(
      find.byType(FlutterMap).evaluate().isNotEmpty ||
          find.text('Finding your location').evaluate().isNotEmpty,
      isTrue,
    );
  }

  // Both dashboards keep the booking panel out of the way until the map owner
  // asks for it, so every test that wants the form pulls it in first.
  Future<void> openBookingPanel(
    WidgetTester tester, {
    bool openRiderRequests = true,
  }) async {
    await tester.tap(find.byTooltip('Home'));
    await settle(tester);
    if (find.text('Set a destination').hitTestable().evaluate().isNotEmpty) {
      return;
    }
    if (find
        .byKey(const ValueKey('rider-ride-progress'))
        .evaluate()
        .isNotEmpty) {
      if (!openRiderRequests) return;
      final menu = find.byTooltip('Menu · long-press to go offline');
      await tester.tap(
        menu.hitTestable().evaluate().isNotEmpty
            ? menu
            : find.byTooltip('Menu'),
      );
      await settle(tester);
      await tester.tap(find.text('Nearby requests').last);
      await settle(tester);
      return;
    }
    final grabber = find.byKey(const ValueKey('sheet-grabber'));
    if (grabber.evaluate().isNotEmpty) {
      await tester.tap(grabber);
      await settle(tester);
      expect(find.byKey(const ValueKey('sheet-grabber')), findsNothing);
    } else {
      expect(find.text('Book a ride').hitTestable(), findsOneWidget);
    }
  }

  // Nearby Rider pins only belong to the "Choose a rider" step, so a test that
  // wants the field of pins walks there first: a device fix, the saved
  // drop-off, then the choice. The step puts the panel away by itself.
  Future<void> chooseRiderStep(WidgetTester tester) async {
    await showMapStage(tester);
    await tester.tap(find.byTooltip('Find my location'));
    await settle(tester);
    expect(find.text('Locating…'), findsNothing);
    await openBookingPanel(tester);
    await tester.ensureVisible(
      find.byKey(const ValueKey('commuter-find-rider-swipe-thumb')),
    );
    await settle(tester);
    await tester.drag(
      find.byKey(const ValueKey('commuter-find-rider-swipe-thumb')),
      const Offset(200, 0),
    );
    await settle(tester);
    expect(find.text('Tap a Rider on the map'), findsOneWidget);
  }

  // Messages, Notifications and Ride History are drawer destinations now, so a
  // test that wants one opens the inbox menu first and taps it by name.
  Future<void> openInboxDestination(WidgetTester tester, String label) async {
    tester.state<ScaffoldState>(find.byType(Scaffold).first).openDrawer();
    await tester.pumpAndSettle();
    expect(find.text('INBOX'), findsOneWidget);
    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text(label)),
    );
    await tester.pumpAndSettle();
  }

  test(
    'ride history requests the full page and reads the all-time summary',
    () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/rides/history.php');
        expect(request.url.queryParameters['limit'], '100');
        return http.Response(
          jsonEncode({
            'rides': [
              {'id': 51, 'status': 'Completed'},
            ],
            'summary': {
              'total_count': '51',
              'completed_count': '49',
              'cancelled_count': '2',
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
      api.restoreToken('test-token');
      addTearDown(api.close);

      final history = await api.rideHistory();

      expect(history.rides, hasLength(1));
      expect(history.totalCount, 51);
      expect(history.completedCount, 49);
      expect(history.cancelledCount, 2);
    },
  );

  test('ride statuses are normalized for restoration and details', () async {
    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => {
          'rides': [
            {'id': 5, 'status': ' in_progress '},
            {'id': 6, 'status': 'ARRIVING'},
          ],
        },
        '/rides/details.php' => {
          'ride': {'id': 5, 'status': 'in-progress'},
        },
        _ => {'error': 'Unexpected request.'},
      };
      return http.Response(
        jsonEncode(response),
        request.url.path == '/rides/history.php' ||
                request.url.path == '/rides/details.php'
            ? 200
            : 404,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);

    final history = await api.rideHistory();
    final details = await api.rideDetails(5);

    expect(history.rides.map((ride) => ride['status']), [
      'In Progress',
      'Arriving',
    ]);
    expect(details['status'], 'In Progress');
  });

  test('points requests up to one hundred ledger entries', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/points/me.php');
      expect(request.url.queryParameters['limit'], '100');
      return http.Response(
        jsonEncode({'balance': '25.00', 'transactions': []}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);

    final points = await api.points();

    expect(points['balance'], '25.00');
    expect(points['transactions'], isEmpty);
  });

  testWidgets('Rider Load tab summarizes ride fees and top-ups', (
    WidgetTester tester,
  ) async {
    final now = DateTime.now().toUtc();
    final timestamp = now.toIso8601String();
    final transactions = [
      for (var id = 1; id <= 5; id++)
        {
          'id': id,
          'entry_type': 'Debit',
          'kind': 'Ride commission',
          'amount': '5.00',
          'balance_after': '110.00',
          'created_at': timestamp,
          'reverted': 0,
        },
      {
        'id': 6,
        'entry_type': 'Credit',
        'kind': 'Top-up',
        'amount': '100.00',
        'balance_after': '135.00',
        'created_at': timestamp,
        'reverted': 0,
      },
    ];
    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/riders/availability.php' =>
          '{"online":false,"available":false,"approved":true}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => jsonEncode({
          'balance': '135.00',
          'transactions': transactions,
        }),
        '/topup/mine.php' => jsonEncode({
          'requests': [
            {
              'id': 501,
              'point_transaction_id': 6,
              'amount': '100.00',
              'status': 'Completed',
              'created_at': timestamp,
              'decided_at': timestamp,
            },
          ],
        }),
        _ => '{"error":"Unexpected test request."}',
      };
      return http.Response(
        response,
        request.url.path == '/rides/history.php' ||
                request.url.path == '/riders/availability.php' ||
                request.url.path == '/notifications.php' ||
                request.url.path == '/points/me.php' ||
                request.url.path == '/topup/mine.php'
            ? 200
            : 404,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Load'));
    await tester.pumpAndSettle();

    expect(find.text('Load Balance'), findsOneWidget);
    expect(find.text('₱135.00'), findsWidgets);
    expect(find.text('-₱25.00'), findsNWidgets(2));
    await tester.drag(find.byType(ListView).last, const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.text('Total Fees'), findsOneWidget);
    expect(find.text('Total TopUp'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ride request countdown expires after thirty seconds', (
    WidgetTester tester,
  ) async {
    var expired = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: Scaffold(
          body: RideRequestExpiryIndicator(
            requestId: 17,
            expiresAt: DateTime.now().toUtc().add(const Duration(seconds: 30)),
            onExpired: () => expired++,
          ),
        ),
      ),
    );

    expect(find.text('30'), findsOneWidget);
    await tester.pump(const Duration(seconds: 29));
    expect(find.text('1'), findsOneWidget);
    expect(expired, 0);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('0'), findsOneWidget);
    expect(expired, 1);
  });

  testWidgets('commuter finding-location stage shows the Lottie animation', (
    WidgetTester tester,
  ) async {
    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => '{"requests":[]}',
        '/geo/search.php' => '{"results":[{"label":"Ayala Triangle Gardens","latitude":14.5547,"longitude":121.0244}]}',
        '/points/me.php' => '{"balance":"0.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode =
          request.url.path == '/rides/history.php' ||
              request.url.path == '/rides/requests.php' ||
              request.url.path == '/geo/search.php' ||
              request.url.path == '/points/me.php' ||
              request.url.path == '/topup/mine.php'
          ? 200
          : 404;
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await showMapStage(tester);

    expect(find.text('Finding your location'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('commuter-finding-location-animation')),
      findsOneWidget,
    );
    final searchWithoutLocation = find.byKey(
      const ValueKey('commuter-search-pickup-without-location'),
    );
    expect(searchWithoutLocation, findsOneWidget);
    await tester.tap(searchWithoutLocation);
    await settle(tester);
    final pickupField = find.byKey(const ValueKey('commuter-pickup-search'));
    expect(pickupField, findsOneWidget);
    await tester.enterText(pickupField, 'Ayala');
    await tester.pump(const Duration(milliseconds: 700));
    await settleRequest(tester);
    final pickupSuggestion = find.byKey(
      const ValueKey('commuter-pickup-suggestion-Ayala Triangle Gardens'),
    );
    expect(pickupSuggestion, findsOneWidget);
    await tester.tap(pickupSuggestion);
    await settleRequest(tester);
    expect(
      tester.widget<TextField>(pickupField).controller!.text,
      'Ayala Triangle Gardens',
    );
    await tester.tap(find.byKey(const ValueKey('commuter-clear-pickup')));
    await tester.enterText(pickupField, 'Ayala');
    await tester.pump(const Duration(milliseconds: 700));
    await settleRequest(tester);
    expect(pickupSuggestion, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('account type selection leads to the sign-in form', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(IbsRidesApp(storage: _MemoryAppStorage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 5200));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(find.text('IBS-RIDES'), findsWidgets);
    expect(find.text('Commuter'), findsOneWidget);
    expect(find.text('Rider'), findsOneWidget);
    expect(tester.getRect(find.text('Rider')).bottom, lessThanOrEqualTo(600));
    expect(tester.takeException(), isNull);
    expect(find.text('Sign in'), findsNothing);
    // One mascot over the sheet and one in each of the two role keys.
    expect(find.byType(Lottie), findsNWidgets(3));

    // The entrance motion must land inside the same viewport it started in.
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.getRect(find.text('Rider')).bottom, lessThanOrEqualTo(600));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Commuter').first);
    await tester.pump();
    // Choosing an account no longer opens the form by itself: the pair of
    // keys is step one and "Continue" is what turns it into the sign-in.
    expect(find.text('Sign in as Commuter.'), findsNothing);
    await tester.tap(find.text('Continue'));
    await tester.pump();

    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Sign in as Commuter.'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.byTooltip('Show password'), findsOneWidget);
    expect(find.text('Change account type'), findsOneWidget);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);

    await tester.tap(find.text('Change account type'));
    await tester.pump();
    await tester.ensureVisible(find.text('Rider').first);
    await tester.tap(find.text('Rider').first);
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pump();

    expect(find.text('Sign in as Rider.'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    await tester.tap(find.text('Account ID').first);
    await tester.pump();
    expect(find.text('Account ID'), findsWidgets);
    expect(find.text('Login PIN'), findsOneWidget);
    expect(find.text('Email address'), findsNothing);
  });

  testWidgets('saved dark theme is restored at startup', (
    WidgetTester tester,
  ) async {
    final storage = _MemoryAppStorage()..values['ibs-theme-mode'] = 'dark';
    await tester.pumpWidget(IbsRidesApp(storage: storage));
    await tester.pump();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('theme follows the local day and night schedule by default', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(IbsRidesApp(storage: _MemoryAppStorage()));
    await tester.pump();

    final isNight = DateTime.now().hour < 6 || DateTime.now().hour >= 18;
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      isNight ? ThemeMode.dark : ThemeMode.light,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('commuter quick actions sit close to bottom navigation', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(455, 677);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => '{"requests":[]}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":"0.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      return http.Response(
        response,
        request.url.path == '/rides/history.php' ||
                request.url.path == '/rides/requests.php' ||
                request.url.path == '/notifications.php' ||
                request.url.path == '/points/me.php' ||
                request.url.path == '/topup/mine.php'
            ? 200
            : 404,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final quickActions = find.byKey(const ValueKey('overview-quick-actions'));
    final navigation = find.byKey(const ValueKey('commuter-bottom-navigation'));
    expect(
      tester.getRect(navigation).top - tester.getRect(quickActions).bottom,
      lessThanOrEqualTo(24),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('commuter overview keeps Book Ride and adds centered services', (
    WidgetTester tester,
  ) async {
    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => '{"requests":[]}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":"0.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      return http.Response(
        response,
        request.url.path == '/rides/history.php' ||
                request.url.path == '/rides/requests.php' ||
                request.url.path == '/notifications.php' ||
                request.url.path == '/points/me.php' ||
                request.url.path == '/topup/mine.php'
            ? 200
            : 404,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final walletCard = find.byKey(const ValueKey('commuter-wallet-card'));
    expect(
      find.descendant(of: walletCard, matching: find.text('₱0.00')),
      findsOneWidget,
    );
    expect(find.byTooltip('Hide balance'), findsOneWidget);
    expect(find.byTooltip('Top up points'), findsNothing);
    await tester.tap(find.byTooltip('Hide balance'));
    await tester.pump();
    expect(
      find.descendant(of: walletCard, matching: find.text('••••••')),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Show balance'));
    await tester.pump();
    expect(
      find.descendant(of: walletCard, matching: find.text('₱0.00')),
      findsOneWidget,
    );

    expect(find.text('Book Ride'), findsOneWidget);
    for (final label in [
      'Ride Service',
      'Errand Service',
      'Moving Service',
      'Delivery Service',
    ]) {
      await tester.scrollUntilVisible(
        find.text(label),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      expect(find.text(label), findsOneWidget);
      expect(tester.widget<Text>(find.text(label)).textAlign, TextAlign.center);
    }
    expect(find.text('Coming soon'), findsNWidgets(3));
    expect(find.text('Ride History'), findsNothing);
    expect(find.text('Notifications'), findsNothing);
    expect(find.text('Profile'), findsNothing);

    tester.state<ScaffoldState>(find.byType(Scaffold).first).openDrawer();
    await tester.pumpAndSettle();
    expect(find.text('Ride History'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Profile'), findsOneWidget);
  });

  testWidgets('Ride Service opens the commuter booking flow', (
    WidgetTester tester,
  ) async {
    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => '{"requests":[]}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":"0.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      return http.Response(
        response,
        request.url.path == '/rides/history.php' ||
                request.url.path == '/rides/requests.php' ||
                request.url.path == '/notifications.php' ||
                request.url.path == '/points/me.php' ||
                request.url.path == '/topup/mine.php'
            ? 200
            : 404,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('commuter-ride-service-card')),
    );
    await tester.pump();
    final rideCard = find.byKey(const ValueKey('commuter-ride-service-card'));
    final rideInkWell = find.descendant(
      of: rideCard,
      matching: find.byType(InkWell),
    );
    expect(rideInkWell, findsOneWidget);
    expect(tester.widget<InkWell>(rideInkWell).onTap, isNotNull);
    await tester.tap(rideInkWell);
    await settle(tester);

    expect(find.text('Ride Service'), findsNothing);
  });

  testWidgets(
    'Rider overview keeps history navigation without trips shortcut',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      final client = MockClient((request) async {
        final response = switch (request.url.path) {
          '/rides/history.php' => '{"rides":[]}',
          '/rides/requests.php' => '{"requests":[]}',
          '/notifications.php' => '{"notifications":[]}',
          '/points/me.php' => '{"balance":"0.00","transactions":[]}',
          '/topup/mine.php' => '{"requests":[]}',
          _ => '{}',
        };
        return http.Response(
          response,
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
      api.restoreToken('test-token');
      addTearDown(api.close);

      await tester.pumpWidget(
        MaterialApp(
          theme: appThemeFor(Brightness.light),
          home: RiderDashboard(
            api: api,
            storage: _MemoryAppStorage(),
            user: const {
              'id': 7,
              'first_name': 'Test',
              'last_name': 'Rider',
              'email': 'rider@example.com',
              'role': 'CLP',
            },
            onSignedOut: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Go Online').evaluate().isNotEmpty, isTrue);
      expect(find.text('Go Offline').evaluate().isNotEmpty, isTrue);
      expect(find.text('My Trips'), findsNothing);
      expect(find.byTooltip('Profile'), findsOneWidget);

      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('My Trips'), findsNothing);

      final recentTripsButton = find.byTooltip('Recent Trips');
      expect(recentTripsButton, findsOneWidget);
      await tester.tap(recentTripsButton);
      await tester.pumpAndSettle();
      expect(find.text('Ride History'), findsOneWidget);
    },
  );

  testWidgets('Rider ride history overview filters and restores records state', (
    WidgetTester tester,
  ) async {
    final timestamp = '2026-11-22 10:30:00';
    final today = DateTime.now();
    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final currentMonthLabel = '${monthNames[today.month - 1]} ${today.year}';
    final currentDayCount =
        today.year == 2026 && today.month == 11 && today.day == 22 ? '2' : '0';
    final currentDayKey =
        'rider-period-date-${today.year}-${today.month}-${today.day}';
    final currentDayMetricsKey =
        const Size(44, 44),
    final firstDayKey = 'rider-period-date-${today.year}-${today.month}-1';
    final firstDayMetricsKey =
        'rider-period-metrics-date-${today.year}-${today.month}-1';
    const novFirstDayKey = 'rider-period-date-2026-11-1';
    const novFirstDayMetricsKey = 'rider-period-metrics-date-2026-11-1';
        const Size(44, 44),
      if (request.url.path == '/rides/history.php') {
        return http.Response(
          jsonEncode({
            'rides': [
              {
                'id': 51,
                'status': 'Completed',
                'commuter_id': 801,
                'commuter_first_name': 'Jane',
                'commuter_last_name': 'Rider',
                'pickup_label': 'Home',
                'destination_label': 'Mall',
                'completed_at': timestamp,
                'fare_amount': '125.50',
              },
              {
                'id': 53,
                'status': 'Completed',
                'commuter_id': 803,
                'commuter_first_name': 'Alex',
                'commuter_last_name': 'Passenger',
                'pickup_label': 'Home',
                'destination_label': 'Mall',
                'completed_at': '2026-11-22 11:30:00',
                'fare_amount': '24.50',
              },
              {
                'id': 52,
                'status': 'Completed',
                'commuter_id': 802,
                'commuter_first_name': 'John',
                'commuter_last_name': 'Commuter',
                'pickup_label': 'Home',
                'destination_label': 'Office',
                'completed_at': '2026-10-10 09:00:00',
                'fare_amount': '60.00',
              },
              if (today.month < 12)
                {
                  'id': 54,
                  'status': 'Completed',
                  'commuter_id': 804,
                  'commuter_first_name': 'Future',
                  'commuter_last_name': 'Passenger',
                  'pickup_label': 'Home',
                  'destination_label': 'Airport',
                  'completed_at':
                      '${today.year}-${(today.month + 1).toString().padLeft(2, '0')}-05 09:00:00',
                  'fare_amount': '0.00',
                },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final body = switch (request.url.path) {
        '/rides/requests.php' => '{"requests":[]}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":"0.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        '/riders/availability.php' =>
          '{"online":false,"available":false,"approved":true}',
        _ => '{}',
      };
      return http.Response(
        body,
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await openInboxDestination(tester, 'Ride History');
    expect(find.text('Ride History'), findsOneWidget);
    expect(find.text('RIDES BY DATE'), findsOneWidget);
    expect(find.text("Today's earning"), findsOneWidget);
    final dateEarningsSize = tester.getSize(
      find.byKey(const ValueKey('rider-earnings-summary')),
    );
    final dateAllRidesSize = tester.getSize(
      find.byKey(const ValueKey('rider-all-rides-summary')),
    );
    expect(dateEarningsSize.width, greaterThan(dateAllRidesSize.width));
    final dateTextWidgets = tester.widgetList<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('rider-earnings-summary')),
        matching: find.byType(Text),
      ),
    );
    expect(dateTextWidgets.any((text) => text.style?.fontSize == 19), isTrue);
    expect(
      find.text('${today.day} ${monthNames[today.month - 1]}'),
      findsWidgets,
    );
    expect(
      find.byKey(const ValueKey('rider-period-metrics-header')),
      findsOneWidget,
    );
    expect(find.byKey(ValueKey(currentDayKey)), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(ValueKey(currentDayMetricsKey)),
        matching: find.text(currentDayCount),
      ),
      findsNWidgets(2),
    );
    if (today.day != 1) {
      expect(find.byKey(ValueKey(firstDayKey)), findsNothing);
    }
    if (today.year != 2026 || today.month != 11 || today.day != 22) {
      expect(
        find.byKey(const ValueKey('rider-period-date-2026-11-22')),
        findsNothing,
      );
    }
    expect(find.text('10 Oct 2026'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('rider-overview-filter-year')));
    await tester.pumpAndSettle();
    expect(find.text('${today.year}'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('rider-earnings-summary')),
        matching: find.text('₱210.00'),
      ),
      findsOneWidget,
    );
    final yearEarningsAmount = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('rider-earnings-summary')),
        matching: find.text('₱210.00'),
      ),
    );
    expect(yearEarningsAmount.style?.fontSize, 19);
    for (var month = today.month + 1; month <= 12; month++) {
      expect(
        find.byKey(ValueKey('rider-period-month-${today.year}-$month')),
        findsNothing,
      );
    }
    expect(
      find.byKey(ValueKey('rider-period-month-${today.year}-${today.month}')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('rider-overview-filter-year')));
    await tester.pumpAndSettle();
    final pastYear = today.year - 1;
    final dialogList = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(ListView),
    );
    await tester.drag(dialogList, const Offset(0, -140));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('rider-filter-year-$pastYear')));
    await tester.pumpAndSettle();
    expect(find.text('$pastYear'), findsOneWidget);
    final pastDecemberKey = 'rider-period-month-$pastYear-12';
    await tester.scrollUntilVisible(find.byKey(ValueKey(pastDecemberKey)), 300);
    expect(find.byKey(ValueKey(pastDecemberKey)), findsOneWidget);
    final pastJanuaryKey = 'rider-period-month-$pastYear-1';
    await tester.scrollUntilVisible(find.byKey(ValueKey(pastJanuaryKey)), 300);
    expect(find.byKey(ValueKey(pastJanuaryKey)), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('rider-overview-filter-year')),
      -300,
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('rider-overview-filter-clear')),
      -300,
    );
    await tester.tap(find.byKey(const ValueKey('rider-overview-filter-clear')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rider-overview-filter-year')));
    await tester.pumpAndSettle();
    final januaryKey = 'rider-period-month-${today.year}-1';
    final januaryMetricsKey = 'rider-period-metrics-month-${today.year}-1';
    await tester.scrollUntilVisible(find.byKey(ValueKey(januaryKey)), 300);
    expect(find.text('Jan ${today.year}'), findsOneWidget);
    expect(find.byKey(ValueKey(januaryKey)), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(ValueKey(januaryMetricsKey)),
        matching: find.text('0'),
      ),
      findsNWidgets(2),
    );
    await tester.tap(find.byKey(ValueKey(januaryKey)));
    await tester.pumpAndSettle();
    final januaryFirstDayKey = 'rider-period-date-${today.year}-1-1';
    await tester.scrollUntilVisible(
      find.byKey(ValueKey(januaryFirstDayKey)),
      300,
    );
    expect(find.byKey(ValueKey(januaryFirstDayKey)), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('rider-overview-filter-clear')),
      -300,
    );
    await tester.tap(find.byKey(const ValueKey('rider-overview-filter-clear')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('rider-overview-filter-month')),
    );
    await tester.tap(find.byKey(const ValueKey('rider-overview-filter-month')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rider-overview-filter-date')));
    await tester.pumpAndSettle();
    expect(
      find.text('${today.day} ${monthNames[today.month - 1]}'),
      findsWidgets,
    );
    expect(find.text('Select date'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('rider-overview-filter-date')));
    await tester.pumpAndSettle();
    expect(find.text('Select date'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('rider-overview-filter-month')));
    await tester.pumpAndSettle();
    expect(find.text(currentMonthLabel), findsOneWidget);
    expect(find.byKey(ValueKey(currentDayKey)), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rider-overview-filter-month')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rider-filter-month-11')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rider-filter-month-11')));
    await tester.pumpAndSettle();
    expect(find.text('Nov 2026'), findsOneWidget);
    expect(find.text('Month Earnings'), findsOneWidget);
    final earningsSize = tester.getSize(
      find.byKey(const ValueKey('rider-earnings-summary')),
    );
    final allRidesSize = tester.getSize(
      find.byKey(const ValueKey('rider-all-rides-summary')),
    );
    expect(earningsSize.width, greaterThan(allRidesSize.width));
    final earningsAmount = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('rider-earnings-summary')),
        matching: find.text('₱150.00'),
      ),
    );
    expect(earningsAmount.style?.fontSize, 19);
    expect(earningsAmount.style?.color, isNotNull);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('rider-earnings-summary')),
        matching: find.text('₱150.00'),
      ),
      findsOneWidget,
    );
    expect(find.text('Passengers'), findsOneWidget);
    expect(find.text('Passenger'), findsWidgets);
    expect(find.text('Trips'), findsOneWidget);
    expect(find.text('Trip'), findsWidgets);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey(novFirstDayKey)),
      300,
    );
    expect(find.byKey(const ValueKey(novFirstDayKey)), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey(novFirstDayMetricsKey)),
        matching: find.text('0'),
      ),
      findsNWidgets(2),
    );

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('rider-period-date-2026-11-22')),
      -300,
    );
    final novemberTwentySecondMetrics = find.byKey(
      const ValueKey('rider-period-date-2026-11-22'),
    );
    expect(
      find.descendant(
        of: novemberTwentySecondMetrics,
        matching: find.text('₱150.00'),
      ),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('rider-period-date-2026-11-22')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ride History'), findsOneWidget);
    expect(find.text('22 Nov'), findsOneWidget);
    expect(find.text('Home → Mall'), findsNWidgets(2));
    expect(find.text('Home → Office'), findsNothing);
    expect(find.text('₱125.50'), findsOneWidget);
    expect(find.text('₱24.50'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('rider-ride-history-back')));
    await tester.pumpAndSettle();
    expect(find.text('Ride History'), findsOneWidget);
    expect(find.text('Nov 2026'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rider-overview-filter-clear')));
    await tester.pumpAndSettle();

    expect(find.byKey(ValueKey(currentDayKey)), findsOneWidget);
    expect(find.text('10 Oct 2026'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('rider-overview-filter-month')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('rider-period-date-2026-11-22')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('rider-period-date-2026-11-22')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ride History'), findsOneWidget);
    expect(find.text('Home → Mall'), findsNWidgets(2));
    expect(find.text('Home → Office'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('rider-ride-history-back')));
    await tester.pumpAndSettle();
    expect(find.text('22 Nov'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('rider-period-date-2026-11-22')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('rider-period-date-2026-11-22')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rider-filter-clear')));
    await tester.pumpAndSettle();
    expect(find.text('Ride History'), findsOneWidget);
    expect(find.byKey(ValueKey(currentDayKey)), findsOneWidget);
    expect(find.text('10 Oct 2026'), findsNothing);
  });

  testWidgets('opening Rider ride history refreshes fares', (
    WidgetTester tester,
  ) async {
    var historyRequests = 0;
    final completedAt = DateTime.now().toUtc().toIso8601String();
    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => () {
          historyRequests++;
          return historyRequests == 1
              ? '{"rides":[]}'
              : jsonEncode({
                  'rides': [
                    {
                      'id': 91,
                      'status': 'Completed',
                      'commuter_id': 801,
                      'completed_at': completedAt,
                      'fare_amount': '45.00',
                    },
                  ],
                });
        }(),
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":"0.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        '/riders/availability.php' =>
          '{"online":false,"available":false,"approved":true}',
        _ => '{"error":"Unexpected test request."}',
      };
      return http.Response(
        response,
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(historyRequests, 1);

    await openInboxDestination(tester, 'Ride History');
    await tester.pumpAndSettle();

    expect(historyRequests, 2);
    expect(find.text('Ride History'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('rider-earnings-summary')),
        matching: find.text('₱45.00'),
      ),
      findsOneWidget,
    );
    final now = DateTime.now();
    expect(
      find.descendant(
        of: find.byKey(
          ValueKey('rider-period-date-${now.year}-${now.month}-${now.day}'),
        ),
        matching: find.text('₱45.00'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('opening Commuter ride history refreshes fares', (
    WidgetTester tester,
  ) async {
    var historyRequests = 0;
    final completedAt = DateTime.now().toUtc().toIso8601String();
    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => () {
          historyRequests++;
          return historyRequests == 1
              ? '{"rides":[]}'
              : jsonEncode({
                  'rides': [
                    {
                      'id': 92,
                      'status': 'Completed',
                      'rider_id': 701,
                      'completed_at': completedAt,
                      'fare_amount': '46.00',
                    },
                  ],
                });
        }(),
        '/rides/requests.php' => '{"requests":[]}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":"0.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        '/commuters/saved-places.php' => '{"places":[]}',
        '/commuters/nearby-riders.php' => '{"riders":[]}',
        '/riders/update-location.php' => '{"ok":true}',
        _ => '{"error":"Unexpected test request."}',
      };
      return http.Response(
        response,
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 5,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(historyRequests, 1);

    await openInboxDestination(tester, 'Ride History');
    await tester.pumpAndSettle();

    expect(historyRequests, 2);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('commuter-fare-summary')),
        matching: find.text('₱46.00'),
      ),
      findsOneWidget,
    );
    final now = DateTime.now();
    expect(
      find.descendant(
        of: find.byKey(
          ValueKey('commuter-period-date-${now.year}-${now.month}-${now.day}'),
        ),
        matching: find.text('₱46.00'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('commuter Home starts a destination search from the overview', (
    WidgetTester tester,
  ) async {
    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => '{"requests":[]}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":"0.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        '/geo/search.php' => '{"results":[{"label":"Ayala Triangle Gardens","latitude":14.5547,"longitude":121.0244}]}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode =
          request.url.path == '/geo/search.php' ||
              request.url.path == '/rides/history.php' ||
              request.url.path == '/rides/requests.php' ||
              request.url.path == '/notifications.php' ||
              request.url.path == '/points/me.php' ||
              request.url.path == '/topup/mine.php'
          ? 200
          : 404;
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final destinationSearch = find.byKey(
      const ValueKey('commuter-overview-destination-search'),
    );
    expect(destinationSearch, findsOneWidget);
    expect(
      tester.widget<TextField>(destinationSearch).decoration?.hintText,
      'Search destination',
    );
    expect(
      tester.widget<TextField>(destinationSearch).textAlign,
      TextAlign.center,
    );
    expect(find.byTooltip('Center on my location'), findsOneWidget);
    expect(find.text('Ready when you are'), findsNothing);

    await tester.enterText(destinationSearch, 'Ayala');
    await tester.pump(const Duration(milliseconds: 800));
    await settleRequest(tester);
    expect(find.text('Ayala Triangle Gardens'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'location retries timeouts without treating saved map coordinates as a fix',
    (WidgetTester tester) async {
      final freshPosition = <String, dynamic>{
        'latitude': 14.6123,
        'longitude': 121.0345,
        'accuracy': 8.0,
        'altitude': 0.0,
        'heading': 0.0,
        'heading_accuracy': 0.0,
        'speed': 0.0,
        'speed_accuracy': 0.0,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
      var currentPositionCalls = 0;
      const methods = MethodChannel('flutter.baseflow.com/geolocator');
      const updates = EventChannel('flutter.baseflow.com/geolocator_updates');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(methods, (call) async {
        switch (call.method) {
          case 'isLocationServiceEnabled':
            return true;
          case 'checkPermission':
          case 'requestPermission':
            return 2;
          case 'getCurrentPosition':
            currentPositionCalls++;
            if (currentPositionCalls == 1) {
              return Completer<Object?>().future;
            }
            return freshPosition;
          default:
            return null;
        }
      });
      messenger.setMockStreamHandler(
        updates,
        MockStreamHandler.inline(onListen: (arguments, events) {}),
      );
      addTearDown(() {
        messenger.setMockMethodCallHandler(methods, null);
        messenger.setMockStreamHandler(updates, null);
      });

      final client = MockClient((request) async {
        final response = switch (request.url.path) {
          '/rides/history.php' => '{"rides":[],"summary":{"total_count":0,"completed_count":0,"cancelled_count":0}}',
          '/rides/requests.php' => '{"requests":[]}',
          '/notifications.php' => '{"notifications":[]}',
          '/points/me.php' => '{"balance":"0.00","transactions":[]}',
          '/topup/mine.php' => '{"requests":[]}',
          '/commuter/saved-places.php' => '{"places":[]}',
          '/commuters/nearby-riders.php' => '{"riders":[]}',
          _ => '{}',
        };
        return http.Response(
          response,
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
      api.restoreToken('test-token');
      addTearDown(api.close);
      final storage = _MemoryAppStorage()
        ..values['ibs-dashboard-42'] = jsonEncode({
          'currentLocation': [10.0, 100.0],
          'pickup': [10.0, 100.0],
          'mapCenter': [10.0, 100.0],
          'mapZoom': 14,
        });

      await tester.pumpWidget(
        MaterialApp(
          theme: appThemeFor(Brightness.light),
          home: CommuterDashboard(
            api: api,
            storage: storage,
            user: const {
              'id': 42,
              'first_name': 'Test',
              'last_name': 'Commuter',
              'role': 'CLB',
            },
            onSignedOut: () async {},
          ),
        ),
      );
      await settle(tester);
      final initialPositionCalls = currentPositionCalls;
      expect(initialPositionCalls, greaterThan(0));

      await tester.pump(const Duration(seconds: 12));
      await settle(tester);

      expect(currentPositionCalls, greaterThan(initialPositionCalls));
      final persisted = jsonDecode(
        storage.values['ibs-dashboard-42']!,
      ) as Map<String, dynamic>;
      expect(persisted['currentLocation'], [14.6123, 121.0345]);
      expect(persisted['pickup'], [14.6123, 121.0345]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'commuter Home can search again after clearing a map destination',
    (WidgetTester tester) async {
      final client = MockClient((request) async {
        if (request.url.host == 'router.project-osrm.org') {
          return http.Response(
            '{"code":"Ok","routes":[{"distance":4200,"duration":600,'
            '"geometry":{"type":"LineString","coordinates":'
            '[[121.0,14.6],[121.005,14.585]]}}]}',
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        final response = switch (request.url.path) {
          '/rides/history.php' => '{"rides":[]}',
          '/rides/requests.php' => '{"requests":[]}',
          '/notifications.php' => '{"notifications":[]}',
          '/points/me.php' => '{"balance":"0.00","transactions":[]}',
          '/topup/mine.php' => '{"requests":[]}',
          '/geo/search.php' =>
            request.url.queryParameters['q'] == 'Ayala'
                ? '{"results":[{"label":"Ayala Triangle Gardens","latitude":14.5547,"longitude":121.0244}]}'
                : '{"results":[{"label":"Makati Square","latitude":14.56,"longitude":121.03}]}',
          '/geo/reverse.php' => '{"label":"Makati City"}',
          '/commuters/saved-places.php' => '{"places":[]}',
          '/commuters/nearby-riders.php' => '{"riders":[]}',
          '/riders/update-location.php' => '{"ok":true}',
          _ => '{"error":"Unexpected test request."}',
        };
        return http.Response(
          response,
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
      api.restoreToken('test-token');
      addTearDown(api.close);
      _mockDeviceLocation(tester, latitude: 14.6, longitude: 121.0);

      await tester.pumpWidget(
        MaterialApp(
          theme: appThemeFor(Brightness.light),
          home: CommuterDashboard(
            api: api,
            storage: _MemoryAppStorage(),
            user: const {
              'id': 42,
              'first_name': 'Test',
              'last_name': 'Commuter',
              'role': 'CLB',
            },
            onSignedOut: () async {},
          ),
        ),
      );
      await settle(tester);

      final homeSearch = find.byKey(
        const ValueKey('commuter-overview-destination-search'),
      );
      await tester.enterText(homeSearch, 'Ayala');
      await tester.pump(const Duration(milliseconds: 800));
      await settleRequest(tester);
      await tester.tap(find.text('Ayala Triangle Gardens'));
      await settle(tester);

      if (find.byType(FlutterMap).hitTestable().evaluate().isEmpty) {
        await showMapStage(tester);
      }
      await tester.tap(find.byTooltip('Clear destination'));
      await settle(tester);
      await tester.tap(find.byTooltip('Home'));
      await settle(tester);

      expect(homeSearch, findsOneWidget);
      await tester.tap(homeSearch);
      await tester.enterText(homeSearch, 'Makati');
      await tester.pump(const Duration(milliseconds: 800));
      await settleRequest(tester);

      expect(find.text('Makati Square'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'commuter Home ignores stale destination failures and keeps searching',
    (WidgetTester tester) async {
      final requestA = Completer<http.Response>();
      final requestB = Completer<http.Response>();
      final client = MockClient((request) async {
        if (request.url.path == '/geo/search.php') {
          return switch (request.url.queryParameters['q']) {
            'Alpha' => requestA.future,
            'Bravo' => requestB.future,
            _ => http.Response(
              '{"error":"Unexpected test query."}',
              400,
              headers: {'content-type': 'application/json'},
            ),
          };
        }
        final response = switch (request.url.path) {
          '/rides/history.php' ||
          '/rides/requests.php' ||
          '/notifications.php' ||
          '/points/me.php' ||
          '/topup/mine.php' => '{"ok":true}',
          _ => '{"error":"Unexpected test request."}',
        };
        return http.Response(
          response,
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
      api.restoreToken('test-token');
      addTearDown(api.close);

      await tester.pumpWidget(
        MaterialApp(
          theme: appThemeFor(Brightness.light),
          home: CommuterDashboard(
            api: api,
            storage: _MemoryAppStorage(),
            user: const {
              'id': 42,
              'first_name': 'Test',
              'last_name': 'Commuter',
              'email': 'commuter@example.com',
              'role': 'CLB',
            },
            onSignedOut: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final destinationSearch = find.byKey(
        const ValueKey('commuter-overview-destination-search'),
      );
      await tester.enterText(destinationSearch, 'Alpha');
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump();

      await tester.enterText(destinationSearch, 'Bravo');
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump();

      requestA.complete(
        http.Response(
          '{"error":"Stale request failed"}',
          500,
          headers: {'content-type': 'application/json'},
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      requestB.complete(
        http.Response(
          '{"results":[{"label":"Bravo Center","latitude":14.56,"longitude":121.03}]}',
          200,
          headers: {'content-type': 'application/json'},
        ),
      );
      await settleRequest(tester);

      expect(find.text('Bravo Center'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'commuter Home resolves a query re-entered while its request is in flight',
    (WidgetTester tester) async {
      final requestAlpha = Completer<http.Response>();
      var alphaSearchCalls = 0;
      final client = MockClient((request) async {
        if (request.url.path == '/geo/search.php') {
          if (request.url.queryParameters['q'] == 'Alpha') {
            alphaSearchCalls++;
            return requestAlpha.future;
          }
        }
        final response = switch (request.url.path) {
          '/rides/history.php' ||
          '/rides/requests.php' ||
          '/notifications.php' ||
          '/points/me.php' ||
          '/topup/mine.php' => '{"ok":true}',
          '/geo/search.php' => '{"results":[]}',
          _ => '{"error":"Unexpected test request."}',
        };
        return http.Response(
          response,
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
      api.restoreToken('test-token');
      addTearDown(api.close);

      await tester.pumpWidget(
        MaterialApp(
          theme: appThemeFor(Brightness.light),
          home: CommuterDashboard(
            api: api,
            storage: _MemoryAppStorage(),
            user: const {
              'id': 42,
              'first_name': 'Test',
              'last_name': 'Commuter',
              'role': 'CLB',
            },
            onSignedOut: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final destinationSearch = find.byKey(
        const ValueKey('commuter-overview-destination-search'),
      );
      await tester.enterText(destinationSearch, 'Alpha');
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump();
      await tester.enterText(destinationSearch, 'Bravo');
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump();
      await tester.enterText(destinationSearch, 'Alpha');
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump();

      requestAlpha.complete(
        http.Response(
          '{"results":[{"label":"Alpha Center","latitude":14.56,"longitude":121.03}]}',
          200,
          headers: {'content-type': 'application/json'},
        ),
      );
      await settleRequest(tester);

      expect(alphaSearchCalls, 1);
      expect(find.text('Alpha Center'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final size in [const Size(390, 844), const Size(320, 720)]) {
    testWidgets('commuter dashboard fits a ${size.width.toInt()}px phone', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final client = MockClient((request) async {
        final body = switch (request.url.path) {
          '/rides/history.php' => '{"rides":[]}',
          '/rides/requests.php' => '{"requests":[]}',
          '/conversations.php' => '{"conversations":[]}',
          '/points/me.php' => '{"balance":"20.00","transactions":[{"id":44,"entry_type":"Debit","kind":"Reversal","amount":"10.00","note":"Reverted entry #43","balance_after":"20.00","reverted":0,"created_at":"2026-11-09 18:08:00"}]}',
          '/topup/mine.php' => '{"requests":[{"id":401,"amount":"125.00","status":"Completed","created_at":"2026-11-10 01:52:00"},{"id":402,"amount":"75.00","status":"Pending","created_at":"2026-11-10 01:42:00"}]}',
          _ => '{"error":"Unexpected test request."}',
        };
        final statusCode =
            request.url.path == '/rides/history.php' ||
                request.url.path == '/rides/requests.php' ||
                request.url.path == '/conversations.php' ||
                request.url.path == '/points/me.php' ||
                request.url.path == '/topup/mine.php'
            ? 200
            : 404;
        return http.Response(
          body,
          statusCode,
          headers: {'content-type': 'application/json'},
        );
      });
      final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
      api.restoreToken('test-token');
      addTearDown(api.close);

      await tester.pumpWidget(
        MaterialApp(
          theme: appThemeFor(Brightness.light),
          home: CommuterDashboard(
            api: api,
            storage: _MemoryAppStorage(),
            user: const {
              'id': 42,
              'first_name': 'Test',
              'last_name': 'Commuter',
              'email': 'commuter@example.com',
              'role': 'CLB',
            },
            onSignedOut: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // A sign-in lands on the Home overview, so the map has to be asked for.
      expect(
        find.byKey(
          const ValueKey('commuter-overview-destination-search-frame'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('commuter-overview-destination-search')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextField>(
              find.byKey(
                const ValueKey('commuter-overview-destination-search'),
              ),
            )
            .decoration
            ?.hintText,
        'Search destination',
      );
      expect(find.byTooltip('Center on my location'), findsOneWidget);
      expect(find.byType(FlutterMap), findsNothing);
      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
      expect(find.byTooltip('Top up points'), findsNothing);
      await showMapStage(tester);
      expect(find.text('Finding your location'), findsOneWidget);
      expect(find.byTooltip('Top up points'), findsOneWidget);
      expect(
        find.text(
          'Finding your location and eligible nearby Riders automatically…',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Refresh location'), findsNothing);
      // Three keys in the bar, in order, and every one of them on screen.
      var previousTabX = 0.0;
      for (final label in ['Message', 'Home', 'Profile']) {
        final tabX = tester.getCenter(find.byTooltip(label)).dx;
        expect(tabX, greaterThan(previousTabX));
        previousTabX = tabX;
        expect(
          tester.getRect(find.byTooltip(label)).bottom,
          lessThanOrEqualTo(size.height),
        );
      }
      expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
      expect(find.byIcon(Icons.chat_bubble), findsNothing);
      expect(find.text('Request ride'), findsNothing);
      expect(tester.takeException(), isNull);

      // Alerts and trips remain in the panel; Messages is also in the bar.
      Future<void> openDestinations() async {
        tester.state<ScaffoldState>(find.byType(Scaffold).first).openDrawer();
        await tester.pumpAndSettle();
        expect(find.text('INBOX'), findsOneWidget);
      }

      await openDestinations();
      await tester.tap(find.text('Ride History'));
      await tester.pumpAndSettle();
      expect(find.text('Ride History'), findsOneWidget);
      expect(find.text('No ride history yet'), findsOneWidget);
      expect(find.text('RIDES BY DATE'), findsOneWidget);
      // The bar stays put whatever the panel was used to open.
      expect(find.byTooltip('Message'), findsOneWidget);
      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Commuter profile'), findsOneWidget);
      expect(find.text('commuter@example.com'), findsOneWidget);
      expect(find.text('Account ID'), findsOneWidget);
      expect(find.text('Transaction history'), findsOneWidget);
      expect(find.text('Success sound'), findsOneWidget);
      expect(find.text('Error / cancellation sound'), findsOneWidget);
      expect(find.text('Customize'), findsNWidgets(2));
      expect(find.text('₱125.00'), findsNothing);
      await tester.tap(find.text('Transaction history'));
      await tester.pumpAndSettle();
      expect(find.text('Transaction history'), findsOneWidget);
      expect(find.text('₱125.00'), findsOneWidget);
      expect(find.textContaining('Successful · 10 November'), findsOneWidget);
      expect(find.text('₱75.00'), findsOneWidget);
      expect(find.textContaining('Pending · 10 November'), findsOneWidget);
      expect(find.text('Reversal'), findsOneWidget);
      expect(find.textContaining('Reverted entry #43'), findsOneWidget);
      expect(find.byTooltip('New top up'), findsOneWidget);
      expect(find.text('Success sound'), findsNothing);
      expect(find.text('Error / cancellation sound'), findsNothing);
      expect(find.text('Top-up history'), findsNothing);
      await tester.tap(find.byIcon(Icons.arrow_back).first);
      await tester.pumpAndSettle();
      expect(find.text('Commuter profile'), findsOneWidget);
      expect(find.text('₱125.00'), findsNothing);
      await openDestinations();
      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing new yet.'), findsOneWidget);
      await openDestinations();
      await tester.tap(find.text('Messages'));
      await tester.pumpAndSettle();
      expect(find.text('Conversations'), findsOneWidget);
      expect(find.text('No conversations yet'), findsOneWidget);
      await tester.tap(find.byTooltip('Home'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(
          const ValueKey('commuter-overview-destination-search-frame'),
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
      expect(find.text('Trips taken'), findsNothing);
      expect(find.text('Trips driven'), findsNothing);
      expect(find.text('In history'), findsNothing);
      expect(find.text('Recent rides'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('commuter booking fits 320px with both Rider states', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient((request) async {
      if (request.url.host == 'router.project-osrm.org') {
        return http.Response(
          '{"code":"Ok","routes":[{"distance":4200,"duration":600,'
          '"geometry":{"type":"LineString","coordinates":'
          '[[121.0,14.6],[121.02,14.55]]}}]}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => '{"requests":[]}',
        '/geo/search.php' => '{"results":[{"label":"Saved destination","latitude":14.55,"longitude":121.02}]}',
        '/commuters/nearby-riders.php' => '{"riders":[{"id":13,"first_name":"Nearby Rider","name":"Nearby Pin Name","latitude":14.601,"longitude":121.001,"distance_meters":250,"rating_average":3.2,"vehicle":{"make":"Honda","model":"Click","color":"Black","type":"Car/Taxi"}}]}',
        '/commuters/rider-details.php' => '{"rider":{"id":13,"name":"Profile Rider","photo_path":"profiles/profile.png","latitude":14.7,"longitude":121.1,"distance_meters":9000,"vehicle":{"make":"Yamaha","model":"NMAX","color":"Silver","type":"Motorcycle","photo_path":"vehicles/nmax.png"},"total_rides":42,"rating_average":4.67,"rating_count":15}}',
        '/riders/update-location.php' => '{"ok":true}',
        '/geo/reverse.php' => '{"label":"Saved destination"}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/rides/requests.php' ||
        '/geo/search.php' ||
        '/commuters/nearby-riders.php' ||
        '/commuters/rider-details.php' ||
        '/riders/update-location.php' ||
        '/geo/reverse.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-42'] = jsonEncode({
        'currentLocation': [14.6, 121.0],
        'pickup': [14.6, 121.0],
        'destination': [14.55, 121.02],
        'destinationLabel': 'Saved destination',
        'mapCenter': [14.6, 121.0],
        'mapZoom': 14,
      });
    _mockDeviceLocation(tester, latitude: 14.6, longitude: 121.0);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
    await showMapStage(tester);

    await tester.tap(find.byTooltip('Find my location'));
    await settle(tester);
    await openBookingPanel(tester);
    final destinationSearch = find.byKey(
      const ValueKey('commuter-destination-search'),
    );
    await tester.enterText(destinationSearch, 'Saved');
    await tester.pump(const Duration(milliseconds: 700));
    await settleRequest(tester);
    await tester.tap(find.text('Saved destination'));
    await settleRequest(tester);

    expect(find.text('Choose a rider'), findsOneWidget);
    expect(find.text('Request ride'), findsNothing);
    expect(find.text('Chat with driver'), findsNothing);
    expect(find.textContaining('₱'), findsNothing);
    expect(tester.takeException(), isNull);

    await chooseRiderStep(tester);
    final mainMap = find.descendant(
      of: find.byKey(const ValueKey('commuter-main-map')),
      matching: find.byType(FlutterMap),
    );
    await tester.tap(
      find.descendant(of: mainMap, matching: find.byIcon(Icons.directions_car)),
    );
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('rider-profile-choose')));
    await settle(tester);
    for (var attempt = 0; attempt < 40; attempt++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.text('Request ride').evaluate().isNotEmpty) break;
    }
    expect(find.text('Request ride'), findsOneWidget);
    expect(find.text('4.7'), findsOneWidget);
    final arrivalBand = find.byKey(
      const ValueKey('commuter-trip-estimate-band'),
    );
    expect(
      find.descendant(of: arrivalBand, matching: find.text('Rider pickup')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: arrivalBand, matching: find.text('About 1 min away')),
      findsOneWidget,
    );
    expect(find.text('Profile Rider'), findsOneWidget);
    expect(find.text('Silver Yamaha NMAX'), findsOneWidget);
    expect(find.textContaining('250 m away'), findsOneWidget);
    expect(find.textContaining('Nearby Rider'), findsNothing);
    final selectedAvatar = tester.widget<CircleAvatar>(
      find.byType(CircleAvatar).first,
    );
    expect(
      (selectedAvatar.foregroundImage as NetworkImage?)?.url,
      contains('profiles/profile.png'),
    );
    expect(find.text('Chat with driver'), findsNothing);
    expect(find.textContaining('₱'), findsNothing);
    await tester.ensureVisible(find.text('Request ride'));
    expect(
      tester.getRect(find.text('Request ride')).left,
      greaterThanOrEqualTo(0),
    );
    expect(
      tester.getRect(find.text('Request ride')).right,
      lessThanOrEqualTo(320),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('destination booking keeps a full map under its fixed sheet', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var routeRequestFails = false;
    final client = MockClient((request) async {
      if (request.url.host == 'router.project-osrm.org') {
        if (routeRequestFails) {
          return http.Response('{"code":"NoRoute","routes":[]}', 503);
        }
        return http.Response(
          '{"code":"Ok","routes":[{"distance":4200,"duration":600,'
          '"geometry":{"type":"LineString","coordinates":'
          '[[121.0,14.6],[121.005,14.585],[121.011,14.574],'
          '[121.02,14.55]]}}]}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path == '/commuters/saved-places.php') {
        return http.Response(
          jsonEncode({
            'places': request.method == 'POST'
                ? (jsonDecode(request.body) as Map<String, dynamic>)['places']
                : <dynamic>[],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => '{"requests":[]}',
        '/geo/search.php' => '{"results":[{"label":"Ayala Triangle Gardens","latitude":14.5547,"longitude":121.0244}]}',
        '/geo/reverse.php' => '{"label":"Makati City"}',
        '/commuters/nearby-riders.php' => '{"riders":[]}',
        '/riders/update-location.php' => '{"ok":true}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":"20.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/rides/requests.php' ||
        '/geo/search.php' ||
        '/geo/reverse.php' ||
        '/commuters/nearby-riders.php' ||
        '/riders/update-location.php' ||
        '/notifications.php' ||
        '/points/me.php' ||
        '/topup/mine.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    _mockDeviceLocation(tester, latitude: 14.6, longitude: 121.0);
    final storage = _MemoryAppStorage();

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Book Ride').first);
    await settle(tester);
    final destinationSearch = find.byKey(
      const ValueKey('commuter-destination-search'),
    );
    expect(
      tester.widget<TextField>(destinationSearch).decoration?.hintText,
      'Search destination',
    );
    expect(find.byIcon(Icons.search_rounded), findsOneWidget);
    expect(find.byTooltip('Center on my location'), findsOneWidget);
    await tester.enterText(destinationSearch, 'Ayala');
    await tester.pump(const Duration(milliseconds: 800));
    await settleRequest(tester);
    await tester.tap(find.text('Ayala Triangle Gardens'));
    await settleRequest(tester);

    final bottomNavigation = find.byKey(
      const ValueKey('commuter-bottom-navigation'),
    );
    expect(bottomNavigation, findsOneWidget);
    expect(find.byTooltip('Message'), findsOneWidget);
    expect(find.byTooltip('Home'), findsOneWidget);
    expect(find.byTooltip('Profile'), findsOneWidget);
    final destinationField = tester.getRect(destinationSearch);
    final savePlaceFinder = find.byKey(
      const ValueKey('commuter-save-location'),
    );
    final savePlace = tester.getRect(savePlaceFinder);
    final minimap = find.byKey(const ValueKey('commuter-route-preview-map'));
    final map = find.descendant(of: minimap, matching: find.byType(FlutterMap));
    final sheet = find.byKey(const ValueKey('commuter-booking-sheet-surface'));
    expect(minimap, findsOneWidget);
    expect(map, findsOneWidget);
    expect(sheet, findsOneWidget);
    final routeLayer = find.descendant(
      of: map,
      matching: find.byType(PolylineLayer),
    );
    expect(routeLayer, findsOneWidget);
    expect(
      tester
          .widget<PolylineLayer>(routeLayer)
          .polylines
          .single
          .points
          .any(
            (point) => point.latitude == 14.585 && point.longitude == 121.005,
          ),
      isTrue,
    );
    final mapRect = tester.getRect(map);
    final sheetRect = tester.getRect(sheet);
    final navigationRect = tester.getRect(bottomNavigation);
    expect(mapRect.top, closeTo(0, 1));
    expect(mapRect.bottom, closeTo(navigationRect.top, 1));
    expect(sheetRect.top, greaterThan(mapRect.top));
    expect(sheetRect.top, greaterThan(mapRect.height * 0.3));
    expect(sheetRect.top, lessThan(mapRect.bottom));
    final visibleMapRect = mapRect.intersect(
      Rect.fromLTRB(mapRect.left, mapRect.top, mapRect.right, sheetRect.top),
    );
    expect(visibleMapRect.height, greaterThan(0));
    expect(destinationField.top, greaterThanOrEqualTo(sheetRect.top));
    expect(destinationField.bottom, lessThan(sheetRect.bottom));
    expect(savePlace.top, greaterThanOrEqualTo(sheetRect.top));
    expect(savePlace.top, greaterThanOrEqualTo(destinationField.bottom));
    expect(savePlace.bottom, lessThan(sheetRect.bottom));
    expect(find.text('Save location'), findsOneWidget);
    expect(
      find.descendant(
        of: savePlaceFinder,
        matching: find.byIcon(Icons.bookmark_add_outlined),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .getRect(
            find.descendant(
              of: map,
              matching: find.byKey(const ValueKey('commuter-dropoff-marker')),
            ),
          )
          .center
          .dy,
      lessThan(sheetRect.top),
    );
    final findRiderSwipe = find.byKey(
      const ValueKey('commuter-find-rider-swipe'),
    );
    expect(findRiderSwipe, findsOneWidget);
    expect(tester.getRect(findRiderSwipe).bottom, lessThan(navigationRect.top));
    expect(findRiderSwipe.hitTestable(), findsOneWidget);
    expect(tester.getRect(findRiderSwipe).bottom, lessThan(sheetRect.bottom));
    final viewFullMap = find.byKey(const ValueKey('commuter-view-full-map'));
    expect(viewFullMap.hitTestable(), findsOneWidget);
    expect(find.text('View full map'), findsNothing);
    final viewFullMapSize = tester.getSize(viewFullMap);
    await tester.tap(viewFullMap);
    await settle(tester);
    expect(
      find.byKey(const ValueKey('commuter-return-to-booking')),
      findsNothing,
    );
    expect(sheet, findsNothing);
    expect(tester.getRect(map).height, closeTo(mapRect.height, 1));
    final fullMapControls = find.byKey(
      const ValueKey('commuter-full-map-controls'),
    );
    expect(fullMapControls, findsOneWidget);
    final fullMapControlsRect = tester.getRect(fullMapControls);
    expect(fullMapControlsRect.bottom, lessThanOrEqualTo(720));
    expect(fullMapControlsRect.top, greaterThan(0));
    final pickupFrame = find.byKey(
      const ValueKey('commuter-floating-pickup-field-frame'),
    );
    final destinationFrame = find.byKey(
      const ValueKey('commuter-floating-destination-field-frame'),
    );
    expect(pickupFrame, findsOneWidget);
    expect(destinationFrame, findsOneWidget);
    expect(tester.getSize(pickupFrame), tester.getSize(destinationFrame));
    final compactRouteSummary = find.byKey(
      const ValueKey('commuter-full-map-route-summary'),
    );
    expect(compactRouteSummary, findsOneWidget);
    final compactRouteSummaryRect = tester.getRect(compactRouteSummary);
    expect(compactRouteSummaryRect.height, lessThan(28));
    expect(
      find.descendant(of: pickupFrame, matching: find.text('Pickup')),
      findsNothing,
    );
    final backArrow = find.byKey(const ValueKey('commuter-back-home'));
    final fullMapProgress = tester.getRect(
      find.descendant(
        of: fullMapControls,
        matching: find.byKey(const ValueKey('commuter-ride-progress')),
      ),
    );
    expect(
      fullMapProgress.top,
      greaterThan(tester.getRect(destinationFrame).bottom),
    );
    expect(fullMapProgress.width, lessThanOrEqualTo(280));
    expect(fullMapProgress.height, lessThanOrEqualTo(76));
    expect(
      fullMapProgress.center.dx,
      closeTo(fullMapControlsRect.center.dx, 1),
    );
    expect(compactRouteSummaryRect.top, greaterThan(fullMapProgress.top));
    expect(compactRouteSummaryRect.bottom, lessThan(fullMapProgress.bottom));
    expect(
      compactRouteSummaryRect.center.dx,
      closeTo(fullMapProgress.center.dx, 1),
    );
    expect(compactRouteSummaryRect.width, lessThan(fullMapProgress.width));
    expect(viewFullMapSize, const Size(44, 44));
    expect(tester.getSize(backArrow), const Size(44, 44));
    expect(
      find.byKey(const ValueKey('commuter-return-to-booking')),
      findsNothing,
    );
    final pickupSymbol = find.descendant(
      of: pickupFrame,
      matching: find.byIcon(Icons.my_location_rounded),
    );
    final pickupSearch = find.descendant(
      of: pickupFrame,
      matching: find.byKey(const ValueKey('commuter-pickup-search')),
    );
    final destinationSymbol = find.descendant(
      of: destinationFrame,
      matching: find.byIcon(Icons.search_rounded),
    );
    final floatingDestinationSearch = find.descendant(
      of: destinationFrame,
      matching: find.byKey(const ValueKey('commuter-destination-search')),
    );
    expect(
      tester.getRect(pickupSearch).left,
      greaterThan(tester.getRect(pickupSymbol).right),
    );
    expect(
      tester.getRect(floatingDestinationSearch).left,
      greaterThan(tester.getRect(destinationSymbol).right),
    );
    expect(
      find.descendant(
        of: destinationFrame,
        matching: find.byTooltip('Center on my location'),
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<FlutterMap>(map).options.interactionOptions.flags,
      InteractiveFlag.all,
    );
    expect(tester.getRect(find.text('Current: Rider')).top, greaterThan(0));
    expect(findRiderSwipe.hitTestable(), findsOneWidget);
    expect(
      tester.getRect(findRiderSwipe).bottom,
      lessThanOrEqualTo(fullMapControlsRect.bottom),
    );
    expect(
      tester.getRect(find.byType(TextField).first).bottom,
      lessThanOrEqualTo(fullMapControlsRect.bottom),
    );
    expect(
      tester.getRect(find.text('Your current location')).bottom,
      lessThanOrEqualTo(fullMapControlsRect.bottom),
    );
    final fullMapPickupSearch = find.byKey(
      const ValueKey('commuter-pickup-search'),
    );
    await tester.enterText(fullMapPickupSearch, 'Ayala');
    await tester.pump(const Duration(milliseconds: 700));
    await settleRequest(tester);
    final fullMapPickupSuggestion = find.byKey(
      const ValueKey('commuter-pickup-suggestion-Ayala Triangle Gardens'),
    );
    expect(fullMapPickupSuggestion, findsOneWidget);
    await tester.tap(fullMapPickupSuggestion);
    await settleRequest(tester);
    expect(
      tester.widget<TextField>(fullMapPickupSearch).controller!.text,
      'Ayala Triangle Gardens',
    );
    final clearFullMapPickup = find.byKey(
      const ValueKey('commuter-clear-pickup'),
    );
    expect(clearFullMapPickup.hitTestable(), findsOneWidget);
    await tester.tap(clearFullMapPickup);
    await settleRequest(tester);
    expect(tester.widget<TextField>(fullMapPickupSearch).controller!.text, '');
    expect(clearFullMapPickup, findsNothing);
    final toggleLocationFields = find.byKey(
      const ValueKey('commuter-toggle-full-map-fields'),
    );
    expect(toggleLocationFields.hitTestable(), findsOneWidget);
    await tester.tap(toggleLocationFields);
    await settle(tester);
    expect(pickupFrame, findsNothing);
    expect(destinationFrame, findsNothing);
    expect(
      find.descendant(
        of: fullMapControls,
        matching: find.byKey(const ValueKey('commuter-ride-progress')),
      ),
      findsOneWidget,
    );
    expect(findRiderSwipe.hitTestable(), findsOneWidget);
    await tester.tap(toggleLocationFields);
    await settle(tester);
    expect(pickupFrame, findsOneWidget);
    expect(destinationFrame, findsOneWidget);
    expect(tester.widget<IconButton>(backArrow).tooltip, 'Back to booking');
    await tester.tap(backArrow);
    await settle(tester);
    expect(sheet, findsOneWidget);
    expect(find.text('Ready when you are'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('commuter-view-full-map')));
    await settle(tester);
    expect(sheet, findsNothing);

    MapCamera previewCamera() => MapCamera.of(
      tester.element(
        find.descendant(of: map, matching: find.byType(TileLayer)),
      ),
    );
    final pickupMarker = find.byKey(const ValueKey('commuter-pickup-marker'));
    expect(pickupMarker, findsOneWidget);
    final bookingMapCard = tester.widget<CommuterRoutePreviewCard>(
      find.byType(CommuterRoutePreviewCard),
    );
    final originalPickup = bookingMapCard.pickup;
    final pickupDragZoom = previewCamera().zoom;
    final pickupDragCenter = previewCamera().center;
    await tester.drag(pickupMarker, const Offset(36, 20));
    await settleRequest(tester);
    expect(previewCamera().zoom, closeTo(pickupDragZoom, 0.001));
    expect(
      previewCamera().center.latitude,
      closeTo(pickupDragCenter.latitude, 0.000001),
    );
    expect(
      previewCamera().center.longitude,
      closeTo(pickupDragCenter.longitude, 0.000001),
    );
    expect(
      tester
          .widget<CommuterRoutePreviewCard>(
            find.byType(CommuterRoutePreviewCard),
          )
          .pickup,
      isNot(originalPickup),
    );
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('commuter-pickup-search')),
          )
          .controller!
          .text,
      'Makati City',
    );
    final destinationMarker = find.byKey(
      const ValueKey('commuter-dropoff-marker'),
    );
    await tester.dragFrom(mapRect.center, const Offset(-70, 45));
    await settle(tester);
    expect(tester.takeException(), isNull);
    await tester.dragFrom(
      tester.getCenter(
        find.byKey(const ValueKey('commuter-find-rider-swipe-thumb')),
      ),
      Offset(tester.getSize(findRiderSwipe).width, 0),
    );
    await settle(tester);
    expect(find.text('Riders Nearby'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('commuter-close-rider-selection')),
    );
    await settle(tester);
    expect(viewFullMap.hitTestable(), findsOneWidget);
    expect(sheet, findsOneWidget);

    await tester.ensureVisible(savePlaceFinder);
    await tester.tap(savePlaceFinder);
    await settle(tester);
    final saveNameField = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(saveNameField, 'Work');
    await tester.pump();
    expect(tester.widget<TextField>(saveNameField).controller!.text, 'Work');
    final dialogSaveButton = find.widgetWithText(FilledButton, 'Save');
    expect(tester.widget<FilledButton>(dialogSaveButton).onPressed, isNotNull);
    await tester.tap(dialogSaveButton);
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);

    expect(storage.persistentValues, contains('ibs-commuter-saved-places-42'));
    final savedPlaces = jsonDecode(
      storage.persistentValues['ibs-commuter-saved-places-42']!,
    ) as List<dynamic>;
    expect(savedPlaces, hasLength(1));
    final savedPlace = savedPlaces.single as Map<String, dynamic>;
    expect(savedPlace['name'], 'Work');
    expect(savedPlace['label'], 'Ayala Triangle Gardens');
    expect(savedPlace['latitude'], closeTo(14.5547, 0.000001));
    expect(savedPlace['longitude'], closeTo(121.0244, 0.000001));
    final savedPlaceChip = find.text('Work');
    expect(savedPlaceChip, findsOneWidget);
    await tester.tap(savedPlaceChip);
    await settleRequest(tester);
    expect(find.text('Ayala Triangle Gardens'), findsWidgets);

    await tester.tap(viewFullMap);
    await settle(tester);
    await tester.dragFrom(mapRect.center, const Offset(0, -240));
    await settle(tester);
    final originalDestination = tester
        .widget<CommuterRoutePreviewCard>(find.byType(CommuterRoutePreviewCard))
        .destination;
    final destinationDragZoom = previewCamera().zoom;
    final destinationDragCenter = previewCamera().center;
    await tester.drag(destinationMarker, const Offset(-24, 28));
    await settleRequest(tester);
    expect(previewCamera().zoom, closeTo(destinationDragZoom, 0.001));
    expect(
      previewCamera().center.latitude,
      closeTo(destinationDragCenter.latitude, 0.000001),
    );
    expect(
      previewCamera().center.longitude,
      closeTo(destinationDragCenter.longitude, 0.000001),
    );
    expect(
      tester
          .widget<CommuterRoutePreviewCard>(
            find.byType(CommuterRoutePreviewCard),
          )
          .destination,
      isNot(originalDestination),
    );
    await tester.tap(find.byKey(const ValueKey('commuter-back-home')));
    await settle(tester);

    final splitSheetList = tester.widget<ListView>(
      find.descendant(of: sheet, matching: find.byType(ListView)),
    );
    expect(splitSheetList.physics, isA<ClampingScrollPhysics>());

    await tester.tap(viewFullMap);
    await settle(tester);
    expect(sheet, findsNothing);
    await tester.tap(find.byTooltip('Clear destination'));
    await settle(tester);
    expect(sheet, findsOneWidget);
    expect(find.text('Book a ride'), findsOneWidget);
    final bookingSurface = find.byKey(
      const ValueKey('commuter-booking-sheet-surface'),
    );
    expect(bookingSurface.hitTestable(), findsOneWidget);
    expect(tester.getRect(bookingSurface).top, closeTo(0, 1));
    expect(
      find.byKey(const ValueKey('commuter-return-to-booking')),
      findsNothing,
    );

    routeRequestFails = true;
    await tester.enterText(
      find.byKey(const ValueKey('commuter-destination-search')),
      'Ayala',
    );
    await tester.pump(const Duration(milliseconds: 800));
    await settleRequest(tester);
    await tester.tap(find.text('Ayala Triangle Gardens'));
    await settleRequest(tester);
    expect(find.textContaining('Could not load a road route'), findsOneWidget);
    expect(
      find.descendant(of: map, matching: find.byType(PolylineLayer)),
      findsNothing,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('Rider map has no sheet and centers compact Ride Progress', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const served = {
      '/rides/history.php',
      '/rides/requests.php',
      '/riders/availability.php',
      '/riders/nearby-requests.php',
      '/riders/nearby-commuters.php',
      '/riders/update-location.php',
      '/commuters/nearby-riders.php',
    };
    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => '{"requests":[]}',
        '/riders/availability.php' => '{"online":true,"available":true,"approved":true,"vehicle_type":"Motorcycle"}',
        '/riders/nearby-requests.php' => '{"requests":[]}',
        '/riders/nearby-commuters.php' => '{"commuters":[]}',
        '/riders/update-location.php' => '{"updated":true}',
        '/commuters/nearby-riders.php' => '{"riders":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      return http.Response(
        response,
        served.contains(request.url.path) ? 200 : 404,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);

    const snapshot =
        '{"currentLocation":[14.6,121.0],"pickup":[14.6,121.0],'
        '"destination":null,"mapCenter":[14.6,121.0],"mapZoom":14}';
    final grabber = find.byKey(const ValueKey('sheet-grabber'));

    for (final role in ['CLP']) {
      final isRider = role == 'CLP';
      // The body of the panel each role keeps on the sheet.
      final panelBody = isRider
          ? find.byKey(const ValueKey('rider-ride-progress'))
          : find.text('Book a ride');
      // Whether that body is actually on the map, rather than parked below
      // its bottom edge — or never built at all, which is what a sheet with
      // no extent at all comes to.
      bool panelIsShowing() =>
          panelBody.evaluate().isNotEmpty &&
          tester.getRect(panelBody).top < 844;
      final storage = _MemoryAppStorage()
        ..values[isRider ? 'ibs-dashboard-7' : 'ibs-dashboard-42'] = snapshot;
      if (isRider) {
        _mockDeviceLocation(tester, latitude: 14.6, longitude: 121.0);
      }
      await tester.pumpWidget(
        MaterialApp(
          theme: appThemeFor(Brightness.light),
          home: isRider
              ? RiderDashboard(
                  api: api,
                  storage: storage,
                  user: const {
                    'id': 7,
                    'first_name': 'Test',
                    'last_name': 'Rider',
                    'email': 'rider@example.com',
                    'role': 'CLP',
                  },
                  onSignedOut: () async {},
                )
              : CommuterDashboard(
                  api: api,
                  storage: storage,
                  user: const {
                    'id': 42,
                    'first_name': 'Test',
                    'last_name': 'Commuter',
                    'email': 'commuter@example.com',
                    'role': 'CLB',
                  },
                  onSignedOut: () async {},
                ),
        ),
      );
      await tester.pumpAndSettle();
      await showMapStage(tester);

      expect(find.byTooltip('Navigate with Waze'), findsNothing);

      if (isRider) {
        expect(grabber, findsNothing);
        expect(
          find.byKey(const ValueKey('rider-dashboard-sheet')),
          findsNothing,
        );
        final progress = find.byKey(const ValueKey('rider-ride-progress'));
        expect(progress, findsOneWidget);
        final mapRect = tester.getRect(find.byType(FlutterMap));
        final progressRect = tester.getRect(progress);
        expect(progressRect.left, greaterThanOrEqualTo(mapRect.left));
        expect(progressRect.center.dx, closeTo(mapRect.center.dx, 1));
        expect(progressRect.center.dy, greaterThan(mapRect.center.dy));
        expect(progressRect.width, lessThan(mapRect.width * 0.75));
        expect(find.byTooltip('Top up points'), findsNothing);
        expect(find.text('You’re online'), findsNothing);
        expect(find.byKey(const ValueKey('rider-map-status')), findsNothing);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        continue;
      }

      // Nothing but the pill is on the bottom edge, and it is on the map, not
      // over a sheet: the panel behind it is out of the way entirely.
      expect(grabber, findsOneWidget);
      expect(
        tester.getRect(grabber).bottom,
        greaterThanOrEqualTo(
          tester.getRect(find.byType(FlutterMap)).bottom - 2,
        ),
      );
      expect(panelIsShowing(), isFalse);

      await tester.drag(grabber, const Offset(0, -80));
      await tester.pumpAndSettle();
      expect(panelIsShowing(), isTrue, reason: 'role=$role');
      expect(grabber, findsNothing);
      final hidePanel = isRider
          ? find.byTooltip('Hide panel')
          : find.byIcon(Icons.keyboard_arrow_down_rounded);
      expect(hidePanel, findsOneWidget);
      await tester.tap(hidePanel);
      await tester.pumpAndSettle();
      expect(find.text('Book a ride'), findsOneWidget);
      expect(grabber, findsNothing);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
  });

  testWidgets('saved Home marker loops only while visible on the active map', (
    WidgetTester tester,
  ) async {
    final home = const LatLng(14.6, 121.0);
    var remotePlaces = <Map<String, dynamic>>[];
    var remotePlaceWrites = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/commuters/saved-places.php') {
        if (request.method == 'POST') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          remotePlaces = (body['places'] as List<dynamic>)
              .cast<Map<String, dynamic>>();
          remotePlaceWrites++;
        }
        return http.Response(
          jsonEncode({'places': remotePlaces}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => '{"requests":[]}',
        '/commuters/nearby-riders.php' => '{"riders":[]}',
        '/riders/update-location.php' => '{"ok":true}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":"20.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/rides/requests.php' ||
        '/commuters/nearby-riders.php' ||
        '/commuters/saved-places.php' ||
        '/riders/update-location.php' ||
        '/notifications.php' ||
        '/points/me.php' ||
        '/topup/mine.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    _mockDeviceLocation(
      tester,
      latitude: home.latitude,
      longitude: home.longitude,
    );
    final storage = _MemoryAppStorage()
      ..persistentValues['ibs-commuter-saved-places-42'] = jsonEncode([
        {
          'name': 'Home',
          'label': 'Home',
          'latitude': home.latitude,
          'longitude': home.longitude,
        },
      ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settle(tester);
    expect(remotePlaceWrites, 1);
    expect(remotePlaces.single['name'], 'Home');
    await showMapStage(tester);
    await tester.tap(find.byTooltip('Find my location'));
    await settle(tester);

    final homeAnimation = find.byKey(
      const ValueKey('commuter-saved-home-marker-animation'),
    );
    expect(homeAnimation, findsOneWidget);
    final rawAnimation = find.byType(RawLottie);
    expect(rawAnimation, findsOneWidget);
    final initialProgress = tester.widget<RawLottie>(rawAnimation).progress;
    expect(tester.widget<RawLottie>(rawAnimation).composition, isNotNull);
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      tester.widget<RawLottie>(rawAnimation).progress,
      isNot(initialProgress),
    );
    final map = find.byKey(const ValueKey('commuter-main-map'));
    final mapRect = tester.getRect(map);
    await tester.dragFrom(mapRect.center, const Offset(900, 0));
    await settle(tester);
    expect(homeAnimation, findsNothing);

    await tester.tap(find.byTooltip('Find my location'));
    await settle(tester);
    expect(homeAnimation, findsOneWidget);
    expect(tester.widget<RawLottie>(rawAnimation).composition, isNotNull);
    await tester.tap(find.byTooltip('Profile'));
    await settle(tester);
    expect(homeAnimation, findsNothing);
    await showMapStage(tester);
    expect(tester.widget<RawLottie>(rawAnimation).composition, isNotNull);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settle(tester);
    await showMapStage(tester);
    expect(
      find.byKey(const ValueKey('commuter-saved-home-marker')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'dragging selected saved Home moves its saved marker with the destination',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const home = LatLng(14.6, 121.0);
      final client = MockClient((request) async {
        if (request.url.host == 'router.project-osrm.org') {
          return http.Response(
            '{"routes":[{"geometry":{"coordinates":[[121.0,14.6],[121.01,14.61]]}}]}',
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path == '/commuters/saved-places.php') {
          return http.Response(
            jsonEncode({
              'places': request.method == 'POST'
                  ? (jsonDecode(request.body) as Map<String, dynamic>)['places']
                  : <dynamic>[],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        final response = switch (request.url.path) {
          '/rides/history.php' => '{"rides":[]}',
          '/rides/requests.php' => '{"requests":[]}',
          '/geo/search.php' =>
            '{"results":[{"label":"Home","latitude":14.6,"longitude":121.0}]}',
          '/commuters/nearby-riders.php' => '{"riders":[]}',
          '/riders/update-location.php' => '{"ok":true}',
          '/notifications.php' => '{"notifications":[]}',
          '/points/me.php' => '{"balance":"20.00","transactions":[]}',
          '/topup/mine.php' => '{"requests":[]}',
          _ => '{"error":"Unexpected test request."}',
        };
        final statusCode = switch (request.url.path) {
          '/rides/history.php' ||
          '/rides/requests.php' ||
          '/geo/search.php' ||
          '/commuters/nearby-riders.php' ||
          '/riders/update-location.php' ||
          '/notifications.php' ||
          '/points/me.php' ||
          '/topup/mine.php' => 200,
          _ => 404,
        };
        return http.Response(
          response,
          statusCode,
          headers: {'content-type': 'application/json'},
        );
      });
      final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
      api.restoreToken('test-token');
      addTearDown(api.close);
      _mockDeviceLocation(
        tester,
        latitude: home.latitude,
        longitude: home.longitude,
      );
      final storage = _MemoryAppStorage()
        ..persistentValues['ibs-commuter-saved-places-42'] = jsonEncode([
          {
            'name': 'Home',
            'label': 'Home',
            'latitude': home.latitude,
            'longitude': home.longitude,
          },
        ]);

      await tester.pumpWidget(
        MaterialApp(
          theme: appThemeFor(Brightness.light),
          home: CommuterDashboard(
            api: api,
            storage: storage,
            user: const {
              'id': 42,
              'first_name': 'Test',
              'last_name': 'Commuter',
              'role': 'CLB',
            },
            onSignedOut: () async {},
          ),
        ),
      );
      await settle(tester);
      await showMapStage(tester);
      await tester.tap(find.byTooltip('Find my location'));
      await settle(tester);
      await openBookingPanel(tester);
      await tester.enterText(
        find.byKey(const ValueKey('commuter-destination-search')),
        'Home',
      );
      await tester.pump(const Duration(milliseconds: 800));
      await settleRequest(tester);
      final homeSuggestion = find.descendant(
        of: find.byType(ListTile).first,
        matching: find.text('Home'),
      );
      await tester.tap(homeSuggestion);
      await settleRequest(tester);
      expect(
        find.byKey(const ValueKey('commuter-route-preview-map')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<CommuterRoutePreviewCard>(
              find.byType(CommuterRoutePreviewCard),
            )
            .destination,
        home,
      );

      final previewHomePin = find.byKey(
        const ValueKey('commuter-dropoff-marker'),
      );
      await tester.dragFrom(
        tester.getRect(previewHomePin).bottomCenter - const Offset(0, 8),
        const Offset(40, -5),
      );
      await settleRequest(tester);
      final movedHomePreview = tester.widget<CommuterRoutePreviewCard>(
        find.byType(CommuterRoutePreviewCard),
      );
      expect(movedHomePreview.destination, isNot(home));
      expect(movedHomePreview.homeLocation, movedHomePreview.destination);
      expect(
        find.descendant(
          of: previewHomePin,
          matching: find.byKey(
            const ValueKey('commuter-saved-home-marker-animation'),
          ),
        ),
        findsOneWidget,
      );
      final movedHome = movedHomePreview.destination;

      final findRiderSwipe = find.byKey(
        const ValueKey('commuter-find-rider-swipe'),
      );
      await tester.ensureVisible(findRiderSwipe);
      await tester.dragFrom(
        tester.getCenter(
          find.byKey(const ValueKey('commuter-find-rider-swipe-thumb')),
        ),
        Offset(tester.getSize(findRiderSwipe).width, 0),
      );
      await settle(tester);

      final mainMap = find.descendant(
        of: find.byKey(const ValueKey('commuter-main-map')),
        matching: find.byType(FlutterMap),
      );
      final mainDropoff = find.descendant(
        of: mainMap,
        matching: find.byKey(const ValueKey('commuter-main-dropoff-marker')),
      );
      expect(mainDropoff, findsOneWidget);
      expect(tester.widget(mainDropoff), isA<RawGestureDetector>());
      final dashboardState = jsonDecode(
        storage.values['ibs-dashboard-42']!,
      ) as Map<String, dynamic>;
      expect(dashboardState['destination'], [
        movedHome.latitude,
        movedHome.longitude,
      ]);
      final savedPlaces = jsonDecode(
        storage.persistentValues['ibs-commuter-saved-places-42']!,
      ) as List<dynamic>;
      expect(savedPlaces.single['latitude'], movedHome.latitude);
      expect(savedPlaces.single['longitude'], movedHome.longitude);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('map reloads after changing saved Home and returns Home', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const home = LatLng(14.6, 121.0);
    const alternate = LatLng(16.4, 120.6);
    var routeRequests = 0;
    var serverSavedPlaces = <Map<String, dynamic>>[
      {
        'name': 'Home',
        'label': 'Home',
        'latitude': home.latitude,
        'longitude': home.longitude,
      },
    ];
    final client = MockClient((request) async {
      if (request.url.host == 'router.project-osrm.org') {
        routeRequests++;
        if (routeRequests == 1) {
          return http.Response(
            '{"code":"NoRoute","routes":[]}',
            400,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          '{"routes":[{"geometry":{"coordinates":'
          '[[121.0,14.6],[120.8,15.5],[120.6,16.4]]}}]}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path == '/commuters/saved-places.php') {
        if (request.method == 'POST') {
          serverSavedPlaces = (jsonDecode(
            request.body,
          ) as Map<String, dynamic>)['places'].cast<Map<String, dynamic>>();
        }
        return http.Response(
          jsonEncode({'places': serverSavedPlaces}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => '{"requests":[]}',
        '/geo/search.php' =>
          request.url.queryParameters['q'] == 'Home'
              ? '{"results":[{"label":"Home","latitude":14.6,"longitude":121.0}]}'
              : '{"results":[{"label":"Alternate destination","latitude":16.4,"longitude":120.6}]}',
        '/commuters/nearby-riders.php' => '{"riders":[]}',
        '/riders/update-location.php' => '{"ok":true}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":"20.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/rides/requests.php' ||
        '/geo/search.php' ||
        '/commuters/nearby-riders.php' ||
        '/riders/update-location.php' ||
        '/notifications.php' ||
        '/points/me.php' ||
        '/topup/mine.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    _mockDeviceLocation(
      tester,
      latitude: home.latitude,
      longitude: home.longitude,
    );
    final storage = _MemoryAppStorage()
      ..persistentValues['ibs-commuter-saved-places-42'] = jsonEncode([
        {
          'name': 'Home',
          'label': 'Home',
          'latitude': home.latitude,
          'longitude': home.longitude,
        },
      ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settle(tester);
    await showMapStage(tester);
    await tester.tap(find.byTooltip('Find my location'));
    await settle(tester);
    await openBookingPanel(tester);
    final savedHomeChip = find.widgetWithText(InputChip, 'Home');
    expect(savedHomeChip, findsOneWidget);
    await tester.tap(savedHomeChip);
    await settleRequest(tester);

    final destinationField = find.byKey(
      const ValueKey('commuter-destination-search'),
    );
    expect(tester.widget<TextField>(destinationField).controller!.text, 'Home');
    final homePreview = tester.widget<CommuterRoutePreviewCard>(
      find.byType(CommuterRoutePreviewCard),
    );
    expect(homePreview.destination, home);
    final homePreviewMap = find.descendant(
      of: find.byKey(const ValueKey('commuter-route-preview-map')),
      matching: find.byType(FlutterMap),
    );
    expect(homePreviewMap, findsOneWidget);
    expect(tester.getSize(homePreviewMap), isNot(Size.zero));
    expect(
      find.descendant(
        of: homePreviewMap,
        matching: find.byKey(const ValueKey('commuter-dropoff-marker')),
      ),
      findsOneWidget,
    );
    final previewTiles = tester.widget<TileLayer>(find.byType(TileLayer));
    final tileSources = [
      cartoBasemapUrl(dark: false),
      ?mapboxBasemapUrl(dark: false),
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      'https://tile.openstreetmap.de/{z}/{x}/{y}.png',
      'https://a.tile.openstreetmap.fr/osmfr/{z}/{x}/{y}.png',
    ];
    final activeSourceIndex = tileSources.indexOf(previewTiles.urlTemplate!);
    expect(activeSourceIndex, isNonNegative);
    if (activeSourceIndex < tileSources.length - 1) {
      final failedTile = TileImage(
        vsync: _TestTickerProvider(),
        coordinates: const TileCoordinates(0, 0, 1),
        imageProvider: NetworkImage('https://tiles.example/0/0/1.png'),
        onLoadComplete: (_) {},
        onLoadError: (_, _, _) {},
        tileDisplay: const TileDisplay.instantaneous(),
        errorImage: null,
        cancelLoading: Completer<void>(),
      );
      addTearDown(failedTile.dispose);
      previewTiles.errorTileCallback!(
        failedTile,
        StateError('Simulated tile server failure.'),
        null,
      );
      await tester.pump();
      expect(
        tester.widget<TileLayer>(find.byType(TileLayer)).urlTemplate,
        tileSources[activeSourceIndex + 1],
      );
    }
    expect(homePreview.route, isEmpty);
    expect(
      find.text('Saved places could not sync with your account.'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);

    expect(destinationField, findsOneWidget);
    await tester.enterText(destinationField, 'Alternate');
    await tester.pump(const Duration(milliseconds: 800));
    await settleRequest(tester);
    await tester.tap(find.text('Alternate destination'));
    await settleRequest(tester);

    final previewMapKey = find.byKey(
      const ValueKey('commuter-route-preview-map'),
    );
    final previewMap = find.descendant(
      of: previewMapKey,
      matching: find.byType(FlutterMap),
    );
    expect(previewMapKey, findsOneWidget);
    expect(previewMap, findsOneWidget);
    expect(
      find.descendant(of: previewMap, matching: find.byType(TileLayer)),
      findsOneWidget,
    );
    final mapRect = tester.getRect(previewMap);
    expect(mapRect.size, isNot(Size.zero));
    expect(routeRequests, greaterThanOrEqualTo(2));
    expect(
      tester
          .widget<CommuterRoutePreviewCard>(
            find.byType(CommuterRoutePreviewCard),
          )
          .destination,
      alternate,
    );
    final visibleSwipe = find.byKey(
      const ValueKey('commuter-find-rider-swipe'),
    );
    expect(visibleSwipe.hitTestable(), findsOneWidget);
    expect(
      tester.getRect(visibleSwipe).bottom,
      lessThanOrEqualTo(tester.view.physicalSize.height),
    );
    final routeLine = tester.widget<PolylineLayer>(
      find.descendant(of: previewMap, matching: find.byType(PolylineLayer)),
    );
    expect(routeLine.polylines.single.points.last, alternate);
    final tileLayer = find.descendant(
      of: previewMap,
      matching: find.byType(TileLayer),
    );
    final camera = MapCamera.of(tester.element(tileLayer));
    final alternateOffset = camera.latLngToScreenOffset(alternate);
    final pickupOffset = camera.latLngToScreenOffset(home);
    expect(camera.zoom, lessThan(10));
    expect(alternateOffset.dx, inInclusiveRange(0, mapRect.width));
    expect(alternateOffset.dy, inInclusiveRange(0, mapRect.height));
    expect(pickupOffset.dx, inInclusiveRange(0, mapRect.width));
    expect(pickupOffset.dy, inInclusiveRange(0, mapRect.height));
    final pickupPin = find.descendant(
      of: previewMap,
      matching: find.byKey(const ValueKey('commuter-pickup-marker')),
    );
    final destinationPin = find.descendant(
      of: previewMap,
      matching: find.byKey(const ValueKey('commuter-dropoff-marker')),
    );
    final savedHomePin = find.descendant(
      of: previewMap,
      matching: find.byKey(
        const ValueKey('commuter-saved-home-preview-marker'),
      ),
    );
    expect(
      tester.getRect(pickupPin).center.dy,
      closeTo(mapRect.top + pickupOffset.dy, 2),
    );
    expect(
      tester.getRect(destinationPin).bottom,
      closeTo(mapRect.top + alternateOffset.dy, 2),
    );
    expect(
      tester.getRect(savedHomePin).bottom,
      closeTo(mapRect.top + pickupOffset.dy, 2),
    );
    expect(
      find.descendant(
        of: previewMap,
        matching: find.byKey(
          const ValueKey('commuter-saved-home-preview-marker'),
        ),
      ),
      findsOneWidget,
    );
    final savedHomeMarkerTap = find.descendant(
      of: previewMap,
      matching: find.byKey(
        const ValueKey('commuter-saved-home-preview-marker-tap'),
      ),
    );
    expect(savedHomeMarkerTap.hitTestable(), findsOneWidget);
    await tester.tap(savedHomeMarkerTap);
    await settle(tester);
    expect(
      tester
          .widget<CommuterRoutePreviewCard>(
            find.byType(CommuterRoutePreviewCard),
          )
          .destination,
      home,
    );
    expect(tester.takeException(), isNull);

    final backHome = find.byKey(const ValueKey('commuter-back-home'));
    expect(backHome, findsOneWidget);
    expect(tester.getRect(backHome).topLeft.dx, lessThan(60));
    expect(tester.getRect(backHome).top, lessThan(80));
    await tester.tap(backHome);
    await settle(tester);
    expect(
      find.byKey(const ValueKey('commuter-overview-destination-search-frame')),
      findsOneWidget,
    );
  });

  testWidgets('commuter searches a destination, picks a Rider, and requests', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Map<String, dynamic>? requestBody;
    final requestResponse = Completer<http.Response>();
    final reverseRequestUrls = <String>[];
    final client = MockClient((request) async {
      if (request.url.host == 'router.project-osrm.org') {
        return http.Response(
          '{"routes":[{"geometry":{"coordinates":[[121.0,14.6],[121.0244,14.5547]]}}]}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path == '/rides/request.php') {
        requestBody = jsonDecode(request.body) as Map<String, dynamic>;
        return requestResponse.future;
      }
      final response = request.url.path == '/geo/reverse.php'
          ? request.url.queryParameters['latitude'] == '14.6'
                ? '{"label":"Makati City, Metro Manila"}'
                : '{"label":"Salcedo Triangle, Makati, Metro Manila"}'
          : switch (request.url.path) {
              '/rides/history.php' => '{"rides":[]}',
              '/rides/requests.php' => '{"requests":[]}',
              '/geo/search.php' => '{"results":[{"label":"Ayala Triangle Gardens, Makati, Metro Manila","latitude":14.5547,"longitude":121.0244}]}',
              '/commuters/nearby-riders.php' => '{"riders":[{"id":13,"first_name":"Nearby Rider","latitude":14.6,"longitude":121.0,"distance_meters":250,"vehicle":{"make":"Honda","model":"Click","color":"Black","type":"Car/Taxi"}},{"id":14,"first_name":"Top Motorcycle","latitude":14.601,"longitude":121.001,"distance_meters":400,"vehicle":{"make":"Yamaha","model":"Mio","color":"Blue","type":"Motorcycle"}},{"id":15,"first_name":"Lower Motorcycle","latitude":14.602,"longitude":121.002,"distance_meters":700,"vehicle":{"make":"Honda","model":"Beat","color":"Red","type":"Motorcycle"}}]}',
              '/commuters/rider-details.php' =>
                switch (request.url.queryParameters['rider_id']) {
                  '14' => '{"rider":{"id":14,"name":"Top Motorcycle","rating_average":4.9,"rating_count":8}}',
                  '15' => '{"rider":{"id":15,"name":"Lower Motorcycle","rating_average":null,"rating_count":0}}',
                  _ => '{"rider":{"id":13,"name":"Nearby Rider","photo_path":"profiles/rider.png","vehicle":{"make":"Honda","model":"Click","color":"Black","type":"Car/Taxi","photo_path":"vehicles/click.png"},"total_rides":42,"rating_average":4.7,"rating_count":15}}',
                },
              // The commuter's own position is reported as soon as a fix lands.
              '/riders/update-location.php' => '{"ok":true}',
              _ => '{"error":"Unexpected test request."}',
            };
      if (request.url.path == '/geo/reverse.php') {
        reverseRequestUrls.add(request.url.toString());
      }
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/rides/requests.php' ||
        '/geo/search.php' ||
        '/geo/reverse.php' ||
        '/riders/update-location.php' ||
        '/commuters/nearby-riders.php' ||
        '/commuters/rider-details.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-42'] = jsonEncode({
        'currentLocation': [14.6, 121.0],
        'pickup': [14.6, 121.0],
        'destination': null,
        'mapCenter': [14.6, 121.0],
        'mapZoom': 14,
        'selectedRiderId': 13,
      });
    // A booking needs a reading the dashboard trusts, and only the device
    // supplies one: the restored snapshot carries the map, not the fix.
    _mockDeviceLocation(tester, latitude: 14.6, longitude: 121.0);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The collapsed booking handle remains visible while the form is tucked
    // away.
    await showMapStage(tester);
    // The pickup is the device's own reading, so the test asks for it the way
    // a person would — the locate key on the map chrome.
    await tester.tap(find.byTooltip('Find my location'));
    await settle(tester);
    expect(find.text('Locating…'), findsNothing);
    expect(find.text('Book a ride').hitTestable(), findsOneWidget);
    await openBookingPanel(tester);

    expect(find.text('Book a ride'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('commuter-booking-location-panel')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('commuter-booking-summary')),
      findsNothing,
    );
    expect(find.text('Set a destination'), findsOneWidget);
    expect(find.text('PICKUP'), findsOneWidget);
    expect(find.textContaining('Riders nearby'), findsNothing);
    expect(find.text('Request ride'), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('commuter-destination-search')),
      'Ayala',
    );
    await tester.pump(const Duration(milliseconds: 800));
    await settleRequest(tester);
    expect(
      find.text('Ayala Triangle Gardens, Makati, Metro Manila'),
      findsOneWidget,
    );
    await tester.tap(find.text('Ayala Triangle Gardens, Makati, Metro Manila'));
    await settleRequest(tester);

    expect(find.text('Find a Rider'), findsOneWidget);
    expect(find.byType(PolylineLayer), findsWidgets);

    final previewMap = find.descendant(
      of: find.byKey(const ValueKey('commuter-route-preview-map')),
      matching: find.byType(FlutterMap),
    );
    expect(
      find.byKey(const ValueKey('commuter-route-preview-map')),
      findsOneWidget,
    );
    expect(previewMap, findsOneWidget);
    expect(find.byType(FlutterMap), findsOneWidget);
    final dropoffPin = find.descendant(
      of: previewMap,
      matching: find.byKey(const ValueKey('commuter-dropoff-marker')),
    );
    expect(dropoffPin, findsOneWidget);
    final mapRect = tester.getRect(previewMap);
    final sheetRect = tester.getRect(
      find.byKey(const ValueKey('commuter-booking-sheet-surface')),
    );
    final visibleMapRect = mapRect.intersect(
      Rect.fromLTRB(mapRect.left, mapRect.top, mapRect.right, sheetRect.top),
    );
    MapCamera currentMapCamera() => MapCamera.of(
      tester.element(
        find.descendant(of: previewMap, matching: find.byType(TileLayer)),
      ),
    );
    final mapBeforeNormalDrag = currentMapCamera();

    final normalDrag = await tester.startGesture(tester.getCenter(dropoffPin));
    await normalDrag.moveBy(const Offset(28, -18));
    await normalDrag.moveBy(const Offset(18, -8));
    await tester.pump(const Duration(milliseconds: 50));
    final mapAfterNormalDrag = currentMapCamera();
    await normalDrag.up();
    await settleRequest(tester);
    final normalDestination =
        (jsonDecode(storage.values['ibs-dashboard-42']!)
                as Map<String, dynamic>)['destination']
            as List<dynamic>;
    expect(normalDestination[1] as num, isNot(closeTo(121.0244, 0.00001)));
    expect(mapAfterNormalDrag.center, mapBeforeNormalDrag.center);

    final edgePin = find.descendant(
      of: previewMap,
      matching: find.byKey(const ValueKey('commuter-dropoff-marker')),
    );
    final drag = await tester.startGesture(tester.getCenter(edgePin));
    await drag.moveTo(
      Offset(visibleMapRect.right - 8, visibleMapRect.center.dy),
    );
    await tester.pump(const Duration(milliseconds: 50));
    final mapAfterPointerMove = currentMapCamera();
    await tester.pump(const Duration(milliseconds: 400));
    final mapAfterHoldingAtEdge = currentMapCamera();
    expect(
      mapAfterHoldingAtEdge.center.longitude,
      isNot(closeTo(mapAfterPointerMove.center.longitude, 0.000001)),
    );
    await drag.up();
    await tester.pump(const Duration(milliseconds: 400));
    final mapAfterRelease = currentMapCamera();
    expect(
      mapAfterRelease.center.longitude,
      closeTo(mapAfterHoldingAtEdge.center.longitude, 0.000001),
    );
    await settleRequest(tester);
    final draggedDestination =
        (jsonDecode(storage.values['ibs-dashboard-42']!)
                as Map<String, dynamic>)['destination']
            as List<dynamic>;
    expect(draggedDestination[1] as num, isNot(closeTo(121.0244, 0.00001)));
    // Moving the flag re-labels both the destination field and the map pill.
    expect(find.text('Salcedo Triangle, Makati, Metro Manila'), findsWidgets);
    expect(
      find.text('Ayala Triangle Gardens, Makati, Metro Manila'),
      findsNothing,
    );
    expect(
      reverseRequestUrls,
      contains(contains('latitude=${draggedDestination[0]}')),
    );
    expect(
      reverseRequestUrls,
      contains(contains('longitude=${draggedDestination[1]}')),
    );

    expect(find.byTooltip('Navigate with Waze'), findsNothing);
    expect(tester.takeException(), isNull);

    final findRiderSwipe = find.byType(CommuterFindRiderSwipe);
    await tester.ensureVisible(findRiderSwipe);
    await tester.dragFrom(
      tester.getCenter(
        find.byKey(const ValueKey('commuter-find-rider-swipe-thumb')),
      ),
      Offset(tester.getSize(findRiderSwipe).width, 0),
    );
    await settle(tester);

    expect(
      find.byKey(const ValueKey('commuter-rider-selection-sheet')),
      findsOneWidget,
    );
    expect(find.text('Riders Nearby'), findsOneWidget);
    expect(find.byKey(const ValueKey('commuter-booking-sheet')), findsNothing);
    final ridersSheetRect = tester.getRect(
      find.byKey(const ValueKey('commuter-rider-selection-sheet')),
    );
    expect(ridersSheetRect.left, 0);
    expect(
      ridersSheetRect.right,
      closeTo(tester.view.physicalSize.width / tester.view.devicePixelRatio, 1),
    );
    expect(ridersSheetRect.top, 0);
    expect(ridersSheetRect.height, greaterThan(500));
    expect(
      ridersSheetRect.bottom,
      closeTo(
        tester.view.physicalSize.height / tester.view.devicePixelRatio,
        1,
      ),
    );
    expect(
      find.byKey(const ValueKey('commuter-bottom-navigation')),
      findsNothing,
    );
    expect(
      tester
          .getTopLeft(
            find.byKey(const ValueKey('commuter-rider-selection-surface')),
          )
          .dy,
      closeTo(0, 1),
    );
    final topRated = find.byKey(const ValueKey('commuter-rider-choice-14'));
    final middleRated = find.byKey(const ValueKey('commuter-rider-choice-13'));
    final lowerRated = find.byKey(const ValueKey('commuter-rider-choice-15'));
    expect(topRated, findsOneWidget);
    expect(middleRated, findsOneWidget);
    expect(lowerRated, findsOneWidget);
    expect(
      tester.getTopLeft(topRated).dy,
      lessThan(tester.getTopLeft(middleRated).dy),
    );
    expect(
      tester.getTopLeft(middleRated).dy,
      lessThan(tester.getTopLeft(lowerRated).dy),
    );
    expect(
      find.descendant(
        of: lowerRated,
        matching: find.text('Rating not available'),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('commuter-rider-filter-motorcycle')),
    );
    await tester.pumpAndSettle();
    expect(topRated, findsOneWidget);
    expect(lowerRated, findsOneWidget);
    expect(middleRated, findsNothing);
    final carFilter = find.byKey(
      const ValueKey('commuter-rider-filter-car-taxi'),
    );
    await tester.ensureVisible(carFilter);
    await tester.tap(carFilter);
    await tester.pumpAndSettle();
    expect(middleRated, findsOneWidget);
    expect(topRated, findsNothing);
    expect(lowerRated, findsNothing);

    await tester.tap(find.byKey(const ValueKey('commuter-view-riders-in-map')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('commuter-rider-selection-sheet')),
      findsNothing,
    );
    expect(find.text('Back to Book a ride'), findsOneWidget);
    expect(find.byKey(const ValueKey('commuter-back-home')), findsNothing);
    expect(
      find.byKey(const ValueKey('commuter-return-to-riders-sheet')),
      findsNothing,
    );

    await tester.tap(find.text('250 m'));
    await settle(tester);
    expect(find.byKey(const ValueKey('rider-profile-choose')), findsOneWidget);

    // Tapping a rated Rider opens the established details and choose flow.
    final profile = find.byType(RiderProfilePage);
    expect(profile, findsOneWidget);
    expect(
      find.descendant(of: profile, matching: find.text('Choose Nearby Rider')),
      findsOneWidget,
    );
    expect(find.text('Choose Nearby Rider'), findsOneWidget);
    await tester.ensureVisible(find.text('Choose Nearby Rider'));
    await tester.tap(find.text('Choose Nearby Rider'));
    await tester.pump();

    expect(requestBody, isNotNull);
    expect(find.byKey(const ValueKey('app-loading-overlay')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('loading-overlay-animation')),
      findsOneWidget,
    );
    final loadingBarrier = tester.widget<ModalBarrier>(
      find.byKey(const ValueKey('loading-overlay-barrier')),
    );
    expect(loadingBarrier.color, const Color(0x66000000));
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Sending your request to Nearby Rider',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('loading-animation-highlight')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('loading-animation-bright-filter')),
      findsNothing,
    );
    requestResponse.complete(
      http.Response(
        '{"request":{"id":99,"status":"Requested"}}',
        201,
        headers: {'content-type': 'application/json'},
      ),
    );
    await settleRequest(tester);

    expect(requestBody?['selected_rider_user_id'], 13);
    expect(requestBody?['pickup_label'], 'Makati City, Metro Manila');
    expect(
      requestBody?['destination_latitude'],
      closeTo(draggedDestination[0] as num, 0.000001),
    );
    expect(
      requestBody?['destination_longitude'],
      closeTo(draggedDestination[1] as num, 0.000001),
    );
    expect(
      reverseRequestUrls,
      contains(contains('latitude=14.6&longitude=121.0')),
    );
    expect(
      requestBody?['destination_label'],
      'Salcedo Triangle, Makati, Metro Manila',
    );
    expect(find.text('Request sent to Nearby Rider.'), findsOneWidget);
    expect(find.byType(RiderProfilePage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a request the Commuter sends reaches the Rider modal', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // One fake server for both roles: the Commuter writes the request row and
    // the Rider's poll reads it back, exactly as the two browser tabs do.
    Map<String, dynamic>? requestBody;
    final requestKeys = <String>[];
    var requestAttempts = 0;
    String? requestExpiresAt;
    Map<String, dynamic>? acceptedBody;
    Map<String, dynamic>? pendingRequest;
    http.Response served(String body, int status) => http.Response(
      body,
      status,
      headers: {'content-type': 'application/json'},
    );
    final client = MockClient((request) async {
      if (request.url.path == '/rides/request.php') {
        requestBody = jsonDecode(request.body) as Map<String, dynamic>;
        requestKeys.add(requestBody!['idempotency_key'] as String);
        requestAttempts++;
        if (requestAttempts < 3) {
          return served(
            '{"error":"Idempotency key was already used for a different ride request."}',
            409,
          );
        }
        requestExpiresAt = DateTime.now()
            .toUtc()
            .add(const Duration(seconds: 30))
            .toIso8601String();
        pendingRequest = {
          'id': 91,
          'expires_at': requestExpiresAt,
          'commuter_first_name': 'Khamyr',
          'commuter_photo_path': null,
          'pickup_label': requestBody!['pickup_label'],
          'destination_label': requestBody!['destination_label'],
          'pickup_latitude': requestBody!['pickup_latitude'],
          'pickup_longitude': requestBody!['pickup_longitude'],
          'destination_latitude': requestBody!['destination_latitude'],
          'destination_longitude': requestBody!['destination_longitude'],
          'distance_meters': 140,
        };
        return served('{"request":{"id":91,"status":"Requested"}}', 201);
      }
      if (request.url.path == '/rides/accept.php') {
        acceptedBody = jsonDecode(request.body) as Map<String, dynamic>;
        pendingRequest = null;
        return served('{"ride":{"id":5,"status":"Accepted"}}', 201);
      }
      final body = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => jsonEncode({
          'requests': [
            if (pendingRequest != null)
              {
                'id': 91,
                'status': 'Requested',
                'destination_label': pendingRequest!['destination_label'],
                'expires_at': requestExpiresAt,
              },
          ],
        }),
        '/geo/reverse.php' => '{"label":"Cebu City, Central Visayas"}',
        '/riders/availability.php' => '{"online":true,"available":true,"approved":true,"vehicle_type":"Motorcycle"}',
        '/riders/nearby-commuters.php' => '{"commuters":[]}',
        '/riders/nearby-requests.php' => jsonEncode({
          'requests': [?pendingRequest],
        }),
        '/riders/update-location.php' => '{"updated":true}',
        '/geo/search.php' => '{"results":[{"label":"IT Park, Cebu City","latitude":10.3240,"longitude":123.8936}]}',
        '/commuters/nearby-riders.php' => '{"riders":[{"id":7,"first_name":"dsfs","photo_path":null,"latitude":10.311062,"longitude":123.892039,"vehicle":{"make":"Honda","model":"Click","color":"Black","type":"Motorcycle"},"distance_meters":140}]}',
        '/commuters/rider-details.php' => '{"rider":{"id":7,"name":"dsfs","photo_path":null,"vehicle":null,"total_rides":3,"rating_average":5,"rating_count":2}}',
        _ => '{"error":"Unexpected test request."}',
      };
      return served(
        body,
        request.url.path == '/commuters/rider-details.php' ||
                request.url.path == '/geo/search.php' ||
                request.url.path == '/commuters/nearby-riders.php' ||
                request.url.path == '/riders/update-location.php' ||
                request.url.path == '/rides/history.php' ||
                request.url.path == '/rides/requests.php' ||
                request.url.path == '/geo/reverse.php' ||
                request.url.path == '/riders/availability.php' ||
                request.url.path == '/riders/nearby-commuters.php' ||
                request.url.path == '/riders/nearby-requests.php'
            ? 200
            : 404,
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('commuter-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-5'] = jsonEncode({
        'currentLocation': [10.311062, 123.892039],
        'pickup': [10.311062, 123.892039],
        'mapCenter': [10.311062, 123.892039],
        'mapZoom': 14,
      })
      ..values['ibs-dashboard-7'] = jsonEncode({
        'currentLocation': [10.311062, 123.892039],
        'mapCenter': [10.311062, 123.892039],
        'mapZoom': 14,
      });

    // The pickup is the phone's own reading, so the test hands the app one.
    _mockDeviceLocation(tester, latitude: 10.311062, longitude: 123.892039);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 5,
            'first_name': 'Khamyr',
            'last_name': 'Arao',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The commuter books the way the app is used: drop-off, Rider, request.
    await showMapStage(tester);
    await tester.tap(find.byTooltip('Find my location'));
    await settle(tester);
    expect(find.text('Locating…'), findsNothing);
    await openBookingPanel(tester);
    await tester.enterText(
      find.byKey(const ValueKey('commuter-destination-search')),
      'IT Park',
    );
    await tester.pump(const Duration(milliseconds: 800));
    await settleRequest(tester);
    await tester.tap(find.text('IT Park, Cebu City'));
    // From here the drop-off pin animates on the map, so the tree never
    // settles: pump in bounded steps instead.
    await settle(tester);
    final findRiderSwipe = find.byType(CommuterFindRiderSwipe);
    await tester.ensureVisible(findRiderSwipe);
    await settle(tester);
    await tester.dragFrom(
      tester.getCenter(
        find.byKey(const ValueKey('commuter-find-rider-swipe-thumb')),
      ),
      Offset(tester.getSize(findRiderSwipe).width, 0),
    );
    await settle(tester);
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('commuter-main-map')),
        matching: find.text('140 m'),
      ),
    );
    await settle(tester);
    expect(find.byType(RiderProfilePage), findsOneWidget);
    await tester.ensureVisible(find.text('Choose dsfs'));
    await tester.tap(find.text('Choose dsfs'));
    await settleRequest(tester);

    expect(requestBody?['selected_rider_user_id'], 7);
    expect(requestAttempts, 3);
    expect(requestKeys.toSet(), hasLength(requestKeys.length));
    expect(requestKeys.last.length, lessThanOrEqualTo(100));
    expect(requestBody?['pickup_latitude'], 10.311062);
    expect(requestBody?['pickup_longitude'], 123.892039);
    expect(pendingRequest, isNotNull);
    expect(
      find.byKey(const ValueKey('ride-request-countdown-91')),
      findsOneWidget,
    );
    final commuterCountdown = find.byKey(
      const ValueKey('ride-request-countdown-91'),
    );
    final commuterRequestTitle = find.text('Request #91');
    expect(
      tester.getRect(commuterCountdown).bottom,
      lessThan(tester.getRect(commuterRequestTitle).top),
    );
    await tester.tap(find.byKey(const ValueKey('commuter-view-full-map')));
    await settle(tester);
    expect(
      find.byKey(const ValueKey('ride-request-countdown-91')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('ride-request-countdown-value-91')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('ride-request-countdown-label-91')),
      findsNothing,
    );

    // The Rider tab opens on the row the commuter just wrote.
    api.restoreToken('rider-token');
    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 7,
            'first_name': 'dsfs',
            'last_name': 'fsdfsd',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settle(tester);

    expect(find.text('Swipe to accept'), findsOneWidget);
    expect(find.text('Khamyr needs a ride'), findsOneWidget);
    expect(find.text('Request #91 · 140 m away'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('ride-request-countdown-91')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('ride-request-countdown-label-91')),
      findsOneWidget,
    );
    final requestMapFinder = find.byKey(
      const ValueKey('rider-request-route-map'),
    );
    expect(requestMapFinder, findsOneWidget);
    final requestTileFinder = find.descendant(
      of: requestMapFinder,
      matching: find.byType(TileLayer),
    );
    final requestTile = tester.widget<TileLayer>(requestTileFinder);
    expect(requestTile.keepBuffer, 4);
    expect(requestTile.panBuffer, 2);
    final stableRequestMap = tester.widget<FlutterMap>(requestMapFinder);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<FlutterMap>(requestMapFinder), same(stableRequestMap));
    // Drag the thumb all the way to the padded end of its track.
    final acceptTrack = find.byKey(
      const ValueKey('rider-request-accept-track'),
    );
    final acceptThumb = find.byKey(
      const ValueKey('rider-request-accept-thumb'),
    );
    expect(acceptTrack, findsOneWidget);
    final acceptTravel =
        tester.getSize(acceptTrack).width -
        tester.getSize(acceptThumb).width -
        10;
    await tester.dragFrom(
      tester.getCenter(acceptThumb),
      Offset(acceptTravel, 0),
    );
    await settle(tester);

    expect(acceptedBody?['request_id'], 91);
    await tester.pump(const Duration(milliseconds: 800));
    expect(
      jsonDecode(storage.values['ibs-dashboard-7'] ?? '{}')['tpp'],
      isNot(true),
    );
    expect(find.text('Swipe to accept'), findsNothing);

    // The pickup the commuter wrote is the point the Rider now has to reach,
    // so it is pinned on the map the accepting Rider is sent to.
    await showMapStage(tester);
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(
      tester
          .widgetList<MarkerLayer>(find.byType(MarkerLayer))
          .expand((layer) => layer.markers)
          .map((marker) => marker.point)
          .where(
            (point) =>
                point.latitude == 10.311062 && point.longitude == 123.892039,
          ),
      isNotEmpty,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('commuter nearby panel hides its own Rider profile', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => '{"requests":[]}',
        // The endpoint may return a Rider profile belonging to this commuter;
        // the app must suppress that self row while keeping other Riders
        // sharing the same point visible.
        '/commuters/nearby-riders.php' => '{"riders":[{"id":42,"first_name":"My Rider Profile","photo_path":null,"latitude":10.311062,"longitude":123.892039,"vehicle":{"make":"Honda","model":"Click","color":"Black","type":"Motorcycle"},"distance_meters":0},{"id":7,"first_name":"dsfs","photo_path":null,"latitude":10.311062,"longitude":123.892039,"vehicle":null,"distance_meters":0},{"id":7,"first_name":"dsfs","photo_path":null,"latitude":10.311062,"longitude":123.892039,"vehicle":{"make":"Honda","model":"Click","color":"Black","type":"Motorcycle"},"distance_meters":0},{"id":8,"first_name":"Far Rider","photo_path":null,"latitude":10.331062,"longitude":123.892039,"vehicle":{"make":"Honda","model":"Click","color":"Black","type":"Motorcycle"},"distance_meters":2221},{"id":9,"first_name":"Electric Rider","photo_path":null,"latitude":10.332062,"longitude":123.892039,"vehicle":{"make":"E-Motion","model":"E-Bike","color":"Green","type":"E-Bike"},"distance_meters":2300}]}',
        '/riders/vehicle-types.php' =>
          '{"vehicle_types":["Motorcycle","Car/Taxi","E-Bike"]}',
        '/geo/search.php' => '{"results":[{"label":"Test destination","latitude":10.313062,"longitude":123.894039}]}',
        '/geo/reverse.php' => '{"label":"Test destination"}',
        '/commuters/rider-details.php' => '{"rider":{"id":7,"name":"dsfs","photo_path":null,"vehicle":null,"total_rides":0,"rating_average":null,"rating_count":0}}',
        '/riders/update-location.php' => '{"ok":true}',
        _ => '{"error":"Unexpected test request."}',
      };
      return http.Response(
        response,
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-42'] = jsonEncode({
        'currentLocation': [10.311062, 123.892039],
        'pickup': [10.311062, 123.892039],
        'destination': [10.313062, 123.894039],
        'mapCenter': [10.311062, 123.892039],
        'mapZoom': 14,
      });

    // The Riders are where the commuter's own device says they are, so the
    // test feeds the same reading the app asks the phone for.
    _mockDeviceLocation(tester, latitude: 10.311062, longitude: 123.892039);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await showMapStage(tester);
    await tester.tap(find.byTooltip('Find my location'));
    await settle(tester);
    await openBookingPanel(tester);
    await tester.enterText(
      find.byKey(const ValueKey('commuter-destination-search')),
      'Test',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await settleRequest(tester);
    await tester.tap(find.text('Test destination').last);
    await settleRequest(tester);
    final findRiderSwipe = find.byType(CommuterFindRiderSwipe);
    await tester.ensureVisible(findRiderSwipe);
    await tester.dragFrom(
      tester.getCenter(
        find.byKey(const ValueKey('commuter-find-rider-swipe-thumb')),
      ),
      Offset(tester.getSize(findRiderSwipe).width, 0),
    );
    await settle(tester);
    expect(
      find.byKey(const ValueKey('commuter-rider-selection-sheet')),
      findsOneWidget,
    );
    expect(find.text('My Rider Profile'), findsNothing);
    expect(find.text('dsfs'), findsOneWidget);
    expect(find.text('Far Rider'), findsOneWidget);
    final eBikeFilter = find.byKey(
      const ValueKey('commuter-rider-filter-e-bike'),
    );
    expect(eBikeFilter, findsOneWidget);
    expect(find.text('E-Bike'), findsOneWidget);
    await tester.ensureVisible(eBikeFilter);
    await tester.tap(eBikeFilter);
    await settle(tester);
    expect(find.text('Electric Rider'), findsOneWidget);
    expect(find.text('dsfs'), findsNothing);
    expect(find.text('Far Rider'), findsNothing);
    final allRidersFilter = find.byKey(
      const ValueKey('commuter-rider-filter-all'),
    );
    await tester.ensureVisible(allRidersFilter);
    await tester.tap(allRidersFilter);
    await settle(tester);
    expect(find.text('dsfs'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('commuter-view-riders-in-map')));
    await settle(tester);
    final mapFilterToggle = find.byKey(
      const ValueKey('commuter-rider-map-filter-toggle'),
    );
    expect(mapFilterToggle, findsOneWidget);
    expect(eBikeFilter, findsNothing);

    tester.view.physicalSize = const Size(320, 844);
    await tester.pump();
    await tester.tap(mapFilterToggle);
    await settle(tester);
    expect(eBikeFilter, findsOneWidget);
    expect(find.text('Taxi / Car'), findsOneWidget);
    expect(tester.widget<ChoiceChip>(eBikeFilter).selected, isFalse);
    final carTaxiFilter = find.byKey(
      const ValueKey('commuter-rider-filter-car-taxi'),
    );
    expect(
      tester.getCenter(eBikeFilter).dy,
      greaterThan(tester.getCenter(carTaxiFilter).dy),
    );
    expect(
      tester.getCenter(carTaxiFilter).dy,
      greaterThan(
        tester
            .getCenter(find.byKey(const ValueKey('commuter-rider-filter-all')))
            .dy,
      ),
    );

    await tester.ensureVisible(eBikeFilter);
    await tester.tap(eBikeFilter);
    await settle(tester);
    expect(tester.widget<ChoiceChip>(eBikeFilter).selected, isTrue);
    await tester.tap(mapFilterToggle);
    await settle(tester);
    expect(eBikeFilter, findsNothing);
    await tester.tap(mapFilterToggle);
    await settle(tester);
    expect(tester.widget<ChoiceChip>(eBikeFilter).selected, isTrue);
    expect(tester.takeException(), isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every Rider pin carries its distance above the point it marks', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => '{"requests":[]}',
        '/commuters/nearby-riders.php' => '{"riders":[{"id":7,"first_name":"dsfs","photo_path":"uploads/profiles/a.jpg","latitude":10.311062,"longitude":123.892039,"vehicle":null,"distance_meters":0},{"id":8,"first_name":"Far Rider","photo_path":null,"latitude":10.331062,"longitude":123.892039,"vehicle":{"make":"Honda","model":"Click","color":"Black","type":"Motorcycle"},"distance_meters":7412}]}',
        '/riders/update-location.php' => '{"ok":true}',
        _ => '{"error":"Unexpected test request."}',
      };
      return http.Response(
        response,
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-42'] = jsonEncode({
        'currentLocation': [10.311062, 123.892039],
        'pickup': [10.311062, 123.892039],
        'destination': [10.313062, 123.894039],
        'mapCenter': [10.311062, 123.892039],
        'mapZoom': 14,
      });

    _mockDeviceLocation(tester, latitude: 10.311062, longitude: 123.892039);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await chooseRiderStep(tester);

    // A Rider sharing the commuter's exact point still reads "0 m" instead of
    // losing its label, and one 7.4 km away is listed inside the 10 km scope.
    expect(find.text('0 m'), findsOneWidget);
    expect(find.text('7.4 km'), findsOneWidget);

    final layer = tester.widget<MarkerLayer>(find.byType(MarkerLayer));
    // Measuring a spread marker's child ignores its transform, so step inside
    // it for the box that is actually painted.
    Rect paintedRect(int index) {
      final child = layer.markers[index].child;
      final finder = find.byWidget(child);
      if (child is! Transform) return tester.getRect(finder);
      final element = finder.evaluate().first;
      late RenderBox inner;
      element.visitChildElements(
        (candidate) => inner = candidate.renderObject! as RenderBox,
      );
      return inner.localToGlobal(Offset.zero) & inner.size;
    }

    // Past the commuter's own pin and the drop-off come the two Riders.
    for (final (index, text) in [(2, '0 m'), (3, '7.4 km')]) {
      final label = find.descendant(
        of: find.byWidget(layer.markers[index].child),
        matching: find.text(text),
      );
      expect(label, findsOneWidget);
      // The pill is painted in the upper part of the pin, so it stays clear of
      // the coordinates the pin marks.
      expect(
        tester.getRect(label).bottom,
        lessThan(paintedRect(index).center.dy),
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Commuter and request pins show their distance to the Rider', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/riders/availability.php' => '{"online":true,"available":true,"approved":true,"vehicle_type":"Motorcycle"}',
        '/riders/nearby-requests.php' => '{"requests":[{"id":79,"commuter_first_name":"Ben","photo_path":null,"pickup_label":"Pickup point","destination_label":"Drop-off point","pickup_latitude":14.5964,"pickup_longitude":121.0,"destination_latitude":14.55,"destination_longitude":121.02,"distance_meters":400},{"id":80,"commuter_first_name":"Invalid location","pickup_latitude":"not-a-coordinate","pickup_longitude":121.0,"distance_meters":500}]}',
        '/riders/nearby-commuters.php' => '{"commuters":[{"id":55,"first_name":"Com","photo_path":null,"latitude":14.6095,"longitude":121.0,"distance_meters":1100}]}',
        '/riders/update-location.php' => '{"updated":true}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/riders/availability.php' ||
        '/riders/nearby-requests.php' ||
        '/riders/nearby-commuters.php' ||
        '/riders/update-location.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-7'] = jsonEncode({
        'currentLocation': [14.6, 121.0],
        'mapCenter': [14.6, 121.0],
        'mapZoom': 12,
      });

    _mockDeviceLocation(tester, latitude: 14.6, longitude: 121.0);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settle(tester);
    // The arriving request prompts a sliding sheet, and its barrier covers the
    // navigation bar, so it is answered by ignoring it before the map opens.
    expect(find.text('Swipe to accept'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await settle(tester);
    await showMapStage(tester);
    expect(find.byTooltip('Top up points'), findsNothing);

    // markers: the Rider's own pin, then the pending request's pickup, then the
    // waiting commuter — each peer pin carries the distance in its upper half.
    final layer = tester.widget<MarkerLayer>(find.byType(MarkerLayer));
    expect(layer.markers, hasLength(3));
    expect(layer.markers[1].point.latitude, 14.5964);
    expect(layer.markers[1].point.longitude, 121.0);
    for (final (index, text) in [(1, '400 m'), (2, '1.1 km')]) {
      final pin = find.byWidget(layer.markers[index].child);
      final label = find.descendant(of: pin, matching: find.text(text));
      expect(label, findsOneWidget);
      expect(
        tester.getRect(label).bottom,
        lessThan(tester.getRect(pin).center.dy),
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Rider can find nearby Commuters during an assigned trip', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var nearbyCommuterReads = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/riders/nearby-commuters.php') {
        nearbyCommuterReads++;
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[{"id":82,"status":"Accepted","commuter_user_id":5,"rider_user_id":7}]}',
        '/rides/details.php' => '{"ride":{"id":82,"status":"Accepted"}}',
        '/riders/availability.php' => '{"online":true,"available":false,"approved":true,"vehicle_type":"Motorcycle"}',
        '/riders/nearby-requests.php' => '{"requests":[]}',
        '/riders/nearby-commuters.php' => '{"commuters":[{"id":7,"first_name":"Boyet","latitude":10.321121,"longitude":123.902104,"distance_meters":0},{"id":5,"first_name":"Khamyr","latitude":10.311121,"longitude":123.892104,"distance_meters":0}]}',
        '/riders/update-location.php' => '{"updated":true}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/rides/details.php' ||
        '/riders/availability.php' ||
        '/riders/nearby-requests.php' ||
        '/riders/nearby-commuters.php' ||
        '/riders/update-location.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('rider-token');
    addTearDown(api.close);
    _mockDeviceLocation(tester, latitude: 10.311121, longitude: 123.892104);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: _MemoryAppStorage()
            ..values['ibs-dashboard-7'] = jsonEncode({
              'currentLocation': [10.311121, 123.892104],
              'mapCenter': [10.311121, 123.892104],
              'mapZoom': 14,
            }),
          user: const {
            'id': 7,
            'first_name': 'Boyet',
            'last_name': 'Abunda',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Track on map'));
    await settle(tester);

    expect(nearbyCommuterReads, greaterThan(0));
    final markers = tester
        .widgetList<MarkerLayer>(find.byType(MarkerLayer))
        .expand((layer) => layer.markers);
    expect(
      markers.any(
        (marker) =>
            marker.point.latitude == 10.311121 &&
            marker.point.longitude == 123.892104,
      ),
      isTrue,
    );
    expect(
      markers.any(
        (marker) =>
            marker.point.latitude == 10.321121 &&
            marker.point.longitude == 123.902104,
      ),
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a busy Rider can negotiate but cannot be chosen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderProfilePage(
          details: const {
            'id': 7,
            'name': 'Boyet',
            'available': false,
            'on_trip': true,
            'total_rides': 3,
            'rating_count': 0,
          },
          photoUrl: (_) => null,
          distanceLabel: '0 m',
          canChoose: false,
          chooseDisabledLabel: 'Rider is on a trip',
          onCancel: () {},
          onChoose: () {},
          onMessage: () {},
        ),
      ),
    );

    expect(find.byKey(const ValueKey('rider-profile-message')), findsOneWidget);
    expect(find.byKey(const ValueKey('rider-profile-choose')), findsNothing);
    expect(find.text('Rider is on a trip'), findsOneWidget);
    expect(find.textContaining('on an assigned trip'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('completed and cancelled rides show their outcome popup', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final closedAt = DateTime.now().toUtc().toIso8601String();
    for (final (status, headline, label) in [
      ('Completed', 'Ride Completed!', 'SUCCESSFUL'),
      ('Cancelled', 'Ride Cancelled', 'CANCELLED'),
    ]) {
      final historyGate = status == 'Completed' ? Completer<void>() : null;
      var ratingSubmitted = false;
      Map<String, dynamic>? ratingBody;
      final storage = _MemoryAppStorage()
        ..values['ibs-completion-shown-42'] = '88'
        ..values['ibs-cancellation-shown-42'] = '88';
      final ride = <String, dynamic>{
        'id': 88,
        'status': status,
        'completed_at': status == 'Completed' ? closedAt : null,
        'cancelled_at': status == 'Cancelled' ? closedAt : null,
        'cancelled_by': 42,
        'rider_first_name': 'Jane',
        'rider_last_name': 'Rider',
        'commuter_first_name': 'Test',
        'commuter_last_name': 'Commuter',
        'pickup_label': 'Home',
        'destination_label': 'Mall',
        'rated': status != 'Completed',
      };
      final client = MockClient((request) async {
        if (request.url.path == '/rides/history.php' && historyGate != null) {
          await historyGate.future;
        }
        if (request.url.path == '/rides/rate.php') {
          ride['rated'] = true;
          ratingSubmitted = true;
          ratingBody = jsonDecode(request.body) as Map<String, dynamic>;
        }
        final response = switch (request.url.path) {
          '/rides/history.php' => jsonEncode({
            'rides': [ride],
          }),
          '/rides/requests.php' => '{"requests":[]}',
          '/rides/rate.php' => '{"rating":{"id":1}}',
          '/commuters/nearby-riders.php' => '{"riders":[]}',
          '/notifications.php' => '{"notifications":[]}',
          '/points/me.php' => '{"balance":null,"transactions":[]}',
          _ => '{"error":"Unexpected test request."}',
        };
        final statusCode = switch (request.url.path) {
          '/rides/history.php' ||
          '/rides/requests.php' ||
          '/rides/rate.php' ||
          '/commuters/nearby-riders.php' ||
          '/notifications.php' ||
          '/points/me.php' => 200,
          _ => 404,
        };
        return http.Response(
          response,
          statusCode,
          headers: {'content-type': 'application/json'},
        );
      });
      final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
      api.restoreToken('test-token');

      await tester.pumpWidget(
        MaterialApp(
          theme: appThemeFor(Brightness.light),
          home: CommuterDashboard(
            api: api,
            storage: storage,
            user: const {
              'id': 42,
              'first_name': 'Test',
              'last_name': 'Commuter',
              'email': 'commuter@example.com',
              'role': 'CLB',
            },
            onSignedOut: () async {},
          ),
        ),
      );
      if (historyGate != null) {
        await showMapStage(tester);
        historyGate.complete();
      }
      await tester.pumpAndSettle();

      expect(find.text(headline), findsOneWidget);
      expect(find.text(label), findsOneWidget);
      expect(find.text('Pickup'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(Dialog), matching: find.text('Home')),
        findsOneWidget,
      );
      expect(find.text('Ride ID'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      if (status == 'Completed') {
        expect(find.text('How was your ride with Jane Rider?'), findsOneWidget);
        final fareField = find.byKey(
          const ValueKey('commuter-ride-review-fare'),
        );
        await tester.ensureVisible(fareField);
        await tester.enterText(fareField, '125.50');
        final commentField = find.byKey(
          const ValueKey('commuter-ride-review-comment'),
        );
        await tester.ensureVisible(commentField);
        await tester.enterText(commentField, 'Great trip.');
        tester.testTextInput.hide();
        await tester.pumpAndSettle();
        expect(find.text('Tap a star'), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const ValueKey('commuter-ride-review-star-5')),
        );
        await tester.tap(
          find.byKey(const ValueKey('commuter-ride-review-star-5')),
        );
        await tester.pump();
        expect(find.text('Excellent'), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const ValueKey('commuter-ride-review-tag-smooth-driving')),
        );
        await tester.tap(
          find.byKey(const ValueKey('commuter-ride-review-tag-smooth-driving')),
        );
        await tester.pump();
        expect(
          find.byKey(const ValueKey('commuter-ride-review-tag-smooth-driving')),
          findsOneWidget,
        );
        final submitReview = find.ancestor(
          of: find.text('Send review'),
          matching: find.byType(FilledButton),
        );
        expect(tester.widget<FilledButton>(submitReview).onPressed, isNotNull);
        await tester.tap(find.text('Send review'));
        await tester.pumpAndSettle();
        expect(ratingSubmitted, isTrue);
        expect(ratingBody?['fare_amount'], 125.5);
        expect(ratingBody?['rating'], 5);
        expect(ratingBody?['comment'], 'Great trip.\nTags: Smooth driving');
        expect(find.text('Thank you for your ride'), findsNothing);

        // The ride was discovered while Map was selected. After closing the
        // success and review prompts, Home offers the next booking action.
        expect(find.text('Book another ride'), findsOneWidget);
        expect(find.text('Ride complete'), findsOneWidget);
        await tester.tap(find.text('Book another ride'));
        await tester.pumpAndSettle();
        expect(find.text('Ride complete'), findsNothing);
        expect(find.byTooltip('Find my location'), findsOneWidget);
        expect(find.byKey(const ValueKey('sheet-grabber')), findsNothing);
        expect(find.text('Book a ride'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('commuter-booking-location-panel')),
          findsNothing,
        );
        expect(find.text('Set a destination'), findsOneWidget);
        expect(find.byTooltip('Message'), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });

  testWidgets('completed ride opens review sheet and submits fare feedback', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    final completedAt = DateTime.now().toUtc().toIso8601String();
    Map<String, dynamic>? ratingBody;
    final pendingReview = Completer<http.Response>();
    var reviewAttempts = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/rides/rate.php') {
        ratingBody = jsonDecode(request.body) as Map<String, dynamic>;
        reviewAttempts++;
        if (reviewAttempts == 1) return pendingReview.future;
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => jsonEncode({
          'rides': [
            {
              'id': 88,
              'status': 'Completed',
              'completed_at': completedAt,
              'rider_id': 77,
              'rider_first_name': 'Jane',
              'rider_last_name': 'Rider',
              'pickup_label': 'Home',
              'destination_label': 'Mall',
              'distance_meters': 4200,
              'duration_minutes': 10,
              'fare_amount': '125.50',
              'rated': false,
            },
          ],
        }),
        '/rides/requests.php' => '{"requests":[]}',
        '/rides/rate.php' => '{"rating":{"id":1}}',
        '/commuters/nearby-riders.php' => '{"riders":[]}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":null,"transactions":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/rides/requests.php' ||
        '/rides/rate.php' ||
        '/commuters/nearby-riders.php' ||
        '/notifications.php' ||
        '/points/me.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-completion-shown-v2-42'] = '88';

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.dark),
        home: CommuterDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    for (
      var attempt = 0;
      attempt < 40 &&
          find
              .byKey(const ValueKey('commuter-ride-review-receipt'))
              .evaluate()
              .isEmpty;
      attempt++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(
      find.byKey(const ValueKey('commuter-ride-review-receipt')),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 500));
    final semantics = tester.ensureSemantics();
    expect(
      Theme.of(
        tester.element(
          find.byKey(const ValueKey('commuter-ride-review-receipt')),
        ),
      ).brightness,
      Brightness.dark,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('commuter-ride-review-receipt')),
        matching: find.text('Home → Mall'),
      ),
      findsOneWidget,
    );
    expect(find.text('10 min · 4.2 km'), findsOneWidget);
    expect(find.text('₱125.50'), findsOneWidget);

    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pump(const Duration(milliseconds: 350));
    final submitButton = find.byKey(
      const ValueKey('commuter-ride-review-submit'),
    );
    final keyboardSubmitRect = tester.getRect(submitButton);
    expect(keyboardSubmitRect.bottom, lessThanOrEqualTo(408));
    tester.view.resetViewInsets();
    await tester.pump(const Duration(milliseconds: 350));

    final fareField = find.byKey(const ValueKey('commuter-ride-review-fare'));
    await tester.ensureVisible(fareField);
    await tester.enterText(fareField, '0');
    await tester.pump();
    expect(find.text('Enter a valid fare'), findsOneWidget);
    tester.testTextInput.hide();
    await tester.pump();

    final starFour = find.byKey(const ValueKey('commuter-ride-review-star-4'));
    await tester.ensureVisible(starFour);
    expect(starFour.hitTestable(), findsOneWidget);
    expect(
      tester.getSemantics(starFour).hasFlag(SemanticsFlag.isButton),
      isTrue,
    );
    await tester.tap(starFour.hitTestable());
    await tester.pump();
    expect(
      tester.getSemantics(starFour).hasFlag(SemanticsFlag.isSelected),
      isTrue,
    );
    expect(tester.widget<FilledButton>(submitButton).onPressed, isNull);
    await tester.drag(
      find.byKey(const ValueKey('commuter-ride-review-scroll')),
      const Offset(0, 500),
    );
    await tester.pump();
    await tester.ensureVisible(fareField);
    await tester.enterText(fareField, '130.25');
    tester.testTextInput.hide();
    await tester.pump();

    await tester.ensureVisible(
      find.byKey(const ValueKey('commuter-ride-review-tag-friendly')),
    );
    await tester.tap(
      find.byKey(const ValueKey('commuter-ride-review-tag-friendly')),
    );
    await tester.pump();
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('commuter-ride-review-tag-friendly')),
          )
          .hasFlag(SemanticsFlag.isSelected),
      isTrue,
    );
    expect(tester.widget<FilledButton>(submitButton).onPressed, isNotNull);
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      find.descendant(
        of: submitButton,
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(tester.widget<FilledButton>(submitButton).onPressed, isNull);
    pendingReview.complete(
      http.Response('{"error":"Review unavailable"}', 503),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Review unavailable'), findsOneWidget);
    expect(tester.widget<FilledButton>(submitButton).onPressed, isNotNull);
    await tester.tap(submitButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(reviewAttempts, 2);
    expect(ratingBody?['ride_id'], 88);
    expect(ratingBody?['rating'], 4);
    expect(ratingBody?['fare_amount'], 130.25);
    expect(ratingBody?['comment'], 'Tags: Friendly');
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('commuter rates a completed ride from the history page', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime.now();
    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final todayTimestamp =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} 07:58:09';
    Map<String, dynamic>? rateBody;
    Map<String, dynamic>? reviewBody;
    final client = MockClient((request) async {
      if (request.url.host == 'router.project-osrm.org') {
        return http.Response(
          '{"code":"Ok","routes":[{"distance":4200,"duration":600,'
          '"geometry":{"type":"LineString","coordinates":'
          '[[123.89,10.31],[123.9,10.32]]},"legs":[]}]}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => jsonEncode({
          'rides': [
            {
              'id': 5,
              'status': 'Completed',
              'rider_id': 77,
              'pickup_label': 'Home',
              'destination_label': 'Mall',
              'rider_first_name': 'Jane',
              'rider_last_name': 'Rider',
              'rider_photo_path': 'profiles/jane.png',
              'vehicle_type': 'Motorcycle',
              'completed_at': todayTimestamp,
              'fare_amount': '125.50',
              'rated': false,
            },
            {
              'id': 6,
              'status': 'Completed',
              'rider_id': 78,
              'pickup_label': 'Home',
              'destination_label': 'Office',
              'rider_first_name': 'Ben',
              'rider_last_name': 'Rider',
              'rider_photo_path': 'profiles/ben.png',
              'vehicle_type': 'Motorcycle',
              'completed_at':
                  '${now.subtract(const Duration(days: 1)).year}-${(now.subtract(const Duration(days: 1)).month).toString().padLeft(2, '0')}-${now.subtract(const Duration(days: 1)).day.toString().padLeft(2, '0')} 07:58:09',
              'fare_amount': '24.50',
              'rated': true,
            },
          ],
        }),
        '/rides/requests.php' => '{"requests":[]}',
        '/rides/rate.php' => '{"rating":{"id":1}}',
        '/rides/review.php' => '{"ride_id":5,"fare_amount":130.25}',
        '/rides/details.php' =>
          request.url.queryParameters['ride_id'] == '6'
              ? '{"error":"Details unavailable"}'
              : '{"ride":{"id":5,"rider_id":77,"status":"Completed","fare_amount":"125.50","rider_rating":null,"rating_comment":null,"pickup_latitude":10.31,"pickup_longitude":123.89,"destination_latitude":10.32,"destination_longitude":123.9,"pickup_label":"Home","destination_label":"Mall","rider_first_name":"Jane","rider_last_name":"Rider","rider_photo_path":"profiles/jane.png","vehicle_type":"Motorcycle","completed_at":"2026-11-22 07:58:09"}}',
        '/commuters/rider-details.php' => '{"rider":{"id":77,"name":"Jane Rider","photo_path":"/profiles/jane.png","city":"Quezon City","address":"123 Rider Street","service_area":"Metro Manila","vehicle":{"type":"Motorcycle","make":"Honda","model":"Click"},"rating_average":4.82,"rating_count":12,"total_rides":88}}',
        _ => '{"error":"Unexpected test request."}',
      };
      if (request.url.path == '/rides/rate.php') {
        rateBody = jsonDecode(request.body) as Map<String, dynamic>;
      }
      if (request.url.path == '/rides/review.php') {
        reviewBody = jsonDecode(request.body) as Map<String, dynamic>;
      }
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/rides/requests.php' ||
        '/commuters/rider-details.php' => 200,
        '/rides/details.php' =>
          request.url.queryParameters['ride_id'] == '6' ? 503 : 200,
        '/rides/rate.php' => 201,
        '/rides/review.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-completion-shown-v2-42'] = '5';

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (find.byTooltip('Close').evaluate().isNotEmpty) {
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
    }

    // Ride history lives in the menu, not on the bottom bar: the bar carries
    // the map, the overview and the profile.
    await openInboxDestination(tester, 'Ride History');
    expect(find.text('Ride History'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('commuter-all-rides-summary')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('commuter-ride-history-filter-bar')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('commuter-filter-date')), findsOneWidget);
    expect(find.text('${now.day} ${monthNames[now.month - 1]}'), findsWidgets);
    expect(find.text('Month'), findsOneWidget);
    expect(find.text('Year'), findsOneWidget);
    for (final column in const ['riders', 'rides', 'trips', 'fare']) {
      final header = tester.getRect(
        find.byKey(ValueKey('commuter-period-header-$column')),
      );
      final value = tester.getRect(
        find.byKey(
          ValueKey(
            'commuter-period-value-$column-${now.year}-${now.month}-${now.day}',
          ),
        ),
      );
      expect((header.center.dx - value.center.dx).abs(), lessThan(2));
    }

    await tester.tap(find.byKey(const ValueKey('commuter-filter-month')));
    await tester.pumpAndSettle();
    expect(find.text('Nov 2026'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('commuter-all-rides-summary')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('commuter-fare-summary')),
        matching: find.text('₱150.00'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('commuter-filter-clear')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('commuter-filter-clear')));
    await tester.pumpAndSettle();
    expect(find.text('${now.day} ${monthNames[now.month - 1]}'), findsWidgets);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('commuter-all-rides-summary')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    // Cancelling a picker must preserve the existing ride list instead of
    // activating an empty, unselected month/year constraint.
    await tester.tap(find.byKey(const ValueKey('commuter-filter-month')));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Nov ${now.year}'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('commuter-all-rides-summary')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('commuter-filter-year')));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('${now.year}'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('commuter-all-rides-summary')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('commuter-filter-year')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('commuter-filter-year-2026')));
    await tester.pumpAndSettle();
    expect(find.text('2026'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('commuter-all-rides-summary')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('commuter-period-metrics-month-2026-11')),
        matching: find.text('2'),
      ),
      findsNWidgets(2),
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('commuter-period-metrics-month-2026-11')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('commuter-filter-clear')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('commuter-filter-date')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('${now.day}'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('${now.day} ${monthNames[now.month - 1]}'), findsWidgets);
    await tester.tap(
      find.byKey(
        ValueKey('commuter-period-date-${now.year}-${now.month}-${now.day}'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ride Records'), findsOneWidget);
    expect(find.text('Home → Mall'), findsOneWidget);
    expect(find.text('Home → Office'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('commuter-filter-clear')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(
        ValueKey('commuter-period-date-${now.year}-${now.month}-${now.day}'),
      ),
    );
    await tester.pumpAndSettle();

    for (final key in const [
      'commuter-filter-date',
      'commuter-filter-month',
      'commuter-filter-year',
    ]) {
      final rect = tester.getRect(find.byKey(ValueKey(key)));
      expect(rect.height, greaterThanOrEqualTo(44));
    }

    expect(find.text('Jane Rider'), findsOneWidget);
    expect(find.text('Motorcycle'), findsOneWidget);
    expect(find.text('Home → Mall'), findsOneWidget);
    expect(find.byKey(const ValueKey('commuter-ride-fare-5')), findsOneWidget);
    expect(find.text('₱125.50'), findsOneWidget);
    expect(find.text('Ride details and rating'), findsOneWidget);
    expect(find.text('View details →'), findsOneWidget);
    final titleRect = tester.getRect(find.text('Ride Records'));
    final countRect = tester.getRect(find.text('1'));
    expect(countRect.right, greaterThan(titleRect.right));

    await tester.tap(find.byKey(const ValueKey('commuter-ride-route-5')));
    await settle(tester);
    expect(find.text('Trip route'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('commuter-trip-route-map')),
      findsOneWidget,
    );
    expect(find.byType(PolylineLayer), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Mall'), findsWidgets);
    await tester.tap(find.byTooltip('Close trip route'));
    await settle(tester);

    await tester.tap(find.byKey(const ValueKey('commuter-rider-name-5')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('commuter-rider-profile-sheet')),
      findsOneWidget,
    );
    expect(find.text('Jane Rider'), findsWidgets);
    expect(find.text('Motorcycle'), findsWidgets);
    expect(find.text('4.82'), findsOneWidget);
    expect(find.text('(12 ratings)'), findsOneWidget);
    expect(find.text('88'), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);
    expect(find.text('Quezon City'), findsOneWidget);
    expect(find.text('123 Rider Street'), findsNothing);
    expect(find.text('Metro Manila'), findsNothing);
    expect(find.text('Phone'), findsNothing);
    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar).first);
    expect(
      (avatar.foregroundImage as NetworkImage).url,
      'https://test.example/profiles/jane.png',
    );
    Navigator.of(tester.element(find.text('Jane Rider').last)).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('View details →').first);
    await tester.pumpAndSettle();
    expect(find.text('Ride #5'), findsOneWidget);
    expect(find.text('Completed'), findsWidgets);
    expect(find.text('₱125.50'), findsWidgets);
    expect(find.text('No comment yet'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('commuter-ride-review-edit')));
    await tester.pumpAndSettle();
    expect(find.text('Edit ride fare and comment'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('commuter-ride-edit-fare')),
      '130.25',
    );
    await tester.enterText(
      find.byKey(const ValueKey('commuter-ride-edit-comment')),
      'Helpful rider.',
    );
    await tester.tap(find.byKey(const ValueKey('commuter-ride-edit-star-5')));
    await tester.tap(find.byKey(const ValueKey('commuter-ride-review-save')));
    await tester.pumpAndSettle();
    expect(reviewBody?['ride_id'], 5);
    expect(reviewBody?['fare_amount'], 130.25);
    expect(reviewBody?['comment'], 'Helpful rider.');
    expect(reviewBody?['rating'], 5);
    expect(find.text('₱130.25'), findsOneWidget);
    expect(find.text('Helpful rider.'), findsOneWidget);
    Navigator.of(tester.element(find.text('Ride #5'))).pop();
    await tester.pumpAndSettle();

    // The unrated completed ride remains available for submitting its rating.
    expect(find.text('Rate'), findsOneWidget);

    await tester.tap(find.text('Rate'));
    await tester.pumpAndSettle();
    expect(find.text('Rate your ride with Jane'), findsOneWidget);
    expect(find.text('Submit rating'), findsOneWidget);
    await tester.tap(find.byTooltip('4 stars'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit rating'));
    await tester.pumpAndSettle();

    expect(rateBody?['ride_id'], 5);
    expect(rateBody?['rating'], 4);
    expect(find.text('Thanks for rating Jane.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('choosing a rider keeps discovering Riders who come online', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var riderAvailable = false;
    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => '{"requests":[]}',
        '/geo/search.php' => '{"results":[{"label":"Ayala Triangle Gardens, Makati, Metro Manila","latitude":14.5547,"longitude":121.0244}]}',
        '/commuters/nearby-riders.php' =>
          riderAvailable
              ? '{"riders":[{"id":13,"first_name":"New Rider","latitude":14.601,"longitude":121.001,"distance_meters":250}]}'
              : '{"riders":[]}',
        '/riders/update-location.php' => '{"updated":true}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode =
          request.url.path == '/rides/history.php' ||
              request.url.path == '/rides/requests.php' ||
              request.url.path == '/geo/search.php' ||
              request.url.path == '/commuters/nearby-riders.php' ||
              request.url.path == '/riders/update-location.php'
          ? 200
          : 404;
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-42'] = jsonEncode({
        'currentLocation': [14.6, 121.0],
        'destination': null,
        'mapCenter': [14.6, 121.0],
        'mapZoom': 14,
      });
    // A booking needs a reading the dashboard trusts, and only the device
    // supplies one: the restored snapshot carries the map, not the fix.
    _mockDeviceLocation(tester, latitude: 14.6, longitude: 121.0);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await openBookingPanel(tester);
    await tester.enterText(
      find.byKey(const ValueKey('commuter-destination-search')).first,
      'Ayala',
    );
    await tester.pump(const Duration(milliseconds: 800));
    await settleRequest(tester);
    await tester.tap(find.text('Ayala Triangle Gardens, Makati, Metro Manila'));
    await settleRequest(tester);

    final findRiderSwipe = find.byKey(
      const ValueKey('commuter-find-rider-swipe'),
    );
    await tester.ensureVisible(findRiderSwipe);
    final swipeTrackWidth = tester.getSize(findRiderSwipe).width;
    await tester.dragFrom(
      tester.getCenter(
        find.byKey(const ValueKey('commuter-find-rider-swipe-thumb')),
      ),
      Offset(swipeTrackWidth, 0),
    );
    await settle(tester);

    expect(find.text('Back to Book a ride'), findsOneWidget);
    expect(find.byKey(const ValueKey('commuter-back-home')), findsNothing);
    expect(
      find.byKey(const ValueKey('commuter-return-to-riders-sheet')),
      findsNothing,
    );
    expect(find.byTooltip('Alerts'), findsNothing);
    expect(find.byTooltip('Top up points'), findsNothing);
    expect(find.byTooltip('Find my location'), findsNothing);
    expect(find.byTooltip('Rider list'), findsNothing);
    expect(find.byKey(const ValueKey('commuter-ride-progress')), findsNothing);
    final mainMap = find.descendant(
      of: find.byKey(const ValueKey('commuter-main-map')),
      matching: find.byType(FlutterMap),
    );
    final commuterMarker = find.descendant(
      of: mainMap,
      matching: find.byKey(const ValueKey('commuter-you-marker')),
    );
    expect(commuterMarker, findsOneWidget);
    expect(tester.getSize(commuterMarker), const Size(44, 44));
    expect(
      find.descendant(of: commuterMarker, matching: find.text('You')),
      findsNothing,
    );
    final commuterYouArtwork = find.descendant(
      of: commuterMarker,
      matching: find.byKey(const ValueKey('commuter-you-marker-artwork')),
    );
    expect(commuterYouArtwork, findsOneWidget);
    expect(tester.getSize(commuterYouArtwork), const Size(28, 28));
    final artworkContainer = tester.widget<Container>(commuterYouArtwork);
    expect(
      (artworkContainer.decoration! as BoxDecoration).shape,
      BoxShape.circle,
    );
    final youGlyph = find.descendant(
      of: commuterMarker,
      matching: find.byKey(const ValueKey('commuter-you-marker-glyph')),
    );
    expect(youGlyph, findsOneWidget);
    expect(tester.widget<Icon>(youGlyph).icon, Icons.location_on_rounded);
    expect(tester.widget<Icon>(youGlyph).color, Colors.white);
    expect(
      find.descendant(of: commuterMarker, matching: find.byType(Image)),
      findsNothing,
    );
    final selectionDropoff = find.descendant(
      of: mainMap,
      matching: find.byKey(
        const ValueKey('commuter-rider-selection-dropoff-art'),
      ),
    );
    expect(selectionDropoff, findsOneWidget);
    expect(tester.getSize(selectionDropoff), const Size(28, 28));
    expect(
      find.text('No active Riders nearby right now. Try again shortly.'),
      findsOneWidget,
    );
    riderAvailable = true;
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.text('250 m'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a repeated place search is answered without a second call', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var searchCalls = 0;
    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => '{"requests":[]}',
        '/geo/search.php' => '{"results":[{"label":"Ayala Triangle Gardens, Makati, Metro Manila","latitude":14.5547,"longitude":121.0244}]}',
        '/commuters/nearby-riders.php' => '{"riders":[]}',
        '/riders/update-location.php' => '{"updated":true}',
        _ => '{"error":"Unexpected test request."}',
      };
      if (request.url.path == '/geo/search.php') searchCalls++;
      final statusCode =
          request.url.path == '/rides/history.php' ||
              request.url.path == '/rides/requests.php' ||
              request.url.path == '/geo/search.php' ||
              request.url.path == '/commuters/nearby-riders.php' ||
              request.url.path == '/riders/update-location.php'
          ? 200
          : 404;
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-42'] = jsonEncode({
        'currentLocation': [14.6, 121.0],
        'destination': null,
        'mapCenter': [14.6, 121.0],
        'mapZoom': 14,
      });
    // A booking needs a reading the dashboard trusts, and only the device
    // supplies one: the restored snapshot carries the map, not the fix.
    _mockDeviceLocation(tester, latitude: 14.6, longitude: 121.0);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openBookingPanel(tester);

    await tester.enterText(find.byType(TextField), 'Ayala');
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(
      find.text('Ayala Triangle Gardens, Makati, Metro Manila'),
      findsOneWidget,
    );
    expect(searchCalls, 1);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(
      find.text('Ayala Triangle Gardens, Makati, Metro Manila'),
      findsNothing,
    );

    // Public geocoders allow one request per second, so a query that was
    // already answered is served from the client's own results.
    await tester.enterText(find.byType(TextField), 'Ayala');
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(
      find.text('Ayala Triangle Gardens, Makati, Metro Manila'),
      findsOneWidget,
    );
    expect(searchCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rider profile is available from the dashboard', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[],"summary":{"total_count":51,"completed_count":49,"cancelled_count":2}}',
        '/riders/availability.php' =>
          '{"online":false,"available":false,"approved":true}',
        '/points/me.php' => '{"balance":"30.00","transactions":[{"id":54,"entry_type":"Debit","kind":"Reversal","amount":"20.00","note":"Reverted entry #53","balance_after":"30.00","reverted":0,"created_at":"2026-11-09 18:08:00"}]}',
        '/topup/mine.php' => '{"requests":[{"id":701,"amount":"300.00","status":"Completed","created_at":"2026-11-10 01:52:00"},{"id":702,"amount":"25.00","status":"Rejected","created_at":"2026-11-10 01:42:00"}]}',
        _ => '{"error":"Unexpected test request."}',
      };
      return http.Response(
        response,
        request.url.path == '/rides/history.php' ||
                request.url.path == '/riders/availability.php' ||
                request.url.path == '/points/me.php' ||
                request.url.path == '/topup/mine.php'
            ? 200
            : 404,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'email': 'rider@example.com',
            'role': 'CLP',
            'creator': {
              'id': 3,
              'first_name': 'Admin',
              'last_name': 'Creator',
              'email': 'aex@example.com',
              'role': 'AEX',
            },
            'rider_approval': {
              'approved': true,
              'approved_at': '2026-10-30 10:00:00',
              'approver': {
                'id': 3,
                'first_name': 'Admin',
                'last_name': 'Creator',
                'role': 'AEX',
              },
            },
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The inbox destinations moved into the menu, so the bar only carries the
    // Map, Home and Profile keys.
    final scaffold = tester.state<ScaffoldState>(find.byType(Scaffold).first);
    scaffold.openDrawer();
    await tester.pumpAndSettle();
    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Ride History'), findsOneWidget);
    scaffold.closeDrawer();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Profile'));
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Rider profile'), findsOneWidget);
    expect(find.text('rider@example.com'), findsOneWidget);
    // The profile is a phone-height list, so the approval trail is below the
    // fold and only exists once it has been dragged into view. Drag from the
    // list itself: a text anchor drifts under the app bar as the list scrolls.
    Future<void> scrollProfileDown() async {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -320));
      await tester.pumpAndSettle();
    }

    await scrollProfileDown();
    expect(find.text('Account created by'), findsOneWidget);
    expect(find.text('Admin Creator · AEX\naex@example.com'), findsOneWidget);
    await scrollProfileDown();
    expect(find.text('Rider approval'), findsOneWidget);
    expect(find.text('Approved by Admin Creator (AEX).'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Transaction history'));
    await tester.pumpAndSettle();
    expect(find.text('Transaction history'), findsOneWidget);
    expect(find.text('₱300.00'), findsNothing);
    await tester.tap(find.text('Transaction history'));
    await tester.pumpAndSettle();
    expect(find.text('Transaction history'), findsOneWidget);
    expect(find.text('₱300.00'), findsOneWidget);
    expect(find.textContaining('Successful · 10 November'), findsOneWidget);
    expect(find.text('₱25.00'), findsOneWidget);
    expect(find.textContaining('Cancelled · 10 November'), findsOneWidget);
    expect(find.text('Reversal'), findsOneWidget);
    expect(find.textContaining('Reverted entry #53'), findsOneWidget);
    expect(find.byTooltip('New top up'), findsOneWidget);
    expect(find.text('Success sound'), findsNothing);
    expect(find.text('Error / cancellation sound'), findsNothing);
    expect(find.text('Points'), findsNothing);
    expect(find.text('Ride commission'), findsNothing);
    expect(find.text('Top-up history'), findsNothing);
    await tester.tap(find.byIcon(Icons.arrow_back).first);
    await tester.pumpAndSettle();
    expect(find.text('Rider profile'), findsOneWidget);
    expect(find.text('₱300.00'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Success sound'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Success sound'), findsOneWidget);
    expect(find.text('Error / cancellation sound'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Ride request ringtone'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ride request ringtone'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('partners can negotiate without an active trip', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final messages = <Map<String, dynamic>>[];
    String? sentBody;
    final client = MockClient((request) async {
      switch (request.url.path) {
        case '/rides/history.php':
          return http.Response(
            '{"rides":[]}',
            200,
            headers: {'content-type': 'application/json'},
          );
        case '/rides/requests.php':
          return http.Response(
            '{"requests":[]}',
            200,
            headers: {'content-type': 'application/json'},
          );
        case '/rides/details.php':
          return http.Response(
            '{"ride":{"id":55,"status":"In Progress"}}',
            200,
            headers: {'content-type': 'application/json'},
          );
        case '/rides/assigned-location.php':
          return http.Response(
            '{"location":{"latitude":14.62,"longitude":121.02}}',
            200,
            headers: {'content-type': 'application/json'},
          );
        case '/conversations.php':
          return http.Response(
            '{"conversations":[{"id":9,"partner_user_id":11,"partner_first_name":"Rider","partner_role":"CLP","unread":0}]}',
            200,
            headers: {'content-type': 'application/json'},
          );
        case '/conversations/messages.php':
          if (request.method == 'POST') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            sentBody = body['body'] as String?;
            messages.add({
              'id': 1,
              'sender_user_id': 42,
              'body': sentBody,
              'created_at': '2026-10-29 12:00:00',
            });
            return http.Response(
              '{}',
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(
            jsonEncode({'messages': messages}),
            200,
            headers: {'content-type': 'application/json'},
          );
        default:
          return http.Response(
            '{"error":"Unexpected test request."}',
            404,
            headers: {'content-type': 'application/json'},
          );
      }
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openInboxDestination(tester, 'Messages');

    expect(find.text('Conversations'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('conversation-9')));
    await tester.pumpAndSettle();
    expect(find.text('Chat with Rider'), findsOneWidget);
    expect(find.text('Start the negotiation.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'I am at the pickup point.');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();

    expect(sentBody, 'I am at the pickup point.');
    expect(find.text('I am at the pickup point.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('picked-up Commuter shares the Rider live map arrow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' =>
          '{"rides":[{"id":55,"status":"In Progress","commuter_id":42}]}',
        '/rides/details.php' => '{"ride":{"id":55,"status":"In Progress","pickup_latitude":14.61,"pickup_longitude":121.01,"destination_latitude":14.7,"destination_longitude":121.1,"commuter_photo_path":"profiles/commuter.png"}}',
        '/riders/availability.php' => '{"online":true,"available":false,"approved":true,"vehicle_type":"Motorcycle"}',
        '/riders/nearby-requests.php' => '{"requests":[]}',
        '/riders/nearby-commuters.php' => '{"commuters":[{"id":42,"first_name":"Test Commuter","photo_path":"profiles/commuter.png","latitude":14.61,"longitude":121.01,"distance_meters":100}]}',
        '/riders/update-location.php' => '{"ok":true}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/rides/details.php' ||
        '/riders/availability.php' ||
        '/riders/nearby-requests.php' ||
        '/riders/nearby-commuters.php' ||
        '/riders/update-location.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    _mockDeviceLocation(tester, latitude: 14.6, longitude: 121.02);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settle(tester);
    await showMapStage(tester);
    await settle(tester);

    expect(
      find.byKey(const ValueKey('rider-live-trip-marker')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('commuter-live-trip-marker')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Semantics>(
            find.byKey(const ValueKey('rider-live-trip-marker')),
          )
          .properties
          .label,
      'Rider location',
    );
    expect(
      find.descendant(
        of: find.byType(FlutterMap),
        matching: find.byIcon(Icons.navigation),
      ),
      findsNWidgets(2),
    );
    final mapMarkers = tester
        .widgetList<MarkerLayer>(find.byType(MarkerLayer))
        .expand((layer) => layer.markers);
    expect(
      mapMarkers.where(
        (marker) =>
            marker.point.latitude == 14.61 && marker.point.longitude == 121.01,
      ),
      hasLength(1),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('rider restores map view while server restores online status', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/riders/availability.php' => '{"online":true,"available":true,"approved":true,"vehicle_type":"Car/Taxi"}',
        '/riders/vehicle-types.php' =>
          '{"vehicle_types":["Motorcycle","Car/Taxi"]}',
        '/riders/nearby-requests.php' => '{"requests":[]}',
        '/riders/nearby-commuters.php' => '{"commuters":[{"id":55,"first_name":"Com","photo_path":null,"latitude":14.61,"longitude":121.01,"distance_meters":120}]}',
        '/riders/update-location.php' => '{"updated":true}',
        _ => '{"error":"Unexpected test request."}',
      };
      return http.Response(
        response,
        request.url.path == '/rides/history.php' ||
                request.url.path == '/riders/availability.php' ||
                request.url.path == '/riders/vehicle-types.php' ||
                request.url.path == '/riders/nearby-requests.php' ||
                request.url.path == '/riders/nearby-commuters.php' ||
                request.url.path == '/riders/update-location.php'
            ? 200
            : 404,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-7'] = jsonEncode({
        'currentLocation': [14.6, 121.0],
        'pickup': null,
        'destination': null,
        'mapCenter': [14.7, 121.1],
        'mapZoom': 11,
        'selectingPickup': false,
      });

    var themeSwitchTapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        // The dashboard follows the app's theme, so this is how a dark-mode
        // device actually mounts it — the flag alone would only rename the
        // switch on the profile page.
        darkTheme: appThemeFor(Brightness.dark),
        themeMode: ThemeMode.dark,
        home: RiderDashboard(
          api: api,
          storage: storage,
          darkMode: true,
          onToggleTheme: () => themeSwitchTapped = true,
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await showMapStage(tester);

    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    expect(map.options.initialCenter.latitude, closeTo(14.7, 0.00001));
    expect(map.options.initialCenter.longitude, closeTo(121.1, 0.00001));
    expect(map.options.initialZoom, 11);
    expect(find.text('Looking for requests'), findsNothing);
    // Rider controls stay compact on the map; the setup progress is centered
    // near the bottom and the status/top-up controls are absent.
    expect(find.text('Rider dashboard'), findsNothing);
    expect(find.text('Online · watching for requests'), findsNothing);
    expect(find.text('You’re online'), findsNothing);
    expect(find.byTooltip('Top up points'), findsNothing);
    expect(find.byKey(const ValueKey('rider-map-status')), findsNothing);
    final progress = find.byKey(const ValueKey('rider-ride-progress'));
    expect(progress, findsOneWidget);
    final mapRect = tester.getRect(find.byType(FlutterMap));
    final progressRect = tester.getRect(progress);
    expect(progressRect.center.dx, closeTo(mapRect.center.dx, 1));
    expect(progressRect.width, lessThan(mapRect.width * 0.75));
    expect(find.byKey(const ValueKey('rider-dashboard-sheet')), findsNothing);
    expect(find.byKey(const ValueKey('sheet-grabber')), findsNothing);
    expect(find.text('Go offline'), findsNothing);
    expect(find.byTooltip('Menu · long-press to go offline'), findsOneWidget);
    // A restored view is an old one, so the pointer only lands once the device
    // actually reports a fix — asked for here rather than left to a poll that
    // would drag the camera away from the zoom the test just checked.
    _mockDeviceLocation(tester, latitude: 14.6, longitude: 121.0);
    await settle(tester);
    // Nearby commuters appear on the map while online.
    final commuterPin = find.descendant(
      of: find.byType(FlutterMap),
      matching: find.byIcon(Icons.person_pin),
    );
    expect(commuterPin, findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(FlutterMap), findsOneWidget);
    // Styled providers replace the OSM raster rather than filtering it.
    final nightStyle = cartoBasemapUrl(dark: true);
    final nightBasemap = find.byKey(const ValueKey('map-basemap-true-0'));
    expect(nightBasemap, findsOneWidget);
    expect(tester.widget<TileLayer>(nightBasemap).urlTemplate, nightStyle);
    // The rasters end at zoom 19 (one lower when the retina simulation spends
    // a level), and an uncapped camera past them is stretched-pixel blur.
    expect(
      tester.widget<FlutterMap>(find.byType(FlutterMap)).options.maxZoom,
      lessThanOrEqualTo(19.0),
    );
    expect(find.text('Vehicle information'), findsNothing);
    // The inbox destinations live in the menu; the bar carries Map, Home and
    // Profile.
    final riderScaffold = tester.state<ScaffoldState>(
      find.byType(Scaffold).first,
    );
    riderScaffold.openDrawer();
    await tester.pumpAndSettle();
    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Ride History'), findsOneWidget);
    riderScaffold.closeDrawer();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Profile'), findsOneWidget);
    expect(find.byTooltip('Sign out'), findsNothing);
    expect(
      tester.getRect(find.byTooltip('Profile')).top,
      greaterThanOrEqualTo(tester.getRect(find.byType(FlutterMap)).bottom - 1),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Menu · long-press to go offline'));
    await tester.pumpAndSettle();
    expect(find.text('Vehicle information'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
    await tester.tap(find.text('Vehicle information'));
    await tester.pumpAndSettle();
    expect(find.text('Add vehicle'), findsOneWidget);
    expect(find.text('Vehicle type'), findsOneWidget);
    expect(find.text('Motorcycle'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Menu · long-press to go offline'));
    await tester.pumpAndSettle();
    // The menu is in dark mode, so the switch offers the way back out — and it
    // sits under the fold of the sheet it is listed in.
    expect(find.text('Switch to light mode'), findsOneWidget);
    final themeAnimation = tester.widget<LottieBuilder>(
      find.byKey(const ValueKey('theme-mode-animation')),
    );
    expect(themeAnimation.controller!.value, 0);
    await tester.pump(const Duration(seconds: 2));
    expect(themeAnimation.controller!.value, 0);
    await tester.ensureVisible(find.text('Switch to light mode'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch to light mode'));
    await tester.pumpAndSettle();
    expect(themeSwitchTapped, isTrue);
  });

  testWidgets('long-pressing the menu goes offline with a message', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Map<String, dynamic>? availabilityBody;
    final client = MockClient((request) async {
      if (request.url.path == '/riders/availability.php' &&
          request.method == 'POST') {
        availabilityBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          '{"online":false,"available":false}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/riders/availability.php' => '{"online":true,"available":true,"approved":true,"vehicle_type":"Motorcycle"}',
        _ => '{"error":"Unexpected test request."}',
      };
      return http.Response(
        response,
        request.url.path == '/rides/history.php' ||
                request.url.path == '/riders/availability.php'
            ? 200
            : 404,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-7'] = jsonEncode({
        'currentLocation': [14.6, 121.0],
        'pickup': null,
        'destination': null,
        'mapCenter': [14.7, 121.1],
        'mapZoom': 11,
        'selectingPickup': false,
      });

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await showMapStage(tester);

    expect(find.text('Go offline'), findsNothing);
    expect(find.byTooltip('Menu · long-press to go offline'), findsOneWidget);

    await tester.longPress(find.byTooltip('Menu · long-press to go offline'));
    await tester.pumpAndSettle();

    expect(availabilityBody?['online'], isFalse);
    expect(availabilityBody?['available'], isFalse);
    expect(find.text('You are now offline.'), findsOneWidget);
    expect(find.byTooltip('Menu'), findsOneWidget);
    // The confirmation sits over the bottom edge where the pill lives, so it
    // has to be gone before the panel can be pulled up.
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .clearSnackBars();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Rider availability recovers when the online reply times out', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var availabilityReads = 0;
    var committedOnline = false;
    var nearbyRequestCalls = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/riders/availability.php' &&
          request.method == 'POST') {
        committedOnline = true;
        throw TimeoutException('server committed the online update');
      }
      if (request.url.path == '/riders/availability.php') {
        availabilityReads++;
        final response = committedOnline
            ? '{"online":true,"available":true,"approved":true}'
            : '{"online":false,"available":false,"approved":true}';
        return http.Response(
          response,
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path == '/riders/nearby-requests.php') {
        nearbyRequestCalls++;
        return http.Response(
          '{"requests":[]}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/riders/update-location.php' => '{"updated":true}',
        '/riders/nearby-commuters.php' => '{"commuters":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/riders/update-location.php' ||
        '/riders/nearby-commuters.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('rider-token');
    addTearDown(api.close);
    _mockDeviceLocation(tester, latitude: 10.3, longitude: 123.88);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: _MemoryAppStorage()
            ..values['ibs-dashboard-7'] = jsonEncode({
              'currentLocation': [10.3, 123.88],
              'mapCenter': [10.3, 123.88],
              'mapZoom': 14,
            }),
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settle(tester);
    final readsBeforeUpdate = availabilityReads;
    await tester.tap(find.text('Go Online').first);
    await settle(tester);

    expect(availabilityReads, greaterThan(readsBeforeUpdate));
    expect(find.byTooltip('Menu · long-press to go offline'), findsOneWidget);
    expect(nearbyRequestCalls, greaterThan(0));
    expect(find.text('The request timed out. Try again.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a request addressed to an offline Rider is still fetched and shown',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var nearbyRequestCalls = 0;
      final client = MockClient((request) async {
        if (request.url.path == '/riders/nearby-requests.php') {
          nearbyRequestCalls++;
          return http.Response(
            '{"requests":[{"id":93,"commuter_first_name":"Mia","pickup_label":"Campus gate","destination_label":"Library","pickup_latitude":10.31,"pickup_longitude":123.89,"destination_latitude":10.32,"destination_longitude":123.90,"distance_meters":250}]}',
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        final response = switch (request.url.path) {
          '/rides/history.php' => '{"rides":[]}',
          '/riders/availability.php' => '{"online":false,"available":false,"approved":true,"vehicle_type":"Motorcycle"}',
          _ => '{"error":"Unexpected test request."}',
        };
        final statusCode =
            request.url.path == '/rides/history.php' ||
                request.url.path == '/riders/availability.php'
            ? 200
            : 404;
        return http.Response(
          response,
          statusCode,
          headers: {'content-type': 'application/json'},
        );
      });
      final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
      api.restoreToken('rider-token');
      addTearDown(api.close);

      await tester.pumpWidget(
        MaterialApp(
          theme: appThemeFor(Brightness.light),
          home: RiderDashboard(
            api: api,
            storage: _MemoryAppStorage()
              ..values['ibs-dashboard-7'] = jsonEncode({
                'currentLocation': [10.3, 123.88],
                'mapCenter': [10.3, 123.88],
                'mapZoom': 14,
              }),
            user: const {
              'id': 7,
              'first_name': 'Test',
              'last_name': 'Rider',
              'email': 'rider@example.com',
              'role': 'CLP',
            },
            onSignedOut: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The request list is part of the panel, which starts put away.
      await showMapStage(tester);
      await openBookingPanel(tester);
      expect(nearbyRequestCalls, greaterThan(0));
      expect(find.text('Mia'), findsOneWidget);
      expect(find.text('Request #93'), findsOneWidget);
      expect(find.textContaining('Campus gate'), findsOneWidget);
      expect(find.text('Swipe to accept'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Rider sees CEO approval while the dashboard is open', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var availabilityReads = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/riders/availability.php') {
        availabilityReads++;
        final approved = availabilityReads > 1;
        return http.Response(
          '{"online":false,"available":false,"approved":$approved}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":"0.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        '/conversations.php' => '{"conversations":[]}',
        '/riders/update-location.php' => '{"updated":true}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/notifications.php' ||
        '/points/me.php' ||
        '/topup/mine.php' ||
        '/conversations.php' ||
        '/riders/update-location.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('rider-token');
    addTearDown(api.close);
    _mockDeviceLocation(tester, latitude: 10.3, longitude: 123.88);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: _MemoryAppStorage()
            ..values['ibs-dashboard-7'] = jsonEncode({
              'currentLocation': [10.3, 123.88],
              'mapCenter': [10.3, 123.88],
              'mapZoom': 14,
            }),
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settle(tester);
    await showMapStage(tester);
    await openBookingPanel(tester, openRiderRequests: false);

    expect(find.text('Awaiting approval'), findsWidgets);
    final readsBeforePolling = availabilityReads;
    expect(readsBeforePolling, greaterThan(0));

    await tester.pump(const Duration(seconds: 20));
    await settle(tester);

    expect(availabilityReads, greaterThan(readsBeforePolling));
    expect(find.text('Awaiting approval'), findsNothing);
    expect(find.text('Go online'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a scheduled Commuter request reaches the Rider and can be accepted', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Map<String, dynamic>? acceptBody;
    var accepted = false;
    const scheduledPickupAt = '2099-05-21T12:30:00.000Z';
    final client = MockClient((request) async {
      if (request.url.path == '/rides/accept.php') {
        acceptBody = jsonDecode(request.body) as Map<String, dynamic>;
        accepted = true;
        return http.Response(
          '{"ride":{"id":8,"status":"Accepted"}}',
          201,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' =>
          accepted
              ? '{"rides":[{"id":8,"status":"Scheduled","scheduled_pickup_at":"$scheduledPickupAt","commuter_id":5,"rider_id":7}]}'
              : '{"rides":[]}',
        '/rides/details.php' =>
          '{"ride":{"id":8,"status":"Scheduled","scheduled_pickup_at":"$scheduledPickupAt","commuter_id":5,"commuter_first_name":"Ana","pickup_label":"Pickup point","pickup_latitude":14.61,"pickup_longitude":121.01,"destination_label":"Drop-off point","destination_latitude":14.55,"destination_longitude":121.02}}',
        '/riders/availability.php' =>
          '{"online":true,"available":${!accepted},"approved":true,"vehicle_type":"Motorcycle"}',
        '/riders/nearby-requests.php' => '{"requests":[{"id":77,"status":"Scheduled","scheduled_pickup_at":"2099-05-21T12:30:00.000Z","commuter_first_name":"Ana","pickup_label":"Pickup point","destination_label":"Drop-off point","pickup_latitude":14.61,"pickup_longitude":121.01,"destination_latitude":14.55,"destination_longitude":121.02,"distance_meters":300}]}',
        '/riders/nearby-commuters.php' => '{"commuters":[]}',
        '/riders/update-location.php' => '{"updated":true}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/rides/details.php' ||
        '/riders/availability.php' ||
        '/riders/nearby-requests.php' ||
        '/riders/nearby-commuters.php' ||
        '/riders/update-location.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-7'] = jsonEncode({
        'currentLocation': [14.6, 121.0],
        'mapCenter': [14.6, 121.0],
        'mapZoom': 14,
      });

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settle(tester);

    // The arriving request opens a sliding sheet the Rider answers directly.
    expect(find.text('Swipe to accept'), findsOneWidget);
    expect(find.text('Ana needs a ride'), findsOneWidget);
    expect(find.text('Request #77 · 300 m away'), findsOneWidget);
    expect(find.textContaining('Scheduled pickup'), findsOneWidget);

    await tester.drag(find.text('Swipe to accept'), const Offset(360, 0));
    await settle(tester);

    expect(acceptBody?['request_id'], 77);
    expect(find.text('Swipe to accept'), findsNothing);
    expect(find.byKey(const ValueKey('rider-active-trip-sheet')), findsNothing);
    expect(find.text('You are online'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('overview-scheduled-ride-8')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('overview-scheduled-ride-pickup-time')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('overview-cancel-scheduled-ride-8')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('rider-active-ride-map-arriving')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('rider-active-ride-map-pickup-action')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a dismissed request modal does not nag and still rejects', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Map<String, dynamic>? rejectBody;
    var rejected = false;
    final client = MockClient((request) async {
      if (request.url.path == '/rides/reject.php') {
        rejectBody = jsonDecode(request.body) as Map<String, dynamic>;
        rejected = true;
        return http.Response(
          '{"message":"Request declined."}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/riders/availability.php' => '{"online":true,"available":true,"approved":true,"vehicle_type":"Motorcycle"}',
        '/riders/nearby-requests.php' => rejected ? '{"requests":[]}' : '{"requests":[{"id":78,"commuter_first_name":"Ben","pickup_label":"Pickup point","destination_label":"Drop-off point","pickup_latitude":14.61,"pickup_longitude":121.01,"destination_latitude":14.55,"destination_longitude":121.02,"distance_meters":400}]}',
        '/riders/nearby-commuters.php' => '{"commuters":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/riders/availability.php' ||
        '/riders/nearby-requests.php' ||
        '/rides/reject.php' ||
        '/riders/nearby-commuters.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-7'] = jsonEncode({
        'currentLocation': [14.6, 121.0],
        'mapCenter': [14.6, 121.0],
        'mapZoom': 14,
      });

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settle(tester);
    expect(find.text('Ben needs a ride'), findsOneWidget);

    // Dismissing the sheet leaves the request in the panel and does not bring
    // the same prompt back on the next poll.
    await tester.tapAt(const Offset(10, 10));
    await settle(tester);
    expect(find.text('Swipe to accept'), findsNothing);
    await tester.pump(const Duration(seconds: 15));
    await settle(tester);
    expect(find.text('Swipe to accept'), findsNothing);

    // The panel that carries the request row stays put away until asked for.
    await showMapStage(tester);
    await openBookingPanel(tester);
    await tester.ensureVisible(find.text('Request #78'));
    expect(find.text('Ben'), findsOneWidget);
    expect(find.text('Request #78'), findsOneWidget);

    await tester.ensureVisible(find.text('Decline'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();

    expect(rejectBody?['request_id'], 78);
    expect(find.text('Request #78'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opening the vehicle form from the account sheet stays stable', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Map<String, dynamic>? vehicleBody;
    final client = MockClient((request) async {
      if (request.url.path == '/riders/vehicle.php' &&
          request.method == 'POST') {
        vehicleBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          '{"id":2,"status":"Pending Approval","vehicle_type":"Car/Taxi"}',
          201,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/riders/availability.php' => '{"online":true,"available":true,"approved":true,"vehicle_type":null}',
        '/riders/nearby-requests.php' => '{"requests":[]}',
        '/riders/nearby-commuters.php' => '{"commuters":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/riders/availability.php' ||
        '/riders/nearby-requests.php' ||
        '/riders/nearby-commuters.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-7'] = jsonEncode({
        'currentLocation': [14.6, 121.0],
        'mapCenter': [14.6, 121.0],
        'mapZoom': 14,
      });

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The avatar menu that carries the vehicle form is map-stage chrome.
    await showMapStage(tester);

    await tester.tap(find.byTooltip('Menu · long-press to go offline'));
    await tester.pumpAndSettle();
    expect(find.text('Vehicle information'), findsOneWidget);

    // Popping the sheet and pushing the dialog used to happen in one frame.
    await tester.tap(find.text('Vehicle information'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.text('Add vehicle'), findsOneWidget);
    expect(find.text('Submit for approval'), findsOneWidget);

    // Choosing a type pushes the dropdown menu into the Navigator's Overlay,
    // which is where the dialog used to blow up on the way out.
    await tester.tap(find.text('Motorcycle').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Car/Taxi'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Make'),
      'Toyota',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Model'), 'Vios');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Color'),
      'Silver',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Plate number'),
      'nba 1234',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Submit for approval'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(vehicleBody?['vehicle_type'], 'Car/Taxi');
    expect(vehicleBody?['plate_number'], 'nba 1234');
    expect(find.text('Vehicle submitted for AEX approval.'), findsOneWidget);
  });

  testWidgets('the Notification tab shows messages and clears the badge', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var markReadCalls = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/notifications/read.php') {
        markReadCalls++;
        return http.Response(
          '{"marked":1}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/rides/requests.php' => '{"requests":[]}',
        '/notifications.php' => '{"notifications":[{"id":3,"type":"ride_accepted","title":"Rider accepted","message":"Your ride was accepted.","read_at":null,"created_at":"2026-10-30 01:00:00"}]}',
        '/riders/update-location.php' => '{"updated":true}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/rides/requests.php' ||
        '/notifications.php' ||
        '/riders/update-location.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-42'] = jsonEncode({
        'currentLocation': [14.6, 121.0],
        'mapCenter': [14.6, 121.0],
        'mapZoom': 14,
      });
    // A booking needs a reading the dashboard trusts, and only the device
    // supplies one: the restored snapshot carries the map, not the fix.
    _mockDeviceLocation(tester, latitude: 14.6, longitude: 121.0);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The unread message is counted in the menu before it is opened.
    tester.state<ScaffoldState>(find.byType(Scaffold).first).openDrawer();
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(Drawer), matching: find.text('1')),
      findsOneWidget,
    );
    expect(markReadCalls, 0);

    await openInboxDestination(tester, 'Notifications');

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Notifications'),
      ),
      findsOneWidget,
    );
    expect(find.text('Rider accepted'), findsOneWidget);
    expect(find.text('Your ride was accepted.'), findsOneWidget);
    expect(find.text('2026-10-30 01:00:00'), findsOneWidget);
    expect(markReadCalls, 1);

    await tester.tap(find.byTooltip('Home'));
    await tester.pumpAndSettle();
    tester.state<ScaffoldState>(find.byType(Scaffold).first).openDrawer();
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(Drawer), matching: find.text('1')),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Nothing unread right now.'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('third-person view can be enabled before accepting a ride', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient((request) async {
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[]}',
        '/riders/availability.php' =>
          '{"online":false,"available":false,"approved":true}',
        '/riders/nearby-requests.php' => '{"requests":[]}',
        '/riders/nearby-commuters.php' => '{"commuters":[]}',
        '/riders/update-location.php' =>
          '{"ok":true,"latitude":10.3,"longitude":123.88,"accuracy_meters":5}',
        '/points/me.php' => '{"balance":null,"transactions":[]}',
        '/notifications.php' => '{"notifications":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/riders/availability.php' ||
        '/riders/nearby-requests.php' ||
        '/riders/nearby-commuters.php' ||
        '/riders/update-location.php' ||
        '/points/me.php' ||
        '/notifications.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    _mockDeviceLocation(tester, latitude: 10.3, longitude: 123.88);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-7'] = jsonEncode({
        'currentLocation': [10.3, 123.88],
        'mapCenter': [10.3, 123.88],
        'mapZoom': 14,
      });

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settle(tester);
    await showMapStage(tester);
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();

    var preference = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Third-person view'),
    );
    expect(preference.value, isFalse);
    expect(preference.onChanged, isNotNull);
    await tester.tap(find.text('Third-person view'));
    await settle(tester);
    expect(find.byTooltip('Menu'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('rider-navigation-perspective-map')),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(FlutterMap),
        matching: find.byIcon(Icons.navigation),
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 800));
    expect(storage.values['ibs-dashboard-7'], contains('"tpp":true'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the third-person view reads the turn ahead of the Rider', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Four turns, the first of them already behind the vehicle at 2 km, so
    // what the card has to read is Oak St — the turn coming up — with Pine Rd
    // as the one after it.
    const steppedRoute =
        '{"code":"Ok","routes":[{"distance":8000,"duration":1500,'
        '"geometry":{"type":"FeatureCollection",'
        '"coordinates":[[123.88,10.3],[123.89,10.31]]},'
        '"legs":[{"steps":['
        '{"distance":2000,"name":"Main Ave","maneuver":{"type":"depart","modifier":"straight"}},'
        '{"distance":3000,"name":"Oak St","maneuver":{"type":"turn","modifier":"right"}},'
        '{"distance":2500,"name":"Pine Rd","maneuver":{"type":"turn","modifier":"left"}},'
        '{"distance":500,"name":"","maneuver":{"type":"arrive","modifier":""}}'
        ']}]}]}';

    var steppedCalls = 0;
    final client = MockClient((request) async {
      if (request.url.host == 'router.project-osrm.org') {
        // Only the third-person view asks a route for its turns, so the query
        // is what tells the two request kinds apart.
        if (request.url.queryParameters['steps'] == 'true') steppedCalls++;
        return http.Response(
          steppedRoute,
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[{"id":8,"status":"In Progress","commuter_first_name":"Ana"}]}',
        '/rides/details.php' => '{"ride":{"id":8,"status":"In Progress","pickup_latitude":10.31,"pickup_longitude":123.89,"destination_latitude":10.35,"destination_longitude":123.9,"unread_messages":0}}',
        '/riders/availability.php' => '{"online":true,"available":true,"approved":true,"vehicle_type":"Motorcycle"}',
        '/riders/nearby-requests.php' => '{"requests":[]}',
        '/riders/nearby-commuters.php' => '{"commuters":[]}',
        '/riders/update-location.php' =>
          '{"ok":true,"latitude":10.3,"longitude":123.88,"accuracy_meters":5}',
        '/points/me.php' => '{"balance":null,"transactions":[]}',
        '/notifications.php' => '{"notifications":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/rides/details.php' ||
        '/riders/availability.php' ||
        '/riders/nearby-requests.php' ||
        '/riders/nearby-commuters.php' ||
        '/riders/update-location.php' ||
        '/points/me.php' ||
        '/notifications.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    _mockDeviceLocation(tester, latitude: 10.3, longitude: 123.88, heading: 90);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-7'] = jsonEncode({
        'currentLocation': [10.3, 123.88],
        'mapCenter': [10.3, 123.88],
        'mapZoom': 16,
      });

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: storage,
          mapChat: true,
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await showMapStage(tester);

    // Pickup switches the Rider marker to the blue navigation arrow without
    // enabling third-person camera mode or requesting turn instructions.
    expect(find.text('Oak St toward Pine Rd'), findsNothing);
    expect(
      find.byKey(const ValueKey('rider-live-trip-marker')),
      findsOneWidget,
    );
    expect(steppedCalls, 0);

    await tester.tap(find.byTooltip('Menu · long-press to go offline'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Third-person view'));
    await tester.pumpAndSettle();

    expect(steppedCalls, greaterThan(0));
    expect(find.text('Oak St toward Pine Rd'), findsOneWidget);
    expect(find.byIcon(Icons.turn_right), findsOneWidget);
    expect(
      find.byKey(const ValueKey('rider-navigation-guidance-band')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('rider-navigation-turn-distance')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('rider-navigation-speed-badge')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('rider-navigation-scale-indicator')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('rider-navigation-trip-bar')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('rider-navigation-scale-indicator')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('rider-navigation-perspective-map')),
      findsOneWidget,
    );
    final mapStage = find.byKey(const ValueKey('rider-active-map-stage'));
    final activeMap = find.descendant(
      of: mapStage,
      matching: find.byType(FlutterMap),
    );
    expect(activeMap, findsOneWidget);
    expect(
      find.byKey(const ValueKey('rider-navigation-vehicle-overlay')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: activeMap, matching: find.byIcon(Icons.two_wheeler)),
      findsNothing,
    );
    expect(
      tester
          .widget<Icon>(
            find.byKey(const ValueKey('rider-navigation-arrow-glyph')),
          )
          .icon,
      Icons.navigation,
    );

    final camera = MapCamera.of(
      tester.element(
        find.descendant(of: activeMap, matching: find.byType(TileLayer)),
      ),
    );
    expect(camera.rotation, closeTo(270, 0.1));
    final stageRect = tester.getRect(mapStage);
    final vehicleRect = tester.getRect(
      find.byKey(const ValueKey('rider-navigation-vehicle-overlay')),
    );
    final perspectiveRender = tester.renderObject<RenderTransform>(
      riderPerspectiveTransform(),
    );
    final riderProjected = perspectiveRender.localToGlobal(
      camera.latLngToScreenOffset(const LatLng(10.3, 123.88)),
    );
    expect(riderProjected.dx, closeTo(vehicleRect.center.dx, 1));
    expect(riderProjected.dy, closeTo(vehicleRect.center.dy, 1));
    expect(vehicleRect.center.dx, closeTo(stageRect.width / 2, 1));
    expect(vehicleRect.center.dy, greaterThan(stageRect.height * 0.5));
    expect(vehicleRect.center.dy, lessThan(stageRect.height * 0.85));

    final mapRect = tester.getRect(activeMap);
    expect(mapRect.height, greaterThanOrEqualTo(stageRect.height));
    expect(mapRect.height, lessThanOrEqualTo(stageRect.height * 1.08));

    final guidanceBand = find.byKey(
      const ValueKey('rider-navigation-guidance-band'),
    );
    final guidanceDecoration =
        tester.widget<Container>(guidanceBand).decoration! as BoxDecoration;
    expect(guidanceDecoration.color, Colors.black);
    final guidanceRect = tester.getRect(guidanceBand);
    expect(guidanceRect.left, closeTo(stageRect.left, 0.5));
    expect(guidanceRect.right, closeTo(stageRect.right, 0.5));

    final tripBarCard = find.byKey(
      const ValueKey('rider-navigation-trip-bar-card'),
    );
    final tripBarDecoration =
        tester.widget<Container>(tripBarCard).decoration! as BoxDecoration;
    expect(tripBarDecoration.color, Colors.white);
    expect(tester.getRect(tripBarCard).width, lessThan(stageRect.width));

    expect(find.byTooltip('Menu'), findsNothing);
    expect(find.byTooltip('Menu · long-press to go offline'), findsNothing);
    expect(find.byKey(const ValueKey('rider-active-trip-sheet')), findsNothing);
    expect(
      find.byKey(const ValueKey('rider-active-ride-map-card')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('map-chat-stage')), findsNothing);
    expect(find.byTooltip('Ride chat'), findsNothing);
    expect(
      find.byKey(const ValueKey('commuter-bottom-navigation')),
      findsNothing,
    );

    final remaining = tester
        .widget<Text>(
          find.byKey(const ValueKey('rider-navigation-trip-summary')),
        )
        .data;
    // 8 km at the motorcycle's city speed, and the clock that lands on.
    expect(remaining, contains('22 min'));
    expect(remaining, contains('8.0 km'));
    final arrival = tester
        .widget<Text>(
          find.byKey(const ValueKey('rider-navigation-arrival-time')),
        )
        .data;
    expect(arrival, matches(RegExp(r'\d{1,2}:\d{2} (am|pm)')));
    await tester.pump(const Duration(milliseconds: 800));
    expect(storage.values['ibs-dashboard-7'], contains('"tpp":true'));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Close third-person view'));
    await tester.pumpAndSettle();

    expect(find.text('Oak St toward Pine Rd'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(FlutterMap),
        matching: find.byIcon(Icons.navigation),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(FlutterMap),
        matching: find.byIcon(Icons.two_wheeler),
      ),
      findsNothing,
    );
    // Turning the view off is a choice the device remembers, for this account.
    await tester.pump(const Duration(milliseconds: 800));
    expect(storage.values['ibs-dashboard-7'], contains('"tpp":false'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the third-person camera keeps following through a zoom', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const steppedRoute =
        '{"code":"Ok","routes":[{"distance":8000,"duration":1500,'
        '"geometry":{"type":"FeatureCollection",'
        '"coordinates":[[123.88,10.3],[123.89,10.31]]},'
        '"legs":[{"steps":['
        '{"distance":2000,"name":"Main Ave","maneuver":{"type":"depart","modifier":"straight"}},'
        '{"distance":3000,"name":"Oak St","maneuver":{"type":"turn","modifier":"right"}},'
        '{"distance":2500,"name":"Pine Rd","maneuver":{"type":"turn","modifier":"left"}},'
        '{"distance":500,"name":"","maneuver":{"type":"arrive","modifier":""}}'
        ']}]}]}';
    final client = MockClient((request) async {
      if (request.url.host == 'router.project-osrm.org') {
        return http.Response(
          steppedRoute,
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[{"id":8,"status":"Accepted","commuter_first_name":"Ana"}]}',
        '/rides/details.php' => '{"ride":{"id":8,"status":"Accepted","pickup_latitude":10.31,"pickup_longitude":123.89,"destination_latitude":10.35,"destination_longitude":123.9,"unread_messages":0}}',
        '/riders/availability.php' => '{"online":true,"available":true,"approved":true,"vehicle_type":"Motorcycle"}',
        '/riders/nearby-requests.php' => '{"requests":[]}',
        '/riders/nearby-commuters.php' => '{"commuters":[]}',
        '/riders/update-location.php' =>
          '{"ok":true,"latitude":10.3,"longitude":123.88,"accuracy_meters":5}',
        '/points/me.php' => '{"balance":null,"transactions":[]}',
        '/notifications.php' => '{"notifications":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/rides/details.php' ||
        '/riders/availability.php' ||
        '/riders/nearby-requests.php' ||
        '/riders/nearby-commuters.php' ||
        '/riders/update-location.php' ||
        '/points/me.php' ||
        '/notifications.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    _mockDeviceLocation(tester, latitude: 10.3, longitude: 123.88);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-7'] = jsonEncode({
        'currentLocation': [10.3, 123.88],
        'mapCenter': [10.3, 123.88],
        'mapZoom': 14,
      });

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: RiderDashboard(
          api: api,
          storage: storage,
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'email': 'rider@example.com',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await showMapStage(tester);

    MapCamera camera() => MapCamera.of(
      tester.element(
        find.descendant(
          of: find.byType(FlutterMap),
          matching: find.byType(TileLayer),
        ),
      ),
    );
    expect(camera().zoom, closeTo(14, 0.001));

    await tester.tap(find.byTooltip('Menu · long-press to go offline'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Third-person view'));
    await tester.pumpAndSettle();

    // The switch arrives at street level and on the vehicle: left at the
    // district zoom, it looked like it had done nothing.
    expect(camera().zoom, closeTo(16, 0.001));
    final initialVehicleRect = tester.getRect(
      find.byKey(const ValueKey('rider-navigation-vehicle-overlay')),
    );
    final initialPerspective = tester.renderObject<RenderTransform>(
      riderPerspectiveTransform(),
    );
    final initialRiderProjection = initialPerspective.localToGlobal(
      camera().latLngToScreenOffset(const LatLng(10.3, 123.88)),
    );
    expect(initialRiderProjection.dx, closeTo(initialVehicleRect.center.dx, 1));
    expect(initialRiderProjection.dy, closeTo(initialVehicleRect.center.dy, 1));
    final initialScaleText = tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const ValueKey('rider-navigation-scale-indicator')),
            matching: find.byType(Text),
          ),
        )
        .data;

    // Zooming is a choice about how much street to show, not about leaving
    // the vehicle. Drive the map controller through the same zoom operation
    // and verify the follow remains geographically locked to the Rider.
    final zoomController = MapController.of(
      tester.element(
        find.descendant(
          of: find.byType(FlutterMap),
          matching: find.byType(TileLayer),
        ),
      ),
    );
    zoomController.move(const LatLng(10.3, 123.88), 18);
    await tester.pumpAndSettle();
    final zoomed = camera().zoom;
    expect(zoomed, greaterThan(16));
    final zoomedPerspective = tester.renderObject<RenderTransform>(
      riderPerspectiveTransform(),
    );
    final zoomedVehicleRect = tester.getRect(
      find.byKey(const ValueKey('rider-navigation-vehicle-overlay')),
    );
    final zoomedRiderProjection = zoomedPerspective.localToGlobal(
      camera().latLngToScreenOffset(const LatLng(10.3, 123.88)),
    );
    expect(zoomedRiderProjection.dx, closeTo(zoomedVehicleRect.center.dx, 1));
    expect(zoomedRiderProjection.dy, closeTo(zoomedVehicleRect.center.dy, 1));
    final zoomedScaleText = tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const ValueKey('rider-navigation-scale-indicator')),
            matching: find.byType(Text),
          ),
        )
        .data;
    expect(zoomedScaleText, isNot(initialScaleText));
    final scaleBarRect = tester.getRect(
      find.byKey(const ValueKey('rider-navigation-scale-bar')),
    );
    final renderedScaleStart = zoomedPerspective.globalToLocal(
      Offset(scaleBarRect.left, scaleBarRect.center.dy),
    );
    final renderedScaleEnd = zoomedPerspective.globalToLocal(
      Offset(scaleBarRect.right, scaleBarRect.center.dy),
    );
    final scaleStart = camera().screenOffsetToLatLng(renderedScaleStart);
    final scaleEnd = camera().screenOffsetToLatLng(renderedScaleEnd);
    final renderedScaleMeters = Geolocator.distanceBetween(
      scaleStart.latitude,
      scaleStart.longitude,
      scaleEnd.latitude,
      scaleEnd.longitude,
    );
    final expectedScaleMeters = zoomedScaleText!.endsWith(' km')
        ? double.parse(
                zoomedScaleText.substring(0, zoomedScaleText.length - 3),
              ) *
              1000
        : double.parse(
            zoomedScaleText.substring(0, zoomedScaleText.length - 2),
          );
    expect(renderedScaleMeters, closeTo(expectedScaleMeters, 2));
    expect(zoomedVehicleRect.center.dx, closeTo(390 / 2, 1));
    expect(zoomedVehicleRect.center.dy, greaterThan(844 * 0.5));
    expect(zoomedVehicleRect.center.dy, lessThan(844 * 0.85));

    final mapController = MapController.of(
      tester.element(
        find.descendant(
          of: find.byType(FlutterMap),
          matching: find.byType(TileLayer),
        ),
      ),
    );
    mapController.moveAndRotate(const LatLng(10.301, 123.881), zoomed, 315.5);
    await settle(tester);
    expect(camera().zoom, closeTo(zoomed, 0.001));
    // A browser reports no heading, so the map turns by the course the two
    // fixes trace — north-east here, which reads as about 315° of rotation.
    expect(camera().rotation, closeTo(315.5, 1.0));

    // A hand pan still takes the camera until a deliberate re-centre: the
    // next position poll must not drag it back while the hand holds it.
    await tester.drag(find.byType(FlutterMap), const Offset(-80, 60));
    await settle(tester);
    final panned = camera().center;
    expect(panned.latitude, isNot(closeTo(10.301, 0.00001)));
    _mockDeviceLocation(tester, latitude: 10.302, longitude: 123.882);
    await tester.pump(const Duration(seconds: 10));
    await settle(tester);
    expect(camera().center.latitude, closeTo(panned.latitude, 0.00001));
    expect(camera().center.longitude, closeTo(panned.longitude, 0.00001));
    expect(tester.takeException(), isNull);
  });

  testWidgets('route requests retry transient failures', (
    WidgetTester tester,
  ) async {
    var requests = 0;
    const routeResponse =
        '{"code":"Ok","routes":[{"geometry":{"type":"LineString",'
        '"coordinates":[[123.88,10.3],[123.89,10.31]]}}]}';
    final client = MockClient((request) async {
      requests++;
      if (requests == 1) throw TimeoutException('temporary timeout');
      return http.Response(
        routeResponse,
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    addTearDown(api.close);

    final route = await api.drivingRoute(
      fromLatitude: 10.3,
      fromLongitude: 123.88,
      toLatitude: 10.31,
      toLongitude: 123.89,
    );

    expect(requests, 2);
    expect(route, hasLength(2));
    expect(route.first, [10.3, 123.88]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('driving and navigation routes choose the fastest alternative', (
    WidgetTester tester,
  ) async {
    final requests = <Uri>[];
    final client = MockClient((request) async {
      requests.add(request.url);
      final routes = request.url.queryParameters.containsKey('steps')
          ? [
              {
                'distance': 5000,
                'duration': 600,
                'geometry': {
                  'type': 'LineString',
                  'coordinates': [
                    [123.88, 10.3],
                    [123.885, 10.305],
                    [123.89, 10.31],
                  ],
                },
                'legs': [
                  {
                    'steps': [
                      {
                        'distance': 5000,
                        'name': 'Long Road',
                        'maneuver': {'type': 'turn', 'modifier': 'left'},
                      },
                    ],
                  },
                ],
              },
              {
                'distance': 3000,
                'duration': 900,
                'geometry': {
                  'type': 'LineString',
                  'coordinates': [
                    [123.88, 10.3],
                    [123.887, 10.307],
                    [123.89, 10.31],
                  ],
                },
                'legs': [
                  {
                    'steps': [
                      {
                        'distance': 3000,
                        'name': 'Short Road',
                        'maneuver': {'type': 'turn', 'modifier': 'right'},
                      },
                    ],
                  },
                ],
              },
            ]
          : [
              {
                'distance': 5000,
                'duration': 600,
                'geometry': {
                  'type': 'LineString',
                  'coordinates': [
                    [123.88, 10.3],
                    [123.885, 10.305],
                    [123.89, 10.31],
                  ],
                },
              },
              {
                'distance': 3000,
                'duration': 900,
                'geometry': {
                  'type': 'LineString',
                  'coordinates': [
                    [123.88, 10.3],
                    [123.887, 10.307],
                    [123.89, 10.31],
                  ],
                },
              },
            ];
      return http.Response(
        jsonEncode({'code': 'Ok', 'routes': routes}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    addTearDown(api.close);

    final road = await api.drivingRoute(
      fromLatitude: 10.3,
      fromLongitude: 123.88,
      toLatitude: 10.31,
      toLongitude: 123.89,
    );
    final navigation = await api.navigationRoute(
      fromLatitude: 10.3,
      fromLongitude: 123.88,
      toLatitude: 10.31,
      toLongitude: 123.89,
    );

    expect(road[1], [10.305, 123.885]);
    expect(navigation.points[1], [10.305, 123.885]);
    expect(navigation.meters, 5000);
    expect(navigation.steps.single.roadName, 'Long Road');
    expect(requests, hasLength(2));
    expect(
      requests.every((uri) => uri.queryParameters['alternatives'] == '3'),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the navigation route carries its turns in the order they come', (
    WidgetTester tester,
  ) async {
    const steppedRoute =
        '{"code":"Ok","routes":[{"distance":5000,"duration":900,'
        '"geometry":{"type":"FeatureCollection",'
        '"coordinates":[[123.88,10.3],[123.885,10.305],[123.89,10.31]]},'
        '"legs":[{"steps":['
        '{"distance":1000,"name":"Main Ave","maneuver":{"type":"depart","modifier":"straight"}},'
        '{"distance":2000,"name":"Oak St","maneuver":{"type":"turn","modifier":"slight right"}},'
        '{"distance":2000,"name":"","maneuver":{"type":"arrive","modifier":""}}'
        ']}]}]}';
    final client = MockClient(
      (request) async => http.Response(
        steppedRoute,
        200,
        headers: {'content-type': 'application/json'},
      ),
    );
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    addTearDown(api.close);

    final route = await api.navigationRoute(
      fromLatitude: 10.3,
      fromLongitude: 123.88,
      toLatitude: 10.31,
      toLongitude: 123.89,
    );

    expect(route.points.length, 3);
    // GeoJSON gives [longitude, latitude]; the app reads [lat, lng].
    expect(route.points.first[0], closeTo(10.3, 0.000001));
    expect(route.meters, 5000);
    expect(route.seconds, 900);
    expect(route.steps.map((step) => step.metersFromStart), [0, 1000, 3000]);
    expect(route.steps[1].roadName, 'Oak St');
    expect(route.steps[1].modifier, 'slight right');
    expect(route.steps.last.maneuver, 'arrive');
  });

  testWidgets('Rider active trip sheet restores pickup after Home navigation', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final createdAt = DateTime.now()
        .toUtc()
        .subtract(const Duration(days: 420))
        .toIso8601String();
    var accepted = false;
    var rideStatus = 'Accepted';
    var historyLagAfterPickup = false;
    var commuterHasLiveLocation = true;
    var failNextRideStatusUpdate = false;
    String? lastUpdatedRideStatus;
    final request = <String, dynamic>{
      'id': 501,
      'commuter_user_id': 91,
      'commuter_first_name': 'Khamyr',
      'commuter_photo_path': null,
      'commuter_created_at': createdAt,
      'pickup_label': 'Home pickup',
      'pickup_latitude': 10.311062,
      'pickup_longitude': 123.892039,
      'destination_label': 'IT Park, Cebu City',
      'destination_latitude': 10.324,
      'destination_longitude': 123.8936,
      'distance_meters': 140,
    };
    final rideDetails = {
      'id': 5,
      'status': 'Accepted',
      'commuter_id': 91,
      'commuter_first_name': 'Khamyr',
      'commuter_photo_path': null,
      'commuter_created_at': createdAt,
      'commuter_phone': '+1 (555) 123-4567',
      'pickup_label': 'Home pickup',
      'pickup_latitude': 10.311062,
      'pickup_longitude': 123.892039,
      'destination_label': 'IT Park, Cebu City',
      'destination_latitude': 10.324,
      'destination_longitude': 123.8936,
      'vehicle_type': 'Motorcycle',
      'make': 'Honda',
      'model': 'Click',
      'color': 'Black',
    };
    final client = MockClient((httpRequest) async {
      final path = httpRequest.url.path;
      final historyStatus = historyLagAfterPickup ? 'Accepted' : rideStatus;
      if (path == '/rides/history.php') historyLagAfterPickup = false;
      final body = switch (path) {
        '/rides/history.php' =>
          accepted
              ? jsonEncode({
                  'rides': [
                    {'id': 5, 'status': historyStatus, 'commuter_id': 91},
                  ],
                })
              : '{"rides":[]}',
        '/rides/details.php' => jsonEncode({
          'ride': {...rideDetails, 'status': rideStatus},
        }),
        '/riders/availability.php' =>
          '{"online":true,"available":${!accepted},"approved":true,"vehicle_type":"Motorcycle"}',
        '/riders/nearby-requests.php' => jsonEncode({
          'requests': [request],
        }),
        '/rides/accept.php' => () {
          accepted = true;
          return '{"ride":{"id":5,"status":"Accepted"}}';
        }(),
        '/rides/status.php' => () {
          if (failNextRideStatusUpdate) {
            return '{"error":"Status update failed."}';
          }
          final body = jsonDecode(httpRequest.body) as Map<String, dynamic>;
          lastUpdatedRideStatus = body['status'] as String?;
          rideStatus = lastUpdatedRideStatus ?? rideStatus;
          if (rideStatus == 'In Progress') historyLagAfterPickup = true;
          return jsonEncode({'ride_id': 5, 'status': rideStatus});
        }(),
        '/rides/requests.php' => '{"requests":[]}',
        '/riders/nearby-commuters.php' => jsonEncode({
          'commuters': [
            if (commuterHasLiveLocation)
              {
                'id': 91,
                'first_name': 'Khamyr',
                'latitude': 10.3125,
                'longitude': 123.893,
              }
            else
              {'id': 91, 'first_name': 'Khamyr'},
          ],
        }),
        '/riders/update-location.php' => '{"updated":true}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":"0.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        _ => '{"error":"Not used in this test."}',
      };
      final statusCode = path == '/rides/status.php' && failNextRideStatusUpdate
          ? 409
          : path == '/rides/accept.php' || path == '/riders/availability.php'
          ? 201
          : 200;
      if (path == '/rides/status.php' && failNextRideStatusUpdate) {
        failNextRideStatusUpdate = false;
      }
      return http.Response(
        body,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('rider-token');
    addTearDown(api.close);
    _mockDeviceLocation(tester, latitude: 10.311062, longitude: 123.892039);
    final storage = _MemoryAppStorage()
      ..values['ibs-dashboard-7'] = jsonEncode({
        'currentLocation': [10.311062, 123.892039],
        'mapCenter': [10.311062, 123.892039],
        'mapZoom': 14,
      });

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.dark),
        home: RiderDashboard(
          api: api,
          storage: storage,
          mapChat: true,
          user: const {
            'id': 7,
            'first_name': 'Test',
            'last_name': 'Rider',
            'role': 'CLP',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settle(tester);

    expect(find.text('Khamyr needs a ride'), findsOneWidget);
    await tester.tap(find.byTooltip('View commuter details'));
    await settle(tester);
    expect(find.text('Account tenure'), findsOneWidget);
    expect(find.textContaining('Member for'), findsOneWidget);
    expect(find.text('Home pickup'), findsWidgets);
    expect(find.text('IT Park, Cebu City'), findsWidgets);
    await tester.tap(find.byTooltip('Close commuter details'));
    await settle(tester);

    await tester.drag(find.text('Swipe to accept'), const Offset(360, 0));
    await settle(tester);
    await showMapStage(tester);
    final mapRideCard = find.byKey(
      const ValueKey('rider-active-ride-map-card'),
    );
    final map = find.byType(FlutterMap);
    final tripSheet = find.byKey(const ValueKey('rider-active-trip-sheet'));
    final mapStage = find.byKey(const ValueKey('rider-active-map-stage'));
    void expectRiderMapSplit() {
      final stageRect = tester.getRect(mapStage);
      final mapRect = tester.getRect(map);
      final sheetRect = tester.getRect(tripSheet);
      expect(mapRect.height, closeTo(stageRect.height * 0.65, 0.5));
      expect(sheetRect.height, closeTo(stageRect.height * 0.35, 0.5));
      expect(mapRect.bottom, closeTo(sheetRect.top, 0.5));
      expect(
        sheetRect.top,
        closeTo(stageRect.top + stageRect.height * 0.65, 0.5),
      );
    }

    expect(tripSheet, findsOneWidget);
    expect(mapStage, findsOneWidget);
    expect(mapRideCard, findsOneWidget);
    expect(find.byType(DraggableScrollableSheet), findsNothing);
    expectRiderMapSplit();
    expect(
      tester.getRect(mapRideCard).top,
      greaterThanOrEqualTo(tester.getRect(tripSheet).top),
    );
    expect(
      tester.getRect(mapRideCard).top,
      lessThan(tester.getRect(tripSheet).bottom),
    );

    await tester.tap(find.byTooltip('Menu · long-press to go offline'));
    await settle(tester);
    await tester.tap(find.text('Third-person view'));
    await settle(tester);

    expect(tripSheet, findsNothing);
    expect(
      find.byKey(const ValueKey('rider-navigation-trip-bar')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('commuter-bottom-navigation')),
      findsNothing,
    );
    expect(find.byTooltip('Close third-person view'), findsOneWidget);
    final immersiveStageRect = tester.getRect(mapStage);
    final immersiveMapRect = tester.getRect(map);
    expect(
      immersiveMapRect.height,
      greaterThanOrEqualTo(immersiveStageRect.height),
    );
    expect(
      immersiveMapRect.height,
      lessThanOrEqualTo(immersiveStageRect.height * 1.08),
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Close third-person view'));
    await settle(tester);
    expect(tripSheet, findsOneWidget);
    expect(
      find.byKey(const ValueKey('rider-navigation-perspective-map')),
      findsNothing,
    );
    final resetCamera = MapCamera.of(
      tester.element(
        find
            .descendant(
              of: find
                  .descendant(of: mapStage, matching: find.byType(FlutterMap))
                  .first,
              matching: find.byType(TileLayer),
            )
            .first,
      ),
    );
    expect(resetCamera.rotation, closeTo(0, 0.001));
    expect(
      find.byKey(const ValueKey('commuter-bottom-navigation')),
      findsOneWidget,
    );
    expectRiderMapSplit();

    expect(
      find.byKey(const ValueKey('commuter-pickup-profile-marker')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('nearby-request-profile-marker-501')),
      findsNothing,
    );
    expect(find.text('Home pickup'), findsOneWidget);
    expect(find.text('IT Park, Cebu City'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('rider-active-ride-map-vehicle')),
      findsOneWidget,
    );
    expect(find.text('Motorcycle · Black · Honda · Click'), findsOneWidget);
    final mapPhone = find.byKey(const ValueKey('rider-active-ride-map-phone'));
    expect(mapPhone, findsOneWidget);
    final phoneButton = tester.widget<IconButton>(mapPhone);
    expect(phoneButton.tooltip, 'Call Khamyr');
    expect(phoneButton.onPressed, isNotNull);
    expect(tester.getRect(mapPhone).height, 44);
    final mapChat = find.byKey(const ValueKey('rider-active-ride-map-chat'));
    expect(mapChat, findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('rider-active-ride-map-identity')),
        matching: mapChat,
      ),
      findsOneWidget,
    );
    expect(tester.getRect(mapChat).height, 44);
    expect(tester.getRect(mapChat).width, 44);
    final chatButton = tester.widget<IconButton>(mapChat);
    expect(
      chatButton.style?.foregroundColor?.resolve({}),
      const Color(0xFF2F80ED),
    );
    expect(find.byTooltip('Chat with Khamyr'), findsOneWidget);
    final mapRoute = tester.widget<Container>(
      find.byKey(const ValueKey('rider-active-ride-map-route')),
    );
    expect(
      (mapRoute.decoration! as BoxDecoration).color,
      const Color(0xFF1B2721),
    );
    final routePickup = find.byKey(
      const ValueKey('rider-active-ride-map-pickup'),
    );
    final routeDestination = find.byKey(
      const ValueKey('rider-active-ride-map-destination'),
    );
    expect(routePickup, findsOneWidget);
    expect(routeDestination, findsOneWidget);
    expect(
      tester.getRect(routeDestination).left,
      greaterThan(tester.getRect(routePickup).left),
    );

    tester.view.physicalSize = const Size(390, 768);
    await tester.pump();
    expectRiderMapSplit();
    final initialSheetRect = tester.getRect(tripSheet);
    await tester.drag(tripSheet, const Offset(0, -180));
    await settle(tester);
    expectRiderMapSplit();
    expect(tester.getRect(tripSheet), initialSheetRect);

    final pickupAction = find.descendant(
      of: tripSheet,
      matching: find.text('Successful pickup'),
    );
    final arrivingAction = find.byKey(
      const ValueKey('rider-active-ride-map-arriving'),
    );
    expect(arrivingAction, findsOneWidget);

    tester.view.physicalSize = const Size(390, 600);
    await tester.pump();
    expectRiderMapSplit();
    final riderSheetScroll = find
        .descendant(of: tripSheet, matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(
      arrivingAction,
      100,
      scrollable: riderSheetScroll,
    );
    expect(arrivingAction.hitTestable(), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 900);
    await tester.pump();
    expectRiderMapSplit();
    await tester.scrollUntilVisible(
      pickupAction,
      100,
      scrollable: riderSheetScroll,
    );
    await tester.scrollUntilVisible(
      arrivingAction,
      100,
      scrollable: riderSheetScroll,
    );
    expect(pickupAction.hitTestable(), findsOneWidget);
    expect(arrivingAction.hitTestable(), findsOneWidget);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pump();
    expectRiderMapSplit();
    await tester.ensureVisible(pickupAction);
    expect(pickupAction.hitTestable(), findsOneWidget);

    await tester.tap(find.byTooltip('Home'));
    await settle(tester);
    expect(tripSheet, findsNothing);
    await tester.tap(find.text('Track on map'));
    await settle(tester);
    expect(tripSheet, findsOneWidget);
    expectRiderMapSplit();
    expect(pickupAction.hitTestable(), findsOneWidget);
    final pickupButton = find.byKey(
      const ValueKey('rider-active-ride-map-pickup-action'),
    );
    final cancelButton = find.byKey(
      const ValueKey('rider-active-ride-map-cancel-action'),
    );
    expect(tester.getRect(pickupButton).height, 44);
    expect(tester.getRect(cancelButton).height, 48);

    failNextRideStatusUpdate = true;
    await tester.tap(pickupAction);
    await settle(tester);
    expect(lastUpdatedRideStatus, isNull);
    expect(find.text('Heading to pickup'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('commuter-live-trip-marker')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('commuter-pickup-profile-marker')),
      findsOneWidget,
    );

    await tester.tap(pickupAction);
    await settle(tester);
    expect(lastUpdatedRideStatus, 'In Progress');
    expect(find.text('Ride complete'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('rider-live-trip-marker')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('commuter-live-trip-marker')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Semantics>(
            find.byKey(const ValueKey('rider-live-trip-marker')),
          )
          .properties
          .label,
      'Rider location',
    );
    expect(
      tester
          .widget<Semantics>(
            find.byKey(const ValueKey('commuter-live-trip-marker')),
          )
          .properties
          .label,
      'Commuter location',
    );
    expect(
      find.byKey(const ValueKey('commuter-pickup-profile-marker')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('nearby-request-profile-marker-501')),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('rider-live-trip-marker')),
        matching: find.byIcon(Icons.navigation),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('commuter-live-trip-marker')),
        matching: find.byIcon(Icons.navigation),
      ),
      findsOneWidget,
    );
    final riderNavigationArrow = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const ValueKey('rider-live-trip-marker')),
        matching: find.byIcon(Icons.navigation),
      ),
    );
    expect(riderNavigationArrow.color, const Color(0xFF101010));
    final liveMarkers = tester
        .widgetList<MarkerLayer>(find.byType(MarkerLayer))
        .expand((layer) => layer.markers);
    expect(
      liveMarkers.where(
        (marker) =>
            marker.point.latitude == 10.311062 &&
            marker.point.longitude == 123.892039 &&
            marker.child.key == const ValueKey('rider-live-trip-marker'),
      ),
      hasLength(1),
    );
    expect(
      liveMarkers.where(
        (marker) =>
            marker.point.latitude == 10.3125 &&
            marker.point.longitude == 123.893 &&
            marker.child.key == const ValueKey('commuter-live-trip-marker'),
      ),
      hasLength(1),
    );

    commuterHasLiveLocation = false;
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    final fallbackMarkers = tester
        .widgetList<MarkerLayer>(find.byType(MarkerLayer))
        .expand((layer) => layer.markers);
    expect(
      fallbackMarkers.where(
        (marker) =>
            marker.point.latitude == 10.311062 &&
            marker.point.longitude == 123.892039 &&
            marker.child.key == const ValueKey('commuter-live-trip-marker'),
      ),
      hasLength(1),
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('commuter-live-trip-marker')),
        matching: find.byIcon(Icons.navigation),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('rider-active-ride-map-chat')));
    await settle(tester);
    expect(find.byType(RideMessagesPage), findsOneWidget);
    final mapRideChat = tester.widget<RideMessagesPage>(
      find.byType(RideMessagesPage),
    );
    expect(mapRideChat.rideId, 5);
    expect(mapRideChat.title, 'Chat with Khamyr');
    expect(find.byTooltip('Minimise chat'), findsOneWidget);

    await tester.tap(find.byTooltip('Minimise chat'));
    await settle(tester);
    expect(find.byTooltip('Chat with Khamyr'), findsOneWidget);
    expect(find.text('Ride complete'), findsOneWidget);
    expect(find.text('Cancel ride'), findsOneWidget);
    expect(find.textContaining('Honda'), findsOneWidget);
    final cancelAction = find.descendant(
      of: tripSheet,
      matching: find.text('Cancel ride'),
    );
    await tester.ensureVisible(cancelAction);
    await tester.tap(cancelAction);
    await settle(tester);
    expect(find.text('Cancel this ride?'), findsOneWidget);
    await tester.tap(find.text('Keep ride'));
    await settle(tester);
    expect(find.text('Cancel this ride?'), findsNothing);
    final completeAction = find.descendant(
      of: tripSheet,
      matching: find.text('Ride complete'),
    );
    await tester.ensureVisible(completeAction);
    await tester.tap(completeAction);
    await settle(tester);
    expect(lastUpdatedRideStatus, 'Completed');
    expect(tester.takeException(), isNull);
  });

  test('the Mapbox basemap is the navigation style, drawn at 256 tiles', () {
    // The style Waze's own web map is built from, requested as 256-pixel tiles
    // so the camera's zoom levels keep meaning the same ground they do on the
    // OSM tiles. A token is what switches it on, so the shape is checked with
    // one supplied rather than compiled in.
    const styles = 'https://api.mapbox.com/styles/v1/mapbox/';
    const tiles = '/tiles/256/{z}/{x}/{y}?access_token=pk.test';
    expect(
      mapboxBasemapUrl(dark: false, token: 'pk.test'),
      '${styles}navigation-day-v1$tiles',
    );
    expect(
      mapboxBasemapUrl(dark: true, token: 'pk.test'),
      '${styles}navigation-night-v1$tiles',
    );
  });

  test('CARTO uses Voyager by day and Dark Matter by night', () {
    expect(
      cartoBasemapUrl(dark: false, token: ''),
      'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
    );
    expect(
      cartoBasemapUrl(dark: true, token: ''),
      'https://basemaps.cartocdn.com/rastertiles/dark_all/{z}/{x}/{y}.png',
    );
    expect(
      cartoBasemapUrl(dark: false, token: 'test-token'),
      'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png?key=test-token',
    );
    expect(
      cartoBasemapUrl(dark: true, token: 'test-token'),
      'https://basemaps.cartocdn.com/rastertiles/dark_all/{z}/{x}/{y}.png?key=test-token',
    );
  });

  test('CARTO dark place labels use a keyed transparent label overlay', () {
    expect(
      cartoDarkLabelsUrl(token: ''),
      'https://basemaps.cartocdn.com/rastertiles/dark_only_labels/{z}/{x}/{y}.png',
    );
    expect(
      cartoDarkLabelsUrl(token: 'test-token'),
      'https://basemaps.cartocdn.com/rastertiles/dark_only_labels/{z}/{x}/{y}.png?key=test-token',
    );
  });

  test('CARTO is first with or without a configured key', () {
    for (final token in ['', 'test-token']) {
      for (final dark in [false, true]) {
        final url = cartoBasemapUrl(dark: dark, token: token);
        final style = dark ? 'dark_all' : 'voyager';
        expect(
          url,
          'https://basemaps.cartocdn.com/rastertiles/$style/{z}/{x}/{y}.png'
          '${token.isEmpty ? '' : '?key=$token'}',
        );
        expect(
          mapTileSourceSequenceKey(dark: dark, cartoToken: token),
          startsWith('${dark ? 'dark' : 'light'}\u001F$url\u001F'),
        );
        expect(cartoBasemapTokenConfigured(token: token), token.isNotEmpty);
      }
    }
  });

  test('a failed map tile advances to the next basemap provider', () {
    expect(
      shouldAdvanceMapTileSource(failedSourceIndex: 0, sourceCount: 5),
      isTrue,
    );
    expect(
      shouldAdvanceMapTileSource(failedSourceIndex: 4, sourceCount: 5),
      isFalse,
    );
  });

  testWidgets('Commuter route is black in light and blue in dark mode', (
    WidgetTester tester,
  ) async {
    const points = [LatLng(14.6, 121.0), LatLng(14.61, 121.01)];
    late Polyline lightMainRoute;
    late Polyline lightPreviewRoute;
    late Polyline darkMainRoute;
    late Polyline darkPreviewRoute;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.light),
        home: Builder(
          builder: (context) {
            lightMainRoute = commuterRoutePolyline(context, points);
            lightPreviewRoute = commuterRoutePolyline(context, points);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpWidget(
      Theme(
        data: ThemeData(brightness: Brightness.dark),
        child: Builder(
          builder: (context) {
            darkMainRoute = commuterRoutePolyline(context, points);
            darkPreviewRoute = commuterRoutePolyline(context, points);
            return const SizedBox();
          },
        ),
      ),
    );
    for (final route in [lightMainRoute, lightPreviewRoute]) {
      expect(route.strokeWidth, 2.4);
      expect(route.color, const Color(0xFF111111));
      expect(route.borderStrokeWidth, 1.0);
      expect(route.borderColor, Colors.white);
    }
    for (final route in [darkMainRoute, darkPreviewRoute]) {
      expect(route.strokeWidth, 2.2);
      expect(route.color, const Color(0xFF3478F6));
      expect(route.borderStrokeWidth, 0.6);
      expect(route.borderColor, const Color(0xFF111820));
    }
    expect(
      shouldDrawCommuterRouteUnderlay(dark: true, commuter: true),
      isFalse,
    );
    expect(
      shouldDrawCommuterRouteUnderlay(dark: false, commuter: true),
      isTrue,
    );
    expect(
      shouldDrawCommuterRouteUnderlay(dark: true, commuter: false),
      isTrue,
    );
  });

  testWidgets('dark commuter You marker is white and centered with dark ink', (
    WidgetTester tester,
  ) async {
    const point = LatLng(14.6, 121.0);
    final marker = commuterYouMapMarker(point: point, dark: true);
    expect(marker.point, point);
    expect(marker.width, 44);
    expect(marker.height, 44);
    expect(marker.alignment, Alignment.center);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Center(child: marker.child)),
      ),
    );
    final markerTarget = find.byKey(const ValueKey('commuter-you-marker'));
    expect(tester.getSize(markerTarget), const Size(44, 44));
    final artwork = find.byKey(const ValueKey('commuter-you-marker-artwork'));
    expect(tester.getSize(artwork), const Size(28, 28));
    final container = tester.widget<Container>(artwork);
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.color, Colors.white);
    expect(decoration.border!.top.color, const Color(0xFF26313C));
    final semantics = tester.widget<Semantics>(
      find.ancestor(of: artwork, matching: find.byType(Semantics)).first,
    );
    expect(semantics.properties.label, 'You');
    expect(semantics.properties.image, isTrue);
    expect(tester.getCenter(artwork), tester.getCenter(markerTarget));
    expect(
      tester
          .widget<Icon>(find.byKey(const ValueKey('commuter-you-marker-glyph')))
          .color,
      const Color(0xFF1C2732),
    );
    final lightMarker = commuterYouMapMarker(point: point, dark: false);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.light),
        home: Scaffold(body: Center(child: lightMarker.child)),
      ),
    );
    final lightArtwork = tester.widget<Container>(
      find.byKey(const ValueKey('commuter-you-marker-artwork')),
    );
    expect(
      (lightArtwork.decoration! as BoxDecoration).color,
      const Color(0xFF171A1F),
    );
    expect(
      tester
          .widget<Icon>(find.byKey(const ValueKey('commuter-you-marker-glyph')))
          .color,
      Colors.white,
    );
  });

  testWidgets('Rider self marker reuses the commuter location pin', (
    WidgetTester tester,
  ) async {
    const point = LatLng(14.6, 121);
    final marker = commuterYouMapMarker(
      point: point,
      dark: true,
      semanticLabel: 'Your location',
      semanticKey: const ValueKey('rider-self-location-marker'),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.dark),
        home: Scaffold(body: Center(child: marker.child)),
      ),
    );

    final markerTarget = find.byKey(
      const ValueKey('rider-self-location-marker'),
    );
    expect(tester.getSize(markerTarget), const Size(44, 44));
    final artwork = tester.widget<Container>(
      find.byKey(const ValueKey('commuter-you-marker-artwork')),
    );
    final decoration = artwork.decoration! as BoxDecoration;
    expect(decoration.color, Colors.white);
    final semantics = tester.widget<Semantics>(
      find.ancestor(of: markerTarget, matching: find.byType(Semantics)).first,
    );
    expect(semantics.properties.label, 'Your location');
  });

  testWidgets('Commuter drop-off marker keeps its light theme styling', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              key: ValueKey('commuter-dropoff-hit-area'),
              width: commuterDropoffHitSize,
              height: commuterDropoffHitSize,
              child: Center(
                child: CommuterDropoffMarker(
                  key: ValueKey('commuter-dropoff-marker-artwork'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final hitArea = find.byKey(const ValueKey('commuter-dropoff-hit-area'));
    expect(hitArea, findsOneWidget);
    expect(tester.getSize(hitArea), const Size(44, 44));

    final marker = find.byKey(
      const ValueKey('commuter-dropoff-marker-artwork'),
    );
    expect(marker, findsOneWidget);
    expect(tester.getSize(marker), const Size(28, 28));
    expect(
      tester.getRect(marker).center,
      tester.getRect(hitArea).center,
      reason: 'The 28px visual stays centered inside the 44px recognizer so the coordinate anchor does not shift.',
    );
    final container = tester.widget<Container>(
      find.descendant(of: marker, matching: find.byType(Container)),
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.color, Colors.black);
    expect(decoration.shape, BoxShape.circle);

    final glyph = find.byKey(const ValueKey('commuter-dropoff-location-glyph'));
    expect(glyph, findsOneWidget);
    final icon = tester.widget<Icon>(glyph);
    expect(icon.icon, Icons.location_on_rounded);
    expect(icon.color, Colors.white);
  });

  testWidgets('dark Commuter drop-off marker is white with dark pin', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.dark),
        home: const Scaffold(body: Center(child: CommuterDropoffMarker())),
      ),
    );

    final container = tester.widget<Container>(
      find.descendant(
        of: find.byType(CommuterDropoffMarker),
        matching: find.byType(Container),
      ),
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.color, Colors.white);
    expect(decoration.border!.top.color, const Color(0xFF26313C));
    expect(
      tester
          .widget<Icon>(
            find.byKey(const ValueKey('commuter-dropoff-location-glyph')),
          )
          .color,
      const Color(0xFF1C2732),
    );
  });

  test(
    'theme provider sequence reset keeps the first styled source active',
    () {
      final lightSequence = mapTileSourceSequenceKey(dark: false);
      final darkSequence = mapTileSourceSequenceKey(dark: true);

      expect(
        resetMapTileSourceIndexForSequence(
          sequenceKey: darkSequence,
          previousSequenceKey: lightSequence,
          currentIndex: 2,
        ),
        0,
      );
      expect(
        resetMapTileSourceIndexForSequence(
          sequenceKey: darkSequence,
          previousSequenceKey: darkSequence,
          currentIndex: 2,
        ),
        2,
      );
    },
  );

  testWidgets('scheduled Commuter ride activates only at pickup time', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var rideAccepted = false;
    var rideStatus = 'Scheduled';
    const scheduledPickupAt = '2099-05-21T12:30:00.000Z';
    var historyReads = 0;
    final client = MockClient((request) async {
      if (request.url.host == 'router.project-osrm.org') {
        return http.Response(
          jsonEncode({
            'routes': [
              {
                'distance': 2500,
                'duration': 600,
                'geometry': {
                  'coordinates': [
                    [121.01, 14.61],
                    [121.05, 14.65],
                  ],
                },
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => () {
          historyReads++;
          return jsonEncode({
            'rides': rideAccepted
                ? [
                    {
                      'id': 87,
                      'status': rideStatus,
                      'scheduled_pickup_at': scheduledPickupAt,
                      'commuter_id': 42,
                      'rider_id': 7,
                    },
                  ]
                : <Map<String, dynamic>>[],
          });
        }(),
        '/rides/details.php' => jsonEncode({
          'ride': {
            'id': 87,
            'status': rideStatus,
            'scheduled_pickup_at': scheduledPickupAt,
            'pickup_latitude': 14.61,
            'pickup_longitude': 121.01,
            'pickup_label': 'Cebu IT Park',
            'destination_latitude': 14.65,
            'destination_longitude': 121.05,
            'destination_label': 'SM Cebu',
            'rider_first_name': 'Jane',
            'rider_last_name': 'Rider',
            'vehicle_type': 'Motorcycle',
            'make': 'Honda',
            'model': 'Click',
            'color': 'Black',
            'plate_number': 'ABC 123',
          },
        }),
        '/rides/assigned-location.php' =>
          '{"location":{"latitude":14.62,"longitude":121.02}}',
        '/rides/requests.php' => '{"requests":[]}',
        '/commuters/nearby-riders.php' => '{"riders":[]}',
        '/riders/update-location.php' => '{"ok":true}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":"0","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/rides/details.php' ||
        '/rides/assigned-location.php' ||
        '/rides/requests.php' ||
        '/commuters/nearby-riders.php' ||
        '/riders/update-location.php' ||
        '/notifications.php' ||
        '/points/me.php' ||
        '/topup/mine.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);
    _mockDeviceLocation(tester, latitude: 14.61, longitude: 121.01);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: _MemoryAppStorage(),
          initialTab: 2, // _kNavHome
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settleRequest(tester);
    await settle(tester);

    expect(find.byType(FlutterMap), findsOneWidget);
    expect(
      find.byKey(const ValueKey('commuter-active-trip-sheet')),
      findsNothing,
    );
    expect(historyReads, 1);

    rideAccepted = true;
    await tester.tap(find.byTooltip('Menu'));
    await settle(tester);
    await tester.tap(find.text('Refresh'));
    await settleRequest(tester);

    expect(historyReads, 2);
    expect(
      find.byKey(const ValueKey('commuter-active-trip-sheet')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('overview-scheduled-ride-87')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('overview-scheduled-ride-pickup-time')),
      findsOneWidget,
    );
    expect(find.text('Rider is on the way'), findsNothing);

    rideStatus = 'Accepted';
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    final sheet = find.byKey(const ValueKey('commuter-active-trip-sheet'));
    expect(sheet, findsOneWidget);
    expect(historyReads, greaterThanOrEqualTo(3));
    expect(find.text('Rider is on the way').hitTestable(), findsOneWidget);
    expect(
      find.byKey(const ValueKey('overview-scheduled-ride-87')),
      findsNothing,
    );
    final stageRect = tester.getRect(
      find.byKey(const ValueKey('commuter-active-trip-stage')),
    );
    final mapRect = tester.getRect(find.byType(FlutterMap));
    final activeSheetRect = tester.getRect(sheet);
    expect(mapRect.height / stageRect.height, closeTo(0.65, 0.01));
    expect(activeSheetRect.height / stageRect.height, closeTo(0.35, 0.01));

    rideStatus = 'Arriving';
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.text('Rider is nearby').hitTestable(), findsOneWidget);
    expect(tester.getRect(sheet), activeSheetRect);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancelling a scheduled Commuter ride returns Home', (
    WidgetTester tester,
  ) async {
    Map<String, dynamic>? statusBody;
    var cancelled = false;
    final client = MockClient((request) async {
      if (request.url.path == '/rides/status.php') {
        statusBody = jsonDecode(request.body) as Map<String, dynamic>;
        cancelled = true;
        return http.Response(
          '{"ride_id":55,"status":"Cancelled"}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final response = switch (request.url.path) {
        '/rides/history.php' => jsonEncode({
          'rides': [
            {
              'id': 55,
              'status': cancelled ? 'Cancelled' : 'Scheduled',
              'scheduled_pickup_at': '2099-05-21T12:30:00.000Z',
              'cancelled_at': cancelled
                  ? DateTime.now().toUtc().toIso8601String()
                  : null,
              'commuter_id': 42,
              'rider_id': 7,
              'pickup_label': 'Home pickup',
              'destination_label': 'IT Park',
              'rider_first_name': 'Jane',
              'rider_last_name': 'Rider',
            },
          ],
        }),
        '/rides/requests.php' => '{"requests":[]}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":"0","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        _ => '{"error":"Unexpected test request."}',
      };
      final statusCode = switch (request.url.path) {
        '/rides/history.php' ||
        '/rides/requests.php' ||
        '/notifications.php' ||
        '/points/me.php' ||
        '/topup/mine.php' => 200,
        _ => 404,
      };
      return http.Response(
        response,
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    api.restoreToken('test-token');
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterDashboard(
          api: api,
          storage: _MemoryAppStorage(),
          initialTab: 5,
          user: const {
            'id': 42,
            'first_name': 'Test',
            'last_name': 'Commuter',
            'email': 'commuter@example.com',
            'role': 'CLB',
          },
          onSignedOut: () async {},
        ),
      ),
    );
    await settleRequest(tester);
    await settle(tester);

    expect(find.byKey(const ValueKey('role-overview-page')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('overview-scheduled-ride-55')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('overview-cancel-scheduled-ride-55')),
    );
    await settle(tester);
    expect(find.text('Cancel this ride?'), findsOneWidget);
    await tester.tap(find.text('Cancel ride').last);
    await settleRequest(tester);

    expect(statusBody?['status'], 'Cancelled');
    expect(find.byKey(const ValueKey('role-overview-page')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('overview-scheduled-ride-55')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'restored Commuter active trip remains fixed and preserves tracking actions',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var cancelCalls = 0;
      String? copiedTripStatus;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copiedTripStatus =
                  (call.arguments as Map<dynamic, dynamic>)['text'] as String?;
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final client = MockClient((request) async {
        if (request.url.host == 'router.project-osrm.org') {
          return http.Response(
            jsonEncode({
              'routes': [
                {
                  'distance': 2500,
                  'duration': 600,
                  'geometry': {
                    'coordinates': [
                      [121.01, 14.61],
                      [121.05, 14.65],
                    ],
                  },
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path == '/rides/status.php') {
          cancelCalls++;
          return http.Response(
            '{"ok":true}',
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        final response = switch (request.url.path) {
          '/rides/history.php' => '{"rides":[{"id":55,"status":"In Progress","commuter_id":42,"rider_id":7}]}',
          '/rides/details.php' => '{"ride":{"id":55,"status":"In Progress","pickup_latitude":14.61,"pickup_longitude":121.01,"pickup_label":"Cebu IT Park","destination_latitude":14.65,"destination_longitude":121.05,"destination_label":"SM Cebu","rider_first_name":"Jane","rider_last_name":"Rider","vehicle_type":"Motorcycle","make":"Honda","model":"Click","color":"Black","plate_number":"ABC 123"}}',
          '/rides/assigned-location.php' =>
            '{"location":{"latitude":14.62,"longitude":121.02}}',
          '/rides/requests.php' => '{"requests":[]}',
          '/commuters/nearby-riders.php' => '{"riders":[]}',
          '/riders/update-location.php' => '{"ok":true}',
          '/notifications.php' => '{"notifications":[]}',
          '/points/me.php' => '{"balance":"0","transactions":[]}',
          '/topup/mine.php' => '{"requests":[]}',
          _ => '{"error":"Unexpected test request."}',
        };
        final statusCode = switch (request.url.path) {
          '/rides/history.php' ||
          '/rides/details.php' ||
          '/rides/assigned-location.php' ||
          '/rides/requests.php' ||
          '/commuters/nearby-riders.php' ||
          '/riders/update-location.php' ||
          '/notifications.php' ||
          '/points/me.php' ||
          '/topup/mine.php' => 200,
          _ => 404,
        };
        return http.Response(
          response,
          statusCode,
          headers: {'content-type': 'application/json'},
        );
      });
      final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
      api.restoreToken('test-token');
      addTearDown(api.close);
      _mockDeviceLocation(tester, latitude: 14.61, longitude: 121.01);

      await tester.pumpWidget(
        MaterialApp(
          theme: appThemeFor(Brightness.light),
          home: CommuterDashboard(
            api: api,
            storage: _MemoryAppStorage(),
            user: const {
              'id': 42,
              'first_name': 'Test',
              'last_name': 'Commuter',
              'email': 'commuter@example.com',
              'role': 'CLB',
            },
            onSignedOut: () async {},
          ),
        ),
      );
      await settle(tester);

      expect(find.text('Track on map'), findsOneWidget);
      await tester.tap(find.text('Track on map'));
      await settle(tester);

      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.byKey(const ValueKey('commuter-main-map')), findsOneWidget);
      expect(find.byKey(const ValueKey('sheet-grabber')), findsNothing);
      final mapRect = tester.getRect(find.byType(FlutterMap));
      final stageRect = tester.getRect(
        find.byKey(const ValueKey('commuter-active-trip-stage')),
      );
      final tripSheetRect = tester.getRect(
        find.byKey(const ValueKey('commuter-active-trip-sheet')),
      );
      expect(mapRect.height / stageRect.height, closeTo(0.65, 0.01));
      expect(tripSheetRect.height / stageRect.height, closeTo(0.35, 0.01));
      expect(tripSheetRect.top, greaterThan(mapRect.top + 100));
      expect(tripSheetRect.top, lessThanOrEqualTo(mapRect.bottom + 1));
      expect(
        find.byKey(const ValueKey('commuter-active-trip-sheet')),
        findsOneWidget,
      );
      final activeSheet = tester.widget<Container>(
        find.byKey(const ValueKey('commuter-active-trip-sheet')),
      );
      final sheetDecoration = activeSheet.decoration! as BoxDecoration;
      final sheetRadius = sheetDecoration.borderRadius! as BorderRadius;
      expect(sheetRadius.topLeft.x, 24);
      expect(sheetRadius.topRight.x, 24);
      expect(
        find.byKey(const ValueKey('commuter-active-trip-recenter')),
        findsOneWidget,
      );
      expect(find.byTooltip('Center on my location'), findsOneWidget);
      expect(find.text('Set a destination'), findsNothing);
      expect(find.text('Current ride'), findsNothing);
      expect(find.text('Rider ETA'), findsNothing);
      expect(find.text('Cancel ride'), findsOneWidget);
      final cancelButton = find.byKey(
        const ValueKey('commuter-active-trip-cancel'),
      );
      final shareButton = find.byKey(
        const ValueKey('commuter-share-trip-status'),
      );
      final safetyButton = find.byKey(const ValueKey('commuter-trip-safety'));
      expect(
        tester.getTopLeft(cancelButton).dy,
        greaterThan(tester.getBottomRight(safetyButton).dy - 1),
      );
      expect(
        tester.getTopLeft(cancelButton).dx,
        greaterThan(tester.getRect(shareButton).width),
      );
      expect(tester.getRect(cancelButton).height, 48);
      expect(
        find.byKey(const ValueKey('commuter-trip-progress-card')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('commuter-trip-step-progress')),
        findsOneWidget,
      );
      expect(find.text('Almost there'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('commuter-active-trip-destination')),
        findsOneWidget,
      );
      expect(find.text('SM Cebu'), findsOneWidget);
      expect(find.text("You've arrived"), findsNothing);
      expect(find.text('Share trip status').hitTestable(), findsOneWidget);
      expect(find.text('Safety').hitTestable(), findsOneWidget);
      final callButton = tester.widget<IconButton>(
        find.byKey(const ValueKey('commuter-trip-call')),
      );
      expect(callButton.onPressed, isNull);
      expect(
        tester.getSize(find.byKey(const ValueKey('commuter-trip-call'))),
        const Size(44, 44),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('commuter-trip-chat'))),
        const Size(44, 44),
      );

      final activeSheetFinder = find.byKey(
        const ValueKey('commuter-active-trip-sheet'),
      );
      final activeSheetRect = tester.getRect(activeSheetFinder);
      await tester.drag(activeSheetFinder, const Offset(0, -180));
      await settle(tester);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(tester.getRect(activeSheetFinder), activeSheetRect);
      expect(find.byKey(const ValueKey('sheet-grabber')), findsNothing);
      expect(
        find.byKey(const ValueKey('commuter-active-trip-recenter')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('commuter-trip-headline')));
      await settle(tester);
      expect(tester.getRect(activeSheetFinder), activeSheetRect);
      expect(find.text('Jane Rider'), findsOneWidget);
      expect(find.text('Cebu IT Park'), findsOneWidget);
      expect(find.text('SM Cebu'), findsOneWidget);
      expect(find.byKey(const ValueKey('commuter-trip-chat')), findsOneWidget);

      final activeSheetScroll = find
          .descendant(
            of: find.byKey(const ValueKey('commuter-active-trip-sheet')),
            matching: find.byType(Scrollable),
          )
          .first;
            tester.getRect(cancelButton).width,
            greaterThan(tester.getRect(shareButton).width),
          of: find.byKey(const ValueKey('commuter-active-trip-sheet')),
          matching: find.byType(Scrollable),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Profile'));
      await settle(tester);
      await tester.tap(find.byTooltip('Home'));
      await settle(tester);
      await tester.tap(find.text('Track on map'));
      await settle(tester);
      final restoredMapRect = tester.getRect(find.byType(FlutterMap));
      final restoredStageRect = tester.getRect(
        find.byKey(const ValueKey('commuter-active-trip-stage')),
      );
      final restoredSheetRect = tester.getRect(
        find.byKey(const ValueKey('commuter-active-trip-sheet')),
      );
      expect(
        restoredMapRect.height / restoredStageRect.height,
        closeTo(0.65, 0.01),
      );
      expect(
        restoredSheetRect.height / restoredStageRect.height,
        closeTo(0.35, 0.01),
      );
      expect(restoredSheetRect.top, greaterThan(restoredMapRect.top + 100));
      expect(
        restoredSheetRect.top,
        lessThanOrEqualTo(restoredMapRect.bottom + 1),
      );
      expect(
        tester.state<ScrollableState>(activeSheetScroll).position.pixels,
        0,
      );
      expect(find.text('Almost there').hitTestable(), findsOneWidget);
      expect(
        tester
            .getTopLeft(
              find.byKey(const ValueKey('commuter-trip-progress-card')),
            )
            .dy,
        lessThan(
          tester
                  .getTopLeft(
                    find.byKey(const ValueKey('commuter-active-trip-sheet')),
                  )
                  .dy +
              110,
        ),
      );

      final shareTrip = find.byKey(
        const ValueKey('commuter-share-trip-status'),
      );
      final activeScrollPosition = tester
          .state<ScrollableState>(activeSheetScroll)
          .position;
      expect(activeScrollPosition.maxScrollExtent, greaterThan(0));
      expect(shareTrip.hitTestable(), findsOneWidget);
      expect(
        find.byKey(const ValueKey('commuter-trip-safety')).hitTestable(),
        findsOneWidget,
      );
      await tester.drag(activeSheetScroll, const Offset(0, -120));
      await settle(tester);
      await tester.ensureVisible(
        find.byKey(const ValueKey('commuter-active-trip-cancel')),
      );
      await settle(tester);
      expect(
        find.byKey(const ValueKey('commuter-active-trip-cancel')).hitTestable(),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('commuter-active-trip-cancel')),
      );
      await settle(tester);
      expect(find.text('Cancel this ride?'), findsOneWidget);
      await tester.tap(find.text('Keep ride'));
      await settle(tester);
      expect(cancelCalls, 0);

      await tester.tap(shareTrip);
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(copiedTripStatus, contains('Ride #55'));
      expect(copiedTripStatus, contains('Cebu IT Park'));
      expect(copiedTripStatus, contains('SM Cebu'));

      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
      final safety = find.byKey(const ValueKey('commuter-trip-safety'));
      await tester.tap(safety);
      await tester.pumpAndSettle();
      expect(find.text('Ride safety'), findsOneWidget);
      expect(find.text('Call emergency services (911)'), findsOneWidget);
      Navigator.of(tester.element(find.text('Ride safety'))).pop();
      await settle(tester);
      tester.view.physicalSize = const Size(320, 540);
      await tester.pumpAndSettle();
      expect(find.text('Almost there').hitTestable(), findsOneWidget);
      expect(find.text('Jane Rider').hitTestable(), findsOneWidget);
      expect(find.text('Cebu IT Park').hitTestable(), findsOneWidget);
      expect(find.text('SM Cebu').hitTestable(), findsOneWidget);
      expect(find.text('Share trip status').hitTestable(), findsOneWidget);
      expect(find.text('Safety').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test('map attribution follows the active provider', () {
    expect(
      mapAttributionForUrl(
        'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
      ),
      '© CARTO · © OpenStreetMap contributors',
    );
    expect(
      mapAttributionForUrl(
        'https://api.mapbox.com/styles/v1/mapbox/navigation-night-v1',
      ),
      '© Mapbox · © OpenStreetMap contributors',
    );
    expect(
      mapAttributionForUrl('https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
      '© OpenStreetMap contributors',
    );
  });

  testWidgets('Commuter pickup marker keeps its light theme styling', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: CommuterPickupMarker())),
      ),
    );

    final marker = find.byKey(
      const ValueKey('commuter-pickup-location-marker-artwork'),
    );
    expect(marker, findsOneWidget);
    final artwork = tester.widget<Container>(marker);
    expect((artwork.decoration! as BoxDecoration).color, Colors.black);
    expect(
      tester
          .widget<Icon>(
            find.byKey(const ValueKey('commuter-pickup-location-glyph')),
          )
          .icon,
      Icons.location_on_rounded,
    );
    expect(
      tester
          .widget<Icon>(
            find.byKey(const ValueKey('commuter-pickup-location-glyph')),
          )
          .color,
      Colors.white,
    );
  });

  testWidgets('dark Commuter pickup marker is white with dark pin', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.dark),
        home: const Scaffold(body: Center(child: CommuterPickupMarker())),
      ),
    );

    final artwork = tester.widget<Container>(
      find.byKey(const ValueKey('commuter-pickup-location-marker-artwork')),
    );
    final decoration = artwork.decoration! as BoxDecoration;
    expect(decoration.color, Colors.white);
    expect(decoration.border!.top.color, const Color(0xFF26313C));
    expect(
      tester
          .widget<Icon>(
            find.byKey(const ValueKey('commuter-pickup-location-glyph')),
          )
          .color,
      const Color(0xFF1C2732),
    );
  });
}

/// Answers the location plugin with one fixed reading, so a dashboard can be
/// tested the way it runs with a live position. Both sources the app races —
/// `getCurrentPosition` and the position stream — hand back the same fix, the
/// way a device that has not moved does.
void _mockDeviceLocation(
  WidgetTester tester, {
  required double latitude,
  required double longitude,
  double accuracy = 5.0,
  double heading = 0.0,
}) {
  final position = <String, dynamic>{
    'latitude': latitude,
    'longitude': longitude,
    'accuracy': accuracy,
    'altitude': 0.0,
    'heading': heading,
    'heading_accuracy': 0.0,
    'speed': 0.0,
    'speed_accuracy': 0.0,
    'timestamp': DateTime.now().millisecondsSinceEpoch,
  };
  const methods = MethodChannel('flutter.baseflow.com/geolocator');
  const updates = EventChannel('flutter.baseflow.com/geolocator_updates');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(methods, (call) async {
    return switch (call.method) {
      'isLocationServiceEnabled' => true,
      // 2 is LocationPermission.whileInUse.
      'checkPermission' || 'requestPermission' => 2,
      'getCurrentPosition' => position,
      _ => null,
    };
  });
  messenger.setMockStreamHandler(
    updates,
    MockStreamHandler.inline(
      // The reading is offered and then the mock goes quiet, the way a device
      // holds a fix it has not improved on.
      onListen: (arguments, events) => events.success(position),
    ),
  );
  addTearDown(() {
    messenger.setMockMethodCallHandler(methods, null);
    messenger.setMockStreamHandler(updates, null);
  });
}

class _MemoryAppStorage implements AppStorage {
  final Map<String, String> values = {};
  final Map<String, String> persistentValues = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }

  @override
  Future<String?> readPersistent(String key) async => persistentValues[key];

  @override
  Future<void> writePersistent(String key, String value) async {
    persistentValues[key] = value;
  }
}

class _TestTickerProvider implements TickerProvider {
  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);
}
