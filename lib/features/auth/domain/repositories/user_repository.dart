import 'package:cook_smart/features/auth/data/services/user_api_service.dart';
import '../../domain/entities/user.dart';

class UserRepository {
  final UserApiService apiService;

  UserRepository(this.apiService);

  Future<User> createUser(String username, String email) async {
    final user = User(username: username, email: email);
    return await apiService.createUser(user);
  }

  Future<List<User>> fetchUsers() async {
    return await apiService.fetchUsers();
  }
}
