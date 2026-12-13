import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Decodes an avatar stored as an https URL or an inline base64 data URI.
ImageProvider<Object>? profileAvatarImage(String? avatarUrl) {
  final value = avatarUrl?.trim() ?? '';
  if (value.isEmpty) return null;
  if (value.startsWith('data:image/')) {
    final comma = value.indexOf(',');
    if (comma < 0) return null;
    try {
      return MemoryImage(base64Decode(value.substring(comma + 1)));
    } catch (_) {
      return null;
    }
  }
  if (value.startsWith('http://') || value.startsWith('https://')) {
    return NetworkImage(value);
  }
  return null;
}

/// Picks a gallery image, downsizes it, and returns a compact data URI that
/// the profile endpoint can store without a separate file service.
Future<String?> pickProfileAvatar() async {
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 512,
    maxHeight: 512,
    imageQuality: 70,
  );
  if (picked == null) return null;
  final bytes = await picked.readAsBytes();
  if (bytes.isEmpty) return null;
  final mimeType = picked.mimeType ?? 'image/jpeg';
  return 'data:$mimeType;base64,${base64Encode(bytes)}';
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    this.avatarUrl,
    this.radius = 48,
    this.fallbackIcon = Icons.person_outline,
  });

  final String? avatarUrl;
  final double radius;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final image = profileAvatarImage(avatarUrl);
    return CircleAvatar(
      radius: radius,
      backgroundImage: image,
      child: image == null ? Icon(fallbackIcon, size: radius) : null,
    );
  }
}
