import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../models/form.dart';
import '../services/background_worker.dart';
import '../services/local_notification_service.dart';
import '../services/notification_sync_service.dart';
import '../services/storage_service.dart';
import 'alert_provider.dart';

class NotificationProvider extends ChangeNotifier {
  NotificationProvider({
    StorageService? storage,
    AlertProvider? alertProvider,
    NotificationSyncService? syncService,
    LocalNotificationService? localNotifications,
  })  : _storage = storage ?? StorageService(),
        _syncService = syncService ?? NotificationSyncService(),
        _localNotifications =
            localNotifications ?? LocalNotificationService.instance,
        _alertProvider = alertProvider;

  final StorageService _storage;
  final NotificationSyncService _syncService;
  final LocalNotificationService _localNotifications;
  AlertProvider? _alertProvider;

  List<AppNotification> _notifications = [];
  bool _enabled = true;
  bool _loaded = false;

  List<AppNotification> get notifications => _notifications;
  bool get enabled => _enabled;
  bool get loaded => _loaded;
  int get unreadCount => _notifications.where((n) => !n.read).length;

  void setAlertProvider(AlertProvider provider) {
    _alertProvider = provider;
  }

  Future<void> load() async {
    _enabled = await _storage.areNotificationsEnabled();
    _notifications = await _storage.getNotifications();
    _loaded = true;
    notifyListeners();

    if (_enabled && !kIsWeb) {
      await _localNotifications.requestPermission();
      await BackgroundWorker.scheduleAll();
    }
  }

  Future<void> scheduleBackgroundMonitoring() async {
    if (!_enabled || kIsWeb) return;
    await _localNotifications.requestPermission();
    await BackgroundWorker.scheduleAll();
    await BackgroundWorker.runImmediateSync();
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    await _storage.setNotificationsEnabled(value);
    notifyListeners();

    if (value && !kIsWeb) {
      await _localNotifications.requestPermission();
      await BackgroundWorker.scheduleAll();
    } else {
      await BackgroundWorker.cancelAll();
    }
  }

  Future<void> syncAssignedForms(List<FormSummary> forms) async {
    if (!_enabled) return;

    final before = _notifications.length;
    await _syncService.syncAssignedForms(forms, pushToDevice: !kIsWeb);

    _notifications = await _storage.getNotifications();
    if (_notifications.length > before) {
      final latest = _notifications.first;
      _alertProvider?.showAlert(latest.message, type: AlertType.info);
    }
    notifyListeners();
  }

  Future<void> checkPendingApproval() async {
    if (!_enabled) return;

    final approved = await _syncService.checkPendingApproval(pushToDevice: !kIsWeb);
    if (approved) {
      _notifications = await _storage.getNotifications();
      notifyListeners();
      _alertProvider?.showAlert(
        'Sua conta foi validada pela prefeitura!',
        type: AlertType.success,
      );
    }
  }

  Future<void> syncInBackground() async {
    if (!_enabled || kIsWeb) return;
    await _syncService.checkPendingApproval();
    await _syncService.fetchAndSyncForms();
    _notifications = await _storage.getNotifications();
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    await _storage.markNotificationRead(id);
    _notifications = await _storage.getNotifications();
    notifyListeners();
  }

  Future<void> markAllAsRead() async {
    await _storage.markAllNotificationsRead();
    _notifications = await _storage.getNotifications();
    notifyListeners();
  }

  Future<void> refresh() async {
    _notifications = await _storage.getNotifications();
    _enabled = await _storage.areNotificationsEnabled();
    notifyListeners();
  }

  Future<void> notifyAccountApproved({bool pushToDevice = true}) async {
    final now = DateTime.now();
    final notification = AppNotification(
      id: 'account_approved_${now.millisecondsSinceEpoch}',
      formId: '',
      title: 'Conta liberada!',
      message: 'Sua conta foi aprovada. Toque aqui para entrar no Paranavaí Sem Dor.',
      createdAt: now,
      type: NotificationType.accountApproved,
    );

    _notifications = [notification, ..._notifications];
    await _storage.saveNotifications(_notifications);
    notifyListeners();

    if (pushToDevice && !kIsWeb) {
      await _localNotifications.show(
        id: 900001,
        title: notification.title,
        body: notification.message,
        payload: 'accountApproved',
        isApproval: true,
      );
    }

    _alertProvider?.showAlert(
      notification.message,
      type: AlertType.success,
    );
  }
}
