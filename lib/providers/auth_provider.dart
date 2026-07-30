import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/api_service.dart';
import '../services/background_worker.dart';
import '../services/storage_service.dart';
import '../utils/api_errors.dart';
import '../utils/cpf_utils.dart';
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

  Future<void> loadSession() async {
    _loading = true;
    notifyListeners();

    try {
      final savedToken = await _storage.getToken();
      final savedUser = await _storage.getUser();

      if (savedToken != null && savedUser != null) {
        if (!savedUser.active) {
          await _storage.clearSession();
          if (savedUser.cpf != null) {
            await _storage.setPendingValidationCpf(savedUser.cpf!);
          }
        } else {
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

  Future<LoginResult> login(
    String cpf,
    String password, {
    bool silent = false,
  }) async {
    final cleanCpf = CpfUtils.clean(cpf);
    Map<String, dynamic> data;

    try {
      data = await _api.login(cleanCpf, password);
    } on DioException catch (e) {
      if (isPendingValidationError(e)) {
        try {
          await _storage.setPendingValidationCredentials(
            cpf: cleanCpf,
            password: password,
          );
        } catch (err, st) {
          debugPrint('Falha ao salvar credenciais pendentes: $err\n$st');
        }
        await _scheduleBackgroundChecksSafely();
        if (!silent) {
          _alertProvider?.showAlert(
            extractApiMessage(e) ??
                'Sua conta ainda aguarda validação da prefeitura.',
            type: AlertType.warning,
          );
        }
        return LoginResult.pendingValidation;
      }

      if (e.response?.statusCode == 401 || e.response?.statusCode == 400) {
        if (!silent) {
          _alertProvider?.showAlert(
            extractApiMessage(e) ?? 'CPF ou senha inválidos',
            type: AlertType.error,
          );
        }
        return LoginResult.invalidCredentials;
      }

      if (!silent) {
        _alertProvider?.showAlert(
          _connectionMessage(e),
          type: AlertType.error,
        );
      }
      return LoginResult.error;
    } on FormatException catch (_) {
      if (!silent) {
        _alertProvider?.showAlert(
          'Erro: resposta inválida do servidor',
          type: AlertType.error,
        );
      }
      return LoginResult.error;
    }

    final accessToken = data['access_token'] as String?;
    final userJson = _userJsonFromResponse(data);

    if (accessToken == null || userJson == null) {
      if (!silent) {
        _alertProvider?.showAlert(
          'Erro: resposta inválida do servidor',
          type: AlertType.error,
        );
      }
      return LoginResult.error;
    }

    final normalizedUser = User.fromJson(userJson);

    if (!normalizedUser.active) {
      try {
        await _storage.setPendingValidationCredentials(
          cpf: cleanCpf,
          password: password,
        );
      } catch (e, st) {
        debugPrint('Falha ao salvar credenciais pendentes: $e\n$st');
      }
      await _scheduleBackgroundChecksSafely();
      if (!silent) {
        _alertProvider?.showAlert(
          'Conta aguardando validação da prefeitura.',
          type: AlertType.warning,
        );
      }
      return LoginResult.pendingValidation;
    }

    try {
      await _storage.saveSession(accessToken, normalizedUser);
      _token = accessToken;
      _user = normalizedUser;
      notifyListeners();
    } catch (e, st) {
      debugPrint('Falha ao salvar sessão: $e\n$st');
      if (!silent) {
        _alertProvider?.showAlert(
          'Erro ao salvar login neste aparelho.',
          type: AlertType.error,
        );
      }
      return LoginResult.error;
    }

    await _scheduleBackgroundChecksSafely(runImmediate: true);

    if (!silent) {
      _alertProvider?.showAlert(
        'Bem-vindo(a), ${normalizedUser.name}',
        type: AlertType.success,
      );
    }
    return LoginResult.success;
  }

  Future<RegisterResult> register({
    required String name,
    required String email,
    required String cpf,
    required String password,
  }) async {
    final cleanCpf = CpfUtils.clean(cpf);

    try {
      await _api.register(
        name: name,
        email: email,
        cpf: cleanCpf,
        password: password,
      );
    } on DioException catch (e) {
      if (isDuplicateCpfError(e)) {
        _alertProvider?.showAlert(
          friendlyApiMessage(e),
          type: AlertType.error,
        );
        return RegisterResult.cpfInUse;
      }

      if (isDuplicateEmailError(e) || e.response?.statusCode == 409) {
        _alertProvider?.showAlert(
          friendlyApiMessage(e),
          type: AlertType.error,
        );
        return RegisterResult.emailInUse;
      }

      if (isDuplicateRegisterError(e)) {
        _alertProvider?.showAlert(
          friendlyApiMessage(e),
          type: AlertType.error,
        );
        return RegisterResult.emailInUse;
      }

      _alertProvider?.showAlert(
        friendlyApiMessage(e),
        type: AlertType.error,
      );
      return RegisterResult.error;
    } on FormatException catch (_) {
      _alertProvider?.showAlert(
        'Erro: resposta inválida do servidor',
        type: AlertType.error,
      );
      return RegisterResult.error;
    }

    try {
      await _storage.clearSession();
      _token = null;
      _user = null;

      await _storage.setPendingValidationCredentials(
        cpf: cleanCpf,
        password: password,
      );
    } catch (e, st) {
      debugPrint('Falha ao salvar credenciais pendentes: $e\n$st');
    }

    await _scheduleBackgroundChecksSafely();

    _alertProvider?.showAlert(
      'Cadastro realizado! Aguarde a validação da prefeitura.',
      type: AlertType.success,
    );
    notifyListeners();
    return RegisterResult.success;
  }

  Map<String, dynamic>? _userJsonFromResponse(Map<String, dynamic> data) {
    final rawUser = data['user'];
    if (rawUser is Map<String, dynamic>) return rawUser;
    if (rawUser is Map) return Map<String, dynamic>.from(rawUser);
    return null;
  }

  Future<void> _scheduleBackgroundChecksSafely({bool runImmediate = true}) async {
    try {
      await _scheduleBackgroundChecks(runImmediate: runImmediate);
    } catch (e, st) {
      debugPrint('Falha ao agendar verificações em background: $e\n$st');
    }
  }

  String _connectionMessage(DioException error) {
    if (kIsWeb &&
        (error.type == DioExceptionType.connectionError ||
            error.type == DioExceptionType.unknown)) {
      return 'Sem conexão com a API. Rode o proxy CORS:\n'
          'dart run tools/cors_proxy.dart';
    }
    return friendlyApiMessage(error);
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
        'Senha alterada com sucesso',
        type: AlertType.success,
      );
      return true;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final msg = status == 404 || status == 405
          ? 'Alteração de senha indisponível no servidor'
          : status == 400
              ? (extractApiMessage(e) ?? 'Senha atual incorreta')
              : _connectionMessage(e);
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

  Future<void> _scheduleBackgroundChecks({bool runImmediate = true}) async {
    if (kIsWeb) return;
    await BackgroundWorker.scheduleAll();
    if (runImmediate) {
      await BackgroundWorker.runImmediateSync();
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

  Future<void> clearLocalData() async {
    await _storage.clearAllLocalUserData();
    await BackgroundWorker.cancelAll();
    _token = null;
    _user = null;
    notifyListeners();
    _alertProvider?.showAlert(
      'Dados deste aparelho foram apagados.',
      type: AlertType.success,
    );
  }

  Future<DeleteAccountResult> deleteAccount(String password) async {
    try {
      await _api.deleteAccount(password);
      await _storage.clearAllLocalUserData();
      await BackgroundWorker.cancelAll();
      _token = null;
      _user = null;
      notifyListeners();
      _alertProvider?.showAlert(
        'Conta excluída com sucesso.',
        type: AlertType.success,
      );
      return DeleteAccountResult.success;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401 || code == 400) {
        _alertProvider?.showAlert(
          extractApiMessage(e) ?? 'Senha incorreta',
          type: AlertType.error,
        );
        return DeleteAccountResult.invalidPassword;
      }
      if (code == 404 || code == 405 || code == 501) {
        return DeleteAccountResult.notAvailable;
      }
      _alertProvider?.showAlert(
        _connectionMessage(e),
        type: AlertType.error,
      );
      return DeleteAccountResult.error;
    } catch (_) {
      _alertProvider?.showAlert(
        'Erro ao excluir conta',
        type: AlertType.error,
      );
      return DeleteAccountResult.error;
    }
  }
}
