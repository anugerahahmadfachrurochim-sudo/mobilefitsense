part of 'app_localizations.dart';

// Gym text.

const Map<String, String> gymId = {
  'gym.title': 'Gym',
  'gym.subtitle': 'Latihan beban untuk kekuatan dan massa otot.',
};

const Map<String, String> gymEn = {
  'gym.title': 'Gym',
  'gym.subtitle': 'Weight training for strength and muscle.',
};

extension GymText on AppLocalizations {
  String get gymTitle => _text('gym.title', gymId, gymEn);
  String get gymSubtitle => _text('gym.subtitle', gymId, gymEn);
}
