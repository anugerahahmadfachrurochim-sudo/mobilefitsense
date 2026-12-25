part of 'app_localizations.dart';

// Insights text.

const Map<String, String> insightsId = {
  'insights.personal_insights': 'Insight personal',
  'insights.recovery_check_in': 'Recovery check-in',
  'insights.view_detail': 'Lihat semua',
  'insights.insight_disclaimer':
      'Bukan diagnosis medis. Gunakan sebagai panduan kebiasaan.',
  'insights.evidence': 'Bukti',
  'insights.recommended_actions': 'Tindakan disarankan',
  'insights.priority': 'Prioritas',
};

const Map<String, String> insightsEn = {
  'insights.personal_insights': 'Personal insights',
  'insights.recovery_check_in': 'Recovery check-in',
  'insights.view_detail': 'View detail',
  'insights.insight_disclaimer':
      'Not a medical diagnosis. Use this as a habit guide.',
  'insights.evidence': 'Evidence',
  'insights.recommended_actions': 'Recommended actions',
  'insights.priority': 'Priority',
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
  String get insightEvidence =>
      _text('insights.evidence', insightsId, insightsEn);
  String get insightRecommendedActions =>
      _text('insights.recommended_actions', insightsId, insightsEn);
  String get insightPriority =>
      _text('insights.priority', insightsId, insightsEn);
}
