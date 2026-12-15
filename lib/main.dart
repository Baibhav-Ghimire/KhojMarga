import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/navigation/auth_navigation.dart';
import 'data/providers/user_treks_providers.dart';
import 'data/mock_nepal.dart';
import 'features/authentication/screens/login_screen.dart';
import 'features/sprint4_offline_safety/presentation/screens/offline_safety_dashboard_screen.dart';
import 'features/tracking/presentation/providers/tracking_providers.dart';
import 'features/tracking/presentation/widgets/tracker_entry_card.dart';
import 'models/trek_model.dart';
import 'models/user_profile.dart';
import 'screens/discover_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/trek_detail_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/trek_card.dart';
import 'widgets/trek_states.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // TODO: Initialize Firebase with Firebase.initializeApp() once ready
  AuthNavigation.onAuthenticated = (context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const AppShell(),
      ),
          (route) => false,
    );
  };

  // ProviderScope hosts the saved/bookmarked treks state (US 2.3).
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
      home: const LoginScreen(),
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

  /// Saved ids come from the shared Riverpod state (US 2.3).
  Set<String> get _savedTrekIds =>
      ref.read(savedTrekIdsStreamProvider).value ?? const <String>{};

  void _toggleSaveTrek(String trekId) {
    ref.read(userTreksControllerProvider.notifier).toggleSave(trekId);
  }

  /// Heart tapped on a trek card: toggle, then confirm with an Undo.
  void _toggleSaveFromCard(String trekId) {
    final wasSaved = _savedTrekIds.contains(trekId);
    _toggleSaveTrek(trekId);

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          wasSaved ? 'Removed from saved treks' : 'Saved to your treks',
        ),
        action: wasSaved
            ? SnackBarAction(
                label: 'Undo',
                onPressed: () => _toggleSaveTrek(trekId),
              )
            : null,
      ),
    );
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
            // Rebuilds the detail screen whenever this trek's saved state
            // changes, wherever the change came from.
            final isSaved = ref.watch(isTrekSavedProvider(trek.id));
            return TrekDetailScreen(
              trek: trek,
              isSaved: isSaved,
              isPlanned: _plannedTrekIds.contains(trek.id),
              onToggleSave: () => _toggleSaveTrek(trek.id),
              onPlanTrek: () => _addTrekToPlan(trek.id),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Surface persistence failures instead of failing silently.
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

    // The tracking notifier is autoDispose. Watching it here keeps an active
    // recording alive when the tracker screen is closed (US 3.2).
    ref.watch(trackingNotifierProvider.select((state) => state.isTracking));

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
          // Tab 0: Discover (US 2.1)
          DiscoverScreen(
            userProfile: _userProfile,
            savedTrekIds: savedTrekIds,
            onToggleSave: _toggleSaveFromCard,
            onOpenTrekDetail: _openTrekDetail,
            onAvatarTap: () => setState(() => _currentIndex = 4),
          ),

          // Tab 1: Offline Navigation & AI Trail Risk Safety (Sprint 4)
          const OfflineSafetyDashboardScreen(),

          // Tab 2: Saved Treks (US 2.3)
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

          // Tab 4: Profile (US 1.4)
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
      body: Column(
        children: [
          const TrackerEntryCard(),
          Expanded(child: _buildPlanBody(textTheme)),
        ],
      ),
    );
  }

  Widget _buildPlanBody(TextTheme textTheme) {
    return plannedTreks.isEmpty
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
                  color: AppColors.primaryContainer,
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
      );
  }
}
