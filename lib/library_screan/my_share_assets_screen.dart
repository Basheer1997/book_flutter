import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/share_asset.dart';
import '../../services/share_service.dart';
import '../../widgets/state_widgets.dart';

class MyShareAssetsScreen extends StatefulWidget {
  const MyShareAssetsScreen({super.key});

  @override
  State<MyShareAssetsScreen> createState() => _MyShareAssetsScreenState();
}

class _MyShareAssetsScreenState extends State<MyShareAssetsScreen> {
  final _shareService = ShareService();
  List<ShareAsset> _assets = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _assets = await _shareService.myAssets();
    } catch (_) {
      _error = 'Could not load your share assets.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _delete(ShareAsset asset) async {
    try {
      await _shareService.destroy(asset.id);
      setState(() => _assets.removeWhere((a) => a.id == asset.id));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete this asset.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Share Assets')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const LoadingView()
            : _error != null
                ? ErrorView(message: _error!, onRetry: _load)
                : _assets.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 120),
                          EmptyView(message: 'No share cards yet.', icon: Icons.image_outlined),
                        ],
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.8,
                        ),
                        itemCount: _assets.length,
                        itemBuilder: (_, i) {
                          final asset = _assets[i];
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: Image.network(
                                    asset.imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined),
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.share_outlined, size: 20),
                                      onPressed: () => Share.share(asset.imageUrl),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, size: 20),
                                      onPressed: () => _delete(asset),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
