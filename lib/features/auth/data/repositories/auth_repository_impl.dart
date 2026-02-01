// data/repositories/auth_repository_impl.dart
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDatasource localDatasource;

  AuthRepositoryImpl(this.localDatasource);

  @override
  Future<User?> getSavedUser() {
    return localDatasource.getUser();
  }

  @override
  Future<void> saveUser(User user) async {
    await localDatasource.saveUser(user);
  }
}
