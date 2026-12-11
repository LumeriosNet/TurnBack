import 'package:flutter_test/flutter_test.dart';
import 'package:turnback/data/ntfy_gateway.dart';
import 'package:turnback/domain/models.dart';
import 'package:turnback/presentation/app_services.dart';

void main() {
  group('AppSettings.isValidServer (NFR-06: HTTPS only)', () {
    test('accepts an https address', () {
      expect(AppSettings.isValidServer('https://ntfy.sh'), isTrue);
      expect(
        AppSettings.isValidServer('https://ntfy.example.org:8443'),
        isTrue,
      );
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
      expect(json.containsKey('actions'), isFalse);
    });

    test(
      'sends the map link as Open link and Copy link buttons, in English',
      () {
        const url = 'https://www.openstreetmap.org/?mlat=1&mlon=2';
        final json = NtfyGateway.toJson(
          OutboxMessage(
            topic: base.topic,
            title: base.title,
            body: base.body,
            priority: 5,
            tags: base.tags,
            clickUrl: url,
            createdAt: base.createdAt,
          ),
        );
        final actions = (json['actions'] as List).cast<Map<String, Object?>>();
        expect(actions.map((a) => a['label']), ['Open link', 'Copy link']);
        expect(actions[0], containsPair('url', url));
        expect(actions[1], containsPair('value', url));
        // No click target: ntfy would add its own translated buttons for it.
        expect(json.containsKey('click'), isFalse);
      },
    );
  });
}
