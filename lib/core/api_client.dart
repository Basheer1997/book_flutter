import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiClient {
  final http.Client _client = http.Client();

  // دالة لإرسال طلبات POST للـ API (مثل طلبات التلخيص والترجمة)
  Future<http.Response> post(String endpoint, Map<String, dynamic> body, {String? token}) async {
    final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    try {
      final response = await _client.post(
        url,
        headers: headers,
        body: jsonEncode(body),
      );
      return response;
    } catch (e) {
      throw Exception('Network Error: $e');
    }
  }

  // دالة لإرسال طلبات GET (مثل جلب سجل التاريخ history)
  Future<http.Response> get(String endpoint, {String? token}) async {
    final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    
    final headers = {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    try {
      return await _client.get(url, headers: headers);
    } catch (e) {
      throw Exception('Network Error: $e');
    }
  }
}