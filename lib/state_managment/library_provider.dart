import 'package:flutter/foundation.dart';
import '../models/book.dart';
import '../services/reader_service.dart';

class LibraryProvider extends ChangeNotifier {
  final _readerService = ReaderService();

  List<Book> books = [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      books = await _readerService.library();
    } catch (e) {
      errorMessage = 'Could not load your library.';
    }
    isLoading = false;
    notifyListeners();
  }

  bool owns(String slug) => books.any((b) => b.slug == slug);
}
