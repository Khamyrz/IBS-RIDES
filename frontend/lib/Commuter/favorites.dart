part of '../main.dart';

class CommuterFavoritesPage extends StatelessWidget {
  const CommuterFavoritesPage({
    required this.savedPlaces,
    required this.onBackToHome,
    required this.onRoute,
    required this.onRemove,
    this.homeDistanceMeters,
    this.completedRides = const [],
    super.key,
  });

  final List<Map<String, dynamic>> savedPlaces;
  final VoidCallback onBackToHome;
  final ValueChanged<Map<String, dynamic>> onRoute;
  final Future<bool> Function(Map<String, dynamic>) onRemove;
  final double? homeDistanceMeters;
  final List<Map<String, dynamic>> completedRides;

  List<Map<String, dynamic>> _tripsAtPlace(Map<String, dynamic> place) {
    final latitude = _coordinate(place['latitude']);
    final longitude = _coordinate(place['longitude']);
    if (latitude == null || longitude == null) return const [];

    return completedRides.where((ride) {
      if ('${ride['status']}'.trim().toLowerCase() != 'completed') {
        return false;
      }
      return _rideEndpointMatches(ride, 'pickup', latitude, longitude) ||
          _rideEndpointMatches(ride, 'destination', latitude, longitude);
    }).toList(growable: false);
  }

  bool _rideEndpointMatches(
    Map<String, dynamic> ride,
    String endpoint,
    double latitude,
    double longitude,
  ) {
    final rideLatitude = _coordinate(ride['${endpoint}_latitude']);
    final rideLongitude = _coordinate(ride['${endpoint}_longitude']);
    if (rideLatitude == null || rideLongitude == null) return false;
    return Geolocator.distanceBetween(
          latitude,
          longitude,
          rideLatitude,
          rideLongitude,
        ) <=
        100;
  }

  double? _coordinate(Object? value) {
    final coordinate = value is num ? value.toDouble() : double.tryParse('$value');
    return coordinate != null && coordinate.isFinite ? coordinate : null;
  }

  double? _averageFareFor(List<Map<String, dynamic>> trips) {
    final fares = <double>[];
    for (final ride in trips) {
      final value =
          ride['fare_amount'] ??
          ride['fare'] ??
          ride['total_fare'] ??
          ride['amount'];
      final fare = value is num ? value.toDouble() : double.tryParse('$value');
      if (fare != null && fare.isFinite && fare >= 0) fares.add(fare);
    }
    if (fares.isEmpty) return null;
    return fares.reduce((total, fare) => total + fare) / fares.length;
  }

  Map<String, dynamic>? get _homePlace {
    for (final place in savedPlaces) {
      final name = place['name'];
      if (name is String && name.trim().toLowerCase() == 'home') {
        return place;
      }
    }
    return null;
  }

  String _placeLabel(Map<String, dynamic> place) {
    final label = place['label'];
    if (label is String && label.trim().isNotEmpty) return label.trim();
    final name = place['name'];
    return name is String ? name.trim() : 'Saved place';
  }

  String _placeName(Map<String, dynamic> place) {
    final name = place['name'];
    return name is String && name.trim().isNotEmpty
        ? name.trim()
        : 'Saved place';
  }

  @override
  Widget build(BuildContext context) {
    final home = _homePlace;
    final others = savedPlaces
        .where((place) {
          final name = place['name'];
          return name is! String || name.trim().toLowerCase() != 'home';
        })
        .toList(growable: false);

    return Container(
      key: const ValueKey('commuter-favorites-page'),
      color: _surfaceOf(context),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Row(
              children: [
                IconButton(
                  key: const ValueKey('commuter-favorites-back'),
                  tooltip: 'Back to Home',
                  onPressed: onBackToHome,
                  icon: const Icon(Icons.arrow_back_rounded),
                  color: _inkOf(context),
                ),
                const SizedBox(width: 6),
                Text(
                  'Saved locations',
                  style: TextStyle(
                    color: _inkOf(context),
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (home != null) ...[
              _homeFeatureCard(context, home),
              const SizedBox(height: 12),
              Center(child: _placeActions(context, home)),
            ],
            if (savedPlaces.isEmpty) ...[
              const SizedBox(height: 64),
              Center(
                child: _IoCard(
                  radius: 22,
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _IoKey(
                        icon: Icons.location_off_outlined,
                        tone: _accentOf(context),
                        size: 52,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'No saved locations',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _inkOf(context),
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Your saved locations will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _mutedOf(context),
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                        key: const ValueKey('commuter-favorites-empty-home'),
                        onPressed: onBackToHome,
                        style: FilledButton.styleFrom(
                          backgroundColor: _accentOf(context),
                          foregroundColor: _onAccentOf(context),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Back to Home'),
                      ),
                    ],
                  ),
                ),
              ),
            ] else if (others.isNotEmpty) ...[
              if (home != null) const SizedBox(height: 26),
              Text(
                'Other locations',
                style: TextStyle(
                  color: _inkOf(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 9),
              for (final place in others) ...[
                _IoCard(
                  radius: 16,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: _tintOf(context, _accentOf(context)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.location_on_outlined,
                          size: 20,
                          color: _accentOf(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _placeName(place),
                              key: ValueKey(
                                'commuter-favorites-place-${_placeName(place)}',
                              ),
                              style: TextStyle(
                                color: _inkOf(context),
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _placeLabel(place),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: _mutedOf(context),
                                fontSize: 12,
                                height: 1.25,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [
                                TextButton.icon(
                                  key: ValueKey(
                                    'commuter-favorites-stats-${_placeName(place)}',
                                  ),
                                  onPressed: () =>
                                      _showPlaceDetails(context, place),
                                  icon: const Icon(
                                    Icons.insights_outlined,
                                    size: 17,
                                  ),
                                  label: const Text('View stats'),
                                ),
                                _placeActions(context, place),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _homeFeatureCard(BuildContext context, Map<String, dynamic> home) =>
      Material(
        color: _tintOf(context, _accentOf(context)),
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          key: const ValueKey('commuter-favorites-home-card'),
          borderRadius: BorderRadius.circular(22),
          onTap: () => _showPlaceDetails(context, home),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Lottie.asset(
                    'assets/saved-home-marker.lottie',
                    key: const ValueKey('commuter-favorites-home-lottie'),
                    fit: BoxFit.contain,
                    repeat: true,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Home',
                        key: const ValueKey('commuter-favorites-home-label'),
                        style: TextStyle(
                          color: _inkOf(context),
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.35,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _placeLabel(home),
                        key: const ValueKey('commuter-favorites-home-address'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _mutedOf(context),
                          fontSize: 13,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'View your stats',
                        style: TextStyle(
                          color: _accentOf(context),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: _accentOf(context),
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      );

  void _showPlaceDetails(BuildContext context, Map<String, dynamic> place) {
    final placeName = _placeName(place);
    final isHome = placeName.toLowerCase() == 'home';
    final locationTrips = _tripsAtPlace(place);
    final averageFare = _averageFareFor(locationTrips);
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        key: const ValueKey('commuter-home-details-sheet'),
        decoration: BoxDecoration(
          color: _surfaceOf(sheetContext),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border.all(color: _hairlineOf(sheetContext)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: _mutedOf(sheetContext).withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  placeName,
                  style: TextStyle(
                    color: _inkOf(sheetContext),
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your travel at a glance',
                  style: TextStyle(
                    color: _mutedOf(sheetContext),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _homeStatCard(
                        sheetContext,
                        icon: Icons.alt_route_rounded,
                        label: 'Distance',
                        value: !isHome || homeDistanceMeters == null
                            ? 'Unavailable'
                            : _formatDistance(homeDistanceMeters),
                        hint: !isHome
                            ? 'Distance is available for Home'
                            : homeDistanceMeters == null
                            ? 'Current location unavailable'
                            : 'From your current location',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _homeStatCard(
                        sheetContext,
                        icon: Icons.directions_car_rounded,
                        label: 'Trips I have taken',
                        value: '${locationTrips.length}',
                        hint: 'Completed trips at $placeName',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _homeStatCard(
                  sheetContext,
                  icon: Icons.payments_outlined,
                  label: 'Average Fare',
                  value: averageFare == null
                      ? 'Unavailable'
                      : '₱${averageFare.toStringAsFixed(2)}',
                  hint: 'Average fare for trips at $placeName',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _homeStatCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required String hint,
  }) => Container(
    constraints: const BoxConstraints(minHeight: 140),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: _raisedOf(context),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: _hairlineOf(context)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _accentOf(context), size: 21),
        const SizedBox(height: 10),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: _mutedOf(context),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: _inkOf(context),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          hint,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: _mutedOf(context), fontSize: 9),
        ),
      ],
    ),
  );

  Widget _placeActions(BuildContext context, Map<String, dynamic> place) =>
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          FilledButton.icon(
            key: ValueKey('commuter-favorites-route-${_placeName(place)}'),
            onPressed: () => onRoute(place),
            style: FilledButton.styleFrom(
              backgroundColor: _accentOf(context),
              foregroundColor: _onAccentOf(context),
              visualDensity: VisualDensity.compact,
            ),
            icon: const Icon(Icons.alt_route_rounded, size: 18),
            label: const Text('Route'),
          ),
          FilledButton.icon(
            key: ValueKey('commuter-favorites-remove-${_placeName(place)}'),
            onPressed: () async {
              final removed = await onRemove(place);
              if (!context.mounted || removed) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Saved location could not sync with your account.',
                  ),
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: _accentOf(context),
              foregroundColor: _onAccentOf(context),
              visualDensity: VisualDensity.compact,
            ),
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: const Text('Remove'),
          ),
        ],
      );
}
