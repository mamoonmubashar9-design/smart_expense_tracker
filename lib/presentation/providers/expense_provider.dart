import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/models/expense_model.dart';
import 'budget_provider.dart'; // 🔥 Import for trigger pipeline

class ExpenseProvider extends ChangeNotifier {
  List<Expense> _expenses = [];
  Box<Expense>? _expenseBox;
  bool _isInitialized = false;

  // 🔥 Elements ko date ke mutabiq sort karke return karne ka getter
  List<Expense> get expenses {
    _expenses.sort((a, b) => b.date.compareTo(a.date));
    return [..._expenses];
  }

  // 🔥 Top banner card ke liye live automatic sum logic
  double get totalExpenses {
    return _expenses.fold(0.0, (sum, item) => sum + item.amount);
  }

  ExpenseProvider() {
    initProvider();
  }

  // ✨ DatabaseService se box ko load karne ka logic
  Future<void> initProvider() async {
    try {
      if (Hive.isBoxOpen('expenses_box')) {
        _expenseBox = Hive.box<Expense>('expenses_box');
      } else {
        _expenseBox = await Hive.openBox<Expense>('expenses_box');
      }

      _isInitialized = true;
      loadExpenses(); // Local memory disk se items fetch karein
    } catch (e) {
      debugPrint("Expense Provider Init Exception: $e");
      try {
        _expenseBox = await Hive.openBox<Expense>('expenses_box');
        _isInitialized = true;
        loadExpenses();
      } catch (_) {}
    }
  }

  // ✨ DATABASE READ ENGINE
  void loadExpenses() {
    if (!_isInitialized || _expenseBox == null) return;

    try {
      _expenses = _expenseBox!.values.toList();
      debugPrint("Successfully fetched ${_expenses.length} expenses from local secure storage.");
    } catch (e) {
      debugPrint("Error reading data blocks from Hive box: $e");
      _expenses = [];
    }
    notifyListeners();
  }

  // 📝 NEW DATA WRITE + INTEGRATED AUTOMATION
  // UI Screen se addExpense call karte waqt `BudgetProvider` pass karein
  void addExpense(Expense expense, BudgetProvider budgetProvider) {
    if (!_isInitialized || _expenseBox == null) return;

    if (_expenses.any((exp) => exp.id == expense.id)) return;

    _expenses.add(expense);
    notifyListeners();

    _expenseBox!.put(expense.id, expense);

    // 🔥 LIVE CROSS-VALIDATION NOTIFICATION ENGINE:
    // Is specific category ka current spent sum nikalein
    final currentCategorySpent = _expenses
        .where((e) => e.category.toLowerCase() == expense.category.toLowerCase())
        .fold(0.0, (sum, item) => sum + item.amount);

    // Instant validation loop run karein
    budgetProvider.verifyExpenseAgainstBudget(
      category: expense.category,
      currentTotalSpent: currentCategorySpent,
    );
  }

  // 🔄 RE-WRITE UPDATE ROUTINE
  void updateExpense(Expense updatedExpense) {
    if (!_isInitialized || _expenseBox == null) return;

    final index = _expenses.indexWhere((exp) => exp.id == updatedExpense.id);
    if (index >= 0) {
      _expenses[index] = updatedExpense;
      notifyListeners();
      _expenseBox!.put(updatedExpense.id, updatedExpense);
    }
  }

  // 🗑️ HARD REMOVAL ROUTINE
  void deleteExpense(String id) {
    if (!_isInitialized || _expenseBox == null) return;

    _expenses.removeWhere((exp) => exp.id == id);
    notifyListeners();
    _expenseBox!.delete(id);
  }
}