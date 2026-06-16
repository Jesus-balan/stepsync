import '../repositories/step_repository.dart';

class GetLiveStepsUseCase {
  final StepRepository repository;

  GetLiveStepsUseCase(
    this.repository,
  );

  Stream<int> call() {
    return repository.getLiveSteps();
  }
}