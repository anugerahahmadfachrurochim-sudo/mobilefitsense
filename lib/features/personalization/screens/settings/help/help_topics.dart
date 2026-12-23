import 'package:material_ui/material_ui.dart';

import '../../../../../localization/app_localizations.dart';
import '../account_settings_screen.dart';
import '../notification_settings_screen.dart';
import '../privacy_security_screen.dart';
import '../settings_content_widgets.dart';
import 'help_faq_screen.dart';
import 'support/support_screen.dart';

/// A real screen attached to a help topic.
enum HelpTopic { account, notifications, privacy, faq, support }

extension HelpTopicUi on HelpTopic {
  IconData get icon => switch (this) {
    HelpTopic.account => Icons.manage_accounts_outlined,
    HelpTopic.notifications => Icons.notifications_none_outlined,
    HelpTopic.privacy => Icons.shield_outlined,
    HelpTopic.faq => Icons.question_answer_outlined,
    HelpTopic.support => Icons.email_outlined,
  };

  Widget destination({
    SettingsContentRepositoryBuilder? contentLoader,
  }) => switch (this) {
    HelpTopic.account => AccountSettingsScreen(contentLoader: contentLoader),
    HelpTopic.notifications => NotificationSettingsScreen(
      contentLoader: contentLoader,
    ),
    HelpTopic.privacy => PrivacySecurityScreen(contentLoader: contentLoader),
    HelpTopic.faq => HelpFaqScreen(contentLoader: contentLoader),
    HelpTopic.support => HelpSupportScreen(contentLoader: contentLoader),
  };
}

/// Button label for a topic shortcut, or `null` when the topic opens
/// directly from a point instead of being offered as a shortcut.
String? helpTopicLabel(HelpTopic topic, AppLocalizations l10n) {
  return switch (topic) {
    HelpTopic.account => l10n.accountMenu,
    HelpTopic.notifications => l10n.notifications,
    HelpTopic.privacy => l10n.privacy,
    HelpTopic.faq || HelpTopic.support => null,
  };
}

/// Maps a help item page (no point selected) to a settings shortcut.
///
/// The help catalog is backend-managed, so the mapping keys on stable item
/// ids instead of localized titles.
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

/// The useful screen a numbered point opens directly, when one exists.
HelpTopic? helpPointTopicFor(String itemId, int index) {
  return switch ((itemId, index)) {
    ('help.hero', 0) || ('help.center', 0) => HelpTopic.faq,
    ('help.hero', 1) || ('help.center', 1) => HelpTopic.support,
    ('help.faq.heading', 0) => HelpTopic.account,
    ('help.faq.heading', 1) => HelpTopic.notifications,
    ('help.faq.heading', 2) => HelpTopic.privacy,
    _ => null,
  };
}
