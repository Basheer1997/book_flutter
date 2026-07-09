import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/library_provider.dart';
import '../../widgets/book_card.dart';
import '../../widgets/state_widgets.dart';
import '../screans/home/book_detail_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<LibraryProvider>().load());
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('My Library')),
      body: RefreshIndicator(
        onRefresh: library.load,
        child: library.isLoading
            ? const LoadingView()
            : library.errorMessage != null
                ? ErrorView(message: library.errorMessage!, onRetry: library.load)
                : library.books.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 120),
                          EmptyView(message: 'No books yet. Purchases will show up here.', icon: Icons.collections_bookmark_outlined),
                        ],
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.55,
                        ),
                        itemCount: library.books.length,
                        itemBuilder: (_, i) {
                          final book = library.books[i];
                          return BookCard(
                            book: book,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => BookDetailScreen(slug: book.slug)),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
