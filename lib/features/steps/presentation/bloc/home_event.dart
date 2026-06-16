import 'package:equatable/equatable.dart';
import 'package:stepsync/features/steps/domain/entities/step_entity.dart';
import 'package:stepsync/features/steps/domain/enum/history_filter.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class LoadStepsRequested extends HomeEvent {
  const LoadStepsRequested();
}

class LiveStepUpdated extends HomeEvent {
  final int steps;

  const LiveStepUpdated(
    this.steps,
  );

  @override
  List<Object?> get props => [steps];
}

class SyncHealthRequested extends HomeEvent {
  const SyncHealthRequested();
}

class BackupStepsRequested extends HomeEvent {
  const BackupStepsRequested();
}

class WeeklyStepsUpdated extends HomeEvent {
  final List<StepEntity> steps;

  const WeeklyStepsUpdated(
    this.steps,
  );

  @override
  List<Object?> get props => [steps];
}

class FilterChanged extends HomeEvent {
  final HistoryFilter filter;

  const FilterChanged(this.filter);
}