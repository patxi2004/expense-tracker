import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker/features/expenses/domain/expense.dart';
import 'package:expense_tracker/services/firebase_service.dart';
import 'package:expense_tracker/services/local_storage.dart';
import 'package:expense_tracker/core/theme/neumorphic.dart';

class ExpensesPage extends StatelessWidget {
  const ExpensesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseService.instance.currentUser?.uid;
    
    if (userId == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please sign in to view expenses'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fran expenses app V1.0'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseService.instance.signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed('/login');
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseService.instance.expensesCollection(userId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final expenses = snapshot.data?.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return Expense.fromMap(data);
          }).toList() ?? [];

          if (expenses.isEmpty) {
            return const Center(
              child: Text('No expenses yet. Add one by tapping the + button.'),
            );
          }

          // Sort expenses by date (most recent first)
          expenses.sort((a, b) => b.date.compareTo(a.date));

          return ListView.builder(
            itemCount: expenses.length,
            itemBuilder: (context, index) {
              final expense = expenses[index];
              return Dismissible(
                key: Key(expense.id),
                background: Container(
                  decoration: BoxDecoration(
                    color: NeumorphicTheme.baseColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.3),
                        offset: const Offset(2, 2),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16.0),
                  child: Icon(Icons.delete, color: Colors.red.shade300),
                ),
                direction: DismissDirection.endToStart,
                onDismissed: (_) async {
                  try {
                    await FirebaseService.instance
                        .expensesCollection(userId)
                        .doc(expense.id)
                        .delete();

                    // remove from local store as well
                    try {
                      await LocalStorageService.instance.deleteExpense(expense.id);
                    } catch (e) {
                      print('Warning: failed to delete local expense: $e');
                    }
                    
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Expense deleted'),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error deleting expense: $e'),
                        ),
                      );
                    }
                  }
                },

                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: NeumorphicCard(
                    inset: false,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                expense.title,
                                style: TextStyle(
                                  color: NeumorphicTheme.textColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${expense.category} • ${expense.date.year}-${expense.date.month.toString().padLeft(2, '0')}-${expense.date.day.toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  color: NeumorphicTheme.subtitleColor,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '\$${expense.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: NeumorphicTheme.accentColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}