// domain/repositories/auth_repository.dart
import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> getSavedUser();

  Future<void> saveUser(User user);
}
