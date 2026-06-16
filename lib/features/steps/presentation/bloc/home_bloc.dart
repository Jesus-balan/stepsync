import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stepsync/features/steps/data/datasources/pedometer_datasource.dart';
import 'package:stepsync/features/steps/domain/usecases/save_live_steps_usecase.dart';

import '../../domain/entities/step_entity.dart';
import '../../domain/enum/home_status.dart';

import '../../domain/usecases/backup_steps_usecase.dart';
import '../../domain/usecases/get_live_steps_usecase.dart';
import '../../domain/usecases/sync_health_data_usecase.dart';
import '../../domain/usecases/watch_steps_usecase.dart';

import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final WatchStepsUseCase watchStepsUseCase;

  final GetLiveStepsUseCase getLiveStepsUseCase;

  final SyncHealthDataUseCase syncHealthDataUseCase;
  final SaveLiveStepsUseCase saveLiveStepsUseCase;

  final BackupStepsUseCase backupStepsUseCase;
  final PedometerDataSource pedometerDataSource; 

  StreamSubscription<int>? _liveStepsSubscription;

  StreamSubscription<List<StepEntity>>? _historySubscription;

  int _dbStepsBaseline = 0;
  bool _dbBaselineLoaded = false;

  HomeBloc({
    required this.watchStepsUseCase,
    required this.getLiveStepsUseCase,
    required this.saveLiveStepsUseCase,
    required this.syncHealthDataUseCase,
    required this.backupStepsUseCase,
     required this.pedometerDataSource, 
  }) : super(const HomeState()) {
    on<LoadStepsRequested>(_onLoadSteps);

    on<LiveStepUpdated>(_onLiveStepUpdated);

    on<WeeklyStepsUpdated>(_onWeeklyStepsUpdated);

    on<SyncHealthRequested>(_onSyncHealth);

    on<BackupStepsRequested>(_onBackupSteps);
    on<FilterChanged>(_onFilterChanged);
  }

  Future<void> _onFilterChanged(
    FilterChanged event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(selectedFilter: event.filter));
  }

   Future<void> _onLoadSteps(
    LoadStepsRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(status: HomeStatus.loading));

    await _liveStepsSubscription?.cancel();
    await _historySubscription?.cancel();

    _dbStepsBaseline = 0;
    _dbBaselineLoaded = false;

    pedometerDataSource.resetBaseline();

    _liveStepsSubscription = getLiveStepsUseCase().listen((steps) {
      add(LiveStepUpdated(steps));
    });

    _historySubscription = watchStepsUseCase().listen((steps) {
      add(WeeklyStepsUpdated(steps));
    });
  }

  Future<void> _onWeeklyStepsUpdated(
    WeeklyStepsUpdated event,
    Emitter<HomeState> emit,
  ) async {
    final liveRecords = event.steps
        .where((e) => e.type == StepType.live)
        .toList();

    if (liveRecords.isNotEmpty) {
      liveRecords.sort((a, b) => b.date.compareTo(a.date));
      final dbSteps = liveRecords.first.steps;

      if (!_dbBaselineLoaded) {
        _dbStepsBaseline = dbSteps;
        _dbBaselineLoaded = true;
      }

      emit(state.copyWith(
        status: HomeStatus.loaded,
        weeklySteps: event.steps,
        currentSteps: dbSteps,
      ));
    } else {
      emit(state.copyWith(
        status: HomeStatus.loaded,
        weeklySteps: event.steps,
      ));
    }
  }

  Future<void> _onLiveStepUpdated(
    LiveStepUpdated event,
    Emitter<HomeState> emit,
  ) async {
   
    final totalSteps = _dbStepsBaseline + event.steps;

    if (totalSteps == state.currentSteps) return;

    await saveLiveStepsUseCase(totalSteps);

    emit(state.copyWith(currentSteps: totalSteps));
  }

  Future<void> _onSyncHealth(
    SyncHealthRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(status: HomeStatus.syncing));

    try {
      debugPrint('SYNC STARTED');

      final healthSteps = await syncHealthDataUseCase();

      debugPrint('HEALTH STEPS => $healthSteps');

      emit(state.copyWith(status: HomeStatus.loaded, healthSteps: healthSteps));
    } catch (e) {
      debugPrint('SYNC ERROR => $e');

      emit(state.copyWith(status: HomeStatus.failure, error: e.toString()));
    }
  }

  Future<void> _onBackupSteps(
    BackupStepsRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(status: HomeStatus.backingUp));

    try {
      debugPrint('BACKUP STARTED');

      await backupStepsUseCase();

      debugPrint('BACKUP SUCCESS');

      emit(state.copyWith(status: HomeStatus.loaded));
    } catch (e) {
      debugPrint('BACKUP ERROR => $e');

      emit(state.copyWith(status: HomeStatus.failure, error: e.toString()));
    }
  }

  @override
  Future<void> close() async {
    await _liveStepsSubscription?.cancel();

    await _historySubscription?.cancel();

    return super.close();
  }
}
