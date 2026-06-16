// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $StepRecordsTable extends StepRecords
    with TableInfo<$StepRecordsTable, StepRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StepRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<int> steps = GeneratedColumn<int>(
    'steps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, steps, date, synced];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'step_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<StepRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    } else if (isInserting) {
      context.missing(_stepsMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StepRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StepRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
    );
  }

  @override
  $StepRecordsTable createAlias(String alias) {
    return $StepRecordsTable(attachedDatabase, alias);
  }
}

class StepRecord extends DataClass implements Insertable<StepRecord> {
  final int id;
  final int steps;
  final DateTime date;
  final bool synced;
  const StepRecord({
    required this.id,
    required this.steps,
    required this.date,
    required this.synced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['steps'] = Variable<int>(steps);
    map['date'] = Variable<DateTime>(date);
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  StepRecordsCompanion toCompanion(bool nullToAbsent) {
    return StepRecordsCompanion(
      id: Value(id),
      steps: Value(steps),
      date: Value(date),
      synced: Value(synced),
    );
  }

  factory StepRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StepRecord(
      id: serializer.fromJson<int>(json['id']),
      steps: serializer.fromJson<int>(json['steps']),
      date: serializer.fromJson<DateTime>(json['date']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'steps': serializer.toJson<int>(steps),
      'date': serializer.toJson<DateTime>(date),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  StepRecord copyWith({int? id, int? steps, DateTime? date, bool? synced}) =>
      StepRecord(
        id: id ?? this.id,
        steps: steps ?? this.steps,
        date: date ?? this.date,
        synced: synced ?? this.synced,
      );
  StepRecord copyWithCompanion(StepRecordsCompanion data) {
    return StepRecord(
      id: data.id.present ? data.id.value : this.id,
      steps: data.steps.present ? data.steps.value : this.steps,
      date: data.date.present ? data.date.value : this.date,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StepRecord(')
          ..write('id: $id, ')
          ..write('steps: $steps, ')
          ..write('date: $date, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, steps, date, synced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StepRecord &&
          other.id == this.id &&
          other.steps == this.steps &&
          other.date == this.date &&
          other.synced == this.synced);
}

class StepRecordsCompanion extends UpdateCompanion<StepRecord> {
  final Value<int> id;
  final Value<int> steps;
  final Value<DateTime> date;
  final Value<bool> synced;
  const StepRecordsCompanion({
    this.id = const Value.absent(),
    this.steps = const Value.absent(),
    this.date = const Value.absent(),
    this.synced = const Value.absent(),
  });
  StepRecordsCompanion.insert({
    this.id = const Value.absent(),
    required int steps,
    required DateTime date,
    this.synced = const Value.absent(),
  }) : steps = Value(steps),
       date = Value(date);
  static Insertable<StepRecord> custom({
    Expression<int>? id,
    Expression<int>? steps,
    Expression<DateTime>? date,
    Expression<bool>? synced,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (steps != null) 'steps': steps,
      if (date != null) 'date': date,
      if (synced != null) 'synced': synced,
    });
  }

  StepRecordsCompanion copyWith({
    Value<int>? id,
    Value<int>? steps,
    Value<DateTime>? date,
    Value<bool>? synced,
  }) {
    return StepRecordsCompanion(
      id: id ?? this.id,
      steps: steps ?? this.steps,
      date: date ?? this.date,
      synced: synced ?? this.synced,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (steps.present) {
      map['steps'] = Variable<int>(steps.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StepRecordsCompanion(')
          ..write('id: $id, ')
          ..write('steps: $steps, ')
          ..write('date: $date, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StepRecordsTable stepRecords = $StepRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [stepRecords];
}

typedef $$StepRecordsTableCreateCompanionBuilder =
    StepRecordsCompanion Function({
      Value<int> id,
      required int steps,
      required DateTime date,
      Value<bool> synced,
    });
typedef $$StepRecordsTableUpdateCompanionBuilder =
    StepRecordsCompanion Function({
      Value<int> id,
      Value<int> steps,
      Value<DateTime> date,
      Value<bool> synced,
    });

class $$StepRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $StepRecordsTable> {
  $$StepRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StepRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $StepRecordsTable> {
  $$StepRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StepRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StepRecordsTable> {
  $$StepRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$StepRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StepRecordsTable,
          StepRecord,
          $$StepRecordsTableFilterComposer,
          $$StepRecordsTableOrderingComposer,
          $$StepRecordsTableAnnotationComposer,
          $$StepRecordsTableCreateCompanionBuilder,
          $$StepRecordsTableUpdateCompanionBuilder,
          (
            StepRecord,
            BaseReferences<_$AppDatabase, $StepRecordsTable, StepRecord>,
          ),
          StepRecord,
          PrefetchHooks Function()
        > {
  $$StepRecordsTableTableManager(_$AppDatabase db, $StepRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StepRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StepRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StepRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> steps = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<bool> synced = const Value.absent(),
              }) => StepRecordsCompanion(
                id: id,
                steps: steps,
                date: date,
                synced: synced,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int steps,
                required DateTime date,
                Value<bool> synced = const Value.absent(),
              }) => StepRecordsCompanion.insert(
                id: id,
                steps: steps,
                date: date,
                synced: synced,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StepRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StepRecordsTable,
      StepRecord,
      $$StepRecordsTableFilterComposer,
      $$StepRecordsTableOrderingComposer,
      $$StepRecordsTableAnnotationComposer,
      $$StepRecordsTableCreateCompanionBuilder,
      $$StepRecordsTableUpdateCompanionBuilder,
      (
        StepRecord,
        BaseReferences<_$AppDatabase, $StepRecordsTable, StepRecord>,
      ),
      StepRecord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StepRecordsTableTableManager get stepRecords =>
      $$StepRecordsTableTableManager(_db, _db.stepRecords);
}
