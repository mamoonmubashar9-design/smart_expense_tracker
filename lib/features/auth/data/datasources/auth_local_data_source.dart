import 'package:hive/hive.dart';
import '../../../../core/constants/app_keys.dart';
import '../models/user_model.dart';

// ✨ INTERFACE: Iske andar saare methods ka hona lazmi hai taake Repository inhein pehchan sake
abstract class AuthLocalDataSource {
  Future<bool> saveUser(UserModel user);
  Future<UserModel?> getUser(String email);
  Future<void> setSession(bool isLoggedIn);
  Future<bool> getSession(); // 🔥 Ensure getSession is explicitly declared here
}

// IMPLEMENTATION: Jo Hive ke sath actual data save aur get karegi
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final Box _authBox = Hive.box(AppKeys.authBox);

  @override
  Future<bool> saveUser(UserModel user) async {
    await _authBox.put(user.userEmail, user);
    return true;
  }

  @override
  Future<UserModel?> getUser(String email) async {
    final data = _authBox.get(email);
    if (data != null && data is UserModel) {
      return data;
    }
    return null;
  }

  @override
  Future<void> setSession(bool isLoggedIn) async {
    await _authBox.put(AppKeys.sessionKey, isLoggedIn);
  }

  @override
  Future<bool> getSession() async {
    return _authBox.get(AppKeys.sessionKey, defaultValue: false) as bool;
  }
}