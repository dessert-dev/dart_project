import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'blocs/auth/auth_cubit.dart';
import 'blocs/auth/auth_state.dart';
import 'blocs/cart/cart_bloc.dart';
import 'providers/favorites_provider.dart';
import 'providers/journal_provider.dart';
import 'providers/notes_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/login_screen.dart';
import 'screens/product_list_screen.dart';
import 'services/product_service.dart';

Future<void> main() async {
  // Needed before any plugin (shared_preferences) is used ahead of runApp().
  WidgetsFlutterBinding.ensureInitialized();
  // Pre-load the saved values: the first frame already has the right theme,
  // so a dark-mode user never sees a white flash.
  final prefs = await SharedPreferences.getInstance();
  runApp(CoffeeApp(prefs: prefs));
}

/// Bean & Brew: login (LAB 12, AuthCubit), one coffee menu loaded from the
/// cloud (LAB 10), a global cart (LAB 12, CartBloc), favorites and local
/// persistence (LAB 11).
class CoffeeApp extends StatelessWidget {
  /// Already loaded in [main] (tests pass a mock instance).
  final SharedPreferences prefs;

  /// Injectable for tests (fake HTTP client for the menu).
  final ProductService? productService;

  /// Simulated login latency (tests pass [Duration.zero]).
  final Duration authDelay;

  const CoffeeApp({
    super.key,
    required this.prefs,
    this.productService,
    this.authDelay = const Duration(milliseconds: 1500),
  });

  static const _seed = Color(0xFF6F4E37);

  static const _snackBarTheme = SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
  );

  @override
  Widget build(BuildContext context) {
    // Everything sits ABOVE MaterialApp, so every screen / route reaches the
    // same blocs and providers.
    //   BLoC     : auth flow (AuthCubit) and cart business logic (CartBloc)
    //   Provider : simple shared state (settings, notes, favorites)
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit(prefs, delay: authDelay)),
        BlocProvider(create: (_) => CartBloc(prefs: prefs)),
      ],
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
          ChangeNotifierProvider(create: (_) => NotesProvider(prefs)),
          ChangeNotifierProvider(create: (_) => JournalProvider(prefs)),
          ChangeNotifierProvider(
            create: (_) => FavoritesProvider(prefs: prefs),
          ),
        ],
        child: Builder(
          builder: (context) {
            final isDark = context.select<SettingsProvider, bool>(
              (s) => s.isDarkMode,
            );
            // Decided ONCE from the initial cubit state (a saved session
            // skips the login screen); later navigation is done by screens.
            final loggedIn = context.read<AuthCubit>().state is AuthSuccess;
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
              home: loggedIn
                  ? ProductListScreen(service: productService)
                  : LoginScreen(productService: productService),
            );
          },
        ),
      ),
    );
  }
}
