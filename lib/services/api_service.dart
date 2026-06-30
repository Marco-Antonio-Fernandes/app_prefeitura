import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/env.dart';
import '../data/mock_data.dart';
import '../models/form.dart';
import 'storage_service.dart';

class ApiService {
  ApiService({StorageService? storage})
      : _storage = storage ?? StorageService(),
        _dio = Dio(
          BaseOptions(
            baseUrl: Env.apiUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    if (!Env.skipAuth) {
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
            if (error.response?.statusCode == 401) {
              // Token expirado — login novamente
            }
            handler.next(error);
          },
        ),
      );
    }
  }

  final StorageService _storage;
  final Dio _dio;

  Future<void> _mockDelay() =>
      Future.delayed(const Duration(milliseconds: 400));

  Future<Map<String, dynamic>> validateToken(String token) async {
    if (Env.skipAuth) return {'valid': true};
    final response = await _dio.post('/auth/validate', data: {'token': token});
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    if (Env.skipAuth) {
      await _mockDelay();
      return {
        'access_token': MockData.mockToken,
        'user': MockData.guestUser.toJson(),
      };
    }
    final response = await _dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<List<FormSummary>> fetchUserForms() async {
    if (Env.skipAuth) {
      await _mockDelay();
      return MockData.formSummaries;
    }
    final response = await _dio.get('/forms/user/my');
    final data = response.data as Map<String, dynamic>;
    final assigned = data['fromAssigned'] as List<dynamic>? ?? [];
    return assigned
        .map((e) => FormSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<FormDetail> fetchForm(String formId) async {
    if (Env.skipAuth) {
      await _mockDelay();
      return MockData.formDetail(formId);
    }
    final response = await _dio.get('/forms/$formId');
    return FormDetail.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> submitFormResponses(
    String formId,
    Map<String, String> answers,
  ) async {
    if (Env.skipAuth) {
      await _mockDelay();
      debugPrint('[DEV] Respostas do formulário $formId: $answers');
      return;
    }
    final payload = {
      'answers': answers.entries
          .map((e) => {'questionId': e.key, 'value': e.value})
          .toList(),
    };
    await _dio.post('/forms/$formId/responses', data: payload);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (Env.skipAuth) {
      await _mockDelay();
      return;
    }
    await _dio.post(
      '/auth/change-password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }
}
