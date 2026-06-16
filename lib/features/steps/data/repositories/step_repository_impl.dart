import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/database/app_database.dart';

import '../../domain/entities/step_entity.dart';
import '../../domain/repositories/step_repository.dart';

import '../datasources/firestore_datasource.dart';
import '../datasources/health_datasource.dart';
import '../datasources/pedometer_datasource.dart';

import '../models/step_model.dart';
import 'package:drift/drift.dart';

class StepRepositoryImpl implements StepRepository {
  final AppDatabase database;
  final FirestoreDataSource firestore;
  final PedometerDataSource pedometer;
  final HealthDataSource health;
  final FirebaseAuth firebaseAuth;

  StepRepositoryImpl({
    required this.database,
    required this.firestore,
    required this.pedometer,
    required this.health,
    required this.firebaseAuth,
  });

  String get _currentUserId {
    final uid = firebaseAuth.currentUser?.uid;
    if (uid == null) throw Exception('No authenticated user found.');
    return uid;
  }

  // SAVE GENERIC STEP

  @override
  Future<void> saveSteps(StepEntity step) async {
    await database.insertStep(
      StepRecordsCompanion.insert(
        steps: step.steps,
        date: step.date,
        type: Value(step.type == StepType.health ? 'health' : 'live'),
        userId: step.userId,
      ),
    );
  }

  // WATCH (current user only)

  @override
  Stream<List<StepEntity>> watchSteps() {
    final uid = _currentUserId;
    return database.watchAllSteps(userId: uid).map((rows) {
      return rows
          .map(
            (e) => StepEntity(
              id: e.id,
              steps: e.steps,
              date: e.date,
              synced: e.synced,
              type: e.type == 'health' ? StepType.health : StepType.live,
              userId: e.userId,
            ),
          )
          .toList();
    });
  }

  // LIVE PEDOMETER STREAM

  @override
  Stream<int> getLiveSteps() {
    return pedometer.getStepCountStream();
  }

  // HEALTH PLATFORM — fetch only

  @override
  Future<int> getTodayHealthSteps() async {
    return await health.getTodaySteps();
  }

  // SAVE LIVE STEPS (upsert, type = 'live')

  @override
  Future<void> saveLiveSteps(int steps) async {
    final uid = _currentUserId;
    final todayRecord = await database.getTodayRecord(
      userId: uid,
      type: 'live',
    );

    if (todayRecord == null) {
      await database.insertStep(
        StepRecordsCompanion.insert(
          steps: steps,
          date: DateTime.now(),
          type: const Value('live'),
          userId: uid,
        ),
      );
    } else {
      // ✅ Always update — bloc already ensures totalSteps only increases
      await database.updateTodaySteps(todayRecord.id, steps);
    }
  }
  // SAVE HEALTH STEPS (upsert, type = 'health')

  @override
  Future<void> saveHealthSteps(int steps) async {
    final uid = _currentUserId;
    final todayRecord = await database.getTodayRecord(
      userId: uid,
      type: 'health',
    );

    if (todayRecord == null) {
      await database.insertStep(
        StepRecordsCompanion.insert(
          steps: steps,
          date: DateTime.now(),
          type: const Value('health'),
          userId: uid,
        ),
      );
    } else {
      await database.updateTodaySteps(todayRecord.id, steps);
    }
  }

  // BACKUP TO FIRESTORE

  @override
  Future<void> backupSteps() async {
    await syncSteps();
  }

  @override
  Future<void> syncSteps() async {
    final uid = _currentUserId;
    final localSteps = await database.getAllSteps(userId: uid);

    for (final item in localSteps) {
      if (!item.synced) {
        final model = StepModel(
          id: item.id,
          steps: item.steps,
          date: item.date,
          synced: true,
          type: item.type == 'health' ? StepType.health : StepType.live,
          userId: item.userId,
        );

        await firestore.backupStep(model);
        await database.markAsSynced(item.id);
      }
    }
  }

  // CLEAR (current user only)

  @override
  Future<void> clearSteps() async {
    await database.deleteStepsForUser(_currentUserId);
  }
}
