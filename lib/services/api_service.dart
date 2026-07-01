import 'package:dio/dio.dart';

import '../config/env.dart';
import '../models/form.dart';
import '../utils/cpf_utils.dart';
import 'storage_service.dart';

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

  Future<Map<String, dynamic>> validateToken(String token) async {
    final response = await _dio.post('/auth/validate', data: {'token': token});
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> login(String cpf, String password) async {
    final response = await _dio.post(
      '/auth/login',
      data: {
        'cpf': CpfUtils.clean(cpf),
        'password': password,
      },
    );
    return response.data as Map<String, dynamic>;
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
    return response.data as Map<String, dynamic>;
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
    return FormDetail.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> submitFormResponses(
    String formId,
    Map<String, String> answers,
  ) async {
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
    await _dio.post(
      '/auth/change-password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }

  Future<void> deleteAccount(String password) async {
    try {
      await _dio.delete(
        '/auth/me',
        data: {'password': password},
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404 || e.response?.statusCode == 405) {
        await _dio.delete(
          '/auth/account',
          data: {'password': password},
        );
      } else {
        rethrow;
      }
    }
  }
}
