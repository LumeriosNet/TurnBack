import 'package:material_ui/material_ui.dart';

import 'contacts_screen.dart';
import 'history_screen.dart';
import 'protection_screen.dart';
import 'settings_screen.dart';

/// Four top-level destinations in a bottom navigation bar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _goTo(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    const titles = ['TurnBack', 'History', 'Contacts', 'Settings'];
    return Scaffold(
      appBar: AppBar(title: Text(titles[_index])),
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: [
            ProtectionScreen(onOpenContacts: () => _goTo(2)),
            HistoryScreen(visible: _index == 1),
            const ContactsScreen(),
            const SettingsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.shield_outlined), selectedIcon: Icon(Icons.shield), label: 'Protection'),
          NavigationDestination(icon: Icon(Icons.history), label: 'History'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Contacts'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
