class ShareAsset {
  final int? id;
  final String title;
  final String content;
  final String? url;

  ShareAsset({
    this.id,
    required this.title,
    required this.content,
    this.url,
  });

  // تحويل من JSON إذا كانت البيانات قادمة من الـ API لبوستات السوشيال ميديا
  factory ShareAsset.fromJson(Map<String, dynamic> json) {
    return ShareAsset(
      id: json['id'],
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      url: json['url'],
    );
  }

  // تحويل إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'url': url,
    };
  }
}