import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/notes_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/product_list_screen.dart';

Future<void> main() async {
  // Needed before any plugin (shared_preferences) is used ahead of runApp().
  WidgetsFlutterBinding.ensureInitialized();
  // Pre-load the saved values: the first frame already has the right theme,
  // so a dark-mode user never sees a white flash.
  final prefs = await SharedPreferences.getInstance();
  runApp(CoffeeApp(prefs: prefs));
}

/// Bean & Brew: one coffee menu loaded from the cloud (LAB 10),
/// with a global cart (LAB 9), favorites and local persistence (LAB 11).
class CoffeeApp extends StatelessWidget {
  /// Already loaded in [main] (tests pass a mock instance).
  final SharedPreferences prefs;

  const CoffeeApp({super.key, required this.prefs});

  static const _seed = Color(0xFF6F4E37);

  static const _snackBarTheme = SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
  );

  @override
  Widget build(BuildContext context) {
    // The providers sit ABOVE MaterialApp, so every screen / route
    // can reach the same cart, favorites, settings and notes.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ChangeNotifierProvider(create: (_) => NotesProvider(prefs)),
        ChangeNotifierProvider(create: (_) => CartProvider(prefs: prefs)),
        ChangeNotifierProvider(create: (_) => FavoritesProvider(prefs: prefs)),
      ],
      child: Builder(
        builder: (context) {
          final isDark = context.select<SettingsProvider, bool>(
            (s) => s.isDarkMode,
          );
          return MaterialApp(
            title: 'Bean & Brew',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(seedColor: _seed),
              scaffoldBackgroundColor: const Color(0xFFFBF6F0),
              snackBarTheme: _snackBarTheme,
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: _seed,
                brightness: Brightness.dark,
              ),
              snackBarTheme: _snackBarTheme,
            ),
            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
            home: const ProductListScreen(),
          );
        },
      ),
    );
  }
}
