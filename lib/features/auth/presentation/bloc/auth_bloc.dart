import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stepsync/features/auth/domain/entities/user_entity.dart';
import 'package:stepsync/features/auth/domain/enum/auth_status.dart';

import '../../domain/usecases/delete_account_usecase.dart';
import '../../domain/usecases/google_signin_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/signup_usecase.dart';

import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final SignupUseCase signupUseCase;
  final GoogleSignInUseCase googleSignInUseCase;
  final LogoutUseCase logoutUseCase;
  final DeleteAccountUseCase deleteAccountUseCase;

  AuthBloc({
    required this.loginUseCase,
    required this.signupUseCase,
    required this.googleSignInUseCase,
    required this.logoutUseCase,
    required this.deleteAccountUseCase,
  }) : super(const AuthState()) {
    on<LoginRequested>(_login);
    on<SignupRequested>(_signup);
    on<GoogleSignInRequested>(_googleSignIn);
    on<LogoutRequested>(_logout);
    on<DeleteAccountRequested>(_deleteAccount);
    on<LoadCurrentUser>(_loadCurrentUser);
    add(LoadCurrentUser());
  }

  Future<void> _loadCurrentUser(
    LoadCurrentUser event,
    Emitter<AuthState> emit,
  ) async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return;
    }

    emit(
      state.copyWith(
        status: AuthStatus.authenticated,
        user: UserEntity(
          uid: currentUser.uid,
          email: currentUser.email ?? '',
          displayName: currentUser.displayName,
        ),
      ),
    );
  }

  Future<void> _login(LoginRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.loading));

    try {
      final user = await loginUseCase(
        email: event.email,
        password: event.password,
      );

      emit(state.copyWith(status: AuthStatus.authenticated, user: user));

      emit(state.copyWith(status: AuthStatus.authenticated, message: null));
    } catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, message: e.toString()));
    }
  }

  Future<void> _signup(SignupRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.loading));

    try {
      final user = await signupUseCase(
        name: event.name,
        email: event.email,
        password: event.password,
      );

      emit(state.copyWith(status: AuthStatus.authenticated, user: user));
    } catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, message: e.toString()));
    }
  }

  Future<void> _googleSignIn(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));

    try {
      final user = await googleSignInUseCase();

      emit(state.copyWith(status: AuthStatus.authenticated, user: user));
    } catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, message: e.toString()));
    }
  }

  Future<void> _logout(LogoutRequested event, Emitter<AuthState> emit) async {
    try {
      emit(state.copyWith(status: AuthStatus.loading));

      await logoutUseCase();

      emit(state.copyWith(status: AuthStatus.unauthenticated, message: null));
    } catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, message: e.toString()));
    }
  }

  Future<void> _deleteAccount(
    DeleteAccountRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));

    try {
      await deleteAccountUseCase();

      emit(const AuthState(status: AuthStatus.unauthenticated));
    } catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, message: e.toString()));
    }
  }
}
