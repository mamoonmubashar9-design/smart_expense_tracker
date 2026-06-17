import 'package:hive/hive.dart';

part 'income_model.g.dart';

@HiveType(typeId: 2)
class Income extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final double amount;

  @HiveField(2)
  final String source;

  @HiveField(3)
  final DateTime date;

  @HiveField(4)
  final String description;

  Income({
    required this.id,
    required this.amount,
    required this.source,
    required this.date,
    required this.description,
  });

  Income copyWith({
    String? id,
    double? amount,
    String? source,
    DateTime? date,
    String? description,
  }) {
    return Income(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      source: source ?? this.source,
      date: date ?? this.date,
      description: description ?? this.description,
    );
  }
}