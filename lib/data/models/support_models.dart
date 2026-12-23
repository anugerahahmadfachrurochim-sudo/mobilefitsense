/// One support message sent to the backend.
class SupportRequestInput {
  const SupportRequestInput({
    required this.category,
    required this.subject,
    required this.message,
    this.platform = '',
    this.appVersion = '',
  });

  final String category;
  final String subject;
  final String message;
  final String platform;
  final String appVersion;

  Map<String, dynamic> toJson() => {
    'category': category,
    'subject': subject,
    'message': message,
    'platform': platform,
    'appVersion': appVersion,
  };
}
