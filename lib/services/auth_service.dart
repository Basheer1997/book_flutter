import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  // ضع هنا رابط الـ API الأساسي الخاص بمشروعك لاحقاً
  final String baseUrl = 'https://192.168.1.100:8000/api'; 

  // دالة تسجيل الدخول
  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // هنا يمكنك استخدام الـ StorageService لحفظ الـ token كمثال:
        // String token = data['token'];
        return true;
      }
      return false;
    } catch (e) {
      print('Auth Error: $e');
      return false;
    }
  }

  // دالة تسجيل الخروج
  Future<void> logout() async {
    // منطق مسح الـ Token وتسجيل الخروج
  }
}