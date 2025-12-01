import 'package:flutter/material.dart';

import '../models/book.dart';
import '../screens/book_detail_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/my_loans_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/register_screen.dart';
import '../screens/search_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String bookDetail = '/book-detail';
  static const String myLoans = '/my-loans';
  static const String search = '/search';
  static const String profile = '/profile';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      login: (context) => const LoginScreen(),
      register: (context) => const RegisterScreen(),
      home: (context) => const HomeScreen(),
      myLoans: (context) => const MyLoansScreen(),
      search: (context) => const SearchScreen(),
      profile: (context) => const ProfileScreen(),
    };
  }

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());

      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());

      case bookDetail:
        final book = settings.arguments as Book?;

        if (book == null) {
          return _errorRoute('Libro no encontrado');
        }
        return MaterialPageRoute(builder: (_) => BookDetailScreen(book: book));

      case myLoans:
        return MaterialPageRoute(builder: (_) => const MyLoansScreen());

      case search:
        return MaterialPageRoute(builder: (_) => const SearchScreen());

      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());

      default:
        return _errorRoute('Ruta no encontrada');
    }
  }

  static Route<dynamic> _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 80, color: Colors.red),
              const SizedBox(height: 16),
              Text(message, style: const TextStyle(fontSize: 18)),
            ],
          ),
        ),
      ),
    );
  }
}
