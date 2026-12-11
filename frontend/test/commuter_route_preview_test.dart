import 'dart:math';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';
import 'package:latlong2/latlong.dart';
import 'package:lottie/lottie.dart';

void main() {
  const pickup = LatLng(14.6, 121.0);
  const turn = LatLng(14.6, 121.01);
  const destination = LatLng(14.61, 121.01);
  const route = [pickup, turn, destination];

  Widget buildPreview({
    Brightness brightness = Brightness.light,
    required ValueChanged<LatLng> onDestinationMoved,
    LatLng? homeLocation,
    List<LatLng>? routePoints,
  }) => MaterialApp(
    theme: appThemeFor(brightness),
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: 350,
          child: SingleChildScrollView(
            child: CommuterRoutePreviewCard(
              pickup: pickup,
              destination: destination,
              homeLocation: homeLocation,
              route: routePoints ?? route,
              loading: false,
              destinationMovable: true,
              onDestinationMoved: onDestinationMoved,
              onDestinationMoveEnd: () {},
              pickupMovable: false,
              onPickupMoved: (_) {},
              onPickupMoveEnd: () {},
              onMapControllerReady: (_) {},
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('route arrow moves and turns at a road-segment bend', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildPreview(onDestinationMoved: (_) {}));
    await tester.pump(const Duration(milliseconds: 100));

    final arrow = find.byKey(const ValueKey('commuter-route-direction-arrow'));
    expect(arrow, findsOneWidget);
    final startPosition = tester.getCenter(arrow);
    double heading() {
      final transform = tester.widget<Transform>(
        find.byKey(const ValueKey('commuter-route-arrow-heading')),
      );
      return atan2(
        transform.transform.storage[1],
        transform.transform.storage[0],
      );
    }

    final startHeading = heading();
    await tester.pump(const Duration(seconds: 4));

    expect(tester.getCenter(arrow), isNot(startPosition));
    expect(heading(), isNot(startHeading));
  });

  testWidgets('saved Home animation renders on the route preview map', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildPreview(onDestinationMoved: (_) {}, homeLocation: pickup),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final homeMarker = find.byKey(
      const ValueKey('commuter-saved-home-preview-marker'),
    );
    expect(homeMarker, findsOneWidget);
    final animation = find.descendant(
      of: homeMarker,
      matching: find.byKey(
        const ValueKey('commuter-saved-home-marker-animation'),
      ),
    );
    expect(animation, findsOneWidget);
    final rawAnimation = find.descendant(
      of: homeMarker,
      matching: find.byType(RawLottie),
    );
    expect(rawAnimation, findsOneWidget);
    expect(tester.getSize(homeMarker), const Size(46, 54));
    final separateArtwork = find.descendant(
      of: homeMarker,
      matching: find.byKey(
        const ValueKey('commuter-saved-home-marker-artwork'),
      ),
    );
    expect(separateArtwork, findsOneWidget);
    expect(
      tester.widget<CustomPaint>(separateArtwork).size,
      const Size(46, 54),
    );
    final initialProgress = tester.widget<RawLottie>(rawAnimation).progress;
    expect(tester.widget<RawLottie>(rawAnimation).composition, isNotNull);
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      tester.widget<RawLottie>(rawAnimation).progress,
      isNot(initialProgress),
    );
  });

  testWidgets('Home destination uses its animation as the drop-off marker', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final moved = <LatLng>[];
    await tester.pumpWidget(
      buildPreview(onDestinationMoved: moved.add, homeLocation: destination),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final pin = find.byKey(const ValueKey('commuter-dropoff-marker'));
    expect(pin, findsOneWidget);
    expect(
      find.descendant(
        of: pin,
        matching: find.byKey(
          const ValueKey('commuter-saved-home-marker-animation'),
        ),
      ),
      findsOneWidget,
    );
    final homeAnimation = find.descendant(
      of: pin,
      matching: find.byType(RawLottie),
    );
    expect(homeAnimation, findsOneWidget);
    final initialProgress = tester.widget<RawLottie>(homeAnimation).progress;
    expect(tester.widget<RawLottie>(homeAnimation).composition, isNotNull);
    final artwork = find.descendant(
      of: pin,
      matching: find.byType(CustomPaint),
    );
    expect(artwork, findsOneWidget);
    expect(tester.widget<CustomPaint>(artwork).size, const Size(46, 54));
    expect(
      find.byKey(const ValueKey('commuter-saved-home-preview-marker')),
      findsNothing,
    );
    expect(tester.widget(pin), isA<RawGestureDetector>());
    expect(tester.getSize(pin), const Size(46, 54));
    final homeArtwork = find.descendant(
      of: pin,
      matching: find.byKey(
        const ValueKey('commuter-saved-home-marker-artwork'),
      ),
    );
    expect(homeArtwork, findsOneWidget);
    expect(tester.widget<CustomPaint>(homeArtwork).size, const Size(46, 54));
    final lottieViewport = find.descendant(
      of: pin,
      matching: find.byKey(
        const ValueKey('commuter-saved-home-marker-animation'),
      ),
    );
    expect(tester.getSize(lottieViewport), const Size(24, 24));
    final pinRect = tester.getRect(pin);
    final lottieRect = tester.getRect(lottieViewport);
    expect(lottieRect.center, Offset(pinRect.left + 23, pinRect.top + 19));
    const innerCircleBounds = Rect.fromLTWH(9.8, 6.2, 26.4, 26.4);
    expect(
      innerCircleBounds.contains(lottieRect.topLeft - pinRect.topLeft),
      isTrue,
    );
    expect(
      innerCircleBounds.contains(lottieRect.bottomRight - pinRect.topLeft),
      isTrue,
    );
    final previewMap = find.descendant(
      of: find.byKey(const ValueKey('commuter-route-preview-map')),
      matching: find.byType(FlutterMap),
    );
    final tileLayer = find.descendant(
      of: previewMap,
      matching: find.byType(TileLayer),
    );
    final mapRect = tester.getRect(previewMap);
    final camera = MapCamera.of(tester.element(tileLayer));
    final homeOffset = camera.latLngToScreenOffset(destination);
    expect(pinRect.bottom, closeTo(mapRect.top + homeOffset.dy, 2));

    await tester.pump(const Duration(milliseconds: 200));
    expect(
      tester.widget<RawLottie>(homeAnimation).progress,
      isNot(initialProgress),
    );
    await tester.dragFrom(
      tester.getRect(pin).bottomCenter - const Offset(0, 8),
      const Offset(40, -5),
    );
    await tester.pump(const Duration(milliseconds: 20));
    expect(moved, isNotEmpty);
    final preview = tester.widget<CommuterRoutePreviewCard>(
      find.byType(CommuterRoutePreviewCard),
    );
    expect(preview.homeLocation, destination);
    expect(moved.last, isNot(destination));
    final cameraAfterDrag = MapCamera.of(tester.element(tileLayer));
    expect(
      tester.getRect(pin).bottom,
      closeTo(
        tester.getRect(previewMap).top +
            cameraAfterDrag.latLngToScreenOffset(preview.destination).dy,
        2,
      ),
    );
  });

  testWidgets('cartoon drop-off marker uses compact 2D artwork in dark mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final moved = <LatLng>[];
    await tester.pumpWidget(
      buildPreview(
        brightness: Brightness.dark,
        onDestinationMoved: moved.add,
        homeLocation: pickup,
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final pin = find.byKey(const ValueKey('commuter-dropoff-marker'));
    expect(pin, findsOneWidget);
    final previewMap = find.descendant(
      of: find.byKey(const ValueKey('commuter-route-preview-map')),
      matching: find.byType(FlutterMap),
    );
    final mapRect = tester.getRect(previewMap);
    final camera = MapCamera.of(
      tester.element(
        find.descendant(of: previewMap, matching: find.byType(TileLayer)),
      ),
    );
    final destinationOffset = camera.latLngToScreenOffset(destination);
    expect(
      tester.getRect(pin).bottom,
      closeTo(mapRect.top + destinationOffset.dy, 2),
    );
    final artwork = find.descendant(
      of: pin,
      matching: find.byType(CustomPaint),
    );
    expect(artwork, findsOneWidget);
    expect(tester.widget<CustomPaint>(artwork).size, const Size(46, 54));
    expect(
      find.descendant(
        of: pin,
        matching: find.byKey(
          const ValueKey('commuter-saved-home-marker-animation'),
        ),
      ),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('commuter-saved-home-preview-marker')),
      findsOneWidget,
    );
    expect(tester.widget(pin), isA<RawGestureDetector>());
    expect(Theme.of(tester.element(pin)).brightness, Brightness.dark);

    await tester.dragFrom(tester.getCenter(pin), const Offset(40, -5));
    await tester.pump(const Duration(milliseconds: 20));
    expect(moved.length, greaterThan(1));
    expect(moved.last, isNot(moved.first));
  });

  testWidgets('route line ends at the selected drop-off marker', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const routerSnappedEndpoint = LatLng(14.6101, 121.01);
    await tester.pumpWidget(
      buildPreview(
        onDestinationMoved: (_) {},
        routePoints: [pickup, turn, routerSnappedEndpoint],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final polylineLayer = tester.widget<PolylineLayer>(
      find.byType(PolylineLayer),
    );
    expect(polylineLayer.polylines.single.points.last, destination);

    final previewMap = find.byKey(const ValueKey('commuter-route-preview-map'));
    final tileLayer = find.descendant(
      of: previewMap,
      matching: find.byType(TileLayer),
    );
    final tiles = tester.widget<TileLayer>(tileLayer);
    expect(tiles.keepBuffer, 4);
    expect(tiles.panBuffer, 2);
    final camera = MapCamera.of(tester.element(tileLayer));
    final mapRect = tester.getRect(
      find.descendant(of: previewMap, matching: find.byType(FlutterMap)),
    );
    final destinationOffset = camera.latLngToScreenOffset(destination);
    expect(
      tester
          .getRect(find.byKey(const ValueKey('commuter-dropoff-marker')))
          .bottom,
      closeTo(mapRect.top + destinationOffset.dy, 2),
    );
  });

  testWidgets(
    'route preview keeps overlays, attribution, and theme tile sequence',
    (tester) async {
      await tester.pumpWidget(
        buildPreview(onDestinationMoved: (_) {}, brightness: Brightness.light),
      );
      await tester.pump(const Duration(milliseconds: 100));

      final previewMap = find.byKey(
        const ValueKey('commuter-route-preview-map'),
      );
      final tileLayerFinder = find.descendant(
        of: previewMap,
        matching: find.byType(TileLayer),
      );
      final lightTile = tester.widget<TileLayer>(tileLayerFinder);
      final lightTileUrl = lightTile.urlTemplate!;
      final lightStyledTiles = cartoBasemapUrl(dark: false);
      expect(lightTileUrl, lightStyledTiles);
      expect(lightTile.tileBuilder, isNotNull);
      expect(find.byType(PolylineLayer), findsOneWidget);
      expect(
        find.byKey(const ValueKey('commuter-dropoff-marker')),
        findsOneWidget,
      );
      expect(find.text(mapAttributionForUrl(lightTileUrl)), findsOneWidget);

      await tester.pumpWidget(
        buildPreview(onDestinationMoved: (_) {}, brightness: Brightness.dark),
      );
      await tester.pump(const Duration(milliseconds: 100));

      final darkTiles = tester
          .widgetList<TileLayer>(
            find.descendant(of: previewMap, matching: find.byType(TileLayer)),
          )
          .toList();
      final darkTile = darkTiles.first;
      final darkTileUrl = darkTile.urlTemplate!;
      final darkStyledTiles = cartoBasemapUrl(dark: true);
      expect(darkTileUrl, darkStyledTiles);
      expect(darkTile.tileBuilder, isNotNull);
      final darkLabelTile = darkTiles.last;
      expect(darkLabelTile.urlTemplate, cartoDarkLabelsUrl());
      expect(darkLabelTile.tileBuilder, isNotNull);
      expect(find.text(mapAttributionForUrl(darkTileUrl)), findsOneWidget);
      expect(find.byType(PolylineLayer), findsOneWidget);
      expect(
        find.byKey(const ValueKey('commuter-dropoff-marker')),
        findsOneWidget,
      );
    },
  );
}
