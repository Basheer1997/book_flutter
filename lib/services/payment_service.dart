import 'dart:convert';
import 'package:http/http.dart' as http;

class PaymentService {
  // الرابط الأساسي للـ API (قم بتغييره لرابط السيرفر الخاص بك)
  final String baseUrl = 'https://192.168.1.100:8000/api';

  /// 1. دالة إنشاء طلب دفع لشراء كتاب (Create Payment Intent)
  /// ترسل معرف الكتاب للسيرفر وتستقبل رابط الدفع أو بيانات العملية
  Future<Map<String, dynamic>?> createCheckoutSession({
    required int bookId,
    required String authToken,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/payments/checkout'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $authToken', // لتحديد المستخدم الحالي
        },
        body: jsonEncode({
          'book_id': bookId,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        print('Payment Error: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Payment Service Exception: $e');
      return null;
    }
  }

  /// 2. دالة التحقق من حالة الدفع (Verify Payment)
  /// تُستدعى بعد عودة المستخدم من بوابة الدفع للتأكد من نجاح العملية
  Future<bool> verifyPayment({
    required String transactionId,
    required String authToken,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/payments/verify/$transactionId'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // نتحقق من الحقل القادم من السيرفر (مثلاً: success أو status)
        return data['status'] == 'success' || data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Verification Exception: $e');
      return false;
    }
  }

  /// 3. دالة جلب قائمة الكتب المشتراة (Purchased Books)
  /// يمكن استخدامها لاحقاً لتغذية شاشة الـ PurchasesScreen
  Future<List<dynamic>?> getPurchaseHistory(String authToken) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/purchases'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['purchases'] as List<dynamic>;
      }
      return null;
    } catch (e) {
      print('Fetch Purchases Exception: $e');
      return null;
    }
  }
}