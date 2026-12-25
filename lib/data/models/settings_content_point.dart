import 'settings_content_json.dart';

class SettingsContentPoint {
  const SettingsContentPoint({required this.title, required this.body});

  final String title;
  final String body;

  factory SettingsContentPoint.fromJson(Map<String, dynamic> json) {
    return SettingsContentPoint(
      title: readContentString(json['title']),
      body: readContentString(json['body']),
    );
  }
}
