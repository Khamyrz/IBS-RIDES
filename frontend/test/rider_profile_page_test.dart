import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

Map<String, dynamic> _details({
  List<Map<String, dynamic>> reviews = const [],
  String? plateNumber,
  int? ratingCount,
  String vehicleType = 'Car/Taxi',
}) => {
  'name': 'Jordan Reyes',
  'photo_path': null,
  'verified': true,
  'vehicle': _vehicleDetails(plateNumber, type: vehicleType),
  'total_rides': 128,
  'rating_average': 4.8,
  'rating_count': ratingCount ?? reviews.length,
  'reviews': reviews,
};

Map<String, dynamic> _vehicleDetails(
  String? plateNumber, {
  String type = 'Car/Taxi',
}) {
  final vehicle = <String, dynamic>{
    'make': 'Toyota',
    'model': 'Vios',
    'color': 'Silver',
    'type': type,
    'photo_path': null,
  };
  if (plateNumber != null) vehicle['plate_number'] = plateNumber;
  return vehicle;
}

Widget _profileHarness({
  List<Map<String, dynamic>> reviews = const [],
  String? plateNumber,
  int? ratingCount,
  String vehicleType = 'Car/Taxi',
  ValueChanged<bool>? onClosed,
}) => MaterialApp(
  theme: appThemeFor(Brightness.light),
  home: Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () async {
            final chosen = await Navigator.of(context).push<bool>(
              MaterialPageRoute<bool>(
                builder: (pageContext) => RiderProfilePage(
                  details: _details(
                    reviews: reviews,
                    plateNumber: plateNumber,
                    ratingCount: ratingCount,
                    vehicleType: vehicleType,
                  ),
                  photoUrl: (_) => null,
                  distanceLabel: '1.2 km',
                  positionLabel: '2 min ago',
                  pickupEtaLabel: '5 min',
                  tripDistanceLabel: '4.3 km',
                  dropoffEtaLabel: '12 min',
                  dropoffLabel: 'Central Station',
                  canChoose: true,
                  onCancel: () => Navigator.pop(pageContext),
                  onChoose: () => Navigator.pop(pageContext, true),
                  onMessage: () {},
                ),
              ),
            );
            onClosed?.call(chosen ?? false);
          },
          child: const Text('Open profile'),
        ),
      ),
    ),
  ),
);

Future<void> _openProfile(WidgetTester tester) async {
  await tester.tap(find.text('Open profile'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('close button returns to the map without choosing', (
    tester,
  ) async {
    bool? chosen;
    await tester.pumpWidget(
      _profileHarness(onClosed: (value) => chosen = value),
    );
    await _openProfile(tester);

    expect(find.byType(RiderProfilePage), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rider-profile-close')));
    await tester.pumpAndSettle();

    expect(find.text('Open profile'), findsOneWidget);
    expect(chosen, isFalse);
  });

  testWidgets('choose button returns the selection result', (tester) async {
    bool? chosen;
    await tester.pumpWidget(
      _profileHarness(onClosed: (value) => chosen = value),
    );
    await _openProfile(tester);

    await tester.tap(find.byKey(const ValueKey('rider-profile-choose')));
    await tester.pumpAndSettle();

    expect(chosen, isTrue);
    expect(find.text('Open profile'), findsOneWidget);
  });

  testWidgets('shows only available driver and vehicle details', (
    tester,
  ) async {
    await tester.pumpWidget(_profileHarness(ratingCount: 15));
    await _openProfile(tester);

    expect(find.text('Driver Details'), findsOneWidget);
    expect(find.text('Jordan Reyes'), findsOneWidget);
    expect(find.textContaining('Toyota Vios'), findsOneWidget);
    expect(find.text('Color: Silver'), findsOneWidget);
    expect(find.text('Plate not shared'), findsOneWidget);
    expect(find.text('128'), findsOneWidget);
    expect(find.text('Trips'), findsOneWidget);
    expect(find.text('4.8'), findsNWidgets(2));
    expect(find.text('About the Driver'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('rider-profile-verified-check')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('rider-profile-verified-badge')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('rider-profile-safety')), findsOneWidget);
    expect(find.text('Call'), findsNothing);
    expect(find.text('Chat'), findsNothing);
  });

  testWidgets('motorcycle profile is labeled Rider', (tester) async {
    await tester.pumpWidget(_profileHarness(vehicleType: 'Motorcycle'));
    await _openProfile(tester);

    expect(find.text('Rider Details'), findsOneWidget);
    expect(find.text('About the Rider'), findsOneWidget);
    expect(find.text('Driver Details'), findsNothing);
  });

  testWidgets('shows a plate only when supplied in driver details', (
    tester,
  ) async {
    await tester.pumpWidget(_profileHarness(plateNumber: 'TEST-123'));
    await _openProfile(tester);

    expect(find.text('Plate: TEST-123'), findsOneWidget);
    expect(find.text('Plate not shared'), findsNothing);
  });

  testWidgets('recent review content is shown with first-name attribution', (
    tester,
  ) async {
    await tester.pumpWidget(
      _profileHarness(
        reviews: [
          {
            'rating': 5,
            'comment': 'A careful driver and a smooth trip.',
            'created_at': '2026-11-12',
            'commuter_name': 'Maya',
            'commuter_photo_path': 'profiles/maya.jpg',
          },
        ],
      ),
    );
    await _openProfile(tester);
    await tester.ensureVisible(find.text('Recent reviews'));
    await tester.pumpAndSettle();

    expect(find.text('Recent reviews'), findsOneWidget);
    expect(find.text('Maya'), findsOneWidget);
    expect(find.text('12 Nov 2026'), findsOneWidget);
    expect(find.text('A careful driver and a smooth trip.'), findsOneWidget);
    expect(find.text('No written reviews yet'), findsNothing);
  });

  testWidgets('empty review list has an intentional empty state', (
    tester,
  ) async {
    await tester.pumpWidget(_profileHarness());
    await _openProfile(tester);
    await tester.ensureVisible(find.text('Recent reviews'));
    await tester.pumpAndSettle();

    expect(find.text('No written reviews yet'), findsOneWidget);
    expect(
      find.text('Be among the first commuters to share feedback.'),
      findsOneWidget,
    );
  });

  testWidgets('reviews advance with manual arrows', (tester) async {
    await tester.pumpWidget(
      _profileHarness(
        reviews: [
          {
            'rating': 5,
            'comment': 'First trip review.',
            'created_at': '2026-11-12',
            'commuter_name': 'Maya',
          },
          {
            'rating': 4,
            'comment': 'Second trip review.',
            'created_at': '2026-11-10',
            'commuter_name': 'Noah',
          },
        ],
      ),
    );
    await _openProfile(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('rider-review-next')));
    await tester.pumpAndSettle();

    expect(find.text('First trip review.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rider-review-next')));
    await tester.pumpAndSettle();

    expect(find.text('Second trip review.'), findsOneWidget);
    expect(find.text('Noah'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rider-review-previous')));
    await tester.pumpAndSettle();

    expect(find.text('First trip review.'), findsOneWidget);
  });
}
