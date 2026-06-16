import '../repositories/step_repository.dart';

class SyncHealthDataUseCase {
  final StepRepository repository;

  SyncHealthDataUseCase(
    this.repository,
  );

  Future<int> call() {
    return repository.getTodayHealthSteps();
  }
}