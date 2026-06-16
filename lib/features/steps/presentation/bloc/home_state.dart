import 'package:equatable/equatable.dart';
import 'package:stepsync/features/steps/domain/enum/history_filter.dart';

import '../../domain/entities/step_entity.dart';
import '../../domain/enum/home_status.dart';

class HomeState extends Equatable {
  final HomeStatus status;

  final int currentSteps;
  final int healthSteps;

  final int goalSteps;

  final List<StepEntity> weeklySteps;

  final HistoryFilter selectedFilter;

  final String? error;

  const HomeState({
    this.status = HomeStatus.initial,
    this.currentSteps = 0,
    this.healthSteps = 0,
    this.goalSteps = 10000,
    this.weeklySteps = const [],
    this.selectedFilter = HistoryFilter.today,
    this.error,
  });

  double get progress =>
      goalSteps == 0 ? 0 : (currentSteps / goalSteps).clamp(0.0, 1.0);

  HomeState copyWith({
    HomeStatus? status,
    int? currentSteps,
    int? healthSteps,
    int? goalSteps,
    List<StepEntity>? weeklySteps,
    HistoryFilter? selectedFilter,
    String? error,
  }) {
    return HomeState(
      status: status ?? this.status,
      currentSteps: currentSteps ?? this.currentSteps,
      healthSteps: healthSteps ?? this.healthSteps,
      goalSteps: goalSteps ?? this.goalSteps,
      weeklySteps: weeklySteps ?? this.weeklySteps,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [
    status,
    currentSteps,
    healthSteps,
    goalSteps,
    weeklySteps,
    selectedFilter,
    error,
  ];
}
