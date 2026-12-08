/// Roles available in the frontend signup flow.
enum UserRole {
  trekker,
  guide;

  String get label => switch (this) {
    UserRole.trekker => 'Trekker',
    UserRole.guide => 'Guide',
  };

  static UserRole? fromString(String? value) {
    for (final role in UserRole.values) {
      if (role.name == value) return role;
    }
    return null;
  }
}
