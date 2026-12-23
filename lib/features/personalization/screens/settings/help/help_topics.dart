import 'package:material_ui/material_ui.dart';

import '../../../../../localization/app_localizations.dart';
import '../account_settings_screen.dart';
import '../notification_settings_screen.dart';
import '../privacy_security_screen.dart';

/// A real settings screen attached to a help topic.
enum HelpTopic { account, notifications, privacy }

extension HelpTopicUi on HelpTopic {
  IconData get icon => switch (this) {
    HelpTopic.account => Icons.manage_accounts_outlined,
    HelpTopic.notifications => Icons.notifications_none_outlined,
    HelpTopic.privacy => Icons.shield_outlined,
  };

  String label(AppLocalizations l10n) => switch (this) {
    HelpTopic.account => l10n.accountMenu,
    HelpTopic.notifications => l10n.notifications,
    HelpTopic.privacy => l10n.privacy,
  };

  Widget destination() => switch (this) {
    HelpTopic.account => const AccountSettingsScreen(),
    HelpTopic.notifications => const NotificationSettingsScreen(),
    HelpTopic.privacy => const PrivacySecurityScreen(),
  };
}

/// Maps a help item, or one of its numbered points, to a working screen.
///
/// The help catalog is backend-managed, so the mapping keys on stable item
/// ids and point positions instead of localized titles.
HelpTopic? helpTopicFor(String itemId, int? pointIndex) {
  if (itemId == 'help.faq.profile') return HelpTopic.account;
  if (itemId == 'help.faq.notifications') return HelpTopic.notifications;
  if (itemId == 'help.faq.health' || itemId == 'help.faq.privacy') {
    return HelpTopic.privacy;
  }
  if (itemId == 'help.faq.heading') {
    return switch (pointIndex) {
      0 => HelpTopic.account,
      1 => HelpTopic.notifications,
      2 => HelpTopic.privacy,
      _ => null,
    };
  }
  return null;
}
