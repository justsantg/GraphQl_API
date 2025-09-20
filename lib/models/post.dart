import 'user.dart';
import 'comment.dart';

class Post {
  final int id;
  final String title;
  final String body;
  final User? user;
  final List<Comment>? comments;

  Post({
    required this.id,
    required this.title,
    required this.body,
    this.user,
    this.comments,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      comments: json['comments'] != null
          ? (json['comments'] as List).map((comment) => Comment.fromJson(comment)).toList()
          : null,
    );
  }
}