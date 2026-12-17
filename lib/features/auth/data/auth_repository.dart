import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../domain/user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(apiClient: ref.watch(apiClientProvider));
});

class AuthRepository {
  final ApiClient apiClient;

  AuthRepository({required this.apiClient});

  Future<UserModel?> restoreSession() async {
    if (!await apiClient.hasSession) return null;
    try {
      return await getProfile();
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await apiClient.clearSession();
        return null;
      }
      rethrow;
    }
  }

  Future<UserModel> getProfile() async {
    final data = await apiClient.get('profile/me');
    return UserModel.fromApiMap(_asMap(data, 'profile'));
  }

  Future<UserModel> signInWithEmail(String email, String password) async {
    final data = _asMap(
      await apiClient.post(
        'auth/login',
        authenticated: false,
        body: {'email': email.trim(), 'password': password},
      ),
      'login response',
    );
    final user = UserModel.fromApiMap(_asMap(data['user'], 'user'));
    await apiClient.saveTokens(_asMap(data['tokens'], 'tokens'));
    return user;
  }

  Future<UserModel> registerWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    await apiClient.post(
      'auth/register',
      authenticated: false,
      body: {'email': email.trim(), 'password': password, 'name': name.trim()},
    );
    return signInWithEmail(email, password);
  }

  Future<UserModel> updateProfile({
    String? name,
    String? bio,
    String? avatarUrl,
  }) async {
    final updates = <String, Object?>{};
    if (name != null) updates['name'] = name;
    if (bio != null) updates['bio'] = bio;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
    final data = await apiClient.put('profile/me', body: updates);
    return UserModel.fromApiMap(_asMap(data, 'profile'));
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await apiClient.put(
      'profile/me/password',
      body: {'current_password': currentPassword, 'new_password': newPassword},
    );
  }

  Future<void> signOut() async {
    final refreshToken = await apiClient.readRefreshToken();
    if (refreshToken == null) {
      await apiClient.clearSession();
      return;
    }
    try {
      await apiClient.post(
        'auth/logout',
        authenticated: false,
        body: {'refresh_token': refreshToken},
      );
    } finally {
      await apiClient.clearSession();
    }
  }

  Map<String, dynamic> _asMap(Object? value, String field) {
    if (value is Map<String, dynamic>) return value;
    throw FormatException('The API returned an invalid $field.');
  }
}
