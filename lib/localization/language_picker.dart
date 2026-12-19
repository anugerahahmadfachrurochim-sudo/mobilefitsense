import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';
import 'locale_controller.dart';

Future<void> showFitSenseLanguagePicker(BuildContext context) async {
  final controller = FitSenseLocaleScope.of(context);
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
            children: [
              Text(
                l10n.language,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              RadioGroup<Locale>(
                groupValue: controller.locale,
                onChanged: (value) {
                  if (value != null) controller.setLocale(value);
                },
                child: Column(
                  children: [
                    RadioListTile<Locale>(
                      value: const Locale('id'),
                      title: Text(l10n.indonesian),
                    ),
                    RadioListTile<Locale>(
                      value: const Locale('en'),
                      title: Text(l10n.english),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
