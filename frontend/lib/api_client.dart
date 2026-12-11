import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class RideSession {
  const RideSession({required this.token, required this.user});

  final String token;
  final Map<String, dynamic> user;
}

/// One of the tones the server holds for every Rider to pick from.
class RideRingtoneChoice {
  const RideRingtoneChoice({
    required this.label,
    required this.path,
    required this.bytes,
  });

  final String label;
  final String path;
  final int bytes;
}

class RideRingtones {
  const RideRingtones({
    required this.selected,
    required this.uploadPath,
    required this.builtins,
  });

  final String? selected;
  final String? uploadPath;
  final List<RideRingtoneChoice> builtins;
}

class RideHistoryData {
  const RideHistoryData({
    required this.rides,
    required this.totalCount,
    required this.completedCount,
    required this.cancelledCount,
  });

  final List<Map<String, dynamic>> rides;
  final int totalCount;
  final int completedCount;
  final int cancelledCount;
}

String normalizeRideStatus(Object? status) {
  if (status is! String) return '';
  final normalized = status
      .trim()
      .replaceAll(RegExp(r'[_-]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ');
  return switch (normalized.toLowerCase()) {
    'requested' => 'Requested',
    'accepted' => 'Accepted',
    'arriving' => 'Arriving',
    'in progress' => 'In Progress',
    'completed' => 'Completed',
    'cancelled' || 'canceled' => 'Cancelled',
    _ => normalized,
  };
}

class NoticeSoundPreferences {
  const NoticeSoundPreferences({
    required this.successPath,
    required this.successUploadPath,
    required this.revertPath,
    required this.revertUploadPath,
    required this.defaultSuccessPath,
    required this.defaultRevertPath,
    required this.effectiveSuccessPath,
    required this.effectiveRevertPath,
  });

  final String? successPath;
  final String? successUploadPath;
  final String? revertPath;
  final String? revertUploadPath;
  final String? defaultSuccessPath;
  final String? defaultRevertPath;
  final String? effectiveSuccessPath;
  final String? effectiveRevertPath;

  factory NoticeSoundPreferences.fromJson(Map<String, dynamic> json) {
    final defaults = json['defaults'] is Map<String, dynamic>
        ? json['defaults'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final effective = json['effective'] is Map<String, dynamic>
        ? json['effective'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return NoticeSoundPreferences(
      successPath: json['success_path'] as String?,
      successUploadPath: json['success_upload_path'] as String?,
      revertPath: json['revert_path'] as String?,
      revertUploadPath: json['revert_upload_path'] as String?,
      defaultSuccessPath: defaults['success'] as String?,
      defaultRevertPath: defaults['revert'] as String?,
      effectiveSuccessPath: effective['success'] as String?,
      effectiveRevertPath: effective['revert'] as String?,
    );
  }
}

/// One turn on a navigation route.
///
/// [metersFromStart] is measured along the route, which is what lets the
/// vehicle's position — projected onto the route as a single distance — pick
/// the turn it has just passed without searching each step's own geometry.
class NavigationStep {
  const NavigationStep({
    required this.metersFromStart,
    required this.meters,
    required this.maneuver,
    required this.modifier,
    required this.roadName,
  });

  final double metersFromStart;
  final double meters;

  /// What the router calls the action: `turn`, `new name`, `merge`, `depart`,
  /// `arrive`…
  final String maneuver;

  /// And how: `left`, `right`, `slight left`, `uturn`…
  final String modifier;

  /// The road the step puts you on.
  final String roadName;
}

/// A road route with the turns read off it, for a turn-by-turn view.
class NavigationRoute {
  const NavigationRoute({
    required this.points,
    required this.meters,
    required this.seconds,
    required this.steps,
  });

  /// The road as `[latitude, longitude]` pairs, in the order the router gave.
  final List<List<double>> points;

  final double meters;
  final double seconds;
  final List<NavigationStep> steps;

  static const NavigationRoute empty = NavigationRoute(
    points: [],
    meters: 0,
    seconds: 0,
    steps: [],
  );
}

class IbsRideApi {
  IbsRideApi({String? baseUrl, http.Client? client})
    : baseUrl = (baseUrl ?? _defaultBaseUrl).replaceFirst(RegExp(r'/$'), ''),
      _client = client ?? http.Client();

  static const _configuredBaseUrl = String.fromEnvironment('IBS_API_BASE_URL');
  static String get _defaultBaseUrl {
    if (_configuredBaseUrl != '') return _configuredBaseUrl;
    if (kIsWeb) {
      final appUri = Uri.base;
      if (appUri.path.endsWith('/frontend/build/web/')) {
        return appUri
            .resolve('../../../backend/api')
            .toString()
            .replaceFirst(RegExp(r'/$'), '');
      }
      return 'http://localhost/IBS-RIDES-BACKUP/backend/api';
    }
    return 'http://10.0.2.2/IBS-RIDES-BACKUP/backend/api';
  }

  final String baseUrl;
  final http.Client _client;
  String? _token;

  String? get token => _token;

  void restoreToken(String token) {
    _token = token;
  }

  Future<http.Response> _requestRoute(Uri uri) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final response = await _client
            .get(uri)
            .timeout(const Duration(seconds: 15));
        if (response.statusCode < 500 || attempt == 1) return response;
      } on http.ClientException {
        if (attempt == 1) {
          throw const ApiException('Could not load the route.');
        }
      } on TimeoutException {
        if (attempt == 1) {
          throw const ApiException('The route request timed out.');
        }
      }
    }
    throw const ApiException('Could not load the route.');
  }

  Future<Map<String, dynamic>> currentUser() async =>
      _mapValue((await _send('GET', 'auth/me.php'))['user'], 'user');

  Future<Map<String, dynamic>> dashboardCustomization() async =>
      _mapValue(
        (await _send('GET', 'dashboard/customization.php'))['customization'],
        'customization',
      );

  Future<Map<String, dynamic>> switchAccountRole(String role) async =>
      _mapValue(
        (await _send(
          'POST',
          'account/switch-role.php',
          body: {'role': role},
        ))['user'],
        'user',
      );

  Future<Map<String, dynamic>?> riderRegistration() async {
    final application = (await _send(
      'GET',
      'riders/registration.php',
    ))['application'];
    if (application == null) return null;
    if (application is! Map<String, dynamic>) {
      throw const FormatException('Rider application response is invalid.');
    }
    return application;
  }

  Future<List<String>> riderRegistrationVehicleTypes() async {
    final response = await _send('GET', 'riders/registration-options.php');
    final types = response['vehicle_types'];
    if (types is! List) {
      throw const FormatException('Rider registration options are invalid.');
    }
    return types.whereType<String>().toList(growable: false);
  }

  Future<void> submitRiderRegistration({
    required String applicationAddress,
    required int applicationAge,
    required String applicationPhone,
    required String vehicleType,
    required String vehicleMake,
    required String vehicleModel,
    required int yearModel,
    required String plateNumber,
    required String registrationValidUntil,
    required String driversLicenseNumber,
    required String driversLicenseValidUntil,
    required String franchiseNumber,
    required String franchiseValidUntil,
    required String primaryService,
    required String secondaryServices,
    required int passengerCount,
    required String photoFrontBase64,
    required String photoLeftBase64,
    required String photoRightBase64,
    required String photoBackBase64,
  }) async {
    await _send(
      'POST',
      'riders/registration.php',
      body: {
        'application_address': applicationAddress,
        'application_age': applicationAge,
        'application_phone': applicationPhone,
        'vehicle_type': vehicleType,
        'vehicle_make': vehicleMake,
        'vehicle_model': vehicleModel,
        'year_model': yearModel,
        'plate_number': plateNumber,
        'registration_valid_until': registrationValidUntil,
        'drivers_license_number': driversLicenseNumber,
        'drivers_license_valid_until': driversLicenseValidUntil,
        'franchise_number': franchiseNumber,
        'franchise_valid_until': franchiseValidUntil,
        'primary_service': primaryService,
        'secondary_services': secondaryServices,
        'passenger_count': passengerCount,
        'fare_type': 'Open Rate',
        'photo_front_base64': photoFrontBase64,
        'photo_left_base64': photoLeftBase64,
        'photo_right_base64': photoRightBase64,
        'photo_back_base64': photoBackBase64,
      },
    );
  }

  Future<Map<String, dynamic>> uploadProfilePhoto(String base64Image) async =>
      _mapValue(
        (await _send(
          'POST',
          'profile/photo.php',
          body: {'photo_base64': base64Image},
        ))['user'],
        'user',
      );

  Future<RideSession> login(
    String identifier,
    String credential, {
    required String portalRole,
    bool accountIdLogin = false,
  }) async {
    final response = await _send(
      'POST',
      'auth/login.php',
      body: {
        if (accountIdLogin) 'account_id': identifier.trim(),
        if (accountIdLogin) 'login_pin': credential,
        if (!accountIdLogin) 'email': identifier.trim(),
        if (!accountIdLogin) 'password': credential,
        'portal_role': portalRole,
      },
      authenticated: false,
    );
    final user = _mapValue(response['user'], 'user');
    final token = response['token'];
    if (token is! String || token.isEmpty) {
      throw const ApiException(
        'The server returned an invalid sign-in response.',
      );
    }
    _token = token;
    return RideSession(token: token, user: user);
  }

  Future<void> logout() async {
    try {
      await _send('POST', 'auth/logout.php');
    } finally {
      _token = null;
    }
  }

  Future<Map<String, dynamic>> riderAvailability() =>
      _send('GET', 'riders/availability.php');

  Future<Map<String, dynamic>> updateRiderProfile({
    required String firstName,
    required String lastName,
    required String make,
    required String model,
    String? debitPin,
  }) async => _send(
    'POST',
    'riders/profile.php',
    body: {
      'first_name': firstName,
      'last_name': lastName,
      'make': make,
      'model': model,
      if (debitPin != null) 'debit_pin': debitPin,
    },
  );

  Future<Map<String, dynamic>> updateCommuterProfile({
    required String firstName,
    required String lastName,
    required String debitPin,
  }) => _send(
    'POST',
    'commuters/profile.php',
    body: {
      'first_name': firstName,
      'last_name': lastName,
      'debit_pin': debitPin,
    },
  );

  /// What the Rider may choose from: the tones held on the server, the clip this
  /// Rider last uploaded, and the one currently selected.
  Future<RideRingtones> ringtoneOptions() async {
    final response = await _send('GET', 'riders/ringtones.php');
    return RideRingtones(
      selected: response['ringtone_path'] as String?,
      uploadPath: response['upload_path'] as String?,
      builtins: _listValue(response, 'builtins')
          .map(
            (tone) => RideRingtoneChoice(
              label: tone['label'] as String? ?? '',
              path: tone['path'] as String? ?? '',
              bytes: _intValue(tone['bytes']),
            ),
          )
          .toList(growable: false),
    );
  }

  /// Selects a tone by server path, or clears it with null for silence.
  Future<String?> setRiderRingtone(String? ringtonePath) async =>
      (await _send(
            'POST',
            'riders/ringtones.php',
            body: {'ringtone_path': ringtonePath},
          ))['ringtone_path']
          as String?;

  /// Uploads the Rider's own clip, which the server also selects.
  Future<String?> uploadRiderRingtone(List<int> audioBytes) async =>
      (await _send(
            'POST',
            'riders/ringtones.php',
            body: {'ringtone_base64': base64Encode(audioBytes)},
          ))['ringtone_path']
          as String?;

  Future<void> createVehicle({
    required String vehicleType,
    required String make,
    required String model,
    required String color,
    required String plateNumber,
    String? photoBase64,
  }) async {
    await _send(
      'POST',
      'riders/vehicle.php',
      body: {
        'vehicle_type': vehicleType,
        'make': make,
        'model': model,
        'color': color,
        'plate_number': plateNumber,
        if (photoBase64 != null && photoBase64.isNotEmpty)
          'photo_base64': photoBase64,
      },
    );
  }

  Future<List<String>> listVehicleTypes() async {
    final response = await _send('GET', 'riders/vehicle-types.php');
    final types = response['vehicle_types'];
    if (types is! List) {
      throw const FormatException('Vehicle types response is invalid.');
    }

    return types.whereType<String>().toList(growable: false);
  }

  Future<Map<String, dynamic>> updateAvailability({
    required bool online,
    required bool available,
  }) => _send(
    'POST',
    'riders/availability.php',
    body: {'online': online, 'available': available},
  );

  /// The server keeps one shared position per user and answers with the point it
  /// actually stored, which is not always the one sent: a device that can only
  /// estimate position from its IP gets refused while a GPS-grade report from
  /// another of the user's devices is still fresh.
  Future<Map<String, dynamic>> updateLocation({
    required double latitude,
    required double longitude,
    double? accuracyMeters,
    DateTime? recordedAt,
  }) => _send(
    'POST',
    'riders/update-location.php',
    body: {
      'latitude': latitude,
      'longitude': longitude,
      'accuracy_meters': ?accuracyMeters,
      'recorded_at': ?recordedAt?.toUtc().toIso8601String(),
    },
  );

  Future<List<Map<String, dynamic>>> nearbyRequests() async =>
      _listValue(await _send('GET', 'riders/nearby-requests.php'), 'requests');

  Future<List<Map<String, dynamic>>> nearbyCommuters() async => _listValue(
    await _send('GET', 'riders/nearby-commuters.php'),
    'commuters',
  );

  Future<Map<String, dynamic>> acceptRideRequest(int requestId) =>
      _send('POST', 'rides/accept.php', body: {'request_id': requestId});

  Future<void> rejectRideRequest(int requestId) async {
    await _send('POST', 'rides/reject.php', body: {'request_id': requestId});
  }

  Future<List<Map<String, dynamic>>> nearbyRiders() async =>
      _listValue(await _send('GET', 'commuters/nearby-riders.php'), 'riders');

  Future<List<Map<String, dynamic>>> commuterSavedPlaces() async =>
      _listValue(await _send('GET', 'commuters/saved-places.php'), 'places');

  Future<List<Map<String, dynamic>>> saveCommuterSavedPlaces(
    List<Map<String, dynamic>> places,
  ) async => _listValue(
    await _send('POST', 'commuters/saved-places.php', body: {'places': places}),
    'places',
  );

  Future<Map<String, dynamic>> riderDetails(int riderId) async => _mapValue(
    (await _send(
      'GET',
      'commuters/rider-details.php',
      query: {'rider_id': '$riderId'},
    ))['rider'],
    'rider',
  );

  Future<void> rateRide({
    required int rideId,
    required int rating,
    double? fareAmount,
    String? comment,
  }) async {
    await _send(
      'POST',
      'rides/rate.php',
      body: {
        'ride_id': rideId,
        'rating': rating,
        if (fareAmount != null) 'fare_amount': fareAmount,
        if (comment != null) 'comment': comment.trim(),
      },
    );
  }

  Future<void> updateRideFareAndComment({
    required int rideId,
    required double fareAmount,
    required String comment,
    int? rating,
  }) async {
    await _send(
      'POST',
      'rides/review.php',
      body: {
        'ride_id': rideId,
        'fare_amount': fareAmount,
        'comment': comment.trim(),
        if (rating != null) 'rating': rating,
      },
    );
  }

  Future<String?> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    final response = await _send(
      'GET',
      'geo/reverse.php',
      query: {'latitude': '$latitude', 'longitude': '$longitude'},
    );
    final label = response['label'];
    return label is String && label.trim().isNotEmpty ? label.trim() : null;
  }

  Future<Map<String, dynamic>> requestRide({
    required double pickupLatitude,
    required double pickupLongitude,
    required double destinationLatitude,
    required double destinationLongitude,
    required int selectedRiderUserId,
    required String idempotencyKey,
    DateTime? scheduledPickupAt,
    String pickupLabel = 'Current location',
    String? destinationLabel,
    String rideType = 'single',
  }) => _send(
    'POST',
    'rides/request.php',
    body: {
      'pickup_latitude': pickupLatitude,
      'pickup_longitude': pickupLongitude,
      'destination_latitude': destinationLatitude,
      'destination_longitude': destinationLongitude,
      'selected_rider_user_id': selectedRiderUserId,
      'pickup_label': pickupLabel,
      'destination_label': destinationLabel ?? 'Selected destination',
      'idempotency_key': idempotencyKey,
      'ride_type': rideType,
      if (scheduledPickupAt != null)
        'scheduled_pickup_at': scheduledPickupAt.toUtc().toIso8601String(),
    },
  );

  Future<List<Map<String, dynamic>>> searchPlaces(
    String query, {
    double? latitude,
    double? longitude,
    String? category,
  }) async => _listValue(
    await _send(
      'GET',
      'geo/search.php',
      query: {
        'q': query,
        'latitude': ?latitude?.toString(),
        'longitude': ?longitude?.toString(),
        'category': ?category,
      },
    ),
    'results',
  );

  Future<List<List<double>>> drivingRoute({
    required double fromLatitude,
    required double fromLongitude,
    required double toLatitude,
    required double toLongitude,
  }) async {
    final uri = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '$fromLongitude,$fromLatitude;$toLongitude,$toLatitude'
      '?overview=full&geometries=geojson&alternatives=3',
    );
    final response = await _requestRoute(uri);
    if (response.statusCode != 200) {
      throw ApiException('Could not load the route (${response.statusCode}).');
    }
    final points = <List<double>>[];
    try {
      final decoded = jsonDecode(response.body);
      final route = _fastestRoute(decoded);
      final geometry = route['geometry'];
      final coordinates = geometry is Map ? geometry['coordinates'] : null;
      if (coordinates is! List) {
        throw const FormatException('Missing route geometry.');
      }
      for (final coordinate in coordinates) {
        if (coordinate is! List || coordinate.length < 2) continue;
        final longitude = coordinate[0];
        final latitude = coordinate[1];
        if (latitude is! num || longitude is! num) continue;
        points.add([latitude.toDouble(), longitude.toDouble()]);
      }
    } on FormatException {
      throw const ApiException(
        'The route service returned an invalid response.',
      );
    }
    if (points.length < 2) {
      throw const ApiException('The route service returned no path.');
    }
    return points;
  }

  /// The same road as [drivingRoute], with the turns on it.
  ///
  /// A navigation view needs more than a line: the street being driven, the one
  /// coming up, and the time the router itself thinks the run takes. Asking for
  /// those in one call keeps the drawn line and the spoken instruction from ever
  /// describing two different routes.
  Future<NavigationRoute> navigationRoute({
    required double fromLatitude,
    required double fromLongitude,
    required double toLatitude,
    required double toLongitude,
  }) async {
    final uri = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '$fromLongitude,$fromLatitude;$toLongitude,$toLatitude'
      '?overview=full&geometries=geojson&steps=true&alternatives=3',
    );
    final response = await _requestRoute(uri);
    if (response.statusCode != 200) {
      throw ApiException('Could not load the route (${response.statusCode}).');
    }
    final Map<String, dynamic> route;
    try {
      final decoded = jsonDecode(response.body);
      route = _fastestRoute(decoded);
    } on FormatException {
      throw const ApiException(
        'The route service returned an invalid response.',
      );
    }
    final points = _decodeRouteCoordinates(route['geometry']);
    if (points.length < 2) {
      throw const ApiException('The route service returned no path.');
    }
    return NavigationRoute(
      points: points,
      meters: _numberOrNull(route['distance']) ?? 0,
      seconds: _numberOrNull(route['duration']) ?? 0,
      steps: _decodeNavigationSteps(route['legs']),
    );
  }

  static Map<String, dynamic> _fastestRoute(Object? decoded) {
    final routes = decoded is Map ? decoded['routes'] : null;
    if (routes is! List || routes.isEmpty) {
      throw const FormatException('Missing route.');
    }

    final candidates = routes.whereType<Map>().toList(growable: false);
    if (candidates.isEmpty) {
      throw const FormatException('Missing route.');
    }
    if (candidates.length == 1) {
      return Map<String, dynamic>.from(candidates.single);
    }

    Map<String, dynamic>? preferred;
    var preferredDuration = double.infinity;
    var preferredDistance = double.infinity;
    for (final candidate in candidates) {
      final distance = _numberOrNull(candidate['distance']);
      final duration = _numberOrNull(candidate['duration']);
      if (distance == null || distance < 0) continue;
      final candidateDuration = duration ?? double.infinity;
      if (preferred == null ||
          candidateDuration < preferredDuration ||
          (candidateDuration == preferredDuration &&
              distance < preferredDistance)) {
        preferredDuration = candidateDuration;
        preferredDistance = distance;
        preferred = Map<String, dynamic>.from(candidate);
      }
    }
    if (preferred == null) {
      throw const FormatException('Missing route distances.');
    }
    return preferred;
  }

  static List<List<double>> _decodeRouteCoordinates(Object? geometry) {
    final coordinates = geometry is Map ? geometry['coordinates'] : null;
    if (coordinates is! List) return const [];
    final points = <List<double>>[];
    for (final coordinate in coordinates) {
      if (coordinate is! List || coordinate.length < 2) continue;
      final longitude = coordinate[0];
      final latitude = coordinate[1];
      if (latitude is! num || longitude is! num) continue;
      points.add([latitude.toDouble(), longitude.toDouble()]);
    }
    return points;
  }

  static List<NavigationStep> _decodeNavigationSteps(Object? legs) {
    if (legs is! List || legs.isEmpty) return const [];
    final leg = legs.first;
    final steps = leg is Map ? leg['steps'] : null;
    if (steps is! List) return const [];
    final decoded = <NavigationStep>[];
    var travelled = 0.0;
    for (final value in steps) {
      if (value is! Map) continue;
      final maneuver = value['maneuver'];
      decoded.add(
        NavigationStep(
          metersFromStart: travelled,
          meters: _numberOrNull(value['distance']) ?? 0,
          maneuver: maneuver is Map ? '${maneuver['type'] ?? ''}' : '',
          modifier: maneuver is Map ? '${maneuver['modifier'] ?? ''}' : '',
          roadName: '${value['name'] ?? ''}',
        ),
      );
      travelled += _numberOrNull(value['distance']) ?? 0;
    }
    return decoded;
  }

  static double? _numberOrNull(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  Future<void> cancelRideRequest(int requestId) async {
    await _send(
      'POST',
      'rides/cancel-request.php',
      body: {'request_id': requestId},
    );
  }

  Future<RideHistoryData> rideHistory() async {
    final response = await _send(
      'GET',
      'rides/history.php',
      query: {'limit': '100'},
    );
    final rides = _listValue(response, 'rides')
        .map(
          (ride) => {
            ...ride,
            if (ride['status'] is String)
              'status': normalizeRideStatus(ride['status']),
          },
        )
        .toList(growable: false);
    final summaryValue = response['summary'];
    if (summaryValue == null) {
      return RideHistoryData(
        rides: rides,
        totalCount: rides.length,
        completedCount: rides
            .where((ride) => ride['status'] == 'Completed')
            .length,
        cancelledCount: rides
            .where((ride) => ride['status'] == 'Cancelled')
            .length,
      );
    }
    if (summaryValue is! Map<String, dynamic>) {
      throw const ApiException('The API returned invalid ride history data.');
    }

    return RideHistoryData(
      rides: rides,
      totalCount: _countValue(summaryValue['total_count']),
      completedCount: _countValue(summaryValue['completed_count']),
      cancelledCount: _countValue(summaryValue['cancelled_count']),
    );
  }

  Future<List<Map<String, dynamic>>> rideRequests() async =>
      _listValue(await _send('GET', 'rides/requests.php'), 'requests');

  Future<Map<String, dynamic>> rideDetails(int rideId) async {
    final ride = _mapValue(
      (await _send(
        'GET',
        'rides/details.php',
        query: {'ride_id': '$rideId'},
      ))['ride'],
      'ride',
    );
    return {
      ...ride,
      if (ride['status'] is String)
        'status': normalizeRideStatus(ride['status']),
    };
  }

  Future<List<Map<String, dynamic>>> rideMessages(int rideId) async =>
      _listValue(
        await _send('GET', 'rides/messages.php', query: {'ride_id': '$rideId'}),
        'messages',
      );

  Future<void> sendRideMessage(
    int rideId,
    String body, {
    String? photoBase64,
  }) async {
    await _send(
      'POST',
      'rides/messages.php',
      body: {'ride_id': rideId, 'body': body, 'photo_base64': ?photoBase64},
    );
  }

  Future<List<Map<String, dynamic>>> conversations() async =>
      _listValue(await _send('GET', 'conversations.php'), 'conversations');

  Future<Map<String, dynamic>> openConversation(int partnerUserId) async =>
      _mapValue(
        (await _send(
          'POST',
          'conversations.php',
          body: {'partner_user_id': partnerUserId},
        ))['conversation'],
        'conversation',
      );

  Future<List<Map<String, dynamic>>> conversationMessages(
    int conversationId,
  ) async => _listValue(
    await _send(
      'GET',
      'conversations/messages.php',
      query: {'conversation_id': '$conversationId'},
    ),
    'messages',
  );

  Future<void> sendConversationMessage(
    int conversationId,
    String body, {
    String? photoBase64,
  }) async {
    await _send(
      'POST',
      'conversations/messages.php',
      body: {
        'conversation_id': conversationId,
        'body': body,
        'photo_base64': ?photoBase64,
      },
    );
  }

  Future<Map<String, dynamic>> assignedLocation(int rideId) async => _mapValue(
    (await _send(
      'GET',
      'rides/assigned-location.php',
      query: {'ride_id': '$rideId'},
    ))['location'],
    'location',
  );

  Future<void> updateRideStatus(int rideId, String status) async {
    final response = await _send(
      'POST',
      'rides/status.php',
      body: {'ride_id': rideId, 'status': status},
    );
    final confirmedStatus = response['status'];
    if (confirmedStatus is String && confirmedStatus != status) {
      throw const ApiException('The ride status update was not confirmed.');
    }
  }

  /// The inbox plus this account's event cues, falling back to the operator's
  /// defaults, so a dashboard hears a top-up without a second round trip.
  Future<Map<String, dynamic>> notifications() =>
      _send('GET', 'notifications.php');

  /// The points this account holds, and the changes that produced the figure.
  Future<Map<String, dynamic>> points() async =>
      _send('GET', 'points/me.php', query: {'limit': '100'});

  /// The receive accounts a Rider/Commuter may send a top-up to.
  Future<List<Map<String, dynamic>>> topupChannels() async =>
      _listValue(await _send('GET', 'topup/channels.php'), 'channels');

  /// Submits a top-up: the chosen receive account, the amount sent, and the
  /// proof-of-payment photo. The server answers with the pending request row.
  Future<Map<String, dynamic>> topupRequest({
    required int channelId,
    required String amount,
    required String photoBase64,
  }) async => _mapValue(
    (await _send(
      'POST',
      'topup/request.php',
      body: {
        'channel_id': channelId,
        'amount': amount,
        'photo_base64': photoBase64,
      },
    ))['request'],
    'request',
  );

  /// This account's top-up history, newest first, receipt fields included.
  Future<List<Map<String, dynamic>>> topupHistory() async =>
      _listValue(await _send('GET', 'topup/mine.php'), 'requests');

  Future<NoticeSoundPreferences> noticeSoundPreferences() async =>
      NoticeSoundPreferences.fromJson(
        await _send('GET', 'preferences/notice-sounds.php'),
      );

  Future<NoticeSoundPreferences> uploadNoticeSound({
    required String soundType,
    required List<int> audioBytes,
  }) async => NoticeSoundPreferences.fromJson(
    await _send(
      'POST',
      'preferences/notice-sounds.php',
      body: {'sound_type': soundType, 'audio_base64': base64Encode(audioBytes)},
    ),
  );

  Future<NoticeSoundPreferences> saveNoticeSoundPreferences({
    required String? successPath,
    required String? revertPath,
  }) async => NoticeSoundPreferences.fromJson(
    await _send(
      'POST',
      'preferences/notice-sounds.php',
      body: {'success_path': successPath, 'revert_path': revertPath},
    ),
  );

  Future<void> markNotificationsRead() async {
    await _send('POST', 'notifications/read.php', body: {});
  }

  void close() {
    _client.close();
  }

  void clearSession() {
    _token = null;
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    if (authenticated && _token == null) {
      throw const ApiException('Sign in to continue.');
    }

    final uri = Uri.parse('$baseUrl/$path').replace(queryParameters: query);
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) {
      headers['Content-Type'] = 'application/json; charset=utf-8';
    }
    if (authenticated) {
      headers['Authorization'] = 'Bearer $_token';
    }

    late final http.Response response;
    try {
      final request = http.Request(method, uri)
        ..headers.addAll(headers)
        ..body = body == null ? '' : jsonEncode(body);
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 20));
      response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 20));
    } on http.ClientException {
      throw const ApiException(
        'Could not reach the IBS-RIDES API. Check the server and API URL.',
      );
    } on TimeoutException {
      throw const ApiException('The API request timed out. Try again.');
    }

    Map<String, dynamic> decoded;
    try {
      final value = jsonDecode(response.body);
      if (value is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object.');
      }
      decoded = value;
    } on FormatException {
      throw ApiException(
        'The API returned an invalid response (${response.statusCode}).',
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded['error'];
      throw ApiException(
        message is String
            ? message
            : 'Request failed (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }
    return decoded;
  }

  static Map<String, dynamic> _mapValue(Object? value, String name) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    throw ApiException('The API returned invalid $name data.');
  }

  static List<Map<String, dynamic>> _listValue(
    Map<String, dynamic> response,
    String name,
  ) {
    final value = response[name];
    if (value is! List) {
      throw ApiException('The API returned invalid $name data.');
    }
    return value.map((item) => _mapValue(item, name)).toList(growable: false);
  }

  static int _intValue(Object? value) =>
      value is num ? value.toInt() : int.tryParse('$value') ?? 0;

  static int _countValue(Object? value) {
    final count = value is num ? value.toInt() : int.tryParse('$value');
    if (count == null || count < 0) {
      throw const ApiException('The API returned invalid ride history counts.');
    }
    return count;
  }
}
