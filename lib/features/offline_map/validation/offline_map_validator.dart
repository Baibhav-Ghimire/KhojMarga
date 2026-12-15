class OfflineMapValidator {
  static String? validateRegionId(String? id) {
    if (id == null || id.trim().isEmpty) {
      return 'Region ID cannot be empty';
    }
    return null;
  }
}
