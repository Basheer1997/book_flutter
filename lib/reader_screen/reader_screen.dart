import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import '../../core/api_exception.dart';
import '../../models/reader_models.dart';
import '../../services/ai_service.dart';
import '../../services/reader_service.dart';
import '../../services/share_service.dart';
import '../../widgets/state_widgets.dart';

class ReaderScreen extends StatefulWidget {
  final String bookSlug;
  final List<TocItem> toc;
  final String? initialUnitId;

  const ReaderScreen({
    super.key,
    required this.bookSlug,
    required this.toc,
    this.initialUnitId,
  });

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final _readerService = ReaderService();
  final _aiService = AiService();
  final _shareService = ShareService();

  UnitContent? _unit;
  bool _loading = true;
  String? _error;
  late String _currentUnitId;

  @override
  void initState() {
    super.initState();
    _currentUnitId = widget.initialUnitId ?? widget.toc.first.unitId;
    _loadUnit(_currentUnitId);
  }

  Future<void> _loadUnit(String unitId) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final unit = await _readerService.readUnit(widget.bookSlug, unitId);
      _unit = unit;
      _currentUnitId = unitId;
      // Fire-and-forget progress update; don't block reading on it.
      _readerService
          .updateProgress(widget.bookSlug, currentUnitId: unitId)
          .catchError((_) {});
    } on ApiException catch (e) {
      _error = e.isRateLimited
          ? 'Slow down a little — too many chapters requested at once.'
          : e.displayMessage;
    } catch (_) {
      _error = 'Could not load this chapter.';
    }
    if (mounted) setState(() => _loading = false);
  }

  void _goTo(String? unitId) {
    if (unitId == null) return;
    _loadUnit(unitId);
  }

  void _openAiMenu() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.summarize_outlined),
              title: const Text('Summarize this chapter'),
              onTap: () {
                Navigator.pop(context);
                _runAi(() => _aiService.summarizeUnit(widget.bookSlug, _currentUnitId), 'Summary');
              },
            ),
            ListTile(
              leading: const Icon(Icons.bolt_outlined),
              title: const Text('TL;DR'),
              onTap: () {
                Navigator.pop(context);
                _runAi(() => _aiService.tldrUnit(widget.bookSlug, _currentUnitId), 'TL;DR');
              },
            ),
            ListTile(
              leading: const Icon(Icons.translate_outlined),
              title: const Text('Translate to Arabic'),
              onTap: () {
                Navigator.pop(context);
                _runAi(
                  () => _aiService.translateUnit(widget.bookSlug, _currentUnitId, targetLanguage: 'ar'),
                  'Translation',
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.psychology_outlined),
              title: const Text('Explain this chapter'),
              onTap: () {
                Navigator.pop(context);
                _runAi(() => _aiService.explainUnit(widget.bookSlug, _currentUnitId), 'Explanation');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _runAi(Future<AiResult> Function() call, String title) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => FutureBuilder<AiResult>(
        future: call(),
        builder: (context, snapshot) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20, right: 20, top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
                else if (snapshot.hasError)
                  Text(
                    snapshot.error is ApiException
                        ? (snapshot.error as ApiException).displayMessage
                        : 'Something went wrong.',
                    style: const TextStyle(color: Colors.red),
                  )
                else
                  Text(snapshot.data?.text ?? ''),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _shareQuote(String selectedText) async {
    if (selectedText.trim().isEmpty) return;
    try {
      final asset = await _shareService.createQuoteCard(
        widget.bookSlug,
        quoteText: selectedText,
        unitId: _currentUnitId,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Quote card created: ${asset.imageUrl}')),
      );
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_unit?.title ?? 'Reading'),
        actions: [
          IconButton(icon: const Icon(Icons.auto_awesome), onPressed: _openAiMenu, tooltip: 'AI tools'),
        ],
      ),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: () => _loadUnit(_currentUnitId))
              : _buildReader(),
      bottomNavigationBar: _unit == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _unit!.previousUnitId == null ? null : () => _goTo(_unit!.previousUnitId),
                        icon: const Icon(Icons.chevron_left),
                        label: const Text('Previous'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _unit!.nextUnitId == null ? null : () => _goTo(_unit!.nextUnitId),
                        icon: const Icon(Icons.chevron_right),
                        label: const Text('Next'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildReader() {
    return SelectionArea(
      onSelectionChanged: (selection) {},
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Html(data: _unit!.htmlContent),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => _showQuotePicker(),
              icon: const Icon(Icons.format_quote),
              label: const Text('Create a quote card'),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuotePicker() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Share a quote'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'Paste or type the quote text...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _shareQuote(controller.text);
            },
            child: const Text('Create card'),
          ),
        ],
      ),
    );
  }
}
