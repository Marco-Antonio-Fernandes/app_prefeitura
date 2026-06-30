import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/pending_validation_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/forms/form_answer_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/settings/settings_screen.dart';

class AppRouter {
  AppRouter(this.authProvider);

  final AuthProvider authProvider;

  late final GoRouter router = GoRouter(
    initialLocation: '/auth/login',
    refreshListenable: authProvider,
    redirect: (context, state) {
      if (authProvider.loading) return null;

      final location = state.matchedLocation;
      final isAuthRoute = location.startsWith('/auth');
      final isLoggedIn = authProvider.isAuthenticated;

      if (!isLoggedIn && !isAuthRoute) return '/auth/login';
      if (isLoggedIn && isAuthRoute) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth/login',
        builder: (context, state) {
          final cpf = state.uri.queryParameters['cpf'];
          final approved = state.uri.queryParameters['approved'] == '1';
          return LoginScreen(
            initialCpf: cpf,
            showApprovedMessage: approved,
          );
        },
      ),
      GoRoute(
        path: '/auth/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/auth/pending-validation',
        builder: (context, state) {
          final cpf = state.uri.queryParameters['cpf'] ?? '';
          String? password;
          final extra = state.extra;
          if (extra is Map<String, dynamic>) {
            password = extra['password'] as String?;
          } else if (extra is Map) {
            password = extra['password']?.toString();
          }
          return PendingValidationScreen(cpf: cpf, password: password);
        },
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
