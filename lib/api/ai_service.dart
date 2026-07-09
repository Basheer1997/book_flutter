import 'package:book_app/config/api_config.dart';
import 'package:book_app/core/api_client.dart';

/// A single AI generation result. The API's exact field names for
/// generated content vary a bit by action, so we normalize to [text].
class AiResult {
  final String text;
  final String? language; // relevant for translate
  final DateTime? createdAt;

  AiResult({required this.text, this.language, this.createdAt});

  factory AiResult.fromJson(Map<String, dynamic> json) {
    return AiResult(
      text: json['result'] as String? ??
          json['text'] as String? ??
          json['content'] as String? ??
          '',
      language: json['language'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}

class AiHistoryEntry {
  final String id;
  final String action; // summarize | tldr | translate | explain | social-post
  final String bookTitle;
  final String preview;
  final DateTime createdAt;

  AiHistoryEntry({
    required this.id,
    required this.action,
    required this.bookTitle,
    required this.preview,
    required this.createdAt,
  });

  factory AiHistoryEntry.fromJson(Map<String, dynamic> json) {
    return AiHistoryEntry(
      id: json['id'].toString(),
      action: json['action'] as String? ?? json['type'] as String? ?? '',
      bookTitle: json['book']?['title'] as String? ?? json['book_title'] as String? ?? '',
      preview: json['preview'] as String? ?? json['result'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

/// All AI endpoints are throttled server-side (throttle:ai_limiter),
/// so callers should surface 429s gracefully (see ApiException.isRateLimited).
class AiService {
  final _api = ApiClient.instance;

  Future<AiResult> summarizeUnit(String slug, String unit) async {
    final response = await _api.post(ApiConfig.aiSummarizeUnit(slug, unit));
    return AiResult.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AiResult> tldrUnit(String slug, String unit) async {
    final response = await _api.post(ApiConfig.aiTldrUnit(slug, unit));
    return AiResult.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AiResult> translateUnit(String slug, String unit, {required String targetLanguage}) async {
    final response = await _api.post(
      ApiConfig.aiTranslateUnit(slug, unit),
      data: {'target_language': targetLanguage},
    );
    return AiResult.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AiResult> explainUnit(String slug, String unit, {String? question}) async {
    final response = await _api.post(
      ApiConfig.aiExplainUnit(slug, unit),
      data: question != null ? {'question': question} : null,
    );
    return AiResult.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AiResult> summarizeBook(String slug) async {
    final response = await _api.post(ApiConfig.aiSummarizeBook(slug));
    return AiResult.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AiResult> generateSocialPost(String slug, {String? platform}) async {
    final response = await _api.post(
      ApiConfig.aiSocialPost(slug),
      data: platform != null ? {'platform': platform} : null,
    );
    return AiResult.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<AiHistoryEntry>> history() async {
    final response = await _api.get(ApiConfig.aiHistory);
    final data = response.data;
    final list = (data is Map ? data['data'] : data) as List? ?? [];
    return list.map((e) => AiHistoryEntry.fromJson(e as Map<String, dynamic>)).toList();
  }
}
