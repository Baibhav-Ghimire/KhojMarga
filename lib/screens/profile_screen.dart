import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../theme/app_theme.dart';
import 'edit_profile_screen.dart';
import '../features/emergency/presentation/screens/emergency_info_screen.dart';

class ProfileScreen extends StatefulWidget {
  final UserProfile profile;
  final ValueChanged<UserProfile> onProfileUpdated;
  final VoidCallback onContinueBrowsing;

  const ProfileScreen({
    super.key,
    required this.profile,
    required this.onProfileUpdated,
    required this.onContinueBrowsing,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isGuestMode = false;

  Future<void> _openEditProfile() async {
    final updated = await Navigator.push<UserProfile>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(initialProfile: widget.profile),
      ),
    );
    if (updated != null && mounted) {
      widget.onProfileUpdated(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated')),
      );
    }
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out of Margaखोज?'),
        content: const Text(
          'You can still browse Nepal trails as a guest, but saved treks and trip plans require signing in.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      // TODO: Connect Firebase Auth FirebaseAuth.instance.signOut()
      setState(() => _isGuestMode = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Signed out')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final profile = widget.profile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          Row(
            children: [
              Text('Guest demo', style: textTheme.labelSmall),
              Switch(
                value: _isGuestMode,
                onChanged: (val) => setState(() => _isGuestMode = val),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
          ),
        ],
      ),
      body: _isGuestMode
          ? _GuestProfileGate(
        onSignIn: () => setState(() => _isGuestMode = false),
        onCreateAccount: () => setState(() => _isGuestMode = false),
        onContinueBrowsing: widget.onContinueBrowsing,
      )
          : ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // 1. Identity Header
          Center(
            child: Column(
              children: [
                _ProfileAvatarDisplay(profile: profile, radius: 48),
                const SizedBox(height: AppSpacing.md),
                Text(profile.fullName, style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      profile.nationalityFlag,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      profile.nationality,
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton.icon(
                  onPressed: _openEditProfile,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit profile'),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // 2. Conditional Profile Completion Card
          if (profile.completionPercentage < 100) ...[
            Card(
              color: AppColors.primaryContainer.withValues(alpha: 0.45),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Profile ${profile.completionPercentage}% complete',
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.onPrimaryContainer,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: _openEditProfile,
                          child: const Text('Complete profile'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: profile.completionPercentage / 100,
                        minHeight: 8,
                        backgroundColor: Colors.white,
                        color: AppColors.primary,
                      ),
                    ),
                    if (profile.missingSuggestion != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        profile.missingSuggestion!,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          // 3. About Section
          Text('About', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: (profile.bio != null && profile.bio!.trim().isNotEmpty)
                  ? Text(
                profile.bio!,
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.textPrimary,
                ),
              )
                  : Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceVariant,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notes_rounded,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No bio added',
                          style: textTheme.titleSmall,
                        ),
                        Text(
                          'Share a short introduction for guides & fellow trekkers',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _openEditProfile,
                    child: const Text('Add bio'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // 4. Personal Information Card
          Text('Personal information', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.phone_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text('Phone number', style: textTheme.bodySmall),
                  subtitle: Text(
                    profile.maskedPhone,
                    style: AppTheme.monoStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  trailing: profile.isPhoneVerified
                      ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.successContainer,
                      borderRadius:
                      BorderRadius.circular(AppRadius.chip),
                    ),
                    child: Text(
                      'Verified',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.success,
                      ),
                    ),
                  )
                      : TextButton(
                    onPressed: () {
                      // TODO: Trigger Firebase Phone OTP Verification flow
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'OTP verification flow coming soon',
                          ),
                        ),
                      );
                    },
                    child: const Text('Verify'),
                  ),
                ),
                const Divider(height: 1, color: AppColors.outlineVariant),
                ListTile(
                  leading: const Icon(
                    Icons.public_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text('Nationality', style: textTheme.bodySmall),
                  subtitle: Text(
                    '${profile.nationalityFlag}  ${profile.nationality}',
                    style: textTheme.titleSmall,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // 5. Account Section
          Text('Account', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.medical_services_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text('Emergency info & contacts'),
                  subtitle: const Text('Blood group, allergies, contacts. Works offline.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const EmergencyInfoScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.outlineVariant),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Account settings'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {},
                ),
                const Divider(height: 1, color: AppColors.outlineVariant),
                ListTile(
                  leading: const Icon(Icons.help_outline_rounded),
                  title: const Text('Help & support'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {},
                ),
                const Divider(height: 1, color: AppColors.outlineVariant),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy policy'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {},
                ),
                const Divider(height: 1, color: AppColors.outlineVariant),
                ListTile(
                  leading: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.error,
                  ),
                  title: Text(
                    'Sign out',
                    style: textTheme.labelLarge?.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                  onTap: _confirmSignOut,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _ProfileAvatarDisplay extends StatelessWidget {
  final UserProfile profile;
  final double radius;

  const _ProfileAvatarDisplay({
    required this.profile,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    if (profile.hasCustomAvatar) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.primary,
        child: Icon(
          Icons.landscape_rounded,
          size: radius * 0.9,
          color: Colors.white,
        ),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primaryContainer,
      child: Text(
        profile.initials,
        style: textTheme.headlineMedium?.copyWith(
          color: AppColors.onPrimaryContainer,
        ),
      ),
    );
  }
}

class _GuestProfileGate extends StatelessWidget {
  final VoidCallback onSignIn;
  final VoidCallback onCreateAccount;
  final VoidCallback onContinueBrowsing;

  const _GuestProfileGate({
    required this.onSignIn,
    required this.onCreateAccount,
    required this.onContinueBrowsing,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.terrain_rounded,
                size: 48,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Plan your trek your way',
              style: textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Sign in to save Himalayan routes, build day-by-day itineraries, and store your emergency trekker profile.',
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onSignIn,
                child: const Text('Sign in'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onCreateAccount,
                child: const Text('Create account'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextButton(
              onPressed: onContinueBrowsing,
              child: const Text('Continue browsing'),
            ),
          ],
        ),
      ),
    );
  }
}