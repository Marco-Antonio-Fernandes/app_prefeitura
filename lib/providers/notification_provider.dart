import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../models/form.dart';
import '../services/storage_service.dart';
import 'alert_provider.dart';

class NotificationProvider extends ChangeNotifier {
  NotificationProvider({
    StorageService? storage,
    AlertProvider? alertProvider,
  })  : _storage = storage ?? StorageService(),
        _alertProvider = alertProvider;

  static const reminderInterval = Duration(hours: 24);

  final StorageService _storage;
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
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    await _storage.setNotificationsEnabled(value);
    notifyListeners();
  }

  Future<void> syncAssignedForms(List<FormSummary> forms) async {
    if (!_enabled) return;

    final now = DateTime.now();
    var changed = false;

    for (final form in forms) {
      if (await _storage.isFormAnswered(form.idForm)) continue;

      await _storage.ensureFormAssignedAt(form.idForm);
      final lastNotified = await _storage.getLastNotifiedAt(form.idForm);
      final shouldNotify = lastNotified == null ||
          now.difference(lastNotified) >= reminderInterval;

      if (!shouldNotify) continue;

      final isReminder = lastNotified != null;
      final notification = AppNotification(
        id: '${form.idForm}_${now.millisecondsSinceEpoch}',
        formId: form.idForm,
        title: form.title,
        message: isReminder
            ? 'Lembrete: o formulário "${form.title}" ainda não foi respondido.'
            : 'Novo formulário atribuído: "${form.title}".',
        createdAt: now,
        type: isReminder
            ? NotificationType.formReminder
            : NotificationType.formPending,
      );

      _notifications = [
        notification,
        ..._notifications.where((n) => n.formId != form.idForm || n.read),
      ];
      await _storage.setLastNotifiedAt(form.idForm, now);
      changed = true;

      _alertProvider?.showAlert(
        notification.message,
        type: AlertType.info,
      );
    }

    if (changed) {
      await _storage.saveNotifications(_notifications);
      notifyListeners();
    }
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
}
