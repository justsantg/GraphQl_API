import 'post.dart';

class Comment {
  final int id;
  final String name;
  final String email;
  final String body;
  final Post? post;

  Comment({
    required this.id,
    required this.name,
    required this.email,
    required this.body,
    this.post,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      body: json['body'] ?? '',
      post: json['post'] != null ? Post.fromJson(json['post']) : null,
    );
  }
}