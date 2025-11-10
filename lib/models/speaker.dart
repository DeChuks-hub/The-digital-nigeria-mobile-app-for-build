// models/speaker.dart
class Speaker {
  final int id;
  final String firstName;
  final String lastName;
  final String? organisation;
  final String? position; // API has "postion" typo; we normalize to position
  final String? bio;
  final String? photoUrl;    // main image
  final String? thumbUrl;    // thumbnail/preview if you want it

  Speaker({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.organisation,
    this.position,
    this.bio,
    this.photoUrl,
    this.thumbUrl,
  });

  String get fullName => [firstName, lastName].where((s) => s.isNotEmpty).join(' ');

  factory Speaker.fromJson(Map<String, dynamic> j) {
    // photo structure: { url, thumbnail, preview, original_url, preview_url }
    String? _pickPhoto(Map<String, dynamic>? p) {
      if (p == null) return null;
      return p['url'] ??
          p['original_url'] ??
          p['preview'] ??
          p['preview_url'] ??
          p['thumbnail'];
    }

    final photo = j['photo'] as Map<String, dynamic>?;
    final media = (j['media'] is List && (j['media'] as List).isNotEmpty)
        ? (j['media'] as List).first as Map<String, dynamic>
        : null;

    // prefer "photo" block, fall back to first "media" item
    final mainPhoto = photo ?? media;

    return Speaker(
      id: (j['id'] as num?)?.toInt() ?? 0,
      firstName: (j['firstname'] as String?)?.trim() ?? '',
      lastName: (j['lastname'] as String?)?.trim() ?? '',
      organisation: (j['organisation'] as String?)?.trim(),
      // handle API typo "postion" and also "position" if it ever gets fixed
      position: (j['postion'] ?? j['position'])?.toString().trim(),
      bio: (j['bio'] as String?),
      photoUrl: _pickPhoto(mainPhoto),
      thumbUrl: mainPhoto?['thumbnail'] ?? mainPhoto?['preview'] ?? mainPhoto?['preview_url'],
    );
  }

  Map<String, dynamic> toUiMap() {
    // If your UI still expects a Map like before, use this:
    return {
      'id': id,
      'name': fullName,
      'company': organisation ?? '',
      'title': position ?? '',
      'photo': photoUrl ?? thumbUrl ?? '',
      'bio': bio ?? '',
    };
  }
}
