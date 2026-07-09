import '../config/api_config.dart';
import '../core/api_client.dart';
import '../models/book.dart';
import '../models/category.dart';

/// Simple pagination wrapper matching Laravel's default paginator shape:
/// { "data": [...], "meta": { "current_page": 1, "last_page": 5, ... } }
class PaginatedBooks {
  final List<Book> books;
  final int currentPage;
  final int lastPage;

  PaginatedBooks({
    required this.books,
    required this.currentPage,
    required this.lastPage,
  });

  bool get hasMore => currentPage < lastPage;
}

class BookService {
  final _api = ApiClient.instance;

  Future<PaginatedBooks> index({
    int page = 1,
    String? search,
    String? categorySlug,
  }) async {
    final response = await _api.get(ApiConfig.books, query: {
      'page': page,
      if (search != null && search.isNotEmpty) 'search': search,
      if (categorySlug != null) 'category': categorySlug,
    });
    final data = response.data as Map<String, dynamic>;
    final list = (data['data'] as List? ?? [])
        .map((e) => Book.fromJson(e as Map<String, dynamic>))
        .toList();
    final meta = data['meta'] as Map<String, dynamic>? ?? {};
    return PaginatedBooks(
      books: list,
      currentPage: meta['current_page'] as int? ?? page,
      lastPage: meta['last_page'] as int? ?? page,
    );
  }

  Future<List<Book>> featured() async {
    final response = await _api.get(ApiConfig.featuredBooks);
    final data = response.data;
    final list = (data is Map ? data['data'] : data) as List? ?? [];
    return list.map((e) => Book.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Book> show(String slug) async {
    final response = await _api.get(ApiConfig.bookBySlug(slug));
    final data = response.data as Map<String, dynamic>;
    return Book.fromJson(data['data'] as Map<String, dynamic>? ?? data);
  }

  /// Public preview content (works without auth, for teaser/free sample).
  Future<String> preview(String slug) async {
    final response = await _api.get(ApiConfig.bookPreview(slug));
    final data = response.data as Map<String, dynamic>;
    return data['content'] as String? ?? data['html'] as String? ?? '';
  }

  Future<List<Category>> categories() async {
    final response = await _api.get(ApiConfig.categories);
    final data = response.data;
    final list = (data is Map ? data['data'] : data) as List? ?? [];
    return list.map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
  }
}
