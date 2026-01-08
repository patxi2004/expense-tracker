import 'package:flutter/material.dart';
import 'package:expense_tracker/features/auth/presentation/login_page.dart';
import 'package:expense_tracker/features/home/presentation/home_page.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const HomePage());
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginPage());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Not found')),
            body: const Center(child: Text('Page not found')),
          ),
        );
    }
  }
}
