import '../../../../core/utils/password_hasher.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({required this.localDataSource});

  @override
  Future<bool> registerUser(String email, String password) async {
    // ✨ FIXED: Check if user already exists using correct dataSource method
    final existingUser = await localDataSource.getUser(email);
    if (existingUser != null) {
      return false; // User already exists
    }

    final hashedPassword = PasswordHasher.hash(password);

    // ✨ FIXED: UserModel ke exact valid named parameters pass kiye hain (`userEmail` aur `passwordHash`)
    final newUser = UserModel(
      userEmail: email,
      passwordHash: hashedPassword,
    );

    // ✨ FIXED: Sahi function target kiya data source ka
    return await localDataSource.saveUser(newUser);
  }

  @override
  Future<bool> loginUser(String email, String password) async {
    // ✨ FIXED: Sahi function target kiya data source ka
    final user = await localDataSource.getUser(email);
    if (user == null) {
      return false;
    }

    final isValid = PasswordHasher.verify(password, user.passwordHash);
    if (isValid) {
      await localDataSource.setSession(true);
      return true;
    }
    return false;
  }

  @override
  Future<bool> logoutUser() async {
    await localDataSource.setSession(false);
    return true;
  }

  @override
  Future<bool> checkAutoLogin() async {
    // ✨ FIXED: Sahi method call kiya aur null safety ke liye explicit bool check lagaya
    final bool isLoggedIn = await localDataSource.getSession();
    return isLoggedIn == true;
  }
}
