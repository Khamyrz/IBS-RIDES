import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('requestRide sends a scheduled pickup as a UTC ISO timestamp', () async {
    Map<String, dynamic>? requestBody;
    final client = MockClient((request) async {
      requestBody = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response('{"request":{"id":1,"status":"Scheduled"}}', 201);
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client)
      ..restoreToken('test-token');
    addTearDown(api.close);

    await api.requestRide(
      pickupLatitude: 14.6,
      pickupLongitude: 121.0,
      destinationLatitude: 14.55,
      destinationLongitude: 121.02,
      selectedRiderUserId: 13,
      idempotencyKey: 'scheduled-ride-test',
      scheduledPickupAt: DateTime.utc(2026, 5, 21, 12, 30),
    );

    expect(requestBody?['scheduled_pickup_at'], '2026-05-21T12:30:00.000Z');
  });
}
