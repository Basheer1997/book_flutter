// داخل ملف lib/core/storage_service.dart
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  
  // دالة حفظ التوكن أو بيانات الـ Token الأساسية
  Future<void> saveUser(dynamic user) async {
    final prefs = await SharedPreferences.getInstance();
    // نقوم بحفظ التوكن القادم من الموديل
    await prefs.setString('auth_token', user.token);
    await prefs.setString('user_email', user.email);
    await prefs.setString('user_name', user.name);
  }

  // دالة جلب البيانات للتحقق من حالة الدخول
  Future<String?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token'); // سيعيد التوكن إن وجد
  }

  // دالة مسح البيانات عند تسجيل الخروج
  Future<void> clearAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_email');
    await prefs.remove('user_name');
  }
}