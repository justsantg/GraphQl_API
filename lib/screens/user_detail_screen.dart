// lib/screens/user_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_graphql/models/user.dart';
import 'package:app_graphql/screens/user_posts_screen.dart';
import 'package:app_graphql/controllers/post_controller.dart';
import 'package:flutter/services.dart';

class UserDetailScreen extends StatelessWidget {
  final User user;

  const UserDetailScreen({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Obtener controlador en build (Get.find lanzará si ya fue registrado)
    final PostController postController = Get.find<PostController>();
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final textTheme = theme.textTheme;

    // Helpers para copiar al portapapeles y mostrar SnackBar
    void _copyToClipboard(String label, String value) {
      Clipboard.setData(ClipboardData(text: value)).then((_) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$label copiado')));
      }).catchError((_) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo copiar')));
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.6),
          child: Text(
            'Detalles del Usuario',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar centrado
              Center(
                child: CircleAvatar(
                  radius: 54,
                  backgroundColor: theme.colorScheme.primary.withOpacity(0.12),
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                    style: textTheme.headlineSmall?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Card principal con detalles
              Material(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ID + Nombre
                      _detailLabelValue('ID', user.id.toString(), theme),
                      const Divider(),
                      _detailLabelValue('Nombre', user.name, theme),
                      const Divider(),
                      // Email con acción copiar
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _detailLabelValue('Email', user.email, theme, isValueSelectable: true)),
                          IconButton(
                            tooltip: 'Copiar email',
                            icon: Icon(Icons.copy, color: theme.iconTheme.color),
                            onPressed: () => _copyToClipboard('Email', user.email),
                          ),
                        ],
                      ),
                      const Divider(),
                      // Teléfono con acción copiar (y opcional: marcar si se integra url_launcher)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _detailLabelValue('Teléfono', user.phone, theme, isValueSelectable: true)),
                          IconButton(
                            tooltip: 'Copiar teléfono',
                            icon: Icon(Icons.copy, color: theme.iconTheme.color),
                            onPressed: () => _copyToClipboard('Teléfono', user.phone),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Botón para ver posts del usuario (usa el estado de carga del controller)
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: double.infinity, minHeight: 44),
                        child: Obx(() {
                          final isLoading = postController.isLoading.value;
                          return ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () {
                                    // Navegar a UserPostsScreen pasando el usuario
                                    Get.to(() => UserPostsScreen(user: user));
                                  },
                            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                            child: isLoading
                                ? SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.onPrimary),
                                    ),
                                  )
                                : const Text('Ver Posts del Usuario'),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Información adicional (direccion / empresa) si existe en el modelo User
              if ((user.address != null && user.address!.street.isNotEmpty) || (user.company != null && user.company!.name.isNotEmpty)) ...[
                Text('Información adicional', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Material(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (user.address != null && user.address!.street.isNotEmpty) ...[
                        Text('Dirección', style: textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                        const SizedBox(height: 6),
                        Text(user.address!.street, style: textTheme.bodyMedium),
                        const SizedBox(height: 10),
                      ],
                      if (user.company != null && user.company!.name.isNotEmpty) ...[
                        Text('Empresa', style: textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                        const SizedBox(height: 6),
                        Text(user.company!.name, style: textTheme.bodyMedium),
                      ],
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Helper para etiqueta + valor con estilo consistente
  Widget _detailLabelValue(String label, String value, ThemeData theme, {bool isValueSelectable = false}) {
    final textTheme = theme.textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: textTheme.bodySmall?.copyWith(color: theme.hintColor)),
        const SizedBox(height: 4),
        isValueSelectable
            ? SelectableText(value, style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500))
            : Text(value, style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
      ]),
    );
  }
}