import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/env.dart';
import '../data/mock_data.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'alert_provider.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    ApiService? api,
    StorageService? storage,
    AlertProvider? alertProvider,
  })  : _api = api ?? ApiService(),
        _storage = storage ?? StorageService(),
        _alertProvider = alertProvider;

  final ApiService _api;
  final StorageService _storage;
  AlertProvider? _alertProvider;

  User? _user;
  String? _token;
  bool _loading = true;

  User? get user => _user;
  String? get token => _token;
  bool get loading => _loading;
  bool get isAuthenticated => _token != null;

  void setAlertProvider(AlertProvider provider) {
    _alertProvider = provider;
  }

  void _enterDevMode() {
    _token = MockData.mockToken;
    _user = MockData.guestUser;
  }

  Future<void> loadSession() async {
    if (Env.skipAuth) {
      final loggedOut = await _storage.isLoggedOut();
      if (!loggedOut) _enterDevMode();
      _loading = false;
      notifyListeners();
      return;
    }

    _loading = true;
    notifyListeners();

    try {
      final savedToken = await _storage.getToken();
      final savedUser = await _storage.getUser();

      if (savedToken != null && savedUser != null) {
        final data = await _api.validateToken(savedToken).timeout(
          const Duration(seconds: 8),
          onTimeout: () => {'valid': false},
        );
        if (data['valid'] == true) {
          _token = savedToken;
          _user = savedUser;
        } else {
          await _storage.clearSession();
        }
      }
    } catch (_) {
      await _storage.clearSession();
      _token = null;
      _user = null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    if (Env.skipAuth) {
      _enterDevMode();
      await _storage.saveSession(MockData.mockToken, MockData.guestUser);
      notifyListeners();
      return true;
    }

    try {
      final data = await _api.login(email, password);
      final accessToken = data['access_token'] as String?;
      final userJson = data['user'] as Map<String, dynamic>?;

      if (accessToken == null || userJson == null) {
        _alertProvider?.showAlert(
          'Erro: resposta inválida do servidor',
          type: AlertType.error,
        );
        return false;
      }

      final normalizedUser = User.fromJson(userJson);
      await _storage.saveSession(accessToken, normalizedUser);

      _token = accessToken;
      _user = normalizedUser;
      notifyListeners();

      _alertProvider?.showAlert(
        'Bem-vindo(a), ${normalizedUser.name}',
        type: AlertType.success,
      );
      return true;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 || e.response?.statusCode == 400) {
        _alertProvider?.showAlert(
          'Email ou senha inválidos',
          type: AlertType.error,
        );
      } else {
        _alertProvider?.showAlert(
          'Erro ao conectar ao servidor',
          type: AlertType.error,
        );
      }
      return false;
    } catch (_) {
      _alertProvider?.showAlert(
        'Erro ao conectar ao servidor',
        type: AlertType.error,
      );
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _api.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      _alertProvider?.showAlert(
        Env.skipAuth
            ? 'Senha alterada (simulado — modo dev)'
            : 'Senha alterada com sucesso',
        type: AlertType.success,
      );
      return true;
    } on DioException catch (e) {
      final msg = e.response?.statusCode == 400
          ? 'Senha atual incorreta'
          : 'Erro ao alterar senha';
      _alertProvider?.showAlert(msg, type: AlertType.error);
      return false;
    } catch (_) {
      _alertProvider?.showAlert(
        'Erro ao alterar senha',
        type: AlertType.error,
      );
      return false;
    }
  }

  Future<void> logout() async {
    await _storage.clearSession();
    _token = null;
    _user = null;
    notifyListeners();
    _alertProvider?.showAlert(
      'Logout realizado com sucesso',
      type: AlertType.info,
    );
  }
}
