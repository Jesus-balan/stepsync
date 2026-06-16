import '../../domain/entities/step_entity.dart';

class StepModel extends StepEntity {
  const StepModel({
    super.id,
    required super.date,
    required super.steps,
    required super.userId,
    super.synced,
    super.type,
  });

  factory StepModel.fromEntity(StepEntity entity) {
    return StepModel(
      id: entity.id,
      date: entity.date,
      steps: entity.steps,
      synced: entity.synced,
      type: entity.type,
      userId: entity.userId,
    );
  }

  /// From Drift database row map
  factory StepModel.fromMap(Map<String, dynamic> map) {
    return StepModel(
      id: map['id'] as int?,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      steps: map['steps'] as int,
      synced: (map['synced'] as int) == 1,
      type: (map['type'] as String?) == 'health'
          ? StepType.health
          : StepType.live,
      userId: map['userId'] as String? ?? '',
    );
  }

  /// To Firestore JSON
  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'steps': steps,
      'synced': synced,
      'type': type == StepType.health ? 'health' : 'live',
      'userId': userId,
    };
  }
}