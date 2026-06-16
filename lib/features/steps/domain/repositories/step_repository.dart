import '../entities/step_entity.dart';

abstract class StepRepository {
  /// Save step record locally into Drift
  Future<void> saveSteps(
    StepEntity step,
  );

  /// Watch local Drift database changes
  Stream<List<StepEntity>> watchSteps();

  /// Live pedometer stream
  Stream<int> getLiveSteps();

  /// Fetch today's steps from Health Connect / Apple Health
  Future<int> getTodayHealthSteps();

  /// Backup local unsynced records to Firestore
  Future<void> backupSteps();

  /// Sync local data with cloud
  Future<void> syncSteps();

  /// Delete all local records
  Future<void> clearSteps();
  Future<void> saveLiveSteps(
  int steps,
);
}