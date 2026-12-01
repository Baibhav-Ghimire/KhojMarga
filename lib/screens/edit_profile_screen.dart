import 'package:flutter/material.dart';

import '../data/mock_nepal.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';

class EditProfileScreen extends StatefulWidget {
  final UserProfile initialProfile;

  const EditProfileScreen({super.key, required this.initialProfile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late final TextEditingController _phoneController;

  late String _selectedDialCode;
  late String _selectedNationality;
  late String _selectedNationalityFlag;
  late bool _hasCustomAvatar;

  bool _isUploadingPhoto = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.initialProfile;
    _nameController = TextEditingController(text: p.fullName);
    _bioController = TextEditingController(text: p.bio);
    _phoneController = TextEditingController(text: p.phoneNumber);
    _selectedDialCode = p.countryCode;
    _selectedNationality = p.nationality;
    _selectedNationalityFlag = p.nationalityFlag;
    _hasCustomAvatar = p.hasCustomAvatar;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  bool get _isDirty {
    final p = widget.initialProfile;
    return _nameController.text.trim() != p.fullName ||
        _bioController.text.trim() != p.bio ||
        _phoneController.text.trim() != p.phoneNumber ||
        _selectedDialCode != p.countryCode ||
        _selectedNationality != p.nationality ||
        _hasCustomAvatar != p.hasCustomAvatar;
  }

  Future<bool> _handleBackNavigation() async {
    if (!_isDirty || _isSaving) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your profile changes haven’t been saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> _openPhotoSourceSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        final textTheme = Theme.of(context).textTheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Profile photo', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: const Text('Take photo'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _simulatePhotoUpload();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Choose from gallery'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _simulatePhotoUpload();
                  },
                ),
                if (_hasCustomAvatar)
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.error,
                    ),
                    title: Text(
                      'Remove current photo',
                      style: textTheme.labelLarge?.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      // TODO: Delete avatar from Firebase Storage
                      setState(() => _hasCustomAvatar = false);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _simulatePhotoUpload() async {
    // TODO: Pick image with image_picker & upload to Firebase Storage users/{uid}/profile/avatar.jpg
    setState(() => _isUploadingPhoto = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _isUploadingPhoto = false;
      _hasCustomAvatar = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Photo uploaded')),
    );
  }

  Future<void> _openNationalityPicker() async {
    String query = '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final textTheme = Theme.of(context).textTheme;
            final filtered = MockNepalData.allNationalities
                .where(
                  (c) => c.name.toLowerCase().contains(query.trim().toLowerCase()),
            )
                .toList();

            return DraggableScrollableSheet(
              initialChildSize: 0.82,
              minChildSize: 0.5,
              maxChildSize: 0.94,
              expand: false,
              builder: (context, scrollController) {
                return Column(
                  children: [
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Text('Select nationality', style: textTheme.titleLarge),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Close',
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm,
                      ),
                      child: TextField(
                        onChanged: (val) => setSheetState(() => query = val),
                        decoration: const InputDecoration(
                          hintText: 'Search country...',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        children: [
                          if (query.trim().isEmpty) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.lg,
                                AppSpacing.md,
                                AppSpacing.lg,
                                AppSpacing.xs,
                              ),
                              child: Text(
                                'SUGGESTED',
                                style: textTheme.labelSmall,
                              ),
                            ),
                            ...MockNepalData.suggestedNationalities.map(
                                  (country) => ListTile(
                                leading: Text(
                                  country.flag,
                                  style: const TextStyle(fontSize: 22),
                                ),
                                title: Text(country.name),
                                trailing: _selectedNationality == country.name
                                    ? const Icon(
                                  Icons.check_rounded,
                                  color: AppColors.primary,
                                )
                                    : null,
                                onTap: () {
                                  setState(() {
                                    _selectedNationality = country.name;
                                    _selectedNationalityFlag = country.flag;
                                  });
                                  Navigator.pop(ctx);
                                },
                              ),
                            ),
                            const Divider(color: AppColors.outlineVariant),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.lg,
                                AppSpacing.sm,
                                AppSpacing.lg,
                                AppSpacing.xs,
                              ),
                              child: Text(
                                'ALL COUNTRIES',
                                style: textTheme.labelSmall,
                              ),
                            ),
                          ],
                          ...filtered.map(
                                (country) => ListTile(
                              leading: Text(
                                country.flag,
                                style: const TextStyle(fontSize: 22),
                              ),
                              title: Text(country.name),
                              trailing: _selectedNationality == country.name
                                  ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.primary,
                              )
                                  : null,
                              onTap: () {
                                setState(() {
                                  _selectedNationality = country.name;
                                  _selectedNationalityFlag = country.flag;
                                });
                                Navigator.pop(ctx);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    // TODO: Write updated UserProfile document to Cloud Firestore users/{uid}
    await Future<void>.delayed(const Duration(milliseconds: 650));

    final phoneChanged =
        _phoneController.text.trim() != widget.initialProfile.phoneNumber ||
            _selectedDialCode != widget.initialProfile.countryCode;

    final updated = widget.initialProfile.copyWith(
      fullName: _nameController.text.trim(),
      bio: _bioController.text.trim(),
      countryCode: _selectedDialCode,
      phoneNumber: _phoneController.text.trim(),
      nationality: _selectedNationality,
      nationalityFlag: _selectedNationalityFlag,
      hasCustomAvatar: _hasCustomAvatar,
      isPhoneVerified: phoneChanged ? false : widget.initialProfile.isPhoneVerified,
    );

    if (!mounted) return;
    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _handleBackNavigation();
        if (shouldPop && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit profile'),
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () async {
              if (await _handleBackNavigation() && context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              // 1. Avatar Upload Control
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _isUploadingPhoto ? null : _openPhotoSourceSheet,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircleAvatar(
                            radius: 48,
                            backgroundColor: _hasCustomAvatar
                                ? AppColors.primary
                                : AppColors.primaryContainer,
                            child: _hasCustomAvatar
                                ? const Icon(
                              Icons.landscape_rounded,
                              size: 44,
                              color: Colors.white,
                            )
                                : Text(
                              widget.initialProfile.initials,
                              style: textTheme.headlineMedium?.copyWith(
                                color: AppColors.onPrimaryContainer,
                              ),
                            ),
                          ),
                          if (_isUploadingPhoto)
                            const SizedBox(
                              width: 96,
                              height: 96,
                              child: CircularProgressIndicator(strokeWidth: 3),
                            ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: _isUploadingPhoto ? null : _openPhotoSourceSheet,
                      child: const Text('Change photo'),
                    ),
                    Text(
                      'JPG, PNG or HEIC, up to 10 MB',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // 2. Full Name Field
              Text('Full name *', style: textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              TextFormField(
                controller: _nameController,
                onChanged: (_) => setState(() {}),
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Enter your full name',
                ),
                validator: (val) {
                  final trimmed = (val ?? '').trim();
                  if (trimmed.isEmpty) return 'Full name is required';
                  if (trimmed.length < 2 || trimmed.length > 80) {
                    return 'Name must be between 2 and 80 characters';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppSpacing.lg),

              // 3. Bio Field with Live 0/240 Counter
              Row(
                children: [
                  Text('Bio', style: textTheme.labelLarge),
                  const Spacer(),
                  Text(
                    '${_bioController.text.length}/240',
                    style: AppTheme.monoStyle(
                      fontSize: 12,
                      color: _bioController.text.length > 240
                          ? AppColors.error
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              TextFormField(
                controller: _bioController,
                maxLines: 3,
                maxLength: 240,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  counterText: '',
                  hintText:
                  'Share a little about yourself and your trekking interests',
                ),
                validator: (val) {
                  if ((val ?? '').length > 240) {
                    return 'Bio must be 240 characters or fewer';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppSpacing.lg),

              // 4. Phone Number with Grouped Country Code Selector
              Text('Phone number *', style: textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 118,
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedDialCode,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 14,
                        ),
                      ),
                      items: MockNepalData.dialCodes
                          .map(
                            (c) => DropdownMenuItem(
                          value: c.dialCode,
                          child: Text('${c.flag} ${c.dialCode}'),
                        ),
                      )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedDialCode = val);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: '9841234567',
                      ),
                      validator: (val) {
                        final digits =
                        (val ?? '').replaceAll(RegExp(r'\D'), '');
                        if (digits.isEmpty) {
                          return 'Phone number is required';
                        }
                        if (digits.length < 7 || digits.length > 15) {
                          return 'Enter a valid phone number (7–15 digits)';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Used for account and safety-related communication',
                style: textTheme.bodySmall,
              ),

              const SizedBox(height: AppSpacing.lg),

              // 5. Nationality Picker Field
              Text('Nationality *', style: textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.input),
                onTap: _openNationalityPicker,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    suffixIcon: Icon(Icons.chevron_right_rounded),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _selectedNationalityFlag,
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        _selectedNationality,
                        style: textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // 6. Privacy Reassurance Info Card
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your contact details are private',
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Your phone number is never shown publicly and is only shared with your confirmed trekking guide or SOS contacts.',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),

        // 7. Sticky Bottom Save Button
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: FilledButton(
              onPressed: (!_isDirty || _isSaving) ? null : _saveProfile,
              child: _isSaving
                  ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Text('Saving...'),
                ],
              )
                  : const Text('Save changes'),
            ),
          ),
        ),
      ),
    );
  }
}