import 'package:book_app/home/home_shell.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart'; // تأكد من صحة مسار الـ import لديك
import 'screans/auth/login_screen.dart'; // مسار صفحة تسجيل الدخول

void main() {
  runApp(
    // تغليف التطبيق بالكامل بالـ Providers ليكون متاحاً لجميع الشاشات
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      // home: const HomeShell(),
      home: const LoginScreen(), // الشاشة الابتدائية للتطبيق
    );
  }
}