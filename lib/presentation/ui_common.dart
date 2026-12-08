/// Design tokens and small shared widgets (Material 3, outdoor palette).
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';

abstract final class Tokens {
  static const cream = Color(0xFFF5F7F2);
  static const forest = Color(0xFF2E5A27);
  static const amber = Color(0xFF9A5B00);
  static const red = Color(0xFFC62828);
  static const darkRed = Color(0xFF7F0000);

  /// Glove-friendly primary action height (Material minimum is 48 dp).
  static const double bigButton = 64;
  static const double gap = 16;
  static const double radius = 16;
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: Tokens.forest, surface: Tokens.cream);
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: Tokens.cream,
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      backgroundColor: Tokens.cream,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radius)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(Tokens.bigButton),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radius)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(Tokens.bigButton),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radius)),
      ),
    ),
  );
}

String two(int n) => n.toString().padLeft(2, '0');
String hhmm(DateTime t) => '${two(t.hour)}:${two(t.minute)}';

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
String dayMonth(DateTime t) => '${t.day} ${_months[t.month - 1]}';

/// 01:05:09 style countdown (never negative).
String countdown(Duration d) {
  if (d.isNegative) d = Duration.zero;
  return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
}

/// "1 h 05" / "12 min" style duration.
String humanDuration(Duration d) {
  if (d.isNegative) d = Duration.zero;
  final minutes = (d.inSeconds / 60).round();
  final h = minutes ~/ 60, m = minutes % 60;
  return h > 0 ? '$h h ${two(m)}' : '$m min';
}

IconData activityIcon(ActivityType a) => switch (a) {
      ActivityType.hiking => Icons.hiking,
      ActivityType.cycling => Icons.directions_bike,
      ActivityType.motorbike => Icons.two_wheeler,
    };

/// Centered icon + message + optional action: used for empty and error states.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(message, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: 24),
              FilledButton.tonal(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Striped notice shown whenever the simulator is driving the session.
class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3CD),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Tokens.amber),
        ),
        child: const Row(
          children: [
            Icon(Icons.fast_forward, color: Tokens.amber),
            SizedBox(width: 12),
            Expanded(
              child: Text('DEMO MODE - time runs 60x faster, GPS is simulated',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
}
