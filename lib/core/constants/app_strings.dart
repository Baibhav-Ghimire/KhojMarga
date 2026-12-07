/// Central repository for all user-facing strings in KhojMarga.
/// Keeping all strings here enables clean maintenance and future localization (e.g. Nepali).
abstract class AppStrings {
  // App General
  static const String appName = 'KhojMarga';
  static const String appTagline = 'Nepal Trekking Discovery & Planning';

  // Navigation
  static const String navTreks = 'Treks';
  static const String navProfile = 'Profile';

  // Auth / Login Prompt
  static const String loginRequiredTitle = 'Sign In Required';
  static const String loginRequiredMessage = 'Please sign in to view and edit your personal trekker profile.';
  static const String signInWithGoogle = 'Sign in with Google';
  static const String signInWithEmail = 'Sign in with Email';
  static const String signOut = 'Sign Out';
  static const String signOutConfirm = 'Are you sure you want to sign out?';

  // Profile View Screen
  static const String profileTitle = 'My Profile';
  static const String editProfile = 'Edit Profile';
  static const String noBioAdded = 'No bio added yet. Tell us about your trekking journey!';
  static const String phoneNotSet = 'Not set';
  static const String nationalityNotSet = 'Not set';
  static const String phoneLabel = 'Phone';
  static const String nationalityLabel = 'Nationality';
  static const String emailLabel = 'Email';

  // Profile Edit Screen
  static const String editProfileTitle = 'Edit Profile';
  static const String saveChanges = 'Save Changes';
  static const String saving = 'Saving...';
  static const String fullNameLabel = 'Full Name';
  static const String bioLabel = 'Bio';
  static const String bioHint = 'Share a bit about your trekking experience...';
  static const String phoneHint = '+9779812345678';
  static const String selectNationality = 'Select Nationality';
  static const String changePhoto = 'Change photo';
  static const String chooseFromGallery = 'Choose from gallery';
  static const String takePhoto = 'Take a photo';
  static const String removePhoto = 'Remove photo';
  static const String unsavedChangesTitle = 'Unsaved Changes';
  static const String unsavedChangesMessage = 'You have unsaved changes. Are you sure you want to discard them?';
  static const String discard = 'Discard';
  static const String keepEditing = 'Keep Editing';
  static const String profileUpdatedSuccess = 'Profile updated successfully';

  // Profile Validation Messages
  static const String nameRequired = 'Full name is required';
  static const String nameTooShort = 'Name must be at least 2 characters';
  static const String nameTooLong = 'Name cannot exceed 60 characters';
  static const String bioTooLong = 'Bio cannot exceed 300 characters';
  static const String invalidPhoneFormat = 'Phone must be in E.164 format (e.g. +9779812345678)';
  static const String photoTooLarge = 'Image size exceeds 5 MB. Please select a smaller photo.';
  static const String unsupportedImageType = 'Only JPEG, PNG, and WebP images are supported.';
  static const String photoUploadOfflineError = 'Photo upload requires an internet connection.';

  // Trek Search Screen
  static const String exploreTreksTitle = 'Explore Nepal Treks';
  static const String searchHint = 'Search trek name, region, or keywords...';
  static const String filterTitle = 'Filter Treks';
  static const String regionLabel = 'Region';
  static const String difficultyLabel = 'Difficulty';
  static const String durationLabel = 'Duration';
  static const String seasonLabel = 'Best Season';
  static const String clearFilters = 'Clear Filters';
  static const String resetFilters = 'Reset Filters';
  static const String applyFilters = 'Apply Filters';
  static const String noResultsTitle = 'No matching treks found';
  static const String noResultsMessage = 'Try adjusting your search query or filters.';
  static const String emptyCatalogTitle = 'No treks available';
  static const String emptyCatalogMessage = 'Trek catalog is currently empty. Check back later!';
  static const String showingResults = 'Showing';

  // Trek Detail Screen
  static const String maxAltitudeLabel = 'Max Altitude';
  static const String durationDaysFormat = 'days';
  static const String requiredPermitsTitle = 'Required Permits';
  static const String noPermitsRequired = 'No special permits listed for this trek.';
  static const String itineraryTitle = 'Day-by-Day Itinerary';
  static const String dayLabel = 'Day';
  static const String walkingHoursLabel = 'hours walking';
  static const String accommodationLabel = 'Stay';
  static const String safetyNoteTitle = 'Altitude & Safety Notice';
  static const String trekNotFoundTitle = 'Trek Not Found';
  static const String trekNotFoundMessage = 'The requested trek could not be found or is no longer published.';

  // Error & Status Messages
  static const String retry = 'Retry';
  static const String offlineMode = 'You are currently offline. Showing cached trek data.';
  static const String errorGeneric = 'An unexpected error occurred. Please try again.';
  static const String errorNetwork = 'Network connection issue. Please check your internet connection.';
  static const String errorPermissionDenied = 'Permission denied. You do not have access to perform this action.';
  static const String errorNotFound = 'The requested item was not found.';
  static const String errorUnauthorized = 'Authentication required. Please sign in again.';
  static const String cancel = 'Cancel';
  static const String ok = 'OK';
}
