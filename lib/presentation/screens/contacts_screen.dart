import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../domain/alert_factory.dart';
import '../../domain/models.dart';
import '../app_services.dart';
import '../ui_common.dart';

/// Emergency contacts. Each one is reached through an ntfy topic.
class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  Future<void> _edit(BuildContext context, AppServices services, [Contact? existing]) async {
    final result = await showDialog<Contact>(
        context: context, builder: (_) => _ContactDialog(existing: existing));
    if (result != null) await services.contacts.save(result);
  }

  Future<void> _sendTest(BuildContext context, AppServices services, Contact contact) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(const SnackBar(content: Text('Sending test notification...')));
    try {
      await services.gateway.send(buildTestMessage(contact, DateTime.now()));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Test delivered to ${contact.name}.')));
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
            content: Text('Could not send. Check your connection and try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([services.contacts, services.settings]),
      builder: (context, _) {
        final model = services.contacts;
        Widget body;
        if (model.loading) {
          body = const Center(child: CircularProgressIndicator());
        } else if (model.error != null) {
          body = StateMessage(
            icon: Icons.error_outline,
            title: 'Contacts unavailable',
            message: model.error!,
            actionLabel: 'Try again',
            onAction: model.load,
          );
        } else if (model.contacts.isEmpty) {
          body = StateMessage(
            icon: Icons.people_outline,
            title: 'No contact yet',
            message: 'Add the person who should be warned if you do not check in.',
            actionLabel: 'Add a contact',
            onAction: () => _edit(context, services),
          );
        } else {
          body = ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: model.contacts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final c = model.contacts[i];
              final link = '${services.settings.ntfyServer}/${c.topic}';
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(c.name),
                  subtitle: Text(link),
                  trailing: PopupMenuButton<String>(
                    tooltip: 'Contact actions',
                    onSelected: (action) async {
                      switch (action) {
                        case 'test':
                          await _sendTest(context, services, c);
                        case 'copy':
                          await Clipboard.setData(ClipboardData(text: link));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Subscription link copied.')));
                          }
                        case 'edit':
                          await _edit(context, services, c);
                        case 'delete':
                          await services.contacts.delete(c.id!);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'test', child: Text('Send test notification')),
                      PopupMenuItem(value: 'copy', child: Text('Copy subscription link')),
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
              );
            },
          );
        }
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: body,
          floatingActionButton: model.contacts.isEmpty
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _edit(context, services),
                  icon: const Icon(Icons.person_add),
                  label: const Text('Add contact'),
                ),
        );
      },
    );
  }
}

class _ContactDialog extends StatefulWidget {
  const _ContactDialog({this.existing});
  final Contact? existing;

  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<_ContactDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _topic = TextEditingController(text: widget.existing?.topic ?? _randomTopic());

  /// Unguessable topic: the topic name is the only secret of the channel.
  static String _randomTopic() {
    const chars = 'abcdefghijkmnpqrstuvwxyz23456789';
    final r = math.Random.secure();
    return 'turnback-${List.generate(12, (_) => chars[r.nextInt(chars.length)]).join()}';
  }

  @override
  void dispose() {
    _name.dispose();
    _topic.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context,
        Contact(id: widget.existing?.id, name: _name.text.trim(), topic: _topic.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'New contact' : 'Edit contact'),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                autofocus: widget.existing == null,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Name', hintText: 'Mom'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a name.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _topic,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: 'Alert channel (ntfy topic)',
                  helperText: 'Your contact subscribes to this channel\nin a browser or the ntfy app.',
                  helperMaxLines: 2,
                  suffixIcon: IconButton(
                    tooltip: 'Generate a new channel name',
                    icon: const Icon(Icons.casino),
                    onPressed: () => _topic.text = _randomTopic(),
                  ),
                ),
                validator: (v) => Contact.isValidTopic(v?.trim() ?? '')
                    ? null
                    : '6-64 letters, digits, "-" or "_".',
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton.tonal(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
