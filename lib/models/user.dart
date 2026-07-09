class User {
  final int id;
  final String name;
  final String email;
  final String? password;
  final String device_name;
  final String? token; // الـ Token الخاص بـ Sanctum

  User({
    required this.id,
    required this.name,
    required this.email,
    this.password,
    required this.device_name,
    this.token,
  });

  // تحويل الـ JSON القادم من Laravel إلى كائن User
  factory User.fromJson(Map<String, dynamic> json, {String? token}) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      password: json['password'],
      device_name: json['device_name'],
      token: token ?? json['token'],
    );
  }

  // تحويل بيانات المستخدم إلى JSON لحفظه على الجهاز
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'token': token,
    };
  }
}