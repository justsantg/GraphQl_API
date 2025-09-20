// lib/services/post_service.dart
import 'package:app_graphql/config/graphql_config.dart';
import 'package:app_graphql/models/post.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

class PostService {
  GraphQLClient get _client => GraphQLConfig.client;

  static const String getPostsByUserQuery = r'''
    query GetPostsByUser($userId: Int!) {
      posts(userId: $userId) {
        id
        title
        body
        user {
          id
          name
          email
        }
        comments(first: 10) {
          id
          name
          email
          body
        }
      }
    }
  ''';

  static const String getAllPostsQuery = r'''
    query {
      posts {
        id
        title
        body
        user {
          id
          name
          email
        }
        comments(first: 10) {
          id
          name
          email
          body
        }
      }
    }
  ''';

  Future<List<Post>> getPostsByUser(int userId) async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(getPostsByUserQuery),
        variables: {'userId': userId},
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final QueryResult result = await _client.query(options);

      if (result.hasException) {
        throw Exception(result.exception.toString());
      }

      final List<dynamic> postsData = result.data?['posts'] ?? [];
      return postsData.map((postData) => Post.fromJson(postData)).toList();
    } catch (e) {
      throw Exception('Error fetching user posts: $e');
    }
  }

  Future<List<Post>> getAllPosts() async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(getAllPostsQuery),
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final QueryResult result = await _client.query(options);

      if (result.hasException) {
        throw Exception(result.exception.toString());
      }

      final List<dynamic> postsData = result.data?['posts'] ?? [];
      return postsData.map((postData) => Post.fromJson(postData)).toList();
    } catch (e) {
      throw Exception('Error fetching all posts: $e');
    }
  }

  static const String _getAllPostsQuery = r'''
    query {
      posts {
        id
        title
        body
        user {
          id
          name
          email
        }
        userId
        comments(first: 10) {
          id
          name
          email
          body
        }
      }
    }
  ''';

  static const String _getPostByIdQuery = r'''
    query GetPostById($postId: Int!) {
      post(id: $postId) {
        id
        title
        body
        user {
          id
          name
          email
        }
        userId
        comments(first: 10) {
          id
          name
          email
          body
        }
      }
    }
  ''';

  Future<Post> getPostDetail(int postId) async {
    try {
      // 1) Intentamos post(id: ...)
      final QueryOptions byIdOptions = QueryOptions(
        document: gql(_getPostByIdQuery),
        variables: {'postId': postId},
        fetchPolicy: FetchPolicy.networkOnly,
      );
      final QueryResult byIdResult = await _client.query(byIdOptions);
      print('getPostDetail - byId result.data: ${byIdResult.data}');
      if (!byIdResult.hasException && byIdResult.data != null && byIdResult.data!['post'] != null) {
        final postData = byIdResult.data!['post'];
        return Post.fromJson(Map<String, dynamic>.from(postData));
      }
      if (byIdResult.hasException) {
        print('getPostDetail - byId exception: ${byIdResult.exception.toString()}');
      }

      // 2) Fallback: traer todos y buscar por id
      final QueryOptions allOptions = QueryOptions(
        document: gql(_getAllPostsQuery),
        fetchPolicy: FetchPolicy.networkOnly,
      );
      final QueryResult allResult = await _client.query(allOptions);
      print('getPostDetail - all posts data: ${allResult.data}');
      if (allResult.hasException) {
        print('getPostDetail - all exception: ${allResult.exception.toString()}');
      }

      final List<dynamic> postsData = allResult.data?['posts'] ?? [];
      final found = postsData.firstWhere(
            (p) => p != null && p['id']?.toString() == postId.toString(),
        orElse: () => null,
      );

      if (found == null) {
        throw Exception('Post not found');
      }

      return Post.fromJson(Map<String, dynamic>.from(found));
    } catch (e) {
      print('getPostDetail - catch error: $e');
      throw Exception('Error fetching post detail: $e');
    }
  }
}
