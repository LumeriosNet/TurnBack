/// Outbox pattern: alerts are written locally first, then delivered when the
/// network allows. A failed delivery is never lost, only retried.
library;

import 'models.dart';
import 'ports.dart';

class OutboxService {
  OutboxService(this._outbox, this._gateway);

  final OutboxRepository _outbox;
  final AlertGateway _gateway;
  bool _flushing = false;

  Future<void> enqueue(OutboxMessage message) => _outbox.enqueue(message);

  Future<int> pendingCount() async => (await _outbox.pending()).length;

  /// Tries to deliver every pending message. Returns how many were delivered.
  Future<int> flush(DateTime now) async {
    if (_flushing) return 0;
    _flushing = true;
    var delivered = 0;
    try {
      for (final message in await _outbox.pending()) {
        try {
          await _gateway.send(message);
          await _outbox.markSent(message.id!, now);
          delivered++;
        } catch (_) {
          // Offline or server error: keep the message and retry later.
          await _outbox.recordFailure(message.id!);
        }
      }
    } finally {
      _flushing = false;
    }
    return delivered;
  }
}
