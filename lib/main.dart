import 'package:flutter/material.dart';
import 'loginpage.dart';
import 'pages/home_page.dart';
import 'splash_page.dart';
import 'admin/admin_dashboard.dart';
import 'pages/register_page.dart';

void main() {
  runApp(const BankomApp());
}

class BankomApp extends StatelessWidget {
  const BankomApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BANKOM',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A),

        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF5EEAD4),    // Cyan
          secondary: Color(0xFF818CF8),  // Indigo
          tertiary: Color(0xFF22D3EE),   // Sky
          surface: Color(0xFF1E293B),    // Slate Surface
        ),

        tabBarTheme: const TabBarThemeData(
          indicatorColor: Color(0xFF5EEAD4),
          labelColor: Color(0xFF5EEAD4),
          unselectedLabelColor: Color(0xFF94A3B8),
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),

        cardTheme: CardThemeData(
          color: const Color(0xFF1E293B).withOpacity(0.9), // Changed withValues to withOpacity for broader compatibility
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: const Color(0xFF818CF8).withOpacity(0.2)),
          ),
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          actionsIconTheme: IconThemeData(color: Color(0xFF5EEAD4), size: 26),
        ),
      ),

      initialRoute: '/',
      routes: {
        '/': (context) => const SplashPage(),
        '/login': (context) => const LoginPage(),
        '/home': (context) => const HomePage(),
        '/admin': (context) => const AdminDashboard(),
        '/register': (context) => const RegisterPage(),
      },
    );
  }
}