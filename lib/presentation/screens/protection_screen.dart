import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../domain/models.dart';
import '../../domain/ports.dart';
import '../app_services.dart';
import '../session_controller.dart';
import '../ui_common.dart';

/// Protection tab: the launcher when idle, the cockpit while a session runs.
class ProtectionScreen extends StatelessWidget {
  const ProtectionScreen({super.key, required this.onOpenContacts});
  final VoidCallback onOpenContacts;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return ListenableBuilder(
      listenable: services.controller,
      builder: (context, _) => services.controller.hasSession
          ? _Cockpit(controller: services.controller)
          : _Launcher(onOpenContacts: onOpenContacts),
    );
  }
}

// ---------------------------------------------------------------------------
// Launcher: three inputs (activity, deadline, contact) then one big button.
// ---------------------------------------------------------------------------

class _Launcher extends StatefulWidget {
  const _Launcher({required this.onOpenContacts});
  final VoidCallback onOpenContacts;

  @override
  State<_Launcher> createState() => _LauncherState();
}

class _LauncherState extends State<_Launcher> {
  ActivityType _activity = ActivityType.motorbike;
  Duration _fromNow = const Duration(hours: 2);
  DateTime? _pickedDeadline;
  int? _contactId;
  LocationAccess? _blocked;

  DateTime get _deadline => _pickedDeadline ?? DateTime.now().add(_fromNow);

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
      helpText: 'I will be back by',
    );
    if (picked == null) return;
    final now = DateTime.now();
    var deadline = DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
    if (!deadline.isAfter(now)) deadline = deadline.add(const Duration(days: 1));
    setState(() => _pickedDeadline = deadline);
  }

  Future<void> _start(AppServices services, Contact contact) async {
    final deadline = _deadline;
    if (deadline.difference(DateTime.now()) < const Duration(minutes: 5)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Choose a deadline at least 5 minutes from now.')));
      return;
    }
    final access = await services.controller.start(
      activity: _activity,
      deadline: deadline,
      contact: contact,
      graceMinutes: services.settings.graceMinutes,
      demo: services.settings.demoMode,
    );
    if (!mounted) return;
    setState(() => _blocked = access == LocationAccess.granted ? null : access);
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([services.contacts, services.settings]),
      builder: (context, _) {
        final contacts = services.contacts.contacts;
        if (services.contacts.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (contacts.isEmpty) {
          return StateMessage(
            icon: Icons.person_add_alt,
            title: 'Add an emergency contact first',
            message: 'TurnBack needs someone to warn if you do not check in.',
            actionLabel: 'Add a contact',
            onAction: widget.onOpenContacts,
          );
        }
        final contact = contacts.firstWhere((c) => c.id == _contactId, orElse: () => contacts.first);
        final deadline = _deadline;

        return ListView(
          padding: const EdgeInsets.all(Tokens.gap),
          children: [
            if (services.settings.demoMode) ...[
              const DemoBanner(),
              const SizedBox(height: Tokens.gap),
            ],
            if (services.controller.pendingAlerts > 0) ...[
              _PendingAlerts(controller: services.controller),
              const SizedBox(height: Tokens.gap),
            ],
            if (_blocked != null) ...[
              _LocationBlocked(access: _blocked!, services: services),
              const SizedBox(height: Tokens.gap),
            ],
            Text('1. Activity', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<ActivityType>(
              segments: [
                for (final a in ActivityType.values)
                  ButtonSegment(value: a, icon: Icon(activityIcon(a)), label: Text(a.label)),
              ],
              selected: {_activity},
              onSelectionChanged: (s) => setState(() => _activity = s.first),
            ),
            const SizedBox(height: 24),
            Text('2. I will be back by', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                minVerticalPadding: 16,
                leading: const Icon(Icons.schedule),
                title: Text(hhmm(deadline),
                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                subtitle: Text('in ${humanDuration(deadline.difference(DateTime.now()))}'),
                trailing: const Icon(Icons.edit),
                onTap: _pickTime,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final (label, d) in const [
                  ('+30 min', Duration(minutes: 30)),
                  ('+1 h', Duration(hours: 1)),
                  ('+2 h', Duration(hours: 2)),
                  ('+4 h', Duration(hours: 4)),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: _pickedDeadline == null && _fromNow == d,
                    onSelected: (_) => setState(() {
                      _pickedDeadline = null;
                      _fromNow = d;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text('3. Who should be warned', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: DropdownButton<int>(
                  value: contact.id,
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  items: [
                    for (final c in contacts)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (id) => setState(() => _contactId = id),
                ),
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: services.controller.busy ? null : () => _start(services, contact),
              icon: services.controller.busy
                  ? const SizedBox(
                      width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.shield),
              label: const Text('START PROTECTION'),
            ),
            const SizedBox(height: 12),
            Text(
              'If you do not check in by ${hhmm(deadline)} plus a '
              '${services.settings.graceMinutes}-minute grace period, ${contact.name} '
              'receives your last known position. Keep TurnBack open on screen during the trip.',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }
}

/// Error state: explains why the session did not start and how to fix it.
class _LocationBlocked extends StatelessWidget {
  const _LocationBlocked({required this.access, required this.services});
  final LocationAccess access;
  final AppServices services;

  @override
  Widget build(BuildContext context) {
    final (message, label, action) = switch (access) {
      LocationAccess.serviceDisabled => (
          'Location is turned off on this phone. Turn it on to start a session.',
          'Open location settings',
          services.openLocationSettings
        ),
      LocationAccess.deniedForever => (
          'Location permission is blocked for TurnBack. Allow it in the app settings.',
          'Open app settings',
          services.openAppSettings
        ),
      _ => (
          'TurnBack needs your location to compute the way back and to tell your '
              'contact where you were. Tap Start again and allow it.',
          null,
          null
        ),
    };
    return Card(
      color: const Color(0xFFFDECEA),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.location_off, color: Tokens.red),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ]),
            if (label != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: action, child: Text(label)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Shown when alerts are still waiting for the network (outbox not empty).
class _PendingAlerts extends StatelessWidget {
  const _PendingAlerts({required this.controller});
  final SessionController controller;

  @override
  Widget build(BuildContext context) => Card(
        color: const Color(0xFFFFF3CD),
        child: ListTile(
          leading: const Icon(Icons.cloud_off, color: Tokens.amber),
          title: Text('${controller.pendingAlerts} message(s) waiting for network'),
          subtitle: const Text('TurnBack retries automatically every 15 s.'),
          trailing: TextButton(onPressed: controller.retryDelivery, child: const Text('Retry')),
        ),
      );
}

// ---------------------------------------------------------------------------
// Cockpit: live status of the running session.
// ---------------------------------------------------------------------------

class _Cockpit extends StatefulWidget {
  const _Cockpit({required this.controller});
  final SessionController controller;

  @override
  State<_Cockpit> createState() => _CockpitState();
}

class _CockpitState extends State<_Cockpit> {
  SessionStatus? _lastStatus;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable(); // The session only runs while the app is on screen.
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }

  void _hapticOnTransition(SessionStatus status) {
    if (_lastStatus != null && _lastStatus != status && status != SessionStatus.active) {
      HapticFeedback.heavyImpact();
    }
    _lastStatus = status;
  }

  Future<void> _checkIn() async {
    final controller = widget.controller;
    final status = controller.session!.status;
    // In an emergency state one tap is enough; otherwise confirm to avoid
    // ending the protection by accident.
    if (status == SessionStatus.active || status == SessionStatus.turnBackWarning) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('End protection?'),
          content: const Text('Confirm that you are back safe. No alert will be sent.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton.tonal(
                onPressed: () => Navigator.pop(context, true), child: const Text('I am back')),
          ],
        ),
      );
      if (ok != true) return;
    }
    await controller.checkIn();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Session closed. Welcome back!')));
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final session = controller.session!;
    final now = controller.now;
    final estimate = controller.estimate;
    final theme = Theme.of(context);
    _hapticOnTransition(session.status);

    final (color, icon, title, subtitle) = switch (session.status) {
      SessionStatus.turnBackWarning => (
          Tokens.amber,
          Icons.u_turn_left,
          'TURN BACK NOW',
          'The way back now takes as long as the time you have left.'
        ),
      SessionStatus.gracePeriod => (
          Tokens.red,
          Icons.notifications_active,
          'CHECK IN NOW',
          'Deadline passed. ${session.contactName} will be alerted when the countdown ends.'
        ),
      SessionStatus.alertSent => (
          Tokens.darkRed,
          Icons.sos,
          'ALERT SENT',
          controller.pendingAlerts > 0
              ? 'Alert queued - waiting for network to reach ${session.contactName}.'
              : 'Alert delivered to ${session.contactName} at ${hhmm(session.alertSentAt!)}.'
        ),
      _ => (
          Tokens.forest,
          Icons.shield,
          'PROTECTED',
          'You can still get back on time. ${session.contactName} is your contact.'
        ),
    };

    final (bigLabel, bigValue) = switch (session.status) {
      SessionStatus.gracePeriod => ('Alert in', countdown(session.graceEnd.difference(now))),
      SessionStatus.alertSent => ('Overdue by', countdown(now.difference(session.deadline))),
      _ => ('Deadline in', countdown(session.deadline.difference(now))),
    };

    return ListView(
      padding: const EdgeInsets.all(Tokens.gap),
      children: [
        if (session.isDemo) ...[const DemoBanner(), const SizedBox(height: Tokens.gap)],
        Semantics(
          liveRegion: true,
          label: '$title. $subtitle',
          child: Card(
            color: color,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(icon, color: Colors.white, size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(title,
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(subtitle, style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 20),
                  Text(bigLabel, style: const TextStyle(color: Colors.white70)),
                  Text(bigValue,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 52,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()])),
                  Text('Back by ${hhmm(session.deadline)} - ${session.activity.label}',
                      style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: Tokens.gap),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: estimate == null
                ? const Row(
                    children: [
                      SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                      SizedBox(width: 16),
                      Expanded(
                          child: Text('Waiting for a GPS fix... The deadline alert works '
                              'even without GPS.')),
                    ],
                  )
                : Column(
                    children: [
                      Text('RETURN CLOCK', style: theme.textTheme.labelLarge),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _Metric(
                              label: 'Turn back in',
                              value: humanDuration(estimate.slack(now, session.deadline))),
                          _Metric(label: 'Way back', value: humanDuration(estimate.returnDuration)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _Metric(
                              label: 'Distance back',
                              value: '${estimate.distanceKm.toStringAsFixed(1)} km'),
                          _Metric(
                              label: 'Pace', value: '${estimate.speedKmh.toStringAsFixed(1)} km/h'),
                        ],
                      ),
                      if (controller.lastPoint != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Last fix ${hhmm(controller.lastPoint!.time)} - '
                          '${controller.lastPoint!.latitude.toStringAsFixed(5)}, '
                          '${controller.lastPoint!.longitude.toStringAsFixed(5)} '
                          '(+/- ${controller.lastPoint!.accuracyM.round()} m)',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
          ),
        ),
        if (controller.pendingAlerts > 0) ...[
          const SizedBox(height: Tokens.gap),
          _PendingAlerts(controller: controller),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: Tokens.forest),
          onPressed: _checkIn,
          icon: const Icon(Icons.check_circle),
          label: Text(session.status == SessionStatus.active ||
                  session.status == SessionStatus.turnBackWarning
              ? 'I AM BACK'
              : 'I AM SAFE'),
        ),
        if (session.status != SessionStatus.alertSent) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => controller.extend(const Duration(minutes: 30)),
            icon: const Icon(Icons.more_time),
            label: const Text('EXTEND +30 MIN'),
          ),
        ],
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()])),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
