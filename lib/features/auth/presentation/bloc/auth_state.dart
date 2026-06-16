import 'package:equatable/equatable.dart';

import '../../domain/entities/user_entity.dart';
import '../../domain/enum/auth_status.dart';

class AuthState extends Equatable {
  final AuthStatus status;
  final UserEntity? user;
  final String? message;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.message,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserEntity? user,
    String? message,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        message,
      ];
}