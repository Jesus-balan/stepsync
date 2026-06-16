import '../entities/step_entity.dart';

abstract class StepRepository {
  Future<void> saveSteps(StepEntity step);

  Stream<List<StepEntity>> watchSteps();

  Stream<int> getLiveSteps();

  Future<int> getTodayHealthSteps();

  Future<void> saveLiveSteps(int steps);

  Future<void> saveHealthSteps(int steps);

  Future<void> backupSteps();

  Future<void> syncSteps();

  Future<void> clearSteps();
}
