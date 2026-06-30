import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/env.dart';
import 'providers/alert_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/notification_provider.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'widgets/alert_overlay.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VozDoPovoApp());
}

class VozDoPovoApp extends StatefulWidget {
  const VozDoPovoApp({super.key});

  @override
  State<VozDoPovoApp> createState() => _VozDoPovoAppState();
}

class _VozDoPovoAppState extends State<VozDoPovoApp> {
  late final AlertProvider _alertProvider;
  late final AuthProvider _authProvider;
  late final NotificationProvider _notificationProvider;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _alertProvider = AlertProvider();
    _authProvider = AuthProvider(alertProvider: _alertProvider);
    _authProvider.setAlertProvider(_alertProvider);
    _notificationProvider = NotificationProvider(alertProvider: _alertProvider);
    _notificationProvider.setAlertProvider(_alertProvider);
    _appRouter = AppRouter(_authProvider);
    _authProvider.loadSession();
    _notificationProvider.load();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _alertProvider),
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider.value(value: _notificationProvider),
      ],
      child: ListenableBuilder(
        listenable: _authProvider,
        builder: (context, _) {
          return MaterialApp.router(
            title: 'Voz do Povo',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            routerConfig: _appRouter.router,
            builder: (context, child) {
              return Stack(
                children: [
                  AlertOverlay(
                    child: child ??
                        const Scaffold(
                          body: Center(
                            child: CircularProgressIndicator(
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                        ),
                  ),
                  if (_authProvider.loading)
                    const ColoredBox(
                      color: Colors.white,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ),
                  if (Env.skipAuth)
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 4,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.devBadge,
                                AppTheme.primaryDark,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primary.withValues(alpha: 0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Text(
                            'MODO DEV — sem backend',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
