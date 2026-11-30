import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  const payload = {
    'id': 'experience-1',
    'title': 'Flutter Developer',
    'description': 'Built a portfolio mobile app.',
    'category': 'Internship',
    'thumbnail': 'https://example.com/image.png',
    'started_at': '2026-01-01T00:00:00.000Z',
    'ended_at': null,
    'star_count': 2,
    'is_starred': true,
    'starred_by_names': 'alice, bob',
  };

  test('parses active experience with null ended_at', () {
    final experience = Experience.fromJson(payload);

    expect(experience.title, 'Flutter Developer');
    expect(experience.endedAt, isNull);
    expect(experience.isCurrent, isTrue);
    expect(experience.starCount, 2);
  });

  test('GET experiences decodes API response', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/v1/experiences/');
      expect(request.headers['accept'], 'application/json');
      return http.Response(jsonEncode([payload]), 200);
    });

    final result = await ApiClient(
      client: client,
      baseUrl: 'http://localhost:8000',
    ).getExperiences();

    expect(result, hasLength(1));
    expect(result.first.id, 'experience-1');
  });

  test('POST experiences sends token and writable fields', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/v1/experiences/');
      expect(request.headers['authorization'], 'Token test-token');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['title'], 'Flutter Developer');
      expect(body['ended_at'], isNull);
      expect(body.containsKey('id'), isFalse);
      expect(body.containsKey('star_count'), isFalse);
      return http.Response(jsonEncode(payload), 201);
    });

    final result = await ApiClient(
      client: client,
      baseUrl: 'http://localhost:8000',
    ).createExperience(
      Experience.fromJson(payload),
      token: 'test-token',
    );

    expect(result.isCurrent, isTrue);
  });
}
