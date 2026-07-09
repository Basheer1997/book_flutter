// أولاً: كلاس فرعي لعناصر الطلب (المنتجات داخل الطلب)
class OrderItem {
  final int id;
  final String bookTitle; // بما أن تطبيقك للكتب
  final int quantity;
  final double price; // السعر وقت الشراء

  OrderItem({
    required this.id,
    required this.bookTitle,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      bookTitle: json['book_title'] ?? json['title'] ?? '', // حسب التسمية من لارافيل
      quantity: json['quantity'] ?? 1,
      // تحويل السعر لـ double بأمان حتى لو جاء من السيرفر كـ int أو String
      price: double.parse(json['price'].toString()), 
    );
  }
}