import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers/trek_providers.dart';
import '../../data/providers/user_treks_providers.dart';
import '../../features/profile/domain/user_profile.dart';
import '../../features/profile/presentation/providers/profile_providers.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/sprint4_offline_safety/presentation/screens/offline_safety_dashboard_screen.dart';
import '../../features/sprint5_safety/presentation/screens/check_in_screen.dart';
import '../../features/sprint5_safety/presentation/screens/first_aid_screen.dart';
import '../../models/trek_model.dart';
import '../../screens/trek_detail_screen.dart';
import '../../screens/trek_search_screen.dart';
import '../constants/app_strings.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authUser = ref.watch(authStateChangesProvider).value;

  return GoRouter(
    initialLocation: '/treks',
    routes: [
      GoRoute(
        path: '/check-in',
        builder: (context, state) => const CheckInScreen(),
      ),
      GoRoute(
        path: '/first-aid',
        builder: (context, state) => const OfflineFirstAidScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: (index) {
                navigationShell.goBranch(
                  index,
                  initialLocation: index == navigationShell.currentIndex,
                );
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore),
                  label: AppStrings.navTreks,
                ),
                NavigationDestination(
                  icon: Icon(Icons.map_outlined),
                  selectedIcon: Icon(Icons.map),
                  label: 'Offline Safety',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: AppStrings.navProfile,
                ),
              ],
            ),
          );
        },
        branches: [
          // Branch 0: Treks Public Search & Detail
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/treks',
                builder: (context, state) => const _TrekSearchRoute(),
                routes: [
                  GoRoute(
                    path: ':trekId',
                    builder: (context, state) {
                      final trekId = state.pathParameters['trekId'] ?? '';
                      final extraTrek = state.extra as Trek?;
                      return _TrekDetailRoute(
                        trekId: trekId,
                        initialTrek: extraTrek,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),

          // Branch 1: Offline Navigation & AI Trail Risk Safety Dashboard (Sprint 4)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/offline-safety',
                builder: (context, state) => const OfflineSafetyDashboardScreen(),
              ),
            ],
          ),

          // Branch 2: Profile Protected
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) {
                      final profile = state.extra as UserProfile?;
                      if (profile == null) {
                        return const Scaffold(
                          body: Center(child: Text('Profile not available')),
                        );
                      }
                      return EditProfileScreen(initialProfile: profile);
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],

    // Global redirect guard for protected profile routes
    redirect: (context, state) {
      final isGoingToProfileEdit = state.matchedLocation.startsWith('/profile/edit');
      final isSignedIn = authUser != null;

      if (isGoingToProfileEdit && !isSignedIn) {
        return '/profile';
      }
      return null;
    },
  );
});

class _TrekSearchRoute extends ConsumerWidget {
  const _TrekSearchRoute();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredTreksAsync = ref.watch(filteredTreksProvider);

    return filteredTreksAsync.when(
      data: (treks) => TrekSearchScreen(treks: treks),
      loading: () => const LoadingView(message: 'Loading Himalayan routes...'),
      error: (err, _) => ErrorView(
        message: err.toString(),
        onRetry: () => ref.invalidate(treksStreamProvider),
      ),
    );
  }
}

class _TrekDetailRoute extends ConsumerWidget {
  final String trekId;
  final Trek? initialTrek;

  const _TrekDetailRoute({
    required this.trekId,
    this.initialTrek,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (initialTrek != null) {
      final isSaved = ref.watch(isTrekSavedProvider(initialTrek!.id));
      final isPlanned = ref.watch(isTrekPlannedProvider(initialTrek!.id));
      return TrekDetailScreen(
        trek: initialTrek!,
        isSaved: isSaved,
        isPlanned: isPlanned,
        onToggleSave: () {
          ref.read(userTreksControllerProvider.notifier).toggleSave(initialTrek!.id);
        },
        onPlanTrek: () {
          ref.read(userTreksControllerProvider.notifier).togglePlan(initialTrek!.id);
        },
      );
    }

    final trekAsync = ref.watch(trekByIdProvider(trekId));

    return trekAsync.when(
      data: (trek) {
        if (trek == null) {
          return Scaffold(
            appBar: AppBar(title: const Text(AppStrings.trekNotFoundTitle)),
            body: const Center(child: Text(AppStrings.trekNotFoundMessage)),
          );
        }

        final isSaved = ref.watch(isTrekSavedProvider(trek.id));
        final isPlanned = ref.watch(isTrekPlannedProvider(trek.id));

        return TrekDetailScreen(
          trek: trek,
          isSaved: isSaved,
          isPlanned: isPlanned,
          onToggleSave: () {
            ref.read(userTreksControllerProvider.notifier).toggleSave(trek.id);
          },
          onPlanTrek: () {
            ref.read(userTreksControllerProvider.notifier).togglePlan(trek.id);
          },
        );
      },
      loading: () => const Scaffold(
        body: LoadingView(message: 'Loading trek details...'),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(title: const Text(AppStrings.appName)),
        body: ErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(trekByIdProvider(trekId)),
        ),
      ),
    );
  }
}
