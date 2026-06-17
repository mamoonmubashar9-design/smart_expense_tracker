import '../entities/user.dart';

abstract class AuthRepository {
  Future<bool> registerUser(String email, String password);
  Future<bool> loginUser(String email, String password);
  Future<bool> logoutUser();
  Future<bool> checkAutoLogin();

}