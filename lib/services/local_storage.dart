import 'package:expense_tracker/features/expenses/domain/expense.dart';
import 'package:expense_tracker/models/expense_hive_adapter.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/material.dart';

class LocalStorageService {
  LocalStorageService._private();
  static final LocalStorageService instance = LocalStorageService._private();

  static const _expensesBox = 'expenses_box_v1';
  static const _settingsBox = 'app_settings_v1';

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();

    // register adapter if not already
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ExpenseAdapter());
    }

    await Hive.openBox<Expense>(_expensesBox);
    await Hive.openBox(_settingsBox);

    _initialized = true;
  }

  List<Expense> getExpensesSync() {
    final box = Hive.box<Expense>(_expensesBox);
    return box.values.toList();
  }

  Future<List<Expense>> getExpenses() async {
    await init();
    return getExpensesSync();
  }

  Future<void> saveExpense(Expense expense) async {
    await init();
    final box = Hive.box<Expense>(_expensesBox);
    await box.put(expense.id, expense);
  }

  Future<void> deleteExpense(String id) async {
    await init();
    final box = Hive.box<Expense>(_expensesBox);
    await box.delete(id);
  }

  Future<void> clearExpenses() async {
    await init();
    final box = Hive.box<Expense>(_expensesBox);
    await box.clear();
  }

  Future<void> saveFabOffset(Offset offset) async {
    await init();
    final box = Hive.box(_settingsBox);
    await box.put('fab_dx', offset.dx);
    await box.put('fab_dy', offset.dy);
  }

  Future<Offset?> getFabOffset() async {
    await init();
    final box = Hive.box(_settingsBox);
    final dx = box.get('fab_dx');
    final dy = box.get('fab_dy');
    if (dx == null || dy == null) return null;
    try {
      return Offset((dx as num).toDouble(), (dy as num).toDouble());
    } catch (_) {
      return null;
    }
  }

  Future<void> close() async {
    await Hive.close();
    _initialized = false;
  }
}
