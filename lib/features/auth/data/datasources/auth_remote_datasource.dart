import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

abstract class AuthRemoteDataSource {
  Future<UserCredential> login({
    required String email,
    required String password,
  });

  Future<UserCredential> signup({
    required String email,
    required String password,
    String? name,
  });

  Future<UserCredential> signInWithGoogle();

  Future<void> logout();

  Future<void> deleteAccount();

  User? getCurrentUser();

  Stream<User?> authStateChanges();
}

class AuthRemoteDataSourceImpl
    implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;

  final GoogleSignIn googleSignIn;

  AuthRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.googleSignIn,
  });

  @override
  Future<UserCredential> login({
    required String email,
    required String password,
  }) {
    return firebaseAuth
        .signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
Future<UserCredential> signup({
  required String email,
  required String password,
  String? name,
}) async {
  final credential =
      await firebaseAuth
          .createUserWithEmailAndPassword(
    email: email,
    password: password,
  );

  if (name != null &&
      name.trim().isNotEmpty) {
    await credential.user
        ?.updateDisplayName(
      name,
    );

    // Important
    await credential.user?.reload();
  }

  return await firebaseAuth
      .signInWithEmailAndPassword(
    email: email,
    password: password,
  );
}

  @override
  Future<UserCredential>
      signInWithGoogle() async {
    final googleUser =
        await googleSignIn.signIn();

    if (googleUser == null) {
      throw Exception(
        'Google Sign In Cancelled',
      );
    }

    final googleAuth =
        await googleUser.authentication;

    final credential =
        GoogleAuthProvider.credential(
      accessToken:
          googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return firebaseAuth
        .signInWithCredential(
      credential,
    );
  }

  @override
  Future<void> logout() async {
    await googleSignIn.signOut();
    await firebaseAuth.signOut();
  }

  @override
Future<void> deleteAccount() async {
  final user = firebaseAuth.currentUser;

  if (user == null) {
    throw Exception('User not found');
  }

  await user.delete();
}

  @override
  User? getCurrentUser() {
    return firebaseAuth.currentUser;
  }

  @override
  Stream<User?> authStateChanges() {
    return firebaseAuth
        .authStateChanges();
  }
}