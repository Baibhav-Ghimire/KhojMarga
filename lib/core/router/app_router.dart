import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/profile/domain/user_profile.dart';
import '../../features/profile/presentation/providers/profile_providers.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../models/trek_model.dart';
import '../../screens/trek_detail_screen.dart';
import '../../screens/trek_search_screen.dart';
import '../constants/app_strings.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authUser = ref.watch(authStateChangesProvider).value;

  return GoRouter(
    initialLocation: '/treks',
    routes: [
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
                builder: (context, state) => const TrekSearchScreen(treks: []),
                routes: [
                  GoRoute(
                    path: ':trekId',
                    builder: (context, state) {
                      final trek = state.extra as TrekModel?;
                      if (trek == null) {
                        return Scaffold(
                          appBar: AppBar(title: const Text(AppStrings.trekNotFoundTitle)),
                          body: const Center(child: Text(AppStrings.trekNotFoundMessage)),
                        );
                      }
                      return TrekDetailScreen(trek: trek);
                    },
                  ),
                ],
              ),
            ],
          ),

          // Branch 1: Profile Protected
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
