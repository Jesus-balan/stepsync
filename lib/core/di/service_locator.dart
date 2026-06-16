import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:health/health.dart';
import 'package:stepsync/features/auth/domain/usecases/auth_state_changes_usecase.dart';
import 'package:stepsync/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:stepsync/features/steps/domain/usecases/save_live_steps_usecase.dart';

import '../database/app_database.dart';

import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';

import '../../features/auth/domain/repositories/auth_repository.dart';

import '../../features/auth/domain/usecases/delete_account_usecase.dart';
import '../../features/auth/domain/usecases/google_signin_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/signup_usecase.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';

import '../../features/steps/data/datasources/firestore_datasource.dart';
import '../../features/steps/data/datasources/health_datasource.dart';
import '../../features/steps/data/datasources/pedometer_datasource.dart';

import '../../features/steps/data/repositories/step_repository_impl.dart';

import '../../features/steps/domain/repositories/step_repository.dart';

import '../../features/steps/domain/usecases/backup_steps_usecase.dart';
import '../../features/steps/domain/usecases/get_live_steps_usecase.dart';
import '../../features/steps/domain/usecases/sync_health_data_usecase.dart';
import '../../features/steps/domain/usecases/watch_steps_usecase.dart';

import '../../features/steps/presentation/bloc/home_bloc.dart';

final sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  // ==========================
  // Firebase
  // ==========================

  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);

  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn());

  // ==========================
  // Database
  // ==========================

  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());

  // ==========================
  // Health
  // ==========================

  sl.registerLazySingleton<Health>(() => Health());

  // ==========================
  // Auth Datasource
  // ==========================

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(firebaseAuth: sl(), googleSignIn: sl()),
  );

  // ==========================
  // Auth Repository
  // ==========================

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      firestoreDataSource: sl(),
      database: sl(),
    ),
  );
  // ==========================
  // Auth UseCases
  // ==========================

  sl.registerLazySingleton(() => LoginUseCase(sl()));

  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));

  sl.registerLazySingleton(() => AuthStateChangesUseCase(sl()));

  sl.registerLazySingleton(() => SignupUseCase(sl()));

  sl.registerLazySingleton(() => GoogleSignInUseCase(sl()));

  sl.registerLazySingleton(() => LogoutUseCase(sl()));

  sl.registerLazySingleton(() => DeleteAccountUseCase(sl()));

  // ==========================
  // Auth Bloc
  // ==========================

  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      signupUseCase: sl(),
      googleSignInUseCase: sl(),
      logoutUseCase: sl(),
      deleteAccountUseCase: sl(),
    ),
  );

  // ==========================
  // Steps Datasources
  // ==========================

  sl.registerLazySingleton<PedometerDataSource>(
    () => PedometerDataSourceImpl(),
  );

  sl.registerLazySingleton<HealthDataSource>(() => HealthDataSourceImpl(sl()));

  sl.registerLazySingleton<FirestoreDataSource>(
    () => FirestoreDataSourceImpl(firestore: sl(), firebaseAuth: sl()),
  );

  // ==========================
  // Steps Repository
  // ==========================

sl.registerLazySingleton<StepRepository>(
  () => StepRepositoryImpl(
    database: sl(),
    firestore: sl(),
    pedometer: sl(),
    health: sl(),
    firebaseAuth: sl(),
  ),
);

  // ==========================
  // Steps UseCases
  // ==========================

  sl.registerLazySingleton(() => WatchStepsUseCase(sl()));

  sl.registerLazySingleton(() => GetLiveStepsUseCase(sl()));
  sl.registerLazySingleton(() => SaveLiveStepsUseCase(sl<StepRepository>()));

  sl.registerLazySingleton(() => SyncHealthDataUseCase(sl()));

  sl.registerLazySingleton(() => BackupStepsUseCase(sl()));

  // ==========================
  // Home Bloc
  // ==========================

  sl.registerFactory(
    () => HomeBloc(
      watchStepsUseCase: sl(),
      getLiveStepsUseCase: sl(),
      syncHealthDataUseCase: sl(),
      backupStepsUseCase: sl(),
      saveLiveStepsUseCase: sl(),
      pedometerDataSource: sl(),
    ),
  );
}
