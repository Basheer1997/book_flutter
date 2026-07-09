class BookUnit {
  final int id;
  final Book book;
  final String title;
  final String content;
  final int sortOrder;
  final bool isPreview;

  BookUnit({
    required this.id,
    required this.book,
    required this.title,
    required this.content,
    required this.sortOrder,
    this.isPreview = false,
  });

  factory BookUnit.fromJson(Map<String, dynamic> json) {
    return BookUnit(
      id: json['id'],
      book: json['book'],
      title: json['title'],
      content: json['content'] ?? '',
      sortOrder: json['sort_order'] ?? 0,
      isPreview: json['is_preview'] ?? false,
    );
  }
}