/// Remote alert channel: the ntfy publish API (HTTPS + JSON).
/// The contact only needs to open `https://ntfy.sh/{topic}`, no account needed.
library;

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/models.dart';
import '../domain/ports.dart';

class NtfyException implements Exception {
  NtfyException(this.statusCode, this.reason);
  final int statusCode;
  final String reason;
  @override
  String toString() => 'ntfy error $statusCode: $reason';
}

class NtfyGateway implements AlertGateway {
  NtfyGateway({required this.serverUrl, http.Client? client})
    : _client = client ?? http.Client();

  static const String defaultServer = 'https://ntfy.sh';
  static const Duration timeout = Duration(seconds: 8);

  /// Resolved on every send so a change in Settings applies immediately.
  final Future<String> Function() serverUrl;
  final http.Client _client;

  /// JSON body of `POST {server}/` as specified by the ntfy publish API.
  static Map<String, Object?> toJson(OutboxMessage m) => {
    'topic': m.topic,
    'title': m.title,
    'message': m.body,
    'priority': m.priority,
    'tags': m.tags,
    // The map link is sent as two explicit action buttons, not as the
    // "click" field: for a click target ntfy adds its own buttons, labelled
    // in the reader's language, which mixed languages with our English text.
    if (m.clickUrl != null)
      'actions': [
        {'action': 'view', 'label': 'Open link', 'url': m.clickUrl},
        {'action': 'copy', 'label': 'Copy link', 'value': m.clickUrl},
      ],
  };

  @override
  Future<void> send(OutboxMessage message) async {
    final uri = Uri.parse(await serverUrl());
    final response = await _client
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(toJson(message)),
        )
        .timeout(timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw NtfyException(
        response.statusCode,
        response.reasonPhrase ?? 'unknown',
      );
    }
  }
}
