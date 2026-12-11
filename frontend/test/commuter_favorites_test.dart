import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/api_client.dart';
import 'package:frontend/main.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _MemoryAppStorage implements AppStorage {
  final Map<String, String> _values = {};

  @override
  Future<void> delete(String key) async => _values.remove(key);

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<String?> readPersistent(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> writePersistent(String key, String value) async =>
      _values[key] = value;
}

class _LastRouteObserver extends NavigatorObserver {
  var pushCount = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushCount++;
    super.didPush(route, previousRoute);
  }
}

class _CommuterRegistrationHarness extends StatefulWidget {
  const _CommuterRegistrationHarness({
    required this.api,
    required this.storage,
    required this.user,
  });

  final IbsRideApi api;
  final AppStorage storage;
  final Map<String, dynamic> user;

  @override
  State<_CommuterRegistrationHarness> createState() =>
      _CommuterRegistrationHarnessState();
}

class _CommuterRegistrationHarnessState
    extends State<_CommuterRegistrationHarness> {
  Map<String, dynamic>? _applicant;

  void _closeRegistration() => setState(() => _applicant = null);

  @override
  Widget build(BuildContext context) {
    final applicant = _applicant;
    if (applicant != null) {
      return RiderApplicationForm(
        key: const ValueKey('rider-registration-screen'),
        api: widget.api,
        user: applicant,
        onBack: _closeRegistration,
        onSubmitted: _closeRegistration,
      );
    }
    return CommuterDashboard(
      api: widget.api,
      storage: widget.storage,
      user: widget.user,
      onSignedOut: () async {},
      onRiderRegistrationRequested: (user) {
        setState(() => _applicant = user);
      },
    );
  }
}

Finder _registrationTextField(String key) =>
    find.byKey(ValueKey('rider-application-$key'));

void main() {
  test('rider photo validation accepts JPEG, PNG, and WebP signatures', () {
    expect(
      isSupportedRiderPhotoBytes(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0x00])),
      isTrue,
    );
    expect(
      isSupportedRiderPhotoBytes(
        Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
      ),
      isTrue,
    );
    expect(
      isSupportedRiderPhotoBytes(
        Uint8List.fromList([
          0x52,
          0x49,
          0x46,
          0x46,
          0x00,
          0x00,
          0x00,
          0x00,
          0x57,
          0x45,
          0x42,
          0x50,
        ]),
      ),
      isTrue,
    );
    expect(
      isSupportedRiderPhotoBytes(Uint8List.fromList([0x47, 0x49, 0x46])),
      isFalse,
    );
    expect(
      isSupportedRiderPhotoBytes(
        Uint8List.fromList([0x3C, 0x3F, 0x70, 0x68, 0x70]),
      ),
      isFalse,
    );
    expect(riderVehiclePhotoMaxBytes, 3 * 1024 * 1024);
  });

  testWidgets('commuter account switch reveals a draggable Rider circle', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(452, 686);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final routeObserver = _LastRouteObserver();
    final client = MockClient((request) async {
      final body = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[],"summary":{"total_count":0,"completed_count":0,"cancelled_count":0}}',
        '/rides/requests.php' => '{"requests":[]}',
        '/points/me.php' => '{"balance":"0.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        '/commuter/saved-places.php' => '{"places":[]}',
        '/conversations.php' => '{"conversations":[]}',
        '/riders/registration.php' => '{"application":null}',
        '/riders/registration-options.php' =>
          '{"vehicle_types":["Motorcycle","Car/Taxi"]}',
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
        navigatorObservers: [routeObserver],
        home: _CommuterRegistrationHarness(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 42,
            'first_name': 'Test',
            'middle_name': 'Middle',
            'last_name': 'Commuter',
            'birthdate': '1990-01-15',
            'address': '123 Main Street',
            'phone': '09171234567',
            'role': 'CLB',
          },
        ),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    final walletCard = find.byKey(const ValueKey('commuter-wallet-card'));
    expect(walletCard, findsOneWidget);
    expect(
      find.descendant(of: walletCard, matching: find.text('₱0.00')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: walletCard,
        matching: find.byKey(const ValueKey('commuter-wallet-passenger')),
      ),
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
    expect(
      find.byKey(const ValueKey('commuter-wallet-card-highlighted')),
      findsNothing,
    );
    await tester.tap(find.byTooltip('Switch account'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('account-switch-role-circle')),
        matching: find.text('R'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Switch account'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('account-switch-role-circle')),
      findsNothing,
    );
    await tester.tap(find.byTooltip('Switch account'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('account-switch-role-circle')),
        matching: find.text('R'),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .getCenter(find.byKey(const ValueKey('account-switch-drag-source')))
          .dy,
      greaterThan(
        tester
            .getCenter(find.byKey(const ValueKey('account-switch-role-circle')))
            .dy,
      ),
    );
    final pushCountBeforeSwitch = routeObserver.pushCount;
    final switchIcon = find.byIcon(Icons.account_circle_rounded);
    final stationaryIconCenter = tester.getCenter(switchIcon);
    final roleTarget = find.byKey(const ValueKey('account-switch-role-circle'));
    final initialTargetWidth = tester.getSize(roleTarget).width;
    final drag = await tester.startGesture(
      tester.getCenter(
        find.byKey(const ValueKey('account-switch-drag-handle')),
      ),
    );
    await drag.moveBy(const Offset(0, -20));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('account-switch-drag-trace')),
      findsOneWidget,
    );
    expect(switchIcon, findsOneWidget);
    expect(tester.getCenter(switchIcon), stationaryIconCenter);
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.getSize(roleTarget).width, greaterThan(initialTargetWidth));
    await drag.moveBy(const Offset(0, -66));
    await drag.up();
    await tester.pumpAndSettle();
    expect(find.text('Apply to become a Rider'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('rider-registration-page')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('rider-registration-screen')),
      findsOneWidget,
    );
    expect(routeObserver.pushCount, pushCountBeforeSwitch);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Submit for Approval'), findsNothing);
    expect(
      find.byKey(const ValueKey('rider-registration-stepper')),
      findsOneWidget,
    );
    expect(
      find.text(
        'Authorized Personnel must approve your details before Rider access is enabled.',
      ),
      findsOneWidget,
    );
    expect(find.text('Test Middle Commuter'), findsOneWidget);
    final profileAgeField = find.byKey(const ValueKey('rider-application-age'));
    expect(
      tester.widget<TextFormField>(profileAgeField).controller!.text,
      isNotEmpty,
    );
    final addressField = find.byKey(
      const ValueKey('rider-application-address'),
    );
    final ageField = find.byKey(const ValueKey('rider-application-age'));
    final mobileField = find.byKey(
      const ValueKey('rider-application-mobile-number'),
    );
    expect(
      tester.widget<TextFormField>(addressField).controller!.text,
      '123 Main Street',
    );
    expect(
      tester.widget<TextFormField>(mobileField).controller!.text,
      '09171234567',
    );
    expect(
      tester
          .widget<EditableText>(
            find.descendant(
              of: addressField,
              matching: find.byType(EditableText),
            ),
          )
          .readOnly,
      isFalse,
    );
    expect(
      tester
          .widget<EditableText>(
            find.descendant(
              of: mobileField,
              matching: find.byType(EditableText),
            ),
          )
          .readOnly,
      isFalse,
    );
    expect(
      find.byKey(const ValueKey('rider-profile-Full name')),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
    final introMessage = tester.widget<Container>(
      find.byKey(const ValueKey('rider-registration-intro-message')),
    );
    expect(introMessage.padding, const EdgeInsets.all(20));
    final addressPadding = tester.widget<Padding>(
      find.ancestor(of: addressField, matching: find.byType(Padding)).first,
    );
    expect(addressPadding.padding, const EdgeInsets.only(bottom: 16));
    await tester.enterText(addressField, '45 New Address Road');
    expect(
      tester.widget<TextFormField>(addressField).controller!.text,
      '45 New Address Road',
    );
    await tester.ensureVisible(mobileField);
    await tester.enterText(mobileField, '09981234567');
    expect(
      tester.widget<TextFormField>(mobileField).controller!.text,
      '09981234567',
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Vehicle details'), findsWidgets);
    final vehicleType = find.byKey(
      const ValueKey('rider-vehicle-type-dropdown'),
    );
    await tester.tap(vehicleType);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Motorcycle').last);
    await tester.pumpAndSettle();
    await tester.enterText(_registrationTextField('vehicle-brand'), 'Honda');
    await tester.enterText(_registrationTextField('vehicle-model'), 'Click');
    await tester.enterText(_registrationTextField('year-model'), '2022');
    await tester.enterText(_registrationTextField('plate-number'), 'ABC1234');
    for (final dateKey in [
      'registration_valid_until',
      'drivers_license_valid_until',
      'franchise_valid_until',
    ]) {
      final dateField = _registrationTextField(dateKey);
      await tester.ensureVisible(dateField);
      await tester.pumpAndSettle();
      await tester.tap(dateField);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }
    await tester.enterText(
      _registrationTextField('license-number'),
      'N01-23-456789',
    );
    await tester.enterText(
      _registrationTextField('drivers_license_valid_until'),
      '2027-01-01',
    );
    await tester.enterText(
      _registrationTextField('franchise-number'),
      'FR-12345',
    );
    await tester.enterText(
      _registrationTextField('franchise_valid_until'),
      '2027-01-01',
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Service details'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Passenger count'),
      240,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('rider-registration-form-list')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      ),
    );
    expect(find.text('Passenger count'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byTooltip('Add Front photo'),
      240,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('rider-registration-form-list')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      ),
    );
    expect(find.text('Front'), findsOneWidget);
    expect(find.text('Sides'), findsNWidgets(2));
    expect(find.text('Left side'), findsNothing);
    expect(find.text('Right side'), findsNothing);
    for (final side in ['front', 'left']) {
      expect(find.byKey(ValueKey('rider-photo-$side')), findsOneWidget);
      expect(find.byKey(ValueKey('rider-photo-icon-$side')), findsOneWidget);
      expect(
        tester.getCenter(find.byKey(ValueKey('rider-photo-icon-$side'))).dx,
        tester.getCenter(find.byKey(ValueKey('rider-photo-$side'))).dx,
      );
    }
    final frontCameraCenter = tester.getCenter(
      find.byKey(const ValueKey('rider-photo-icon-front')),
    );
    final leftCameraCenter = tester.getCenter(
      find.byKey(const ValueKey('rider-photo-icon-left')),
    );
    expect(frontCameraCenter.dx, lessThan(leftCameraCenter.dx));
    expect(frontCameraCenter.dy, leftCameraCenter.dy);
    expect(find.text('Back'), findsNWidgets(2));
    expect(find.text('Sides'), findsNWidgets(2));
    for (final side in ['right', 'back']) {
      expect(find.byKey(ValueKey('rider-photo-$side')), findsOneWidget);
      expect(find.byKey(ValueKey('rider-photo-icon-$side')), findsOneWidget);
      expect(
        tester.getCenter(find.byKey(ValueKey('rider-photo-icon-$side'))).dx,
        tester.getCenter(find.byKey(ValueKey('rider-photo-$side'))).dx,
      );
    }
    final rightCameraCenter = tester.getCenter(
      find.byKey(const ValueKey('rider-photo-icon-right')),
    );
    final backCameraCenter = tester.getCenter(
      find.byKey(const ValueKey('rider-photo-icon-back')),
    );
    expect(rightCameraCenter.dx, frontCameraCenter.dx);
    expect(backCameraCenter.dx, leftCameraCenter.dx);
    expect(rightCameraCenter.dy, backCameraCenter.dy);
    expect(
      find.byKey(const ValueKey('account-switch-role-circle')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('rider-registration-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rider-registration-page')), findsNothing);
    expect(find.text('Book Ride'), findsOneWidget);
  });

  testWidgets(
    'edited address and mobile are sent with the Rider application only',
    (WidgetTester tester) async {
      final submittedRequests = <http.Request>[];
      Map<String, dynamic>? submission;
      var submissionStatus = 422;
      final client = MockClient((request) async {
        if (request.url.path == '/riders/registration-options.php') {
          return http.Response(
            '{"vehicle_types":["Motorcycle"]}',
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        submittedRequests.add(request);
        submission = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          submissionStatus == 200 ? '{}' : '{"error":"Submission rejected."}',
          submissionStatus,
          headers: {'content-type': 'application/json'},
        );
      });
      final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
      api.restoreToken('test-token');
      addTearDown(api.close);
      final profile = <String, dynamic>{
        'first_name': 'Test',
        'middle_name': 'Middle',
        'last_name': 'Commuter',
        'birthdate': '1990-01-15',
        'address': '123 Main Street',
        'phone': '09171234567',
      };
      var submitted = false;
      final pngBytes = Uint8List.fromList([
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
      ]);

      await tester.pumpWidget(
        MaterialApp(
          theme: appThemeFor(Brightness.light),
          home: RiderApplicationForm(
            api: api,
            user: profile,
            onBack: () {},
            onSubmitted: () => submitted = true,
            photoPicker: (_) async => pngBytes,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final formList = find.byKey(
        const ValueKey('rider-registration-form-list'),
      );
      final formScrollable = find.descendant(
        of: formList,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );

      Future<void> reveal(Finder target) async {
        if (target.evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            target,
            240,
            scrollable: formScrollable,
          );
        } else {
          await tester.ensureVisible(target);
        }
        await tester.pumpAndSettle();
      }

      final addressField = find.byKey(
        const ValueKey('rider-application-address'),
      );
      final ageField = find.byKey(const ValueKey('rider-application-age'));
      final mobileField = find.byKey(
        const ValueKey('rider-application-mobile-number'),
      );
      expect(
        tester.widget<TextFormField>(addressField).controller!.text,
        '123 Main Street',
      );
      expect(
        tester.widget<TextFormField>(mobileField).controller!.text,
        '09171234567',
      );
      expect(
        tester.widget<TextFormField>(ageField).controller!.text,
        isNotEmpty,
      );
      await tester.enterText(addressField, '45 New Address Road');
      await reveal(ageField);
      await tester.pumpAndSettle();
      await tester.enterText(ageField, '36');
      await reveal(mobileField);
      await tester.enterText(mobileField, '09981234567');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      Future<void> enterField(String key, String value) async {
        final field = _registrationTextField(key);
        await reveal(field);
        await tester.enterText(field, value);
      }

      Future<void> chooseDate(String key) async {
        final field = _registrationTextField(key);
        await reveal(field);
        await tester.tap(field);
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
      }

      final vehicleType = find.byKey(
        const ValueKey('rider-vehicle-type-dropdown'),
      );
      await reveal(vehicleType);
      await tester.tap(vehicleType);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Motorcycle').last);
      await tester.pumpAndSettle();

      await enterField('vehicle-brand', 'Honda');
      await enterField('vehicle-model', 'Click');
      await enterField('year-model', '2022');
      await enterField('plate-number', 'ABC1234');
      await chooseDate('registration_valid_until');
      await enterField('license-number', 'N01-23-456789');
      await chooseDate('drivers_license_valid_until');
      await enterField('franchise-number', 'FR-12345');
      await chooseDate('franchise_valid_until');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      final primaryService = find.byKey(
        const ValueKey('rider-primary-service-dropdown'),
      );
      await reveal(primaryService);
      await tester.tap(primaryService);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Motor Taxi').last);
      await tester.pumpAndSettle();

      for (final side in ['front', 'left', 'right', 'back']) {
        final photoButton = find.byKey(ValueKey('rider-photo-$side'));
        await reveal(photoButton);
        await tester.tap(photoButton);
        await tester.pumpAndSettle();
      }

      await tester.ensureVisible(find.text('Submit for Approval'));
      await tester.tap(find.text('Submit for Approval'));
      await tester.pumpAndSettle();

      expect(find.text('Submission rejected.'), findsOneWidget);
      expect(find.text('Rider Application Submitted!'), findsNothing);
      expect(submitted, isFalse);

      submissionStatus = 200;
      await tester.ensureVisible(find.text('Submit for Approval'));
      await tester.tap(find.text('Submit for Approval'));
      await tester.pumpAndSettle();

      expect(find.text('Rider Application Submitted!'), findsOneWidget);
      expect(
        find.text('Submitted successfully. NAV will review your details.'),
        findsOneWidget,
      );
      expect(submitted, isFalse);
      await tester.tap(
        find.byKey(const ValueKey('rider-application-status-done')),
      );
      await tester.pumpAndSettle();
      expect(submitted, isTrue);
      expect(submittedRequests, hasLength(2));
      expect(submittedRequests.last.url.path, '/riders/registration.php');
      expect(submission?['application_address'], '45 New Address Road');
      expect(submission?['application_age'], 36);
      expect(submission?['application_phone'], '09981234567');
      expect(profile['address'], '123 Main Street');
      expect(profile['phone'], '09171234567');
    },
  );

  testWidgets('missing contact details start empty with editable hints', (
    WidgetTester tester,
  ) async {
    final client = MockClient((request) async {
      return http.Response(
        '{"vehicle_types":["Motorcycle"]}',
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
        home: RiderApplicationForm(
          api: api,
          user: const {},
          onBack: () {},
          onSubmitted: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey('rider-application-address')),
          )
          .controller!
          .text,
      isEmpty,
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey('rider-application-mobile-number')),
          )
          .controller!
          .text,
      isEmpty,
    );
    expect(find.text('Enter your address'), findsOneWidget);
    expect(find.text('Enter your mobile number'), findsOneWidget);
    expect(
      find.text('Prefilled from your birthdate when available.'),
      findsOneWidget,
    );
    final ageField = find.byKey(const ValueKey('rider-application-age'));
    expect(tester.widget<TextFormField>(ageField).controller!.text, isEmpty);
    final mobileField = find.byKey(
      const ValueKey('rider-application-mobile-number'),
    );
    await tester.enterText(mobileField, '123456789012');
    expect(
      tester.widget<TextFormField>(mobileField).controller!.text,
      '12345678901',
    );
    expect(find.textContaining('/255'), findsNothing);
    expect(find.textContaining('/32'), findsNothing);
    expect(find.textContaining('/11'), findsNothing);
  });

  testWidgets(
    'rider age is prefilled, editable, and missing birthdate starts empty',
    (WidgetTester tester) async {
      final client = MockClient((request) async {
        return http.Response(
          '{"vehicle_types":["Motorcycle"]}',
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
          home: RiderApplicationForm(
            key: const ValueKey('age-valid-profile'),
            api: api,
            user: const {'birthdate': '1990-01-15'},
            onBack: () {},
            onSubmitted: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final ageField = find.byKey(const ValueKey('rider-application-age'));
      final initialAge = tester
          .widget<TextFormField>(ageField)
          .controller!
          .text;
      expect(initialAge, isNotEmpty);
      await tester.enterText(ageField, '42');
      expect(tester.widget<TextFormField>(ageField).controller!.text, '42');

      await tester.pumpWidget(
        MaterialApp(
          theme: appThemeFor(Brightness.light),
          home: RiderApplicationForm(
            key: const ValueKey('age-invalid-profile'),
            api: api,
            user: const {'birthdate': 'invalid'},
            onBack: () {},
            onSubmitted: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final missingBirthAge = find.byKey(
        const ValueKey('rider-application-age'),
      );
      expect(
        tester.widget<TextFormField>(missingBirthAge).controller!.text,
        isEmpty,
      );
      expect(
        find.text('Prefilled from your birthdate when available.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'rider mobile accepts exactly 11 digits and rejects invalid lengths',
    (WidgetTester tester) async {
      final client = MockClient((request) async {
        return http.Response(
          '{"vehicle_types":["Motorcycle"]}',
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
          home: RiderApplicationForm(
            api: api,
            user: const {},
            onBack: () {},
            onSubmitted: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final mobileField = find.byKey(
        const ValueKey('rider-application-mobile-number'),
      );
      await tester.enterText(mobileField, '0917123456');
      var field = tester.widget<TextFormField>(mobileField);
      expect(field.controller!.text, '0917123456');
      expect(
        field.validator!('0917123456'),
        'Mobile number must be exactly 11 digits.',
      );

      await tester.enterText(mobileField, '09171234567');
      field = tester.widget<TextFormField>(mobileField);
      expect(field.controller!.text, '09171234567');
      expect(field.validator!('09171234567'), isNull);

      await tester.enterText(mobileField, '091712345678');
      field = tester.widget<TextFormField>(mobileField);
      expect(field.controller!.text, '09171234567');
      expect(field.controller!.text.length, 11);

      await tester.enterText(mobileField, '09171A23456');
      field = tester.widget<TextFormField>(mobileField);
      expect(field.controller!.text, '0917123456');
      expect(
        field.validator!(field.controller!.text),
        'Mobile number must be exactly 11 digits.',
      );

      expect(find.textContaining('/255'), findsNothing);
      expect(find.textContaining('/32'), findsNothing);
      expect(find.textContaining('/11'), findsNothing);
      expect(find.textContaining('/3'), findsNothing);
    },
  );

  testWidgets(
    'rider registration stepper advances, preserves values, and blocks invalid steps',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final pngBytes = Uint8List.fromList([
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
      ]);
      final client = MockClient((request) async {
        if (request.url.path == '/riders/registration-options.php') {
          return http.Response(
            '{"vehicle_types":["Motorcycle"]}',
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          '{}',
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
          home: RiderApplicationForm(
            api: api,
            user: const {},
            onBack: () {},
            onSubmitted: () {},
            photoPicker: (_) async => pngBytes,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final formList = find.byKey(
        const ValueKey('rider-registration-form-list'),
      );
      final formScrollable = find.descendant(
        of: formList,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );

      Future<void> reveal(Finder target) async {
        if (target.evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            target,
            240,
            scrollable: formScrollable,
          );
        } else {
          await tester.ensureVisible(target);
        }
        await tester.pumpAndSettle();
      }

      Future<void> enterField(String key, String value) async {
        final field = _registrationTextField(key);
        await reveal(field);
        await tester.enterText(field, value);
      }

      Future<void> chooseDate(String key) async {
        final field = _registrationTextField(key);
        await reveal(field);
        await tester.tap(field);
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
      }

      expect(
        find.byKey(const ValueKey('rider-registration-stepper')),
        findsOneWidget,
      );
      expect(find.text('Personal information'), findsWidgets);
      expect(
        find.byKey(const ValueKey('rider-registration-progress-percent')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('rider-registration-progress-bar')),
        findsNothing,
      );

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('rider-vehicle-type-dropdown')),
        findsNothing,
      );
      expect(find.text('This field is required.'), findsOneWidget);
      expect(
        find.text('Mobile number must be exactly 11 digits.'),
        findsOneWidget,
      );

      tester.view.physicalSize = const Size(768, 1024);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(375, 812);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await enterField('address', '123 Main Street');
      await enterField('age', '35');
      await enterField('mobile-number', '09171234567');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Vehicle details'), findsWidgets);

      final vehicleType = find.byKey(
        const ValueKey('rider-vehicle-type-dropdown'),
      );
      await reveal(vehicleType);
      await tester.tap(vehicleType);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Motorcycle').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('rider-primary-service-dropdown')),
        findsNothing,
      );

      await enterField('vehicle-brand', 'Honda');
      await enterField('vehicle-model', 'Click');
      await enterField('year-model', '2022');
      await enterField('plate-number', 'ABC1234');
      await chooseDate('registration_valid_until');
      await enterField('license-number', 'N01-23-456789');
      await chooseDate('drivers_license_valid_until');
      await enterField('franchise-number', 'FR-12345');
      await chooseDate('franchise_valid_until');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      final primaryService = find.byKey(
        const ValueKey('rider-primary-service-dropdown'),
      );
      await reveal(primaryService);
      await tester.tap(primaryService);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Motor Taxi').last);
      await tester.pumpAndSettle();

      for (final side in ['front', 'left', 'right', 'back']) {
        final photoButton = find.byKey(ValueKey('rider-photo-$side'));
        await reveal(photoButton);
        await tester.tap(photoButton);
        await tester.pumpAndSettle();
      }

      expect(find.text('Submit for Approval'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('rider-registration-back-step')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Vehicle details'), findsWidgets);

      expect(
        tester
            .widget<TextFormField>(
              find.byKey(const ValueKey('rider-application-vehicle-brand')),
            )
            .controller!
            .text,
        'Honda',
      );
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Service details'), findsWidgets);
      for (final side in ['front', 'left', 'right', 'back']) {
        expect(
          find.byKey(ValueKey('rider-photo-selected-$side')),
          findsOneWidget,
        );
      }

      await tester.tap(find.byKey(const ValueKey('rider-registration-step-0')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('rider-registration-step-2')));
      await tester.pumpAndSettle();
      expect(find.text('Personal information'), findsWidgets);
      expect(find.text('Service details'), findsNothing);
      expect(
        tester
            .widget<TextFormField>(
              find.byKey(const ValueKey('rider-application-address')),
            )
            .controller!
            .text,
        '123 Main Street',
      );
    },
  );

  testWidgets('rider vehicle types stay blank and disabled when unavailable', (
    WidgetTester tester,
  ) async {
    final client = MockClient((request) async {
      final body = switch (request.url.path) {
        '/rides/history.php' => '{"rides":[],"summary":{"total_count":0,"completed_count":0,"cancelled_count":0}}',
        '/rides/requests.php' => '{"requests":[]}',
        '/points/me.php' => '{"balance":"0.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        '/commuter/saved-places.php' => '{"places":[]}',
        '/conversations.php' => '{"conversations":[]}',
        '/riders/registration.php' => '{"application":null}',
        '/riders/registration-options.php' => '{"vehicle_types":[]}',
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
        home: _CommuterRegistrationHarness(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 42,
            'first_name': 'Test',
            'middle_name': 'Middle',
            'last_name': 'Commuter',
            'birthdate': '1990-01-15',
            'address': '123 Main Street',
            'phone': '09171234567',
            'role': 'CLB',
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Switch account'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.tap(find.byTooltip('Switch account'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Switch account'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.drag(
      find.byKey(const ValueKey('account-switch-drag-handle')),
      const Offset(0, -86),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('rider-application-address')),
      '123 Main Street',
    );
    await tester.enterText(
      find.byKey(const ValueKey('rider-application-age')),
      '35',
    );
    await tester.enterText(
      find.byKey(const ValueKey('rider-application-mobile-number')),
      '09171234567',
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('rider-vehicle-type-dropdown')),
      findsOneWidget,
    );
  });

  testWidgets(
    'pending Commuter application shows approval dialog without switching roles',
    (WidgetTester tester) async {
      var switchRequests = 0;
      final client = MockClient((request) async {
        if (request.url.path == '/account/switch-role.php') switchRequests++;
        final body = switch (request.url.path) {
          '/rides/history.php' => '{"rides":[],"summary":{"total_count":0,"completed_count":0,"cancelled_count":0}}',
          '/rides/requests.php' => '{"requests":[]}',
          '/points/me.php' => '{"balance":"0.00","transactions":[]}',
          '/topup/mine.php' => '{"requests":[]}',
          '/commuter/saved-places.php' => '{"places":[]}',
          '/conversations.php' => '{"conversations":[]}',
          '/riders/registration.php' => '{"application":{"status":"Pending"}}',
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
          home: _CommuterRegistrationHarness(
            api: api,
            storage: _MemoryAppStorage(),
            user: const {
              'id': 42,
              'first_name': 'Test',
              'last_name': 'Commuter',
              'role': 'CLB',
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Switch account'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.drag(
        find.byKey(const ValueKey('account-switch-drag-handle')),
        const Offset(0, -86),
      );
      await tester.pumpAndSettle();

      expect(find.text('Approval Pending'), findsOneWidget);
      expect(
        find.text('Your Rider application is awaiting NAV approval.'),
        findsOneWidget,
      );
      expect(switchRequests, 0);
      expect(find.byType(RiderDashboard), findsNothing);
      await tester.tap(
        find.byKey(const ValueKey('rider-application-status-done')),
      );
      await tester.pumpAndSettle();
      expect(switchRequests, 0);
      expect(find.byType(CommuterDashboard), findsOneWidget);
    },
  );

  testWidgets(
    'approved account switch opens Rider dashboard instead of blank page',
    (WidgetTester tester) async {
      final commuter = <String, dynamic>{
        'id': 42,
        'first_name': 'Test',
        'last_name': 'Commuter',
        'role': 'CLB',
        'available_roles': ['CLB', 'CLP'],
      };
      final rider = <String, dynamic>{
        ...commuter,
        'role': 'CLP',
        'rider_registration_status': 'Approved',
        'rider_approval': {'approved': true},
      };
      var switchedUser = commuter;
      var switchRequests = 0;
      final storage = _MemoryAppStorage();
      final client = MockClient((request) async {
        if (request.url.path == '/account/switch-role.php') {
          switchRequests++;
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final role = body['role'];
          final switched = role == 'CLP' ? rider : commuter;
          return http.Response(
            '{"user":${jsonEncode(switched)}}',
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        final body = switch (request.url.path) {
          '/rides/history.php' => '{"rides":[],"summary":{"total_count":0,"completed_count":0,"cancelled_count":0}}',
          '/rides/requests.php' => '{"requests":[]}',
          '/points/me.php' => '{"balance":"0.00","transactions":[]}',
          '/topup/mine.php' => '{"requests":[]}',
          '/commuter/saved-places.php' => '{"places":[]}',
          '/conversations.php' => '{"conversations":[]}',
          '/riders/registration.php' when request.method == 'GET' =>
            '{"application":{"status":"Approved"}}',
          '/account/switch-role.php' => '{"user":${jsonEncode(rider)}}',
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
          home: StatefulBuilder(
            builder: (context, setState) {
              final user = switchedUser;
              final onRoleChanged = (Map<String, dynamic> updatedUser) async {
                setState(() => switchedUser = updatedUser);
              };
              return user['role'] == 'CLP'
                  ? RiderDashboard(
                      api: api,
                      storage: storage,
                      user: user,
                      onSignedOut: () async {},
                      onRoleChanged: onRoleChanged,
                    )
                  : CommuterDashboard(
                      api: api,
                      storage: storage,
                      user: user,
                      onSignedOut: () async {},
                      onRoleChanged: onRoleChanged,
                    );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Switch account'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.drag(
        find.byKey(const ValueKey('account-switch-drag-handle')),
        const Offset(0, -86),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rider Application Approved!'), findsOneWidget);
      expect(
        find.text('Your Rider application has been approved.'),
        findsOneWidget,
      );
      expect(switchRequests, 0);
      expect(find.byType(RiderDashboard), findsNothing);
      await tester.tap(
        find.byKey(const ValueKey('rider-application-status-done')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Go Online'), findsWidgets);
      expect(find.byType(RiderDashboard), findsOneWidget);
      expect(switchRequests, 1);

      await tester.tap(find.byTooltip('Switch account'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.drag(
        find.byKey(const ValueKey('account-switch-drag-handle')),
        const Offset(0, -86),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CommuterDashboard), findsOneWidget);
      await tester.tap(find.byTooltip('Switch account'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.drag(
        find.byKey(const ValueKey('account-switch-drag-handle')),
        const Offset(0, -86),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rider Application Approved!'), findsNothing);
      expect(find.byType(RiderDashboard), findsOneWidget);
      expect(switchRequests, 3);
    },
  );

  testWidgets(
    'Commuter registration switch delegates to the app root without pushing a route',
    (WidgetTester tester) async {
      Map<String, dynamic>? requestedUser;
      final routeObserver = _LastRouteObserver();
      final client = MockClient((request) async {
        final body = switch (request.url.path) {
          '/rides/history.php' => '{"rides":[],"summary":{"total_count":0,"completed_count":0,"cancelled_count":0}}',
          '/rides/requests.php' => '{"requests":[]}',
          '/points/me.php' => '{"balance":"0.00","transactions":[]}',
          '/topup/mine.php' => '{"requests":[]}',
          '/commuter/saved-places.php' => '{"places":[]}',
          '/conversations.php' => '{"conversations":[]}',
          '/riders/registration.php' => '{"application":null}',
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
          navigatorObservers: [routeObserver],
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
            onRiderRegistrationRequested: (user) => requestedUser = user,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Switch account'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      final routeCount = routeObserver.pushCount;
      await tester.drag(
        find.byKey(const ValueKey('account-switch-drag-handle')),
        const Offset(0, -86),
      );
      await tester.pumpAndSettle();

      expect(requestedUser?['id'], 42);
      expect(requestedUser?['role'], 'CLB');
      expect(routeObserver.pushCount, routeCount);
      expect(
        find.byKey(const ValueKey('rider-registration-page')),
        findsNothing,
      );
    },
  );

  testWidgets('Commuter switch renders registration from the real app root', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(452, 686);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final storage = _MemoryAppStorage()
      .._values['ibs-session-token'] = 'test-token';
    final client = MockClient((request) async {
      final body = switch (request.url.path) {
        '/auth/me.php' => '{"user":{"id":42,"email":"test@example.com","role":"CLB","available_roles":["CLB"],"first_name":"Test","last_name":"Commuter","birthdate":"1990-01-15","address":"123 Main Street","phone":"09171234567"}}',
        '/rides/history.php' => '{"rides":[],"summary":{"total_count":0,"completed_count":0,"cancelled_count":0}}',
        '/rides/requests.php' => '{"requests":[]}',
        '/notifications.php' => '{"notifications":[]}',
        '/points/me.php' => '{"balance":"0.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        '/commuter/saved-places.php' => '{"places":[]}',
        '/conversations.php' => '{"conversations":[]}',
        '/riders/registration.php' => '{"application":null}',
        '/riders/registration-options.php' =>
          '{"vehicle_types":["Motorcycle","Car/Taxi"]}',
        _ => '{}',
      };
      return http.Response(
        body,
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);

    await tester.pumpWidget(IbsRidesApp(storage: storage, api: api));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.byTooltip('Switch account'), findsOneWidget);
    await tester.tap(find.byTooltip('Switch account'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.drag(
      find.byKey(const ValueKey('account-switch-drag-handle')),
      const Offset(0, -86),
    );
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(
      find.byKey(const ValueKey('rider-registration-screen')),
      findsOneWidget,
    );
    expect(find.text('Apply to become a Rider'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Submit for Approval'), findsNothing);
    expect(find.text('Test Commuter'), findsOneWidget);
    expect(find.text('123 Main Street'), findsOneWidget);
    expect(find.text('09171234567'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Back to dashboard'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      find.byKey(const ValueKey('rider-registration-screen')),
      findsNothing,
    );
    expect(find.byTooltip('Switch account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'successful role switches show a persistent animated dashboard notice',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(452, 686);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final commuter = <String, dynamic>{
        'id': 42,
        'first_name': 'Test',
        'last_name': 'Commuter',
        'role': 'CLB',
        'available_roles': ['CLB', 'CLP'],
      };
      final rider = <String, dynamic>{
        ...commuter,
        'role': 'CLP',
        'rider_registration_status': 'Approved',
        'rider_approval': {'approved': true},
      };
      final storage = _MemoryAppStorage()
        .._values['ibs-session-token'] = 'test-token'
        .._values['ibs-theme-mode'] = 'light';
      var failNextSwitch = false;
      var switchRequests = 0;
      final client = MockClient((request) async {
        if (request.url.path == '/account/switch-role.php') {
          switchRequests++;
          if (failNextSwitch) {
            failNextSwitch = false;
            return http.Response(
              '{"message":"Switch failed"}',
              503,
              headers: {'content-type': 'application/json'},
            );
          }
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final switched = body['role'] == 'CLP' ? rider : commuter;
          return http.Response(
            '{"user":${jsonEncode(switched)}}',
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        final body = switch (request.url.path) {
          '/auth/me.php' => '{"user":${jsonEncode(commuter)}}',
          '/rides/history.php' => '{"rides":[],"summary":{"total_count":0,"completed_count":0,"cancelled_count":0}}',
          '/rides/requests.php' => '{"requests":[]}',
          '/notifications.php' => '{"notifications":[]}',
          '/points/me.php' => '{"balance":"0.00","transactions":[]}',
          '/topup/mine.php' => '{"requests":[]}',
          '/commuter/saved-places.php' => '{"places":[]}',
          '/conversations.php' => '{"conversations":[]}',
          '/riders/registration.php' => '{"application":{"status":"Approved"}}',
          _ => '{}',
        };
        return http.Response(
          body,
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final api = IbsRideApi(baseUrl: 'https://test.example', client: client);

      Future<void> switchAccount(WidgetTester tester) async {
        await tester.tap(find.byTooltip('Switch account'));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.drag(
          find.byKey(const ValueKey('account-switch-drag-handle')),
          const Offset(0, -86),
        );
        await tester.pumpAndSettle();
      }

      void expectNotice(String role, Brightness brightness) {
        expect(find.text('Now signed in as a $role'), findsOneWidget);
        expect(find.text('ACCOUNT SWITCHED'), findsOneWidget);
        expect(find.text('ACTIVE'), findsOneWidget);
        final expectedTone = role == 'Rider'
            ? brightness == Brightness.dark
                  ? const Color(0xFF70DDA0)
                  : const Color(0xFF126B42)
            : brightness == Brightness.dark
            ? const Color(0xFF5C9DFF)
            : const Color(0xFF1D63D8);
        expect(
          tester.widget<Text>(find.text('ACCOUNT SWITCHED')).style?.color,
          expectedTone,
        );
        expect(
          tester.widget<Text>(find.text('ACTIVE')).style?.color,
          expectedTone,
        );
      }

      await tester.pumpWidget(IbsRidesApp(storage: storage, api: api));
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byType(CommuterDashboard), findsOneWidget);

      await switchAccount(tester);
      expect(find.text('Rider Application Approved!'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('rider-application-status-done')),
      );
      await tester.pump();
      expect(find.byType(RiderDashboard), findsOneWidget);
      expectNotice('Rider', Brightness.light);
      expect(find.byKey(const ValueKey('role-switch-banner')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      final bannerOpacity = tester.widget<Opacity>(
        find.descendant(
          of: find.byKey(const ValueKey('role-switch-banner')),
          matching: find.byType(Opacity),
        ),
      );
      expect(bannerOpacity.opacity, greaterThan(0));
      expect(bannerOpacity.opacity, lessThan(1));
      await tester.pumpAndSettle();

      tester.view.physicalSize = const Size(320, 686);
      await tester.pump();
      expectNotice('Rider', Brightness.light);
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(452, 686);
      await tester.pump();

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.text('Now signed in as a Rider'), findsNothing);

      failNextSwitch = true;
      await switchAccount(tester);
      expect(find.byType(RiderDashboard), findsOneWidget);
      expect(find.text('Now signed in as a Passenger'), findsNothing);
      expect(switchRequests, 2);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await switchAccount(tester);
      expect(find.byType(CommuterDashboard), findsOneWidget);
      expectNotice('Passenger', Brightness.light);
      tester.view.physicalSize = const Size(320, 686);
      await tester.pump();
      expectNotice('Passenger', Brightness.light);
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(452, 686);
      await tester.pump();
      expect(switchRequests, 3);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await switchAccount(tester);
      expect(find.text('Rider Application Approved!'), findsNothing);
      expect(find.byType(RiderDashboard), findsOneWidget);
      expectNotice('Rider', Brightness.light);
      expect(switchRequests, 4);
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      storage._values['ibs-theme-mode'] = 'dark';
      await tester.pumpWidget(IbsRidesApp(storage: storage, api: api));
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(
        Theme.of(tester.element(find.byType(CommuterDashboard))).brightness,
        Brightness.dark,
      );

      await switchAccount(tester);
      expect(find.byType(RiderDashboard), findsOneWidget);
      tester.view.physicalSize = const Size(320, 686);
      await tester.pump();
      expectNotice('Rider', Brightness.dark);
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(452, 686);
      await tester.pump();

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await switchAccount(tester);
      expect(find.byType(CommuterDashboard), findsOneWidget);
      tester.view.physicalSize = const Size(320, 686);
      await tester.pump();
      expectNotice('Passenger', Brightness.dark);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('overview replaces Delivery with Rent and opens Favorites', (
    WidgetTester tester,
  ) async {
    var conversationReads = 0;
    final client = MockClient((request) async {
      final path = request.url.path;
      if (path == '/conversations.php') conversationReads++;
      final body = switch (path) {
        '/rides/history.php' => '{"rides":[],"summary":{"total_count":0,"completed_count":0,"cancelled_count":0}}',
        '/rides/requests.php' => '{"requests":[]}',
        '/points/me.php' => '{"balance":"0.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        '/commuter/saved-places.php' => '{"places":[]}',
        '/conversations.php' => '{"conversations":[{"id":1,"unread":3}]}',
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
        home: RoleHome(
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
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.text('Rent Service'), findsOneWidget);
    expect(find.text('Rent Service'), findsOneWidget);
    expect(find.text('Favorites'), findsNothing);
    expect(
      find.byKey(const ValueKey('commuter-favorites-service-card')),
      findsNothing,
    );
    expect(find.text('Delivery Service'), findsNothing);
    expect(find.byTooltip('Message'), findsOneWidget);
    expect(conversationReads, greaterThan(0));
    expect(find.text('3'), findsOneWidget);
    expect(find.byTooltip('Home'), findsOneWidget);
    expect(find.byTooltip('Load Balance'), findsOneWidget);
    expect(find.byTooltip('Favorites'), findsOneWidget);
    expect(find.byTooltip('Profile'), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_outline), findsOneWidget);

    await tester.tap(find.byTooltip('Switch account'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('account-switch-role-circle')),
        matching: find.text('R'),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .getCenter(find.byKey(const ValueKey('account-switch-drag-source')))
          .dy,
      greaterThan(
        tester
            .getCenter(find.byKey(const ValueKey('account-switch-role-circle')))
            .dy,
      ),
    );
    await tester.drag(
      find.byKey(const ValueKey('account-switch-drag-handle')),
      const Offset(0, -86),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('rider-registration-page')),
      findsOneWidget,
    );
    expect(find.text('Apply to become a Rider'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Submit for Approval'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rider-registration-page')), findsNothing);
    expect(find.text('Rent Service'), findsOneWidget);

    final messageNavRect = tester.getRect(find.byTooltip('Message'));
    final loadNavRect = tester.getRect(find.byTooltip('Load Balance'));
    final commuterHomeNavRect = tester.getRect(find.byTooltip('Home'));
    final favoritesNavRect = tester.getRect(find.byTooltip('Favorites'));
    final profileNavRect = tester.getRect(find.byTooltip('Profile'));
    expect(messageNavRect.center.dx, lessThan(commuterHomeNavRect.center.dx));
    expect(messageNavRect.center.dx, lessThan(loadNavRect.center.dx));
    expect(loadNavRect.center.dx, lessThan(commuterHomeNavRect.center.dx));
    expect(commuterHomeNavRect.center.dx, lessThan(favoritesNavRect.center.dx));
    expect(favoritesNavRect.center.dx, lessThan(profileNavRect.center.dx));

    await tester.tap(find.byTooltip('Message'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Conversations'), findsOneWidget);

    await tester.tap(find.byTooltip('Load Balance'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Load Balance'), findsNWidgets(2));
    expect(find.byKey(const ValueKey('commuter-wallet-card')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is RichText && widget.text.toPlainText() == 'A&C',
      ),
      findsOneWidget,
    );
    expect(find.text('ASSURANCES & COMMUNITIES'), findsOneWidget);
    expect(find.textContaining('Account Summary'), findsOneWidget);
    expect(find.text('Current load balance'), findsOneWidget);
    expect(find.byTooltip('Top up points'), findsOneWidget);
    await tester.tap(find.byTooltip('Home'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const ValueKey('commuter-favorites-page')), findsNothing);
    expect(
      find.byKey(const ValueKey('commuter-ride-service-card')),
      findsOneWidget,
    );

    expect(
      find.byKey(const ValueKey('commuter-ride-service-card')),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Book Ride'));
    await tester.pump();
    await tester.tap(find.text('Book Ride'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.text('Book Ride'), findsNothing);
    expect(find.byKey(const ValueKey('commuter-map-page')), findsOneWidget);
    expect(find.byTooltip('Message'), findsOneWidget);
    expect(find.byTooltip('Favorites'), findsOneWidget);

    await tester.tap(find.byTooltip('Home'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Rent Service'), findsOneWidget);

    await tester.tap(find.byTooltip('Profile'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Commuter profile'), findsOneWidget);

    await tester.tap(find.byTooltip('Favorites'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      find.byKey(const ValueKey('commuter-favorites-page')),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Home'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Rent Service'), findsOneWidget);

    await tester.tap(find.byTooltip('Favorites'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      find.byKey(const ValueKey('commuter-favorites-page')),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Home'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Rent Service'), findsOneWidget);

    await tester.tap(find.byTooltip('Favorites'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Saved locations'), findsOneWidget);
    expect(find.byIcon(Icons.bookmark), findsOneWidget);

    await tester.tap(find.byTooltip('Home'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      find.byKey(const ValueKey('commuter-ride-service-card')),
      findsOneWidget,
    );
  });

  testWidgets('rider bottom navigation offers Message instead of Favorites', (
    WidgetTester tester,
  ) async {
    String? switchedRole;
    final client = MockClient((request) async {
      final path = request.url.path;
      final body = switch (path) {
        '/rides/history.php' => '{"rides":[],"summary":{"total_count":0,"completed_count":0,"cancelled_count":0}}',
        '/rides/requests.php' => '{"requests":[]}',
        '/points/me.php' => '{"balance":"0.00","transactions":[]}',
        '/topup/mine.php' => '{"requests":[]}',
        '/conversations.php' => '{"conversations":[{"id":1,"unread":4}]}',
        '/account/switch-role.php' => '{"user":{"id":43,"email":"rider@example.com","role":"CLB","available_roles":["CLB","CLP"],"first_name":"Test","last_name":"Rider","rider_approval":{"approved":true}}}',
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
        home: RoleHome(
          api: api,
          storage: _MemoryAppStorage(),
          user: const {
            'id': 43,
            'first_name': 'Test',
            'last_name': 'Rider',
            'role': 'CLP',
            'available_roles': ['CLB', 'CLP'],
          },
          onSignedOut: () async {},
          onRoleChanged: (user) async {
            switchedRole = user['role'] as String?;
          },
        ),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.byTooltip('Message'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.byTooltip('Load'), findsOneWidget);
    expect(find.byTooltip('Favorites'), findsNothing);
    expect(find.byTooltip('Home'), findsOneWidget);
    expect(find.byTooltip('Profile'), findsOneWidget);
    expect(find.byKey(const ValueKey('commuter-wallet-rider')), findsOneWidget);

    await tester.tap(find.byTooltip('Switch account'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('account-switch-role-circle')),
        matching: find.text('P'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Switch account'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('account-switch-role-circle')),
      findsNothing,
    );
    await tester.tap(find.byTooltip('Switch account'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('account-switch-role-circle')),
        matching: find.text('P'),
      ),
      findsOneWidget,
    );
    await tester.drag(
      find.byKey(const ValueKey('account-switch-drag-handle')),
      const Offset(0, -86),
    );
    await tester.pumpAndSettle();
    expect(switchedRole, 'CLB');
    expect(
      find.byKey(const ValueKey('account-switch-role-circle')),
      findsNothing,
    );

    await tester.tap(find.byTooltip('Message'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Conversations'), findsOneWidget);
  });

  testWidgets('favorites shows independent Home animation and address', (
    WidgetTester tester,
  ) async {
    Map<String, dynamic>? routedPlace;
    Map<String, dynamic>? removedPlace;
    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.light),
        home: CommuterFavoritesPage(
          savedPlaces: const [
            {
              'name': 'Home',
              'label': '12 Quiet Street, Makati',
              'latitude': 14.55,
              'longitude': 121.02,
            },
            {
              'name': 'Work',
              'label': 'One Corporate Center',
              'latitude': 14.56,
              'longitude': 121.03,
            },
          ],
          homeDistanceMeters: 850,
          completedRides: const [
            {
              'status': 'Completed',
              'fare_amount': '45.00',
              'pickup_latitude': 14.55,
              'pickup_longitude': 121.02,
            },
            {
              'status': 'Completed',
              'fare_amount': '46.00',
              'destination_latitude': 14.55,
              'destination_longitude': 121.02,
            },
            {
              'status': 'Completed',
              'fare_amount': '48.00',
              'pickup_latitude': 14.55,
              'pickup_longitude': 121.02,
            },
            {
              'status': 'Completed',
              'fare_amount': '999.00',
              'pickup_latitude': 14.7,
              'pickup_longitude': 121.2,
            },
            {
              'status': 'Completed',
              'fare_amount': '60.00',
              'pickup_latitude': 14.56,
              'pickup_longitude': 121.03,
            },
          ],
          onBackToHome: () {},
          onRoute: (place) => routedPlace = place,
          onRemove: (place) async {
            removedPlace = place;
            return true;
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.byKey(const ValueKey('commuter-favorites-home-lottie')),
      findsOneWidget,
    );
    expect(find.text('Home'), findsWidgets);
    expect(find.text('12 Quiet Street, Makati'), findsOneWidget);
    expect(find.text('Work'), findsWidgets);
    expect(find.text('One Corporate Center'), findsOneWidget);
    expect(find.text('Route'), findsNWidgets(2));
    expect(find.text('Remove'), findsNWidgets(2));

    await tester.tap(
      find.byKey(const ValueKey('commuter-favorites-home-card')),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.byKey(const ValueKey('commuter-home-details-sheet')),
      findsOneWidget,
    );
    expect(find.text('Distance'), findsOneWidget);
    expect(find.text('850 m'), findsOneWidget);
    expect(find.text('Trips I have taken'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Average Fare'), findsOneWidget);
    expect(find.text('₱46.33'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(
      find.byKey(const ValueKey('commuter-favorites-stats-Work')),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Work'), findsWidgets);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('₱60.00'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(
      find.byKey(const ValueKey('commuter-favorites-route-Work')),
    );
    expect(routedPlace?['name'], 'Work');

    await tester.tap(
      find.byKey(const ValueKey('commuter-favorites-remove-Work')),
    );
    await tester.pump();
    expect(removedPlace?['name'], 'Work');
  });

  testWidgets('favorites shows a useful empty state and Home back action', (
    WidgetTester tester,
  ) async {
    var backCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: appThemeFor(Brightness.dark),
        home: CommuterFavoritesPage(
          savedPlaces: const [],
          onBackToHome: () => backCount++,
          onRoute: (_) {},
          onRemove: (_) async => true,
        ),
      ),
    );

    expect(find.text('No saved locations'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('commuter-favorites-empty-home')),
    );
    expect(backCount, 1);
  });
}
