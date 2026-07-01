import 'package:dio/dio.dart';

enum LoginResult { success, pendingValidation, invalidCredentials, error }

enum RegisterResult { success, emailInUse, error }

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
      return message.first.toString();
    }
    final errorMsg = data['error'];
    if (errorMsg is String) return errorMsg;
  }
  if (data is String && data.isNotEmpty) return data;
  return null;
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
