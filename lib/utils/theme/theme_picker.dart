import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';

import 'theme_controller.dart';

Future<void> showFitSenseThemePicker(BuildContext context) async {
  final controller = FitSenseThemeScope.of(context);
  final l10n = AppLocalizations.of(context);
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.appearance,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.appearanceDescription,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              RadioGroup<FitSenseThemeMode>(
                groupValue: controller.mode,
                onChanged: (value) {
                  if (value != null) controller.setMode(value);
                },
                child: Column(
                  children: FitSenseThemeMode.values
                      .map(
                        (mode) => RadioListTile<FitSenseThemeMode>(
                          value: mode,
                          secondary: Icon(mode.icon),
                          title: Text(mode.label),
                          subtitle: mode == FitSenseThemeMode.system
                              ? Text(l10n.followSystem)
                              : null,
                          contentPadding: EdgeInsets.zero,
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
