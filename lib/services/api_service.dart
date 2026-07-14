import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart'; // 💡 تأكد من صحة مسار الموديل هنا

class ApiService {
  static const String baseUrl = "http://192.168.1.100:8000/api";

  // تحسين دالة جلب كل الكتب لتعيد قائمة من كائنات Book بدلاً من dynamic
  static Future<List<Book>> getBooks() async {
    final response = await http.get(
      Uri.parse("$baseUrl/book"),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List<dynamic> booksJson = json['data'];
      return booksJson.map((bookMap) => Book.fromJson(bookMap)).toList();
    } else {
      throw Exception("Failed to load books");
    }
  }

  // 💡 التعديل الأساسي هنا: تحويل الـ Map القادم إلى كائن Book حقيقي
  static Future<Book> getBookById(int id) async {
    final response = await http.get(
      Uri.parse("$baseUrl/book/$id"),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      
      // نمرر الـ json['data'] مباشرة لدالة الـ من الـ Model
      return Book.fromJson(json['data']);
    } else {
      throw Exception("Failed to load book details");
    }
  }
}