import 'package:flutter_test/flutter_test.dart';
import 'package:turnback/data/ntfy_gateway.dart';
import 'package:turnback/domain/models.dart';
import 'package:turnback/presentation/app_services.dart';

void main() {
  group('AppSettings.isValidServer (NFR-06: HTTPS only)', () {
    test('accepts an https address', () {
      expect(AppSettings.isValidServer('https://ntfy.sh'), isTrue);
      expect(AppSettings.isValidServer('https://ntfy.example.org:8443'), isTrue);
    });
    test('rejects http, empty and malformed addresses', () {
      expect(AppSettings.isValidServer('http://ntfy.sh'), isFalse);
      expect(AppSettings.isValidServer(''), isFalse);
      expect(AppSettings.isValidServer('ntfy.sh'), isFalse);
    });
  });

  group('NtfyGateway.toJson (API contract)', () {
    final base = OutboxMessage(
      topic: 'turnback-k3m9x2q7hc4p',
      title: 'TurnBack ALERT: no check-in',
      body: 'body',
      priority: 5,
      tags: const ['rotating_light', 'sos'],
      createdAt: DateTime(2026, 12, 11),
    );

    test('maps the message to the ntfy JSON fields', () {
      final json = NtfyGateway.toJson(base);
      expect(json['topic'], 'turnback-k3m9x2q7hc4p');
      expect(json['message'], 'body');
      expect(json['priority'], 5);
      expect(json['tags'], ['rotating_light', 'sos']);
      expect(json.containsKey('click'), isFalse);
    });

    test('adds the map link as click target and action when present', () {
      final json = NtfyGateway.toJson(OutboxMessage(
        topic: base.topic,
        title: base.title,
        body: base.body,
        priority: 5,
        tags: base.tags,
        clickUrl: 'https://www.openstreetmap.org/?mlat=1&mlon=2',
        createdAt: base.createdAt,
      ));
      expect(json['click'], contains('openstreetmap.org'));
      expect((json['actions'] as List).single['action'], 'view');
    });
  });
}
