import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io'; // لمعرفة نظام التشغيل (أندرويد أو iOS)
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/api_config.dart';
import '../home/home_shell.dart'; // الصفحة الرئيسية بعد نجاح الدخول

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  // إنشاء كائن التخزين الآمن
  final _storage = const FlutterSecureStorage();

  // دالة لجلب اسم ونوع الجهاز بالكامل
  Future<String> _getDeviceName() async {
    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    String deviceName = "Unknown Device";

    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        // يرجع مثلاً: Samsung SM-A266B أو Google Pixel
        deviceName = '${androidInfo.manufacturer} ${androidInfo.model}';
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        deviceName = iosInfo.name; // يرجع مثلاً: iPhone 15 Pro
      }
    } catch (e) {
      deviceName = "Failed to get device info";
    }
    return deviceName;
  }

  // دالة إرسال البيانات للباك اند (Laravel)
  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء ملء جميع الحقول')),
      );
      return;
    }

    setState(() => _isLoading = true);

    // 1. جلب اسم الجهاز الحالي للمستخدم
    String deviceMachineName = await _getDeviceName();

    try {
      final url = Uri.parse(ApiConfig.loginUrl);
      
      // 2. إرسال الطلب مع الداتا ونوع الجهاز
      final response = await http.post(
        url,
        headers: {'Accept': 'application/json'},
        body: {
          'email': _emailController.text.trim(),
          'password': _passwordController.text,
          'device_name': deviceMachineName, // لارافل يحتاج هذا الحقل لتوكن Sanctum
        },
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // نفترض أن لارافل يعيد التوكن في حقل اسمه token أو access_token
        String token = responseData['token'];

        // 3. تخزين التوكن في الجهاز بأمان
        await _storage.write(key: 'auth_token', value: token);

        if (mounted) {
          // الانتقال للصفحة الرئيسية وحذف صفحة اللوجن من الـ Stack
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeShell()),
          );
        }
      } else {
        // عرض رسالة الخطأ القادمة من الباك اند
        String errorMsg = responseData['message'] ?? 'فشل تسجيل الدخول';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMsg)));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.lock_person, size: 80, color: Colors.blue),
              const SizedBox(height: 16),
              const Text(
                'تسجيل الدخول',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              
              // حقل البريد الإلكتروني
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              
              // حقل كلمة المرور
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'كلمة المرور',
                  prefixIcon: const Icon(Icons.lock),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 24),
              
              // زر تسجيل الدخول
              ElevatedButton(
                onPressed: _isLoading ? null : _login,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text('دخول', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}