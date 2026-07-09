import '../config/api_config.dart';
import '../core/api_client.dart';
import '../models/order.dart';

class PaymentService {
  final _api = ApiClient.instance;

  /// Starts checkout for a book — server creates a Stripe PaymentIntent
  /// (or equivalent) and returns a client secret for the payment sheet.
  Future<PaymentIntentResult> createPaymentIntent(String slug) async {
    final response = await _api.post(ApiConfig.purchase(slug));
    final data = response.data as Map<String, dynamic>;
    return PaymentIntentResult.fromJson(data['data'] as Map<String, dynamic>? ?? data);
  }

  /// Call after the client-side payment sheet (e.g. flutter_stripe) confirms
  /// the payment, so the backend can verify status and grant the entitlement.
  Future<Order> confirmPayment({
    required String orderId,
    required String paymentIntentId,
  }) async {
    final response = await _api.post(ApiConfig.confirmPayment, data: {
      'order_id': orderId,
      'payment_intent_id': paymentIntentId,
    });
    final data = response.data as Map<String, dynamic>;
    return Order.fromJson(data['data'] as Map<String, dynamic>? ?? data);
  }

  Future<List<Order>> purchaseHistory() async {
    final response = await _api.get(ApiConfig.purchaseHistory);
    final data = response.data;
    final list = (data is Map ? data['data'] : data) as List? ?? [];
    return list.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Order> orderDetails(String orderId) async {
    final response = await _api.get(ApiConfig.orderDetails(orderId));
    final data = response.data as Map<String, dynamic>;
    return Order.fromJson(data['data'] as Map<String, dynamic>? ?? data);
  }
}
