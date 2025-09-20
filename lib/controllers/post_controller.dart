// lib/controllers/post_controller.dart
import 'package:get/get.dart';
import 'package:app_graphql/models/post.dart';
import 'package:app_graphql/services/post_service.dart';

class PostController extends GetxController {
  final PostService _postService = PostService();

  final RxList<Post> allPosts = <Post>[].obs;
  final RxList<Post> userPosts = <Post>[].obs;
  final Rx<Post?> selectedPost = Rx<Post?>(null);
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  Future<void> fetchAllPosts() async {
    isLoading.value = true;
    error.value = '';

    try {
      final result = await _postService.getAllPosts();
      allPosts.value = result;
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      error.value = e.toString();
    }
  }

  Future<void> fetchPostsByUser(int userId) async {
    isLoading.value = true;
    error.value = '';

    try {
      final result = await _postService.getPostsByUser(userId);
      userPosts.value = result;
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      error.value = e.toString();
    }
  }

  Future<void> fetchPostDetail(int postId) async {
    isLoading.value = true;
    error.value = '';

    try {
      final result = await _postService.getPostDetail(postId);
      selectedPost.value = result;
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      error.value = e.toString();
    }
  }

  void clearUserPosts() {
    userPosts.clear();
  }

  void clearAll() {
    allPosts.clear();
    userPosts.clear();
    selectedPost.value = null;
    error.value = '';
  }
}