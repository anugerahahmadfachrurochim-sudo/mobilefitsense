import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/common/widgets/activity_list_tile.dart';
import 'package:mobile/common/widgets/app_asset_image.dart';
import 'package:mobile/common/widgets/app_gif_icon.dart';

import 'log_activity_screen.dart';
import 'live_activity_screen.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.activity,
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            IconButton.filledTonal(
              tooltip: l10n.addActivity,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<bool>(
                  builder: (_) => const LogActivityScreen(),
                ),
              ),
              icon: const Icon(Icons.add),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'Mulai olahraga',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const LiveActivityScreen(),
                ),
              ),
              icon: const Icon(Icons.play_arrow),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 140,
          width: double.infinity,
          child: AppPhoto(
            'assets/images/photos/running.jpg',
            radius: 24,
            fallbackAsset: 'assets/icons/images/equipment/shoes.png',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.recentActivity,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        ActivityListTile(
          title: l10n.walking,
          subtitle: l10n.activityToday(24),
          value: '164 kcal',
          iconWidget: const AppGifIcon('shoes', size: 26),
        ),
        const SizedBox(height: 12),
        ActivityListTile(
          title: l10n.heartRate,
          subtitle: l10n.activityAverage(72),
          value: '72 bpm',
          iconWidget: const AppGifIcon('heart', size: 26),
        ),
        const SizedBox(height: 28),
        Text(
          l10n.noActivity,
          textAlign: TextAlign.center,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
