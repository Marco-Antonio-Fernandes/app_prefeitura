import 'package:go_router/go_router.dart';

import '../config/env.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/forms/form_answer_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/settings/settings_screen.dart';

class AppRouter {
  AppRouter(this.authProvider);

  final AuthProvider authProvider;

  late final GoRouter router = GoRouter(
    initialLocation: Env.skipAuth ? '/home' : '/auth/login',
    refreshListenable: authProvider,
    redirect: (context, state) {
      if (Env.skipAuth) {
        if (authProvider.loading) return null;
        if (!authProvider.isAuthenticated &&
            !state.matchedLocation.startsWith('/auth')) {
          return '/auth/login';
        }
        return null;
      }

      if (authProvider.loading) return null;

      final isAuthRoute = state.matchedLocation.startsWith('/auth');
      final isLoggedIn = authProvider.isAuthenticated;

      if (!isLoggedIn && !isAuthRoute) return '/auth/login';
      if (isLoggedIn && isAuthRoute) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'forms/:formId',
            builder: (context, state) {
              final formId = state.pathParameters['formId']!;
              return FormAnswerScreen(formId: formId);
            },
          ),
          GoRoute(
            path: 'profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
          GoRoute(
            path: 'notifications',
            builder: (context, state) => const NotificationsScreen(),
          ),
        ],
      ),
    ],
  );
}
