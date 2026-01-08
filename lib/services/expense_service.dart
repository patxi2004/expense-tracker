import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:expense_tracker/core/models/expense.dart';

class ExpenseService extends ChangeNotifier {
  ExpenseService._private();
  static final ExpenseService instance = ExpenseService._private();

  final List<Expense> _items = [];
  final _uuid = const Uuid();

  List<Expense> get items => List.unmodifiable(_items);

  double get total => _items.fold(0.0, (s, e) => s + e.amount);

  void addExpense({required String title, required double amount, DateTime? date, String category = 'Other'}) {
    final e = Expense(
      id: _uuid.v4(),
      title: title,
      amount: amount,
      date: date ?? DateTime.now(),
      category: category,
    );
    _items.insert(0, e);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
