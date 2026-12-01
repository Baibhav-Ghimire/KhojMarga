class CountryOption {
  final String code;
  final String name;
  final String dialCode;
  final String flag;

  const CountryOption({
    required this.code,
    required this.name,
    required this.dialCode,
    required this.flag,
  });
}

class UserProfile {
  final String uid;
  final String fullName;
  final String email;
  final String bio;
  final String countryCode;
  final String phoneNumber;
  final String nationality;
  final String nationalityFlag;
  final String? photoUrl;
  final bool hasCustomAvatar;
  final bool isPhoneVerified;

  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.bio,
    required this.countryCode,
    required this.phoneNumber,
    required this.nationality,
    required this.nationalityFlag,
    this.photoUrl,
    this.hasCustomAvatar = false,
    this.isPhoneVerified = true,
  });

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'MK';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get maskedPhone {
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 5) return '$countryCode $phoneNumber';
    final firstTwo = digits.substring(0, 2);
    final lastThree = digits.substring(digits.length - 3);
    return '$countryCode $firstTwo••• ••$lastThree';
  }

  int get completionPercentage {
    int score = 60; // Base: Name, Phone, Nationality completed
    if (bio.trim().isNotEmpty) score += 20;
    if (hasCustomAvatar || (photoUrl != null && photoUrl!.isNotEmpty)) {
      score += 20;
    }
    return score.clamp(0, 100);
  }

  String? get missingSuggestion {
    if (!hasCustomAvatar && (photoUrl == null || photoUrl!.isEmpty)) {
      return 'Add a profile photo so guides can recognize you';
    }
    if (bio.trim().isEmpty) {
      return 'Add a short bio about your trekking experience';
    }
    return null;
  }

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? bio,
    String? countryCode,
    String? phoneNumber,
    String? nationality,
    String? nationalityFlag,
    String? photoUrl,
    bool clearPhotoUrl = false,
    bool? hasCustomAvatar,
    bool? isPhoneVerified,
  }) {
    return UserProfile(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      countryCode: countryCode ?? this.countryCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      nationality: nationality ?? this.nationality,
      nationalityFlag: nationalityFlag ?? this.nationalityFlag,
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
      hasCustomAvatar: hasCustomAvatar ?? this.hasCustomAvatar,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
    );
  }
}