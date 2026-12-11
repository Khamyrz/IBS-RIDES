part of '../main.dart';

class RiderRouteArrowAnimation {
  static const duration = Duration(seconds: 10);

  static double routeFraction(double progress) => 0.04 + progress * 0.92;

  static double opacity(double progress) {
    if (progress < 0.04) return progress / 0.04;
    if (progress > 0.96) return (1 - progress) / 0.04;
    return 1;
  }
}

class RiderRouteProgress {
  RiderRouteProgress(Iterable<LatLng> points)
    : route = List.unmodifiable(points.where(_isValidPoint)) {
    segmentLengths = [
      for (var i = 0; i < route.length - 1; i++)
        _distanceBetween(route[i], route[i + 1]),
    ];
    totalLength = segmentLengths.fold<double>(0, (sum, length) => sum + length);
    _lastNonZeroSegmentIndex = segmentLengths.lastIndexWhere(
      (length) => length > 0,
    );
  }

  final List<LatLng> route;
  late final List<double> segmentLengths;
  late final double totalLength;
  late final int _lastNonZeroSegmentIndex;

  static bool _isValidPoint(LatLng point) =>
      point.latitude.isFinite &&
      point.longitude.isFinite &&
      point.latitude >= -90 &&
      point.latitude <= 90 &&
      point.longitude >= -180 &&
      point.longitude <= 180;

  static double _distanceBetween(LatLng a, LatLng b) {
    final distance = Geolocator.distanceBetween(
      a.latitude,
      a.longitude,
      b.latitude,
      b.longitude,
    );
    return distance.isFinite && distance > 0 ? distance : 0;
  }

  LatLng pointAt(double fraction, {LatLng? fallback}) {
    if (route.isEmpty) return fallback ?? const LatLng(0, 0);
    if (route.length == 1 || totalLength == 0) return route.first;

    var remaining = fraction.clamp(0.0, 1.0) * totalLength;
    for (var i = 0; i < segmentLengths.length; i++) {
      final length = segmentLengths[i];
      if (length == 0) continue;
      if (remaining > length && i < _lastNonZeroSegmentIndex) {
        remaining -= length;
        continue;
      }
      final part = (remaining / length).clamp(0.0, 1.0);
      final a = route[i];
      final b = route[i + 1];
      return LatLng(
        a.latitude + (b.latitude - a.latitude) * part,
        a.longitude + (b.longitude - a.longitude) * part,
      );
    }
    return route.last;
  }

  double bearingAt(double fraction) {
    if (route.length < 2 || totalLength == 0) return 0;

    var remaining = fraction.clamp(0.0, 1.0) * totalLength;
    for (var i = 0; i < segmentLengths.length; i++) {
      final length = segmentLengths[i];
      if (length == 0) continue;
      if (remaining > length && i < _lastNonZeroSegmentIndex) {
        remaining -= length;
        continue;
      }
      final a = route[i];
      final b = route[i + 1];
      return Geolocator.bearingBetween(
        a.latitude,
        a.longitude,
        b.latitude,
        b.longitude,
      );
    }
    return 0;
  }

  List<LatLng> slice(double from, double to) {
    if (route.length < 2 || totalLength == 0) return route;
    final start = from.clamp(0.0, 1.0) * totalLength;
    final end = to.clamp(0.0, 1.0) * totalLength;
    if (end <= start) return [pointAt(from)];

    final points = <LatLng>[pointAt(from)];
    var traversed = 0.0;
    for (var i = 0; i < segmentLengths.length; i++) {
      traversed += segmentLengths[i];
      if (traversed > start && traversed < end) points.add(route[i + 1]);
    }
    points.add(pointAt(to));
    return points;
  }
}

/// The commuter→rider request as a sliding bottom sheet rather than a centred
/// modal: a live map traces the pickup→drop-off route, a swipe gesture accepts
/// (hard to do by accident), and a plain reject button sits beneath it.
///
/// Popping with 'accept' / 'reject' drives the same [_acceptRequest] /
/// [_rejectRequest] the old dialog used; dismissing the sheet pops null and
/// leaves the request waiting.
class _IncomingRequestSheet extends StatefulWidget {
  const _IncomingRequestSheet({
    required this.request,
    required this.photoUrl,
    required this.api,
    required this.onTapCommuter,
    this.acceptBlockedReason,
  });

  final Map<String, dynamic> request;
  final String? Function(Object? path) photoUrl;
  final IbsRideApi api;
  final VoidCallback onTapCommuter;
  final String? acceptBlockedReason;

  @override
  State<_IncomingRequestSheet> createState() => _IncomingRequestSheetState();
}

class _IncomingRequestSheetState extends State<_IncomingRequestSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _trace;
  final MapController _mapController = MapController();
  List<LatLng> _route = const [];
  RiderRouteProgress _routeProgress = RiderRouteProgress(const []);
  LatLng? _pickup;
  LatLng? _dropoff;
  bool _loadingRoute = true;
  late final DateTime _expiresAt;

  @override
  void initState() {
    super.initState();
    final request = widget.request;
    _pickup = _coordinatePoint(
      request['pickup_latitude'],
      request['pickup_longitude'],
    );
    _dropoff = _coordinatePoint(
      request['destination_latitude'],
      request['destination_longitude'],
    );
    _expiresAt = _requestExpiryAt(request);
    _trace = AnimationController(
      vsync: this,
      duration: RiderRouteArrowAnimation.duration,
    )..repeat();
    unawaited(_loadRoute());
  }

  @override
  void dispose() {
    _trace.dispose();
    super.dispose();
  }

  Future<void> _loadRoute() async {
    final pickup = _pickup;
    final dropoff = _dropoff;
    if (pickup == null || dropoff == null) {
      if (mounted) setState(() => _loadingRoute = false);
      return;
    }
    List<LatLng> points;
    try {
      final road = await widget.api.drivingRoute(
        fromLatitude: pickup.latitude,
        fromLongitude: pickup.longitude,
        toLatitude: dropoff.latitude,
        toLongitude: dropoff.longitude,
      );
      points = [for (final pair in road) LatLng(pair[0], pair[1])];
    } on Object {
      // The router being unreachable must not block the request: a straight
      // line between the two pins still shows where the trip goes.
      points = [pickup, dropoff];
    }
    if (!mounted) return;
    setState(() {
      final route = RiderRouteProgress(points).route;
      _route = route.length >= 2 ? route : [pickup, dropoff];
      _routeProgress = RiderRouteProgress(_route);
      _loadingRoute = false;
    });
  }

  void _decide(String outcome) => Navigator.pop(context, outcome);

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final name = request['commuter_first_name'] as String? ?? 'A commuter';
    final photo = widget.photoUrl(request['commuter_photo_path']);
    final distance = _formatDistance(request['distance_meters']);
    final id = _intValue(request['id']);
    final scheduledPickup = _parseUtcTimestamp(request['scheduled_pickup_at']);
    final isScheduled =
        request['status'] == 'Scheduled' && scheduledPickup != null;
    final accent = _accentOf(context);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Tooltip(
                    message: 'View commuter details',
                    child: Semantics(
                      button: true,
                      label: 'View $name’s details',
                      child: InkWell(
                        onTap: widget.onTapCommuter,
                        customBorder: const CircleBorder(),
                        child: CircleAvatar(
                          radius: 24,
                          backgroundColor: _raisedOf(context),
                          foregroundImage: photo == null
                              ? null
                              : NetworkImage(photo),
                          onForegroundImageError: photo == null
                              ? null
                              : (_, _) {},
                          child: Icon(Icons.person, color: accent, size: 24),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$name needs a ride',
                          style: TextStyle(
                            color: _inkOf(context),
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          distance.isEmpty
                              ? 'Request #$id'
                              : 'Request #$id · $distance away',
                          style: TextStyle(
                            color: _mutedOf(context),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Center(
                child: isScheduled
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.event_available, color: accent, size: 18),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Scheduled pickup · ${MaterialLocalizations.of(context).formatMediumDate(scheduledPickup)} at ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(scheduledPickup.toLocal()))}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: _inkOf(context),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RideRequestExpiryIndicator(
                            requestId: id,
                            expiresAt: _expiresAt,
                            labelBuilder: (seconds) => '$seconds seconds left',
                            onExpired: () => _decide('expired'),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              'Time to accept this request',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: _mutedOf(context),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              _routeMap(accent),
              const SizedBox(height: 12),
              _pointRow(
                icon: Icons.trip_origin,
                color: accent,
                label:
                    request['pickup_label'] as String? ??
                    'Pickup ${_coordinateTextFromValues(request['pickup_latitude'], request['pickup_longitude'])}',
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 3, bottom: 3),
                child: Container(
                  width: 2,
                  height: 12,
                  color: _raisedOf(context),
                ),
              ),
              _pointRow(
                icon: Icons.flag_outlined,
                color: _kStateAlert,
                label:
                    request['destination_label'] as String? ??
                    'Destination ${_coordinateTextFromValues(request['destination_latitude'], request['destination_longitude'])}',
              ),
              const SizedBox(height: 18),
              if (widget.acceptBlockedReason != null)
                Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: _raisedOf(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _hairlineOf(context)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    widget.acceptBlockedReason!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _mutedOf(context),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                _SwipeToAccept(onAccepted: () => _decide('accept')),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _decide('reject'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: _kStateAlert,
                    side: BorderSide(
                      color: _kStateAlert.withValues(alpha: 0.5),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 20),
                  label: const Text('Reject ride request'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pointRow({
    required IconData icon,
    required Color color,
    required String label,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          label,
          style: TextStyle(color: _inkOf(context), fontSize: 13),
        ),
      ),
    ],
  );

  Widget _routeMap(Color accent) {
    final pickup = _pickup;
    final dropoff = _dropoff;
    if (pickup == null || dropoff == null) {
      return Container(
        height: 180,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _mapOf(context),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(Icons.map_outlined, size: 40, color: _mutedOf(context)),
      );
    }
    final bounds = LatLngBounds.fromPoints([pickup, dropoff, ..._route]);
    return Container(
      height: 210,
      decoration: BoxDecoration(
        color: _mapOf(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _loOf(context).withValues(alpha: 0.45)),
      ),
      clipBehavior: Clip.antiAlias,
      child: RepaintBoundary(
        child: FlutterMap(
          key: const ValueKey('rider-request-route-map'),
          mapController: _mapController,
          options: MapOptions(
            initialCenter: bounds.center,
            initialZoom: 13,
            maxZoom: 18,
            onMapReady: () => _mapController.fitCamera(
              CameraFit.bounds(
                bounds: bounds,
                padding: const EdgeInsets.all(46),
                maxZoom: 16,
              ),
            ),
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.none,
            ),
          ),
          children: [
            TileLayer(
              key: ValueKey(
                'rider-request-map-tiles-${Theme.of(context).brightness.name}',
              ),
              urlTemplate: _kTileUrlLight,
              keepBuffer: 4,
              panBuffer: 2,
              userAgentPackageName: 'com.example.frontend',
              tileBuilder: _googleLikeMapTiles,
            ),
            if (_route.length >= 2)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: _route,
                    strokeWidth: 8,
                    color: _loOf(context),
                  ),
                  Polyline(
                    points: _route,
                    strokeWidth: 4,
                    color: _routeLineColor(context),
                    borderStrokeWidth: 2,
                    borderColor: _mapPillOf(context),
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                _pin(pickup, Icons.trip_origin, accent),
                _pin(dropoff, Icons.flag_rounded, _kStateAlert),
              ],
            ),
            if (_route.length >= 2)
              AnimatedBuilder(
                animation: _trace,
                builder: (context, _) {
                  final routeFraction = RiderRouteArrowAnimation.routeFraction(
                    _trace.value,
                  );
                  final arrowOpacity = RiderRouteArrowAnimation.opacity(
                    _trace.value,
                  ).clamp(0.0, 1.0).toDouble();
                  final head = _routeProgress.pointAt(routeFraction);
                  final heading =
                      _routeProgress.bearingAt(routeFraction) * pi / 180;
                  return MarkerLayer(
                    markers: [
                      Marker(
                        point: head,
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        child: Transform.rotate(
                          key: const ValueKey('rider-route-marker-heading'),
                          angle: heading,
                          child: Opacity(
                            opacity: arrowOpacity,
                            child: Image.asset(
                              'assets/motorider.png',
                              key: const ValueKey('rider-route-motorider'),
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            if (_loadingRoute)
              const Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Marker _pin(LatLng point, IconData icon, Color color) => Marker(
    point: point,
    width: 34,
    height: 34,
    child: Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _raisedOf(context),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(
            color: _loOf(context).withValues(alpha: 0.4),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, size: 17, color: color),
    ),
  );
}

/// A drag-to-confirm slider: the thumb has to be pulled most of the way across
/// before it accepts, so a request is never accepted by a stray tap. Letting go
/// early snaps it back.
class _SwipeToAccept extends StatefulWidget {
  const _SwipeToAccept({required this.onAccepted});

  final VoidCallback onAccepted;

  @override
  State<_SwipeToAccept> createState() => _SwipeToAcceptState();
}

class _SwipeToAcceptState extends State<_SwipeToAccept>
    with SingleTickerProviderStateMixin {
  late final AnimationController _snap;
  Animation<double>? _snapAnimation;
  double _value = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _snap =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 240),
        )..addListener(() {
          if (_snapAnimation != null) {
            setState(() => _value = _snapAnimation!.value);
          }
        });
  }

  @override
  void dispose() {
    _snap.dispose();
    super.dispose();
  }

  void _snapBack() {
    _snapAnimation = Tween<double>(
      begin: _value,
      end: 0,
    ).animate(CurvedAnimation(parent: _snap, curve: Curves.easeOutCubic));
    _snap.forward(from: 0);
  }

  void _complete() {
    if (_done) return;
    setState(() {
      _done = true;
      _value = 1;
    });
    widget.onAccepted();
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentOf(context);
    const thumb = 52.0;
    const pad = 5.0;
    final rightToLeft = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, constraints) {
        final travel = max(0.0, constraints.maxWidth - thumb - pad * 2);
        final thumbOffset = rightToLeft ? 1 - _value : _value;
        return GestureDetector(
          key: const ValueKey('rider-request-accept-swipe'),
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (_) {
            if (_done) return;
            _snap.stop();
          },
          onHorizontalDragUpdate: (details) {
            if (_done || travel <= 0) return;
            _snap.stop();
            setState(() {
              final direction = rightToLeft ? -1 : 1;
              _value = (_value + direction * details.delta.dx / travel).clamp(
                0.0,
                1.0,
              );
            });
          },
          onHorizontalDragEnd: (_) {
            if (_done) return;
            if (_value >= 0.82) {
              _complete();
            } else {
              _snapBack();
            }
          },
          onHorizontalDragCancel: _done ? null : _snapBack,
          child: Container(
            key: const ValueKey('rider-request-accept-track'),
            height: thumb + pad * 2,
            decoration: BoxDecoration(
              color: _done ? accent : _tintOf(context, accent),
              borderRadius: BorderRadius.circular(thumb),
              border: Border.all(color: accent.withValues(alpha: 0.35)),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(start: thumb * 0.6),
                      child: Text(
                        _done ? 'Accepted' : 'Swipe to accept',
                        style: TextStyle(
                          color: _done
                              ? _onAccentOf(context)
                              : _mutedOf(context),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: pad + thumbOffset * travel,
                  top: pad,
                  child: Container(
                    key: const ValueKey('rider-request-accept-thumb'),
                    width: thumb,
                    height: thumb,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _done ? Colors.white : accent,
                      boxShadow: [
                        BoxShadow(
                          color: _loOf(context).withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: _done
                        ? Icon(Icons.check_rounded, color: accent, size: 26)
                        : _SwipeLottieThumb(
                            color: _onAccentOf(context),
                            fallbackIcon: rightToLeft
                                ? Icons.arrow_back_rounded
                                : Icons.arrow_forward_rounded,
                            animate: true,
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
