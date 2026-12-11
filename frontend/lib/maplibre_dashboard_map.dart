part of 'main.dart';

const String _kMapLibreStyleLightOverride = String.fromEnvironment(
  'MAPLIBRE_STYLE_LIGHT_URL',
);
const String _kMapLibreStyleDarkOverride = String.fromEnvironment(
  'MAPLIBRE_STYLE_DARK_URL',
);

const String _kDefaultMapLibreLightStyle =
    'https://basemaps.cartocdn.com/gl/voyager-gl-style/style.json';
const String _kDefaultMapLibreDarkStyle =
    'https://basemaps.cartocdn.com/gl/dark-matter-gl-style/style.json';

bool get isMapLibrePlatformSupported =>
    kIsWeb || defaultTargetPlatform == TargetPlatform.android;

/// Shields Flutter overlays sitting above a Web [ml.MapLibreMap] platform view
/// so clicks, double-clicks, drags, and scroll events on buttons or sheets do
/// not pass through to the underlying map canvas.
Widget _interceptMapPointers(Widget child) =>
    kIsWeb ? PointerInterceptor(child: child) : child;

String mapLibreStyleUrl({required bool dark}) {
  if (dark && _kMapLibreStyleDarkOverride.isNotEmpty) {
    return _kMapLibreStyleDarkOverride;
  }
  if (!dark && _kMapLibreStyleLightOverride.isNotEmpty) {
    return _kMapLibreStyleLightOverride;
  }
  return dark ? _kDefaultMapLibreDarkStyle : _kDefaultMapLibreLightStyle;
}

/// Camera snapshot exposed by [_DashboardMapController] so existing dashboard
/// projection and navigation math work identically on MapLibre and fallback
/// [FlutterMap] views.
class _DashboardMapCamera {
  const _DashboardMapCamera({
    required this.center,
    required this.zoom,
    required this.rotation,
    required this.nonRotatedSize,
    required LatLng Function(Offset offset) screenToLatLng,
    required Offset Function(LatLng point) latLngToScreen,
  }) : _screenToLatLng = screenToLatLng,
       _latLngToScreen = latLngToScreen;

  final LatLng center;
  final double zoom;
  final double rotation;
  final Size nonRotatedSize;
  final LatLng Function(Offset offset) _screenToLatLng;
  final Offset Function(LatLng point) _latLngToScreen;

  LatLng screenOffsetToLatLng(Offset offset) => _screenToLatLng(offset);

  Offset latLngToScreenOffset(LatLng point) => _latLngToScreen(point);

  Offset projectAtZoom(LatLng position, [double? zoom]) =>
      const Epsg3857().latLngToOffset(position, zoom ?? this.zoom);

  LatLng unprojectAtZoom(Offset point, [double? zoom]) =>
      const Epsg3857().offsetToLatLng(point, zoom ?? this.zoom);
}

/// Unified map controller for the Commuter and Rider dashboards, delegating to
/// [ml.MapController] on MapLibre-supported platforms and [MapController] on
/// fallback platforms (e.g., desktop / headless widget tests).
class _DashboardMapController {
  final MapController flutterMapController = MapController();
  ml.MapController? _mlController;
  ml.MapCamera? _mlCamera;
  int _cameraOpGen = 0;
  Completer<bool>? _idleCompleter;
  int _idleCompleterGen = 0;
  Size _viewportSize = Size.zero;
  double _devicePixelRatio = 1.0;

  void _cancelPendingIdle() {
    final pending = _idleCompleter;
    _idleCompleter = null;
    if (pending != null && !pending.isCompleted) {
      pending.complete(false);
    }
  }

  void notifyCameraIdle() {
    final pending = _idleCompleter;
    if (pending != null && !pending.isCompleted) {
      final stillCurrent = _idleCompleterGen == _cameraOpGen;
      _idleCompleter = null;
      pending.complete(stillCurrent);
    }
  }

  void attachMapLibre(
    ml.MapController controller, {
    ml.MapCamera? initialCamera,
  }) {
    _mlController = controller;
    if (initialCamera != null) {
      _mlCamera = initialCamera;
    }
  }

  void updateMapLibreCamera(ml.MapCamera camera) {
    _mlCamera = camera;
  }

  void updateViewport({required Size size, required double devicePixelRatio}) {
    _viewportSize = size;
    _devicePixelRatio = devicePixelRatio;
  }

  _DashboardMapCamera get camera {
    final mlCtrl = _mlController;
    if (mlCtrl != null) {
      ml.MapCamera cam;
      try {
        cam = mlCtrl.getCamera();
      } catch (_) {
        cam =
            _mlCamera ??
            mlCtrl.camera ??
            ml.MapCamera(
              center: ml.Position(0, 0),
              zoom: 2,
              pitch: 0,
              bearing: 0,
            );
      }
      final center = LatLng(
        cam.center.lat.toDouble(),
        cam.center.lng.toDouble(),
      );
      final rotation = (360 - cam.bearing) % 360;
      return _DashboardMapCamera(
        center: center,
        zoom: cam.zoom,
        rotation: rotation,
        nonRotatedSize: _viewportSize,
        screenToLatLng: (offset) {
          final pos = mlCtrl.toLngLatSync(offset * _devicePixelRatio);
          return LatLng(pos.lat.toDouble(), pos.lng.toDouble());
        },
        latLngToScreen: (point) {
          final raw = mlCtrl.toScreenLocationSync(
            ml.Position(point.longitude, point.latitude),
          );
          return raw / _devicePixelRatio;
        },
      );
    }

    final fmCam = flutterMapController.camera;
    return _DashboardMapCamera(
      center: fmCam.center,
      zoom: fmCam.zoom,
      rotation: fmCam.rotation,
      nonRotatedSize: fmCam.nonRotatedSize,
      screenToLatLng: fmCam.screenOffsetToLatLng,
      latLngToScreen: fmCam.latLngToScreenOffset,
    );
  }

  void move(LatLng center, double zoom) {
    _cancelPendingIdle();
    _cameraOpGen++;
    final mlCtrl = _mlController;
    if (mlCtrl != null) {
      unawaited(
        mlCtrl
            .moveCamera(
              center: ml.Position(center.longitude, center.latitude),
              zoom: zoom,
            )
            .catchError((_) {}),
      );
      return;
    }
    flutterMapController.move(center, zoom);
  }

  Future<bool> animateMove(
    LatLng center,
    double zoom, {
    Duration duration = const Duration(milliseconds: 550),
  }) async {
    _cancelPendingIdle();
    final opGen = ++_cameraOpGen;
    final mlCtrl = _mlController;
    if (mlCtrl != null) {
      ml.MapCamera? current;
      try {
        current = mlCtrl.getCamera();
      } catch (_) {
        current = mlCtrl.camera ?? _mlCamera;
      }
      if (current != null &&
          (current.zoom - zoom).abs() < 0.05 &&
          (current.center.lat.toDouble() - center.latitude).abs() < 0.00005 &&
          (current.center.lng.toDouble() - center.longitude).abs() < 0.00005) {
        return true;
      }
      // Fire animateCamera without awaiting maplibre 0.2.2's internal
      // _movementCompleter (which has a race condition on Web when calls
      // overlap and unconditionally resets _movementCompleter = null).
      // Instead, register our own Completer *after* the synchronous flyTo call
      // starts and resolve it on the next MapEventCameraIdle event.
      unawaited(
        mlCtrl
            .animateCamera(
              center: ml.Position(center.longitude, center.latitude),
              zoom: zoom,
              nativeDuration: duration,
              webSpeed: 2.2,
            )
            .catchError((_) {}),
      );
      final completer = Completer<bool>();
      _idleCompleter = completer;
      _idleCompleterGen = opGen;
      return completer.future;
    }
    flutterMapController.move(center, zoom);
    return true;
  }

  void moveAndRotate(LatLng center, double zoom, double degree) {
    _cancelPendingIdle();
    _cameraOpGen++;
    final mlCtrl = _mlController;
    if (mlCtrl != null) {
      final bearing = (360 - degree) % 360;
      unawaited(
        mlCtrl.moveCamera(
          center: ml.Position(center.longitude, center.latitude),
          zoom: zoom,
          bearing: bearing,
        ),
      );
      return;
    }
    flutterMapController.moveAndRotate(center, zoom, degree);
  }

  ({LatLng center, double zoom})? computeFittedCamera(
    LatLngBounds bounds, {
    EdgeInsets padding = EdgeInsets.zero,
    double? maxZoom,
  }) {
    if (_viewportSize.width <= 0 || _viewportSize.height <= 0) return null;
    final safeTop = padding.top
        .clamp(0.0, max(0.0, _viewportSize.height - 120.0))
        .toDouble();
    final safeBottom = padding.bottom
        .clamp(0.0, max(0.0, _viewportSize.height - safeTop - 80.0))
        .toDouble();
    final safeLeft = padding.left
        .clamp(0.0, max(0.0, _viewportSize.width / 2 - 40.0))
        .toDouble();
    final safeRight = padding.right
        .clamp(0.0, max(0.0, _viewportSize.width / 2 - 40.0))
        .toDouble();
    final safePadding = EdgeInsets.fromLTRB(
      safeLeft,
      safeTop,
      safeRight,
      safeBottom,
    );
    final fitted = CameraFit.bounds(
      bounds: bounds,
      padding: safePadding,
      maxZoom: maxZoom ?? 18,
    ).fit(
      MapCamera(
        crs: const Epsg3857(),
        center: bounds.center,
        zoom: 14,
        rotation: 0,
        nonRotatedSize: _viewportSize,
      ),
    );
    final zoom = isMapLibrePlatformSupported
        ? (fitted.zoom - 1.0).clamp(1.0, (maxZoom ?? 18.0) - 1.0).toDouble()
        : fitted.zoom;
    return (center: fitted.center, zoom: zoom);
  }

  void fitBounds(
    LatLngBounds bounds, {
    EdgeInsets padding = EdgeInsets.zero,
    double? maxZoom,
    Duration duration = const Duration(milliseconds: 650),
  }) {
    _cancelPendingIdle();
    _cameraOpGen++;
    final mlCtrl = _mlController;
    if (mlCtrl != null) {
      final fitted = computeFittedCamera(
        bounds,
        padding: padding,
        maxZoom: maxZoom,
      );
      if (fitted != null) {
        final fittedCenter = ml.Position(
          fitted.center.longitude,
          fitted.center.latitude,
        );
        unawaited(
          mlCtrl
              .animateCamera(
                center: fittedCenter,
                zoom: fitted.zoom,
                nativeDuration: duration,
                webSpeed: 2.2,
              )
              .catchError((_) {}),
        );
        return;
      }
      final scaledPadding = padding * _devicePixelRatio;
      unawaited(
        mlCtrl
            .fitBounds(
              bounds: ml.LngLatBounds(
                longitudeWest: bounds.west,
                longitudeEast: bounds.east,
                latitudeSouth: bounds.south,
                latitudeNorth: bounds.north,
              ),
              padding: scaledPadding,
              nativeDuration: duration,
              webSpeed: 2.2,
              webMaxZoom: maxZoom ?? double.maxFinite,
            )
            .catchError((_) {}),
      );
      return;
    }
    flutterMapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: padding,
        maxZoom: maxZoom ?? 18,
      ),
    );
  }

  void dispose() {
    _cancelPendingIdle();
    _cameraOpGen++;
    _mlController = null;
    flutterMapController.dispose();
  }
}

/// Renders a [ml.MapLibreMap] with support for [Polyline]s and
/// interactive Flutter widget [Marker]s via [ml.WidgetLayer].
class _MapLibreDashboardCanvas extends StatefulWidget {
  const _MapLibreDashboardCanvas({
    required this.mapKey,
    required this.controller,
    required this.center,
    required this.initialZoom,
    required this.darkMap,
    required this.miniature,
    required this.interactive,
    required this.perspectiveMap,
    required this.chromeInset,
    required this.polylines,
    required this.markers,
    this.onTap,
    this.onMapReady,
    this.onPositionChanged,
  });

  final GlobalKey mapKey;
  final _DashboardMapController controller;
  final LatLng? center;
  final double initialZoom;
  final bool darkMap;
  final bool miniature;
  final bool interactive;
  final bool perspectiveMap;
  final double chromeInset;
  final List<Polyline> polylines;
  final List<Marker> markers;
  final void Function(TapPosition, LatLng)? onTap;
  final VoidCallback? onMapReady;
  final void Function(LatLng center, double zoom, bool hasGesture)?
  onPositionChanged;

  @override
  State<_MapLibreDashboardCanvas> createState() =>
      _MapLibreDashboardCanvasState();
}

class _MapLibreDashboardCanvasState extends State<_MapLibreDashboardCanvas> {
  bool _hasGestureMove = false;
  bool _styleReady = false;

  List<ml.Layer> _buildStyleLayers() {
    final layers = <ml.Layer>[];
    for (final poly in widget.polylines) {
      if (poly.points.length < 2) continue;
      layers.add(
        ml.PolylineLayer(
          polylines: [
            ml.LineString(
              coordinates: [
                for (final p in poly.points)
                  ml.Position(p.longitude, p.latitude),
              ],
            ),
          ],
          color: poly.color,
          width: poly.strokeWidth.round().clamp(1, 20),
        ),
      );
    }
    return layers;
  }

  List<ml.Marker> _buildWidgetMarkers() => [
    for (final m in widget.markers)
      ml.Marker(
        point: ml.Position(m.point.longitude, m.point.latitude),
        size: Size(m.width, m.height),
        alignment: m.alignment ?? Alignment.center,
        child: m.child,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final pixelRatio =
        (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        ? MediaQuery.devicePixelRatioOf(context)
        : 1.0;
    final initialCenter = widget.center ?? const LatLng(0, 0);

    return LayoutBuilder(
      builder: (context, constraints) {
        widget.controller.updateViewport(
          size: constraints.biggest,
          devicePixelRatio: pixelRatio,
        );
        return SizedBox.expand(
          key: widget.mapKey,
          child: ml.MapLibreMap(
            key: ValueKey('maplibre-canvas-${widget.darkMap}'),
            options: ml.MapOptions(
              initStyle: mapLibreStyleUrl(dark: widget.darkMap),
              initCenter: ml.Position(
                initialCenter.longitude,
                initialCenter.latitude,
              ),
              initZoom: widget.center == null ? 2 : widget.initialZoom,
              initPitch: widget.perspectiveMap ? 50.0 : 0.0,
              maxZoom: 19.0,
              gestures: widget.interactive
                  ? const ml.MapGestures.all()
                  : const ml.MapGestures.none(),
            ),
            layers: _styleReady ? _buildStyleLayers() : const [],
            onEvent: (event) {
              switch (event) {
                case ml.MapEventMapCreated(:final mapController):
                  widget.controller.attachMapLibre(
                    mapController,
                    initialCamera: mapController.camera,
                  );
                case ml.MapEventStyleLoaded():
                  if (mounted) {
                    setState(() => _styleReady = true);
                  }
                  widget.onMapReady?.call();
                case ml.MapEventStartMoveCamera(:final reason):
                  _hasGestureMove =
                      reason == ml.CameraChangeReason.apiGesture;
                case ml.MapEventMoveCamera(:final camera):
                  widget.controller.updateMapLibreCamera(camera);
                  widget.onPositionChanged?.call(
                    LatLng(
                      camera.center.lat.toDouble(),
                      camera.center.lng.toDouble(),
                    ),
                    camera.zoom,
                    _hasGestureMove,
                  );
                case ml.MapEventCameraIdle():
                  _hasGestureMove = false;
                  widget.controller.notifyCameraIdle();
                case ml.MapEventClick(:final point):
                  widget.onTap?.call(
                    const TapPosition(Offset.zero, Offset.zero),
                    LatLng(point.lat.toDouble(), point.lng.toDouble()),
                  );
                default:
                  break;
              }
            },
            children: [
              if (widget.markers.isNotEmpty)
                ml.WidgetLayer(
                  allowInteraction: widget.interactive,
                  markers: _buildWidgetMarkers(),
                ),
            ],
          ),
        );
      },
    );
  }
}
