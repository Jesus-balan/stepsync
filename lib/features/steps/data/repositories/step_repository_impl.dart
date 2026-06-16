import '../../../../core/database/app_database.dart';

import '../../domain/entities/step_entity.dart';
import '../../domain/repositories/step_repository.dart';

import '../datasources/firestore_datasource.dart';
import '../datasources/health_datasource.dart';
import '../datasources/pedometer_datasource.dart';

import '../models/step_model.dart';

class StepRepositoryImpl implements StepRepository {
  final AppDatabase database;

  final FirestoreDataSource firestore;

  final PedometerDataSource pedometer;

  final HealthDataSource health;

  StepRepositoryImpl({
    required this.database,
    required this.firestore,
    required this.pedometer,
    required this.health,
  });

  @override
  Future<void> saveSteps(StepEntity step) async {
    await database.insertStep(
      StepRecordsCompanion.insert(steps: step.steps, date: step.date),
    );
  }

  @override
  Stream<List<StepEntity>> watchSteps() {
    return database.watchAllSteps().map((rows) {
      return rows
          .map(
            (e) => StepEntity(
              id: e.id,
              steps: e.steps,
              date: e.date,
              synced: e.synced,
            ),
          )
          .toList();
    });
  }

  @override
  Stream<int> getLiveSteps() {
    return pedometer.getStepCountStream();
  }

  @override
  Future<int> getTodayHealthSteps() async {
    return await health.getTodaySteps();
  }

  @override
  Future<void> saveLiveSteps(int steps) async {
  final todayRecord =
      await database.getTodayRecord();

  if (todayRecord == null) {
    await database.insertStep(
      StepRecordsCompanion.insert(
        steps: steps,
        date: DateTime.now(),
      ),
    );
  } else {
    await database.updateTodaySteps(
      todayRecord.id,
      steps,
    );
  }
}

  @override
  Future<void> backupSteps() async {
    await syncSteps();
  }

  @override
  Future<void> syncSteps() async {
    final localSteps = await database.getAllSteps();

    for (final item in localSteps) {
      if (!item.synced) {
        final model = StepModel(
          id: item.id,
          steps: item.steps,
          date: item.date,
          synced: true,
        );

        await firestore.backupStep(model);

        await database.markAsSynced(item.id);
      }
    }
  }

  @override
  Future<void> clearSteps() async {
    await database.deleteAllSteps();
  }
}
