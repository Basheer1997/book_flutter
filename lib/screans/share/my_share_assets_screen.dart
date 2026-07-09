import 'package:flutter/material.dart';

class MyShareAssetsScreen extends StatelessWidget {
  const MyShareAssetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('منشوراتي ومشاركاتي'),
      ),
      body: const Center(
        child: Text('هنا ستظهر المحتويات الجاهزة للنشر على السوشيال ميديا'),
      ),
    );
  }
}