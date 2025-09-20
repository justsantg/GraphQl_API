// lib/main.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:flutter/services.dart';

import 'package:app_graphql/config/graphql_config.dart';
import 'package:app_graphql/controllers/user_controller.dart';
import 'package:app_graphql/controllers/post_controller.dart';
import 'package:app_graphql/screens/home_screen.dart';

/// Small GetX controller to toggle theme at runtime (optional).
class ThemeController extends GetxController {
  final mode = ThemeMode.dark.obs; // default dark
  void toggle() => mode.value = mode.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initHiveForFlutter();

  GraphQLConfig.initClient();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Seed color para mantener la paleta (teal)
    const seed = Colors.teal;

    // Tema claro (opcional)
    final ThemeData lightTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
      scaffoldBackgroundColor: Colors.grey[50],
      cardColor: Colors.white,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      ),
      textTheme: Typography.material2018().black,
    );

    // Tema oscuro preferido
    final ThemeData darkTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
      scaffoldBackgroundColor: Colors.black,
      cardColor: Colors.grey[900],
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey[850],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      ),
      snackBarTheme: SnackBarThemeData(backgroundColor: Colors.grey[850], contentTextStyle: const TextStyle(color: Colors.white)),
      textTheme: Typography.material2018().white,
    );

    return GraphQLProvider(
      client: GraphQLConfig.clientToQuery(),
      child: Builder(builder: (context) {
        // Registrar controllers si no existen
        if (!Get.isRegistered<UserController>()) {
          Get.put(UserController());
        }
        if (!Get.isRegistered<PostController>()) {
          Get.put(PostController());
        }
        if (!Get.isRegistered<ThemeController>()) {
          Get.put(ThemeController());
        }

        final ThemeController themeController = Get.find<ThemeController>();

        // GetMaterialApp wrapped in Obx para reaccionar a cambios de themeMode
        return Obx(() {
          return GetMaterialApp(
            title: 'Flutter GraphQL App',
            debugShowCheckedModeBanner: false,
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: themeController.mode.value, // controla light/dark
            home: HomeScreen(),
            // Opcional: añade rutas o onGenerateRoute si las usas
            // navigatorKey: Get.key, // si quieres usar navegación global
          );
        });
      }),
    );
  }
}