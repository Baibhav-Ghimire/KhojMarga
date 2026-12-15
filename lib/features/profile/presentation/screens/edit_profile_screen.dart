import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/user_profile.dart';
import '../providers/profile_providers.dart';
import '../widgets/nationality_picker_field.dart';
import '../widgets/photo_source_sheet.dart';
import '../widgets/profile_avatar.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  final UserProfile initialProfile;

  const EditProfileScreen({
    super.key,
    required this.initialProfile,
  });

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late final TextEditingController _phoneController;

  String? _selectedNationalityCode;
  String? _selectedNationalityName;

  bool _isDirty = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialProfile.fullName);
    _bioController = TextEditingController(text: widget.initialProfile.bio ?? '');
    _phoneController = TextEditingController(text: widget.initialProfile.phoneNumber ?? '');

    _selectedNationalityCode = widget.initialProfile.nationalityCode;
    _selectedNationalityName = widget.initialProfile.nationalityName;

    _nameController.addListener(_markDirty);
    _bioController.addListener(_markDirty);
    _phoneController.addListener(_markDirty);
  }

  void _markDirty() {
    if (!_isDirty) {
      setState(() => _isDirty = true);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handlePhotoAction() async {
    final photoService = ref.read(profilePhotoServiceProvider);
    final hasExistingPhoto =
        ref.read(editProfileNotifierProvider).localPhotoPath != null ||
            (widget.initialProfile.photoUrl != null &&
                widget.initialProfile.photoUrl!.isNotEmpty);

    final action = await PhotoSourceSheet.show(
      context,
      hasExistingPhoto: hasExistingPhoto,
    );

    if (action == null || !mounted) return;

    final notifier = ref.read(editProfileNotifierProvider.notifier);

    if (action == PhotoSourceAction.remove) {
      notifier.markRemovePhoto();
      _markDirty();
      return;
    }

    final source = action == PhotoSourceAction.camera
        ? ImageSource.camera
        : ImageSource.gallery;

    try {
      final picked = await photoService.pickAndValidateImage(source);
      if (picked != null && mounted) {
        notifier.setLocalPhoto(picked.path);
        _markDirty();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final notifier = ref.read(editProfileNotifierProvider.notifier);

    final success = await notifier.saveProfile(
      currentProfile: widget.initialProfile,
      fullName: _nameController.text,
      bio: _bioController.text,
      phone: _phoneController.text,
      nationalityCode: _selectedNationalityCode,
      nationalityName: _selectedNationalityName,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.profileUpdatedSuccess)),
      );
      Navigator.pop(context);
    }
  }

  Future<bool> _onWillPop() async {
    if (!_isDirty) return true;

    final shouldPop = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.unsavedChangesTitle),
        content: const Text(AppStrings.unsavedChangesMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.keepEditing),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(AppStrings.discard),
          ),
        ],
      ),
    );

    return shouldPop ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final editState = ref.watch(editProfileNotifierProvider);

    // Show error snackbar if failure occurred
    ref.listen<EditProfileState>(editProfileNotifierProvider, (previous, next) {
      if (next.failure != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.failure!.message),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    });

    final effectivePhotoUrl = editState.clearExistingPhoto
        ? null
        : widget.initialProfile.photoUrl;

    return PopScope(
      canPop: !_isDirty && !editState.isSaving,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final pop = await _onWillPop();
        if (pop) {
          navigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.editProfileTitle),
          actions: [
            TextButton(
              onPressed: editState.isSaving ? null : _save,
              child: editState.isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(AppStrings.saveChanges),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (editState.isUploadingPhoto) ...[
                  LinearProgressIndicator(value: editState.photoUploadProgress),
                  const SizedBox(height: 12),
                ],
                Center(
                  child: ProfileAvatar(
                    photoUrl: effectivePhotoUrl,
                    localFilePath: editState.localPhotoPath,
                    fullName: _nameController.text.isNotEmpty
                        ? _nameController.text
                        : widget.initialProfile.fullName,
                    radius: 56,
                    showEditBadge: true,
                    onTap: editState.isSaving ? null : _handlePhotoAction,
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  enabled: !editState.isSaving,
                  decoration: const InputDecoration(
                    labelText: AppStrings.fullNameLabel,
                    border: OutlineInputBorder(),
                  ),
                  validator: Validators.validateName,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _bioController,
                  maxLines: 3,
                  maxLength: 300,
                  enabled: !editState.isSaving,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: AppStrings.bioLabel,
                    hintText: AppStrings.bioHint,
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  validator: Validators.validateBio,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  enabled: !editState.isSaving,
                  decoration: const InputDecoration(
                    labelText: AppStrings.phoneLabel,
                    hintText: AppStrings.phoneHint,
                    border: OutlineInputBorder(),
                  ),
                  validator: Validators.validatePhone,
                ),
                const SizedBox(height: 16),
                NationalityPickerField(
                  selectedCode: _selectedNationalityCode,
                  selectedName: _selectedNationalityName,
                  onChanged: (country) {
                    setState(() {
                      _selectedNationalityCode = country?.code;
                      _selectedNationalityName = country?.name;
                      _isDirty = true;
                    });
                  },
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: editState.isSaving ? null : _save,
                  child: editState.isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(AppStrings.saveChanges),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
