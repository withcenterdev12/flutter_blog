class CommentModel {
  final String? commentId;
  final String? authorId;
  final String authorName;
  final String content;
  final int createdAt;

  CommentModel({
    this.commentId,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.createdAt,
  });

  factory CommentModel.fromSnapshot(
      String commentId, Map<dynamic, dynamic> map) {
    return CommentModel(
      commentId: commentId,
      authorId: map['authorId'] ?? "",
      authorName: map['authorName'] ?? "",
      createdAt: map['createdAt'] ?? "",
      content: map['content'] ?? "",
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'content': content,
      'createdAt': createdAt,
    };
  }
}
