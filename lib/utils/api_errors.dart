import 'package:dio/dio.dart';

enum LoginResult { success, pendingValidation, invalidCredentials, error }

enum RegisterResult { success, emailInUse, cpfInUse, error }

enum DeleteAccountResult {
  success,
  invalidPassword,
  notAvailable,
  error,
}

String? extractApiMessage(DioException error) {
  final data = error.response?.data;
  if (data is Map) {
    final message = data['message'];
    if (message is String) return message;
    if (message is List && message.isNotEmpty) {
      return message.map((e) => e.toString()).join('\n');
    }
    final errorMsg = data['error'];
    if (errorMsg is String) return errorMsg;
  }
  if (data is String && data.isNotEmpty) return data;
  return null;
}

/// Converte erros técnicos do backend (Prisma, etc.) em texto legível.
String friendlyApiMessage(DioException error) {
  final raw = extractApiMessage(error) ?? '';
  final lower = raw.toLowerCase();

  if (lower.contains('unique constraint failed')) {
    if (lower.contains('cpf')) {
      return 'Este CPF já está cadastrado. Faça login ou use outro CPF.';
    }
    if (lower.contains('email')) {
      return 'Este email já está cadastrado. Faça login ou use outro email.';
    }
    return 'CPF ou email já cadastrado. Tente fazer login.';
  }

  if (lower.contains('cpf must be')) {
    return 'Informe um CPF válido.';
  }

  if (lower.contains('email must be') || lower.contains('email inválido')) {
    return 'Informe um email válido.';
  }

  if (lower.contains('password') && lower.contains('short')) {
    return 'A senha deve ter pelo menos 6 caracteres.';
  }

  if (lower.contains('prisma') ||
      lower.contains('invocation') ||
      lower.contains('github/actions-runner') ||
      raw.length > 140) {
    final code = error.response?.statusCode;
    if (code == 500 || code == 409) {
      return 'Não foi possível cadastrar. Verifique se CPF e email já não estão em uso.';
    }
    return 'Erro no servidor. Tente novamente em instantes.';
  }

  if (raw.isNotEmpty && raw.length <= 140) return raw;

  final code = error.response?.statusCode;
  if (code == 409) return 'Dados já cadastrados. Tente fazer login.';
  if (code == 400) return 'Dados inválidos. Revise o formulário.';
  if (code == 500) return 'Erro no servidor. Tente novamente.';

  return 'Erro ao conectar ao servidor';
}

bool isDuplicateCpfError(DioException error) {
  final lower = (extractApiMessage(error) ?? '').toLowerCase();
  return lower.contains('unique constraint failed') && lower.contains('cpf');
}

bool isDuplicateEmailError(DioException error) {
  final lower = (extractApiMessage(error) ?? '').toLowerCase();
  return lower.contains('unique constraint failed') && lower.contains('email');
}

bool isDuplicateRegisterError(DioException error) {
  final code = error.response?.statusCode;
  if (code == 409) return true;
  return isDuplicateCpfError(error) || isDuplicateEmailError(error);
}

bool isPendingValidationMessage(String? message) {
  if (message == null) return false;
  final lower = message.toLowerCase();
  return lower.contains('valid') ||
      lower.contains('aprov') ||
      lower.contains('aguard') ||
      lower.contains('pendente') ||
      lower.contains('inativ') ||
      lower.contains('não está ativo') ||
      lower.contains('nao esta ativo') ||
      lower.contains('not active');
}

bool isPendingValidationError(DioException error) {
  final code = error.response?.statusCode;
  if (code == 403) return true;
  return isPendingValidationMessage(extractApiMessage(error));
}
