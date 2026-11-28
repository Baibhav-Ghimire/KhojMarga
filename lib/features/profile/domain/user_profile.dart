import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

@immutable
class UserProfile {
  final String uid;
  final String email;
  final String fullName;
  final String? bio;
  final String? phoneNumber;
  final String? nationalityCode;
  final String? nationalityName;
  final String? photoUrl;
  final String? photoPath;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserProfile({
    required this.uid,
    required this.email,
    required this.fullName,
    this.bio,
    this.phoneNumber,
    this.nationalityCode,
    this.nationalityName,
    this.photoUrl,
    this.photoPath,
    this.createdAt,
    this.updatedAt,
  });

  /// Factory constructor to parse a Firestore document snapshot safely.
  factory UserProfile.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final id = doc.id;

    DateTime? parseTimestamp(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val);
      return null;
    }

    return UserProfile(
      uid: data['uid'] as String? ?? id,
      email: data['email'] as String? ?? '',
      fullName: data['fullName'] as String? ?? 'Trekker',
      bio: data['bio'] as String?,
      phoneNumber: data['phoneNumber'] as String?,
      nationalityCode: data['nationalityCode'] as String?,
      nationalityName: data['nationalityName'] as String?,
      photoUrl: data['photoUrl'] as String?,
      photoPath: data['photoPath'] as String?,
      createdAt: parseTimestamp(data['createdAt']),
      updatedAt: parseTimestamp(data['updatedAt']),
    );
  }

  /// Maps non-server-managed fields to a Map for Firestore writes.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'fullName': fullName.trim(),
      if (bio != null && bio!.isNotEmpty) 'bio': bio!.trim() else 'bio': null,
      if (phoneNumber != null && phoneNumber!.isNotEmpty)
        'phoneNumber': phoneNumber!.trim()
      else
        'phoneNumber': null,
      if (nationalityCode != null && nationalityCode!.isNotEmpty)
        'nationalityCode': nationalityCode
      else
        'nationalityCode': null,
      if (nationalityName != null && nationalityName!.isNotEmpty)
        'nationalityName': nationalityName
      else
        'nationalityName': null,
      'photoUrl': photoUrl,
      'photoPath': photoPath,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Initial profile map for a new user document creation.
  Map<String, dynamic> toInitialMap() {
    final map = toMap();
    map['createdAt'] = FieldValue.serverTimestamp();
    return map;
  }

  UserProfile copyWith({
    String? uid,
    String? email,
    String? fullName,
    String? bio,
    bool clearBio = false,
    String? phoneNumber,
    bool clearPhone = false,
    String? nationalityCode,
    String? nationalityName,
    bool clearNationality = false,
    String? photoUrl,
    String? photoPath,
    bool clearPhoto = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      bio: clearBio ? null : (bio ?? this.bio),
      phoneNumber: clearPhone ? null : (phoneNumber ?? this.phoneNumber),
      nationalityCode: clearNationality ? null : (nationalityCode ?? this.nationalityCode),
      nationalityName: clearNationality ? null : (nationalityName ?? this.nationalityName),
      photoUrl: clearPhoto ? null : (photoUrl ?? this.photoUrl),
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          runtimeType == other.runtimeType &&
          uid == other.uid &&
          email == other.email &&
          fullName == other.fullName &&
          bio == other.bio &&
          phoneNumber == other.phoneNumber &&
          nationalityCode == other.nationalityCode &&
          nationalityName == other.nationalityName &&
          photoUrl == other.photoUrl &&
          photoPath == other.photoPath &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode =>
      uid.hashCode ^
      email.hashCode ^
      fullName.hashCode ^
      bio.hashCode ^
      phoneNumber.hashCode ^
      nationalityCode.hashCode ^
      nationalityName.hashCode ^
      photoUrl.hashCode ^
      photoPath.hashCode ^
      createdAt.hashCode ^
      updatedAt.hashCode;
}
