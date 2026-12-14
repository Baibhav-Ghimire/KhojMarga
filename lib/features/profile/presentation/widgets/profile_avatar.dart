import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ProfileAvatar extends StatelessWidget {
  final String? photoUrl;
  final String? localFilePath;
  final String fullName;
  final double radius;
  final VoidCallback? onTap;
  final bool showEditBadge;

  const ProfileAvatar({
    super.key,
    this.photoUrl,
    this.localFilePath,
    required this.fullName,
    this.radius = 56,
    this.onTap,
    this.showEditBadge = false,
  });

  String get _initials {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'T';
    final parts = trimmed.split(' ');
    if (parts.length >= 2 && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avatarSize = radius * 2;

    Widget buildAvatarContent() {
      if (localFilePath != null && localFilePath!.isNotEmpty) {
        final file = File(localFilePath!);
        if (file.existsSync()) {
          return CircleAvatar(
            radius: radius,
            backgroundImage: FileImage(file),
          );
        }
      }

      if (photoUrl != null && photoUrl!.isNotEmpty) {
        return CachedNetworkImage(
          imageUrl: photoUrl!,
          imageBuilder: (context, imageProvider) => CircleAvatar(
            radius: radius,
            backgroundImage: imageProvider,
          ),
          placeholder: (context, url) => CircleAvatar(
            radius: radius,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            child: const CircularProgressIndicator(strokeWidth: 2),
          ),
          errorWidget: (context, url, error) => CircleAvatar(
            radius: radius,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(
              _initials,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }

      return CircleAvatar(
        radius: radius,
        backgroundColor: theme.colorScheme.primaryContainer,
        child: Text(
          _initials,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    Widget avatarWidget = SizedBox(
      width: avatarSize,
      height: avatarSize,
      child: buildAvatarContent(),
    );

    if (showEditBadge) {
      avatarWidget = Stack(
        children: [
          avatarWidget,
          Positioned(
            bottom: 0,
            right: 0,
            child: CircleAvatar(
              radius: 18,
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.camera_alt, size: 18),
                onPressed: onTap,
                tooltip: 'Change profile photo',
              ),
            ),
          ),
        ],
      );
    } else if (onTap != null) {
      avatarWidget = InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: avatarWidget,
      );
    }

    return Semantics(
      label: 'Profile photo for $fullName',
      button: onTap != null,
      child: avatarWidget,
    );
  }
}
