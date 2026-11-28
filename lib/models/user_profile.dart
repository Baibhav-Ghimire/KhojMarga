class UserProfile {
  final String name;
  final String? photoPath;
  final String bio;
  final String phone;
  final String nationality;

  const UserProfile({
    required this.name,
    this.photoPath,
    required this.bio,
    required this.phone,
    required this.nationality,
  });

  UserProfile copyWith({
    String? name,
    String? photoPath,
    bool clearPhoto = false,
    String? bio,
    String? phone,
    String? nationality,
  }) {
    return UserProfile(
      name: name ?? this.name,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      bio: bio ?? this.bio,
      phone: phone ?? this.phone,
      nationality: nationality ?? this.nationality,
    );
  }
}