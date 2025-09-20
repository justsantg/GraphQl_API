// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_graphql/controllers/user_controller.dart';
import 'package:app_graphql/screens/user_detail_screen.dart';
import 'package:app_graphql/widgets/user_card.dart';

class HomeScreen extends StatelessWidget {
  final UserController userController = Get.find<UserController>();

  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('GraphQL Users'),
        elevation: 2,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => userController.fetchUsers(),
            tooltip: 'Refresh users',
          ),
        ],
      ),
      // RefreshIndicator funciona con CustomScrollView
      body: RefreshIndicator(
        color: theme.colorScheme.secondary,
        onRefresh: () => userController.fetchUsers(),
        child: Obx(() {
          if (userController.isLoading.value) {
            return _buildLoadingState(context);
          } else if (userController.error.value.isNotEmpty) {
            return _buildErrorState(context);
          } else if (userController.users.isEmpty) {
            return _buildEmptyState(context);
          } else {
            return _buildUserList(context, cardColor);
          }
        }),
      ),
    );
  }

  // Loading: ocupa el espacio disponible evitando overflows
  Widget _buildLoadingState(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text('Loading users...', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Error: contenido centrado con botón adaptativo
  Widget _buildErrorState(BuildContext context) {
    final theme = Theme.of(context);
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
              const SizedBox(height: 16),
              Text('Error', style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.error)),
              const SizedBox(height: 8),
              Text(
                userController.error.value,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onBackground.withOpacity(0.8)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 120, maxWidth: 220, minHeight: 44),
                child: ElevatedButton.icon(
                  onPressed: () => userController.fetchUsers(),
                  icon: const Icon(Icons.refresh),
                  label: const FittedBox(child: Text('Try Again')),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  // Empty: instrucción clara para el usuario
  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.people_outline, size: 64, color: theme.disabledColor),
              const SizedBox(height: 16),
              Text('No users available', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('Pull down to refresh or tap the button below',
                  textAlign: TextAlign.center, style: theme.textTheme.bodySmall?.copyWith(color: theme.disabledColor)),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 120, maxWidth: 220, minHeight: 44),
                child: ElevatedButton.icon(
                  onPressed: () => userController.fetchUsers(),
                  icon: const Icon(Icons.refresh),
                  label: const FittedBox(child: Text('Refresh')),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  // Lista de usuarios: SliverList para buen comportamiento y performance
  Widget _buildUserList(BuildContext context, Color? cardColor) {
    final users = userController.users;
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final user = users[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: _wrapUserCard(context, user, cardColor),
                );
              },
              childCount: users.length,
            ),
          ),
        ),
        // Espacio inferior para que el último item no quede bajo la barra
        SliverPadding(padding: const EdgeInsets.only(bottom: 16), sliver: SliverToBoxAdapter(child: const SizedBox.shrink())),
      ],
    );
  }

  // Envuelve UserCard en un Material oscuro para evitar que se vea blanca si el widget interno usa color fijo.
  Widget _wrapUserCard(BuildContext context, dynamic user, Color? cardColor) {
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => Get.to(() => UserDetailScreen(user: user)),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: UserCard(
              user: user,
              onTap: () => Get.to(() => UserDetailScreen(user: user)),
            ),
          ),
        ),
      ),
    );
  }
}