import '../config/api_config.dart';
import '../core/api_client.dart';
import '../core/storage_service.dart';
import '../models/user.dart';

class AuthService {
  final _api = ApiClient.instance;

  Future<User> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _api.post(ApiConfig.register, data: {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
    return _persistAndReturnUser(response.data as Map<String, dynamic>);
  }

  Future<User> login({required String email, required String password}) async {
    final response = await _api.post(ApiConfig.login, data: {
      'email': email,
      'password': password,
    });
    return _persistAndReturnUser(response.data as Map<String, dynamic>);
  }

  Future<User> _persistAndReturnUser(Map<String, dynamic> data) async {
    // Expected shape: { "user": {...}, "token": "..." }
    final token = data['token'] as String? ?? data['access_token'] as String?;
    if (token != null) {
      await StorageService.instance.saveToken(token);
    }
    final userJson = data['user'] as Map<String, dynamic>? ?? data;
    final user = User.fromJson(userJson);
    await StorageService.instance.saveUserId(user.id);
    return user;
  }

  Future<User> currentUser() async {
    final response = await _api.get(ApiConfig.me);
    final data = response.data as Map<String, dynamic>;
    return User.fromJson(data['user'] as Map<String, dynamic>? ?? data);
  }

  Future<User> updateProfile({String? name, String? email, String? password}) async {
    final response = await _api.put(ApiConfig.updateProfile, data: {
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (password != null) 'password': password,
    });
    final data = response.data as Map<String, dynamic>;
    return User.fromJson(data['user'] as Map<String, dynamic>? ?? data);
  }

  Future<void> logout() async {
    try {
      await _api.post(ApiConfig.logout);
    } finally {
      await StorageService.instance.clear();
    }
  }

  Future<void> logoutAllDevices() async {
    try {
      await _api.post(ApiConfig.logoutAll);
    } finally {
      await StorageService.instance.clear();
    }
  }
}
