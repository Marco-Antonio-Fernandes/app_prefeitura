import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import 'alarm_sync_service.dart';
import 'local_notification_service.dart';
import 'notification_sync_service.dart';
import 'storage_service.dart';

const backgroundTaskName = 'paranavaiSemDorBackgroundSync';
const backgroundUniqueName = 'paranavaiSemDorPeriodicSync';
const pendingApprovalTaskName = 'paranavaiPendingApproval';
const formsFastSyncTaskName = 'paranavaiFormsFastSync';
const immediateSyncTaskName = 'paranavaiImmediateSync';
const immediateSyncUniqueName = 'paranavaiImmediateSyncOnce';

class BackgroundWorker {
  static Future<void> init() async {
    await AlarmSyncService.initialize();
    await Workmanager().initialize(callbackDispatcher);
  }

  static Future<void> scheduleAll() async {
    final storage = StorageService();
    if (!await storage.areNotificationsEnabled()) {
      await cancelAll();
      return;
    }

    await AlarmSyncService.start();

    final hasPending = await storage.hasPendingValidationCredentials();
    if (hasPending) {
      await schedulePendingApprovalChecks(
        initialDelay: const Duration(seconds: 30),
      );
    } else {
      await cancelPendingApprovalChecks();
    }

    final hasSession = await storage.getToken() != null;
    if (hasSession) {
      await scheduleFormsSync();
      await scheduleFormsFastSync(initialDelay: const Duration(seconds: 45));
    } else {
      await cancelFormsSync();
      await cancelFormsFastSync();
    }
  }

  static Future<void> scheduleFormsSync() async {
    await Workmanager().registerPeriodicTask(
      backgroundUniqueName,
      backgroundTaskName,
      frequency: const Duration(minutes: 15),
      existingWorkPolicy: ExistingWorkPolicy.replace,
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  static Future<void> scheduleFormsFastSync({
    Duration initialDelay = const Duration(minutes: 1),
  }) async {
    await Workmanager().registerOneOffTask(
      '${formsFastSyncTaskName}_${DateTime.now().millisecondsSinceEpoch}',
      formsFastSyncTaskName,
      tag: formsFastSyncTaskName,
      initialDelay: initialDelay,
      existingWorkPolicy: ExistingWorkPolicy.keep,
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  static Future<void> schedulePendingApprovalChecks({
    Duration initialDelay = const Duration(seconds: 30),
  }) async {
    await Workmanager().registerOneOffTask(
      '${pendingApprovalTaskName}_${DateTime.now().millisecondsSinceEpoch}',
      pendingApprovalTaskName,
      tag: pendingApprovalTaskName,
      initialDelay: initialDelay,
      existingWorkPolicy: ExistingWorkPolicy.keep,
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  static Future<void> runImmediateSync() async {
    await Workmanager().registerOneOffTask(
      immediateSyncUniqueName,
      immediateSyncTaskName,
      existingWorkPolicy: ExistingWorkPolicy.replace,
      constraints: Constraints(networkType: NetworkType.connected),
    );

    if (await StorageService().areNotificationsEnabled()) {
      await AlarmSyncService.start();
    }
  }

  static Future<void> cancelFormsSync() async {
    await Workmanager().cancelByUniqueName(backgroundUniqueName);
  }

  static Future<void> cancelFormsFastSync() async {
    await Workmanager().cancelByTag(formsFastSyncTaskName);
  }

  static Future<void> cancelPendingApprovalChecks() async {
    await Workmanager().cancelByTag(pendingApprovalTaskName);
  }

  static Future<void> cancelAll() async {
    await AlarmSyncService.stop();
    await cancelFormsSync();
    await cancelFormsFastSync();
    await cancelPendingApprovalChecks();
    await Workmanager().cancelByUniqueName(immediateSyncUniqueName);
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();

    try {
      await LocalNotificationService.instance.init(requestPermission: false);

      final storage = StorageService();
      if (!await storage.areNotificationsEnabled()) return true;

      final sync = NotificationSyncService();

      if (task == pendingApprovalTaskName ||
          task == immediateSyncTaskName ||
          task == backgroundTaskName) {
        final approved = await sync.checkPendingApproval();
        if (!approved && await storage.hasPendingValidationCredentials()) {
          await _reschedulePendingApproval();
        }
      }

      if (task == formsFastSyncTaskName ||
          task == immediateSyncTaskName ||
          task == backgroundTaskName) {
        await sync.fetchAndSyncForms();
        if (task == formsFastSyncTaskName &&
            await storage.getToken() != null) {
          await _rescheduleFormsFastSync();
        }
      }

      return true;
    } catch (_) {
      return false;
    }
  });
}

Future<void> _reschedulePendingApproval() async {
  await Workmanager().registerOneOffTask(
    '${pendingApprovalTaskName}_${DateTime.now().millisecondsSinceEpoch}',
    pendingApprovalTaskName,
    tag: pendingApprovalTaskName,
    initialDelay: const Duration(minutes: 1),
    existingWorkPolicy: ExistingWorkPolicy.keep,
    constraints: Constraints(networkType: NetworkType.connected),
  );
}

Future<void> _rescheduleFormsFastSync() async {
  await Workmanager().registerOneOffTask(
    '${formsFastSyncTaskName}_${DateTime.now().millisecondsSinceEpoch}',
    formsFastSyncTaskName,
    tag: formsFastSyncTaskName,
    initialDelay: const Duration(minutes: 1),
    existingWorkPolicy: ExistingWorkPolicy.keep,
    constraints: Constraints(networkType: NetworkType.connected),
  );
}
