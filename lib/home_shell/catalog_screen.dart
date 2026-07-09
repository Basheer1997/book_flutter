import 'package:flutter/material.dart';
import '../../models/book.dart';
import '../../models/category.dart';
import '../../services/book_service.dart';
import '../../widgets/book_card.dart';
import '../../widgets/state_widgets.dart';
import '../book_detail_screan/book_detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _bookService = BookService();
  final _searchController = TextEditingController();

  List<Book> _featured = [];
  List<Category> _categories = [];
  List<Book> _books = [];
  String? _selectedCategory;
  int _page = 1;
  bool _hasMore = true;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _bookService.featured(),
        _bookService.categories(),
        _bookService.index(page: 1, categorySlug: _selectedCategory),
      ]);
      _featured = results[0] as List<Book>;
      _categories = results[1] as List<Category>;
      final paginated = results[2] as PaginatedBooks;
      _books = paginated.books;
      _page = paginated.currentPage;
      _hasMore = paginated.hasMore;
    } catch (e) {
      _error = 'Could not load the catalog. Pull down to retry.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final paginated = await _bookService.index(
        page: _page + 1,
        categorySlug: _selectedCategory,
        search: _searchController.text.trim(),
      );
      _books.addAll(paginated.books);
      _page = paginated.currentPage;
      _hasMore = paginated.hasMore;
    } catch (_) {
      // Silently ignore pagination errors; user can scroll to retry.
    }
    if (mounted) setState(() => _loadingMore = false);
  }

  Future<void> _search(String query) async {
    setState(() => _loading = true);
    try {
      final paginated = await _bookService.index(
        page: 1,
        search: query.trim(),
        categorySlug: _selectedCategory,
      );
      _books = paginated.books;
      _page = paginated.currentPage;
      _hasMore = paginated.hasMore;
    } catch (_) {
      _error = 'Search failed. Try again.';
    }
    if (mounted) setState(() => _loading = false);
  }

  void _selectCategory(String? slug) {
    setState(() => _selectedCategory = slug);
    _search(_searchController.text);
  }

  void _openBook(Book book) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BookDetailScreen(slug: book.slug)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _loadAll)
              : RefreshIndicator(
                  onRefresh: _loadAll,
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (n) {
                      if (n.metrics.pixels > n.metrics.maxScrollExtent - 200) {
                        _loadMore();
                      }
                      return false;
                    },
                    child: ListView(
                      padding: const EdgeInsets.only(bottom: 24),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search books, authors...',
                              prefixIcon: const Icon(Icons.search),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              filled: true,
                            ),
                            onSubmitted: _search,
                          ),
                        ),
                        if (_categories.isNotEmpty) _buildCategoryChips(),
                        if (_featured.isNotEmpty) ...[
                          _sectionTitle('Featured'),
                          SizedBox(
                            height: 220,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: _featured.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 12),
                              itemBuilder: (_, i) => SizedBox(
                                width: 130,
                                child: BookCard(book: _featured[i], onTap: () => _openBook(_featured[i])),
                              ),
                            ),
                          ),
                        ],
                        _sectionTitle('All Books'),
                        _books.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(24),
                                child: EmptyView(message: 'No books found.'),
                              )
                            : GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: 0.55,
                                ),
                                itemCount: _books.length,
                                itemBuilder: (_, i) => BookCard(book: _books[i], onTap: () => _openBook(_books[i])),
                              ),
                        if (_loadingMore)
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All'),
              selected: _selectedCategory == null,
              onSelected: (_) => _selectCategory(null),
            ),
          ),
          ..._categories.map(
            (c) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(c.name),
                selected: _selectedCategory == c.slug,
                onSelected: (_) => _selectCategory(c.slug),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}
