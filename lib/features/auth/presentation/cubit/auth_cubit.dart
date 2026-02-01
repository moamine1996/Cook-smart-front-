import 'package:cook_smart/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/usecases/get_saved_user.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthAuthenticated extends AuthState {
  final User user;
  AuthAuthenticated(this.user);
}
class AuthUnauthenticated extends AuthState {}
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

class AuthCubit extends Cubit<AuthState> {
  final GetSavedUser getSavedUser;
  final UserRepository repository;
  final AuthRepository authRepository; // ADD THIS

  AuthCubit({
    required this.getSavedUser,
    required this.repository,
    required this.authRepository,
  }) : super(AuthInitial());

  Future<void> checkAuth() async {
    emit(AuthLoading()); // ADD THIS to show loading state
    
    try {
      final user = await getSavedUser(); // Use await properly
      
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      // Handle any errors
      emit(AuthUnauthenticated()); // Or AuthError(e.toString())
    }
  }

  Future<void> createUser({
    required String username,
    required String email,
  }) async {
    emit(AuthLoading());

    try {
      final user = await repository.createUser(username, email);
      // SAVE USER LOCALLY - THIS IS CRITICAL
      await authRepository.saveUser(user);

      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}