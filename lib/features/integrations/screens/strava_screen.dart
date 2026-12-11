import 'package:material_ui/material_ui.dart';
import '../../../localization/app_localizations.dart';

/// Compatibility screen. Sports tracking belongs to ActivityScreen.
class StravaScreen extends StatelessWidget {
  const StravaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.activity)),
      body: Center(child: Text(l10n.useActivityForSports)),
    );
  }
}
