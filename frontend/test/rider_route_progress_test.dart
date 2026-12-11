import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';
import 'package:latlong2/latlong.dart';

void main() {
  test('route arrow uses a seven-second loop and fades at its boundaries', () {
    expect(RiderRouteArrowAnimation.duration, const Duration(seconds: 7));
    expect(RiderRouteArrowAnimation.routeFraction(0), closeTo(0.04, 0.0001));
    expect(RiderRouteArrowAnimation.routeFraction(1), closeTo(0.96, 0.0001));
    expect(RiderRouteArrowAnimation.opacity(0), 0);
    expect(RiderRouteArrowAnimation.opacity(0.02), closeTo(0.5, 0.0001));
    expect(RiderRouteArrowAnimation.opacity(0.04), 1);
    expect(RiderRouteArrowAnimation.opacity(0.5), 1);
    expect(RiderRouteArrowAnimation.opacity(0.96), 1);
    expect(RiderRouteArrowAnimation.opacity(0.98), closeTo(0.5, 0.0001));
    expect(RiderRouteArrowAnimation.opacity(1), 0);
  });

  test('interpolates by geographic distance and follows segment bearings', () {
    const start = LatLng(14.6, 121);
    const shortBend = LatLng(14.6001, 121);
    const destination = LatLng(14.6001, 121.001);
    final progress = RiderRouteProgress([
      start,
      start,
      shortBend,
      destination,
      destination,
    ]);

    final halfway = progress.pointAt(0.5);
    expect(halfway.latitude, closeTo(shortBend.latitude, 0.000001));
    expect(halfway.longitude, greaterThan(121.0003));
    expect(halfway.longitude, lessThan(destination.longitude));
    expect(progress.bearingAt(0.02), closeTo(0, 1));
    expect(progress.bearingAt(0.8), closeTo(90, 1));
    expect(progress.bearingAt(1), closeTo(90, 1));
  });

  test('empty, single-point, and zero-length routes remain finite', () {
    const fallback = LatLng(14.6, 121);
    final empty = RiderRouteProgress(const []);
    expect(empty.pointAt(0.5, fallback: fallback), fallback);
    expect(empty.bearingAt(0.5), 0);

    final single = RiderRouteProgress([fallback]);
    expect(single.pointAt(0.8), fallback);
    expect(single.bearingAt(0.8), 0);

    final duplicate = RiderRouteProgress([fallback, fallback, fallback]);
    expect(duplicate.pointAt(0.5), fallback);
    expect(duplicate.bearingAt(0.5), 0);
    expect(duplicate.slice(0.2, 0.8), [fallback, fallback, fallback]);
  });

  test(
    'ignores malformed coordinates instead of propagating non-finite data',
    () {
      const valid = LatLng(14.6, 121);
      final progress = RiderRouteProgress([
        valid,
        LatLng(double.nan, 121),
        const LatLng(91, 121),
      ]);

      expect(progress.route, [valid]);
      expect(progress.pointAt(0.5), valid);
      expect(progress.bearingAt(0.5), 0);
    },
  );
}
