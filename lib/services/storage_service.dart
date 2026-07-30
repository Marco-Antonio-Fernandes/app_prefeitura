import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/answered_form.dart';
import '../models/app_notification.dart';
import '../models/user.dart';

class StorageService {
  static const _tokenKey = 'authToken';
  static const _userKey = 'authUser';
  static const _loggedOutKey = 'loggedOut';
  static const _notificationsKey = 'notifications';
  static const _notificationsEnabledKey = 'notificationsEnabled';
  static const _answeredRecordsKey = 'answeredRecords';
  static const _pendingCpfKey = 'pendingValidationCpf';
  static const _pendingPasswordKey = 'pendingValidationPassword';
  static const _knownFormIdsPrefix = 'knownAssignedFormIds';
  static const _notificationsPrefix = 'notifications';
  static const _answeredRecordsPrefix = 'answeredRecords';

  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<String?> getPendingValidationCpf() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pendingCpfKey);
  }

  Future<void> setPendingValidationCpf(String cpf) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pendingCpfKey, cpf);
  }

  Future<void> clearPendingValidationCpf() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingCpfKey);
    await clearPendingValidationPassword();
  }

  Future<void> setPendingValidationPassword(String password) async {
    await _secureStorage.write(key: _pendingPasswordKey, value: password);
  }

  Future<String?> getPendingValidationPassword() async {
    return _secureStorage.read(key: _pendingPasswordKey);
  }

  Future<void> clearPendingValidationPassword() async {
    await _secureStorage.delete(key: _pendingPasswordKey);
  }

  Future<void> setPendingValidationCredentials({
    required String cpf,
    required String password,
  }) async {
    await setPendingValidationCpf(cpf);
    await setPendingValidationPassword(password);
  }

  Future<bool> hasPendingValidationCredentials() async {
    final cpf = await getPendingValidationCpf();
    final password = await getPendingValidationPassword();
    return cpf != null && password != null;
  }

  Future<Set<String>> getKnownAssignedFormIds() async {
    final scope = await _currentUserScope();
    if (scope == null) return {};

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scopedKey(_knownFormIdsPrefix, scope));
    if (raw == null) return {};

    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => e as String).toSet();
  }

  Future<void> saveKnownAssignedFormIds(Set<String> ids) async {
    final scope = await _currentUserScope();
    if (scope == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _scopedKey(_knownFormIdsPrefix, scope),
      jsonEncode(ids.toList()),
    );
  }

  Future<void> addKnownAssignedFormId(String formId) async {
    final ids = await getKnownAssignedFormIds();
    ids.add(formId);
    await saveKnownAssignedFormIds(ids);
  }

  static String? userScopeFrom(User? user) {
    if (user == null) return null;

    final id = user.idUser.trim();
    if (id.isNotEmpty) return _sanitizeScope(id);

    final cpf = user.cpf?.replaceAll(RegExp(r'\D'), '');
    if (cpf != null && cpf.isNotEmpty) return 'cpf_$cpf';

    final email = user.email.trim().toLowerCase();
    if (email.isNotEmpty) return 'email_$email';

    return null;
  }

  static String _sanitizeScope(String value) {
    return value.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  }

  Future<String?> _currentUserScope() async {
    return userScopeFrom(await getUser());
  }

  String _scopedKey(String prefix, String scope, [String? suffix]) {
    if (suffix == null || suffix.isEmpty) return '${prefix}_$scope';
    return '${prefix}_${scope}_$suffix';
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null) return null;
    return User.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveSession(String token, User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
    await prefs.setBool(_loggedOutKey, false);
    await clearPendingValidationCpf();
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    await prefs.setBool(_loggedOutKey, true);
  }

  Future<bool> isLoggedOut() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_loggedOutKey) ?? false;
  }

  Future<bool> isFormAnswered(String formId) async {
    final scope = await _currentUserScope();
    if (scope == null) return false;

    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_scopedKey('answered', scope, formId)) == 'true';
  }

  Future<void> markFormAnswered(
    String formId, {
    required String title,
    User? user,
  }) async {
    final scope = StorageService.userScopeFrom(user) ?? await _currentUserScope();
    if (scope == null) {
      throw StateError('Usuário não encontrado para salvar resposta local');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_scopedKey('answered', scope, formId), 'true');

    final records = await getAnsweredForms();
    final updated = [
      ...records.where((r) => r.formId != formId),
      AnsweredFormRecord(
        formId: formId,
        title: title,
        answeredAt: DateTime.now(),
      ),
    ];
    await prefs.setString(
      _scopedKey(_answeredRecordsPrefix, scope),
      jsonEncode(updated.map((r) => r.toJson()).toList()),
    );

    await _clearNotificationsForForm(formId);
  }

  Future<List<AnsweredFormRecord>> getAnsweredForms() async {
    final scope = await _currentUserScope();
    if (scope == null) return [];

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scopedKey(_answeredRecordsPrefix, scope));
    if (raw == null) return [];

    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => AnsweredFormRecord.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.answeredAt.compareTo(a.answeredAt));
  }

  Future<DateTime?> getFormAssignedAt(String formId) async {
    final scope = await _currentUserScope();
    if (scope == null) return null;

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scopedKey('assigned', scope, formId));
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<DateTime> ensureFormAssignedAt(String formId) async {
    final existing = await getFormAssignedAt(formId);
    if (existing != null) return existing;

    final scope = await _currentUserScope();
    if (scope == null) return DateTime.now();

    final now = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _scopedKey('assigned', scope, formId),
      now.toIso8601String(),
    );
    return now;
  }

  Future<DateTime?> getLastNotifiedAt(String formId) async {
    final scope = await _currentUserScope();
    if (scope == null) return null;

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scopedKey('notified', scope, formId));
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> setLastNotifiedAt(String formId, DateTime time) async {
    final scope = await _currentUserScope();
    if (scope == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _scopedKey('notified', scope, formId),
      time.toIso8601String(),
    );
  }

  Future<bool> areNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsEnabledKey) ?? true;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsEnabledKey, enabled);
  }

  Future<List<AppNotification>> getNotifications() async {
    final scope = await _currentUserScope();
    if (scope == null) return [];

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scopedKey(_notificationsPrefix, scope));
    if (raw == null) return [];

    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveNotifications(List<AppNotification> notifications) async {
    final scope = await _currentUserScope();
    if (scope == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _scopedKey(_notificationsPrefix, scope),
      jsonEncode(notifications.map((n) => n.toJson()).toList()),
    );
  }

  Future<void> _clearNotificationsForForm(String formId) async {
    final all = await getNotifications();
    final filtered = all.where((n) => n.formId != formId).toList();
    await saveNotifications(filtered);
  }

  Future<void> markNotificationRead(String id) async {
    final all = await getNotifications();
    final updated = all
        .map((n) => n.id == id ? n.copyWith(read: true) : n)
        .toList();
    await saveNotifications(updated);
  }

  Future<void> markAllNotificationsRead() async {
    final all = await getNotifications();
    final updated = all.map((n) => n.copyWith(read: true)).toList();
    await saveNotifications(updated);
  }

  /// Remove todos os dados do usuário guardados neste aparelho.
  Future<void> clearAllLocalUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final keysToRemove = prefs.getKeys().where(
      (key) =>
          key == _tokenKey ||
          key == _userKey ||
          key == _notificationsKey ||
          key == _answeredRecordsKey ||
          key == _pendingCpfKey ||
          key == _knownFormIdsPrefix ||
          key.startsWith('${_knownFormIdsPrefix}_') ||
          key.startsWith('${_notificationsPrefix}_') ||
          key.startsWith('${_answeredRecordsPrefix}_') ||
          key.startsWith('answered_') ||
          key.startsWith('assigned_') ||
          key.startsWith('notified_'),
    );

    for (final key in keysToRemove) {
      await prefs.remove(key);
    }

    await clearPendingValidationPassword();
    await prefs.setBool(_loggedOutKey, true);
  }
}
