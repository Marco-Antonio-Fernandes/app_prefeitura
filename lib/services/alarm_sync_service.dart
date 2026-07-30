import 'dart:io';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/widgets.dart';

import 'local_notification_service.dart';
import 'notification_sync_service.dart';
import 'storage_service.dart';

/// Alarme Android a cada 1 min — mais rápido que WorkManager (mín. 15 min).
class AlarmSyncService {
  static const _alarmId = 424242;
  static const _bootAlarmId = 424243;

  static Future<void> initialize() async {
    if (!Platform.isAndroid) return;
    await AndroidAlarmManager.initialize();
  }

  static Future<void> start() async {
    if (!Platform.isAndroid) return;

    final storage = StorageService();
    if (!await storage.areNotificationsEnabled()) {
      await stop();
      return;
    }

    final shouldRun = await storage.hasPendingValidationCredentials() ||
        await storage.getToken() != null;
    if (!shouldRun) {
      await stop();
      return;
    }

    await AndroidAlarmManager.periodic(
      const Duration(minutes: 1),
      _alarmId,
      alarmSyncCallback,
      exact: true,
      wakeup: true,
      rescheduleOnReboot: true,
    );

    await AndroidAlarmManager.oneShot(
      const Duration(seconds: 15),
      _bootAlarmId,
      alarmSyncCallback,
      exact: true,
      wakeup: true,
      allowWhileIdle: true,
    );
  }

  static Future<void> stop() async {
    if (!Platform.isAndroid) return;
    await AndroidAlarmManager.cancel(_alarmId);
    await AndroidAlarmManager.cancel(_bootAlarmId);
  }
}

@pragma('vm:entry-point')
Future<void> alarmSyncCallback() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await LocalNotificationService.instance.init(requestPermission: false);

    final storage = StorageService();
    if (!await storage.areNotificationsEnabled()) return;

    final sync = NotificationSyncService();
    await sync.checkPendingApproval();
    await sync.fetchAndSyncForms();
  } catch (_) {}
}
