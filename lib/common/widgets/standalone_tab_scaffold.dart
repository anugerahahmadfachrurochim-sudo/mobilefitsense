import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';

/// Gives a tab screen its own Scaffold/AppBar when it is opened as a separate
/// route instead of being embedded in the home bottom navigation.
class StandaloneTabScaffold extends StatelessWidget {
  const StandaloneTabScaffold({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(title))),
      body: SafeArea(child: child),
    );
  }
}
