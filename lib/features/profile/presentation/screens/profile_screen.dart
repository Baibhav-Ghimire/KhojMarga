import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../providers/profile_providers.dart';
import '../widgets/nationality_picker_field.dart';
import '../widgets/profile_avatar.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final userId = ref.watch(currentUserIdProvider);
    final profileAsync = ref.watch(profileStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.profileTitle),
        actions: [
          if (userId != null && profileAsync.value != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: AppStrings.editProfile,
              onPressed: () {
                final currentProfile = profileAsync.value;
                if (currentProfile != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditProfileScreen(initialProfile: currentProfile),
                    ),
                  );
                }
              },
            ),
        ],
      ),
      body: userId == null
          ? EmptyState(
              icon: Icons.account_circle_outlined,
              title: AppStrings.loginRequiredTitle,
              message: AppStrings.loginRequiredMessage,
              actionLabel: AppStrings.signInWithGoogle,
              onAction: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Sign-in required to view profile')),
                );
              },
            )
          : profileAsync.when(
              loading: () => const LoadingView(),
              error: (err, _) => ErrorView(
                message: err.toString(),
                onRetry: () => ref.invalidate(profileStreamProvider),
              ),
              data: (profile) {
                if (profile == null) {
                  return const LoadingView(message: 'Initializing profile...');
                }

                final flagEmoji = profile.nationalityCode != null
                    ? (kPopularCountries
                            .firstWhere(
                              (c) =>
                                  c.code.toLowerCase() ==
                                  profile.nationalityCode!.toLowerCase(),
                              orElse: () => const CountryItem(
                                  code: '', name: '', flag: '🌐'),
                            )
                            .flag)
                    : '';

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: ProfileAvatar(
                          photoUrl: profile.photoUrl,
                          fullName: profile.fullName,
                          radius: 56,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        profile.fullName,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile.email,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        (profile.bio != null && profile.bio!.isNotEmpty)
                            ? profile.bio!
                            : AppStrings.noBioAdded,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontStyle: (profile.bio == null || profile.bio!.isEmpty)
                              ? FontStyle.italic
                              : FontStyle.normal,
                          color: (profile.bio == null || profile.bio!.isEmpty)
                              ? theme.colorScheme.onSurfaceVariant
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Card(
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.phone_outlined),
                              title: const Text(AppStrings.phoneLabel),
                              subtitle: Text(
                                (profile.phoneNumber != null &&
                                        profile.phoneNumber!.isNotEmpty)
                                    ? profile.phoneNumber!
                                    : AppStrings.phoneNotSet,
                              ),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.flag_outlined),
                              title: const Text(AppStrings.nationalityLabel),
                              subtitle: Text(
                                (profile.nationalityName != null &&
                                        profile.nationalityName!.isNotEmpty)
                                    ? '$flagEmoji ${profile.nationalityName}'
                                    : AppStrings.nationalityNotSet,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditProfileScreen(initialProfile: profile),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text(AppStrings.editProfile),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => _confirmSignOut(context, ref),
                        icon: const Icon(Icons.logout),
                        label: const Text(AppStrings.signOut),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _confirmSignOut(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.signOut),
        content: const Text(AppStrings.signOutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(firebaseAuthProvider).signOut();
            },
            child: const Text(AppStrings.signOut),
          ),
        ],
      ),
    );
  }
}
