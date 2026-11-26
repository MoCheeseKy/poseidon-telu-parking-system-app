import 'package:poseidon/core/network/api_client.dart';
import 'package:poseidon/data/mock/mock_user_profile_data.dart';

class AuthResult {
  final String accessToken;
  final UserProfileData user;

  const AuthResult({
    required this.accessToken,
    required this.user,
  });
}

class AuthRepository {
  final ApiClient _client;

  AuthRepository({ApiClient? client}) : _client = client ?? ApiClient.instance;

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/auth/login',
      data: {
        'email': email.trim(),
        'password': password,
      },
    );
    final body = response.data ?? <String, dynamic>{};
    final token = (body['accessToken'] ?? '').toString();
    final userJson = body['user'] as Map<String, dynamic>? ?? <String, dynamic>{};

    if (token.isNotEmpty) {
      await _client.tokenStorage.saveToken(token);
    }

    return AuthResult(
      accessToken: token,
      user: UserProfileData.fromJson(userJson),
    );
  }

  Future<bool> hasStoredSession() async {
    final token = await _client.tokenStorage.getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    await _client.tokenStorage.clearToken();
  }
}
