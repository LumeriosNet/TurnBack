import 'package:material_ui/material_ui.dart';

import 'presentation/app_services.dart';
import 'presentation/screens/home_shell.dart';
import 'presentation/ui_common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TurnBackApp());
}

class TurnBackApp extends StatefulWidget {
  const TurnBackApp({super.key});

  @override
  State<TurnBackApp> createState() => _TurnBackAppState();
}

class _TurnBackAppState extends State<TurnBackApp> {
  late Future<AppServices> _services = AppServices.create();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TurnBack',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: FutureBuilder<AppServices>(
        future: _services,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Scaffold(
              body: StateMessage(
                icon: Icons.error_outline,
                title: 'TurnBack could not start',
                message: 'The local database could not be opened.',
                actionLabel: 'Try again',
                onAction: () => setState(() => _services = AppServices.create()),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return AppScope(services: snapshot.data!, child: const HomeShell());
        },
      ),
    );
  }
}
