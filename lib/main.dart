import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/app_state.dart';
import 'views/auth/login_screen.dart';
import 'views/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SplitwiseApp());
}

class SplitwiseApp extends StatelessWidget {
  final AppState? appState;

  const SplitwiseApp({super.key, this.appState});

  @override
  Widget build(BuildContext context) {
    const primaryEmerald = Color(0xFF10B981);

    final app = MaterialApp(
      title: 'Splitwise',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryEmerald,
          primary: primaryEmerald,
          secondary: const Color(0xFF059669),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF0F172A),
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
      home: Consumer<AppState>(
        builder: (context, state, _) {
          if (state.isLoading) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: primaryEmerald),
              ),
            );
          }
          if (!state.isLoggedIn) {
            return const LoginScreen();
          }
          return const HomeScreen();
        },
      ),
    );

    if (appState != null) {
      return ChangeNotifierProvider.value(
        value: appState!,
        child: app,
      );
    }

    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: app,
    );
  }
}
