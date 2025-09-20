import 'address.dart';
import 'company.dart';
import 'post.dart';

class User {
  final int id;
  final String name;
  final String username;
  final String email;
  final Address? address;
  final String phone;
  final String website;
  final Company? company;
  final List<Post>? posts;

  User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    this.address,
    required this.phone,
    required this.website,
    this.company,
    this.posts,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      address: json['address'] != null ? Address.fromJson(json['address']) : null,
      phone: json['phone'] ?? '',
      website: json['website'] ?? '',
      company: json['company'] != null ? Company.fromJson(json['company']) : null,
      posts: json['posts'] != null ? (json['posts'] as List).map((post) => Post.fromJson(post)).toList() : null,
    );
  }
}
