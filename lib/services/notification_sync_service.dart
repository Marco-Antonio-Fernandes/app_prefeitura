import 'package:dio/dio.dart';

import '../models/app_notification.dart';
import '../models/form.dart';
import '../models/user.dart';
import '../utils/api_errors.dart';
import '../utils/cpf_utils.dart';
import 'api_service.dart';
import 'local_notification_service.dart';
import 'storage_service.dart';

class NotificationSyncService {
  NotificationSyncService({
    StorageService? storage,
    ApiService? api,
    LocalNotificationService? localNotifications,
  })  : _storage = storage ?? StorageService(),
        _api = api ?? ApiService(),
        _localNotifications = localNotifications ?? LocalNotificationService.instance;

  static const reminderInterval = Duration(hours: 24);

  final StorageService _storage;
  final ApiService _api;
  final LocalNotificationService _localNotifications;

  Future<bool> checkPendingApproval({bool pushToDevice = true}) async {
    if (!await _storage.areNotificationsEnabled()) return false;

    final cpf = await _storage.getPendingValidationCpf();
    final password = await _storage.getPendingValidationPassword();
    if (cpf == null || password == null) return false;

    try {
      final data = await _api.login(CpfUtils.clean(cpf), password);
      final accessToken = data['access_token'] as String?;
      final rawUser = data['user'];
      final userJson = rawUser is Map<String, dynamic>
          ? rawUser
          : rawUser is Map
              ? Map<String, dynamic>.from(rawUser)
              : null;

      if (accessToken == null || userJson == null) return false;

      final user = User.fromJson(userJson);
      if (!user.active) return false;

      await _storage.saveSession(accessToken, user);
      await _storage.clearPendingValidationPassword();

      await _addInAppNotification(
        AppNotification(
          id: 'account_approved_${DateTime.now().millisecondsSinceEpoch}',
          formId: '',
          title: 'Conta liberada!',
          message:
              'Sua conta foi aprovada. Toque aqui para entrar no Paranavaí Sem Dor.',
          createdAt: DateTime.now(),
          type: NotificationType.accountApproved,
        ),
        pushToDevice: pushToDevice,
        payload: 'accountApproved',
        notificationId: 900001,
        isApproval: true,
      );

      return true;
    } on DioException catch (e) {
      if (isPendingValidationError(e)) return false;
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> syncAssignedForms(
    List<FormSummary> forms, {
    bool pushToDevice = true,
  }) async {
    if (!await _storage.areNotificationsEnabled()) return;

    final now = DateTime.now();
    final knownIds = await _storage.getKnownAssignedFormIds();
    final currentIds = forms.map((f) => f.idForm).toSet();

    for (final form in forms) {
      if (await _storage.isFormAnswered(form.idForm)) continue;

      await _storage.ensureFormAssignedAt(form.idForm);
      final lastNotified = await _storage.getLastNotifiedAt(form.idForm);

      final isNewAssignment = !knownIds.contains(form.idForm);
      final isReminder = !isNewAssignment &&
          lastNotified != null &&
          now.difference(lastNotified) >= reminderInterval;

      if (!isNewAssignment && !isReminder) continue;

      final notification = AppNotification(
        id: '${form.idForm}_${now.millisecondsSinceEpoch}',
        formId: form.idForm,
        title: isNewAssignment ? 'Novo formulário' : 'Lembrete de formulário',
        message: isNewAssignment
            ? 'Formulário atribuído: "${form.title}". Toque para responder.'
            : 'Lembrete: o formulário "${form.title}" ainda não foi respondido.',
        createdAt: now,
        type: isNewAssignment
            ? NotificationType.formPending
            : NotificationType.formReminder,
      );

      await _addInAppNotification(
        notification,
        pushToDevice: pushToDevice,
        payload: 'form:${form.idForm}',
        notificationId: form.idForm.hashCode & 0x7FFFFFFF,
        replaceExistingForForm: true,
      );

      await _storage.setLastNotifiedAt(form.idForm, now);
    }

    await _storage.saveKnownAssignedFormIds(currentIds);
  }

  Future<void> fetchAndSyncForms({bool pushToDevice = true}) async {
    final token = await _storage.getToken();
    if (token == null) return;

    try {
      final forms = await _api.fetchUserForms();
      await syncAssignedForms(forms, pushToDevice: pushToDevice);
    } catch (_) {}
  }

  Future<void> _addInAppNotification(
    AppNotification notification, {
    required bool pushToDevice,
    required String payload,
    required int notificationId,
    bool replaceExistingForForm = false,
    bool isApproval = false,
  }) async {
    var list = await _storage.getNotifications();

    if (replaceExistingForForm && notification.formId.isNotEmpty) {
      list = list
          .where((n) => n.formId != notification.formId || n.read)
          .toList();
    }

    list = [notification, ...list];
    await _storage.saveNotifications(list);

    if (pushToDevice) {
      await _localNotifications.show(
        id: notificationId,
        title: notification.title,
        body: notification.message,
        payload: payload,
        isApproval: isApproval,
      );
    }
  }
}
