class Book {
  final int id;
  final String title;
  final String author;
  final String description;
  final String slug;
  final String? coverUrl;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.slug,
    this.coverUrl,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      title: json['title'],
      author: json['author'] ?? 'Unknown',
      description: json['description'] ?? '',
      slug: json['slug'],
      coverUrl: json['cover_url'],
    );
  }
}