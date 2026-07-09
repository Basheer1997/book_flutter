import '../core/api_client.dart';

class AiService {
  final ApiClient _apiClient = ApiClient();

  Future<dynamic> summarizeUnit(String bookSlug, int unitId) async {
    final response = await _apiClient.post('/ai/books/$bookSlug/units/$unitId/summarize', {});
    return response.body;
  }
}