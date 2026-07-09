import '../config/api_config.dart';
import '../core/api_client.dart';
import '../models/share_asset.dart';

class ShareService {
  final _api = ApiClient.instance;

  Future<ShareAsset> createQuoteCard(
    String slug, {
    required String quoteText,
    String? unitId,
  }) async {
    final response = await _api.post(ApiConfig.shareQuote(slug), data: {
      'quote': quoteText,
      if (unitId != null) 'unit_id': unitId,
    });
    final data = response.data as Map<String, dynamic>;
    return ShareAsset.fromJson(data['data'] as Map<String, dynamic>? ?? data);
  }

  Future<ShareAsset> createSocialCard(String slug, {String? caption}) async {
    final response = await _api.post(ApiConfig.shareSocial(slug), data: {
      if (caption != null) 'caption': caption,
    });
    final data = response.data as Map<String, dynamic>;
    return ShareAsset.fromJson(data['data'] as Map<String, dynamic>? ?? data);
  }

  Future<List<ShareAsset>> myAssets() async {
    final response = await _api.get(ApiConfig.myShareAssets);
    final data = response.data;
    final list = (data is Map ? data['data'] : data) as List? ?? [];
    return list.map((e) => ShareAsset.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> destroy(String shareAssetId) async {
    await _api.delete(ApiConfig.deleteShareAsset(shareAssetId));
  }
}
