import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthProvider with ChangeNotifier {
  final _storage = const FlutterSecureStorage();
  
  // قم بتغيير الـ IP حسب عنوان السيرفر لديك 
  // (ملاحظة: إذا كنت تستخدم محاكي أندرويد الافتراضي، استخدم 10.0.2.2 بدلاً من localhost)
  final String _baseUrl = 'http://192.168.1.100:8000/api'; 

  String? _token;
  bool _isLoading = false;

  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;

  // دالة تسجيل الدخول
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final url = Uri.parse('$_baseUrl/auth/login');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
          'device_name': 'samsung',
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // فرضاً أن لارافيل يعيد التوكين داخل كائن مثل: ['token'] أو ['access_token']
        _token = data['token']; 
        
        // حفظ التوكين بشكل آمن في الجهاز
        await _storage.write(key: 'auth_token', value: _token);
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        // يمكن معالجة رسائل الخطأ القادمة من لارافيل هنا
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (error) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // دالة للتحقق التلقائي عند فتح التطبيق (Auto Login)
  Future<void> tryAutoLogin() async {
    final savedToken = await _storage.read(key: 'auth_token');
    if (savedToken != null) {
      _token = savedToken;
      notifyListeners();
    }
  }

  // دالة تسجيل الخروج ومسح التوكين
  Future<void> logout() async {
    _token = null;
    await _storage.delete(key: 'auth_token');
    notifyListeners();
  }
}