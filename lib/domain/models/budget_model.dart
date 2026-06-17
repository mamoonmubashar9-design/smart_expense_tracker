import 'package:hive/hive.dart';

part 'budget_model.g.dart';

@HiveType(typeId: 3) // 🔥 Unique TypeId 3 for Budget
class Budget extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final double limitAmount;

  @HiveField(2)
  final String category; // 'Monthly' ya specific category jaise 'Food', 'Fuel' etc.

  @HiveField(3)
  final String monthYear; // Format: 'MM-YYYY' (e.g., '06-2026')

  Budget({
    required this.id,
    required this.limitAmount,
    required this.category,
    required this.monthYear,
  });

  Budget copyWith({
    String? id,
    double? limitAmount,
    String? category,
    String? monthYear,
  }) {
    return Budget(
      id: id ?? this.id,
      limitAmount: limitAmount ?? this.limitAmount,
      category: category ?? this.category,
      monthYear: monthYear ?? this.monthYear,
    );
  }
}