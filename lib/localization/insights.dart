part of 'app_localizations.dart';

// Insights text.

const Map<String, String> insightsId = {
  'insights.personal_insights': 'Insight personal',
  'insights.recovery_check_in': 'Recovery check-in',
  'insights.view_detail': 'Lihat detail',
  'insights.insight_disclaimer':
      'Bukan diagnosis medis. Gunakan sebagai panduan kebiasaan.',
};

const Map<String, String> insightsEn = {
  'insights.personal_insights': 'Personal insights',
  'insights.recovery_check_in': 'Recovery check-in',
  'insights.view_detail': 'View detail',
  'insights.insight_disclaimer':
      'Not a medical diagnosis. Use this as a habit guide.',
};

extension InsightsText on AppLocalizations {
  String get personalInsights =>
      _text('insights.personal_insights', insightsId, insightsEn);
  String get recoveryCheckIn =>
      _text('insights.recovery_check_in', insightsId, insightsEn);
  String get viewDetail =>
      _text('insights.view_detail', insightsId, insightsEn);
  String get insightDisclaimer =>
      _text('insights.insight_disclaimer', insightsId, insightsEn);
}
