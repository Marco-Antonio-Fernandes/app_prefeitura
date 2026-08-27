import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/pending_validation_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/doctor/doctor_flow_screens.dart';
import '../screens/forms/form_answer_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/patient/appointments_screen.dart';
import '../screens/patient/exams_screen.dart';
import '../screens/patient/forms_tab_screen.dart';
import '../screens/patient/pain_assessment_screen.dart';
import '../screens/patient/patient_home_screen.dart';
import '../screens/patient/patient_shell.dart';
import '../screens/patient/prescriptions_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/settings/settings_screen.dart';

class AppRouter {
  AppRouter(this.authProvider);

  final AuthProvider authProvider;

  /// TEMP: liberar app sem login para preview de layout. Remover depois.
  static const bypassAuth = false;

  late final GoRouter router = GoRouter(
    initialLocation: bypassAuth ? '/home' : '/auth/login',
    refreshListenable: authProvider,
    redirect: (context, state) {
      if (bypassAuth) return null;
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
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return PatientShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const PatientHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/forms-list',
                builder: (context, state) => const FormsTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/appointments',
                builder: (context, state) => const AppointmentsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/forms/:formId',
        builder: (context, state) {
          final formId = state.pathParameters['formId']!;
          return FormAnswerScreen(formId: formId);
        },
      ),
      GoRoute(
        path: '/pain-assessment',
        builder: (context, state) => const PainAssessmentScreen(),
      ),
      GoRoute(
        path: '/appointment-detail',
        builder: (context, state) => const AppointmentDetailScreen(),
      ),
      GoRoute(
        path: '/prescriptions',
        builder: (context, state) => const PrescriptionsScreen(),
      ),
      GoRoute(
        path: '/exams',
        builder: (context, state) => const ExamsScreen(),
      ),
      GoRoute(
        path: '/doctor/prescribe',
        builder: (context, state) => const PrescribeMedicationScreen(),
      ),
      GoRoute(
        path: '/doctor/prescribe-validation',
        builder: (context, state) => const PrescribeMedicationScreen(
          showValidationDemo: true,
        ),
      ),
      GoRoute(
        path: '/doctor/request-exams',
        builder: (context, state) => const RequestExamsScreen(),
      ),
      GoRoute(
        path: '/doctor/schedule-return',
        builder: (context, state) => const ScheduleReturnScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      // Compatibilidade com rotas antigas
      GoRoute(
        path: '/home/profile',
        redirect: (context, state) => '/profile',
      ),
      GoRoute(
        path: '/home/settings',
        redirect: (context, state) => '/settings',
      ),
      GoRoute(
        path: '/home/notifications',
        redirect: (context, state) => '/notifications',
      ),
      GoRoute(
        path: '/home/forms/:formId',
        redirect: (context, state) {
          final id = state.pathParameters['formId'];
          return '/forms/$id';
        },
      ),
    ],
  );
}
