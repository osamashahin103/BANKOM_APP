import 'package:flutter/material.dart';
import 'loginpage.dart';
import 'pages/home_page.dart';
import 'splash_page.dart';import 'admin/admin_dashboard.dart';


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
        scaffoldBackgroundColor: const Color(0xFF0F172A), // A deep navy-slate that pops with Cyan

        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF5EEAD4),    // Cyan
          secondary: const Color(0xFF818CF8),  // Indigo
          tertiary: const Color(0xFF22D3EE),   // Sky
          surface: const Color(0xFF1E293B),    // Slate Surface
        ),

        // Updated TabBar to use the Cyan/Indigo theme
        tabBarTheme: const TabBarThemeData(
          indicatorColor: Color(0xFF5EEAD4), // Cyan Indicator
          labelColor: Color(0xFF5EEAD4),
          unselectedLabelColor: Color(0xFF94A3B8), // Muted Slate
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),

        // Glassy Cards with a hint of Indigo/Violet
        cardTheme: CardThemeData(
          color: const Color(0xFF1E293B).withValues(alpha: 0.9),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: const Color(0xFF818CF8).withValues(alpha: 0.2)), // Indigo border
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
          actionsIconTheme: IconThemeData(color: Color(0xFF5EEAD4), size: 26), // Cyan Logout Icon
        ),
      ),

      initialRoute: '/',
      routes: {
        '/': (context) => const SplashPage(),
        '/login': (context) => const LoginPage(),
        '/home': (context) => const HomePage(),
        '/admin': (context) => const AdminDashboard(),
        '/register': (context) => const Scaffold(
          body: Center(child: Text('Register Page')),
        ),
      },


    );
  }
}