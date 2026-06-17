import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/models/expense_model.dart';
import '../../domain/models/income_model.dart';
import '../../domain/models/budget_model.dart'; // 🔥 Import Budget model
import '../../features/auth/data/models/user_model.dart';

class DatabaseService {
  static const String _expenseBoxName = 'expenses_box';
  static const String _authBoxName = 'auth_box';
  static const String _incomeBoxName = 'incomes_box';
  static const String _budgetBoxName = 'budgets_box'; // 🔥 Budget Box Key String

  static Future<void> init() async {
    await Hive.initFlutter();

    // Expense Adapter (typeId: 0)
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ExpenseAdapter());
    }

    // UserModel Adapter (typeId: 1)
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(UserModelAdapter());
    }

    // Income Adapter (typeId: 2)
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(IncomeAdapter());
    }

    // 🔥 Budget Adapter (typeId: 3)
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(BudgetAdapter());
    }

    // Secure sync open execution for all boxes
    await Hive.openBox<Expense>(_expenseBoxName);
    await Hive.openBox(_authBoxName);
    await Hive.openBox<Income>(_incomeBoxName);
    await Hive.openBox<Budget>(_budgetBoxName); // 🔥 Budget Box registration completed
  }
}