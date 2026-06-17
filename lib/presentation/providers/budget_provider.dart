import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../domain/models/budget_model.dart';
import '../../core/services/notification_service.dart'; // 🔥 Connect notification channel hooks

class BudgetProvider extends ChangeNotifier {
  static const String _boxName = 'budgets_box';
  List<Budget> _budgets = [];

  List<Budget> get budgets => _budgets;

  String get currentMonthYear {
    final now = DateTime.now();
    return "${now.month.toString().padLeft(2, '0')}-${now.year}";
  }

  Future<Box<Budget>> _getBox() async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<Budget>(_boxName);
    }
    return await Hive.openBox<Budget>(_boxName);
  }

  Future<void> loadBudgets() async {
    try {
      final box = await _getBox();
      _budgets = box.values.toList();
      notifyListeners();
    } catch (e) {
      debugPrint("Hive Budget Load Error: $e");
    }
  }

  Future<void> setBudget(Budget budget) async {
    try {
      final box = await _getBox();
      final existingIndex = _budgets.indexWhere(
              (b) => b.category == budget.category && b.monthYear == budget.monthYear
      );

      if (existingIndex != -1) {
        final existingBudget = _budgets[existingIndex];
        final updated = existingBudget.copyWith(limitAmount: budget.limitAmount);
        await box.put(updated.id, updated);
        _budgets[existingIndex] = updated;
      } else {
        await box.put(budget.id, budget);
        _budgets.add(budget);
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Hive Budget Set Error: $e");
    }
  }

  // 🔥 MANDATORY ADDITION: Real-time validation monitor checking hook
  void verifyExpenseAgainstBudget({required String category, required double currentTotalSpent}) {
    if (category.isEmpty) return;

    final double allowedLimit = getCategoryBudgetLimit(category);

    // Agar budget limit bani hui hai (greater than 0) aur spent limit se barh jaye
    if (allowedLimit > 0.0 && currentTotalSpent > allowedLimit) {
      NotificationService.showBudgetLimitAlert(
        category: category,
        limitAmount: allowedLimit,
        currentSpent: currentTotalSpent,
      );
    }
  }

  double getMonthlyBudgetLimit() {
    if (_budgets.isEmpty) return 0.0;
    final currentMonth = currentMonthYear;

    final match = _budgets.firstWhere(
          (b) => b.category == 'Monthly' && b.monthYear == currentMonth,
      orElse: () => Budget(id: '', limitAmount: 0.0, category: 'Monthly', monthYear: currentMonth),
    );
    return match.limitAmount;
  }

  double getCategoryBudgetLimit(String category) {
    if (_budgets.isEmpty) return 0.0;
    final currentMonth = currentMonthYear;

    final match = _budgets.firstWhere(
          (b) => b.category.toLowerCase() == category.toLowerCase() && b.monthYear == currentMonth,
      orElse: () => Budget(id: '', limitAmount: 0.0, category: category, monthYear: currentMonth),
    );
    return match.limitAmount;
  }
}