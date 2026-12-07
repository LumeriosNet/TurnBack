import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../ui_common.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _form = GlobalKey<FormState>();
  TextEditingController? _server;

  @override
  void dispose() {
    _server?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final settings = services.settings;
    _server ??= TextEditingController(text: settings.ntfyServer);
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([settings, services.controller]),
      builder: (context, _) {
        final locked = services.controller.hasSession;
        return ListView(
          padding: const EdgeInsets.all(Tokens.gap),
          children: [
            if (locked)
              const Padding(
                padding: EdgeInsets.only(bottom: Tokens.gap),
                child: Text('Settings are locked while a protection session is running.'),
              ),
            Card(
              child: SwitchListTile(
                secondary: const Icon(Icons.fast_forward),
                title: const Text('Demo mode'),
                subtitle: const Text('Time runs 60x faster and the GPS track is simulated. '
                    'Alerts are really sent.'),
                value: settings.demoMode,
                onChanged: locked ? null : settings.setDemoMode,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: const Text('Grace period'),
                subtitle: const Text('Time between the deadline and the alert.'),
                trailing: DropdownButton<int>(
                  value: settings.graceMinutes,
                  underline: const SizedBox.shrink(),
                  onChanged: locked ? null : (v) => settings.setGraceMinutes(v!),
                  items: const [
                    DropdownMenuItem(value: 5, child: Text('5 min')),
                    DropdownMenuItem(value: 10, child: Text('10 min')),
                    DropdownMenuItem(value: 15, child: Text('15 min')),
                    DropdownMenuItem(value: 30, child: Text('30 min')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      TextFormField(
                        controller: _server,
                        enabled: !locked,
                        keyboardType: TextInputType.url,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          labelText: 'Alert server (ntfy)',
                          helperText: 'Public server by default; a self-hosted one also works.',
                        ),
                        validator: (v) => AppSettings.isValidServer(v?.trim() ?? '')
                            ? null
                            : 'Enter an https:// address.',
                      ),
                      TextButton(
                        onPressed: locked
                            ? null
                            : () async {
                                if (!_form.currentState!.validate()) return;
                                await settings.setNtfyServer(_server!.text.trim());
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Server saved.')));
                                }
                              },
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Good to know', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              '- Keep TurnBack open on screen during a trip: this version does not '
              'track in the background.\n'
              '- The alert is sent by this phone. If the phone is destroyed or has no '
              'network at all, the alert waits until the network returns.\n'
              '- TurnBack is a study project, not a certified rescue device.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text('TurnBack 1.0.0 - CO3043, HCMUT', style: theme.textTheme.bodySmall),
          ],
        );
      },
    );
  }
}
