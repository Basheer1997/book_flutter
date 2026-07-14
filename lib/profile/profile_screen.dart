import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:book_app/config/api_config.dart';

// ⚠️ تأكد من أن هذا هو المسار الصحيح لملف الـ AuthProvider في مشروعك:
import 'package:book_app/providers/auth_provider.dart'; 

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Map<String, dynamic>> _userProfileFuture;

  @override
  void initState() {
    super.initState();
    _userProfileFuture = fetchUserProfile();
  }

  // 1. دالة جلب بيانات المستخدم الشخصية
  Future<Map<String, dynamic>> fetchUserProfile() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.userProfile}');
    final authProvider = context.read<AuthProvider>();
    final String? userToken = authProvider.token;

    if (userToken == null || userToken.isEmpty) {
      throw Exception('يرجى تسجيل الدخول لعرض الملف الشخصي');
    }

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $userToken',
      },
    );

    if (response.statusCode == 200) {
      final decodedResponse = jsonDecode(utf8.decode(response.bodyBytes));
      return decodedResponse['user'] as Map<String, dynamic>;
    } else if (response.statusCode == 401) {
      throw Exception('انتهت صلاحية الجلسة، يرجى إعادة تسجيل الدخول');
    } else {
      throw Exception('فشل تحميل بيانات الملف الشخصي');
    }
  }

  // 2. دالة إرسال تحديثات الملف الشخصي للسيرفر (مع تشخيص كامل ومطبوع)
  Future<void> _updateProfile(String name, String email) async {
    print("🚀 [تشخيص] دخلنا دالة _updateProfile بنجاح");
    
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.userUpdateProfile}'); 
    print("🔗 [تشخيص] الرابط المستهدف للتحديث: $url");

    final authProvider = context.read<AuthProvider>();
    final String? userToken = authProvider.token;
    print("🔑 [تشخيص] التوكن المستخدم: $userToken");

    if (userToken == null || userToken.isEmpty) {
      print("❌ [تشخيص] فشل: التوكن فارغ تماماً!");
      throw Exception('التوكن غير صالح، يرجى تسجيل الدخول مجدداً');
    }

    print("📡 [تشخيص] جاري إرسال الطلب عبر PUT...");
    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $userToken',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
      }),
    );

    print("📥 [تشخيص] استجابة السيرفر وصلت! كود الحالة: ${response.statusCode}");
    print("📥 [تشخيص] محتوى الرد الفعلي من لارافيل: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      // تحديث البيانات في الواجهة فوراً بعد النجاح
      setState(() {
        _userProfileFuture = fetchUserProfile();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تحديث البيانات بنجاح 🎉')),
        );
      }
    } else {
      throw Exception('فشل تحديث البيانات بكود حالة: ${response.statusCode}');
    }
  }

  // 3. نافذة تعديل البيانات المنبثقة (BottomSheet) مع تلافي الأخطاء الصامتة
  void _showEditProfileDialog(String currentName, String currentEmail) {
    final nameController = TextEditingController(text: currentName);
    final emailController = TextEditingController(text: currentEmail);
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom, // يمنع الكيبورد من تغطية الحقول
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'تعديل البيانات الشخصية ✏️',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                
                // حقل الاسم
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'الاسم الكامل',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) => value!.isEmpty ? 'الرجاء إدخال الاسم' : null,
                ),
                const SizedBox(height: 16),
                
                // حقل البريد
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'البريد الإلكتروني',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email),
                  ),
                  validator: (value) => value!.isEmpty ? 'الرجاء إدخال البريد الإلكتروني' : null,
                ),
                const SizedBox(height: 24),
                
                // زر الحفظ المزود بـ Try-Catch للكشف عن المشاكل
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      try {
                        print("👉 [تشخيص] تم الضغط على زر حفظ التعديلات");
                        
                        await _updateProfile(
                          nameController.text.trim(),
                          emailController.text.trim(),
                        );
                        
                        // نغلق النافذة المنبثقة فقط في حال اكتمال الطلب بنجاح
                        if (mounted) Navigator.pop(context);
                        
                      } catch (error, stacktrace) {
                        // كشف الخطأ فوراً بالـ Terminal وعرضه في SnackBar بدلاً من التوقف الصامت
                        print("⚠️ [تشخيص خطأ] فشل أثناء الحفظ: $error");
                        print("Stacktrace: $stacktrace");
                        
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('حدث خطأ: ${error.toString()}'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('حفظ التعديلات', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الملف الشخصي 👤',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _userProfileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'حدث خطأ أثناء تحميل البيانات:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          final userData = snapshot.data!;
          final String name = userData['name'] ?? 'مستخدم بدون اسم';
          final String email = userData['email'] ?? 'لا يوجد بريد إلكتروني';
          final String? avatar = userData['avatar'] ?? userData['profile_photo_url'];

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // صورة الحساب الحالية
                Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.blue.withOpacity(0.1),
                    backgroundImage: avatar != null ? NetworkImage(avatar) : null,
                    child: avatar == null
                        ? const Icon(Icons.person, size: 50, color: Colors.blue)
                        : null,
                  ),
                ),
                const SizedBox(height: 20),
                
                // تفاصيل المستخدم المعروضة
                _buildProfileItem(
                  icon: Icons.person_outline,
                  title: 'الاسم الكامل',
                  subtitle: name,
                ),
                _buildProfileItem(
                  icon: Icons.email_outlined,
                  title: 'البريد الإلكتروني',
                  subtitle: email,
                ),
                
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 10),

                // 1. زر تعديل البيانات الشخصية
                ListTile(
                  leading: const Icon(Icons.edit_outlined, color: Colors.blue),
                  title: const Text(
                    'تعديل البيانات الشخصية',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.blue),
                  onTap: () => _showEditProfileDialog(name, email), 
                ),

                const SizedBox(height: 4),

                // 2. زر تسجيل الخروج
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text(
                    'تسجيل الخروج',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                  onTap: () async {
                    // كود تسجيل الخروج الخاص بك هنا (مثل تفريغ التوكن والعودة لصفحة اللوجن)
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}