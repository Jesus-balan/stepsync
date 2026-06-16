import '../entities/step_entity.dart';
import '../repositories/step_repository.dart';

class WatchStepsUseCase {
  final StepRepository repository;

  WatchStepsUseCase(
    this.repository,
  );

  Stream<List<StepEntity>> call() {
    return repository.watchSteps();
  }
}