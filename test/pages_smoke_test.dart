import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker/features/auth/presentation/login_page.dart';
import 'package:expense_tracker/features/home/presentation/home_page.dart';
import 'package:expense_tracker/features/add_transaction/presentation/add_transaction_page.dart';
import 'package:expense_tracker/features/profile/presentation/profile_page.dart';

void main() {
  testWidgets('Pages render basic placeholder text', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.pumpAndSettle();
    expect(find.text('Login screen placeholder'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();
    expect(find.text('No transactions yet'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: AddTransactionPage()));
    await tester.pumpAndSettle();
    expect(find.text('Add Transaction'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
    await tester.pumpAndSettle();
    expect(find.text('Profile / Settings placeholder'), findsOneWidget);
  });
}
