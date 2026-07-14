import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart'; // تأكد من استيراد الـ Provider
import 'package:book_app/config/api_config.dart';
import '../screans/home/book_detail_screen.dart';

// ⚠️ تأكد من كتابة المسار الصحيح لملف الـ AuthProvider الخاص بك هنا:
import 'package:book_app/providers/auth_provider.dart'; 

class PurchasesScreen extends StatefulWidget {
  const PurchasesScreen({super.key});

  @override
  State<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen> {
  
  // دالة جلب المشتريات باستخدام الـ Provider لقراءة الـ Token
  Future<Map<String, dynamic>> fetchPurchaseHistory() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.purchases}');
    
    // جلب التوكن من الـ AuthProvider
    final authProvider = context.read<AuthProvider>();
    final String? userToken = authProvider.token; // تأكد أن المتغير اسمه token في الـ AuthProvider لديك

    if (userToken == null || userToken.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً لعرض المشتريات');
    }

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $userToken', // إرسال التوكن الفعلي مع الطلب
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else if (response.statusCode == 401) {
      throw Exception('يرجى تسجيل الدخول أولاً لعرض المشتريات');
    } else {
      throw Exception('فشل تحميل سجل المشتريات');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'سجل المشتريات 🛍️',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: fetchPurchaseHistory(),
        builder: (context, snapshot) {
          // 1. حالة الانتظار (تحميل البيانات)
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          // 2. حالة حدوث خطأ
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'حدث خطأ: ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                ),
              ),
            );
          }
          
          // 3. استخراج مصفوفة الطلبات من الـ JSON المرسل من لارافيل
          final List<dynamic> orders = snapshot.data?['data'] ?? [];

          // 4. إذا كانت قائمة المشتريات فارغة
          if (orders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'لم تقم بشراء أي كتب بعد! 🧐',
                    style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );
          }

          // 5. إذا كانت هناك بيانات، يتم عرضها هنا بالكامل داخل القائمة
          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: orders.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final order = orders[index];
              final book = order['book']; // جلب بيانات الكتاب التابع للطلب
              
              if (book == null) return const SizedBox.shrink();

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    // الانتقال لصفحة تفاصيل الكتاب عند الضغط عليه
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookDetailScreen(bookId: book['id']),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // غلاف الكتاب
                        Container(
                          width: 80,
                          height: 110,
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: book['cover_path'] != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    book['cover_path'],
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        const Icon(Icons.book, size: 40, color: Colors.blue),
                                  ),
                                )
                              : const Icon(Icons.book, size: 40, color: Colors.blue),
                        ),
                        const SizedBox(width: 16),
                        
                        // تفاصيل الطلب والكتاب
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                book['title'] ?? 'كتاب غير معروف',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'الكاتب: ${book['author'] ?? 'غير محدد'}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const Divider(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'رقم الطلب: #${order['id']}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      order['price'] != null 
                                          ? '${order['price']} \$' 
                                          : 'تم الشراء ✓',
                                      style: const TextStyle(
                                        color: Colors.green,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}