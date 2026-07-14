import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async'; // تم استيرادها لاستخدام الـ Timer في الـ Debounce
import 'package:book_app/config/api_config.dart';

import '../library/library_screen.dart';
import '../profile/profile_screen.dart';
import '../purchases/purchases_screen.dart';
import '../screans/home/book_detail_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;
  int bookId = 1;

  // متغيرات التحكم بالبحث
  String _searchQuery = '';
  Timer? _debounceTimer;
  final TextEditingController _searchController = TextEditingController();

  // دالة جلب بيانات الصفحة الرئيسية من الـ API مع دعم المعاملات (Parameters)
  Future<Map<String, dynamic>> fetchHomeData() async {
    // بناء الرابط بشكل ديناميكي ليدعم فلتر البحث عند الكتابة
    String urlString = '${ApiConfig.baseUrl}${ApiConfig.home}';
    
    // إذا كتب المستخدم شيئاً، نوجه الطلب لـ /books بدلاً من الرابط الرئيسي لجلب نتائج البحث
    if (_searchQuery.isNotEmpty) {
      urlString = '${ApiConfig.baseUrl}/books?search=${Uri.encodeComponent(_searchQuery)}';
    }

    final url = Uri.parse(urlString);
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      
      // إذا كنا في حالة بحث، نقوم بتهيئة البيانات لتناسب التصميم الحالي للشاشة
      if (_searchQuery.isNotEmpty) {
        return {
          'categories': [], // نخفي الأقسام أثناء البحث لتركيز النتائج
          'featured': [],   // نخفي المميزة
          'recommended': decoded['data'] ?? [], // نضع نتائج البحث القادمة من الباك اند في القائمة العمودية
        };
      }
      
      return decoded;
    } else {
      throw Exception('فشل تحميل البيانات من السيرفر');
    }
  }

  // دالة مراقبة الكتابة وانتظار توقف المستخدم (Debounce)
  void _onSearchChanged(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        _searchQuery = query;
      });
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  List<Widget> get _screens => [
        _buildHomeScreenContent(),
        const LibraryScreen(),
        const PurchasesScreen(),
        const ProfileScreen(),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'المكتبة'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: 'المشتريات'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'الحساب'),
        ],
      ),
    );
  }

  Widget _buildHomeScreenContent() {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'مرحباً بك بقارئك الذكي 👋',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            Text(
              'اكتشف كتباً جديدة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        // نقوم بتمرير الـ Future مباشرة هنا ليعاد استدعاؤه مع كل setState للبحث
        future: fetchHomeData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('حدث خطأ: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('لا توجد بيانات'));
          }

          final categories = snapshot.data!['categories'] ?? [];
          final featuredBooks = snapshot.data!['featured'] ?? [];
          final recommendedBooks = snapshot.data!['recommended'] ?? [];

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. شريط البحث الفعلي والمربوط بالـ API
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged, // استدعاء دالة الفلترة عند كل حرف
                    decoration: InputDecoration(
                      hintText: 'ابحث عن كتاب، كاتب أو تصنيف...',
                      prefixIcon: const Icon(Icons.search),
                      // إضافة زر مسح النص عند وجود كتابة
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _onSearchChanged('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                  ),
                ),

                // إذا كنا في وضع البحث، نعرض تلميحاً للمستخدم أو ننتقل فوراً للنتائج
                if (_searchQuery.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                    child: Row(
                      children: [
                        const Text('نتائج البحث عن: ', style: TextStyle(color: Colors.grey)),
                        Text('"$_searchQuery"', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                      ],
                    ),
                  ),

                // 2. قسم التصنيفات (يختفي تلقائياً عند البحث لراحة العين)
                if (categories.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      'الأقسام',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      padding: const EdgeInsets.only(left: 16),
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        return Container(
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Text(
                              cat['name'] ?? '',
                              style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // 3. قسم الكتب المميزة الأحدث (يختفي تلقائياً عند البحث)
                if (featuredBooks.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      'الكتب المميزة والأحدث',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 220,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: featuredBooks.length,
                      padding: const EdgeInsets.only(left: 16),
                      itemBuilder: (context, index) {
                        final book = featuredBooks[index];
                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BookDetailScreen(bookId: book['id']),
                              ),
                            );
                          },
                          child: Container(
                            width: 130,
                            margin: const EdgeInsets.only(right: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.amber.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Center(
                                      child: Icon(Icons.book, size: 50, color: Colors.amber),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  book['title'] ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  book['author'] ?? '',
                                  maxLines: 1,
                                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // 4. قسم عرض النتائج (الكتب المقترحة في الحالة العادية / نتائج البحث في حالة الكتابة)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    _searchQuery.isEmpty ? 'مقترحة لك' : 'الكتب المتاحة للبحث',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                
                if (recommendedBooks.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('لم يتم العثور على أي كتب مطابقة 🔍'),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: recommendedBooks.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemBuilder: (context, index) {
                      final book = recommendedBooks[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const Icon(Icons.menu_book, color: Colors.blue),
                          title: Text(
                            book['title'] ?? '',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(book['author'] ?? ''),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BookDetailScreen(bookId: book['id']),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}