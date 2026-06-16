import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:stepsync/core/database/app_database.dart';
import 'package:stepsync/features/steps/data/datasources/firestore_datasource.dart';

import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final FirestoreDataSource firestoreDataSource;
  final AppDatabase database;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.firestoreDataSource,
    required this.database,
  });

  @override
  Future<UserEntity?> login({
    required String email,
    required String password,
  }) async {
    final result = await remoteDataSource.login(
      email: email,
      password: password,
    );

    return UserModel.fromFirebaseUser(result.user!);
  }

 @override
Future<UserEntity?> signup({
  required String email,
  required String password,
  String? name,
}) async {
  final result =
      await remoteDataSource.signup(
    email: email,
    password: password,
    name: name,
  );

  await result.user?.reload();

  final refreshedUser =
      FirebaseAuth.instance.currentUser;

  return UserModel.fromFirebaseUser(
    refreshedUser!,
  );
}

  @override
  Future<UserEntity?> signInWithGoogle() async {
    final result = await remoteDataSource.signInWithGoogle();

    return UserModel.fromFirebaseUser(result.user!);
  }

  @override
  Future<void> logout() {
    return remoteDataSource.logout();
  }

  @override
  Future<void> deleteAccount() async {
    try {
      await firestoreDataSource.deleteUserSteps();
    } catch (e) {
      debugPrint('Firestore delete skipped: $e');
    }

    await database.deleteAllSteps();

    debugPrint('LOCAL DATA DELETED');

    await remoteDataSource.deleteAccount();

    debugPrint('AUTH USER DELETED');
  }

  @override
  UserEntity? getCurrentUser() {
    final user = remoteDataSource.getCurrentUser();

    if (user == null) {
      return null;
    }

    return UserModel.fromFirebaseUser(user);
  }

  @override
  Stream<UserEntity?> authStateChanges() {
    return remoteDataSource.authStateChanges().map(
      (user) => user == null ? null : UserModel.fromFirebaseUser(user),
    );
  }
}
