// domain/usecases/get_saved_user.dart
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class GetSavedUser {
  final AuthRepository repository;

  GetSavedUser(this.repository);

  Future<User?> call() {
    return repository.getSavedUser();
  }
}
