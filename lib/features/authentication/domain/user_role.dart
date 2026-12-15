/// Who the person is on KhojMarga, chosen at signup (US 1.3).
enum UserRole {
  trekker,
  guide;

  /// Name stored with the account (`'trekker'` / `'guide'`).
  String get storageValue => name;

  String get label => switch (this) {
    UserRole.trekker => 'Trekker',
    UserRole.guide => 'Guide',
  };

  String get description => switch (this) {
    UserRole.trekker => 'Discover, plan and track treks.',
    UserRole.guide => 'Lead groups and support trekkers.',
  };

  /// Parses a stored value; returns `null` for anything unrecognised so
  /// callers decide the fallback rather than crashing on bad data.
  static UserRole? tryParse(String? value) {
    if (value == null) return null;
    final normalized = value.trim().toLowerCase();
    for (final role in UserRole.values) {
      if (role.name == normalized) return role;
    }
    return null;
  }
}
