import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker/app_router.dart';
import 'package:expense_tracker/features/home/presentation/home_page.dart';

void main() {
  testWidgets('AppRouter routes to login', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(onGenerateRoute: AppRouter.generateRoute, initialRoute: '/login'));
    await tester.pumpAndSettle();
    expect(find.text('Login screen placeholder'), findsOneWidget);
  });

  testWidgets('HomePage renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();
    expect(find.text('No transactions yet'), findsOneWidget);
  });

  testWidgets('AppRouter routes to add', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(onGenerateRoute: AppRouter.generateRoute, initialRoute: '/add'));
    await tester.pumpAndSettle();
    expect(find.text('Add Transaction'), findsOneWidget);
  });

  testWidgets('AppRouter routes to profile', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(onGenerateRoute: AppRouter.generateRoute, initialRoute: '/profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile / Settings placeholder'), findsOneWidget);
  });
}
