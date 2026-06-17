// lib/features/auth/data/models/user_model.dart

import 'package:hive/hive.dart';
import '../../domain/entities/user.dart';

part 'user_model.g.dart';

@HiveType(typeId: 1) // 🔥 FIX: Isko unique karke '1' kar diya (Expense ka '0' hai)
class UserModel extends User {
  @HiveField(0)
  final String userEmail;

  @HiveField(1)
  final String passwordHash;

  UserModel({required this.userEmail, required this.passwordHash})
      : super(email: userEmail, hashedPassword: passwordHash);
}