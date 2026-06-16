import '../repositories/step_repository.dart';

class SyncHealthDataUseCase {
  final StepRepository repository;

  SyncHealthDataUseCase(this.repository);

  Future<int> call() async {
    final steps = await repository.getTodayHealthSteps();

    await repository.saveHealthSteps(steps);

    return steps;
  }
}