import '../config/api_config.dart';
import '../core/api_client.dart';
import '../models/book.dart';
import '../models/reader_models.dart';

class ReaderService {
  final _api = ApiClient.instance;

  /// The signed-in reader's owned/entitled books.
  Future<List<Book>> library() async {
    final response = await _api.get(ApiConfig.library);
    final data = response.data;
    final list = (data is Map ? data['data'] : data) as List? ?? [];
    return list.map((e) => Book.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<TocItem>> tableOfContents(String slug) async {
    final response = await _api.get(ApiConfig.toc(slug));
    final data = response.data;
    final list = (data is Map ? data['data'] : data) as List? ?? [];
    return list.map((e) => TocItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ReadingProgress> getProgress(String slug) async {
    final response = await _api.get(ApiConfig.progress(slug));
    final data = response.data as Map<String, dynamic>;
    return ReadingProgress.fromJson(data['data'] as Map<String, dynamic>? ?? data);
  }

  Future<void> updateProgress(
    String slug, {
    required String currentUnitId,
    double? percentComplete,
  }) async {
    await _api.post(ApiConfig.progress(slug), data: {
      'current_unit_id': currentUnitId,
      if (percentComplete != null) 'percent_complete': percentComplete,
    });
  }

  /// Rate-limited endpoint (throttle:content) — the actual chapter content.
  /// Requires the reader to own an entitlement, or the unit to fall within
  /// the free preview window enforced server-side.
  Future<UnitContent> readUnit(String slug, String unitId) async {
    final response = await _api.get(ApiConfig.readUnit(slug, unitId));
    final data = response.data as Map<String, dynamic>;
    return UnitContent.fromJson(data['data'] as Map<String, dynamic>? ?? data);
  }
}
