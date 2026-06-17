import '../repositories/auth_repository.dart';

class AutoLoginUseCase {
  final AuthRepository repository;

  AutoLoginUseCase(this.repository);

  Future<bool> execute() async {
    return await repository.checkAutoLogin();
  }
}