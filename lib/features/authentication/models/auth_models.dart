class AuthSession {
  const AuthSession({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.isNewUser = false,
  });

  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final bool isNewUser;

  Map<String, dynamic> toJson() => {
    'uid': uid,
    if (email != null) 'email': email,
    if (displayName != null) 'displayName': displayName,
    if (photoUrl != null) 'photoUrl': photoUrl,
    'isNewUser': isNewUser,
  };

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      uid: json['uid'] as String? ?? '',
      email: json['email'] as String?,
      displayName: json['displayName'] as String?,
      photoUrl: json['photoUrl'] as String?,
      isNewUser: json['isNewUser'] as bool? ?? false,
    );
  }
}
