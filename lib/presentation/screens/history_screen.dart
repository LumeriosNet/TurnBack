import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../domain/return_clock.dart';
import '../app_services.dart';
import '../ui_common.dart';

/// Past sessions, newest first, read from the local database.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.visible});

  /// Reloads the list each time the tab becomes visible.
  final bool visible;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  Future<List<TripSession>>? _sessions;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sessions ??= AppScope.of(context).sessions.history();
  }

  @override
  void didUpdateWidget(HistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible && !oldWidget.visible) _reload();
  }

  void _reload() => setState(() => _sessions = AppScope.of(context).sessions.history());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<TripSession>>(
      future: _sessions,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return StateMessage(
            icon: Icons.error_outline,
            title: 'History unavailable',
            message: 'The saved sessions could not be read.',
            actionLabel: 'Try again',
            onAction: _reload,
          );
        }
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final sessions = snapshot.data!;
        if (sessions.isEmpty) {
          return const StateMessage(
            icon: Icons.history,
            title: 'No trips yet',
            message: 'Your protection sessions will appear here once you start one.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(Tokens.gap),
          itemCount: sessions.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) => _SessionTile(session: sessions[i]),
        );
      },
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session});
  final TripSession session;

  @override
  Widget build(BuildContext context) {
    final alerted = session.alertSentAt != null;
    final running = session.status.isRunning;
    final outcome = running
        ? 'In progress'
        : alerted
            ? 'ALERT sent ${hhmm(session.alertSentAt!)}, checked in ${hhmm(session.endedAt!)}'
            : 'Checked in ${hhmm(session.endedAt!)}';
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: alerted ? Tokens.red : Tokens.forest,
          foregroundColor: Colors.white,
          child: Icon(alerted ? Icons.sos : activityIcon(session.activity)),
        ),
        title: Text('${session.activity.label} - ${dayMonth(session.startedAt)} '
            '${hhmm(session.startedAt)}${session.isDemo ? '  (demo)' : ''}'),
        subtitle: Text('Back by ${hhmm(session.deadline)} - $outcome'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          builder: (_) => _SessionDetails(session: session, services: AppScope.of(context)),
        ),
      ),
    );
  }
}

class _SessionDetails extends StatelessWidget {
  const _SessionDetails({required this.session, required this.services});
  final TripSession session;
  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<TrackPoint>>(
      future: services.sessions.pointsOf(session.id),
      builder: (context, snapshot) {
        final points = snapshot.data ?? const <TrackPoint>[];
        var farthest = 0.0;
        if (session.hasOrigin) {
          for (final p in points) {
            final d = haversineKm(session.originLat!, session.originLon!, p.latitude, p.longitude);
            if (d > farthest) farthest = d;
          }
        }
        final rows = <(String, String)>[
          ('Activity', session.activity.label),
          ('Started', '${dayMonth(session.startedAt)} ${hhmm(session.startedAt)}'),
          ('Deadline', hhmm(session.deadline)),
          ('Grace period', '${session.graceMinutes} min'),
          ('Contact', session.contactName),
          ('GPS points', snapshot.hasData ? '${points.length}' : '...'),
          ('Farthest from start', '${farthest.toStringAsFixed(1)} km'),
          if (points.isNotEmpty)
            ('Last position',
                '${points.last.latitude.toStringAsFixed(5)}, ${points.last.longitude.toStringAsFixed(5)}'),
        ];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (label, value) in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(label, style: Theme.of(context).textTheme.bodyMedium),
                        Flexible(
                            child: Text(value,
                                textAlign: TextAlign.end,
                                style: const TextStyle(fontWeight: FontWeight.w600))),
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
}
