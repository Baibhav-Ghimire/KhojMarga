import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'core/navigation/auth_navigation.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'theme/app_theme.dart' show AppSpacing;

import 'data/providers/user_treks_providers.dart';
import 'data/mock_nepal.dart';
import 'features/sprint4_offline_safety/presentation/screens/offline_safety_dashboard_screen.dart';
import 'models/trek_model.dart';
import 'models/user_profile.dart';
import 'screens/discover_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/trek_detail_screen.dart';
import 'widgets/trek_card.dart';
import 'widgets/trek_states.dart';
import 'features/sprint5_safety/data/services/fcm_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization note: $e');
  }

  try {
    await Hive.initFlutter();
  } catch (e) {
    debugPrint('Hive initialization note: $e');
  }

  try {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    final fcmService = FcmService();
    await fcmService.requestPermission();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await fcmService.syncToken(uid);
      fcmService.onTokenRefresh().listen((token) {
        fcmService.syncRefreshedToken(uid, token);
      });
    }
    fcmService.listen(
      onForeground: (message) {
        debugPrint('FCM foreground: ${message.messageId}');
      },
      onOpened: (message) {
        final link = fcmService.parse(message);
        debugPrint('FCM deep-link: ${link.path}');
      },
    );
    final initialMessage = await fcmService.getInitialMessage();
    if (initialMessage != null) {
      debugPrint(
        'FCM initial deep-link: ${fcmService.parse(initialMessage).path}',
      );
    }
  } catch (e) {
    debugPrint('FCM initialization note: $e');
  }

  AuthNavigation.onAuthenticated = (context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const AppShell(),
      ),
      (route) => false,
    );
  };

  runApp(const ProviderScope(child: MargaKhojApp()));
}

class MargaKhojApp extends StatelessWidget {
  const MargaKhojApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Margaखोज — Travel Smart, Trek Far',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: const AppShell(),
    );
  }
}

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _currentIndex = 0;
  UserProfile _userProfile = MockNepalData.initialUserProfile;
  final Set<String> _plannedTrekIds = {};

  void _toggleSaveFromCard(String trekId) {
    ref.read(userTreksControllerProvider.notifier).toggleSaveTrek(trekId);
  }

  void _addTrekToPlan(String trekId) {
    setState(() {
      _plannedTrekIds.add(trekId);
    });
  }

  void _openTrekDetail(Trek trek) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Consumer(
          builder: (context, ref, _) {
            final isSaved = ref.watch(isTrekSavedProvider(trek.id));
            return TrekDetailScreen(
              trek: trek,
              isSaved: isSaved,
              isPlanned: _plannedTrekIds.contains(trek.id),
              onToggleSave: () => _toggleSaveFromCard(trek.id),
              onPlanTrek: () => _addTrekToPlan(trek.id),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<void>>(userTreksControllerProvider, (previous, next) {
      if (next.hasError) {
        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          const SnackBar(
            content: Text("Couldn't update your saved treks. Please try again."),
          ),
        );
      }
    });

    final savedTrekIds =
        ref.watch(savedTrekIdsStreamProvider).value ?? const <String>{};
    final savedTreks = MockNepalData.treks
        .where((t) => savedTrekIds.contains(t.id))
        .toList();
    final plannedTreks = MockNepalData.treks
        .where((t) => _plannedTrekIds.contains(t.id))
        .toList();

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Tab 0: Discover
          DiscoverScreen(
            userProfile: _userProfile,
            savedTrekIds: savedTrekIds,
            onToggleSave: _toggleSaveFromCard,
            onOpenTrekDetail: _openTrekDetail,
            onAvatarTap: () => setState(() => _currentIndex = 4),
          ),

          // Tab 1: Offline Navigation & AI Trail Risk Safety (Sprint 4)
          const OfflineSafetyDashboardScreen(),

          // Tab 2: Saved Treks
          _SavedTreksTab(
            savedTreks: savedTreks,
            savedTrekIds: savedTrekIds,
            onToggleSave: _toggleSaveFromCard,
            onOpenTrekDetail: _openTrekDetail,
            onExploreTap: () => setState(() => _currentIndex = 0),
          ),

          // Tab 3: Trip Plan
          _PlanTab(
            plannedTreks: plannedTreks,
            onOpenTrekDetail: _openTrekDetail,
            onExploreTap: () => setState(() => _currentIndex = 0),
          ),

          // Tab 4: Profile
          ProfileScreen(
            profile: _userProfile,
            onProfileUpdated: (updated) {
              setState(() => _userProfile = updated);
            },
            onContinueBrowsing: () => setState(() => _currentIndex = 0),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Discover',
          ),

          const NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield_rounded),
            label: 'Safety & Maps',
          ),

          NavigationDestination(
            icon: Badge(
              isLabelVisible: savedTreks.isNotEmpty,
              label: Text('${savedTreks.length}'),
              child: const Icon(Icons.favorite_border_rounded),
            ),
            selectedIcon: Badge(
              isLabelVisible: savedTreks.isNotEmpty,
              label: Text('${savedTreks.length}'),
              child: const Icon(Icons.favorite_rounded),
            ),
            label: 'Saved',
          ),

          const NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded),
            label: 'Plan',
          ),

          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _SavedTreksTab extends StatelessWidget {
  final List<Trek> savedTreks;
  final Set<String> savedTrekIds;
  final ValueChanged<String> onToggleSave;
  final ValueChanged<Trek> onOpenTrekDetail;
  final VoidCallback onExploreTap;

  const _SavedTreksTab({
    required this.savedTreks,
    required this.savedTrekIds,
    required this.onToggleSave,
    required this.onOpenTrekDetail,
    required this.onExploreTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Treks')),
      body: savedTreks.isEmpty
          ? TrekEmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'No saved treks yet',
              subtitle:
                  'Tap the heart icon on any Himalayan route to bookmark it for later.',
              actionLabel: 'Explore treks',
              onAction: onExploreTap,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: savedTreks.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.lg),
              itemBuilder: (context, index) {
                final trek = savedTreks[index];
                return TrekCard(
                  trek: trek,
                  isSaved: savedTrekIds.contains(trek.id),
                  onTap: () => onOpenTrekDetail(trek),
                  onToggleSave: () => onToggleSave(trek.id),
                );
              },
            ),
    );
  }
}

class _PlanTab extends StatelessWidget {
  final List<Trek> plannedTreks;
  final ValueChanged<Trek> onOpenTrekDetail;
  final VoidCallback onExploreTap;

  const _PlanTab({
    required this.plannedTreks,
    required this.onOpenTrekDetail,
    required this.onExploreTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Trip Plan')),
      body: plannedTreks.isEmpty
          ? TrekEmptyState(
              icon: Icons.map_outlined,
              title: 'No active trek plan',
              subtitle:
                  'Open any trek detail page and tap "Plan This Trek" to start organizing your permits and itinerary.',
              actionLabel: 'Browse trails',
              onAction: onExploreTap,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: plannedTreks.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final trek = plannedTreks[index];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(AppSpacing.lg),
                    leading: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.sage,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.terrain_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    title: Text(trek.title, style: textTheme.titleMedium),
                    subtitle: Text(
                      '${trek.durationDays} days • ${trek.formattedAltitude} • ${trek.permits.length} permits required',
                      style: textTheme.bodySmall,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => onOpenTrekDetail(trek),
                  ),
                );
              },
            ),
    );
  }
}
