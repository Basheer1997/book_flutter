import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
// استبدل your_project_name باسم مشروعك الفعلي
import 'package:book_app/config/api_config.dart'; 

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  
  // دالة جلب البيانات مع تعديل استخراج القائمة
  Future<List<dynamic>> fetchLibraryData() async {
    // استخدم الرابط الخاص بك من ملف الـ config
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.summarizeEndpoint}'); 

    final response = await http.get(url);

    if (response.statusCode == 200) {
      // 1. تحويل نص الاستجابة بالكامل إلى خريطة Map
      final Map<String, dynamic> responseBody = jsonDecode(response.body);
      
      // 2. استخراج قائمة الكتب الموجودة داخل حقل الـ "data"
      List<dynamic> booksList = responseBody['data'];
      
      return booksList;
    } else {
      throw Exception('فشل تحميل بيانات المكتبة');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المكتبة'),
        centerTitle: true,
        elevation: 0,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: fetchLibraryData(),
        builder: (context, snapshot) {
          // 1. حالة الانتظار
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          
          // 2. في حال حدوث خطأ
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'حدث خطأ أثناء الاتصال بالخادم: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          // 3. في حال لم ترجع بيانات أو القائمة فارغة
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'لا توجد كتب متاحة في المكتبة حالياً',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          // 4. عرض البيانات بعد نجاح الجلب
          final books = snapshot.data!;
          return ListView.builder(
            itemCount: books.length,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemBuilder: (context, index) {
              final book = books[index];
              
              // استخراج البيانات الفرعية بأمان لحمايتها في حال كانت نال (null)
              final categoryName = book['category'] != null ? book['category']['name'] : 'عام';
              final price = book['price_cents'] != null ? (book['price_cents'] / 100).toStringAsFixed(2) : '0.00';
              final currency = book['currency'] ?? 'USD';

              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // أيقونة تمثل كتاب (يمكنك مستقبلاً استبدالها بصورة الغلاف باستخدام Image.network)
                      Container(
                        width: 70,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.book, size: 40, color: Colors.blue),
                      ),
                      const SizedBox(width: 16),
                      
                      // تفاصيل الكتاب
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // عنوان الكتاب
                            Text(
                              book['title'] ?? 'بدون عنوان',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            
                            // اسم الكاتب
                            Text(
                              'الكاتب: ${book['author'] ?? 'غير معروف'}',
                              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                            ),
                            const SizedBox(height: 6),
                            
                            // التصنيف أو القسم
                            Chip(
                              label: Text(
                                categoryName,
                                style: const TextStyle(fontSize: 12, color: Colors.blue),
                              ),
                              backgroundColor: Colors.blue.withOpacity(0.08),
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                      ),
                      
                      // السعر والعملة
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$price $currency',
                            style: const TextStyle(
                              fontSize: 16, 
                              fontWeight: FontWeight.bold, 
                              color: Colors.green
                            ),
                          ),
                          const SizedBox(height: 35),
                          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                        ],
                      ),
                    ],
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