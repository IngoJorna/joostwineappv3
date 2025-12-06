import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:joostwineappv3/features/wine_list/wine_list_page.dart';
import 'package:joostwineappv3/features/add_wine/add_wine_page.dart';
import 'package:joostwineappv3/features/wine_details/wine_detail_page.dart';
import 'package:joostwineappv3/features/settings/settings_page.dart';
import 'package:joostwineappv3/features/profile/profile_page.dart';
import 'package:joostwineappv3/features/image_fullscreen/full_screen_image_page.dart';
import 'package:joostwineappv3/features/onboarding/onboarding_screen.dart';
import 'package:joostwineappv3/data/models/wines.dart';
import '../../main.dart';

GoRouter createAppRouter(
  ThemeMode themeMode,
  ValueChanged<ThemeMode> onThemeChanged,
) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => HomePage(
          themeMode: themeMode,
          onThemeChanged: onThemeChanged,
        ),
        routes: [
          GoRoute(
            path: 'add-wine',
            name: 'addWine',
            builder: (context, state) => AddWinePage(
              onWineAdded: () => context.pop(),
              wineToEdit: null,
            ),
          ),
          GoRoute(
            path: 'edit-wine/:id',
            name: 'editWine',
            builder: (context, state) {
              final wineToEdit = state.extra as Wine?;
              return AddWinePage(
                onWineAdded: () => context.pop(),
                wineToEdit: wineToEdit,
              );
            },
          ),
          GoRoute(
            path: 'wine-detail/:id',
            name: 'wineDetail',
            builder: (context, state) {
              final wine = state.extra as Wine;
              return WineDetailPage(wine: wine);
            },
          ),
          GoRoute(
            path: 'settings',
            name: 'settings',
            builder: (context, state) => SettingsPage(
              themeMode: state.extra as ThemeMode? ?? ThemeMode.system,
              onThemeChanged: onThemeChanged,
              onWinesImported: null,
            ),
          ),
          GoRoute(
            path: 'profile',
            name: 'profile',
            builder: (context, state) => const ProfilePage(),
          ),
          GoRoute(
            path: 'image-fullscreen',
            name: 'imageFullscreen',
            builder: (context, state) {
              final args = state.extra as Map<String, dynamic>;
              return FullScreenImagePage(
                imagePaths: args['imagePaths'] as List<String>,
                initialIndex: args['initialIndex'] as int? ?? 0,
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => OnboardingScreen(
          onComplete: () => context.goNamed('home'),
        ),
      ),
    ],
  );
}