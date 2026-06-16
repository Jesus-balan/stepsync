import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity?> login({
    required String email,
    required String password,
  });

  Future<UserEntity?> signup({
    required String email,
    required String password,
    String? name,
  });

  Future<UserEntity?> signInWithGoogle();

  Future<void> logout();

  Future<void> deleteAccount();

  UserEntity? getCurrentUser();

  Stream<UserEntity?> authStateChanges();
}