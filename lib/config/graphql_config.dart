import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

class GraphQLConfig {
  static final HttpLink httpLink = HttpLink(
    'https://graphqlplaceholder.vercel.app/graphql',
  );

  // Notifier que puede existir desde el inicio (con InMemoryStore) y luego
  // su value se reemplaza por el cliente Hive-backed cuando se llame initClient().
  static ValueNotifier<GraphQLClient>? _clientToQuery;

  // Crea un ValueNotifier con un cliente seguro en memoria (no requiere Hive)
  static ValueNotifier<GraphQLClient> _createInMemoryNotifier() {
    return ValueNotifier(
      GraphQLClient(
        link: httpLink,
        cache: GraphQLCache(store: InMemoryStore()),
      ),
    );
  }

  // Asegura que exista el ValueNotifier (lazy). Útil para evitar excepciones tempranas.
  static void _ensureNotifier() {
    _clientToQuery ??= _createInMemoryNotifier();
  }

  /// Llamar después de `await initHiveForFlutter()` en main().
  /// Esto reemplaza el cliente en memoria por uno con HiveStore.
  /// Es idempotente: puedes llamarlo varias veces.
  static void initClient() {
    // Si no existía, creamos uno en memoria (por seguridad)
    _ensureNotifier();

    // Reemplazamos el value por un cliente que usa HiveStore().
    // (initHiveForFlutter() debe haberse ejecutado antes de llamar a initClient()).
    final hiveClient = GraphQLClient(
      link: httpLink,
      cache: GraphQLCache(store: HiveStore()),
    );

    // Reemplazamos el GraphQLClient actual del ValueNotifier.
    _clientToQuery!.value = hiveClient;
  }

  /// Devuelve el ValueNotifier. Nunca lanza excepción: si no se inicializó,
  /// devuelve uno con InMemoryStore.
  static ValueNotifier<GraphQLClient> clientToQuery() {
    _ensureNotifier();
    return _clientToQuery!;
  }

  /// Acceso directo al GraphQLClient actual.
  static GraphQLClient get client => clientToQuery().value;
}
