import 'package:stepsync/features/steps/domain/repositories/step_repository.dart';

class SaveLiveStepsUseCase {
  final StepRepository repository;

  SaveLiveStepsUseCase(this.repository);

  Future<void> call(int steps) {
    return repository.saveLiveSteps(steps);
  }
}