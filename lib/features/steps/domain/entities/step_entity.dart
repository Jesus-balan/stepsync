class StepEntity {
  final int? id;
  final DateTime date;
  final int steps;
  final bool synced;

  const StepEntity({
    this.id,
    required this.date,
    required this.steps,
    this.synced = false,
  });

  StepEntity copyWith({
    int? id,
    DateTime? date,
    int? steps,
    bool? synced,
  }) {
    return StepEntity(
      id: id ?? this.id,
      date: date ?? this.date,
      steps: steps ?? this.steps,
      synced: synced ?? this.synced,
    );
  }
}