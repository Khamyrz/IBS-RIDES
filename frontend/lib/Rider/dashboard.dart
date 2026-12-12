part of '../main.dart';

class RiderDashboard extends RoleHome {
  const RiderDashboard({
    required super.api,
    required super.storage,
    required super.user,
    required super.onSignedOut,
    super.onRoleChanged,
    super.darkMode = false,
    super.onToggleTheme,
    super.mapChat = false,
    super.onToggleMapChat,
    super.locale = 'en',
    super.onChangeLocale,
    super.userAccent = _kDefaultAccent,
    super.onChangeAccent,
    super.onResetAccent,
    super.key,
  });
}

extension _RiderDashboardView on _RoleHomeState {
  // ---------------------------------------------------------------------------
  // MAIN CONTENT
  // ---------------------------------------------------------------------------
  Widget buildRiderDashboardContent() {
    final activeRide = _activeRides.isEmpty ? null : _activeRides.first;

    // A Rider with no fix is still addressed by name, so the requests a
    // Commuter sent must not hide behind the locating screen.
    if (_currentLocation == null &&
        _mapCenter == null &&
        _nearbyRequests.isEmpty &&
        activeRide == null) {
      return _buildRiderLocatingStage();
    }
    return _buildRiderMapStage(activeRide);
  }

  // ---------------------------------------------------------------------------
  // LOCATING STAGE
  // ---------------------------------------------------------------------------
  Widget _buildRiderLocatingStage() {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      color: _surfaceOf(context),
      child: Stack(
        children: [
          Positioned(left: 16, top: top + 12, child: _riderMenuButton()),
          Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final animationSize = min(
                  200.0,
                  max(128.0, constraints.maxHeight * 0.36),
                );
                final contentHeight = max(
                  0.0,
                  constraints.maxHeight -
                      top -
                      (_error == null ? 104.0 : 168.0),
                );
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    36,
                    top + 72,
                    36,
                    _error == null ? 24 : 88,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: contentHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RepaintBoundary(
                          child: Lottie.asset(
                            'assets/loading.lottie',
                            key: const ValueKey(
                              'rider-finding-location-animation',
                            ),
                            width: animationSize,
                            height: animationSize,
                            fit: BoxFit.contain,
                            repeat: true,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          _tr(widget.locale, 'finding_location'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _inkOf(context),
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _tr(widget.locale, 'finding_location_rider'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _mutedOf(context),
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_error != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 20,
              child: _MobileErrorBanner(
                _error!,
                onDismiss: _dismissDashboardError,
              ),
            ),
        ],
      ),
    );
  }

  Widget _riderMenuButton({double size = 44}) {
    final initial = _displayName.isEmpty
        ? 'R'
        : _displayName.characters.first.toUpperCase();
    final photo = _photoUrl(_photoPath ?? widget.user['photo_path']);
    Widget buildButton(double pulse) {
      return _IoCard(
        radius: size / 2,
        fill: _online ? _tintOf(context, _kStateVehicle) : _raisedOf(context),
        edge: _online
            ? _kStateVehicle.withValues(alpha: 0.45 + 0.35 * pulse)
            : _hairlineOf(context),
        onTap: _showRiderMenu,
        onLongPress: _online ? () => unawaited(_goOfflineFromMenu()) : null,
        child: SizedBox(
          width: size,
          height: size,
          child: photo != null
              ? ClipOval(
                  child: Image.network(
                    photo,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Center(
                      child: Text(
                        initial,
                        style: TextStyle(
                          color: _online ? _kStateVehicle : _inkOf(context),
                          fontSize: size * 0.38,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                )
              : Center(
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: _online ? _kStateVehicle : _inkOf(context),
                      fontSize: size * 0.38,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
        ),
      );
    }

    return _PulseBuilder(
      active: _online,
      builder: (high) {
        final pulse = high ? 1.0 : 0.0;
        return Tooltip(
          message: _online ? 'Menu · long-press to go offline' : 'Menu',
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: _online
                  ? [
                      BoxShadow(
                        color: _kStateVehicle.withValues(
                          alpha: 0.28 + 0.28 * pulse,
                        ),
                        blurRadius: 10 + 12 * pulse,
                        spreadRadius: 0.5 + 1.5 * pulse,
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: _loOf(context).withValues(alpha: 0.14),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: AnimatedScale(
              scale: _online ? 1 + 0.04 * pulse : 1,
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeInOut,
              child: buildButton(pulse),
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // MAP STAGE: map and floating controls
  // ---------------------------------------------------------------------------
  Widget _buildRiderMapStage(Map<String, dynamic>? activeRide) {
    final immersiveNavigation =
        activeRide != null &&
        normalizeRideStatus(activeRide['status']) != 'Scheduled' &&
        _thirdPersonViewActive;
    final riderPickedUp =
        normalizeRideStatus(activeRide?['status']) == 'In Progress';
    final activeCommuterId = _intValue(activeRide?['commuter_id']);
    final activeCommuter = activeCommuterId > 0
        ? _nearbyCommuters
              .where(
                (commuter) => _intValue(commuter['id']) == activeCommuterId,
              )
              .firstOrNull
        : null;
    final activeCommuterLocation = riderPickedUp
        ? activeCommuter == null
              ? _ridePickupPoint
              : _coordinatePoint(
                      activeCommuter['latitude'],
                      activeCommuter['longitude'],
                    ) ??
                    _ridePickupPoint
        : null;
    bool isAtActivePickup(Object? latitude, Object? longitude) {
      final point = _coordinatePoint(latitude, longitude);
      final pickup = _ridePickupPoint;
      return point != null &&
          pickup != null &&
          (point.latitude - pickup.latitude).abs() < 0.00001 &&
          (point.longitude - pickup.longitude).abs() < 0.00001;
    }

    bool isActiveRideCommuterRequest(Map<String, dynamic> request) {
      if (activeRide == null) return false;
      final requestCommuterId = _intValue(
        request['commuter_user_id'] ??
            request['commuter_id'] ??
            request['user_id'],
      );
      return (activeCommuterId > 0 && requestCommuterId == activeCommuterId) ||
          isAtActivePickup(
            request['pickup_latitude'],
            request['pickup_longitude'],
          );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final top = MediaQuery.of(context).padding.top;
        final menuLeft = constraints.maxWidth < 360 ? 12.0 : 14.0;
        final stageHeight = constraints.maxHeight;
        final mapHeight = activeRide == null || immersiveNavigation
            ? stageHeight
            : stageHeight * 0.65;
        return Stack(
          key: activeRide == null
              ? null
              : const ValueKey('rider-active-map-stage'),
          children: [
            // ---- Map -------------------------------------------------------
            Positioned(
              left: 0,
              top: 0,
              right: 0,
              height: mapHeight,
              child: ClipRect(
                child: _buildMap(
                  perspectiveMap: immersiveNavigation,
                  markers: [
                    if (_currentLocation case final ownPoint?)
                      if (!immersiveNavigation)
                        if (riderPickedUp)
                          _navigationVehicleMarker(
                            ownPoint,
                            dark:
                                Theme.of(context).brightness == Brightness.dark,
                            semanticLabel: 'Rider location',
                            compact: riderPickedUp,
                          )
                        else
                          _riderSelfLocationMarker(ownPoint),
                    if (activeRide != null && _ridePickupPoint != null)
                      if (!riderPickedUp)
                        _photoMarker(
                          _ridePickupPoint!,
                          _photoUrl(_activeRideDetails?['commuter_photo_path']),
                          Icons.trip_origin,
                          _kStateWaiting,
                          semanticKey: const ValueKey(
                            'commuter-pickup-profile-marker',
                          ),
                          onTap: () => _showCommuterDetails(
                            _activeRideDetails ?? const <String, dynamic>{},
                            rideStatus: activeRide['status'] as String?,
                          ),
                        ),
                    if (riderPickedUp &&
                        !immersiveNavigation &&
                        activeCommuterLocation != null)
                      _navigationVehicleMarker(
                        activeCommuterLocation,
                        dark: Theme.of(context).brightness == Brightness.dark,
                        semanticLabel: 'Commuter location',
                        compact: true,
                        semanticKey: const ValueKey(
                          'commuter-live-trip-marker',
                        ),
                      ),
                    if (activeRide != null && _rideDestinationPoint != null)
                      _destinationMarker(_rideDestinationPoint!),
                    for (final request in _nearbyRequests)
                      if (!isActiveRideCommuterRequest(request))
                        if (_coordinatePoint(
                              request['pickup_latitude'],
                              request['pickup_longitude'],
                            )
                            case final pickup?)
                          _photoMarker(
                            pickup,
                            _photoUrl(request['commuter_photo_path']),
                            Icons.trip_origin,
                            _kStateWaiting,
                            semanticKey: ValueKey(
                              'nearby-request-profile-marker-${request['request_id'] ?? request['id']}',
                            ),
                            semanticLabel: 'Nearby commuter request marker',
                            onTap: () => _showCommuterDetails(
                              request,
                              rideStatus:
                                  request['status'] as String? ?? 'Requested',
                            ),
                            label: _formatDistance(request['distance_meters']),
                          ),
                    for (final commuter in _nearbyCommuters)
                      if (activeRide == null ||
                          (_intValue(commuter['id']) != activeCommuterId &&
                              !isAtActivePickup(
                                commuter['latitude'],
                                commuter['longitude'],
                              )))
                        if (_coordinatePoint(
                              commuter['latitude'],
                              commuter['longitude'],
                            )
                            case final commuterLocation?)
                          _photoMarker(
                            commuterLocation,
                            _photoUrl(commuter['photo_path']),
                            Icons.person_pin,
                            _kStateWaiting,
                            semanticKey: ValueKey(
                              'nearby-commuter-profile-marker-${commuter['id']}',
                            ),
                            semanticLabel: 'Nearby commuter profile marker',
                            label: _formatDistance(commuter['distance_meters']),
                            onTap: () => _showCommuterDetails(
                              commuter,
                              rideStatus: 'Nearby',
                            ),
                          ),
                  ],
                  polylines: _activeRoutePolylines,
                  onTap: null,
                  height: mapHeight,
                  flush: true,
                ),
              ),
            ),

            // ---- Top scrim for legibility ----------------------------------
            if (!_thirdPersonViewActive && activeRide != null)
              _mobileMapTopScrim(context, top),

            if (activeRide == null && !_thirdPersonViewActive) ...[
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: _interceptMapPointers(
                  _buildRiderIdleHeader(context, top: top),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                top: top + 76,
                child: IgnorePointer(
                  child: Center(child: _buildRiderMapAreaBadge(context)),
                ),
              ),
            ] else if (!immersiveNavigation) ...[
              Positioned(
                left: menuLeft,
                top: top + 12,
                child: _interceptMapPointers(_riderMenuButton(size: 50)),
              ),
            ],

            // ---- Top-center: status pill -----------------------------------
            // The navigation card owns the top band in the third-person view,
            // and the trip card below it already says how long is left.
            if (!_thirdPersonViewActive && _activeRides.isNotEmpty)
              Positioned(
                top: top + 18,
                left: menuLeft + 64,
                right: 12,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: _riderStatusPill(),
                  ),
                ),
              ),

            // ---- Third-person: the turn ahead ------------------------------
            if (_thirdPersonViewActive && activeRide != null)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: _navigationCard(_navigationUpcoming),
              ),

            // Kept in the tree at a fixed position so the sheet below is never
            // re-created while a DraggableScrollableController is attached.
            Positioned(
              left: 14,
              right: 14,
              top: top + (_thirdPersonViewActive ? 182 : 122),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (!_thirdPersonViewActive)
                    if (_error case final error?)
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 340),
                        child: _MobileErrorBanner(
                          error,
                          onDismiss: _dismissDashboardError,
                        ),
                      ),
                  if (!_thirdPersonViewActive)
                    if (_locationHealth case final health?)
                      Padding(
                        padding: EdgeInsets.only(top: _error == null ? 0 : 8),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 340),
                          child: _LocationHintBanner(health),
                        ),
                      ),
                ],
              ),
            ),

            if (activeRide == null && !_thirdPersonViewActive)
              Positioned.fill(
                child: _interceptMapPointers(
                  _buildRiderIdleDashboardSheet(context),
                ),
              ),

            // ---- Third-person: time, distance, arrival ----------------------
            if (_thirdPersonViewActive &&
                (activeRide != null || _navigationTravelled != null))
              Positioned(
                key: const ValueKey('rider-navigation-trip-bar'),
                left: 12,
                right: 12,
                bottom:
                    MediaQuery.of(context).padding.bottom +
                    (activeRide != null && !immersiveNavigation
                        ? stageHeight * 0.35 + 12
                        : 12),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: _navigationTripBar(),
                  ),
                ),
              ),

            if (_thirdPersonViewActive && activeRide != null)
              Positioned(
                key: const ValueKey('rider-navigation-speed-badge'),
                left: 18,
                bottom: MediaQuery.of(context).padding.bottom + 88,
                child: Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF20242A),
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        (_rideSpeedMetersPerSecond * 2.2369362920544)
                            .round()
                            .clamp(0, 199)
                            .toString(),
                        key: const ValueKey('rider-navigation-speed-value'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          height: 1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'MPH',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 8,
                          height: 1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            if (_thirdPersonViewActive && activeRide != null)
              Positioned(
                key: const ValueKey('rider-navigation-vehicle-overlay'),
                left: 0,
                right: 0,
                bottom: stageHeight * 0.25,
                child: IgnorePointer(
                  child: Center(
                    child: SizedBox(
                      width: 58,
                      height: 58,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x4D000000),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: SizedBox(
                            width: 36,
                            height: 36,
                            child: DecoratedBox(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.transparent,
                              ),
                              child: Icon(
                                Icons.navigation,
                                key: ValueKey('rider-navigation-arrow-glyph'),
                                color:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Colors.white
                                    : Colors.black,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            if (_thirdPersonViewActive && activeRide != null)
              Positioned(
                key: const ValueKey('rider-navigation-scale-indicator'),
                left: 18,
                bottom: MediaQuery.of(context).padding.bottom + 148,
                child: IgnorePointer(
                  child: Builder(
                    builder: (context) {
                      final bottomInset =
                          MediaQuery.of(context).padding.bottom + 148;
                      final scale = _navigationScaleBarMetrics(
                        stageHeight: stageHeight,
                        bottomInset: bottomInset,
                      );
                      return Container(
                        key: const ValueKey('rider-navigation-scale-bar'),
                        width: scale.width,
                        padding: const EdgeInsets.only(bottom: 2),
                        decoration: const BoxDecoration(
                          border: Border(
                            left: BorderSide(color: Colors.black, width: 1),
                            right: BorderSide(color: Colors.black, width: 1),
                            bottom: BorderSide(color: Colors.black, width: 2),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x66FFFFFF),
                              blurRadius: 3,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        alignment: Alignment.bottomCenter,
                        child: Text(
                          scale.label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 10,
                            height: 1.25,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

            if (activeRide != null && !immersiveNavigation)
              Positioned(
                left: 10,
                right: 10,
                bottom: 0,
                height: stageHeight * 0.35,
                child: Container(
                  key: const ValueKey('rider-active-trip-sheet'),
                  decoration: BoxDecoration(
                    color: _raisedOf(context),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    border: Border.all(color: _hairlineOf(context)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 22,
                        offset: const Offset(0, -6),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    key: ValueKey(
                      'rider-trip-sheet-${_intValue(activeRide['id'])}',
                    ),
                    padding: EdgeInsets.fromLTRB(
                      10,
                      8,
                      10,
                      12 + MediaQuery.of(context).padding.bottom,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Center(
                          child: Container(
                            width: 38,
                            height: 4,
                            decoration: BoxDecoration(
                              color: _mutedOf(context).withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildRiderMapRideCard(activeRide),
                      ],
                    ),
                  ),
                ),
              ),

            // ---- Ride chat head --------------------------------------------
            // Last so the thread stays above the map controls.
            ?_mapChatStage(context, stageHeight: stageHeight),
          ],
        );
      },
    );
  }

  Widget _riderStatusPill() {
    final l = widget.locale;
    final activeRide = _activeRides.isEmpty ? null : _activeRides.first;
    final String text;
    final IconData icon;
    final Color accent;
    if (activeRide != null) {
      text = _riderStatusPillText(activeRide);
      icon = Icons.local_taxi;
      accent = _accentOf(context);
    } else if (!_approved) {
      text = _tr(l, 'pending_approval');
      icon = Icons.hourglass_top;
      accent = _kStateWaiting;
    } else if (_online) {
      final count = _nearbyRequests.length;
      text = count == 0
          ? _tr(l, 'looking_requests')
          : count == 1
          ? _tr(l, 'nearby_request', {'n': '$count'})
          : _tr(l, 'nearby_requests', {'n': '$count'});
      icon = Icons.wifi_tethering;
      accent = _kStateVehicle;
    } else {
      text = _tr(l, 'offline');
      icon = Icons.wifi_tethering_off;
      accent = _kStateOffline;
    }
    return _MobileTopPill(icon: icon, text: text, accent: accent);
  }

  // ---------------------------------------------------------------------------
  // THIRD-PERSON NAVIGATION
  // ---------------------------------------------------------------------------

  /// Metres of the leg already covered, or null when there is nothing for the
  /// vehicle to be placed on — no trip, no route, or no fix yet.
  double? get _navigationTravelled {
    final points = _routePoints;
    final position = _currentLocation;
    if (points == null || position == null) return null;
    return _routeTravelledMeters(points, position);
  }

  /// The leg still ahead, in metres: the router's own figure once the vehicle
  /// is placed on the line, and the whole line as the ETA measures it before
  /// that.
  double? get _navigationRemainingMeters {
    final travelled = _navigationTravelled;
    final total = _navigationRoute.meters;
    if (travelled != null && total > 0) return max(0.0, total - travelled);
    return _routeMeters;
  }

  ({double width, String label}) _navigationScaleBarMetrics({
    required double stageHeight,
    required double bottomInset,
  }) {
    final camera = _mapController.camera;
    final latitude = (_currentLocation?.latitude ?? 0).abs().clamp(0, 85);
    var metersPerPixel =
        156543.03392 * cos(latitude * pi / 180) / pow(2, camera.zoom) / 1.12;
    final mapSize = camera.nonRotatedSize;
    if (_mapReady &&
        mapSize.width.isFinite &&
        mapSize.height.isFinite &&
        mapSize.width > 0 &&
        mapSize.height > 0) {
      const samplePixels = 100.0;
      final scaleCenter = Offset(18 + 23, stageHeight - bottomInset - 148 + 8);
      final firstMapPoint = _navigationPerspectiveViewportToMap(
        scaleCenter,
        mapSize,
      );
      final secondMapPoint = _navigationPerspectiveViewportToMap(
        scaleCenter + const Offset(samplePixels, 0),
        mapSize,
      );
      final firstLocation = camera.screenOffsetToLatLng(firstMapPoint);
      final secondLocation = camera.screenOffsetToLatLng(secondMapPoint);
      final sampleMeters = Geolocator.distanceBetween(
        firstLocation.latitude,
        firstLocation.longitude,
        secondLocation.latitude,
        secondLocation.longitude,
      );
      if (sampleMeters.isFinite && sampleMeters > 0) {
        metersPerPixel = sampleMeters / samplePixels;
      }
    }

    final targetMeters = metersPerPixel * 46;
    final magnitude = pow(10, (log(targetMeters) / ln10).floor()).toDouble();
    final normalized = targetMeters / magnitude;
    final nice = normalized >= 5
        ? 5
        : normalized >= 2
        ? 2
        : 1;
    final scaleMeters = (nice * magnitude).toDouble();
    final width = (scaleMeters / metersPerPixel).clamp(32, 96).toDouble();
    final label = scaleMeters >= 1000
        ? '${(scaleMeters / 1000).toStringAsFixed(scaleMeters >= 10000 ? 0 : 1).replaceAll('.0', '')} km'
        : '${scaleMeters.round()} m';
    return (width: width, label: label);
  }

  /// The turn the vehicle has not taken yet, and the one after that.
  ({NavigationStep turn, NavigationStep? ahead})? get _navigationUpcoming {
    if (!_thirdPersonViewActive) return null;
    final travelled = _navigationTravelled;
    if (travelled == null) return null;
    final steps = _navigationRoute.steps;
    for (var index = 0; index < steps.length; index++) {
      if (steps[index].metersFromStart <= travelled) continue;
      return (
        turn: steps[index],
        ahead: index + 1 < steps.length ? steps[index + 1] : null,
      );
    }
    return null;
  }

  Marker _riderSelfLocationMarker(LatLng point) => commuterYouMapMarker(
    point: point,
    dark: Theme.of(context).brightness == Brightness.dark,
    semanticLabel: 'Your location',
    semanticKey: const ValueKey('rider-self-location-marker'),
  );

  /// The vehicle as the navigation view draws it: a screen-up chevron.
  ///
  /// The camera rotates the map until the vehicle's heading points up.
  /// flutter_map markers stay screen-aligned, so rotating this icon again would
  /// double-apply the heading and make its direction wrong.
  Marker _navigationVehicleMarker(
    LatLng point, {
    String semanticLabel = 'Rider location',
    Key semanticKey = const ValueKey('rider-live-trip-marker'),
    bool compact = false,
    required bool dark,
  }) => Marker(
    point: point,
    width: compact ? 36 : 44,
    height: compact ? 36 : 44,
    child: Semantics(
      key: semanticKey,
      label: semanticLabel,
      child: Container(
        width: compact ? 36 : 44,
        height: compact ? 36 : 44,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x4D000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Container(
          width: compact ? 28 : 34,
          height: compact ? 28 : 34,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.transparent,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.navigation,
            key: ValueKey('rider-navigation-arrow-glyph'),
            color: dark ? const Color(0xFF101010) : Colors.black,
            size: compact ? 16 : 20,
          ),
        ),
      ),
    ),
  );

  /// The turn ahead, laid out the way a trip card lays one out: the arrow, the
  /// street it puts you on, and a quiet line about the one after that.
  String _formatNavigationDistance(double metres) {
    if (metres < 1000) {
      final rounded = metres < 100
          ? metres.roundToDouble()
          : (metres / 10).round() * 10;
      return '${rounded.toInt()} m';
    }
    final miles = metres / 1609.344;
    if (miles < 10) return '${miles.toStringAsFixed(1)} mi';
    return '${miles.round()} mi';
  }

  Widget _navigationCard(
    ({NavigationStep turn, NavigationStep? ahead})? upcoming,
  ) {
    final turn = upcoming?.turn;
    final ahead = upcoming?.ahead;
    final travelled = _navigationTravelled;
    final distanceBeforeTurn = turn == null || travelled == null
        ? null
        : max(0.0, turn.metersFromStart - travelled);
    final road = turn == null ? '' : turn.roadName.trim();
    final safeTop = MediaQuery.of(context).padding.top;
    return Container(
      key: const ValueKey('rider-navigation-guidance-band'),
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, safeTop + 8, 16, 10),
      decoration: const BoxDecoration(
        color: Colors.black,
        border: Border(bottom: BorderSide(color: Color(0xFF20252A))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 54,
            height: 54,
            child: Icon(
              turn == null ? Icons.navigation_outlined : _turnIconFor(turn),
              color: Colors.white,
              size: 44,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (distanceBeforeTurn != null)
                  Text(
                    _formatNavigationDistance(distanceBeforeTurn),
                    key: const ValueKey('rider-navigation-turn-distance'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      height: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                if (distanceBeforeTurn != null) const SizedBox(height: 5),
                Text(
                  turn == null
                      ? 'Loading turn guidance'
                      : _maneuverText(turn, ahead),
                  key: const ValueKey('rider-navigation-turn-name'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: road.isEmpty && turn != null
                        ? Colors.cyanAccent.shade100
                        : Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Time left, distance left and the clock reading at the far end — with the
  /// control that leaves the view again.
  Widget _navigationTripBar() {
    final metres = _navigationRemainingMeters;
    final minutes = metres == null ? null : _legMinutes(metres);
    final clock = minutes == null
        ? null
        : _clockText(
            DateTime.now().add(Duration(seconds: (minutes * 60).round())),
          );
    return Container(
      key: const ValueKey('rider-navigation-trip-bar-card'),
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 64),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  clock ?? 'Calculating ETA',
                  key: const ValueKey('rider-navigation-arrival-time'),
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    height: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  [
                    if (minutes != null) _etaText(minutes),
                    if (metres != null) _formatDistance(metres),
                  ].join('   ·   '),
                  key: const ValueKey('rider-navigation-trip-summary'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Tooltip(
            message: 'Close third-person view',
            child: InkWell(
              onTap: () => _setThirdPersonView(false),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.black54, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _riderStatusPillText(Map<String, dynamic> activeRide) {
    return switch (activeRide['status']) {
      'Scheduled' =>
        'Pickup scheduled for ${_parseUtcTimestamp(activeRide['scheduled_pickup_at']) == null ? 'soon' : _formatScheduledPickup(_parseUtcTimestamp(activeRide['scheduled_pickup_at'])!)}',
      'Accepted' => _withEta('Heading to pickup'),
      'Arriving' => 'Waiting at pickup',
      'In Progress' => _withEta('Trip to destination'),
      _ => 'Ride in progress',
    };
  }

  Widget _riderReceivedRatingCard(Map<String, dynamic> ride) {
    final rating = _intValue(ride['rider_rating']);
    return _IoCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(Icons.star_rounded, color: Colors.amber.shade700, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Passenger rated this ride',
              style: TextStyle(
                color: _inkOf(context),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            '$rating / 5',
            style: TextStyle(
              color: _accentOf(context),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SHEETS
  // ---------------------------------------------------------------------------
  void _showRiderMenu() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: _surfaceOf(context),
      elevation: 0,
      shape: _kModalSheetShape,
      builder: (sheetContext) {
        return _MobileAccountSheet(
          name: _displayName,
          roleLabel: 'Rider account',
          darkMode: widget.darkMode,
          onToggleTheme: widget.onToggleTheme,
          onRefresh: () => unawaited(_refresh()),
          onNotifications: _openNotifications,
          onSignOut: () => unawaited(_signOut()),
          extras: [
            // The sheet is built once and does not hear about the dashboard
            // changing underneath it, so it keeps its own copy of the switch.
            StatefulBuilder(
              builder: (sheetContext, rebuildSheet) => _ThirdPersonPreference(
                enabled: _thirdPersonViewActive,
                onChanged: (value) {
                  rebuildSheet(() => _setThirdPersonView(value));
                  // Turning the view on is a request to see it, and the sheet
                  // is the thing standing between the Rider and the map.
                  if (value) Navigator.of(sheetContext).pop();
                },
              ),
            ),
            const SizedBox(height: 10),
            _MobileMenuKey(
              icon: Icons.directions_car_outlined,
              title: 'Vehicle information',
              subtitle: 'Add your vehicle and submit for approval',
              onTap: _busy
                  ? null
                  : () {
                      Navigator.of(sheetContext).pop();
                      unawaited(_addVehicle());
                    },
            ),
          ],
        );
      },
    );
  }

  void _showRequestsSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: _surfaceOf(context),
      elevation: 0,
      shape: _kModalSheetShape,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MobileSheetHeading(
                  title: 'Nearby requests',
                  subtitle: _online
                      ? 'Accept a request to start the trip.'
                      : 'Go online to see nearby requests.',
                  trailing: _MobileCountChip(
                    icon: Icons.local_taxi,
                    label: '${_nearbyRequests.length}',
                  ),
                ),
                const SizedBox(height: 14),
                if (_nearbyRequests.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        _online
                            ? 'No nearby requests yet. Stay online and they will appear here.'
                            : 'Go online to see nearby requests.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final request in _nearbyRequests)
                          _buildRequestCard(request),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // REQUEST CARD
  // ---------------------------------------------------------------------------
  Widget _buildRequestCard(Map<String, dynamic> request) {
    final id = _intValue(request['id']);
    final distance = request['distance_meters'];
    final commuterName = request['commuter_first_name'] as String?;
    final accent = _accentOf(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: _IoCard(
        radius: 24,
        padding: EdgeInsets.zero,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _raisedOf(context),
                _raisedOf(context).withValues(alpha: 0.95),
              ],
            ),
            border: Border.all(
              color: accent.withValues(alpha: 0.12),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.08),
                blurRadius: 16,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: _loOf(context).withValues(alpha: 0.06),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with avatar/badge and distance
                Row(
                  children: [
                    _commuterAvatarControl(request),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            commuterName ?? 'New Request',
                            style: TextStyle(
                              color: _inkOf(context),
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Request #$id',
                            style: TextStyle(
                              color: _mutedOf(context),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (distance != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.2),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.near_me_rounded,
                              color: accent,
                              size: 15,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '$distance m',
                              style: TextStyle(
                                color: accent,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),

                Align(
                  alignment: Alignment.centerLeft,
                  child: RideRequestExpiryIndicator(
                    requestId: id,
                    expiresAt: _requestExpiryAt(request),
                    compact: true,
                    labelBuilder: (seconds) => '$seconds seconds left',
                    onExpired: () => unawaited(_refreshNearbyRequests()),
                  ),
                ),
                const SizedBox(height: 12),

                // Route visualization
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _surfaceOf(context).withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _hairlineOf(context).withValues(alpha: 0.4),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      _riderRequestPoint(
                        icon: Icons.trip_origin_rounded,
                        label:
                            request['pickup_label'] as String? ??
                            'Pickup ${_coordinateTextFromValues(request['pickup_latitude'], request['pickup_longitude'])}',
                        isPickup: true,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 10,
                          top: 6,
                          bottom: 6,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 2.5,
                              height: 20,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    accent.withValues(alpha: 0.4),
                                    accent.withValues(alpha: 0.15),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _riderRequestPoint(
                        icon: Icons.location_on_rounded,
                        label:
                            request['destination_label'] as String? ??
                            'Destination ${_coordinateTextFromValues(request['destination_latitude'], request['destination_longitude'])}',
                        isPickup: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : () => _rejectRequest(request),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          foregroundColor: _mutedOf(context),
                          backgroundColor: _surfaceOf(context)
                              .withValues(alpha: 0.4),
                          side: BorderSide(
                            color: _hairlineOf(context).withValues(alpha: 0.5),
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.close_rounded, size: 20),
                        label: const Text(
                          'Decline',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: Builder(
                        builder: (context) {
                          final instantBlocked =
                              request['scheduled_pickup_at'] == null &&
                              _hasImminentScheduledRide;
                          return FilledButton.icon(
                            onPressed: (_busy || instantBlocked)
                                ? null
                                : () => _acceptRequest(request),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              backgroundColor: accent,
                              foregroundColor: _onAccentOf(context),
                              elevation: 0,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: Icon(
                              instantBlocked
                                  ? Icons.schedule_rounded
                                  : Icons.check_circle_rounded,
                              size: 22,
                            ),
                            label: Text(
                              instantBlocked
                                  ? 'Scheduled ride soon'
                                  : 'Accept Ride',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _riderRequestPoint({
    required IconData icon,
    required String label,
    required bool isPickup,
  }) {
    final accent = _accentOf(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isPickup
                ? accent.withValues(alpha: 0.15)
                : accent.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: accent.withValues(alpha: isPickup ? 0.3 : 0.2),
              width: 1.5,
            ),
          ),
          child: Center(child: Icon(icon, size: 18, color: accent)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              label,
              style: TextStyle(
                color: _inkOf(context),
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // RIDER IDLE DASHBOARD (rider-dashboard.mp4 19-25s)
  // ---------------------------------------------------------------------------

  String _riderTimeGreeting() {
    final hour = DateTime.now().hour;
    final rawFirst = widget.user['first_name'];
    final firstName = rawFirst is String && rawFirst.trim().isNotEmpty
        ? rawFirst.trim()
        : (_displayName.isEmpty ? 'Rider' : _displayName.split(' ').first);
    final part = hour < 12
        ? 'Good morning'
        : hour < 18
        ? 'Good afternoon'
        : 'Good evening';
    return '$part, $firstName';
  }

  String _riderShortAreaName() {
    final raw = _riderCurrentLocationLabel?.trim() ?? '';
    if (raw.isEmpty) return 'your area';
    final first = raw.split(',').first.trim();
    return first.isEmpty ? 'your area' : first;
  }

  _RiderDashboardStats _computeRiderDashboardStats() {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final dayCounts = List<int>.filled(7, 0);
    final dayLabels = List<String>.filled(7, '');
    const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    for (var i = 0; i < 7; i++) {
      final date = todayStart.subtract(Duration(days: 6 - i));
      dayLabels[i] = weekdayNames[date.weekday - 1];
    }

    var completedFromList = 0;
    var cancelledFromList = 0;
    var ratingSum = 0.0;
    var ratingCount = 0;

    for (final ride in _rides) {
      final status = normalizeRideStatus(ride['status']);
      if (status == 'Completed') {
        completedFromList++;
        final stamp =
            _parseUtcTimestamp(ride['completed_at'])?.toLocal() ??
            _parseUtcTimestamp(ride['updated_at'])?.toLocal() ??
            _parseUtcTimestamp(ride['created_at'])?.toLocal();
        if (stamp != null) {
          final rideDay = DateTime(stamp.year, stamp.month, stamp.day);
          final diff = todayStart.difference(rideDay).inDays;
          if (diff >= 0 && diff < 7) {
            dayCounts[6 - diff]++;
          }
        }
      } else if (status == 'Cancelled') {
        cancelledFromList++;
      }
      final rating = _doubleValue(ride['rider_rating']);
      if (rating > 0) {
        ratingSum += rating;
        ratingCount++;
      }
    }

    final completed = max(_completedRideCount, completedFromList);
    final cancelled = max(_cancelledRideCount, cancelledFromList);
    final total = max(_rideHistoryTotalCount, max(_rides.length, completed + cancelled));
    final closed = completed + cancelled;
    final completionPct = closed == 0 ? 100 : ((completed / closed) * 100).round();
    final cancellationPct = closed == 0 ? 0 : ((cancelled / closed) * 100).round();
    final weekTrips = dayCounts.fold<int>(0, (sum, c) => sum + c);
    final avgRating = ratingCount == 0 ? 0.0 : ratingSum / ratingCount;

    return _RiderDashboardStats(
      dayLabels: dayLabels,
      dayCounts: dayCounts,
      todayTrips: dayCounts[6],
      weekTrips: weekTrips,
      totalTrips: total,
      completedTrips: completed,
      completionPct: completionPct,
      cancellationPct: cancellationPct,
      averageRating: avgRating,
    );
  }

  Widget _buildRiderIdleHeader(BuildContext context, {required double top}) {
    final unread = _notifications
        .where((message) => message['read_at'] == null)
        .length;
    final statusColor = !_approved
        ? _kStateWaiting
        : _online
        ? _kStateVehicle
        : _kStateOffline;
    final statusLabel = !_approved
        ? 'Pending approval'
        : _online
        ? 'Online'
        : 'Offline';

    return Container(
      padding: EdgeInsets.fromLTRB(16, top + 10, 16, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _raisedOf(context).withValues(alpha: 0.94),
            _raisedOf(context).withValues(alpha: 0.72),
            _raisedOf(context).withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.68, 1.0],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _riderTimeGreeting(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _inkOf(context),
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      statusLabel,
                      style: TextStyle(
                        color: _mutedOf(context),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _NotificationBell(unreadCount: unread, onTap: _openNotifications),
          const SizedBox(width: 8),
          _riderMenuButton(size: 44),
        ],
      ),
    );
  }

  Widget _buildRiderMapAreaBadge(BuildContext context) {
    final area = _riderShortAreaName();
    final hasRequests = _nearbyRequests.isNotEmpty;
    final dotColor = hasRequests
        ? _kRiderGold
        : _online
        ? _kStateVehicle
        : _kStateOffline;
    final label = hasRequests
        ? '${_nearbyRequests.length} nearby · $area'
        : _online
        ? 'Live · $area'
        : 'Offline · $area';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF14181F).withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: dotColor.withValues(alpha: 0.6), blurRadius: 6),
              ],
            ),
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiderIdleDashboardSheet(BuildContext context) {
    final stats = _computeRiderDashboardStats();
    final area = _riderShortAreaName();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? _surfaceOf(context) : const Color(0xFFFAFBFD);
    final tenure = _accountTenureLabel(widget.user['created_at']);

    return DraggableScrollableSheet(
      initialChildSize: 0.58,
      minChildSize: 0.26,
      maxChildSize: 0.92,
      snap: true,
      snapSizes: const [0.28, 0.58, 0.92],
      builder: (context, scrollController) {
        return Container(
          key: const ValueKey('rider-ride-progress'),
          decoration: BoxDecoration(
            color: _raisedOf(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(top: BorderSide(color: _hairlineOf(context))),
            boxShadow: [
              BoxShadow(
                color: _loOf(context).withValues(alpha: isDark ? 0.45 : 0.16),
                blurRadius: 24,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          child: ListView(
            controller: scrollController,
            padding: EdgeInsets.fromLTRB(
              18,
              10,
              18,
              MediaQuery.of(context).padding.bottom + 24,
            ),
            children: [
              // Grab handle
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: _mutedOf(context).withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),

              // Area headline + subtitle
              Text(
                _online || _nearbyRequests.isNotEmpty
                    ? 'Busy near $area'
                    : 'Ready near $area',
                style: TextStyle(
                  color: _inkOf(context),
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                _nearbyRequests.isNotEmpty
                    ? '${_nearbyRequests.length} passenger request${_nearbyRequests.length == 1 ? '' : 's'} nearby · Tap Ride requests to accept'
                    : _online
                    ? 'Online and visible · ${_nearbyCommuters.length} passenger${_nearbyCommuters.length == 1 ? '' : 's'} nearby'
                    : 'Tap Go online to start receiving nearby passenger requests',
                style: TextStyle(
                  color: _mutedOf(context),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 14),

              // Primary Go online / Go offline CTA
              if (!_online)
                SizedBox(
                  height: 50,
                  child: FilledButton.icon(
                    key: const ValueKey('rider-map-go-online-button'),
                    onPressed: _busy
                        ? null
                        : () {
                            _permissionPromptUsed = false;
                            unawaited(_changeAvailability());
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: _kRiderGold,
                      foregroundColor: _kRiderGoldInk,
                      disabledBackgroundColor: _kRiderGold.withValues(
                        alpha: 0.45,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.1,
                      ),
                    ),
                    icon: const Icon(Icons.bolt_rounded, size: 20),
                    label: const Text('Go online'),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: FilledButton.icon(
                          onPressed: _busy
                              ? null
                              : () => unawaited(_goOfflineFromMenu()),
                          style: FilledButton.styleFrom(
                            backgroundColor: _kStateVehicle,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          icon: const Icon(Icons.sensors_rounded, size: 19),
                          label: const Text('Online · Go offline'),
                        ),
                      ),
                    ),
                    if (_nearbyRequests.isNotEmpty) ...[
                      const SizedBox(width: 10),
                      SizedBox(
                        height: 50,
                        child: FilledButton(
                          onPressed: _showRequestsSheet,
                          style: FilledButton.styleFrom(
                            backgroundColor: _kRiderGold,
                            foregroundColor: _kRiderGoldInk,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            '${_nearbyRequests.length} req',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              const SizedBox(height: 16),

              // Recent completed trip banner (if within closure notice window)
              if (_finishedRide != null) ...[
                _buildRideSuccessCard(),
                if (_finishedRide?['rider_rating'] != null) ...[
                  const SizedBox(height: 8),
                  _riderReceivedRatingCard(_finishedRide!),
                ],
                const SizedBox(height: 16),
              ],

              // Load balance & 7-day activity chart card (00:20 - 00:22)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _hairlineOf(context)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Load balance',
                                style: TextStyle(
                                  color: _mutedOf(context),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '₱$_pointsBalance',
                                style: TextStyle(
                                  color: _inkOf(context),
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.8,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    stats.todayTrips > 0
                                        ? Icons.trending_up_rounded
                                        : Icons.schedule_rounded,
                                    size: 14,
                                    color: stats.todayTrips > 0
                                        ? _kStateVehicle
                                        : _mutedOf(context),
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      stats.todayTrips > 0
                                          ? '${stats.todayTrips} trip${stats.todayTrips == 1 ? '' : 's'} completed today'
                                          : 'Ready for today\'s first trip',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: stats.todayTrips > 0
                                            ? _kStateVehicle
                                            : _mutedOf(context),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () => _selectTab(_kNavLoad),
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Week ${stats.weekTrips} trips',
                                  style: TextStyle(
                                    color: _inkOf(context),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 16,
                                  color: _mutedOf(context),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _RiderWeeklyBarChart(
                      labels: stats.dayLabels,
                      counts: stats.dayCounts,
                    ),
                    const SizedBox(height: 14),
                    const _IoSeparator(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _RiderSummaryStat(
                          label: 'Trips',
                          value: '${stats.totalTrips}',
                        ),
                        _RiderSummaryStat(
                          label: 'Completed',
                          value: '${stats.completedTrips}',
                        ),
                        _RiderSummaryStat(
                          label: 'Nearby',
                          value: '${_nearbyRequests.length}',
                          alignEnd: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Milestones / Quests this week (00:23)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Milestones this week',
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _selectTab(_kNavHistory),
                    style: TextButton.styleFrom(
                      foregroundColor: _mutedOf(context),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'See all',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _hairlineOf(context)),
                ),
                child: Column(
                  children: [
                    _RiderMilestoneRow(
                      icon: Icons.emoji_events_outlined,
                      title: 'Complete 5 trips',
                      current: stats.weekTrips,
                      target: 5,
                    ),
                    const _IoSeparator(),
                    _RiderMilestoneRow(
                      icon: Icons.bolt_rounded,
                      title: 'Complete 15 trips',
                      current: stats.weekTrips,
                      target: 15,
                    ),
                    const _IoSeparator(),
                    _RiderMilestoneRow(
                      icon: Icons.local_fire_department_outlined,
                      title: 'Complete 30 trips',
                      current: stats.weekTrips,
                      target: 30,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Your standing (00:24)
              Text(
                'Your standing',
                style: TextStyle(
                  color: _inkOf(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _hairlineOf(context)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _RiderStandingColumn(
                            label: 'Rating',
                            value: stats.averageRating > 0
                                ? stats.averageRating.toStringAsFixed(2)
                                : 'New',
                            showStar: true,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 36,
                          color: _hairlineOf(context),
                        ),
                        Expanded(
                          child: _RiderStandingColumn(
                            label: 'Completion',
                            value: '${stats.completionPct}%',
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 36,
                          color: _hairlineOf(context),
                        ),
                        Expanded(
                          child: _RiderStandingColumn(
                            label: 'Cancellation',
                            value: '${stats.cancellationPct}%',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const _IoSeparator(),
                    const SizedBox(height: 10),
                    Text(
                      '${stats.totalTrips} lifetime trip${stats.totalTrips == 1 ? '' : 's'} · ${tenure ?? 'Rider account'}',
                      style: TextStyle(
                        color: _mutedOf(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Ways to earn (00:24)
              Text(
                'Ways to earn',
                style: TextStyle(
                  color: _inkOf(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _RiderWayCard(
                      imageAsset: 'assets/motorider.png',
                      fallbackIcon: Icons.two_wheeler_rounded,
                      title: 'Ride requests',
                      subtitle: _nearbyRequests.isEmpty
                          ? 'Passengers'
                          : '${_nearbyRequests.length} nearby',
                      onTap: _showRequestsSheet,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _RiderWayCard(
                      imageAsset: 'assets/reserve.png',
                      fallbackIcon: Icons.calendar_month_rounded,
                      title: 'Scheduled rides',
                      subtitle: 'Bookings',
                      onTap: _showBookingsCalendar,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

const Color _kRiderGold = Color(0xFFF5A623);
const Color _kRiderGoldInk = Color(0xFF14171D);

class _RiderDashboardStats {
  const _RiderDashboardStats({
    required this.dayLabels,
    required this.dayCounts,
    required this.todayTrips,
    required this.weekTrips,
    required this.totalTrips,
    required this.completedTrips,
    required this.completionPct,
    required this.cancellationPct,
    required this.averageRating,
  });

  final List<String> dayLabels;
  final List<int> dayCounts;
  final int todayTrips;
  final int weekTrips;
  final int totalTrips;
  final int completedTrips;
  final int completionPct;
  final int cancellationPct;
  final double averageRating;
}

class _RiderWeeklyBarChart extends StatefulWidget {
  const _RiderWeeklyBarChart({required this.labels, required this.counts});

  final List<String> labels;
  final List<int> counts;

  @override
  State<_RiderWeeklyBarChart> createState() => _RiderWeeklyBarChartState();
}

class _RiderWeeklyBarChartState extends State<_RiderWeeklyBarChart> {
  int _selected = 6;

  @override
  Widget build(BuildContext context) {
    final maxCount = widget.counts.fold<int>(0, max);
    final ceiling = max(4, ((maxCount + 1) ~/ 2) * 2);
    final avg =
        widget.counts.fold<int>(0, (sum, c) => sum + c) / widget.counts.length;
    final avgRatio = (avg / ceiling).clamp(0.0, 1.0);
    final selectedIndex = _selected.clamp(0, widget.counts.length - 1);
    final selectedCount = widget.counts[selectedIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 126,
          child: Stack(
            children: [
              // Subtle horizontal grid lines + right scale ticks
              Positioned.fill(
                bottom: 24,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _gridLine(context, '$ceiling'),
                    _gridLine(context, '${ceiling ~/ 2}'),
                    _gridLine(context, '0'),
                  ],
                ),
              ),
              // Average baseline marker
              if (avg > 0)
                Positioned(
                  left: 0,
                  right: 26,
                  bottom: 24 + avgRatio * 74,
                  child: Container(
                    height: 1,
                    color: _mutedOf(context).withValues(alpha: 0.35),
                  ),
                ),
              // Interactive bars
              Positioned.fill(
                right: 28,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < widget.counts.length; i++)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _selected = i),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (i == selectedIndex)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 5),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF14181F),
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  child: Text(
                                    '$selectedCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                )
                              else
                                const SizedBox(height: 23),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                width: 20,
                                height: max(
                                  8.0,
                                  (widget.counts[i] / ceiling).clamp(0.0, 1.0) *
                                      74.0,
                                ),
                                decoration: BoxDecoration(
                                  color: i == selectedIndex
                                      ? _kRiderGold
                                      : _kRiderGold.withValues(alpha: 0.32),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                widget.labels[i],
                                style: TextStyle(
                                  color: i == selectedIndex
                                      ? _inkOf(context)
                                      : _mutedOf(context),
                                  fontSize: 10.5,
                                  fontWeight: i == selectedIndex
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              width: 14,
              height: 2,
              decoration: BoxDecoration(
                color: _mutedOf(context).withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '7-day average (${avg.toStringAsFixed(1)} trips/day)',
              style: TextStyle(
                color: _mutedOf(context),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _gridLine(BuildContext context, String tick) => Row(
    children: [
      Expanded(
        child: Container(
          height: 1,
          color: _hairlineOf(context).withValues(alpha: 0.7),
        ),
      ),
      const SizedBox(width: 6),
      SizedBox(
        width: 20,
        child: Text(
          tick,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: _mutedOf(context),
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}

class _RiderSummaryStat extends StatelessWidget {
  const _RiderSummaryStat({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: _mutedOf(context),
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            color: _inkOf(context),
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
      ],
    ),
  );
}

class _RiderMilestoneRow extends StatelessWidget {
  const _RiderMilestoneRow({
    required this.icon,
    required this.title,
    required this.current,
    required this.target,
  });

  final IconData icon;
  final String title;
  final int current;
  final int target;

  @override
  Widget build(BuildContext context) {
    final done = current >= target;
    final progress = (current / target).clamp(0.0, 1.0);
    final remaining = max(0, target - current);
    final tone = done ? _kStateVehicle : _kRiderGold;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 19, color: tone),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: _inkOf(context),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      done ? 'Done' : '$current/$target',
                      style: TextStyle(
                        color: done ? _kStateVehicle : _kRiderGold,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    color: tone,
                    backgroundColor: _hairlineOf(context),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  done
                      ? 'Weekly milestone completed'
                      : '$remaining more trip${remaining == 1 ? '' : 's'} to reach goal',
                  style: TextStyle(
                    color: _mutedOf(context),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RiderStandingColumn extends StatelessWidget {
  const _RiderStandingColumn({
    required this.label,
    required this.value,
    this.showStar = false,
  });

  final String label;
  final String value;
  final bool showStar;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        label,
        style: TextStyle(
          color: _mutedOf(context),
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 4),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              color: _inkOf(context),
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
          if (showStar) ...[
            const SizedBox(width: 3),
            const Icon(Icons.star_rounded, size: 17, color: _kRiderGold),
          ],
        ],
      ),
    ],
  );
}

class _RiderWayCard extends StatelessWidget {
  const _RiderWayCard({
    required this.imageAsset,
    required this.fallbackIcon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String imageAsset;
  final IconData fallbackIcon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _IoCard(
    radius: 18,
    onTap: onTap,
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: SizedBox(
            height: 54,
            child: Image.asset(
              imageAsset,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) =>
                  Icon(fallbackIcon, size: 34, color: _inkOf(context)),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: _inkOf(context),
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: _mutedOf(context),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

/// The Rider's own map-view setting, kept on the device the same way the map
/// chat and theme are. Turn guidance appears when there is an active ride.
class _ThirdPersonPreference extends StatelessWidget {
  const _ThirdPersonPreference({
    required this.enabled,
    required this.onChanged,
  });

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => _IoCard(
    radius: 18,
    padding: EdgeInsets.zero,
    child: SwitchListTile(
      value: enabled,
      onChanged: onChanged,
      secondary: Icon(
        enabled ? Icons.navigation : Icons.explore_outlined,
        color: _accentOf(context),
      ),
      title: const Text('Third-person view'),
      subtitle: Text(
        enabled
            ? 'The map follows your heading. Turn guidance and time left appear '
                  'during an active ride.'
            : 'Follow your heading on the map. Turn guidance and time left '
                  'appear during an active ride.',
        style: TextStyle(color: _mutedOf(context)),
      ),
    ),
  );
}
