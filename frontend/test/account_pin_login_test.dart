import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('account ID sign-in sends the Account ID and Login PIN', () async {
    Map<String, dynamic>? requestBody;
    final client = MockClient((request) async {
      requestBody = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(
        '{"token":"session-token","user":{"id":1,"role":"CLB"}}',
        200,
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    addTearDown(api.close);

    await api.login(
      '0001',
      '012345',
      portalRole: 'CLB',
      accountIdLogin: true,
    );

    expect(requestBody, {
      'account_id': '0001',
      'login_pin': '012345',
      'portal_role': 'CLB',
    });
  });

  test('email and password sign-in payload stays compatible', () async {
    Map<String, dynamic>? requestBody;
    final client = MockClient((request) async {
      requestBody = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(
        '{"token":"session-token","user":{"id":9,"role":"CEO"}}',
        200,
      );
    });
    final api = IbsRideApi(baseUrl: 'https://test.example', client: client);
    addTearDown(api.close);

    await api.login('ceo@example.test', 'existing-password', portalRole: 'CEO');

    expect(requestBody, {
      'email': 'ceo@example.test',
      'password': 'existing-password',
      'portal_role': 'CEO',
    });
  });

}
