import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../domain/models/income_model.dart';

class IncomeProvider extends ChangeNotifier {
  static const String _boxName = 'incomes_box';
  List<Income> _incomes = [];

  List<Income> get incomes => _incomes;

  double get totalIncome {
    return _incomes.fold(0.0, (sum, item) => sum + item.amount);
  }

  Future<Box<Income>> _getBox() async {
    try {
      if (Hive.isBoxOpen(_boxName)) {
        return Hive.box<Income>(_boxName);
      } else {
        return await Hive.openBox<Income>(_boxName);
      }
    } catch (e) {
      return await Hive.openBox<Income>(_boxName);
    }
  }

  Future<void> loadIncomes() async {
    try {
      final box = await _getBox();
      _incomes = box.values.toList();
      _incomes.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
    } catch (e) {
      debugPrint("Hive Income Load Error: \$e");
    }
  }

  Future<void> addIncome(Income income) async {
    try {
      final box = await _getBox();
      await box.put(income.id, income);
      _incomes.insert(0, income);
      notifyListeners();
    } catch (e) {
      debugPrint("Hive Income Add Error: \$e");
    }
  }

  Future<void> updateIncome(Income updatedIncome) async {
    try {
      final box = await _getBox();
      await box.put(updatedIncome.id, updatedIncome);

      int index = _incomes.indexWhere((element) => element.id == updatedIncome.id);
      if (index != -1) {
        _incomes[index] = updatedIncome;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Hive Income Update Error: \$e");
    }
  }

  Future<void> deleteIncome(String id) async {
    try {
      final box = await _getBox();
      await box.delete(id);
      _incomes.removeWhere((element) => element.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint("Hive Income Delete Error: \$e");
    }
  }
}