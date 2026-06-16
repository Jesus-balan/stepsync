import '../repositories/step_repository.dart';

class BackupStepsUseCase {
  final StepRepository repository;

  BackupStepsUseCase(
    this.repository,
  );

  Future<void> call() async {
    await repository.syncSteps();
  }
}