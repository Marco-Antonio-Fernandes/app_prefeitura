import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/env.dart';
import '../models/form.dart';
import '../utils/cpf_utils.dart';
import 'storage_service.dart';

/// Texto da opção (igual ao formato do web). Nunca UUID.
String _resolveOptionText(Question question, String stored) {
  final option = question.optionForStoredValue(stored);
  if (option == null) return stored.trim();
  final text = option.displayLabel.trim();
  return text.isNotEmpty ? text : stored.trim();
}

/// Payload no formato do portal web:
/// - escolha única → `{ questionId, value: "texto" }`
/// - checkbox → `{ questionId, values: ["texto1", "texto2"] }`
List<Map<String, dynamic>> buildFormResponsePayload(
  Map<String, String> answers, {
  List<Question>? questions,
}) {
  final questionById = <String, Question>{
    if (questions != null)
      for (final question in questions) question.idQuestion: question,
  };

  final answerItems = <Map<String, dynamic>>[];

  for (final entry in answers.entries) {
    if (entry.key.isEmpty || entry.value.trim().isEmpty) continue;

    final question = questionById[entry.key];
    if (question == null) {
      answerItems.add({'questionId': entry.key, 'value': entry.value.trim()});
      continue;
    }

    final questionId = question.idQuestion;

    if (question.allowsMultipleSelection) {
      final selectedTexts = entry.value
          .split(',')
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .map((stored) => _resolveOptionText(question, stored))
          .where((text) => text.isNotEmpty)
          .toList();

      if (selectedTexts.isEmpty) continue;

      answerItems.add({
        'questionId': questionId,
        'values': selectedTexts,
      });
      continue;
    }

    if (question.hasChoiceOptions || question.isChoiceType) {
      answerItems.add({
        'questionId': questionId,
        'value': _resolveOptionText(question, entry.value.trim()),
      });
      continue;
    }

    answerItems.add({
      'questionId': questionId,
      'value': entry.value.trim(),
    });
  }

  if (answerItems.isEmpty) {
    throw const FormatException('Nenhuma resposta preenchida');
  }

  return answerItems;
}

class ApiService {
  ApiService({StorageService? storage})
    : _storage = storage ?? StorageService(),
      _dio = Dio(
        BaseOptions(
          baseUrl: Env.apiUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: {'Content-Type': 'application/json'},
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  final StorageService _storage;
  final Dio _dio;

  Map<String, dynamic> _responseMap(dynamic data) {
    if (data == null) return {};
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw const FormatException('Resposta inválida do servidor');
  }

  Future<Map<String, dynamic>> validateToken(String token) async {
    final response = await _dio.post('/auth/validate', data: {'token': token});
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> login(String cpf, String password) async {
    final response = await _dio.post(
      '/auth/login',
      data: {'cpf': CpfUtils.clean(cpf), 'password': password},
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String cpf,
    required String password,
  }) async {
    final response = await _dio.post(
      '/auth/register',
      data: {
        'name': name,
        'email': email,
        'cpf': CpfUtils.clean(cpf),
        'password': password,
      },
    );
    return _responseMap(response.data);
  }

  Future<List<FormSummary>> fetchUserForms() async {
    final response = await _dio.get('/forms/user/my');
    final data = response.data as Map<String, dynamic>;
    final assigned = data['fromAssigned'] as List<dynamic>? ?? [];
    return assigned
        .map((e) => FormSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<FormDetail> fetchForm(String formId) async {
    final response = await _dio.get('/forms/$formId');
    return FormDetail.fromJson(_responseMap(response.data));
  }

  Future<void> submitFormResponses(
    String formId,
    Map<String, String> answers, {
    List<Question>? questions,
  }) async {
    final answerItems = buildFormResponsePayload(answers, questions: questions);
    final token = await _storage.getToken();

    final responsesPayload = {'answers': answerItems};
    final submitPayload = {
      'userId': (await _storage.getUser())?.idUser ?? '',
      'answers': answerItems,
      'observations': '',
    };

    try {
      if (kDebugMode) {
        // ignore: avoid_print
        print('[Form] POST /forms/$formId/responses -> $responsesPayload');
      }

      final response = await _dio.post(
        '/forms/$formId/responses',
        data: responsesPayload,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (kDebugMode) {
        // ignore: avoid_print
        print('[Form] Resposta API: ${response.statusCode} ${response.data}');
      }
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        if (kDebugMode) {
          // ignore: avoid_print
          print('[Form] Fallback /forms/$formId/submit -> $submitPayload');
        }

        final response = await _dio.post(
          '/forms/$formId/submit',
          data: submitPayload,
          options: Options(headers: {'Authorization': 'Bearer $token'}),
        );

        if (kDebugMode) {
          // ignore: avoid_print
          print('[Form] Resposta API: ${response.statusCode} ${response.data}');
        }
        return;
      }

      rethrow;
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _postChangePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  Future<void> _postChangePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    const endpoint = '/auth/change-password';

    final payloads = [
      {'password': currentPassword, 'newPassword': newPassword},
      {'currentPassword': currentPassword, 'newPassword': newPassword},
      {'oldPassword': currentPassword, 'newPassword': newPassword},
    ];

    DioException? lastError;

    for (final body in payloads) {
      try {
        await _dio.post(endpoint, data: body);
        return;
      } on DioException catch (e) {
        lastError = e;
        final status = e.response?.statusCode;
        if (status == 404 || status == 405 || status == 401) rethrow;
      }
    }

    if (lastError != null) throw lastError;
  }

  Future<void> deleteAccount(String password) async {
    try {
      await _dio.delete('/auth/me', data: {'password': password});
    } on DioException catch (e) {
      if (e.response?.statusCode == 404 || e.response?.statusCode == 405) {
        await _dio.delete('/auth/account', data: {'password': password});
      } else {
        rethrow;
      }
    }
  }
}
