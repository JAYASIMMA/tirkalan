import 'package:flutter/material.dart';
import 'screens/onboarding/welcome_screen.dart'; // Add this import
import 'screens/auth/sign_up_page.dart';
import 'screens/auth/login_page.dart';
import 'screens/home/kural_home_page.dart';
import 'utils/app_colors.dart';

// Blue Theme Class
class BlueTheme {
  static const Color primaryBlue = Color(0xFF1E3A8A);
  static const Color lightBlue = Color(0xFF3B82F6);
  static const Color accentBlue = Color(0xFF60A5FA);
  static const Color backgroundBlue = Color(0xFFEFF6FF);
  static const Color cardBlue = Color(0xFFDBEAFE);
  static const Color darkBlue = Color(0xFF1E40AF);
  static const Color gradientStart = Color(0xFF3B82F6);
  static const Color gradientEnd = Color(0xFF1D4ED8);
}

class ThirukkuralApp extends StatelessWidget {
  const ThirukkuralApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'இன்றைய குறள்',
      debugShowCheckedModeBanner: false, // Remove debug banner
      theme: ThemeData(
        scaffoldBackgroundColor: BlueTheme.backgroundBlue, // Updated to use blue theme
        fontFamily: 'NotoSansTamil',
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontFamily: 'HindMadurai',
            color: BlueTheme.primaryBlue, // Updated to use blue theme
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: BlueTheme.primaryBlue),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: BlueTheme.lightBlue,
            foregroundColor: Colors.white,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: BlueTheme.primaryBlue,
          ),
        ),
      ),
      // Start with welcome screen
      initialRoute: '/welcome',
      // Updated routes with proper navigation handling
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/welcome':
            return MaterialPageRoute(builder: (context) => const WelcomeScreen());
          case '/signup':
            return MaterialPageRoute(builder: (context) => const SignUpPage());
          case '/login':
            return MaterialPageRoute(builder: (context) => const LoginPage());
          case '/home':
            return MaterialPageRoute(builder: (context) => const KuralHomePage());
          default:
            return MaterialPageRoute(builder: (context) => const WelcomeScreen());
        }
      },
    );
  }
}