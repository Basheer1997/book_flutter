import 'package:flutter/material.dart';
import '../../core/api_exception.dart';
import 'package:book_app/core/api_exception.dart';
import 'package:book_app/models/book.dart';
import 'package:book_app/models/reader_models.dart';
import 'package:book_app/services/ai_service.dart';
import 'package:book_app/services/book_service.dart';
import 'package:book_app/widgets/state_widgets.dart';

class BookDetailScreen extends StatefulWidget {
  final String slug;
  const BookDetailScreen({super.key, required this.slug});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final _bookService = BookService();
  final _readerService = ReaderService();
  final _paymentService = PaymentService();
  final _aiService = AiService();
  final _shareService = ShareService();

  Book? _book;
  List<TocItem> _toc = [];
  bool _loading = true;
  bool _purchasing = false;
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
      final book = await _bookService.show(widget.slug);
      List<TocItem> toc = [];
      try {
        toc = await _readerService.tableOfContents(widget.slug);
      } catch (_) {
        // TOC requires auth; ignore if the user browses signed out.
      }
      _book = book;
      _toc = toc;
    } catch (e) {
      _error = 'Could not load this book.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _purchase() async {
    setState(() => _purchasing = true);
    try {
      final intent = await _paymentService.createPaymentIntent(widget.slug);
      // In production, hand `intent.clientSecret` to a payment SDK
      // (e.g. flutter_stripe's payment sheet) to collect card details,
      // then call confirmPayment with the resulting payment_intent_id.
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment sheet would open here for order ${intent.orderId}.')),
      );
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
      }
    } finally {
      if (mounted) setState(() => _purchasing = false);
    }
  }

  Future<void> _summarizeBook() async {
    _showAiSheet(future: _aiService.summarizeBook(widget.slug), title: 'Book Summary');
  }

  Future<void> _generateSocialPost() async {
    _showAiSheet(future: _aiService.generateSocialPost(widget.slug), title: 'Social Post');
  }

  void _showAiSheet({required Future<AiResult> future, required String title}) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => FutureBuilder<AiResult>(
        future: future,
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
                        : 'Something went wrong generating this.',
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

  Future<void> _shareSocialCard() async {
    try {
      final asset = await _shareService.createSocialCard(widget.slug);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Share card ready: ${asset.imageUrl}')),
      );
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(icon: const Icon(Icons.ios_share), onPressed: _shareSocialCard, tooltip: 'Share'),
        ],
      ),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    final book = _book!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: book.coverUrl != null
                ? Image.network(book.coverUrl!, height: 220, fit: BoxFit.cover)
                : Container(
                    height: 220, width: 150,
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: const Icon(Icons.menu_book, size: 48),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Text(book.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        if (book.vendorName != null)
          Text('by ${book.vendorName}', style: TextStyle(color: Colors.grey.shade600)),
        const SizedBox(height: 8),
        Row(
          children: [
            Chip(label: Text(book.formattedPrice)),
            if (book.category != null) ...[
              const SizedBox(width: 8),
              Chip(label: Text(book.category!.name)),
            ],
            if (book.owned) ...[
              const SizedBox(width: 8),
              const Chip(label: Text('Owned'), avatar: Icon(Icons.check, size: 16)),
            ],
          ],
        ),
        const SizedBox(height: 16),
        if (book.description != null) Text(book.description!),
        const SizedBox(height: 24),
        if (!book.owned && !book.isFree)
          FilledButton.icon(
            onPressed: _purchasing ? null : _purchase,
            icon: _purchasing
                ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.shopping_cart_outlined),
            label: Text('Buy for ${book.formattedPrice}'),
          )
        else
          FilledButton.icon(
            onPressed: _toc.isEmpty
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ReaderScreen(bookSlug: book.slug, toc: _toc),
                      ),
                    ),
            icon: const Icon(Icons.menu_book),
            label: const Text('Start Reading'),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _summarizeBook,
                icon: const Icon(Icons.auto_awesome_outlined),
                label: const Text('AI Summary'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _generateSocialPost,
                icon: const Icon(Icons.campaign_outlined),
                label: const Text('Social Post'),
              ),
            ),
          ],
        ),
        if (_toc.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text('Table of Contents', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._toc.map((item) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(item.locked ? Icons.lock_outline : Icons.article_outlined),
                title: Text(item.title),
                onTap: item.locked
                    ? () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Purchase this book to unlock this chapter.')),
                        )
                    : () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(
                              bookSlug: book.slug,
                              toc: _toc,
                              initialUnitId: item.unitId,
                            ),
                          ),
                        ),
              )),
        ],
      ],
    );
  }
}
