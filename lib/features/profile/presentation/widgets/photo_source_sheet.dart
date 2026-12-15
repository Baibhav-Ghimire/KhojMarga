import 'package:flutter/material.dart';
import '../../../../core/constants/app_strings.dart';

enum PhotoSourceAction { gallery, camera, remove }

class PhotoSourceSheet extends StatelessWidget {
  final bool hasExistingPhoto;

  const PhotoSourceSheet({
    super.key,
    required this.hasExistingPhoto,
  });

  static Future<PhotoSourceAction?> show(
    BuildContext context, {
    required bool hasExistingPhoto,
  }) {
    return showModalBottomSheet<PhotoSourceAction>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => PhotoSourceSheet(hasExistingPhoto: hasExistingPhoto),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Wrap(
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text(AppStrings.chooseFromGallery),
              onTap: () => Navigator.pop(context, PhotoSourceAction.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text(AppStrings.takePhoto),
              onTap: () => Navigator.pop(context, PhotoSourceAction.camera),
            ),
            if (hasExistingPhoto)
              ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: theme.colorScheme.error,
                ),
                title: Text(
                  AppStrings.removePhoto,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                onTap: () => Navigator.pop(context, PhotoSourceAction.remove),
              ),
          ],
        ),
      ),
    );
  }
}
