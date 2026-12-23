import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/add_medicine_screen.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/history_screen.dart';
import '../screens/home_screen.dart';
import '../screens/main_shell.dart';
import '../screens/medicine_details_screen.dart';
import '../screens/medicines_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/api_practice_screen.dart';

// App route names
abstract final class AppRoutes {
  static const splash = '/';
  static const home = '/home';
  static const medicines = '/medicines';
  static const history = '/history';
  static const profile = '/profile';
  static const editProfile = '/edit-profile';
  static const addMedicine = '/add-medicine';
  static const settings = '/settings';
  static const apiPractice = '/api-practice';

  static String medicineDetails(String id) => '/medicines/$id';
  static String editMedicine(String id) => '/medicines/$id/edit';
}

// Page transition for bottom navigation tabs
Page<void> _tab(Widget child) {
  return NoTransitionPage<void>(child: child);
}

// Main app router
final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,

  routes: [
    // Splash screen
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),

    // Main app shell
    ShellRoute(
      builder: (context, state, child) {
        return MainShell(
          location: state.uri.path,
          child: child,
        );
      },

      routes: [
        // Home screen
        GoRoute(
          path: AppRoutes.home,
          pageBuilder: (context, state) {
            return _tab(const HomeScreen());
          },
        ),

        // Medicines screen
        GoRoute(
          path: AppRoutes.medicines,
          pageBuilder: (context, state) {
            return _tab(const MedicinesScreen());
          },
        ),

        // Medicine details screen
        GoRoute(
          path: '/medicines/:id',
          builder: (context, state) {
            return MedicineDetailsScreen(
              medicineId: state.pathParameters['id'],
            );
          },
        ),

        // Edit medicine screen
        GoRoute(
          path: '/medicines/:id/edit',
          builder: (context, state) {
            return AddMedicineScreen(
              medicineId: state.pathParameters['id'],
            );
          },
        ),

        // History screen
        GoRoute(
          path: AppRoutes.history,
          pageBuilder: (context, state) {
            return _tab(const HistoryScreen());
          },
        ),

        // Profile screen
        GoRoute(
          path: AppRoutes.profile,
          pageBuilder: (context, state) {
            return _tab(const ProfileScreen());
          },
        ),

        // Edit profile screen
        GoRoute(
          path: AppRoutes.editProfile,
          builder: (context, state) {
            return const EditProfileScreen();
          },
        ),

        // Add medicine screen
        GoRoute(
          path: AppRoutes.addMedicine,
          builder: (context, state) {
            return const AddMedicineScreen();
          },
        ),

        // Settings screen
        GoRoute(
          path: AppRoutes.settings,
          builder: (context, state) {
            return const SettingsScreen();
          },
        ),

        // API GET / POST practice screen
        GoRoute(
          path: AppRoutes.apiPractice,
          builder: (context, state) {
            return const ApiPracticeScreen();
          },
        ),
      ],
    ),
  ],
);

// Go back helper
void goBack(BuildContext context, String fallback) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}