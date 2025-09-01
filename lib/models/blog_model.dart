class BlogModel {
  final String? blogId;
  final String? authorId;
  final String authorName;
  final String title;
  final String category;
  final int createdAt;
  final int negativeCreatedAt;
  final String content;

  BlogModel({
    this.blogId,
    required this.authorId,
    required this.authorName,
    required this.title,
    required this.category,
    required this.createdAt,
    required this.negativeCreatedAt,
    required this.content,
  });

  factory BlogModel.fromSnapshot(String blogId, Map<dynamic, dynamic> map) {
    return BlogModel(
      blogId: blogId,
      authorId: map['authorId'] ?? "",
      authorName: map['authorName'] ?? "",
      title: map['title'] ?? "",
      category: map['category'] ?? "",
      createdAt: map['createdAt'] ?? "",
      negativeCreatedAt: map['createdAt'] ?? "",
      content: map['content'] ?? "",
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'title': title,
      'category': category,
      'createdAt': createdAt,
      'negativeCreatedAt': negativeCreatedAt,
      'content': content,
    };
  }
}
