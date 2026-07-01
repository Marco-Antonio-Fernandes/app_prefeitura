import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import 'local_notification_service.dart';
import 'notification_sync_service.dart';
import 'storage_service.dart';

const backgroundTaskName = 'paranavaiSemDorBackgroundSync';
const backgroundUniqueName = 'paranavaiSemDorPeriodicSync';

class BackgroundWorker {
  static Future<void> init() async {
    await Workmanager().initialize(callbackDispatcher);
  }

  static Future<void> schedule() async {
    final enabled = await StorageService().areNotificationsEnabled();
    if (!enabled) {
      await cancel();
      return;
    }

    await Workmanager().registerPeriodicTask(
      backgroundUniqueName,
      backgroundTaskName,
      frequency: const Duration(minutes: 15),
      existingWorkPolicy: ExistingWorkPolicy.keep,
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  }

  static Future<void> cancel() async {
    await Workmanager().cancelByUniqueName(backgroundUniqueName);
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();

    await LocalNotificationService.instance.init();

    final storage = StorageService();
    if (!await storage.areNotificationsEnabled()) return true;

    final sync = NotificationSyncService();

    await sync.checkPendingApproval();
    await sync.fetchAndSyncForms();

    return true;
  });
}
