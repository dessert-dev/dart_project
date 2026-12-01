import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'screens/product_list_screen.dart';

void main() => runApp(const CoffeeApp());

/// Bean & Brew: one coffee menu loaded from the cloud (LAB 10),
/// with a global cart (LAB 9) and favorites.
class CoffeeApp extends StatelessWidget {
  const CoffeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    // The providers sit ABOVE MaterialApp, so every screen / route
    // (menu, details, cart) can reach the same cart and favorites.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ],
      child: MaterialApp(
        title: 'Bean & Brew',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6F4E37)),
          scaffoldBackgroundColor: const Color(0xFFFBF6F0),
          snackBarTheme: const SnackBarThemeData(
            behavior: SnackBarBehavior.floating,
          ),
        ),
        home: const ProductListScreen(),
      ),
    );
  }
}
