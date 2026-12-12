part of 'app_localizations.dart';

// Onboarding text.

const Map<String, String> onboardingId = {
  'onboarding.onboarding_title': 'Fitness yang memahami dirimu.',
  'onboarding.onboarding_subtitle':
      'Bangun kebiasaan yang terasa personal, terukur, dan berkelanjutan.',
  'onboarding.continue_with_google': 'Lanjut dengan Google',
  'onboarding.data_private': 'Data kamu tetap privat dan aman.',
};

const Map<String, String> onboardingEn = {
  'onboarding.onboarding_title': 'Fitness that understands you.',
  'onboarding.onboarding_subtitle':
      'Build habits that feel personal, measurable, and sustainable.',
  'onboarding.continue_with_google': 'Continue with Google',
  'onboarding.data_private': 'Your data stays private and secure.',
};

extension OnboardingText on AppLocalizations {
  String get onboardingTitle =>
      _text('onboarding.onboarding_title', onboardingId, onboardingEn);
  String get onboardingSubtitle =>
      _text('onboarding.onboarding_subtitle', onboardingId, onboardingEn);
  String get continueWithGoogle =>
      _text('onboarding.continue_with_google', onboardingId, onboardingEn);
  String get dataPrivate =>
      _text('onboarding.data_private', onboardingId, onboardingEn);
}
