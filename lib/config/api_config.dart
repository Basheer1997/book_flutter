class ApiConfig {
  // إذا كنت تستخدم محاكي أندرويد استخدم 10.0.2.2، وإذا كنت تستخدم جهاز حقيقي استخدم الآيبي الخاص بجهازك
  static const String baseUrl = 'http://192.168.1.100:8000/api'; 
  
  // روابط الـ AI التي قمنا بإنشائها في الـ Laravel Routes
  static const String summarizeEndpoint = '/books';
  static const String loginEndpoint = '/login';
  
  static const String loginUrl = '$baseUrl$loginEndpoint';
  static const String home = '/home';

  static const String purchases = '/purchases';

  static const String userProfile = '/auth/user';

  static const String userUpdateProfile = '/auth/profile';
}