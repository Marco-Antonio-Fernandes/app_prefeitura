import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';

class NotificationNavigator {
  static String? pendingPayload;

  static void storePayload(String? payload) {
    if (payload != null && payload.isNotEmpty) {
      pendingPayload = payload;
    }
  }

  static void navigatePending(GoRouter router, AuthProvider auth) {
    final payload = pendingPayload;
    if (payload == null) return;
    pendingPayload = null;
    navigate(router, auth, payload);
  }

  static void navigate(GoRouter router, AuthProvider auth, String payload) {
    if (payload == 'accountApproved') {
      if (auth.isAuthenticated) {
        router.go('/home');
      } else {
        router.go('/auth/login?approved=1');
      }
      return;
    }

    if (payload.startsWith('form:')) {
      final formId = payload.substring(5);
      if (auth.isAuthenticated && formId.isNotEmpty) {
        router.push('/home/forms/$formId');
      } else {
        router.go('/auth/login');
      }
    }
  }
}
