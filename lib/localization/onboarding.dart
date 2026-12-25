part of 'app_localizations.dart';

// Onboarding text.

const Map<String, String> onboardingId = {
  'onboarding.onboarding_title': 'FitSense yang memahami dirimu.',
  'onboarding.onboarding_subtitle':
      'Bangun kebiasaan yang terasa personal, terukur, dan berkelanjutan.',
  'onboarding.continue_with_google': 'Lanjut dengan Google',
  'onboarding.legal_prefix': 'Dengan melanjutkan, kamu menyetujui ',
  'onboarding.legal_conjunction': ' dan ',
  'onboarding.legal_suffix': '.',
};

const Map<String, String> onboardingEn = {
  'onboarding.onboarding_title': 'FitSense that understands you.',
  'onboarding.onboarding_subtitle':
      'Build habits that feel personal, measurable, and sustainable.',
  'onboarding.continue_with_google': 'Continue with Google',
  'onboarding.legal_prefix': 'By continuing, you agree to our ',
  'onboarding.legal_conjunction': ' and ',
  'onboarding.legal_suffix': '.',
};

extension OnboardingText on AppLocalizations {
  String get onboardingTitle =>
      _text('onboarding.onboarding_title', onboardingId, onboardingEn);
  String get onboardingSubtitle =>
      _text('onboarding.onboarding_subtitle', onboardingId, onboardingEn);
  String get continueWithGoogle =>
      _text('onboarding.continue_with_google', onboardingId, onboardingEn);
  String get onboardingLegalPrefix =>
      _text('onboarding.legal_prefix', onboardingId, onboardingEn);
  String get onboardingLegalConjunction =>
      _text('onboarding.legal_conjunction', onboardingId, onboardingEn);
  String get onboardingLegalSuffix =>
      _text('onboarding.legal_suffix', onboardingId, onboardingEn);
}
