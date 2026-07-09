import '../core/api_client.dart';
import '../models/book.dart';

class BookService {
  final ApiClient _apiClient = ApiClient();

  Future<List<Book>> getBooks() async {
    final response = await _apiClient.get('/books');
    // هنا يتم تحويل البيانات القادمة إلى لستة كتب
    return [];
  }
}