import 'package:dio/dio.dart';

import '../core/session_storage.dart';

enum SessionStatus { active, none, unreachable }


class AuthRepository {
  final storage = SessionStorage();
  final _dio = Dio(BaseOptions(
    baseUrl: 'https://accessories-eshop.runasp.net',
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 20),
  ));

  Future<Response<dynamic>> _post(String path, Map<String, dynamic> body) =>
      _dio.post('/api/auth/$path', data: body);

  Tokens _parse(dynamic json) => Tokens(
        json['accessToken'] as String,
        json['refreshToken'] as String,
        DateTime.parse(json['expiresAtUtc'] as String).toUtc(),
      );

  Future<void> login(String email, String password) async {
    final res = await _post('login', {'email': email, 'password': password});
    await storage.save(_parse(res.data));
  }

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) =>
      _post('register', {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'password': password,
      });

  Future<void> verifyEmail(String email, String otp) =>
      _post('verify-email', {'email': email, 'otp': otp});

  Future<void> resendOtp(String email) => _post('resend-otp', {'email': email});

  /// Keeps a valid session, or renews an expired one.
  Future<SessionStatus> restoreSession() async {
    final tokens = await storage.read();
    if (tokens == null) {
      await storage.clear();
      return SessionStatus.none;
    }
    if (tokens.isValid) return SessionStatus.active;
    try {
      final res = await _post('refresh-token',
          {'refreshToken': tokens.refresh, 'useCookies': false});
      await storage.save(_parse(res.data));
      return SessionStatus.active;
    } on DioException catch (e) {
      // Only delete tokens if the server rejected them. Keep them when offline.
      if ([400, 401, 403, 404].contains(e.response?.statusCode)) {
        await storage.clear();
        return SessionStatus.none;
      }
      return SessionStatus.unreachable;
    }
  }

  /// Always logs out on this device, even if the server call fails.
  Future<void> logout() async {
    try {
      await restoreSession(); // renews an expired token first
      final tokens = await storage.read();
      if (tokens != null) {
        await _dio.post('/api/auth/logout',
            options: Options(headers: {'Authorization': 'Bearer ${tokens.access}'}));
      }
    } catch (_) {
    
    } finally {
      await storage.clear();
    }
  }
}
