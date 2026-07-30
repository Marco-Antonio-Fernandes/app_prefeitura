import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/alert_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/notification_provider.dart';
import 'router/app_router.dart';
import 'services/background_worker.dart';
import 'services/local_notification_service.dart';
import 'services/notification_navigator.dart';
import 'theme/app_theme.dart';
import 'widgets/alert_overlay.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    await BackgroundWorker.init();
  }

  runApp(const ParanavaiSemDorApp());
}

class ParanavaiSemDorApp extends StatefulWidget {
  const ParanavaiSemDorApp({super.key});

  @override
  State<ParanavaiSemDorApp> createState() => _ParanavaiSemDorAppState();
}

class _ParanavaiSemDorAppState extends State<ParanavaiSemDorApp> with WidgetsBindingObserver {
  late final AlertProvider _alertProvider;
  late final AuthProvider _authProvider;
  late final NotificationProvider _notificationProvider;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _alertProvider = AlertProvider();
    _authProvider = AuthProvider(alertProvider: _alertProvider);
    _authProvider.setAlertProvider(_alertProvider);
    _notificationProvider = NotificationProvider(alertProvider: _alertProvider);
    _notificationProvider.setAlertProvider(_alertProvider);
    _appRouter = AppRouter(_authProvider);
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    if (!kIsWeb) {
      await LocalNotificationService.instance.init(
        onTap: (payload) {
          NotificationNavigator.storePayload(payload);
          NotificationNavigator.navigatePending(_appRouter.router, _authProvider);
        },
      );
    }

    await _authProvider.loadSession();
    await _notificationProvider.load();
    if (!kIsWeb) {
      await _notificationProvider.scheduleBackgroundMonitoring();
    }

    if (!kIsWeb) {
      final launchPayload =
          await LocalNotificationService.instance.getLaunchPayload();
      NotificationNavigator.storePayload(launchPayload);
    }

    if (mounted) {
      NotificationNavigator.navigatePending(_appRouter.router, _authProvider);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && !kIsWeb) {
      BackgroundWorker.runImmediateSync();
      BackgroundWorker.scheduleAll();
    }

    if (state == AppLifecycleState.resumed) {
      _notificationProvider.syncInBackground().then((_) async {
        await _authProvider.loadSession();
        if (!mounted) return;
        NotificationNavigator.navigatePending(_appRouter.router, _authProvider);
      });
    }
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
            title: 'PVAI Sem Dor',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.dark,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.dark,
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
                      color: AppTheme.background,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primaryBlue,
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
