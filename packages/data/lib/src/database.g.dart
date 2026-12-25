// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $TasksTable extends Tasks with TableInfo<$TasksTable, TaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lineMeta = const VerificationMeta('line');
  @override
  late final GeneratedColumn<String> line = GeneratedColumn<String>(
    'line',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TaskStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(TaskStatus.open.name),
      ).withConverter<TaskStatus>($TasksTable.$converterstatus);
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueMeta = const VerificationMeta('due');
  @override
  late final GeneratedColumn<String> due = GeneratedColumn<String>(
    'due',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMinMeta = const VerificationMeta(
    'durationMin',
  );
  @override
  late final GeneratedColumn<int> durationMin = GeneratedColumn<int>(
    'duration_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _winStartMinMeta = const VerificationMeta(
    'winStartMin',
  );
  @override
  late final GeneratedColumn<int> winStartMin = GeneratedColumn<int>(
    'win_start_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _winEndMinMeta = const VerificationMeta(
    'winEndMin',
  );
  @override
  late final GeneratedColumn<int> winEndMin = GeneratedColumn<int>(
    'win_end_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placeMeta = const VerificationMeta('place');
  @override
  late final GeneratedColumn<String> place = GeneratedColumn<String>(
    'place',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _travelModeMeta = const VerificationMeta(
    'travelMode',
  );
  @override
  late final GeneratedColumn<int> travelMode = GeneratedColumn<int>(
    'travel_mode',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _splittableMeta = const VerificationMeta(
    'splittable',
  );
  @override
  late final GeneratedColumn<bool> splittable = GeneratedColumn<bool>(
    'splittable',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("splittable" IN (0, 1))',
    ),
  );
  static const VerificationMeta _ownedMeta = const VerificationMeta('owned');
  @override
  late final GeneratedColumn<bool> owned = GeneratedColumn<bool>(
    'owned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("owned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    line,
    status,
    priority,
    due,
    durationMin,
    winStartMin,
    winEndMin,
    place,
    travelMode,
    splittable,
    owned,
    createdAt,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('line')) {
      context.handle(
        _lineMeta,
        line.isAcceptableOrUnknown(data['line']!, _lineMeta),
      );
    } else if (isInserting) {
      context.missing(_lineMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('due')) {
      context.handle(
        _dueMeta,
        due.isAcceptableOrUnknown(data['due']!, _dueMeta),
      );
    }
    if (data.containsKey('duration_min')) {
      context.handle(
        _durationMinMeta,
        durationMin.isAcceptableOrUnknown(
          data['duration_min']!,
          _durationMinMeta,
        ),
      );
    }
    if (data.containsKey('win_start_min')) {
      context.handle(
        _winStartMinMeta,
        winStartMin.isAcceptableOrUnknown(
          data['win_start_min']!,
          _winStartMinMeta,
        ),
      );
    }
    if (data.containsKey('win_end_min')) {
      context.handle(
        _winEndMinMeta,
        winEndMin.isAcceptableOrUnknown(data['win_end_min']!, _winEndMinMeta),
      );
    }
    if (data.containsKey('place')) {
      context.handle(
        _placeMeta,
        place.isAcceptableOrUnknown(data['place']!, _placeMeta),
      );
    }
    if (data.containsKey('travel_mode')) {
      context.handle(
        _travelModeMeta,
        travelMode.isAcceptableOrUnknown(data['travel_mode']!, _travelModeMeta),
      );
    }
    if (data.containsKey('splittable')) {
      context.handle(
        _splittableMeta,
        splittable.isAcceptableOrUnknown(data['splittable']!, _splittableMeta),
      );
    }
    if (data.containsKey('owned')) {
      context.handle(
        _ownedMeta,
        owned.isAcceptableOrUnknown(data['owned']!, _ownedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      line: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}line'],
      )!,
      status: $TasksTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      ),
      due: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due'],
      ),
      durationMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_min'],
      ),
      winStartMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}win_start_min'],
      ),
      winEndMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}win_end_min'],
      ),
      place: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place'],
      ),
      travelMode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}travel_mode'],
      ),
      splittable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}splittable'],
      ),
      owned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}owned'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TaskStatus, String, String> $converterstatus =
      const EnumNameConverter<TaskStatus>(TaskStatus.values);
}

class TaskRow extends DataClass implements Insertable<TaskRow> {
  final String id;
  final String line;
  final TaskStatus status;
  final String? priority;
  final String? due;
  final int? durationMin;
  final int? winStartMin;
  final int? winEndMin;
  final String? place;
  final int? travelMode;
  final bool? splittable;
  final bool owned;
  final DateTime createdAt;
  final DateTime? completedAt;
  const TaskRow({
    required this.id,
    required this.line,
    required this.status,
    this.priority,
    this.due,
    this.durationMin,
    this.winStartMin,
    this.winEndMin,
    this.place,
    this.travelMode,
    this.splittable,
    required this.owned,
    required this.createdAt,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['line'] = Variable<String>(line);
    {
      map['status'] = Variable<String>(
        $TasksTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || priority != null) {
      map['priority'] = Variable<String>(priority);
    }
    if (!nullToAbsent || due != null) {
      map['due'] = Variable<String>(due);
    }
    if (!nullToAbsent || durationMin != null) {
      map['duration_min'] = Variable<int>(durationMin);
    }
    if (!nullToAbsent || winStartMin != null) {
      map['win_start_min'] = Variable<int>(winStartMin);
    }
    if (!nullToAbsent || winEndMin != null) {
      map['win_end_min'] = Variable<int>(winEndMin);
    }
    if (!nullToAbsent || place != null) {
      map['place'] = Variable<String>(place);
    }
    if (!nullToAbsent || travelMode != null) {
      map['travel_mode'] = Variable<int>(travelMode);
    }
    if (!nullToAbsent || splittable != null) {
      map['splittable'] = Variable<bool>(splittable);
    }
    map['owned'] = Variable<bool>(owned);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      line: Value(line),
      status: Value(status),
      priority: priority == null && nullToAbsent
          ? const Value.absent()
          : Value(priority),
      due: due == null && nullToAbsent ? const Value.absent() : Value(due),
      durationMin: durationMin == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMin),
      winStartMin: winStartMin == null && nullToAbsent
          ? const Value.absent()
          : Value(winStartMin),
      winEndMin: winEndMin == null && nullToAbsent
          ? const Value.absent()
          : Value(winEndMin),
      place: place == null && nullToAbsent
          ? const Value.absent()
          : Value(place),
      travelMode: travelMode == null && nullToAbsent
          ? const Value.absent()
          : Value(travelMode),
      splittable: splittable == null && nullToAbsent
          ? const Value.absent()
          : Value(splittable),
      owned: Value(owned),
      createdAt: Value(createdAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory TaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskRow(
      id: serializer.fromJson<String>(json['id']),
      line: serializer.fromJson<String>(json['line']),
      status: $TasksTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      priority: serializer.fromJson<String?>(json['priority']),
      due: serializer.fromJson<String?>(json['due']),
      durationMin: serializer.fromJson<int?>(json['durationMin']),
      winStartMin: serializer.fromJson<int?>(json['winStartMin']),
      winEndMin: serializer.fromJson<int?>(json['winEndMin']),
      place: serializer.fromJson<String?>(json['place']),
      travelMode: serializer.fromJson<int?>(json['travelMode']),
      splittable: serializer.fromJson<bool?>(json['splittable']),
      owned: serializer.fromJson<bool>(json['owned']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'line': serializer.toJson<String>(line),
      'status': serializer.toJson<String>(
        $TasksTable.$converterstatus.toJson(status),
      ),
      'priority': serializer.toJson<String?>(priority),
      'due': serializer.toJson<String?>(due),
      'durationMin': serializer.toJson<int?>(durationMin),
      'winStartMin': serializer.toJson<int?>(winStartMin),
      'winEndMin': serializer.toJson<int?>(winEndMin),
      'place': serializer.toJson<String?>(place),
      'travelMode': serializer.toJson<int?>(travelMode),
      'splittable': serializer.toJson<bool?>(splittable),
      'owned': serializer.toJson<bool>(owned),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  TaskRow copyWith({
    String? id,
    String? line,
    TaskStatus? status,
    Value<String?> priority = const Value.absent(),
    Value<String?> due = const Value.absent(),
    Value<int?> durationMin = const Value.absent(),
    Value<int?> winStartMin = const Value.absent(),
    Value<int?> winEndMin = const Value.absent(),
    Value<String?> place = const Value.absent(),
    Value<int?> travelMode = const Value.absent(),
    Value<bool?> splittable = const Value.absent(),
    bool? owned,
    DateTime? createdAt,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => TaskRow(
    id: id ?? this.id,
    line: line ?? this.line,
    status: status ?? this.status,
    priority: priority.present ? priority.value : this.priority,
    due: due.present ? due.value : this.due,
    durationMin: durationMin.present ? durationMin.value : this.durationMin,
    winStartMin: winStartMin.present ? winStartMin.value : this.winStartMin,
    winEndMin: winEndMin.present ? winEndMin.value : this.winEndMin,
    place: place.present ? place.value : this.place,
    travelMode: travelMode.present ? travelMode.value : this.travelMode,
    splittable: splittable.present ? splittable.value : this.splittable,
    owned: owned ?? this.owned,
    createdAt: createdAt ?? this.createdAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  TaskRow copyWithCompanion(TasksCompanion data) {
    return TaskRow(
      id: data.id.present ? data.id.value : this.id,
      line: data.line.present ? data.line.value : this.line,
      status: data.status.present ? data.status.value : this.status,
      priority: data.priority.present ? data.priority.value : this.priority,
      due: data.due.present ? data.due.value : this.due,
      durationMin: data.durationMin.present
          ? data.durationMin.value
          : this.durationMin,
      winStartMin: data.winStartMin.present
          ? data.winStartMin.value
          : this.winStartMin,
      winEndMin: data.winEndMin.present ? data.winEndMin.value : this.winEndMin,
      place: data.place.present ? data.place.value : this.place,
      travelMode: data.travelMode.present
          ? data.travelMode.value
          : this.travelMode,
      splittable: data.splittable.present
          ? data.splittable.value
          : this.splittable,
      owned: data.owned.present ? data.owned.value : this.owned,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskRow(')
          ..write('id: $id, ')
          ..write('line: $line, ')
          ..write('status: $status, ')
          ..write('priority: $priority, ')
          ..write('due: $due, ')
          ..write('durationMin: $durationMin, ')
          ..write('winStartMin: $winStartMin, ')
          ..write('winEndMin: $winEndMin, ')
          ..write('place: $place, ')
          ..write('travelMode: $travelMode, ')
          ..write('splittable: $splittable, ')
          ..write('owned: $owned, ')
          ..write('createdAt: $createdAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    line,
    status,
    priority,
    due,
    durationMin,
    winStartMin,
    winEndMin,
    place,
    travelMode,
    splittable,
    owned,
    createdAt,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskRow &&
          other.id == this.id &&
          other.line == this.line &&
          other.status == this.status &&
          other.priority == this.priority &&
          other.due == this.due &&
          other.durationMin == this.durationMin &&
          other.winStartMin == this.winStartMin &&
          other.winEndMin == this.winEndMin &&
          other.place == this.place &&
          other.travelMode == this.travelMode &&
          other.splittable == this.splittable &&
          other.owned == this.owned &&
          other.createdAt == this.createdAt &&
          other.completedAt == this.completedAt);
}

class TasksCompanion extends UpdateCompanion<TaskRow> {
  final Value<String> id;
  final Value<String> line;
  final Value<TaskStatus> status;
  final Value<String?> priority;
  final Value<String?> due;
  final Value<int?> durationMin;
  final Value<int?> winStartMin;
  final Value<int?> winEndMin;
  final Value<String?> place;
  final Value<int?> travelMode;
  final Value<bool?> splittable;
  final Value<bool> owned;
  final Value<DateTime> createdAt;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.line = const Value.absent(),
    this.status = const Value.absent(),
    this.priority = const Value.absent(),
    this.due = const Value.absent(),
    this.durationMin = const Value.absent(),
    this.winStartMin = const Value.absent(),
    this.winEndMin = const Value.absent(),
    this.place = const Value.absent(),
    this.travelMode = const Value.absent(),
    this.splittable = const Value.absent(),
    this.owned = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    required String line,
    this.status = const Value.absent(),
    this.priority = const Value.absent(),
    this.due = const Value.absent(),
    this.durationMin = const Value.absent(),
    this.winStartMin = const Value.absent(),
    this.winEndMin = const Value.absent(),
    this.place = const Value.absent(),
    this.travelMode = const Value.absent(),
    this.splittable = const Value.absent(),
    this.owned = const Value.absent(),
    required DateTime createdAt,
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       line = Value(line),
       createdAt = Value(createdAt);
  static Insertable<TaskRow> custom({
    Expression<String>? id,
    Expression<String>? line,
    Expression<String>? status,
    Expression<String>? priority,
    Expression<String>? due,
    Expression<int>? durationMin,
    Expression<int>? winStartMin,
    Expression<int>? winEndMin,
    Expression<String>? place,
    Expression<int>? travelMode,
    Expression<bool>? splittable,
    Expression<bool>? owned,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (line != null) 'line': line,
      if (status != null) 'status': status,
      if (priority != null) 'priority': priority,
      if (due != null) 'due': due,
      if (durationMin != null) 'duration_min': durationMin,
      if (winStartMin != null) 'win_start_min': winStartMin,
      if (winEndMin != null) 'win_end_min': winEndMin,
      if (place != null) 'place': place,
      if (travelMode != null) 'travel_mode': travelMode,
      if (splittable != null) 'splittable': splittable,
      if (owned != null) 'owned': owned,
      if (createdAt != null) 'created_at': createdAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<String>? line,
    Value<TaskStatus>? status,
    Value<String?>? priority,
    Value<String?>? due,
    Value<int?>? durationMin,
    Value<int?>? winStartMin,
    Value<int?>? winEndMin,
    Value<String?>? place,
    Value<int?>? travelMode,
    Value<bool?>? splittable,
    Value<bool>? owned,
    Value<DateTime>? createdAt,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      line: line ?? this.line,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      due: due ?? this.due,
      durationMin: durationMin ?? this.durationMin,
      winStartMin: winStartMin ?? this.winStartMin,
      winEndMin: winEndMin ?? this.winEndMin,
      place: place ?? this.place,
      travelMode: travelMode ?? this.travelMode,
      splittable: splittable ?? this.splittable,
      owned: owned ?? this.owned,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (line.present) {
      map['line'] = Variable<String>(line.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $TasksTable.$converterstatus.toSql(status.value),
      );
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (due.present) {
      map['due'] = Variable<String>(due.value);
    }
    if (durationMin.present) {
      map['duration_min'] = Variable<int>(durationMin.value);
    }
    if (winStartMin.present) {
      map['win_start_min'] = Variable<int>(winStartMin.value);
    }
    if (winEndMin.present) {
      map['win_end_min'] = Variable<int>(winEndMin.value);
    }
    if (place.present) {
      map['place'] = Variable<String>(place.value);
    }
    if (travelMode.present) {
      map['travel_mode'] = Variable<int>(travelMode.value);
    }
    if (splittable.present) {
      map['splittable'] = Variable<bool>(splittable.value);
    }
    if (owned.present) {
      map['owned'] = Variable<bool>(owned.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('line: $line, ')
          ..write('status: $status, ')
          ..write('priority: $priority, ')
          ..write('due: $due, ')
          ..write('durationMin: $durationMin, ')
          ..write('winStartMin: $winStartMin, ')
          ..write('winEndMin: $winEndMin, ')
          ..write('place: $place, ')
          ..write('travelMode: $travelMode, ')
          ..write('splittable: $splittable, ')
          ..write('owned: $owned, ')
          ..write('createdAt: $createdAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaskTagsTable extends TaskTags
    with TableInfo<$TaskTagsTable, TaskTagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES tasks (id) ON DELETE CASCADE',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [taskId, kind, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskTagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {taskId, kind, value};
  @override
  TaskTagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskTagRow(
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $TaskTagsTable createAlias(String alias) {
    return $TaskTagsTable(attachedDatabase, alias);
  }
}

class TaskTagRow extends DataClass implements Insertable<TaskTagRow> {
  final String taskId;
  final String kind;
  final String value;
  const TaskTagRow({
    required this.taskId,
    required this.kind,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['task_id'] = Variable<String>(taskId);
    map['kind'] = Variable<String>(kind);
    map['value'] = Variable<String>(value);
    return map;
  }

  TaskTagsCompanion toCompanion(bool nullToAbsent) {
    return TaskTagsCompanion(
      taskId: Value(taskId),
      kind: Value(kind),
      value: Value(value),
    );
  }

  factory TaskTagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskTagRow(
      taskId: serializer.fromJson<String>(json['taskId']),
      kind: serializer.fromJson<String>(json['kind']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'taskId': serializer.toJson<String>(taskId),
      'kind': serializer.toJson<String>(kind),
      'value': serializer.toJson<String>(value),
    };
  }

  TaskTagRow copyWith({String? taskId, String? kind, String? value}) =>
      TaskTagRow(
        taskId: taskId ?? this.taskId,
        kind: kind ?? this.kind,
        value: value ?? this.value,
      );
  TaskTagRow copyWithCompanion(TaskTagsCompanion data) {
    return TaskTagRow(
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      kind: data.kind.present ? data.kind.value : this.kind,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskTagRow(')
          ..write('taskId: $taskId, ')
          ..write('kind: $kind, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(taskId, kind, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskTagRow &&
          other.taskId == this.taskId &&
          other.kind == this.kind &&
          other.value == this.value);
}

class TaskTagsCompanion extends UpdateCompanion<TaskTagRow> {
  final Value<String> taskId;
  final Value<String> kind;
  final Value<String> value;
  final Value<int> rowid;
  const TaskTagsCompanion({
    this.taskId = const Value.absent(),
    this.kind = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskTagsCompanion.insert({
    required String taskId,
    required String kind,
    required String value,
    this.rowid = const Value.absent(),
  }) : taskId = Value(taskId),
       kind = Value(kind),
       value = Value(value);
  static Insertable<TaskTagRow> custom({
    Expression<String>? taskId,
    Expression<String>? kind,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (taskId != null) 'task_id': taskId,
      if (kind != null) 'kind': kind,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskTagsCompanion copyWith({
    Value<String>? taskId,
    Value<String>? kind,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return TaskTagsCompanion(
      taskId: taskId ?? this.taskId,
      kind: kind ?? this.kind,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskTagsCompanion(')
          ..write('taskId: $taskId, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlacementsTable extends Placements
    with TableInfo<$PlacementsTable, PlacementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlacementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES tasks (id) ON DELETE CASCADE',
  );
  static const VerificationMeta _chunkIdxMeta = const VerificationMeta(
    'chunkIdx',
  );
  @override
  late final GeneratedColumn<int> chunkIdx = GeneratedColumn<int>(
    'chunk_idx',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chunkCountMeta = const VerificationMeta(
    'chunkCount',
  );
  @override
  late final GeneratedColumn<int> chunkCount = GeneratedColumn<int>(
    'chunk_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startAtMeta = const VerificationMeta(
    'startAt',
  );
  @override
  late final GeneratedColumn<DateTime> startAt = GeneratedColumn<DateTime>(
    'start_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAtMeta = const VerificationMeta('endAt');
  @override
  late final GeneratedColumn<DateTime> endAt = GeneratedColumn<DateTime>(
    'end_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotsMeta = const VerificationMeta('slots');
  @override
  late final GeneratedColumn<int> slots = GeneratedColumn<int>(
    'slots',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PlacementState, String> state =
      GeneratedColumn<String>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PlacementState>($PlacementsTable.$converterstate);
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    taskId,
    chunkIdx,
    chunkCount,
    startAt,
    endAt,
    slots,
    state,
    pinned,
    eventId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'placements';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlacementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('chunk_idx')) {
      context.handle(
        _chunkIdxMeta,
        chunkIdx.isAcceptableOrUnknown(data['chunk_idx']!, _chunkIdxMeta),
      );
    } else if (isInserting) {
      context.missing(_chunkIdxMeta);
    }
    if (data.containsKey('chunk_count')) {
      context.handle(
        _chunkCountMeta,
        chunkCount.isAcceptableOrUnknown(data['chunk_count']!, _chunkCountMeta),
      );
    } else if (isInserting) {
      context.missing(_chunkCountMeta);
    }
    if (data.containsKey('start_at')) {
      context.handle(
        _startAtMeta,
        startAt.isAcceptableOrUnknown(data['start_at']!, _startAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startAtMeta);
    }
    if (data.containsKey('end_at')) {
      context.handle(
        _endAtMeta,
        endAt.isAcceptableOrUnknown(data['end_at']!, _endAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endAtMeta);
    }
    if (data.containsKey('slots')) {
      context.handle(
        _slotsMeta,
        slots.isAcceptableOrUnknown(data['slots']!, _slotsMeta),
      );
    } else if (isInserting) {
      context.missing(_slotsMeta);
    }
    if (data.containsKey('pinned')) {
      context.handle(
        _pinnedMeta,
        pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlacementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlacementRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      chunkIdx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chunk_idx'],
      )!,
      chunkCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chunk_count'],
      )!,
      startAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_at'],
      )!,
      endAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_at'],
      )!,
      slots: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slots'],
      )!,
      state: $PlacementsTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state'],
        )!,
      ),
      pinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pinned'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      ),
    );
  }

  @override
  $PlacementsTable createAlias(String alias) {
    return $PlacementsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PlacementState, String, String> $converterstate =
      const EnumNameConverter<PlacementState>(PlacementState.values);
}

class PlacementRow extends DataClass implements Insertable<PlacementRow> {
  final int id;
  final String taskId;
  final int chunkIdx;
  final int chunkCount;
  final DateTime startAt;
  final DateTime endAt;
  final int slots;
  final PlacementState state;
  final bool pinned;
  final String? eventId;
  const PlacementRow({
    required this.id,
    required this.taskId,
    required this.chunkIdx,
    required this.chunkCount,
    required this.startAt,
    required this.endAt,
    required this.slots,
    required this.state,
    required this.pinned,
    this.eventId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['task_id'] = Variable<String>(taskId);
    map['chunk_idx'] = Variable<int>(chunkIdx);
    map['chunk_count'] = Variable<int>(chunkCount);
    map['start_at'] = Variable<DateTime>(startAt);
    map['end_at'] = Variable<DateTime>(endAt);
    map['slots'] = Variable<int>(slots);
    {
      map['state'] = Variable<String>(
        $PlacementsTable.$converterstate.toSql(state),
      );
    }
    map['pinned'] = Variable<bool>(pinned);
    if (!nullToAbsent || eventId != null) {
      map['event_id'] = Variable<String>(eventId);
    }
    return map;
  }

  PlacementsCompanion toCompanion(bool nullToAbsent) {
    return PlacementsCompanion(
      id: Value(id),
      taskId: Value(taskId),
      chunkIdx: Value(chunkIdx),
      chunkCount: Value(chunkCount),
      startAt: Value(startAt),
      endAt: Value(endAt),
      slots: Value(slots),
      state: Value(state),
      pinned: Value(pinned),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
    );
  }

  factory PlacementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlacementRow(
      id: serializer.fromJson<int>(json['id']),
      taskId: serializer.fromJson<String>(json['taskId']),
      chunkIdx: serializer.fromJson<int>(json['chunkIdx']),
      chunkCount: serializer.fromJson<int>(json['chunkCount']),
      startAt: serializer.fromJson<DateTime>(json['startAt']),
      endAt: serializer.fromJson<DateTime>(json['endAt']),
      slots: serializer.fromJson<int>(json['slots']),
      state: $PlacementsTable.$converterstate.fromJson(
        serializer.fromJson<String>(json['state']),
      ),
      pinned: serializer.fromJson<bool>(json['pinned']),
      eventId: serializer.fromJson<String?>(json['eventId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'taskId': serializer.toJson<String>(taskId),
      'chunkIdx': serializer.toJson<int>(chunkIdx),
      'chunkCount': serializer.toJson<int>(chunkCount),
      'startAt': serializer.toJson<DateTime>(startAt),
      'endAt': serializer.toJson<DateTime>(endAt),
      'slots': serializer.toJson<int>(slots),
      'state': serializer.toJson<String>(
        $PlacementsTable.$converterstate.toJson(state),
      ),
      'pinned': serializer.toJson<bool>(pinned),
      'eventId': serializer.toJson<String?>(eventId),
    };
  }

  PlacementRow copyWith({
    int? id,
    String? taskId,
    int? chunkIdx,
    int? chunkCount,
    DateTime? startAt,
    DateTime? endAt,
    int? slots,
    PlacementState? state,
    bool? pinned,
    Value<String?> eventId = const Value.absent(),
  }) => PlacementRow(
    id: id ?? this.id,
    taskId: taskId ?? this.taskId,
    chunkIdx: chunkIdx ?? this.chunkIdx,
    chunkCount: chunkCount ?? this.chunkCount,
    startAt: startAt ?? this.startAt,
    endAt: endAt ?? this.endAt,
    slots: slots ?? this.slots,
    state: state ?? this.state,
    pinned: pinned ?? this.pinned,
    eventId: eventId.present ? eventId.value : this.eventId,
  );
  PlacementRow copyWithCompanion(PlacementsCompanion data) {
    return PlacementRow(
      id: data.id.present ? data.id.value : this.id,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      chunkIdx: data.chunkIdx.present ? data.chunkIdx.value : this.chunkIdx,
      chunkCount: data.chunkCount.present
          ? data.chunkCount.value
          : this.chunkCount,
      startAt: data.startAt.present ? data.startAt.value : this.startAt,
      endAt: data.endAt.present ? data.endAt.value : this.endAt,
      slots: data.slots.present ? data.slots.value : this.slots,
      state: data.state.present ? data.state.value : this.state,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlacementRow(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('chunkIdx: $chunkIdx, ')
          ..write('chunkCount: $chunkCount, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('slots: $slots, ')
          ..write('state: $state, ')
          ..write('pinned: $pinned, ')
          ..write('eventId: $eventId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    taskId,
    chunkIdx,
    chunkCount,
    startAt,
    endAt,
    slots,
    state,
    pinned,
    eventId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlacementRow &&
          other.id == this.id &&
          other.taskId == this.taskId &&
          other.chunkIdx == this.chunkIdx &&
          other.chunkCount == this.chunkCount &&
          other.startAt == this.startAt &&
          other.endAt == this.endAt &&
          other.slots == this.slots &&
          other.state == this.state &&
          other.pinned == this.pinned &&
          other.eventId == this.eventId);
}

class PlacementsCompanion extends UpdateCompanion<PlacementRow> {
  final Value<int> id;
  final Value<String> taskId;
  final Value<int> chunkIdx;
  final Value<int> chunkCount;
  final Value<DateTime> startAt;
  final Value<DateTime> endAt;
  final Value<int> slots;
  final Value<PlacementState> state;
  final Value<bool> pinned;
  final Value<String?> eventId;
  const PlacementsCompanion({
    this.id = const Value.absent(),
    this.taskId = const Value.absent(),
    this.chunkIdx = const Value.absent(),
    this.chunkCount = const Value.absent(),
    this.startAt = const Value.absent(),
    this.endAt = const Value.absent(),
    this.slots = const Value.absent(),
    this.state = const Value.absent(),
    this.pinned = const Value.absent(),
    this.eventId = const Value.absent(),
  });
  PlacementsCompanion.insert({
    this.id = const Value.absent(),
    required String taskId,
    required int chunkIdx,
    required int chunkCount,
    required DateTime startAt,
    required DateTime endAt,
    required int slots,
    required PlacementState state,
    this.pinned = const Value.absent(),
    this.eventId = const Value.absent(),
  }) : taskId = Value(taskId),
       chunkIdx = Value(chunkIdx),
       chunkCount = Value(chunkCount),
       startAt = Value(startAt),
       endAt = Value(endAt),
       slots = Value(slots),
       state = Value(state);
  static Insertable<PlacementRow> custom({
    Expression<int>? id,
    Expression<String>? taskId,
    Expression<int>? chunkIdx,
    Expression<int>? chunkCount,
    Expression<DateTime>? startAt,
    Expression<DateTime>? endAt,
    Expression<int>? slots,
    Expression<String>? state,
    Expression<bool>? pinned,
    Expression<String>? eventId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (taskId != null) 'task_id': taskId,
      if (chunkIdx != null) 'chunk_idx': chunkIdx,
      if (chunkCount != null) 'chunk_count': chunkCount,
      if (startAt != null) 'start_at': startAt,
      if (endAt != null) 'end_at': endAt,
      if (slots != null) 'slots': slots,
      if (state != null) 'state': state,
      if (pinned != null) 'pinned': pinned,
      if (eventId != null) 'event_id': eventId,
    });
  }

  PlacementsCompanion copyWith({
    Value<int>? id,
    Value<String>? taskId,
    Value<int>? chunkIdx,
    Value<int>? chunkCount,
    Value<DateTime>? startAt,
    Value<DateTime>? endAt,
    Value<int>? slots,
    Value<PlacementState>? state,
    Value<bool>? pinned,
    Value<String?>? eventId,
  }) {
    return PlacementsCompanion(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      chunkIdx: chunkIdx ?? this.chunkIdx,
      chunkCount: chunkCount ?? this.chunkCount,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      slots: slots ?? this.slots,
      state: state ?? this.state,
      pinned: pinned ?? this.pinned,
      eventId: eventId ?? this.eventId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (chunkIdx.present) {
      map['chunk_idx'] = Variable<int>(chunkIdx.value);
    }
    if (chunkCount.present) {
      map['chunk_count'] = Variable<int>(chunkCount.value);
    }
    if (startAt.present) {
      map['start_at'] = Variable<DateTime>(startAt.value);
    }
    if (endAt.present) {
      map['end_at'] = Variable<DateTime>(endAt.value);
    }
    if (slots.present) {
      map['slots'] = Variable<int>(slots.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(
        $PlacementsTable.$converterstate.toSql(state.value),
      );
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlacementsCompanion(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('chunkIdx: $chunkIdx, ')
          ..write('chunkCount: $chunkCount, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('slots: $slots, ')
          ..write('state: $state, ')
          ..write('pinned: $pinned, ')
          ..write('eventId: $eventId')
          ..write(')'))
        .toString();
  }
}

class $CalendarEventsTable extends CalendarEvents
    with TableInfo<$CalendarEventsTable, EventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalendarEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _calendarIdMeta = const VerificationMeta(
    'calendarId',
  );
  @override
  late final GeneratedColumn<String> calendarId = GeneratedColumn<String>(
    'calendar_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startAtMeta = const VerificationMeta(
    'startAt',
  );
  @override
  late final GeneratedColumn<DateTime> startAt = GeneratedColumn<DateTime>(
    'start_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAtMeta = const VerificationMeta('endAt');
  @override
  late final GeneratedColumn<DateTime> endAt = GeneratedColumn<DateTime>(
    'end_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Ownership, String> ownership =
      GeneratedColumn<String>(
        'ownership',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Ownership>($CalendarEventsTable.$converterownership);
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
    'etag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentSigMeta = const VerificationMeta(
    'contentSig',
  );
  @override
  late final GeneratedColumn<String> contentSig = GeneratedColumn<String>(
    'content_sig',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    calendarId,
    startAt,
    endAt,
    title,
    location,
    ownership,
    etag,
    updatedAt,
    taskId,
    contentSig,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calendar_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('calendar_id')) {
      context.handle(
        _calendarIdMeta,
        calendarId.isAcceptableOrUnknown(data['calendar_id']!, _calendarIdMeta),
      );
    } else if (isInserting) {
      context.missing(_calendarIdMeta);
    }
    if (data.containsKey('start_at')) {
      context.handle(
        _startAtMeta,
        startAt.isAcceptableOrUnknown(data['start_at']!, _startAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startAtMeta);
    }
    if (data.containsKey('end_at')) {
      context.handle(
        _endAtMeta,
        endAt.isAcceptableOrUnknown(data['end_at']!, _endAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endAtMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('etag')) {
      context.handle(
        _etagMeta,
        etag.isAcceptableOrUnknown(data['etag']!, _etagMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    }
    if (data.containsKey('content_sig')) {
      context.handle(
        _contentSigMeta,
        contentSig.isAcceptableOrUnknown(data['content_sig']!, _contentSigMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id, calendarId};
  @override
  EventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      calendarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calendar_id'],
      )!,
      startAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_at'],
      )!,
      endAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_at'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      ownership: $CalendarEventsTable.$converterownership.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ownership'],
        )!,
      ),
      etag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etag'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      ),
      contentSig: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_sig'],
      ),
    );
  }

  @override
  $CalendarEventsTable createAlias(String alias) {
    return $CalendarEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Ownership, String, String> $converterownership =
      const EnumNameConverter<Ownership>(Ownership.values);
}

class EventRow extends DataClass implements Insertable<EventRow> {
  final String id;
  final String calendarId;
  final DateTime startAt;
  final DateTime endAt;
  final String title;
  final String? location;
  final Ownership ownership;
  final String? etag;
  final DateTime updatedAt;
  final String? taskId;

  /// A fingerprint of the content the app last wrote to this event. The app
  /// writes an owned event again only when its fingerprint changes.
  final String? contentSig;
  const EventRow({
    required this.id,
    required this.calendarId,
    required this.startAt,
    required this.endAt,
    required this.title,
    this.location,
    required this.ownership,
    this.etag,
    required this.updatedAt,
    this.taskId,
    this.contentSig,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['calendar_id'] = Variable<String>(calendarId);
    map['start_at'] = Variable<DateTime>(startAt);
    map['end_at'] = Variable<DateTime>(endAt);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    {
      map['ownership'] = Variable<String>(
        $CalendarEventsTable.$converterownership.toSql(ownership),
      );
    }
    if (!nullToAbsent || etag != null) {
      map['etag'] = Variable<String>(etag);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || taskId != null) {
      map['task_id'] = Variable<String>(taskId);
    }
    if (!nullToAbsent || contentSig != null) {
      map['content_sig'] = Variable<String>(contentSig);
    }
    return map;
  }

  CalendarEventsCompanion toCompanion(bool nullToAbsent) {
    return CalendarEventsCompanion(
      id: Value(id),
      calendarId: Value(calendarId),
      startAt: Value(startAt),
      endAt: Value(endAt),
      title: Value(title),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      ownership: Value(ownership),
      etag: etag == null && nullToAbsent ? const Value.absent() : Value(etag),
      updatedAt: Value(updatedAt),
      taskId: taskId == null && nullToAbsent
          ? const Value.absent()
          : Value(taskId),
      contentSig: contentSig == null && nullToAbsent
          ? const Value.absent()
          : Value(contentSig),
    );
  }

  factory EventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventRow(
      id: serializer.fromJson<String>(json['id']),
      calendarId: serializer.fromJson<String>(json['calendarId']),
      startAt: serializer.fromJson<DateTime>(json['startAt']),
      endAt: serializer.fromJson<DateTime>(json['endAt']),
      title: serializer.fromJson<String>(json['title']),
      location: serializer.fromJson<String?>(json['location']),
      ownership: $CalendarEventsTable.$converterownership.fromJson(
        serializer.fromJson<String>(json['ownership']),
      ),
      etag: serializer.fromJson<String?>(json['etag']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      taskId: serializer.fromJson<String?>(json['taskId']),
      contentSig: serializer.fromJson<String?>(json['contentSig']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'calendarId': serializer.toJson<String>(calendarId),
      'startAt': serializer.toJson<DateTime>(startAt),
      'endAt': serializer.toJson<DateTime>(endAt),
      'title': serializer.toJson<String>(title),
      'location': serializer.toJson<String?>(location),
      'ownership': serializer.toJson<String>(
        $CalendarEventsTable.$converterownership.toJson(ownership),
      ),
      'etag': serializer.toJson<String?>(etag),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'taskId': serializer.toJson<String?>(taskId),
      'contentSig': serializer.toJson<String?>(contentSig),
    };
  }

  EventRow copyWith({
    String? id,
    String? calendarId,
    DateTime? startAt,
    DateTime? endAt,
    String? title,
    Value<String?> location = const Value.absent(),
    Ownership? ownership,
    Value<String?> etag = const Value.absent(),
    DateTime? updatedAt,
    Value<String?> taskId = const Value.absent(),
    Value<String?> contentSig = const Value.absent(),
  }) => EventRow(
    id: id ?? this.id,
    calendarId: calendarId ?? this.calendarId,
    startAt: startAt ?? this.startAt,
    endAt: endAt ?? this.endAt,
    title: title ?? this.title,
    location: location.present ? location.value : this.location,
    ownership: ownership ?? this.ownership,
    etag: etag.present ? etag.value : this.etag,
    updatedAt: updatedAt ?? this.updatedAt,
    taskId: taskId.present ? taskId.value : this.taskId,
    contentSig: contentSig.present ? contentSig.value : this.contentSig,
  );
  EventRow copyWithCompanion(CalendarEventsCompanion data) {
    return EventRow(
      id: data.id.present ? data.id.value : this.id,
      calendarId: data.calendarId.present
          ? data.calendarId.value
          : this.calendarId,
      startAt: data.startAt.present ? data.startAt.value : this.startAt,
      endAt: data.endAt.present ? data.endAt.value : this.endAt,
      title: data.title.present ? data.title.value : this.title,
      location: data.location.present ? data.location.value : this.location,
      ownership: data.ownership.present ? data.ownership.value : this.ownership,
      etag: data.etag.present ? data.etag.value : this.etag,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      contentSig: data.contentSig.present
          ? data.contentSig.value
          : this.contentSig,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventRow(')
          ..write('id: $id, ')
          ..write('calendarId: $calendarId, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('title: $title, ')
          ..write('location: $location, ')
          ..write('ownership: $ownership, ')
          ..write('etag: $etag, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('taskId: $taskId, ')
          ..write('contentSig: $contentSig')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    calendarId,
    startAt,
    endAt,
    title,
    location,
    ownership,
    etag,
    updatedAt,
    taskId,
    contentSig,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventRow &&
          other.id == this.id &&
          other.calendarId == this.calendarId &&
          other.startAt == this.startAt &&
          other.endAt == this.endAt &&
          other.title == this.title &&
          other.location == this.location &&
          other.ownership == this.ownership &&
          other.etag == this.etag &&
          other.updatedAt == this.updatedAt &&
          other.taskId == this.taskId &&
          other.contentSig == this.contentSig);
}

class CalendarEventsCompanion extends UpdateCompanion<EventRow> {
  final Value<String> id;
  final Value<String> calendarId;
  final Value<DateTime> startAt;
  final Value<DateTime> endAt;
  final Value<String> title;
  final Value<String?> location;
  final Value<Ownership> ownership;
  final Value<String?> etag;
  final Value<DateTime> updatedAt;
  final Value<String?> taskId;
  final Value<String?> contentSig;
  final Value<int> rowid;
  const CalendarEventsCompanion({
    this.id = const Value.absent(),
    this.calendarId = const Value.absent(),
    this.startAt = const Value.absent(),
    this.endAt = const Value.absent(),
    this.title = const Value.absent(),
    this.location = const Value.absent(),
    this.ownership = const Value.absent(),
    this.etag = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.taskId = const Value.absent(),
    this.contentSig = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalendarEventsCompanion.insert({
    required String id,
    required String calendarId,
    required DateTime startAt,
    required DateTime endAt,
    required String title,
    this.location = const Value.absent(),
    required Ownership ownership,
    this.etag = const Value.absent(),
    required DateTime updatedAt,
    this.taskId = const Value.absent(),
    this.contentSig = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       calendarId = Value(calendarId),
       startAt = Value(startAt),
       endAt = Value(endAt),
       title = Value(title),
       ownership = Value(ownership),
       updatedAt = Value(updatedAt);
  static Insertable<EventRow> custom({
    Expression<String>? id,
    Expression<String>? calendarId,
    Expression<DateTime>? startAt,
    Expression<DateTime>? endAt,
    Expression<String>? title,
    Expression<String>? location,
    Expression<String>? ownership,
    Expression<String>? etag,
    Expression<DateTime>? updatedAt,
    Expression<String>? taskId,
    Expression<String>? contentSig,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (calendarId != null) 'calendar_id': calendarId,
      if (startAt != null) 'start_at': startAt,
      if (endAt != null) 'end_at': endAt,
      if (title != null) 'title': title,
      if (location != null) 'location': location,
      if (ownership != null) 'ownership': ownership,
      if (etag != null) 'etag': etag,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (taskId != null) 'task_id': taskId,
      if (contentSig != null) 'content_sig': contentSig,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalendarEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? calendarId,
    Value<DateTime>? startAt,
    Value<DateTime>? endAt,
    Value<String>? title,
    Value<String?>? location,
    Value<Ownership>? ownership,
    Value<String?>? etag,
    Value<DateTime>? updatedAt,
    Value<String?>? taskId,
    Value<String?>? contentSig,
    Value<int>? rowid,
  }) {
    return CalendarEventsCompanion(
      id: id ?? this.id,
      calendarId: calendarId ?? this.calendarId,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      title: title ?? this.title,
      location: location ?? this.location,
      ownership: ownership ?? this.ownership,
      etag: etag ?? this.etag,
      updatedAt: updatedAt ?? this.updatedAt,
      taskId: taskId ?? this.taskId,
      contentSig: contentSig ?? this.contentSig,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (calendarId.present) {
      map['calendar_id'] = Variable<String>(calendarId.value);
    }
    if (startAt.present) {
      map['start_at'] = Variable<DateTime>(startAt.value);
    }
    if (endAt.present) {
      map['end_at'] = Variable<DateTime>(endAt.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (ownership.present) {
      map['ownership'] = Variable<String>(
        $CalendarEventsTable.$converterownership.toSql(ownership.value),
      );
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (contentSig.present) {
      map['content_sig'] = Variable<String>(contentSig.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalendarEventsCompanion(')
          ..write('id: $id, ')
          ..write('calendarId: $calendarId, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('title: $title, ')
          ..write('location: $location, ')
          ..write('ownership: $ownership, ')
          ..write('etag: $etag, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('taskId: $taskId, ')
          ..write('contentSig: $contentSig, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TravelBlocksTable extends TravelBlocks
    with TableInfo<$TravelBlocksTable, TravelBlockRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TravelBlocksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _fromKeyMeta = const VerificationMeta(
    'fromKey',
  );
  @override
  late final GeneratedColumn<String> fromKey = GeneratedColumn<String>(
    'from_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toKeyMeta = const VerificationMeta('toKey');
  @override
  late final GeneratedColumn<String> toKey = GeneratedColumn<String>(
    'to_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startAtMeta = const VerificationMeta(
    'startAt',
  );
  @override
  late final GeneratedColumn<DateTime> startAt = GeneratedColumn<DateTime>(
    'start_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAtMeta = const VerificationMeta('endAt');
  @override
  late final GeneratedColumn<DateTime> endAt = GeneratedColumn<DateTime>(
    'end_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<int> mode = GeneratedColumn<int>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TravelSourceKind, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TravelSourceKind>($TravelBlocksTable.$convertersource);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fromKey,
    toKey,
    startAt,
    endAt,
    mode,
    minutes,
    source,
    eventId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'travel_blocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TravelBlockRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('from_key')) {
      context.handle(
        _fromKeyMeta,
        fromKey.isAcceptableOrUnknown(data['from_key']!, _fromKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_fromKeyMeta);
    }
    if (data.containsKey('to_key')) {
      context.handle(
        _toKeyMeta,
        toKey.isAcceptableOrUnknown(data['to_key']!, _toKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_toKeyMeta);
    }
    if (data.containsKey('start_at')) {
      context.handle(
        _startAtMeta,
        startAt.isAcceptableOrUnknown(data['start_at']!, _startAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startAtMeta);
    }
    if (data.containsKey('end_at')) {
      context.handle(
        _endAtMeta,
        endAt.isAcceptableOrUnknown(data['end_at']!, _endAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endAtMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {fromKey, toKey},
  ];
  @override
  TravelBlockRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TravelBlockRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fromKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_key'],
      )!,
      toKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_key'],
      )!,
      startAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_at'],
      )!,
      endAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_at'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mode'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
      source: $TravelBlocksTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      ),
    );
  }

  @override
  $TravelBlocksTable createAlias(String alias) {
    return $TravelBlocksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TravelSourceKind, String, String> $convertersource =
      const EnumNameConverter<TravelSourceKind>(TravelSourceKind.values);
}

class TravelBlockRow extends DataClass implements Insertable<TravelBlockRow> {
  final int id;
  final String fromKey;
  final String toKey;
  final DateTime startAt;
  final DateTime endAt;
  final int mode;
  final int minutes;
  final TravelSourceKind source;
  final String? eventId;
  const TravelBlockRow({
    required this.id,
    required this.fromKey,
    required this.toKey,
    required this.startAt,
    required this.endAt,
    required this.mode,
    required this.minutes,
    required this.source,
    this.eventId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['from_key'] = Variable<String>(fromKey);
    map['to_key'] = Variable<String>(toKey);
    map['start_at'] = Variable<DateTime>(startAt);
    map['end_at'] = Variable<DateTime>(endAt);
    map['mode'] = Variable<int>(mode);
    map['minutes'] = Variable<int>(minutes);
    {
      map['source'] = Variable<String>(
        $TravelBlocksTable.$convertersource.toSql(source),
      );
    }
    if (!nullToAbsent || eventId != null) {
      map['event_id'] = Variable<String>(eventId);
    }
    return map;
  }

  TravelBlocksCompanion toCompanion(bool nullToAbsent) {
    return TravelBlocksCompanion(
      id: Value(id),
      fromKey: Value(fromKey),
      toKey: Value(toKey),
      startAt: Value(startAt),
      endAt: Value(endAt),
      mode: Value(mode),
      minutes: Value(minutes),
      source: Value(source),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
    );
  }

  factory TravelBlockRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TravelBlockRow(
      id: serializer.fromJson<int>(json['id']),
      fromKey: serializer.fromJson<String>(json['fromKey']),
      toKey: serializer.fromJson<String>(json['toKey']),
      startAt: serializer.fromJson<DateTime>(json['startAt']),
      endAt: serializer.fromJson<DateTime>(json['endAt']),
      mode: serializer.fromJson<int>(json['mode']),
      minutes: serializer.fromJson<int>(json['minutes']),
      source: $TravelBlocksTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      eventId: serializer.fromJson<String?>(json['eventId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fromKey': serializer.toJson<String>(fromKey),
      'toKey': serializer.toJson<String>(toKey),
      'startAt': serializer.toJson<DateTime>(startAt),
      'endAt': serializer.toJson<DateTime>(endAt),
      'mode': serializer.toJson<int>(mode),
      'minutes': serializer.toJson<int>(minutes),
      'source': serializer.toJson<String>(
        $TravelBlocksTable.$convertersource.toJson(source),
      ),
      'eventId': serializer.toJson<String?>(eventId),
    };
  }

  TravelBlockRow copyWith({
    int? id,
    String? fromKey,
    String? toKey,
    DateTime? startAt,
    DateTime? endAt,
    int? mode,
    int? minutes,
    TravelSourceKind? source,
    Value<String?> eventId = const Value.absent(),
  }) => TravelBlockRow(
    id: id ?? this.id,
    fromKey: fromKey ?? this.fromKey,
    toKey: toKey ?? this.toKey,
    startAt: startAt ?? this.startAt,
    endAt: endAt ?? this.endAt,
    mode: mode ?? this.mode,
    minutes: minutes ?? this.minutes,
    source: source ?? this.source,
    eventId: eventId.present ? eventId.value : this.eventId,
  );
  TravelBlockRow copyWithCompanion(TravelBlocksCompanion data) {
    return TravelBlockRow(
      id: data.id.present ? data.id.value : this.id,
      fromKey: data.fromKey.present ? data.fromKey.value : this.fromKey,
      toKey: data.toKey.present ? data.toKey.value : this.toKey,
      startAt: data.startAt.present ? data.startAt.value : this.startAt,
      endAt: data.endAt.present ? data.endAt.value : this.endAt,
      mode: data.mode.present ? data.mode.value : this.mode,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      source: data.source.present ? data.source.value : this.source,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TravelBlockRow(')
          ..write('id: $id, ')
          ..write('fromKey: $fromKey, ')
          ..write('toKey: $toKey, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('mode: $mode, ')
          ..write('minutes: $minutes, ')
          ..write('source: $source, ')
          ..write('eventId: $eventId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fromKey,
    toKey,
    startAt,
    endAt,
    mode,
    minutes,
    source,
    eventId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TravelBlockRow &&
          other.id == this.id &&
          other.fromKey == this.fromKey &&
          other.toKey == this.toKey &&
          other.startAt == this.startAt &&
          other.endAt == this.endAt &&
          other.mode == this.mode &&
          other.minutes == this.minutes &&
          other.source == this.source &&
          other.eventId == this.eventId);
}

class TravelBlocksCompanion extends UpdateCompanion<TravelBlockRow> {
  final Value<int> id;
  final Value<String> fromKey;
  final Value<String> toKey;
  final Value<DateTime> startAt;
  final Value<DateTime> endAt;
  final Value<int> mode;
  final Value<int> minutes;
  final Value<TravelSourceKind> source;
  final Value<String?> eventId;
  const TravelBlocksCompanion({
    this.id = const Value.absent(),
    this.fromKey = const Value.absent(),
    this.toKey = const Value.absent(),
    this.startAt = const Value.absent(),
    this.endAt = const Value.absent(),
    this.mode = const Value.absent(),
    this.minutes = const Value.absent(),
    this.source = const Value.absent(),
    this.eventId = const Value.absent(),
  });
  TravelBlocksCompanion.insert({
    this.id = const Value.absent(),
    required String fromKey,
    required String toKey,
    required DateTime startAt,
    required DateTime endAt,
    required int mode,
    required int minutes,
    required TravelSourceKind source,
    this.eventId = const Value.absent(),
  }) : fromKey = Value(fromKey),
       toKey = Value(toKey),
       startAt = Value(startAt),
       endAt = Value(endAt),
       mode = Value(mode),
       minutes = Value(minutes),
       source = Value(source);
  static Insertable<TravelBlockRow> custom({
    Expression<int>? id,
    Expression<String>? fromKey,
    Expression<String>? toKey,
    Expression<DateTime>? startAt,
    Expression<DateTime>? endAt,
    Expression<int>? mode,
    Expression<int>? minutes,
    Expression<String>? source,
    Expression<String>? eventId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fromKey != null) 'from_key': fromKey,
      if (toKey != null) 'to_key': toKey,
      if (startAt != null) 'start_at': startAt,
      if (endAt != null) 'end_at': endAt,
      if (mode != null) 'mode': mode,
      if (minutes != null) 'minutes': minutes,
      if (source != null) 'source': source,
      if (eventId != null) 'event_id': eventId,
    });
  }

  TravelBlocksCompanion copyWith({
    Value<int>? id,
    Value<String>? fromKey,
    Value<String>? toKey,
    Value<DateTime>? startAt,
    Value<DateTime>? endAt,
    Value<int>? mode,
    Value<int>? minutes,
    Value<TravelSourceKind>? source,
    Value<String?>? eventId,
  }) {
    return TravelBlocksCompanion(
      id: id ?? this.id,
      fromKey: fromKey ?? this.fromKey,
      toKey: toKey ?? this.toKey,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      mode: mode ?? this.mode,
      minutes: minutes ?? this.minutes,
      source: source ?? this.source,
      eventId: eventId ?? this.eventId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fromKey.present) {
      map['from_key'] = Variable<String>(fromKey.value);
    }
    if (toKey.present) {
      map['to_key'] = Variable<String>(toKey.value);
    }
    if (startAt.present) {
      map['start_at'] = Variable<DateTime>(startAt.value);
    }
    if (endAt.present) {
      map['end_at'] = Variable<DateTime>(endAt.value);
    }
    if (mode.present) {
      map['mode'] = Variable<int>(mode.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $TravelBlocksTable.$convertersource.toSql(source.value),
      );
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TravelBlocksCompanion(')
          ..write('id: $id, ')
          ..write('fromKey: $fromKey, ')
          ..write('toKey: $toKey, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('mode: $mode, ')
          ..write('minutes: $minutes, ')
          ..write('source: $source, ')
          ..write('eventId: $eventId')
          ..write(')'))
        .toString();
  }
}

class $TravelCacheTable extends TravelCache
    with TableInfo<$TravelCacheTable, TravelCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TravelCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerMeta = const VerificationMeta(
    'provider',
  );
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
    'provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metersMeta = const VerificationMeta('meters');
  @override
  late final GeneratedColumn<int> meters = GeneratedColumn<int>(
    'meters',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    key,
    provider,
    minutes,
    meters,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'travel_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<TravelCacheRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('provider')) {
      context.handle(
        _providerMeta,
        provider.isAcceptableOrUnknown(data['provider']!, _providerMeta),
      );
    } else if (isInserting) {
      context.missing(_providerMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    if (data.containsKey('meters')) {
      context.handle(
        _metersMeta,
        meters.isAcceptableOrUnknown(data['meters']!, _metersMeta),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  TravelCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TravelCacheRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      provider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
      meters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}meters'],
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $TravelCacheTable createAlias(String alias) {
    return $TravelCacheTable(attachedDatabase, alias);
  }
}

class TravelCacheRow extends DataClass implements Insertable<TravelCacheRow> {
  final String key;
  final String provider;
  final int minutes;
  final int? meters;
  final DateTime fetchedAt;
  const TravelCacheRow({
    required this.key,
    required this.provider,
    required this.minutes,
    this.meters,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['provider'] = Variable<String>(provider);
    map['minutes'] = Variable<int>(minutes);
    if (!nullToAbsent || meters != null) {
      map['meters'] = Variable<int>(meters);
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  TravelCacheCompanion toCompanion(bool nullToAbsent) {
    return TravelCacheCompanion(
      key: Value(key),
      provider: Value(provider),
      minutes: Value(minutes),
      meters: meters == null && nullToAbsent
          ? const Value.absent()
          : Value(meters),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory TravelCacheRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TravelCacheRow(
      key: serializer.fromJson<String>(json['key']),
      provider: serializer.fromJson<String>(json['provider']),
      minutes: serializer.fromJson<int>(json['minutes']),
      meters: serializer.fromJson<int?>(json['meters']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'provider': serializer.toJson<String>(provider),
      'minutes': serializer.toJson<int>(minutes),
      'meters': serializer.toJson<int?>(meters),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  TravelCacheRow copyWith({
    String? key,
    String? provider,
    int? minutes,
    Value<int?> meters = const Value.absent(),
    DateTime? fetchedAt,
  }) => TravelCacheRow(
    key: key ?? this.key,
    provider: provider ?? this.provider,
    minutes: minutes ?? this.minutes,
    meters: meters.present ? meters.value : this.meters,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  TravelCacheRow copyWithCompanion(TravelCacheCompanion data) {
    return TravelCacheRow(
      key: data.key.present ? data.key.value : this.key,
      provider: data.provider.present ? data.provider.value : this.provider,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      meters: data.meters.present ? data.meters.value : this.meters,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TravelCacheRow(')
          ..write('key: $key, ')
          ..write('provider: $provider, ')
          ..write('minutes: $minutes, ')
          ..write('meters: $meters, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, provider, minutes, meters, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TravelCacheRow &&
          other.key == this.key &&
          other.provider == this.provider &&
          other.minutes == this.minutes &&
          other.meters == this.meters &&
          other.fetchedAt == this.fetchedAt);
}

class TravelCacheCompanion extends UpdateCompanion<TravelCacheRow> {
  final Value<String> key;
  final Value<String> provider;
  final Value<int> minutes;
  final Value<int?> meters;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const TravelCacheCompanion({
    this.key = const Value.absent(),
    this.provider = const Value.absent(),
    this.minutes = const Value.absent(),
    this.meters = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TravelCacheCompanion.insert({
    required String key,
    required String provider,
    required int minutes,
    this.meters = const Value.absent(),
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       provider = Value(provider),
       minutes = Value(minutes),
       fetchedAt = Value(fetchedAt);
  static Insertable<TravelCacheRow> custom({
    Expression<String>? key,
    Expression<String>? provider,
    Expression<int>? minutes,
    Expression<int>? meters,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (provider != null) 'provider': provider,
      if (minutes != null) 'minutes': minutes,
      if (meters != null) 'meters': meters,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TravelCacheCompanion copyWith({
    Value<String>? key,
    Value<String>? provider,
    Value<int>? minutes,
    Value<int?>? meters,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return TravelCacheCompanion(
      key: key ?? this.key,
      provider: provider ?? this.provider,
      minutes: minutes ?? this.minutes,
      meters: meters ?? this.meters,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (meters.present) {
      map['meters'] = Variable<int>(meters.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TravelCacheCompanion(')
          ..write('key: $key, ')
          ..write('provider: $provider, ')
          ..write('minutes: $minutes, ')
          ..write('meters: $meters, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TravelRulesTable extends TravelRules
    with TableInfo<$TravelRulesTable, TravelRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TravelRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fromPlaceMeta = const VerificationMeta(
    'fromPlace',
  );
  @override
  late final GeneratedColumn<int> fromPlace = GeneratedColumn<int>(
    'from_place',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toPlaceMeta = const VerificationMeta(
    'toPlace',
  );
  @override
  late final GeneratedColumn<int> toPlace = GeneratedColumn<int>(
    'to_place',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<int> mode = GeneratedColumn<int>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TravelPolicyKind, String> policy =
      GeneratedColumn<String>(
        'policy',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TravelPolicyKind>($TravelRulesTable.$converterpolicy);
  static const VerificationMeta _fixedMinutesMeta = const VerificationMeta(
    'fixedMinutes',
  );
  @override
  late final GeneratedColumn<int> fixedMinutes = GeneratedColumn<int>(
    'fixed_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    fromPlace,
    toPlace,
    mode,
    policy,
    fixedMinutes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'travel_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<TravelRuleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('from_place')) {
      context.handle(
        _fromPlaceMeta,
        fromPlace.isAcceptableOrUnknown(data['from_place']!, _fromPlaceMeta),
      );
    } else if (isInserting) {
      context.missing(_fromPlaceMeta);
    }
    if (data.containsKey('to_place')) {
      context.handle(
        _toPlaceMeta,
        toPlace.isAcceptableOrUnknown(data['to_place']!, _toPlaceMeta),
      );
    } else if (isInserting) {
      context.missing(_toPlaceMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('fixed_minutes')) {
      context.handle(
        _fixedMinutesMeta,
        fixedMinutes.isAcceptableOrUnknown(
          data['fixed_minutes']!,
          _fixedMinutesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fromPlace, toPlace, mode};
  @override
  TravelRuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TravelRuleRow(
      fromPlace: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_place'],
      )!,
      toPlace: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_place'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mode'],
      )!,
      policy: $TravelRulesTable.$converterpolicy.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}policy'],
        )!,
      ),
      fixedMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fixed_minutes'],
      )!,
    );
  }

  @override
  $TravelRulesTable createAlias(String alias) {
    return $TravelRulesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TravelPolicyKind, String, String> $converterpolicy =
      const EnumNameConverter<TravelPolicyKind>(TravelPolicyKind.values);
}

class TravelRuleRow extends DataClass implements Insertable<TravelRuleRow> {
  final int fromPlace;
  final int toPlace;
  final int mode;
  final TravelPolicyKind policy;
  final int fixedMinutes;
  const TravelRuleRow({
    required this.fromPlace,
    required this.toPlace,
    required this.mode,
    required this.policy,
    required this.fixedMinutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['from_place'] = Variable<int>(fromPlace);
    map['to_place'] = Variable<int>(toPlace);
    map['mode'] = Variable<int>(mode);
    {
      map['policy'] = Variable<String>(
        $TravelRulesTable.$converterpolicy.toSql(policy),
      );
    }
    map['fixed_minutes'] = Variable<int>(fixedMinutes);
    return map;
  }

  TravelRulesCompanion toCompanion(bool nullToAbsent) {
    return TravelRulesCompanion(
      fromPlace: Value(fromPlace),
      toPlace: Value(toPlace),
      mode: Value(mode),
      policy: Value(policy),
      fixedMinutes: Value(fixedMinutes),
    );
  }

  factory TravelRuleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TravelRuleRow(
      fromPlace: serializer.fromJson<int>(json['fromPlace']),
      toPlace: serializer.fromJson<int>(json['toPlace']),
      mode: serializer.fromJson<int>(json['mode']),
      policy: $TravelRulesTable.$converterpolicy.fromJson(
        serializer.fromJson<String>(json['policy']),
      ),
      fixedMinutes: serializer.fromJson<int>(json['fixedMinutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'fromPlace': serializer.toJson<int>(fromPlace),
      'toPlace': serializer.toJson<int>(toPlace),
      'mode': serializer.toJson<int>(mode),
      'policy': serializer.toJson<String>(
        $TravelRulesTable.$converterpolicy.toJson(policy),
      ),
      'fixedMinutes': serializer.toJson<int>(fixedMinutes),
    };
  }

  TravelRuleRow copyWith({
    int? fromPlace,
    int? toPlace,
    int? mode,
    TravelPolicyKind? policy,
    int? fixedMinutes,
  }) => TravelRuleRow(
    fromPlace: fromPlace ?? this.fromPlace,
    toPlace: toPlace ?? this.toPlace,
    mode: mode ?? this.mode,
    policy: policy ?? this.policy,
    fixedMinutes: fixedMinutes ?? this.fixedMinutes,
  );
  TravelRuleRow copyWithCompanion(TravelRulesCompanion data) {
    return TravelRuleRow(
      fromPlace: data.fromPlace.present ? data.fromPlace.value : this.fromPlace,
      toPlace: data.toPlace.present ? data.toPlace.value : this.toPlace,
      mode: data.mode.present ? data.mode.value : this.mode,
      policy: data.policy.present ? data.policy.value : this.policy,
      fixedMinutes: data.fixedMinutes.present
          ? data.fixedMinutes.value
          : this.fixedMinutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TravelRuleRow(')
          ..write('fromPlace: $fromPlace, ')
          ..write('toPlace: $toPlace, ')
          ..write('mode: $mode, ')
          ..write('policy: $policy, ')
          ..write('fixedMinutes: $fixedMinutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(fromPlace, toPlace, mode, policy, fixedMinutes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TravelRuleRow &&
          other.fromPlace == this.fromPlace &&
          other.toPlace == this.toPlace &&
          other.mode == this.mode &&
          other.policy == this.policy &&
          other.fixedMinutes == this.fixedMinutes);
}

class TravelRulesCompanion extends UpdateCompanion<TravelRuleRow> {
  final Value<int> fromPlace;
  final Value<int> toPlace;
  final Value<int> mode;
  final Value<TravelPolicyKind> policy;
  final Value<int> fixedMinutes;
  final Value<int> rowid;
  const TravelRulesCompanion({
    this.fromPlace = const Value.absent(),
    this.toPlace = const Value.absent(),
    this.mode = const Value.absent(),
    this.policy = const Value.absent(),
    this.fixedMinutes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TravelRulesCompanion.insert({
    required int fromPlace,
    required int toPlace,
    required int mode,
    required TravelPolicyKind policy,
    this.fixedMinutes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : fromPlace = Value(fromPlace),
       toPlace = Value(toPlace),
       mode = Value(mode),
       policy = Value(policy);
  static Insertable<TravelRuleRow> custom({
    Expression<int>? fromPlace,
    Expression<int>? toPlace,
    Expression<int>? mode,
    Expression<String>? policy,
    Expression<int>? fixedMinutes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (fromPlace != null) 'from_place': fromPlace,
      if (toPlace != null) 'to_place': toPlace,
      if (mode != null) 'mode': mode,
      if (policy != null) 'policy': policy,
      if (fixedMinutes != null) 'fixed_minutes': fixedMinutes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TravelRulesCompanion copyWith({
    Value<int>? fromPlace,
    Value<int>? toPlace,
    Value<int>? mode,
    Value<TravelPolicyKind>? policy,
    Value<int>? fixedMinutes,
    Value<int>? rowid,
  }) {
    return TravelRulesCompanion(
      fromPlace: fromPlace ?? this.fromPlace,
      toPlace: toPlace ?? this.toPlace,
      mode: mode ?? this.mode,
      policy: policy ?? this.policy,
      fixedMinutes: fixedMinutes ?? this.fixedMinutes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fromPlace.present) {
      map['from_place'] = Variable<int>(fromPlace.value);
    }
    if (toPlace.present) {
      map['to_place'] = Variable<int>(toPlace.value);
    }
    if (mode.present) {
      map['mode'] = Variable<int>(mode.value);
    }
    if (policy.present) {
      map['policy'] = Variable<String>(
        $TravelRulesTable.$converterpolicy.toSql(policy.value),
      );
    }
    if (fixedMinutes.present) {
      map['fixed_minutes'] = Variable<int>(fixedMinutes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TravelRulesCompanion(')
          ..write('fromPlace: $fromPlace, ')
          ..write('toPlace: $toPlace, ')
          ..write('mode: $mode, ')
          ..write('policy: $policy, ')
          ..write('fixedMinutes: $fixedMinutes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlacesTable extends Places with TableInfo<$PlacesTable, PlaceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlacesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, address, lat, lng];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'places';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    } else if (isInserting) {
      context.missing(_addressMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlaceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      ),
    );
  }

  @override
  $PlacesTable createAlias(String alias) {
    return $PlacesTable(attachedDatabase, alias);
  }
}

class PlaceRow extends DataClass implements Insertable<PlaceRow> {
  final int id;
  final String name;
  final String address;
  final double? lat;
  final double? lng;
  const PlaceRow({
    required this.id,
    required this.name,
    required this.address,
    this.lat,
    this.lng,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['address'] = Variable<String>(address);
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    return map;
  }

  PlacesCompanion toCompanion(bool nullToAbsent) {
    return PlacesCompanion(
      id: Value(id),
      name: Value(name),
      address: Value(address),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
    );
  }

  factory PlaceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaceRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      address: serializer.fromJson<String>(json['address']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'address': serializer.toJson<String>(address),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
    };
  }

  PlaceRow copyWith({
    int? id,
    String? name,
    String? address,
    Value<double?> lat = const Value.absent(),
    Value<double?> lng = const Value.absent(),
  }) => PlaceRow(
    id: id ?? this.id,
    name: name ?? this.name,
    address: address ?? this.address,
    lat: lat.present ? lat.value : this.lat,
    lng: lng.present ? lng.value : this.lng,
  );
  PlaceRow copyWithCompanion(PlacesCompanion data) {
    return PlaceRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      address: data.address.present ? data.address.value : this.address,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaceRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, address, lat, lng);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaceRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.address == this.address &&
          other.lat == this.lat &&
          other.lng == this.lng);
}

class PlacesCompanion extends UpdateCompanion<PlaceRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> address;
  final Value<double?> lat;
  final Value<double?> lng;
  const PlacesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.address = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
  });
  PlacesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String address,
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
  }) : name = Value(name),
       address = Value(address);
  static Insertable<PlaceRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? address,
    Expression<double>? lat,
    Expression<double>? lng,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (address != null) 'address': address,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
    });
  }

  PlacesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? address,
    Value<double?>? lat,
    Value<double?>? lng,
  }) {
    return PlacesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlacesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng')
          ..write(')'))
        .toString();
  }
}

class $PlaceContextsTable extends PlaceContexts
    with TableInfo<$PlaceContextsTable, PlaceContextRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaceContextsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _placeIdMeta = const VerificationMeta(
    'placeId',
  );
  @override
  late final GeneratedColumn<int> placeId = GeneratedColumn<int>(
    'place_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES places (id) ON DELETE CASCADE',
  );
  static const VerificationMeta _contextMeta = const VerificationMeta(
    'context',
  );
  @override
  late final GeneratedColumn<String> context = GeneratedColumn<String>(
    'context',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [placeId, context];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'place_contexts';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaceContextRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('place_id')) {
      context.handle(
        _placeIdMeta,
        placeId.isAcceptableOrUnknown(data['place_id']!, _placeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_placeIdMeta);
    }
    if (data.containsKey('context')) {
      context.handle(
        _contextMeta,
        this.context.isAcceptableOrUnknown(data['context']!, _contextMeta),
      );
    } else if (isInserting) {
      context.missing(_contextMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {placeId, context};
  @override
  PlaceContextRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaceContextRow(
      placeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}place_id'],
      )!,
      context: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}context'],
      )!,
    );
  }

  @override
  $PlaceContextsTable createAlias(String alias) {
    return $PlaceContextsTable(attachedDatabase, alias);
  }
}

class PlaceContextRow extends DataClass implements Insertable<PlaceContextRow> {
  final int placeId;
  final String context;
  const PlaceContextRow({required this.placeId, required this.context});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['place_id'] = Variable<int>(placeId);
    map['context'] = Variable<String>(context);
    return map;
  }

  PlaceContextsCompanion toCompanion(bool nullToAbsent) {
    return PlaceContextsCompanion(
      placeId: Value(placeId),
      context: Value(context),
    );
  }

  factory PlaceContextRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaceContextRow(
      placeId: serializer.fromJson<int>(json['placeId']),
      context: serializer.fromJson<String>(json['context']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'placeId': serializer.toJson<int>(placeId),
      'context': serializer.toJson<String>(context),
    };
  }

  PlaceContextRow copyWith({int? placeId, String? context}) => PlaceContextRow(
    placeId: placeId ?? this.placeId,
    context: context ?? this.context,
  );
  PlaceContextRow copyWithCompanion(PlaceContextsCompanion data) {
    return PlaceContextRow(
      placeId: data.placeId.present ? data.placeId.value : this.placeId,
      context: data.context.present ? data.context.value : this.context,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaceContextRow(')
          ..write('placeId: $placeId, ')
          ..write('context: $context')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(placeId, context);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaceContextRow &&
          other.placeId == this.placeId &&
          other.context == this.context);
}

class PlaceContextsCompanion extends UpdateCompanion<PlaceContextRow> {
  final Value<int> placeId;
  final Value<String> context;
  final Value<int> rowid;
  const PlaceContextsCompanion({
    this.placeId = const Value.absent(),
    this.context = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaceContextsCompanion.insert({
    required int placeId,
    required String context,
    this.rowid = const Value.absent(),
  }) : placeId = Value(placeId),
       context = Value(context);
  static Insertable<PlaceContextRow> custom({
    Expression<int>? placeId,
    Expression<String>? context,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (placeId != null) 'place_id': placeId,
      if (context != null) 'context': context,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaceContextsCompanion copyWith({
    Value<int>? placeId,
    Value<String>? context,
    Value<int>? rowid,
  }) {
    return PlaceContextsCompanion(
      placeId: placeId ?? this.placeId,
      context: context ?? this.context,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (placeId.present) {
      map['place_id'] = Variable<int>(placeId.value);
    }
    if (context.present) {
      map['context'] = Variable<String>(context.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaceContextsCompanion(')
          ..write('placeId: $placeId, ')
          ..write('context: $context, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStatesTable extends SyncStates
    with TableInfo<$SyncStatesTable, SyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _calendarIdMeta = const VerificationMeta(
    'calendarId',
  );
  @override
  late final GeneratedColumn<String> calendarId = GeneratedColumn<String>(
    'calendar_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncTokenMeta = const VerificationMeta(
    'syncToken',
  );
  @override
  late final GeneratedColumn<String> syncToken = GeneratedColumn<String>(
    'sync_token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncAtMeta = const VerificationMeta(
    'lastSyncAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncAt = GeneratedColumn<DateTime>(
    'last_sync_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [calendarId, syncToken, lastSyncAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('calendar_id')) {
      context.handle(
        _calendarIdMeta,
        calendarId.isAcceptableOrUnknown(data['calendar_id']!, _calendarIdMeta),
      );
    } else if (isInserting) {
      context.missing(_calendarIdMeta);
    }
    if (data.containsKey('sync_token')) {
      context.handle(
        _syncTokenMeta,
        syncToken.isAcceptableOrUnknown(data['sync_token']!, _syncTokenMeta),
      );
    }
    if (data.containsKey('last_sync_at')) {
      context.handle(
        _lastSyncAtMeta,
        lastSyncAt.isAcceptableOrUnknown(
          data['last_sync_at']!,
          _lastSyncAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {calendarId};
  @override
  SyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRow(
      calendarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calendar_id'],
      )!,
      syncToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_token'],
      ),
      lastSyncAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sync_at'],
      ),
    );
  }

  @override
  $SyncStatesTable createAlias(String alias) {
    return $SyncStatesTable(attachedDatabase, alias);
  }
}

class SyncStateRow extends DataClass implements Insertable<SyncStateRow> {
  final String calendarId;
  final String? syncToken;
  final DateTime? lastSyncAt;
  const SyncStateRow({
    required this.calendarId,
    this.syncToken,
    this.lastSyncAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['calendar_id'] = Variable<String>(calendarId);
    if (!nullToAbsent || syncToken != null) {
      map['sync_token'] = Variable<String>(syncToken);
    }
    if (!nullToAbsent || lastSyncAt != null) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt);
    }
    return map;
  }

  SyncStatesCompanion toCompanion(bool nullToAbsent) {
    return SyncStatesCompanion(
      calendarId: Value(calendarId),
      syncToken: syncToken == null && nullToAbsent
          ? const Value.absent()
          : Value(syncToken),
      lastSyncAt: lastSyncAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAt),
    );
  }

  factory SyncStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRow(
      calendarId: serializer.fromJson<String>(json['calendarId']),
      syncToken: serializer.fromJson<String?>(json['syncToken']),
      lastSyncAt: serializer.fromJson<DateTime?>(json['lastSyncAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'calendarId': serializer.toJson<String>(calendarId),
      'syncToken': serializer.toJson<String?>(syncToken),
      'lastSyncAt': serializer.toJson<DateTime?>(lastSyncAt),
    };
  }

  SyncStateRow copyWith({
    String? calendarId,
    Value<String?> syncToken = const Value.absent(),
    Value<DateTime?> lastSyncAt = const Value.absent(),
  }) => SyncStateRow(
    calendarId: calendarId ?? this.calendarId,
    syncToken: syncToken.present ? syncToken.value : this.syncToken,
    lastSyncAt: lastSyncAt.present ? lastSyncAt.value : this.lastSyncAt,
  );
  SyncStateRow copyWithCompanion(SyncStatesCompanion data) {
    return SyncStateRow(
      calendarId: data.calendarId.present
          ? data.calendarId.value
          : this.calendarId,
      syncToken: data.syncToken.present ? data.syncToken.value : this.syncToken,
      lastSyncAt: data.lastSyncAt.present
          ? data.lastSyncAt.value
          : this.lastSyncAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateRow(')
          ..write('calendarId: $calendarId, ')
          ..write('syncToken: $syncToken, ')
          ..write('lastSyncAt: $lastSyncAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(calendarId, syncToken, lastSyncAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateRow &&
          other.calendarId == this.calendarId &&
          other.syncToken == this.syncToken &&
          other.lastSyncAt == this.lastSyncAt);
}

class SyncStatesCompanion extends UpdateCompanion<SyncStateRow> {
  final Value<String> calendarId;
  final Value<String?> syncToken;
  final Value<DateTime?> lastSyncAt;
  final Value<int> rowid;
  const SyncStatesCompanion({
    this.calendarId = const Value.absent(),
    this.syncToken = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStatesCompanion.insert({
    required String calendarId,
    this.syncToken = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : calendarId = Value(calendarId);
  static Insertable<SyncStateRow> custom({
    Expression<String>? calendarId,
    Expression<String>? syncToken,
    Expression<DateTime>? lastSyncAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (calendarId != null) 'calendar_id': calendarId,
      if (syncToken != null) 'sync_token': syncToken,
      if (lastSyncAt != null) 'last_sync_at': lastSyncAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStatesCompanion copyWith({
    Value<String>? calendarId,
    Value<String?>? syncToken,
    Value<DateTime?>? lastSyncAt,
    Value<int>? rowid,
  }) {
    return SyncStatesCompanion(
      calendarId: calendarId ?? this.calendarId,
      syncToken: syncToken ?? this.syncToken,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (calendarId.present) {
      map['calendar_id'] = Variable<String>(calendarId.value);
    }
    if (syncToken.present) {
      map['sync_token'] = Variable<String>(syncToken.value);
    }
    if (lastSyncAt.present) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStatesCompanion(')
          ..write('calendarId: $calendarId, ')
          ..write('syncToken: $syncToken, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DecisionsTable extends Decisions
    with TableInfo<$DecisionsTable, DecisionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DecisionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _proposalIdMeta = const VerificationMeta(
    'proposalId',
  );
  @override
  late final GeneratedColumn<String> proposalId = GeneratedColumn<String>(
    'proposal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _candidatesJsonMeta = const VerificationMeta(
    'candidatesJson',
  );
  @override
  late final GeneratedColumn<String> candidatesJson = GeneratedColumn<String>(
    'candidates_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acceptedMeta = const VerificationMeta(
    'accepted',
  );
  @override
  late final GeneratedColumn<bool> accepted = GeneratedColumn<bool>(
    'accepted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("accepted" IN (0, 1))',
    ),
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    proposalId,
    taskId,
    candidatesJson,
    accepted,
    mode,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'decisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<DecisionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('proposal_id')) {
      context.handle(
        _proposalIdMeta,
        proposalId.isAcceptableOrUnknown(data['proposal_id']!, _proposalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_proposalIdMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    }
    if (data.containsKey('candidates_json')) {
      context.handle(
        _candidatesJsonMeta,
        candidatesJson.isAcceptableOrUnknown(
          data['candidates_json']!,
          _candidatesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_candidatesJsonMeta);
    }
    if (data.containsKey('accepted')) {
      context.handle(
        _acceptedMeta,
        accepted.isAcceptableOrUnknown(data['accepted']!, _acceptedMeta),
      );
    } else if (isInserting) {
      context.missing(_acceptedMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DecisionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DecisionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      proposalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proposal_id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      ),
      candidatesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}candidates_json'],
      )!,
      accepted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}accepted'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DecisionsTable createAlias(String alias) {
    return $DecisionsTable(attachedDatabase, alias);
  }
}

class DecisionRow extends DataClass implements Insertable<DecisionRow> {
  final int id;
  final String proposalId;
  final String? taskId;
  final String candidatesJson;
  final bool accepted;
  final String mode;
  final DateTime createdAt;
  const DecisionRow({
    required this.id,
    required this.proposalId,
    this.taskId,
    required this.candidatesJson,
    required this.accepted,
    required this.mode,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['proposal_id'] = Variable<String>(proposalId);
    if (!nullToAbsent || taskId != null) {
      map['task_id'] = Variable<String>(taskId);
    }
    map['candidates_json'] = Variable<String>(candidatesJson);
    map['accepted'] = Variable<bool>(accepted);
    map['mode'] = Variable<String>(mode);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DecisionsCompanion toCompanion(bool nullToAbsent) {
    return DecisionsCompanion(
      id: Value(id),
      proposalId: Value(proposalId),
      taskId: taskId == null && nullToAbsent
          ? const Value.absent()
          : Value(taskId),
      candidatesJson: Value(candidatesJson),
      accepted: Value(accepted),
      mode: Value(mode),
      createdAt: Value(createdAt),
    );
  }

  factory DecisionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DecisionRow(
      id: serializer.fromJson<int>(json['id']),
      proposalId: serializer.fromJson<String>(json['proposalId']),
      taskId: serializer.fromJson<String?>(json['taskId']),
      candidatesJson: serializer.fromJson<String>(json['candidatesJson']),
      accepted: serializer.fromJson<bool>(json['accepted']),
      mode: serializer.fromJson<String>(json['mode']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'proposalId': serializer.toJson<String>(proposalId),
      'taskId': serializer.toJson<String?>(taskId),
      'candidatesJson': serializer.toJson<String>(candidatesJson),
      'accepted': serializer.toJson<bool>(accepted),
      'mode': serializer.toJson<String>(mode),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DecisionRow copyWith({
    int? id,
    String? proposalId,
    Value<String?> taskId = const Value.absent(),
    String? candidatesJson,
    bool? accepted,
    String? mode,
    DateTime? createdAt,
  }) => DecisionRow(
    id: id ?? this.id,
    proposalId: proposalId ?? this.proposalId,
    taskId: taskId.present ? taskId.value : this.taskId,
    candidatesJson: candidatesJson ?? this.candidatesJson,
    accepted: accepted ?? this.accepted,
    mode: mode ?? this.mode,
    createdAt: createdAt ?? this.createdAt,
  );
  DecisionRow copyWithCompanion(DecisionsCompanion data) {
    return DecisionRow(
      id: data.id.present ? data.id.value : this.id,
      proposalId: data.proposalId.present
          ? data.proposalId.value
          : this.proposalId,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      candidatesJson: data.candidatesJson.present
          ? data.candidatesJson.value
          : this.candidatesJson,
      accepted: data.accepted.present ? data.accepted.value : this.accepted,
      mode: data.mode.present ? data.mode.value : this.mode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DecisionRow(')
          ..write('id: $id, ')
          ..write('proposalId: $proposalId, ')
          ..write('taskId: $taskId, ')
          ..write('candidatesJson: $candidatesJson, ')
          ..write('accepted: $accepted, ')
          ..write('mode: $mode, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    proposalId,
    taskId,
    candidatesJson,
    accepted,
    mode,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DecisionRow &&
          other.id == this.id &&
          other.proposalId == this.proposalId &&
          other.taskId == this.taskId &&
          other.candidatesJson == this.candidatesJson &&
          other.accepted == this.accepted &&
          other.mode == this.mode &&
          other.createdAt == this.createdAt);
}

class DecisionsCompanion extends UpdateCompanion<DecisionRow> {
  final Value<int> id;
  final Value<String> proposalId;
  final Value<String?> taskId;
  final Value<String> candidatesJson;
  final Value<bool> accepted;
  final Value<String> mode;
  final Value<DateTime> createdAt;
  const DecisionsCompanion({
    this.id = const Value.absent(),
    this.proposalId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.candidatesJson = const Value.absent(),
    this.accepted = const Value.absent(),
    this.mode = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  DecisionsCompanion.insert({
    this.id = const Value.absent(),
    required String proposalId,
    this.taskId = const Value.absent(),
    required String candidatesJson,
    required bool accepted,
    required String mode,
    required DateTime createdAt,
  }) : proposalId = Value(proposalId),
       candidatesJson = Value(candidatesJson),
       accepted = Value(accepted),
       mode = Value(mode),
       createdAt = Value(createdAt);
  static Insertable<DecisionRow> custom({
    Expression<int>? id,
    Expression<String>? proposalId,
    Expression<String>? taskId,
    Expression<String>? candidatesJson,
    Expression<bool>? accepted,
    Expression<String>? mode,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (proposalId != null) 'proposal_id': proposalId,
      if (taskId != null) 'task_id': taskId,
      if (candidatesJson != null) 'candidates_json': candidatesJson,
      if (accepted != null) 'accepted': accepted,
      if (mode != null) 'mode': mode,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  DecisionsCompanion copyWith({
    Value<int>? id,
    Value<String>? proposalId,
    Value<String?>? taskId,
    Value<String>? candidatesJson,
    Value<bool>? accepted,
    Value<String>? mode,
    Value<DateTime>? createdAt,
  }) {
    return DecisionsCompanion(
      id: id ?? this.id,
      proposalId: proposalId ?? this.proposalId,
      taskId: taskId ?? this.taskId,
      candidatesJson: candidatesJson ?? this.candidatesJson,
      accepted: accepted ?? this.accepted,
      mode: mode ?? this.mode,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (proposalId.present) {
      map['proposal_id'] = Variable<String>(proposalId.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (candidatesJson.present) {
      map['candidates_json'] = Variable<String>(candidatesJson.value);
    }
    if (accepted.present) {
      map['accepted'] = Variable<bool>(accepted.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DecisionsCompanion(')
          ..write('id: $id, ')
          ..write('proposalId: $proposalId, ')
          ..write('taskId: $taskId, ')
          ..write('candidatesJson: $candidatesJson, ')
          ..write('accepted: $accepted, ')
          ..write('mode: $mode, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ScorerStatesTable extends ScorerStates
    with TableInfo<$ScorerStatesTable, ScorerStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScorerStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _weightsJsonMeta = const VerificationMeta(
    'weightsJson',
  );
  @override
  late final GeneratedColumn<String> weightsJson = GeneratedColumn<String>(
    'weights_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _decisionsSeenMeta = const VerificationMeta(
    'decisionsSeen',
  );
  @override
  late final GeneratedColumn<int> decisionsSeen = GeneratedColumn<int>(
    'decisions_seen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    weightsJson,
    decisionsSeen,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scorer_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScorerStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('weights_json')) {
      context.handle(
        _weightsJsonMeta,
        weightsJson.isAcceptableOrUnknown(
          data['weights_json']!,
          _weightsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weightsJsonMeta);
    }
    if (data.containsKey('decisions_seen')) {
      context.handle(
        _decisionsSeenMeta,
        decisionsSeen.isAcceptableOrUnknown(
          data['decisions_seen']!,
          _decisionsSeenMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScorerStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScorerStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      weightsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weights_json'],
      )!,
      decisionsSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}decisions_seen'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ScorerStatesTable createAlias(String alias) {
    return $ScorerStatesTable(attachedDatabase, alias);
  }
}

class ScorerStateRow extends DataClass implements Insertable<ScorerStateRow> {
  final int id;
  final String weightsJson;
  final int decisionsSeen;
  final DateTime updatedAt;
  const ScorerStateRow({
    required this.id,
    required this.weightsJson,
    required this.decisionsSeen,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['weights_json'] = Variable<String>(weightsJson);
    map['decisions_seen'] = Variable<int>(decisionsSeen);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ScorerStatesCompanion toCompanion(bool nullToAbsent) {
    return ScorerStatesCompanion(
      id: Value(id),
      weightsJson: Value(weightsJson),
      decisionsSeen: Value(decisionsSeen),
      updatedAt: Value(updatedAt),
    );
  }

  factory ScorerStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScorerStateRow(
      id: serializer.fromJson<int>(json['id']),
      weightsJson: serializer.fromJson<String>(json['weightsJson']),
      decisionsSeen: serializer.fromJson<int>(json['decisionsSeen']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'weightsJson': serializer.toJson<String>(weightsJson),
      'decisionsSeen': serializer.toJson<int>(decisionsSeen),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ScorerStateRow copyWith({
    int? id,
    String? weightsJson,
    int? decisionsSeen,
    DateTime? updatedAt,
  }) => ScorerStateRow(
    id: id ?? this.id,
    weightsJson: weightsJson ?? this.weightsJson,
    decisionsSeen: decisionsSeen ?? this.decisionsSeen,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ScorerStateRow copyWithCompanion(ScorerStatesCompanion data) {
    return ScorerStateRow(
      id: data.id.present ? data.id.value : this.id,
      weightsJson: data.weightsJson.present
          ? data.weightsJson.value
          : this.weightsJson,
      decisionsSeen: data.decisionsSeen.present
          ? data.decisionsSeen.value
          : this.decisionsSeen,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScorerStateRow(')
          ..write('id: $id, ')
          ..write('weightsJson: $weightsJson, ')
          ..write('decisionsSeen: $decisionsSeen, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, weightsJson, decisionsSeen, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScorerStateRow &&
          other.id == this.id &&
          other.weightsJson == this.weightsJson &&
          other.decisionsSeen == this.decisionsSeen &&
          other.updatedAt == this.updatedAt);
}

class ScorerStatesCompanion extends UpdateCompanion<ScorerStateRow> {
  final Value<int> id;
  final Value<String> weightsJson;
  final Value<int> decisionsSeen;
  final Value<DateTime> updatedAt;
  const ScorerStatesCompanion({
    this.id = const Value.absent(),
    this.weightsJson = const Value.absent(),
    this.decisionsSeen = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ScorerStatesCompanion.insert({
    this.id = const Value.absent(),
    required String weightsJson,
    this.decisionsSeen = const Value.absent(),
    required DateTime updatedAt,
  }) : weightsJson = Value(weightsJson),
       updatedAt = Value(updatedAt);
  static Insertable<ScorerStateRow> custom({
    Expression<int>? id,
    Expression<String>? weightsJson,
    Expression<int>? decisionsSeen,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (weightsJson != null) 'weights_json': weightsJson,
      if (decisionsSeen != null) 'decisions_seen': decisionsSeen,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ScorerStatesCompanion copyWith({
    Value<int>? id,
    Value<String>? weightsJson,
    Value<int>? decisionsSeen,
    Value<DateTime>? updatedAt,
  }) {
    return ScorerStatesCompanion(
      id: id ?? this.id,
      weightsJson: weightsJson ?? this.weightsJson,
      decisionsSeen: decisionsSeen ?? this.decisionsSeen,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (weightsJson.present) {
      map['weights_json'] = Variable<String>(weightsJson.value);
    }
    if (decisionsSeen.present) {
      map['decisions_seen'] = Variable<int>(decisionsSeen.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScorerStatesCompanion(')
          ..write('id: $id, ')
          ..write('weightsJson: $weightsJson, ')
          ..write('decisionsSeen: $decisionsSeen, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _tomlMeta = const VerificationMeta('toml');
  @override
  late final GeneratedColumn<String> toml = GeneratedColumn<String>(
    'toml',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, toml, version, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('toml')) {
      context.handle(
        _tomlMeta,
        toml.isAcceptableOrUnknown(data['toml']!, _tomlMeta),
      );
    } else if (isInserting) {
      context.missing(_tomlMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      toml: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toml'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final int id;
  final String toml;
  final int version;
  final DateTime updatedAt;
  const AppSettingsRow({
    required this.id,
    required this.toml,
    required this.version,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['toml'] = Variable<String>(toml);
    map['version'] = Variable<int>(version);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      toml: Value(toml),
      version: Value(version),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      toml: serializer.fromJson<String>(json['toml']),
      version: serializer.fromJson<int>(json['version']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'toml': serializer.toJson<String>(toml),
      'version': serializer.toJson<int>(version),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppSettingsRow copyWith({
    int? id,
    String? toml,
    int? version,
    DateTime? updatedAt,
  }) => AppSettingsRow(
    id: id ?? this.id,
    toml: toml ?? this.toml,
    version: version ?? this.version,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AppSettingsRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      toml: data.toml.present ? data.toml.value : this.toml,
      version: data.version.present ? data.version.value : this.version,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('toml: $toml, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, toml, version, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.toml == this.toml &&
          other.version == this.version &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<String> toml;
  final Value<int> version;
  final Value<DateTime> updatedAt;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.toml = const Value.absent(),
    this.version = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    required String toml,
    required int version,
    required DateTime updatedAt,
  }) : toml = Value(toml),
       version = Value(version),
       updatedAt = Value(updatedAt);
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? toml,
    Expression<int>? version,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (toml != null) 'toml': toml,
      if (version != null) 'version': version,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? toml,
    Value<int>? version,
    Value<DateTime>? updatedAt,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      toml: toml ?? this.toml,
      version: version ?? this.version,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (toml.present) {
      map['toml'] = Variable<String>(toml.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('toml: $toml, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $UserMovesTable extends UserMoves
    with TableInfo<$UserMovesTable, UserMoveRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserMovesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chunkIdxMeta = const VerificationMeta(
    'chunkIdx',
  );
  @override
  late final GeneratedColumn<int> chunkIdx = GeneratedColumn<int>(
    'chunk_idx',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromStartMeta = const VerificationMeta(
    'fromStart',
  );
  @override
  late final GeneratedColumn<DateTime> fromStart = GeneratedColumn<DateTime>(
    'from_start',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toStartMeta = const VerificationMeta(
    'toStart',
  );
  @override
  late final GeneratedColumn<DateTime> toStart = GeneratedColumn<DateTime>(
    'to_start',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toEndMeta = const VerificationMeta('toEnd');
  @override
  late final GeneratedColumn<DateTime> toEnd = GeneratedColumn<DateTime>(
    'to_end',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotsMeta = const VerificationMeta('slots');
  @override
  late final GeneratedColumn<int> slots = GeneratedColumn<int>(
    'slots',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _learnedAtMeta = const VerificationMeta(
    'learnedAt',
  );
  @override
  late final GeneratedColumn<DateTime> learnedAt = GeneratedColumn<DateTime>(
    'learned_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    taskId,
    chunkIdx,
    fromStart,
    toStart,
    toEnd,
    slots,
    source,
    createdAt,
    learnedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_moves';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserMoveRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('chunk_idx')) {
      context.handle(
        _chunkIdxMeta,
        chunkIdx.isAcceptableOrUnknown(data['chunk_idx']!, _chunkIdxMeta),
      );
    } else if (isInserting) {
      context.missing(_chunkIdxMeta);
    }
    if (data.containsKey('from_start')) {
      context.handle(
        _fromStartMeta,
        fromStart.isAcceptableOrUnknown(data['from_start']!, _fromStartMeta),
      );
    }
    if (data.containsKey('to_start')) {
      context.handle(
        _toStartMeta,
        toStart.isAcceptableOrUnknown(data['to_start']!, _toStartMeta),
      );
    } else if (isInserting) {
      context.missing(_toStartMeta);
    }
    if (data.containsKey('to_end')) {
      context.handle(
        _toEndMeta,
        toEnd.isAcceptableOrUnknown(data['to_end']!, _toEndMeta),
      );
    } else if (isInserting) {
      context.missing(_toEndMeta);
    }
    if (data.containsKey('slots')) {
      context.handle(
        _slotsMeta,
        slots.isAcceptableOrUnknown(data['slots']!, _slotsMeta),
      );
    } else if (isInserting) {
      context.missing(_slotsMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('learned_at')) {
      context.handle(
        _learnedAtMeta,
        learnedAt.isAcceptableOrUnknown(data['learned_at']!, _learnedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserMoveRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserMoveRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      chunkIdx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chunk_idx'],
      )!,
      fromStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}from_start'],
      ),
      toStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}to_start'],
      )!,
      toEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}to_end'],
      )!,
      slots: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slots'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      learnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}learned_at'],
      ),
    );
  }

  @override
  $UserMovesTable createAlias(String alias) {
    return $UserMovesTable(attachedDatabase, alias);
  }
}

class UserMoveRow extends DataClass implements Insertable<UserMoveRow> {
  final int id;
  final String taskId;
  final int chunkIdx;
  final DateTime? fromStart;
  final DateTime toStart;
  final DateTime toEnd;
  final int slots;
  final String source;
  final DateTime createdAt;
  final DateTime? learnedAt;
  const UserMoveRow({
    required this.id,
    required this.taskId,
    required this.chunkIdx,
    this.fromStart,
    required this.toStart,
    required this.toEnd,
    required this.slots,
    required this.source,
    required this.createdAt,
    this.learnedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['task_id'] = Variable<String>(taskId);
    map['chunk_idx'] = Variable<int>(chunkIdx);
    if (!nullToAbsent || fromStart != null) {
      map['from_start'] = Variable<DateTime>(fromStart);
    }
    map['to_start'] = Variable<DateTime>(toStart);
    map['to_end'] = Variable<DateTime>(toEnd);
    map['slots'] = Variable<int>(slots);
    map['source'] = Variable<String>(source);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || learnedAt != null) {
      map['learned_at'] = Variable<DateTime>(learnedAt);
    }
    return map;
  }

  UserMovesCompanion toCompanion(bool nullToAbsent) {
    return UserMovesCompanion(
      id: Value(id),
      taskId: Value(taskId),
      chunkIdx: Value(chunkIdx),
      fromStart: fromStart == null && nullToAbsent
          ? const Value.absent()
          : Value(fromStart),
      toStart: Value(toStart),
      toEnd: Value(toEnd),
      slots: Value(slots),
      source: Value(source),
      createdAt: Value(createdAt),
      learnedAt: learnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(learnedAt),
    );
  }

  factory UserMoveRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserMoveRow(
      id: serializer.fromJson<int>(json['id']),
      taskId: serializer.fromJson<String>(json['taskId']),
      chunkIdx: serializer.fromJson<int>(json['chunkIdx']),
      fromStart: serializer.fromJson<DateTime?>(json['fromStart']),
      toStart: serializer.fromJson<DateTime>(json['toStart']),
      toEnd: serializer.fromJson<DateTime>(json['toEnd']),
      slots: serializer.fromJson<int>(json['slots']),
      source: serializer.fromJson<String>(json['source']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      learnedAt: serializer.fromJson<DateTime?>(json['learnedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'taskId': serializer.toJson<String>(taskId),
      'chunkIdx': serializer.toJson<int>(chunkIdx),
      'fromStart': serializer.toJson<DateTime?>(fromStart),
      'toStart': serializer.toJson<DateTime>(toStart),
      'toEnd': serializer.toJson<DateTime>(toEnd),
      'slots': serializer.toJson<int>(slots),
      'source': serializer.toJson<String>(source),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'learnedAt': serializer.toJson<DateTime?>(learnedAt),
    };
  }

  UserMoveRow copyWith({
    int? id,
    String? taskId,
    int? chunkIdx,
    Value<DateTime?> fromStart = const Value.absent(),
    DateTime? toStart,
    DateTime? toEnd,
    int? slots,
    String? source,
    DateTime? createdAt,
    Value<DateTime?> learnedAt = const Value.absent(),
  }) => UserMoveRow(
    id: id ?? this.id,
    taskId: taskId ?? this.taskId,
    chunkIdx: chunkIdx ?? this.chunkIdx,
    fromStart: fromStart.present ? fromStart.value : this.fromStart,
    toStart: toStart ?? this.toStart,
    toEnd: toEnd ?? this.toEnd,
    slots: slots ?? this.slots,
    source: source ?? this.source,
    createdAt: createdAt ?? this.createdAt,
    learnedAt: learnedAt.present ? learnedAt.value : this.learnedAt,
  );
  UserMoveRow copyWithCompanion(UserMovesCompanion data) {
    return UserMoveRow(
      id: data.id.present ? data.id.value : this.id,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      chunkIdx: data.chunkIdx.present ? data.chunkIdx.value : this.chunkIdx,
      fromStart: data.fromStart.present ? data.fromStart.value : this.fromStart,
      toStart: data.toStart.present ? data.toStart.value : this.toStart,
      toEnd: data.toEnd.present ? data.toEnd.value : this.toEnd,
      slots: data.slots.present ? data.slots.value : this.slots,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      learnedAt: data.learnedAt.present ? data.learnedAt.value : this.learnedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserMoveRow(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('chunkIdx: $chunkIdx, ')
          ..write('fromStart: $fromStart, ')
          ..write('toStart: $toStart, ')
          ..write('toEnd: $toEnd, ')
          ..write('slots: $slots, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('learnedAt: $learnedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    taskId,
    chunkIdx,
    fromStart,
    toStart,
    toEnd,
    slots,
    source,
    createdAt,
    learnedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserMoveRow &&
          other.id == this.id &&
          other.taskId == this.taskId &&
          other.chunkIdx == this.chunkIdx &&
          other.fromStart == this.fromStart &&
          other.toStart == this.toStart &&
          other.toEnd == this.toEnd &&
          other.slots == this.slots &&
          other.source == this.source &&
          other.createdAt == this.createdAt &&
          other.learnedAt == this.learnedAt);
}

class UserMovesCompanion extends UpdateCompanion<UserMoveRow> {
  final Value<int> id;
  final Value<String> taskId;
  final Value<int> chunkIdx;
  final Value<DateTime?> fromStart;
  final Value<DateTime> toStart;
  final Value<DateTime> toEnd;
  final Value<int> slots;
  final Value<String> source;
  final Value<DateTime> createdAt;
  final Value<DateTime?> learnedAt;
  const UserMovesCompanion({
    this.id = const Value.absent(),
    this.taskId = const Value.absent(),
    this.chunkIdx = const Value.absent(),
    this.fromStart = const Value.absent(),
    this.toStart = const Value.absent(),
    this.toEnd = const Value.absent(),
    this.slots = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.learnedAt = const Value.absent(),
  });
  UserMovesCompanion.insert({
    this.id = const Value.absent(),
    required String taskId,
    required int chunkIdx,
    this.fromStart = const Value.absent(),
    required DateTime toStart,
    required DateTime toEnd,
    required int slots,
    required String source,
    required DateTime createdAt,
    this.learnedAt = const Value.absent(),
  }) : taskId = Value(taskId),
       chunkIdx = Value(chunkIdx),
       toStart = Value(toStart),
       toEnd = Value(toEnd),
       slots = Value(slots),
       source = Value(source),
       createdAt = Value(createdAt);
  static Insertable<UserMoveRow> custom({
    Expression<int>? id,
    Expression<String>? taskId,
    Expression<int>? chunkIdx,
    Expression<DateTime>? fromStart,
    Expression<DateTime>? toStart,
    Expression<DateTime>? toEnd,
    Expression<int>? slots,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? learnedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (taskId != null) 'task_id': taskId,
      if (chunkIdx != null) 'chunk_idx': chunkIdx,
      if (fromStart != null) 'from_start': fromStart,
      if (toStart != null) 'to_start': toStart,
      if (toEnd != null) 'to_end': toEnd,
      if (slots != null) 'slots': slots,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
      if (learnedAt != null) 'learned_at': learnedAt,
    });
  }

  UserMovesCompanion copyWith({
    Value<int>? id,
    Value<String>? taskId,
    Value<int>? chunkIdx,
    Value<DateTime?>? fromStart,
    Value<DateTime>? toStart,
    Value<DateTime>? toEnd,
    Value<int>? slots,
    Value<String>? source,
    Value<DateTime>? createdAt,
    Value<DateTime?>? learnedAt,
  }) {
    return UserMovesCompanion(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      chunkIdx: chunkIdx ?? this.chunkIdx,
      fromStart: fromStart ?? this.fromStart,
      toStart: toStart ?? this.toStart,
      toEnd: toEnd ?? this.toEnd,
      slots: slots ?? this.slots,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      learnedAt: learnedAt ?? this.learnedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (chunkIdx.present) {
      map['chunk_idx'] = Variable<int>(chunkIdx.value);
    }
    if (fromStart.present) {
      map['from_start'] = Variable<DateTime>(fromStart.value);
    }
    if (toStart.present) {
      map['to_start'] = Variable<DateTime>(toStart.value);
    }
    if (toEnd.present) {
      map['to_end'] = Variable<DateTime>(toEnd.value);
    }
    if (slots.present) {
      map['slots'] = Variable<int>(slots.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (learnedAt.present) {
      map['learned_at'] = Variable<DateTime>(learnedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserMovesCompanion(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('chunkIdx: $chunkIdx, ')
          ..write('fromStart: $fromStart, ')
          ..write('toStart: $toStart, ')
          ..write('toEnd: $toEnd, ')
          ..write('slots: $slots, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('learnedAt: $learnedAt')
          ..write(')'))
        .toString();
  }
}

class $FeedbackAsksTable extends FeedbackAsks
    with TableInfo<$FeedbackAsksTable, FeedbackAskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeedbackAsksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _askedAtMeta = const VerificationMeta(
    'askedAt',
  );
  @override
  late final GeneratedColumn<DateTime> askedAt = GeneratedColumn<DateTime>(
    'asked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answeredAtMeta = const VerificationMeta(
    'answeredAt',
  );
  @override
  late final GeneratedColumn<DateTime> answeredAt = GeneratedColumn<DateTime>(
    'answered_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pickedMeta = const VerificationMeta('picked');
  @override
  late final GeneratedColumn<bool> picked = GeneratedColumn<bool>(
    'picked',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("picked" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    taskId,
    askedAt,
    answeredAt,
    picked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feedback_asks';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeedbackAskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('asked_at')) {
      context.handle(
        _askedAtMeta,
        askedAt.isAcceptableOrUnknown(data['asked_at']!, _askedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_askedAtMeta);
    }
    if (data.containsKey('answered_at')) {
      context.handle(
        _answeredAtMeta,
        answeredAt.isAcceptableOrUnknown(data['answered_at']!, _answeredAtMeta),
      );
    }
    if (data.containsKey('picked')) {
      context.handle(
        _pickedMeta,
        picked.isAcceptableOrUnknown(data['picked']!, _pickedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FeedbackAskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeedbackAskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      askedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}asked_at'],
      )!,
      answeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}answered_at'],
      ),
      picked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}picked'],
      ),
    );
  }

  @override
  $FeedbackAsksTable createAlias(String alias) {
    return $FeedbackAsksTable(attachedDatabase, alias);
  }
}

class FeedbackAskRow extends DataClass implements Insertable<FeedbackAskRow> {
  final int id;
  final String taskId;
  final DateTime askedAt;
  final DateTime? answeredAt;

  /// True when the user picked one of the offered times.
  final bool? picked;
  const FeedbackAskRow({
    required this.id,
    required this.taskId,
    required this.askedAt,
    this.answeredAt,
    this.picked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['task_id'] = Variable<String>(taskId);
    map['asked_at'] = Variable<DateTime>(askedAt);
    if (!nullToAbsent || answeredAt != null) {
      map['answered_at'] = Variable<DateTime>(answeredAt);
    }
    if (!nullToAbsent || picked != null) {
      map['picked'] = Variable<bool>(picked);
    }
    return map;
  }

  FeedbackAsksCompanion toCompanion(bool nullToAbsent) {
    return FeedbackAsksCompanion(
      id: Value(id),
      taskId: Value(taskId),
      askedAt: Value(askedAt),
      answeredAt: answeredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(answeredAt),
      picked: picked == null && nullToAbsent
          ? const Value.absent()
          : Value(picked),
    );
  }

  factory FeedbackAskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeedbackAskRow(
      id: serializer.fromJson<int>(json['id']),
      taskId: serializer.fromJson<String>(json['taskId']),
      askedAt: serializer.fromJson<DateTime>(json['askedAt']),
      answeredAt: serializer.fromJson<DateTime?>(json['answeredAt']),
      picked: serializer.fromJson<bool?>(json['picked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'taskId': serializer.toJson<String>(taskId),
      'askedAt': serializer.toJson<DateTime>(askedAt),
      'answeredAt': serializer.toJson<DateTime?>(answeredAt),
      'picked': serializer.toJson<bool?>(picked),
    };
  }

  FeedbackAskRow copyWith({
    int? id,
    String? taskId,
    DateTime? askedAt,
    Value<DateTime?> answeredAt = const Value.absent(),
    Value<bool?> picked = const Value.absent(),
  }) => FeedbackAskRow(
    id: id ?? this.id,
    taskId: taskId ?? this.taskId,
    askedAt: askedAt ?? this.askedAt,
    answeredAt: answeredAt.present ? answeredAt.value : this.answeredAt,
    picked: picked.present ? picked.value : this.picked,
  );
  FeedbackAskRow copyWithCompanion(FeedbackAsksCompanion data) {
    return FeedbackAskRow(
      id: data.id.present ? data.id.value : this.id,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      askedAt: data.askedAt.present ? data.askedAt.value : this.askedAt,
      answeredAt: data.answeredAt.present
          ? data.answeredAt.value
          : this.answeredAt,
      picked: data.picked.present ? data.picked.value : this.picked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeedbackAskRow(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('askedAt: $askedAt, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('picked: $picked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, taskId, askedAt, answeredAt, picked);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeedbackAskRow &&
          other.id == this.id &&
          other.taskId == this.taskId &&
          other.askedAt == this.askedAt &&
          other.answeredAt == this.answeredAt &&
          other.picked == this.picked);
}

class FeedbackAsksCompanion extends UpdateCompanion<FeedbackAskRow> {
  final Value<int> id;
  final Value<String> taskId;
  final Value<DateTime> askedAt;
  final Value<DateTime?> answeredAt;
  final Value<bool?> picked;
  const FeedbackAsksCompanion({
    this.id = const Value.absent(),
    this.taskId = const Value.absent(),
    this.askedAt = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.picked = const Value.absent(),
  });
  FeedbackAsksCompanion.insert({
    this.id = const Value.absent(),
    required String taskId,
    required DateTime askedAt,
    this.answeredAt = const Value.absent(),
    this.picked = const Value.absent(),
  }) : taskId = Value(taskId),
       askedAt = Value(askedAt);
  static Insertable<FeedbackAskRow> custom({
    Expression<int>? id,
    Expression<String>? taskId,
    Expression<DateTime>? askedAt,
    Expression<DateTime>? answeredAt,
    Expression<bool>? picked,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (taskId != null) 'task_id': taskId,
      if (askedAt != null) 'asked_at': askedAt,
      if (answeredAt != null) 'answered_at': answeredAt,
      if (picked != null) 'picked': picked,
    });
  }

  FeedbackAsksCompanion copyWith({
    Value<int>? id,
    Value<String>? taskId,
    Value<DateTime>? askedAt,
    Value<DateTime?>? answeredAt,
    Value<bool?>? picked,
  }) {
    return FeedbackAsksCompanion(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      askedAt: askedAt ?? this.askedAt,
      answeredAt: answeredAt ?? this.answeredAt,
      picked: picked ?? this.picked,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (askedAt.present) {
      map['asked_at'] = Variable<DateTime>(askedAt.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<DateTime>(answeredAt.value);
    }
    if (picked.present) {
      map['picked'] = Variable<bool>(picked.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeedbackAsksCompanion(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('askedAt: $askedAt, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('picked: $picked')
          ..write(')'))
        .toString();
  }
}

class $AppStateTable extends AppState
    with TableInfo<$AppStateTable, AppStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppStateRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppStateTable createAlias(String alias) {
    return $AppStateTable(attachedDatabase, alias);
  }
}

class AppStateRow extends DataClass implements Insertable<AppStateRow> {
  final String key;
  final String value;
  const AppStateRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppStateCompanion toCompanion(bool nullToAbsent) {
    return AppStateCompanion(key: Value(key), value: Value(value));
  }

  factory AppStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppStateRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppStateRow copyWith({String? key, String? value}) =>
      AppStateRow(key: key ?? this.key, value: value ?? this.value);
  AppStateRow copyWithCompanion(AppStateCompanion data) {
    return AppStateRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppStateRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppStateRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppStateCompanion extends UpdateCompanion<AppStateRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppStateCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppStateCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppStateRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppStateCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppStateCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppStateCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$SequencerDatabase extends GeneratedDatabase {
  _$SequencerDatabase(QueryExecutor e) : super(e);
  $SequencerDatabaseManager get managers => $SequencerDatabaseManager(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $TaskTagsTable taskTags = $TaskTagsTable(this);
  late final $PlacementsTable placements = $PlacementsTable(this);
  late final $CalendarEventsTable calendarEvents = $CalendarEventsTable(this);
  late final $TravelBlocksTable travelBlocks = $TravelBlocksTable(this);
  late final $TravelCacheTable travelCache = $TravelCacheTable(this);
  late final $TravelRulesTable travelRules = $TravelRulesTable(this);
  late final $PlacesTable places = $PlacesTable(this);
  late final $PlaceContextsTable placeContexts = $PlaceContextsTable(this);
  late final $SyncStatesTable syncStates = $SyncStatesTable(this);
  late final $DecisionsTable decisions = $DecisionsTable(this);
  late final $ScorerStatesTable scorerStates = $ScorerStatesTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $UserMovesTable userMoves = $UserMovesTable(this);
  late final $FeedbackAsksTable feedbackAsks = $FeedbackAsksTable(this);
  late final $AppStateTable appState = $AppStateTable(this);
  late final Index placementsTask = Index(
    'placements_task',
    'CREATE INDEX placements_task ON placements (task_id)',
  );
  late final Index placementsStart = Index(
    'placements_start',
    'CREATE INDEX placements_start ON placements (start_at)',
  );
  late final Index eventsStart = Index(
    'events_start',
    'CREATE INDEX events_start ON calendar_events (start_at)',
  );
  late final Index decisionsCreated = Index(
    'decisions_created',
    'CREATE INDEX decisions_created ON decisions (created_at)',
  );
  late final Index userMovesPending = Index(
    'user_moves_pending',
    'CREATE INDEX user_moves_pending ON user_moves (learned_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    tasks,
    taskTags,
    placements,
    calendarEvents,
    travelBlocks,
    travelCache,
    travelRules,
    places,
    placeContexts,
    syncStates,
    decisions,
    scorerStates,
    appSettings,
    userMoves,
    feedbackAsks,
    appState,
    placementsTask,
    placementsStart,
    eventsStart,
    decisionsCreated,
    userMovesPending,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tasks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('task_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tasks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('placements', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'places',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('place_contexts', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$TasksTableCreateCompanionBuilder =
    TasksCompanion Function({
      required String id,
      required String line,
      Value<TaskStatus> status,
      Value<String?> priority,
      Value<String?> due,
      Value<int?> durationMin,
      Value<int?> winStartMin,
      Value<int?> winEndMin,
      Value<String?> place,
      Value<int?> travelMode,
      Value<bool?> splittable,
      Value<bool> owned,
      required DateTime createdAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$TasksTableUpdateCompanionBuilder =
    TasksCompanion Function({
      Value<String> id,
      Value<String> line,
      Value<TaskStatus> status,
      Value<String?> priority,
      Value<String?> due,
      Value<int?> durationMin,
      Value<int?> winStartMin,
      Value<int?> winEndMin,
      Value<String?> place,
      Value<int?> travelMode,
      Value<bool?> splittable,
      Value<bool> owned,
      Value<DateTime> createdAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

final class $$TasksTableReferences
    extends BaseReferences<_$SequencerDatabase, $TasksTable, TaskRow> {
  $$TasksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TaskTagsTable, List<TaskTagRow>>
  _taskTagsRefsTable(_$SequencerDatabase db) => MultiTypedResultKey.fromTable(
    db.taskTags,
    aliasName: $_aliasNameGenerator(db.tasks.id, db.taskTags.taskId),
  );

  $$TaskTagsTableProcessedTableManager get taskTagsRefs {
    final manager = $$TaskTagsTableTableManager(
      $_db,
      $_db.taskTags,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_taskTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlacementsTable, List<PlacementRow>>
  _placementsRefsTable(_$SequencerDatabase db) => MultiTypedResultKey.fromTable(
    db.placements,
    aliasName: $_aliasNameGenerator(db.tasks.id, db.placements.taskId),
  );

  $$PlacementsTableProcessedTableManager get placementsRefs {
    final manager = $$PlacementsTableTableManager(
      $_db,
      $_db.placements,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_placementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TasksTableFilterComposer
    extends Composer<_$SequencerDatabase, $TasksTable> {
  $$TasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TaskStatus, TaskStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get winStartMin => $composableBuilder(
    column: $table.winStartMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get winEndMin => $composableBuilder(
    column: $table.winEndMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get travelMode => $composableBuilder(
    column: $table.travelMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get splittable => $composableBuilder(
    column: $table.splittable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get owned => $composableBuilder(
    column: $table.owned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> taskTagsRefs(
    Expression<bool> Function($$TaskTagsTableFilterComposer f) f,
  ) {
    final $$TaskTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskTags,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskTagsTableFilterComposer(
            $db: $db,
            $table: $db.taskTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> placementsRefs(
    Expression<bool> Function($$PlacementsTableFilterComposer f) f,
  ) {
    final $$PlacementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.placements,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacementsTableFilterComposer(
            $db: $db,
            $table: $db.placements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TasksTableOrderingComposer
    extends Composer<_$SequencerDatabase, $TasksTable> {
  $$TasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get winStartMin => $composableBuilder(
    column: $table.winStartMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get winEndMin => $composableBuilder(
    column: $table.winEndMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get travelMode => $composableBuilder(
    column: $table.travelMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get splittable => $composableBuilder(
    column: $table.splittable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get owned => $composableBuilder(
    column: $table.owned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TasksTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get line =>
      $composableBuilder(column: $table.line, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TaskStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);

  GeneratedColumn<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get winStartMin => $composableBuilder(
    column: $table.winStartMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get winEndMin =>
      $composableBuilder(column: $table.winEndMin, builder: (column) => column);

  GeneratedColumn<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumn<int> get travelMode => $composableBuilder(
    column: $table.travelMode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get splittable => $composableBuilder(
    column: $table.splittable,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get owned =>
      $composableBuilder(column: $table.owned, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  Expression<T> taskTagsRefs<T extends Object>(
    Expression<T> Function($$TaskTagsTableAnnotationComposer a) f,
  ) {
    final $$TaskTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskTags,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.taskTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> placementsRefs<T extends Object>(
    Expression<T> Function($$PlacementsTableAnnotationComposer a) f,
  ) {
    final $$PlacementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.placements,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacementsTableAnnotationComposer(
            $db: $db,
            $table: $db.placements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $TasksTable,
          TaskRow,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (TaskRow, $$TasksTableReferences),
          TaskRow,
          PrefetchHooks Function({bool taskTagsRefs, bool placementsRefs})
        > {
  $$TasksTableTableManager(_$SequencerDatabase db, $TasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> line = const Value.absent(),
                Value<TaskStatus> status = const Value.absent(),
                Value<String?> priority = const Value.absent(),
                Value<String?> due = const Value.absent(),
                Value<int?> durationMin = const Value.absent(),
                Value<int?> winStartMin = const Value.absent(),
                Value<int?> winEndMin = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<int?> travelMode = const Value.absent(),
                Value<bool?> splittable = const Value.absent(),
                Value<bool> owned = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                line: line,
                status: status,
                priority: priority,
                due: due,
                durationMin: durationMin,
                winStartMin: winStartMin,
                winEndMin: winEndMin,
                place: place,
                travelMode: travelMode,
                splittable: splittable,
                owned: owned,
                createdAt: createdAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String line,
                Value<TaskStatus> status = const Value.absent(),
                Value<String?> priority = const Value.absent(),
                Value<String?> due = const Value.absent(),
                Value<int?> durationMin = const Value.absent(),
                Value<int?> winStartMin = const Value.absent(),
                Value<int?> winEndMin = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<int?> travelMode = const Value.absent(),
                Value<bool?> splittable = const Value.absent(),
                Value<bool> owned = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                line: line,
                status: status,
                priority: priority,
                due: due,
                durationMin: durationMin,
                winStartMin: winStartMin,
                winEndMin: winEndMin,
                place: place,
                travelMode: travelMode,
                splittable: splittable,
                owned: owned,
                createdAt: createdAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$TasksTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({taskTagsRefs = false, placementsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (taskTagsRefs) db.taskTags,
                    if (placementsRefs) db.placements,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (taskTagsRefs)
                        await $_getPrefetchedData<
                          TaskRow,
                          $TasksTable,
                          TaskTagRow
                        >(
                          currentTable: table,
                          referencedTable: $$TasksTableReferences
                              ._taskTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TasksTableReferences(
                                db,
                                table,
                                p0,
                              ).taskTagsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.taskId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (placementsRefs)
                        await $_getPrefetchedData<
                          TaskRow,
                          $TasksTable,
                          PlacementRow
                        >(
                          currentTable: table,
                          referencedTable: $$TasksTableReferences
                              ._placementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TasksTableReferences(
                                db,
                                table,
                                p0,
                              ).placementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.taskId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TasksTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $TasksTable,
      TaskRow,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (TaskRow, $$TasksTableReferences),
      TaskRow,
      PrefetchHooks Function({bool taskTagsRefs, bool placementsRefs})
    >;
typedef $$TaskTagsTableCreateCompanionBuilder =
    TaskTagsCompanion Function({
      required String taskId,
      required String kind,
      required String value,
      Value<int> rowid,
    });
typedef $$TaskTagsTableUpdateCompanionBuilder =
    TaskTagsCompanion Function({
      Value<String> taskId,
      Value<String> kind,
      Value<String> value,
      Value<int> rowid,
    });

final class $$TaskTagsTableReferences
    extends BaseReferences<_$SequencerDatabase, $TaskTagsTable, TaskTagRow> {
  $$TaskTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TasksTable _taskIdTable(_$SequencerDatabase db) => db.tasks
      .createAlias($_aliasNameGenerator(db.taskTags.taskId, db.tasks.id));

  $$TasksTableProcessedTableManager get taskId {
    final $_column = $_itemColumn<String>('task_id')!;

    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TaskTagsTableFilterComposer
    extends Composer<_$SequencerDatabase, $TaskTagsTable> {
  $$TaskTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  $$TasksTableFilterComposer get taskId {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskTagsTableOrderingComposer
    extends Composer<_$SequencerDatabase, $TaskTagsTable> {
  $$TaskTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  $$TasksTableOrderingComposer get taskId {
    final $$TasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskTagsTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $TaskTagsTable> {
  $$TaskTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  $$TasksTableAnnotationComposer get taskId {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskTagsTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $TaskTagsTable,
          TaskTagRow,
          $$TaskTagsTableFilterComposer,
          $$TaskTagsTableOrderingComposer,
          $$TaskTagsTableAnnotationComposer,
          $$TaskTagsTableCreateCompanionBuilder,
          $$TaskTagsTableUpdateCompanionBuilder,
          (TaskTagRow, $$TaskTagsTableReferences),
          TaskTagRow,
          PrefetchHooks Function({bool taskId})
        > {
  $$TaskTagsTableTableManager(_$SequencerDatabase db, $TaskTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> taskId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskTagsCompanion(
                taskId: taskId,
                kind: kind,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String taskId,
                required String kind,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => TaskTagsCompanion.insert(
                taskId: taskId,
                kind: kind,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TaskTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({taskId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (taskId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.taskId,
                                referencedTable: $$TaskTagsTableReferences
                                    ._taskIdTable(db),
                                referencedColumn: $$TaskTagsTableReferences
                                    ._taskIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TaskTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $TaskTagsTable,
      TaskTagRow,
      $$TaskTagsTableFilterComposer,
      $$TaskTagsTableOrderingComposer,
      $$TaskTagsTableAnnotationComposer,
      $$TaskTagsTableCreateCompanionBuilder,
      $$TaskTagsTableUpdateCompanionBuilder,
      (TaskTagRow, $$TaskTagsTableReferences),
      TaskTagRow,
      PrefetchHooks Function({bool taskId})
    >;
typedef $$PlacementsTableCreateCompanionBuilder =
    PlacementsCompanion Function({
      Value<int> id,
      required String taskId,
      required int chunkIdx,
      required int chunkCount,
      required DateTime startAt,
      required DateTime endAt,
      required int slots,
      required PlacementState state,
      Value<bool> pinned,
      Value<String?> eventId,
    });
typedef $$PlacementsTableUpdateCompanionBuilder =
    PlacementsCompanion Function({
      Value<int> id,
      Value<String> taskId,
      Value<int> chunkIdx,
      Value<int> chunkCount,
      Value<DateTime> startAt,
      Value<DateTime> endAt,
      Value<int> slots,
      Value<PlacementState> state,
      Value<bool> pinned,
      Value<String?> eventId,
    });

final class $$PlacementsTableReferences
    extends
        BaseReferences<_$SequencerDatabase, $PlacementsTable, PlacementRow> {
  $$PlacementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TasksTable _taskIdTable(_$SequencerDatabase db) => db.tasks
      .createAlias($_aliasNameGenerator(db.placements.taskId, db.tasks.id));

  $$TasksTableProcessedTableManager get taskId {
    final $_column = $_itemColumn<String>('task_id')!;

    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlacementsTableFilterComposer
    extends Composer<_$SequencerDatabase, $PlacementsTable> {
  $$PlacementsTableFilterComposer({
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

  ColumnFilters<int> get chunkIdx => $composableBuilder(
    column: $table.chunkIdx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chunkCount => $composableBuilder(
    column: $table.chunkCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get slots => $composableBuilder(
    column: $table.slots,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PlacementState, PlacementState, String>
  get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  $$TasksTableFilterComposer get taskId {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlacementsTableOrderingComposer
    extends Composer<_$SequencerDatabase, $PlacementsTable> {
  $$PlacementsTableOrderingComposer({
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

  ColumnOrderings<int> get chunkIdx => $composableBuilder(
    column: $table.chunkIdx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chunkCount => $composableBuilder(
    column: $table.chunkCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get slots => $composableBuilder(
    column: $table.slots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  $$TasksTableOrderingComposer get taskId {
    final $$TasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlacementsTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $PlacementsTable> {
  $$PlacementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get chunkIdx =>
      $composableBuilder(column: $table.chunkIdx, builder: (column) => column);

  GeneratedColumn<int> get chunkCount => $composableBuilder(
    column: $table.chunkCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startAt =>
      $composableBuilder(column: $table.startAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endAt =>
      $composableBuilder(column: $table.endAt, builder: (column) => column);

  GeneratedColumn<int> get slots =>
      $composableBuilder(column: $table.slots, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PlacementState, String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  $$TasksTableAnnotationComposer get taskId {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlacementsTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $PlacementsTable,
          PlacementRow,
          $$PlacementsTableFilterComposer,
          $$PlacementsTableOrderingComposer,
          $$PlacementsTableAnnotationComposer,
          $$PlacementsTableCreateCompanionBuilder,
          $$PlacementsTableUpdateCompanionBuilder,
          (PlacementRow, $$PlacementsTableReferences),
          PlacementRow,
          PrefetchHooks Function({bool taskId})
        > {
  $$PlacementsTableTableManager(_$SequencerDatabase db, $PlacementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlacementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlacementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlacementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<int> chunkIdx = const Value.absent(),
                Value<int> chunkCount = const Value.absent(),
                Value<DateTime> startAt = const Value.absent(),
                Value<DateTime> endAt = const Value.absent(),
                Value<int> slots = const Value.absent(),
                Value<PlacementState> state = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
              }) => PlacementsCompanion(
                id: id,
                taskId: taskId,
                chunkIdx: chunkIdx,
                chunkCount: chunkCount,
                startAt: startAt,
                endAt: endAt,
                slots: slots,
                state: state,
                pinned: pinned,
                eventId: eventId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String taskId,
                required int chunkIdx,
                required int chunkCount,
                required DateTime startAt,
                required DateTime endAt,
                required int slots,
                required PlacementState state,
                Value<bool> pinned = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
              }) => PlacementsCompanion.insert(
                id: id,
                taskId: taskId,
                chunkIdx: chunkIdx,
                chunkCount: chunkCount,
                startAt: startAt,
                endAt: endAt,
                slots: slots,
                state: state,
                pinned: pinned,
                eventId: eventId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PlacementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({taskId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (taskId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.taskId,
                                referencedTable: $$PlacementsTableReferences
                                    ._taskIdTable(db),
                                referencedColumn: $$PlacementsTableReferences
                                    ._taskIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PlacementsTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $PlacementsTable,
      PlacementRow,
      $$PlacementsTableFilterComposer,
      $$PlacementsTableOrderingComposer,
      $$PlacementsTableAnnotationComposer,
      $$PlacementsTableCreateCompanionBuilder,
      $$PlacementsTableUpdateCompanionBuilder,
      (PlacementRow, $$PlacementsTableReferences),
      PlacementRow,
      PrefetchHooks Function({bool taskId})
    >;
typedef $$CalendarEventsTableCreateCompanionBuilder =
    CalendarEventsCompanion Function({
      required String id,
      required String calendarId,
      required DateTime startAt,
      required DateTime endAt,
      required String title,
      Value<String?> location,
      required Ownership ownership,
      Value<String?> etag,
      required DateTime updatedAt,
      Value<String?> taskId,
      Value<String?> contentSig,
      Value<int> rowid,
    });
typedef $$CalendarEventsTableUpdateCompanionBuilder =
    CalendarEventsCompanion Function({
      Value<String> id,
      Value<String> calendarId,
      Value<DateTime> startAt,
      Value<DateTime> endAt,
      Value<String> title,
      Value<String?> location,
      Value<Ownership> ownership,
      Value<String?> etag,
      Value<DateTime> updatedAt,
      Value<String?> taskId,
      Value<String?> contentSig,
      Value<int> rowid,
    });

class $$CalendarEventsTableFilterComposer
    extends Composer<_$SequencerDatabase, $CalendarEventsTable> {
  $$CalendarEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Ownership, Ownership, String> get ownership =>
      $composableBuilder(
        column: $table.ownership,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentSig => $composableBuilder(
    column: $table.contentSig,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CalendarEventsTableOrderingComposer
    extends Composer<_$SequencerDatabase, $CalendarEventsTable> {
  $$CalendarEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownership => $composableBuilder(
    column: $table.ownership,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentSig => $composableBuilder(
    column: $table.contentSig,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CalendarEventsTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $CalendarEventsTable> {
  $$CalendarEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startAt =>
      $composableBuilder(column: $table.startAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endAt =>
      $composableBuilder(column: $table.endAt, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Ownership, String> get ownership =>
      $composableBuilder(column: $table.ownership, builder: (column) => column);

  GeneratedColumn<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get contentSig => $composableBuilder(
    column: $table.contentSig,
    builder: (column) => column,
  );
}

class $$CalendarEventsTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $CalendarEventsTable,
          EventRow,
          $$CalendarEventsTableFilterComposer,
          $$CalendarEventsTableOrderingComposer,
          $$CalendarEventsTableAnnotationComposer,
          $$CalendarEventsTableCreateCompanionBuilder,
          $$CalendarEventsTableUpdateCompanionBuilder,
          (
            EventRow,
            BaseReferences<_$SequencerDatabase, $CalendarEventsTable, EventRow>,
          ),
          EventRow,
          PrefetchHooks Function()
        > {
  $$CalendarEventsTableTableManager(
    _$SequencerDatabase db,
    $CalendarEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalendarEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalendarEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalendarEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> calendarId = const Value.absent(),
                Value<DateTime> startAt = const Value.absent(),
                Value<DateTime> endAt = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<Ownership> ownership = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                Value<String?> contentSig = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalendarEventsCompanion(
                id: id,
                calendarId: calendarId,
                startAt: startAt,
                endAt: endAt,
                title: title,
                location: location,
                ownership: ownership,
                etag: etag,
                updatedAt: updatedAt,
                taskId: taskId,
                contentSig: contentSig,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String calendarId,
                required DateTime startAt,
                required DateTime endAt,
                required String title,
                Value<String?> location = const Value.absent(),
                required Ownership ownership,
                Value<String?> etag = const Value.absent(),
                required DateTime updatedAt,
                Value<String?> taskId = const Value.absent(),
                Value<String?> contentSig = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalendarEventsCompanion.insert(
                id: id,
                calendarId: calendarId,
                startAt: startAt,
                endAt: endAt,
                title: title,
                location: location,
                ownership: ownership,
                etag: etag,
                updatedAt: updatedAt,
                taskId: taskId,
                contentSig: contentSig,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CalendarEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $CalendarEventsTable,
      EventRow,
      $$CalendarEventsTableFilterComposer,
      $$CalendarEventsTableOrderingComposer,
      $$CalendarEventsTableAnnotationComposer,
      $$CalendarEventsTableCreateCompanionBuilder,
      $$CalendarEventsTableUpdateCompanionBuilder,
      (
        EventRow,
        BaseReferences<_$SequencerDatabase, $CalendarEventsTable, EventRow>,
      ),
      EventRow,
      PrefetchHooks Function()
    >;
typedef $$TravelBlocksTableCreateCompanionBuilder =
    TravelBlocksCompanion Function({
      Value<int> id,
      required String fromKey,
      required String toKey,
      required DateTime startAt,
      required DateTime endAt,
      required int mode,
      required int minutes,
      required TravelSourceKind source,
      Value<String?> eventId,
    });
typedef $$TravelBlocksTableUpdateCompanionBuilder =
    TravelBlocksCompanion Function({
      Value<int> id,
      Value<String> fromKey,
      Value<String> toKey,
      Value<DateTime> startAt,
      Value<DateTime> endAt,
      Value<int> mode,
      Value<int> minutes,
      Value<TravelSourceKind> source,
      Value<String?> eventId,
    });

class $$TravelBlocksTableFilterComposer
    extends Composer<_$SequencerDatabase, $TravelBlocksTable> {
  $$TravelBlocksTableFilterComposer({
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

  ColumnFilters<String> get fromKey => $composableBuilder(
    column: $table.fromKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toKey => $composableBuilder(
    column: $table.toKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TravelSourceKind, TravelSourceKind, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TravelBlocksTableOrderingComposer
    extends Composer<_$SequencerDatabase, $TravelBlocksTable> {
  $$TravelBlocksTableOrderingComposer({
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

  ColumnOrderings<String> get fromKey => $composableBuilder(
    column: $table.fromKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toKey => $composableBuilder(
    column: $table.toKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TravelBlocksTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $TravelBlocksTable> {
  $$TravelBlocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fromKey =>
      $composableBuilder(column: $table.fromKey, builder: (column) => column);

  GeneratedColumn<String> get toKey =>
      $composableBuilder(column: $table.toKey, builder: (column) => column);

  GeneratedColumn<DateTime> get startAt =>
      $composableBuilder(column: $table.startAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endAt =>
      $composableBuilder(column: $table.endAt, builder: (column) => column);

  GeneratedColumn<int> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TravelSourceKind, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);
}

class $$TravelBlocksTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $TravelBlocksTable,
          TravelBlockRow,
          $$TravelBlocksTableFilterComposer,
          $$TravelBlocksTableOrderingComposer,
          $$TravelBlocksTableAnnotationComposer,
          $$TravelBlocksTableCreateCompanionBuilder,
          $$TravelBlocksTableUpdateCompanionBuilder,
          (
            TravelBlockRow,
            BaseReferences<
              _$SequencerDatabase,
              $TravelBlocksTable,
              TravelBlockRow
            >,
          ),
          TravelBlockRow,
          PrefetchHooks Function()
        > {
  $$TravelBlocksTableTableManager(
    _$SequencerDatabase db,
    $TravelBlocksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TravelBlocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TravelBlocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TravelBlocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> fromKey = const Value.absent(),
                Value<String> toKey = const Value.absent(),
                Value<DateTime> startAt = const Value.absent(),
                Value<DateTime> endAt = const Value.absent(),
                Value<int> mode = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<TravelSourceKind> source = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
              }) => TravelBlocksCompanion(
                id: id,
                fromKey: fromKey,
                toKey: toKey,
                startAt: startAt,
                endAt: endAt,
                mode: mode,
                minutes: minutes,
                source: source,
                eventId: eventId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String fromKey,
                required String toKey,
                required DateTime startAt,
                required DateTime endAt,
                required int mode,
                required int minutes,
                required TravelSourceKind source,
                Value<String?> eventId = const Value.absent(),
              }) => TravelBlocksCompanion.insert(
                id: id,
                fromKey: fromKey,
                toKey: toKey,
                startAt: startAt,
                endAt: endAt,
                mode: mode,
                minutes: minutes,
                source: source,
                eventId: eventId,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TravelBlocksTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $TravelBlocksTable,
      TravelBlockRow,
      $$TravelBlocksTableFilterComposer,
      $$TravelBlocksTableOrderingComposer,
      $$TravelBlocksTableAnnotationComposer,
      $$TravelBlocksTableCreateCompanionBuilder,
      $$TravelBlocksTableUpdateCompanionBuilder,
      (
        TravelBlockRow,
        BaseReferences<_$SequencerDatabase, $TravelBlocksTable, TravelBlockRow>,
      ),
      TravelBlockRow,
      PrefetchHooks Function()
    >;
typedef $$TravelCacheTableCreateCompanionBuilder =
    TravelCacheCompanion Function({
      required String key,
      required String provider,
      required int minutes,
      Value<int?> meters,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$TravelCacheTableUpdateCompanionBuilder =
    TravelCacheCompanion Function({
      Value<String> key,
      Value<String> provider,
      Value<int> minutes,
      Value<int?> meters,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$TravelCacheTableFilterComposer
    extends Composer<_$SequencerDatabase, $TravelCacheTable> {
  $$TravelCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get meters => $composableBuilder(
    column: $table.meters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TravelCacheTableOrderingComposer
    extends Composer<_$SequencerDatabase, $TravelCacheTable> {
  $$TravelCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get meters => $composableBuilder(
    column: $table.meters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TravelCacheTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $TravelCacheTable> {
  $$TravelCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<int> get meters =>
      $composableBuilder(column: $table.meters, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$TravelCacheTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $TravelCacheTable,
          TravelCacheRow,
          $$TravelCacheTableFilterComposer,
          $$TravelCacheTableOrderingComposer,
          $$TravelCacheTableAnnotationComposer,
          $$TravelCacheTableCreateCompanionBuilder,
          $$TravelCacheTableUpdateCompanionBuilder,
          (
            TravelCacheRow,
            BaseReferences<
              _$SequencerDatabase,
              $TravelCacheTable,
              TravelCacheRow
            >,
          ),
          TravelCacheRow,
          PrefetchHooks Function()
        > {
  $$TravelCacheTableTableManager(
    _$SequencerDatabase db,
    $TravelCacheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TravelCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TravelCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TravelCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> provider = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<int?> meters = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TravelCacheCompanion(
                key: key,
                provider: provider,
                minutes: minutes,
                meters: meters,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String provider,
                required int minutes,
                Value<int?> meters = const Value.absent(),
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => TravelCacheCompanion.insert(
                key: key,
                provider: provider,
                minutes: minutes,
                meters: meters,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TravelCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $TravelCacheTable,
      TravelCacheRow,
      $$TravelCacheTableFilterComposer,
      $$TravelCacheTableOrderingComposer,
      $$TravelCacheTableAnnotationComposer,
      $$TravelCacheTableCreateCompanionBuilder,
      $$TravelCacheTableUpdateCompanionBuilder,
      (
        TravelCacheRow,
        BaseReferences<_$SequencerDatabase, $TravelCacheTable, TravelCacheRow>,
      ),
      TravelCacheRow,
      PrefetchHooks Function()
    >;
typedef $$TravelRulesTableCreateCompanionBuilder =
    TravelRulesCompanion Function({
      required int fromPlace,
      required int toPlace,
      required int mode,
      required TravelPolicyKind policy,
      Value<int> fixedMinutes,
      Value<int> rowid,
    });
typedef $$TravelRulesTableUpdateCompanionBuilder =
    TravelRulesCompanion Function({
      Value<int> fromPlace,
      Value<int> toPlace,
      Value<int> mode,
      Value<TravelPolicyKind> policy,
      Value<int> fixedMinutes,
      Value<int> rowid,
    });

class $$TravelRulesTableFilterComposer
    extends Composer<_$SequencerDatabase, $TravelRulesTable> {
  $$TravelRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get fromPlace => $composableBuilder(
    column: $table.fromPlace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get toPlace => $composableBuilder(
    column: $table.toPlace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TravelPolicyKind, TravelPolicyKind, String>
  get policy => $composableBuilder(
    column: $table.policy,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get fixedMinutes => $composableBuilder(
    column: $table.fixedMinutes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TravelRulesTableOrderingComposer
    extends Composer<_$SequencerDatabase, $TravelRulesTable> {
  $$TravelRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get fromPlace => $composableBuilder(
    column: $table.fromPlace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get toPlace => $composableBuilder(
    column: $table.toPlace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get policy => $composableBuilder(
    column: $table.policy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fixedMinutes => $composableBuilder(
    column: $table.fixedMinutes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TravelRulesTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $TravelRulesTable> {
  $$TravelRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get fromPlace =>
      $composableBuilder(column: $table.fromPlace, builder: (column) => column);

  GeneratedColumn<int> get toPlace =>
      $composableBuilder(column: $table.toPlace, builder: (column) => column);

  GeneratedColumn<int> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TravelPolicyKind, String> get policy =>
      $composableBuilder(column: $table.policy, builder: (column) => column);

  GeneratedColumn<int> get fixedMinutes => $composableBuilder(
    column: $table.fixedMinutes,
    builder: (column) => column,
  );
}

class $$TravelRulesTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $TravelRulesTable,
          TravelRuleRow,
          $$TravelRulesTableFilterComposer,
          $$TravelRulesTableOrderingComposer,
          $$TravelRulesTableAnnotationComposer,
          $$TravelRulesTableCreateCompanionBuilder,
          $$TravelRulesTableUpdateCompanionBuilder,
          (
            TravelRuleRow,
            BaseReferences<
              _$SequencerDatabase,
              $TravelRulesTable,
              TravelRuleRow
            >,
          ),
          TravelRuleRow,
          PrefetchHooks Function()
        > {
  $$TravelRulesTableTableManager(
    _$SequencerDatabase db,
    $TravelRulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TravelRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TravelRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TravelRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> fromPlace = const Value.absent(),
                Value<int> toPlace = const Value.absent(),
                Value<int> mode = const Value.absent(),
                Value<TravelPolicyKind> policy = const Value.absent(),
                Value<int> fixedMinutes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TravelRulesCompanion(
                fromPlace: fromPlace,
                toPlace: toPlace,
                mode: mode,
                policy: policy,
                fixedMinutes: fixedMinutes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int fromPlace,
                required int toPlace,
                required int mode,
                required TravelPolicyKind policy,
                Value<int> fixedMinutes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TravelRulesCompanion.insert(
                fromPlace: fromPlace,
                toPlace: toPlace,
                mode: mode,
                policy: policy,
                fixedMinutes: fixedMinutes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TravelRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $TravelRulesTable,
      TravelRuleRow,
      $$TravelRulesTableFilterComposer,
      $$TravelRulesTableOrderingComposer,
      $$TravelRulesTableAnnotationComposer,
      $$TravelRulesTableCreateCompanionBuilder,
      $$TravelRulesTableUpdateCompanionBuilder,
      (
        TravelRuleRow,
        BaseReferences<_$SequencerDatabase, $TravelRulesTable, TravelRuleRow>,
      ),
      TravelRuleRow,
      PrefetchHooks Function()
    >;
typedef $$PlacesTableCreateCompanionBuilder =
    PlacesCompanion Function({
      Value<int> id,
      required String name,
      required String address,
      Value<double?> lat,
      Value<double?> lng,
    });
typedef $$PlacesTableUpdateCompanionBuilder =
    PlacesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> address,
      Value<double?> lat,
      Value<double?> lng,
    });

final class $$PlacesTableReferences
    extends BaseReferences<_$SequencerDatabase, $PlacesTable, PlaceRow> {
  $$PlacesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlaceContextsTable, List<PlaceContextRow>>
  _placeContextsRefsTable(_$SequencerDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.placeContexts,
        aliasName: $_aliasNameGenerator(db.places.id, db.placeContexts.placeId),
      );

  $$PlaceContextsTableProcessedTableManager get placeContextsRefs {
    final manager = $$PlaceContextsTableTableManager(
      $_db,
      $_db.placeContexts,
    ).filter((f) => f.placeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_placeContextsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlacesTableFilterComposer
    extends Composer<_$SequencerDatabase, $PlacesTable> {
  $$PlacesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> placeContextsRefs(
    Expression<bool> Function($$PlaceContextsTableFilterComposer f) f,
  ) {
    final $$PlaceContextsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.placeContexts,
      getReferencedColumn: (t) => t.placeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaceContextsTableFilterComposer(
            $db: $db,
            $table: $db.placeContexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlacesTableOrderingComposer
    extends Composer<_$SequencerDatabase, $PlacesTable> {
  $$PlacesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlacesTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $PlacesTable> {
  $$PlacesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  Expression<T> placeContextsRefs<T extends Object>(
    Expression<T> Function($$PlaceContextsTableAnnotationComposer a) f,
  ) {
    final $$PlaceContextsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.placeContexts,
      getReferencedColumn: (t) => t.placeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaceContextsTableAnnotationComposer(
            $db: $db,
            $table: $db.placeContexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlacesTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $PlacesTable,
          PlaceRow,
          $$PlacesTableFilterComposer,
          $$PlacesTableOrderingComposer,
          $$PlacesTableAnnotationComposer,
          $$PlacesTableCreateCompanionBuilder,
          $$PlacesTableUpdateCompanionBuilder,
          (PlaceRow, $$PlacesTableReferences),
          PlaceRow,
          PrefetchHooks Function({bool placeContextsRefs})
        > {
  $$PlacesTableTableManager(_$SequencerDatabase db, $PlacesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlacesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlacesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlacesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
              }) => PlacesCompanion(
                id: id,
                name: name,
                address: address,
                lat: lat,
                lng: lng,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String address,
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
              }) => PlacesCompanion.insert(
                id: id,
                name: name,
                address: address,
                lat: lat,
                lng: lng,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$PlacesTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({placeContextsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (placeContextsRefs) db.placeContexts,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (placeContextsRefs)
                    await $_getPrefetchedData<
                      PlaceRow,
                      $PlacesTable,
                      PlaceContextRow
                    >(
                      currentTable: table,
                      referencedTable: $$PlacesTableReferences
                          ._placeContextsRefsTable(db),
                      managerFromTypedResult: (p0) => $$PlacesTableReferences(
                        db,
                        table,
                        p0,
                      ).placeContextsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.placeId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PlacesTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $PlacesTable,
      PlaceRow,
      $$PlacesTableFilterComposer,
      $$PlacesTableOrderingComposer,
      $$PlacesTableAnnotationComposer,
      $$PlacesTableCreateCompanionBuilder,
      $$PlacesTableUpdateCompanionBuilder,
      (PlaceRow, $$PlacesTableReferences),
      PlaceRow,
      PrefetchHooks Function({bool placeContextsRefs})
    >;
typedef $$PlaceContextsTableCreateCompanionBuilder =
    PlaceContextsCompanion Function({
      required int placeId,
      required String context,
      Value<int> rowid,
    });
typedef $$PlaceContextsTableUpdateCompanionBuilder =
    PlaceContextsCompanion Function({
      Value<int> placeId,
      Value<String> context,
      Value<int> rowid,
    });

final class $$PlaceContextsTableReferences
    extends
        BaseReferences<
          _$SequencerDatabase,
          $PlaceContextsTable,
          PlaceContextRow
        > {
  $$PlaceContextsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlacesTable _placeIdTable(_$SequencerDatabase db) =>
      db.places.createAlias(
        $_aliasNameGenerator(db.placeContexts.placeId, db.places.id),
      );

  $$PlacesTableProcessedTableManager get placeId {
    final $_column = $_itemColumn<int>('place_id')!;

    final manager = $$PlacesTableTableManager(
      $_db,
      $_db.places,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_placeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlaceContextsTableFilterComposer
    extends Composer<_$SequencerDatabase, $PlaceContextsTable> {
  $$PlaceContextsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get context => $composableBuilder(
    column: $table.context,
    builder: (column) => ColumnFilters(column),
  );

  $$PlacesTableFilterComposer get placeId {
    final $$PlacesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.placeId,
      referencedTable: $db.places,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacesTableFilterComposer(
            $db: $db,
            $table: $db.places,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaceContextsTableOrderingComposer
    extends Composer<_$SequencerDatabase, $PlaceContextsTable> {
  $$PlaceContextsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get context => $composableBuilder(
    column: $table.context,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlacesTableOrderingComposer get placeId {
    final $$PlacesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.placeId,
      referencedTable: $db.places,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacesTableOrderingComposer(
            $db: $db,
            $table: $db.places,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaceContextsTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $PlaceContextsTable> {
  $$PlaceContextsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get context =>
      $composableBuilder(column: $table.context, builder: (column) => column);

  $$PlacesTableAnnotationComposer get placeId {
    final $$PlacesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.placeId,
      referencedTable: $db.places,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacesTableAnnotationComposer(
            $db: $db,
            $table: $db.places,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaceContextsTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $PlaceContextsTable,
          PlaceContextRow,
          $$PlaceContextsTableFilterComposer,
          $$PlaceContextsTableOrderingComposer,
          $$PlaceContextsTableAnnotationComposer,
          $$PlaceContextsTableCreateCompanionBuilder,
          $$PlaceContextsTableUpdateCompanionBuilder,
          (PlaceContextRow, $$PlaceContextsTableReferences),
          PlaceContextRow,
          PrefetchHooks Function({bool placeId})
        > {
  $$PlaceContextsTableTableManager(
    _$SequencerDatabase db,
    $PlaceContextsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaceContextsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaceContextsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaceContextsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> placeId = const Value.absent(),
                Value<String> context = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaceContextsCompanion(
                placeId: placeId,
                context: context,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int placeId,
                required String context,
                Value<int> rowid = const Value.absent(),
              }) => PlaceContextsCompanion.insert(
                placeId: placeId,
                context: context,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PlaceContextsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({placeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (placeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.placeId,
                                referencedTable: $$PlaceContextsTableReferences
                                    ._placeIdTable(db),
                                referencedColumn: $$PlaceContextsTableReferences
                                    ._placeIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PlaceContextsTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $PlaceContextsTable,
      PlaceContextRow,
      $$PlaceContextsTableFilterComposer,
      $$PlaceContextsTableOrderingComposer,
      $$PlaceContextsTableAnnotationComposer,
      $$PlaceContextsTableCreateCompanionBuilder,
      $$PlaceContextsTableUpdateCompanionBuilder,
      (PlaceContextRow, $$PlaceContextsTableReferences),
      PlaceContextRow,
      PrefetchHooks Function({bool placeId})
    >;
typedef $$SyncStatesTableCreateCompanionBuilder =
    SyncStatesCompanion Function({
      required String calendarId,
      Value<String?> syncToken,
      Value<DateTime?> lastSyncAt,
      Value<int> rowid,
    });
typedef $$SyncStatesTableUpdateCompanionBuilder =
    SyncStatesCompanion Function({
      Value<String> calendarId,
      Value<String?> syncToken,
      Value<DateTime?> lastSyncAt,
      Value<int> rowid,
    });

class $$SyncStatesTableFilterComposer
    extends Composer<_$SequencerDatabase, $SyncStatesTable> {
  $$SyncStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncToken => $composableBuilder(
    column: $table.syncToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStatesTableOrderingComposer
    extends Composer<_$SequencerDatabase, $SyncStatesTable> {
  $$SyncStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncToken => $composableBuilder(
    column: $table.syncToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStatesTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $SyncStatesTable> {
  $$SyncStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncToken =>
      $composableBuilder(column: $table.syncToken, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => column,
  );
}

class $$SyncStatesTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $SyncStatesTable,
          SyncStateRow,
          $$SyncStatesTableFilterComposer,
          $$SyncStatesTableOrderingComposer,
          $$SyncStatesTableAnnotationComposer,
          $$SyncStatesTableCreateCompanionBuilder,
          $$SyncStatesTableUpdateCompanionBuilder,
          (
            SyncStateRow,
            BaseReferences<_$SequencerDatabase, $SyncStatesTable, SyncStateRow>,
          ),
          SyncStateRow,
          PrefetchHooks Function()
        > {
  $$SyncStatesTableTableManager(_$SequencerDatabase db, $SyncStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> calendarId = const Value.absent(),
                Value<String?> syncToken = const Value.absent(),
                Value<DateTime?> lastSyncAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStatesCompanion(
                calendarId: calendarId,
                syncToken: syncToken,
                lastSyncAt: lastSyncAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String calendarId,
                Value<String?> syncToken = const Value.absent(),
                Value<DateTime?> lastSyncAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStatesCompanion.insert(
                calendarId: calendarId,
                syncToken: syncToken,
                lastSyncAt: lastSyncAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $SyncStatesTable,
      SyncStateRow,
      $$SyncStatesTableFilterComposer,
      $$SyncStatesTableOrderingComposer,
      $$SyncStatesTableAnnotationComposer,
      $$SyncStatesTableCreateCompanionBuilder,
      $$SyncStatesTableUpdateCompanionBuilder,
      (
        SyncStateRow,
        BaseReferences<_$SequencerDatabase, $SyncStatesTable, SyncStateRow>,
      ),
      SyncStateRow,
      PrefetchHooks Function()
    >;
typedef $$DecisionsTableCreateCompanionBuilder =
    DecisionsCompanion Function({
      Value<int> id,
      required String proposalId,
      Value<String?> taskId,
      required String candidatesJson,
      required bool accepted,
      required String mode,
      required DateTime createdAt,
    });
typedef $$DecisionsTableUpdateCompanionBuilder =
    DecisionsCompanion Function({
      Value<int> id,
      Value<String> proposalId,
      Value<String?> taskId,
      Value<String> candidatesJson,
      Value<bool> accepted,
      Value<String> mode,
      Value<DateTime> createdAt,
    });

class $$DecisionsTableFilterComposer
    extends Composer<_$SequencerDatabase, $DecisionsTable> {
  $$DecisionsTableFilterComposer({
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

  ColumnFilters<String> get proposalId => $composableBuilder(
    column: $table.proposalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get candidatesJson => $composableBuilder(
    column: $table.candidatesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get accepted => $composableBuilder(
    column: $table.accepted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DecisionsTableOrderingComposer
    extends Composer<_$SequencerDatabase, $DecisionsTable> {
  $$DecisionsTableOrderingComposer({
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

  ColumnOrderings<String> get proposalId => $composableBuilder(
    column: $table.proposalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get candidatesJson => $composableBuilder(
    column: $table.candidatesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get accepted => $composableBuilder(
    column: $table.accepted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DecisionsTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $DecisionsTable> {
  $$DecisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get proposalId => $composableBuilder(
    column: $table.proposalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get candidatesJson => $composableBuilder(
    column: $table.candidatesJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get accepted =>
      $composableBuilder(column: $table.accepted, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DecisionsTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $DecisionsTable,
          DecisionRow,
          $$DecisionsTableFilterComposer,
          $$DecisionsTableOrderingComposer,
          $$DecisionsTableAnnotationComposer,
          $$DecisionsTableCreateCompanionBuilder,
          $$DecisionsTableUpdateCompanionBuilder,
          (
            DecisionRow,
            BaseReferences<_$SequencerDatabase, $DecisionsTable, DecisionRow>,
          ),
          DecisionRow,
          PrefetchHooks Function()
        > {
  $$DecisionsTableTableManager(_$SequencerDatabase db, $DecisionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DecisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DecisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DecisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> proposalId = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                Value<String> candidatesJson = const Value.absent(),
                Value<bool> accepted = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DecisionsCompanion(
                id: id,
                proposalId: proposalId,
                taskId: taskId,
                candidatesJson: candidatesJson,
                accepted: accepted,
                mode: mode,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String proposalId,
                Value<String?> taskId = const Value.absent(),
                required String candidatesJson,
                required bool accepted,
                required String mode,
                required DateTime createdAt,
              }) => DecisionsCompanion.insert(
                id: id,
                proposalId: proposalId,
                taskId: taskId,
                candidatesJson: candidatesJson,
                accepted: accepted,
                mode: mode,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DecisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $DecisionsTable,
      DecisionRow,
      $$DecisionsTableFilterComposer,
      $$DecisionsTableOrderingComposer,
      $$DecisionsTableAnnotationComposer,
      $$DecisionsTableCreateCompanionBuilder,
      $$DecisionsTableUpdateCompanionBuilder,
      (
        DecisionRow,
        BaseReferences<_$SequencerDatabase, $DecisionsTable, DecisionRow>,
      ),
      DecisionRow,
      PrefetchHooks Function()
    >;
typedef $$ScorerStatesTableCreateCompanionBuilder =
    ScorerStatesCompanion Function({
      Value<int> id,
      required String weightsJson,
      Value<int> decisionsSeen,
      required DateTime updatedAt,
    });
typedef $$ScorerStatesTableUpdateCompanionBuilder =
    ScorerStatesCompanion Function({
      Value<int> id,
      Value<String> weightsJson,
      Value<int> decisionsSeen,
      Value<DateTime> updatedAt,
    });

class $$ScorerStatesTableFilterComposer
    extends Composer<_$SequencerDatabase, $ScorerStatesTable> {
  $$ScorerStatesTableFilterComposer({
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

  ColumnFilters<String> get weightsJson => $composableBuilder(
    column: $table.weightsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get decisionsSeen => $composableBuilder(
    column: $table.decisionsSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScorerStatesTableOrderingComposer
    extends Composer<_$SequencerDatabase, $ScorerStatesTable> {
  $$ScorerStatesTableOrderingComposer({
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

  ColumnOrderings<String> get weightsJson => $composableBuilder(
    column: $table.weightsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get decisionsSeen => $composableBuilder(
    column: $table.decisionsSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScorerStatesTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $ScorerStatesTable> {
  $$ScorerStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get weightsJson => $composableBuilder(
    column: $table.weightsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get decisionsSeen => $composableBuilder(
    column: $table.decisionsSeen,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ScorerStatesTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $ScorerStatesTable,
          ScorerStateRow,
          $$ScorerStatesTableFilterComposer,
          $$ScorerStatesTableOrderingComposer,
          $$ScorerStatesTableAnnotationComposer,
          $$ScorerStatesTableCreateCompanionBuilder,
          $$ScorerStatesTableUpdateCompanionBuilder,
          (
            ScorerStateRow,
            BaseReferences<
              _$SequencerDatabase,
              $ScorerStatesTable,
              ScorerStateRow
            >,
          ),
          ScorerStateRow,
          PrefetchHooks Function()
        > {
  $$ScorerStatesTableTableManager(
    _$SequencerDatabase db,
    $ScorerStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScorerStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScorerStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScorerStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> weightsJson = const Value.absent(),
                Value<int> decisionsSeen = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ScorerStatesCompanion(
                id: id,
                weightsJson: weightsJson,
                decisionsSeen: decisionsSeen,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String weightsJson,
                Value<int> decisionsSeen = const Value.absent(),
                required DateTime updatedAt,
              }) => ScorerStatesCompanion.insert(
                id: id,
                weightsJson: weightsJson,
                decisionsSeen: decisionsSeen,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScorerStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $ScorerStatesTable,
      ScorerStateRow,
      $$ScorerStatesTableFilterComposer,
      $$ScorerStatesTableOrderingComposer,
      $$ScorerStatesTableAnnotationComposer,
      $$ScorerStatesTableCreateCompanionBuilder,
      $$ScorerStatesTableUpdateCompanionBuilder,
      (
        ScorerStateRow,
        BaseReferences<_$SequencerDatabase, $ScorerStatesTable, ScorerStateRow>,
      ),
      ScorerStateRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      required String toml,
      required int version,
      required DateTime updatedAt,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String> toml,
      Value<int> version,
      Value<DateTime> updatedAt,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$SequencerDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

  ColumnFilters<String> get toml => $composableBuilder(
    column: $table.toml,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$SequencerDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

  ColumnOrderings<String> get toml => $composableBuilder(
    column: $table.toml,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get toml =>
      $composableBuilder(column: $table.toml, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $AppSettingsTable,
          AppSettingsRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingsRow,
            BaseReferences<
              _$SequencerDatabase,
              $AppSettingsTable,
              AppSettingsRow
            >,
          ),
          AppSettingsRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(
    _$SequencerDatabase db,
    $AppSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> toml = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                toml: toml,
                version: version,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String toml,
                required int version,
                required DateTime updatedAt,
              }) => AppSettingsCompanion.insert(
                id: id,
                toml: toml,
                version: version,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $AppSettingsTable,
      AppSettingsRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingsRow,
        BaseReferences<_$SequencerDatabase, $AppSettingsTable, AppSettingsRow>,
      ),
      AppSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$UserMovesTableCreateCompanionBuilder =
    UserMovesCompanion Function({
      Value<int> id,
      required String taskId,
      required int chunkIdx,
      Value<DateTime?> fromStart,
      required DateTime toStart,
      required DateTime toEnd,
      required int slots,
      required String source,
      required DateTime createdAt,
      Value<DateTime?> learnedAt,
    });
typedef $$UserMovesTableUpdateCompanionBuilder =
    UserMovesCompanion Function({
      Value<int> id,
      Value<String> taskId,
      Value<int> chunkIdx,
      Value<DateTime?> fromStart,
      Value<DateTime> toStart,
      Value<DateTime> toEnd,
      Value<int> slots,
      Value<String> source,
      Value<DateTime> createdAt,
      Value<DateTime?> learnedAt,
    });

class $$UserMovesTableFilterComposer
    extends Composer<_$SequencerDatabase, $UserMovesTable> {
  $$UserMovesTableFilterComposer({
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

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chunkIdx => $composableBuilder(
    column: $table.chunkIdx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fromStart => $composableBuilder(
    column: $table.fromStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get toStart => $composableBuilder(
    column: $table.toStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get toEnd => $composableBuilder(
    column: $table.toEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get slots => $composableBuilder(
    column: $table.slots,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get learnedAt => $composableBuilder(
    column: $table.learnedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserMovesTableOrderingComposer
    extends Composer<_$SequencerDatabase, $UserMovesTable> {
  $$UserMovesTableOrderingComposer({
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

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chunkIdx => $composableBuilder(
    column: $table.chunkIdx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fromStart => $composableBuilder(
    column: $table.fromStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get toStart => $composableBuilder(
    column: $table.toStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get toEnd => $composableBuilder(
    column: $table.toEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get slots => $composableBuilder(
    column: $table.slots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get learnedAt => $composableBuilder(
    column: $table.learnedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserMovesTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $UserMovesTable> {
  $$UserMovesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<int> get chunkIdx =>
      $composableBuilder(column: $table.chunkIdx, builder: (column) => column);

  GeneratedColumn<DateTime> get fromStart =>
      $composableBuilder(column: $table.fromStart, builder: (column) => column);

  GeneratedColumn<DateTime> get toStart =>
      $composableBuilder(column: $table.toStart, builder: (column) => column);

  GeneratedColumn<DateTime> get toEnd =>
      $composableBuilder(column: $table.toEnd, builder: (column) => column);

  GeneratedColumn<int> get slots =>
      $composableBuilder(column: $table.slots, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get learnedAt =>
      $composableBuilder(column: $table.learnedAt, builder: (column) => column);
}

class $$UserMovesTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $UserMovesTable,
          UserMoveRow,
          $$UserMovesTableFilterComposer,
          $$UserMovesTableOrderingComposer,
          $$UserMovesTableAnnotationComposer,
          $$UserMovesTableCreateCompanionBuilder,
          $$UserMovesTableUpdateCompanionBuilder,
          (
            UserMoveRow,
            BaseReferences<_$SequencerDatabase, $UserMovesTable, UserMoveRow>,
          ),
          UserMoveRow,
          PrefetchHooks Function()
        > {
  $$UserMovesTableTableManager(_$SequencerDatabase db, $UserMovesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserMovesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserMovesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserMovesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<int> chunkIdx = const Value.absent(),
                Value<DateTime?> fromStart = const Value.absent(),
                Value<DateTime> toStart = const Value.absent(),
                Value<DateTime> toEnd = const Value.absent(),
                Value<int> slots = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> learnedAt = const Value.absent(),
              }) => UserMovesCompanion(
                id: id,
                taskId: taskId,
                chunkIdx: chunkIdx,
                fromStart: fromStart,
                toStart: toStart,
                toEnd: toEnd,
                slots: slots,
                source: source,
                createdAt: createdAt,
                learnedAt: learnedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String taskId,
                required int chunkIdx,
                Value<DateTime?> fromStart = const Value.absent(),
                required DateTime toStart,
                required DateTime toEnd,
                required int slots,
                required String source,
                required DateTime createdAt,
                Value<DateTime?> learnedAt = const Value.absent(),
              }) => UserMovesCompanion.insert(
                id: id,
                taskId: taskId,
                chunkIdx: chunkIdx,
                fromStart: fromStart,
                toStart: toStart,
                toEnd: toEnd,
                slots: slots,
                source: source,
                createdAt: createdAt,
                learnedAt: learnedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserMovesTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $UserMovesTable,
      UserMoveRow,
      $$UserMovesTableFilterComposer,
      $$UserMovesTableOrderingComposer,
      $$UserMovesTableAnnotationComposer,
      $$UserMovesTableCreateCompanionBuilder,
      $$UserMovesTableUpdateCompanionBuilder,
      (
        UserMoveRow,
        BaseReferences<_$SequencerDatabase, $UserMovesTable, UserMoveRow>,
      ),
      UserMoveRow,
      PrefetchHooks Function()
    >;
typedef $$FeedbackAsksTableCreateCompanionBuilder =
    FeedbackAsksCompanion Function({
      Value<int> id,
      required String taskId,
      required DateTime askedAt,
      Value<DateTime?> answeredAt,
      Value<bool?> picked,
    });
typedef $$FeedbackAsksTableUpdateCompanionBuilder =
    FeedbackAsksCompanion Function({
      Value<int> id,
      Value<String> taskId,
      Value<DateTime> askedAt,
      Value<DateTime?> answeredAt,
      Value<bool?> picked,
    });

class $$FeedbackAsksTableFilterComposer
    extends Composer<_$SequencerDatabase, $FeedbackAsksTable> {
  $$FeedbackAsksTableFilterComposer({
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

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get askedAt => $composableBuilder(
    column: $table.askedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get picked => $composableBuilder(
    column: $table.picked,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FeedbackAsksTableOrderingComposer
    extends Composer<_$SequencerDatabase, $FeedbackAsksTable> {
  $$FeedbackAsksTableOrderingComposer({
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

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get askedAt => $composableBuilder(
    column: $table.askedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get picked => $composableBuilder(
    column: $table.picked,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FeedbackAsksTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $FeedbackAsksTable> {
  $$FeedbackAsksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<DateTime> get askedAt =>
      $composableBuilder(column: $table.askedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get picked =>
      $composableBuilder(column: $table.picked, builder: (column) => column);
}

class $$FeedbackAsksTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $FeedbackAsksTable,
          FeedbackAskRow,
          $$FeedbackAsksTableFilterComposer,
          $$FeedbackAsksTableOrderingComposer,
          $$FeedbackAsksTableAnnotationComposer,
          $$FeedbackAsksTableCreateCompanionBuilder,
          $$FeedbackAsksTableUpdateCompanionBuilder,
          (
            FeedbackAskRow,
            BaseReferences<
              _$SequencerDatabase,
              $FeedbackAsksTable,
              FeedbackAskRow
            >,
          ),
          FeedbackAskRow,
          PrefetchHooks Function()
        > {
  $$FeedbackAsksTableTableManager(
    _$SequencerDatabase db,
    $FeedbackAsksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeedbackAsksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeedbackAsksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeedbackAsksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<DateTime> askedAt = const Value.absent(),
                Value<DateTime?> answeredAt = const Value.absent(),
                Value<bool?> picked = const Value.absent(),
              }) => FeedbackAsksCompanion(
                id: id,
                taskId: taskId,
                askedAt: askedAt,
                answeredAt: answeredAt,
                picked: picked,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String taskId,
                required DateTime askedAt,
                Value<DateTime?> answeredAt = const Value.absent(),
                Value<bool?> picked = const Value.absent(),
              }) => FeedbackAsksCompanion.insert(
                id: id,
                taskId: taskId,
                askedAt: askedAt,
                answeredAt: answeredAt,
                picked: picked,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FeedbackAsksTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $FeedbackAsksTable,
      FeedbackAskRow,
      $$FeedbackAsksTableFilterComposer,
      $$FeedbackAsksTableOrderingComposer,
      $$FeedbackAsksTableAnnotationComposer,
      $$FeedbackAsksTableCreateCompanionBuilder,
      $$FeedbackAsksTableUpdateCompanionBuilder,
      (
        FeedbackAskRow,
        BaseReferences<_$SequencerDatabase, $FeedbackAsksTable, FeedbackAskRow>,
      ),
      FeedbackAskRow,
      PrefetchHooks Function()
    >;
typedef $$AppStateTableCreateCompanionBuilder =
    AppStateCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppStateTableUpdateCompanionBuilder =
    AppStateCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppStateTableFilterComposer
    extends Composer<_$SequencerDatabase, $AppStateTable> {
  $$AppStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppStateTableOrderingComposer
    extends Composer<_$SequencerDatabase, $AppStateTable> {
  $$AppStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppStateTableAnnotationComposer
    extends Composer<_$SequencerDatabase, $AppStateTable> {
  $$AppStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppStateTableTableManager
    extends
        RootTableManager<
          _$SequencerDatabase,
          $AppStateTable,
          AppStateRow,
          $$AppStateTableFilterComposer,
          $$AppStateTableOrderingComposer,
          $$AppStateTableAnnotationComposer,
          $$AppStateTableCreateCompanionBuilder,
          $$AppStateTableUpdateCompanionBuilder,
          (
            AppStateRow,
            BaseReferences<_$SequencerDatabase, $AppStateTable, AppStateRow>,
          ),
          AppStateRow,
          PrefetchHooks Function()
        > {
  $$AppStateTableTableManager(_$SequencerDatabase db, $AppStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppStateCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppStateCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppStateTableProcessedTableManager =
    ProcessedTableManager<
      _$SequencerDatabase,
      $AppStateTable,
      AppStateRow,
      $$AppStateTableFilterComposer,
      $$AppStateTableOrderingComposer,
      $$AppStateTableAnnotationComposer,
      $$AppStateTableCreateCompanionBuilder,
      $$AppStateTableUpdateCompanionBuilder,
      (
        AppStateRow,
        BaseReferences<_$SequencerDatabase, $AppStateTable, AppStateRow>,
      ),
      AppStateRow,
      PrefetchHooks Function()
    >;

class $SequencerDatabaseManager {
  final _$SequencerDatabase _db;
  $SequencerDatabaseManager(this._db);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$TaskTagsTableTableManager get taskTags =>
      $$TaskTagsTableTableManager(_db, _db.taskTags);
  $$PlacementsTableTableManager get placements =>
      $$PlacementsTableTableManager(_db, _db.placements);
  $$CalendarEventsTableTableManager get calendarEvents =>
      $$CalendarEventsTableTableManager(_db, _db.calendarEvents);
  $$TravelBlocksTableTableManager get travelBlocks =>
      $$TravelBlocksTableTableManager(_db, _db.travelBlocks);
  $$TravelCacheTableTableManager get travelCache =>
      $$TravelCacheTableTableManager(_db, _db.travelCache);
  $$TravelRulesTableTableManager get travelRules =>
      $$TravelRulesTableTableManager(_db, _db.travelRules);
  $$PlacesTableTableManager get places =>
      $$PlacesTableTableManager(_db, _db.places);
  $$PlaceContextsTableTableManager get placeContexts =>
      $$PlaceContextsTableTableManager(_db, _db.placeContexts);
  $$SyncStatesTableTableManager get syncStates =>
      $$SyncStatesTableTableManager(_db, _db.syncStates);
  $$DecisionsTableTableManager get decisions =>
      $$DecisionsTableTableManager(_db, _db.decisions);
  $$ScorerStatesTableTableManager get scorerStates =>
      $$ScorerStatesTableTableManager(_db, _db.scorerStates);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$UserMovesTableTableManager get userMoves =>
      $$UserMovesTableTableManager(_db, _db.userMoves);
  $$FeedbackAsksTableTableManager get feedbackAsks =>
      $$FeedbackAsksTableTableManager(_db, _db.feedbackAsks);
  $$AppStateTableTableManager get appState =>
      $$AppStateTableTableManager(_db, _db.appState);
}
