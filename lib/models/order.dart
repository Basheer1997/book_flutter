import 'package:book_app/models/order_items.dart';

class OrderModel {
  final int id;
  final String orderNumber;
  final String status;
  final double total;
  final String paymentMethod;
  final bool isPaid;
  final DateTime createdAt;
  final List<OrderItem> items; // قائمة المنتجات
  final String shippingAddress;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.total,
    required this.paymentMethod,
    required this.isPaid,
    required this.createdAt,
    required this.items,
    required this.shippingAddress,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    // تحويل قائمة المنتجات من JSON إلى List<OrderItem>
    var list = json['items'] as List? ?? [];
    List<OrderItem> itemsList = list.map((item) => OrderItem.fromJson(item)).toList();

    return OrderModel(
      id: json['id'],
      orderNumber: json['order_number'] ?? '',
      status: json['status'] ?? 'pending',
      total: double.parse(json['total'].toString()),
      paymentMethod: json['payment_method'] ?? 'COD',
      isPaid: json['is_paid'] == 1 || json['is_paid'] == true, // يدعم الـ tinyInt (0 أو 1) من لارافيل
      createdAt: DateTime.parse(json['created_at']), // تحويل الـ Timestamp لنوع DateTime في Dart
      items: itemsList,
      shippingAddress: json['shipping_address'] ?? '',
    );
  }
}