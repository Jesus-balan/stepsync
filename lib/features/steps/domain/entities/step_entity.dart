enum StepType { live, health }

class StepEntity {
  final int? id;
  final DateTime date;
  final int steps;
  final bool synced;

  final StepType type;

  final String userId;

  const StepEntity({
    this.id,
    required this.date,
    required this.steps,
    required this.userId,
    this.synced = false,
    this.type = StepType.live,
  });

  StepEntity copyWith({
    int? id,
    DateTime? date,
    int? steps,
    bool? synced,
    StepType? type,
    String? userId,
  }) {
    return StepEntity(
      id: id ?? this.id,
      date: date ?? this.date,
      steps: steps ?? this.steps,
      synced: synced ?? this.synced,
      type: type ?? this.type,
      userId: userId ?? this.userId,
    );
  }
}