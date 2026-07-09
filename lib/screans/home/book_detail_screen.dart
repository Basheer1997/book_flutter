import 'package:flutter/material.dart';
import '../../models/book.dart';
import '../../services/api_service.dart';

class BookDetailScreen extends StatefulWidget {
  final int bookId;

  const BookDetailScreen({
    super.key,
    required this.bookId,
  });

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  Book? book;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBook();
  }

  Future<void> loadBook() async {
    try {
      final result = await ApiService.getBookById(widget.bookId);
      setState(() {
        book = result;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      // يمكنك إضافة ScaffoldMessenger هنا لعرض خطأ إذا فشل الـ API
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          book?.title ?? 'تفاصيل الكتاب',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : book == null
              ? const Center(
                  child: Text(
                    'عذراً، لم يتم العثور على بيانات الكتاب.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. غلاف الكتاب أو مكان مخصص للصورة
                      Center(
                        child: Container(
                          height: 250,
                          width: 170,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.book,
                            size: 80,
                            color: Colors.grey,
                          ), // يمكنك استبدال هذا بـ Image.network إذا كان الـ API يعيد رابط صورة غلاف
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 2. عنوان الكتاب
                      Text(
                        book!.title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 3. خط فاصل خفيف
                      const Divider(height: 30, thickness: 1),

                      // 4. قسم الوصف أو المحتوى
                      const Text(
                        'عن الكتاب:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueAccent,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        book!.description ?? 'لا يوجد وصف متاح لهذا الكتاب.',
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 30),

                      // 5. زر إضافي (مثال: لبدء التقسيم أو القراءة أو توليد المحتوى)
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // الأكشن الخاص بك هنا
                          },
                          icon: const Icon(Icons.auto_awesome),
                          label: const Text(
                            'توليد محتوى ذكي',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}