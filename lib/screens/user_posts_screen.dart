// lib/screens/user_posts_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_graphql/controllers/post_controller.dart';
import 'package:app_graphql/models/user.dart';
import 'package:app_graphql/models/post.dart';
import 'package:app_graphql/screens/post_detail_screen.dart';
import 'package:app_graphql/widgets/post_card.dart';

class UserPostsScreen extends StatefulWidget {
  final User user;

  const UserPostsScreen({super.key, required this.user});

  @override
  State<UserPostsScreen> createState() => _UserPostsScreenState();
}

class _UserPostsScreenState extends State<UserPostsScreen> {
  final PostController postController = Get.find<PostController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      postController.fetchPostsByUser(widget.user.id);
    });
  }

  @override
  void dispose() {
    postController.clearUserPosts();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;

    return Scaffold(
      appBar: AppBar(
        title: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.65),
          child: Text(
            'Posts de ${widget.user.name}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        elevation: 2,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: theme.colorScheme.secondary,
          onRefresh: () => postController.fetchPostsByUser(widget.user.id),
          child: Obx(() {
            if (postController.isLoading.value) {
              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: theme.colorScheme.primary),
                          const SizedBox(height: 12),
                          Text('Cargando posts...', style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            } else if (postController.error.value.isNotEmpty) {
              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
                          const SizedBox(height: 12),
                          Text('Error', style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.error)),
                          const SizedBox(height: 8),
                          Text(postController.error.value, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 120, maxWidth: 220, minHeight: 44),
                            child: ElevatedButton.icon(
                              onPressed: () => postController.fetchPostsByUser(widget.user.id),
                              icon: const Icon(Icons.refresh),
                              label: const FittedBox(child: Text('Reintentar')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            } else if (postController.userPosts.isEmpty) {
              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.article_outlined, size: 64, color: theme.disabledColor),
                          const SizedBox(height: 12),
                          Text('No hay posts disponibles', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 8),
                          Text('Tira hacia abajo para refrescar', style: theme.textTheme.bodySmall),
                          const SizedBox(height: 16),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 120, maxWidth: 220, minHeight: 44),
                            child: ElevatedButton.icon(
                              onPressed: () => postController.fetchPostsByUser(widget.user.id),
                              icon: const Icon(Icons.refresh),
                              label: const FittedBox(child: Text('Refrescar')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            } else {
              final posts = postController.userPosts;
              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final Post post = posts[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: _wrapPostCard(context, post, cardColor),
                          );
                        },
                        childCount: posts.length,
                      ),
                    ),
                  ),
                  SliverPadding(padding: const EdgeInsets.only(bottom: 16), sliver: SliverToBoxAdapter(child: const SizedBox.shrink())),
                ],
              );
            }
          }),
        ),
      ),
    );
  }

  Widget _wrapPostCard(BuildContext context, Post post, Color? cardColor) {
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => Get.to(() => PostDetailScreen(post: post)),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: PostCard(
              post: post,
              onTap: () => Get.to(() => PostDetailScreen(post: post)),
            ),
          ),
        ),
      ),
    );
  }
}