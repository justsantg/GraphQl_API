// lib/screens/post_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:app_graphql/models/post.dart';
import 'package:app_graphql/widgets/comment_card.dart';

class PostDetailScreen extends StatelessWidget {
  final Post post;

  const PostDetailScreen({super.key, required this.post});

  void _copyLink(BuildContext context) {
    // Ajusta la url base si tienes una real
    final url = 'https://example.com/posts/${post.id}';
    Clipboard.setData(ClipboardData(text: url)).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enlace copiado al portapapeles')));
    }).catchError((_) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo copiar el enlace')));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final cardColor = theme.cardColor;

    return Scaffold(
      appBar: AppBar(
        title: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.6),
          child: Text(
            'Detalles del Post',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Copiar enlace',
            icon: const Icon(Icons.copy),
            onPressed: () => _copyLink(context),
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Título
                    Text(
                      post.title,
                      style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),

                    // Cuerpo del post
                    Text(
                      post.body,
                      style: textTheme.bodyLarge?.copyWith(height: 1.6),
                    ),
                    const SizedBox(height: 20),

                    // Autor (si existe)
                    if (post.user != null) ...[
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: theme.colorScheme.primary.withOpacity(0.12),
                          child: Text(
                            (post.user!.name.isNotEmpty ? post.user!.name[0].toUpperCase() : '?'),
                            style: TextStyle(color: theme.colorScheme.onPrimary),
                          ),
                        ),
                        title: Text(post.user!.name, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                        subtitle: Text(post.user!.email, style: textTheme.bodySmall),
                        trailing: IconButton(
                          tooltip: 'Copiar email',
                          icon: const Icon(Icons.copy, size: 20),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: post.user!.email)).then((_) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email copiado')));
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Sección comentarios header (si hay comentarios)
                    if (post.comments != null && post.comments!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                        child: Text('Comentarios', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                  ],
                ),
              ),
            ),

            // Lista de comentarios como SliverList (si hay)
            if (post.comments != null && post.comments!.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final comment = post.comments![index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Material(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(12),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: CommentCard(comment: comment),
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: post.comments!.length,
                  ),
                ),
              )
            else
              // Si no hay comentarios, darle algo de espacio final para que el scroll no quede raro
              SliverToBoxAdapter(child: const SizedBox(height: 24)),

            // Espacio inferior para evitar que el último elemento quede pegado al borde
            SliverToBoxAdapter(child: const SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}