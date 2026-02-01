// data/datasources/auth_local_datasource.dart
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/user.dart';

class AuthLocalDatasource {
  Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    
    final hasUser = prefs.getBool('hasUser') ?? false;
    if (!hasUser) return null;

    final id = prefs.getInt('userId');
    final username = prefs.getString('username');
    final email = prefs.getString('email');

    if (id == null || username == null || email == null) return null;

    return User(id: id, username: username, email: email);
  }

  Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setBool('hasUser', true);
    await prefs.setInt('userId', user.id!);
    await prefs.setString('username', user.username);
    await prefs.setString('email', user.email);
  }

  Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); 
  }
}