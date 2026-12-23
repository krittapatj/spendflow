// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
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

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const AppSettingRow({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppSettingRow copyWith({String? key, String? value, DateTime? updatedAt}) =>
      AppSettingRow(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppSettingRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MonthlyPlansTable extends MonthlyPlans
    with TableInfo<$MonthlyPlansTable, MonthlyPlanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthlyPlansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    check: () => ComparableExpr(year).isBetweenValues(1, 9999),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<int> month = GeneratedColumn<int>(
    'month',
    aliasedName,
    false,
    check: () => ComparableExpr(month).isBetweenValues(1, 12),
    type: DriftSqlType.int,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _familyModeMeta = const VerificationMeta(
    'familyMode',
  );
  @override
  late final GeneratedColumn<String> familyMode = GeneratedColumn<String>(
    'family_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('offset'),
  );
  static const VerificationMeta _familyPayerNameMeta = const VerificationMeta(
    'familyPayerName',
  );
  @override
  late final GeneratedColumn<String> familyPayerName = GeneratedColumn<String>(
    'family_payer_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('แม่'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    year,
    month,
    createdAt,
    updatedAt,
    familyMode,
    familyPayerName,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'monthly_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthlyPlanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('family_mode')) {
      context.handle(
        _familyModeMeta,
        familyMode.isAcceptableOrUnknown(data['family_mode']!, _familyModeMeta),
      );
    }
    if (data.containsKey('family_payer_name')) {
      context.handle(
        _familyPayerNameMeta,
        familyPayerName.isAcceptableOrUnknown(
          data['family_payer_name']!,
          _familyPayerNameMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {year, month},
  ];
  @override
  MonthlyPlanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthlyPlanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      familyMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_mode'],
      )!,
      familyPayerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_payer_name'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $MonthlyPlansTable createAlias(String alias) {
    return $MonthlyPlansTable(attachedDatabase, alias);
  }
}

class MonthlyPlanRow extends DataClass implements Insertable<MonthlyPlanRow> {
  final int id;
  final int year;
  final int month;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String familyMode;
  final String familyPayerName;
  final String? notes;
  const MonthlyPlanRow({
    required this.id,
    required this.year,
    required this.month,
    required this.createdAt,
    required this.updatedAt,
    required this.familyMode,
    required this.familyPayerName,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['year'] = Variable<int>(year);
    map['month'] = Variable<int>(month);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['family_mode'] = Variable<String>(familyMode);
    map['family_payer_name'] = Variable<String>(familyPayerName);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  MonthlyPlansCompanion toCompanion(bool nullToAbsent) {
    return MonthlyPlansCompanion(
      id: Value(id),
      year: Value(year),
      month: Value(month),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      familyMode: Value(familyMode),
      familyPayerName: Value(familyPayerName),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory MonthlyPlanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthlyPlanRow(
      id: serializer.fromJson<int>(json['id']),
      year: serializer.fromJson<int>(json['year']),
      month: serializer.fromJson<int>(json['month']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      familyMode: serializer.fromJson<String>(json['familyMode']),
      familyPayerName: serializer.fromJson<String>(json['familyPayerName']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'year': serializer.toJson<int>(year),
      'month': serializer.toJson<int>(month),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'familyMode': serializer.toJson<String>(familyMode),
      'familyPayerName': serializer.toJson<String>(familyPayerName),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  MonthlyPlanRow copyWith({
    int? id,
    int? year,
    int? month,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? familyMode,
    String? familyPayerName,
    Value<String?> notes = const Value.absent(),
  }) => MonthlyPlanRow(
    id: id ?? this.id,
    year: year ?? this.year,
    month: month ?? this.month,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    familyMode: familyMode ?? this.familyMode,
    familyPayerName: familyPayerName ?? this.familyPayerName,
    notes: notes.present ? notes.value : this.notes,
  );
  MonthlyPlanRow copyWithCompanion(MonthlyPlansCompanion data) {
    return MonthlyPlanRow(
      id: data.id.present ? data.id.value : this.id,
      year: data.year.present ? data.year.value : this.year,
      month: data.month.present ? data.month.value : this.month,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      familyMode: data.familyMode.present
          ? data.familyMode.value
          : this.familyMode,
      familyPayerName: data.familyPayerName.present
          ? data.familyPayerName.value
          : this.familyPayerName,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthlyPlanRow(')
          ..write('id: $id, ')
          ..write('year: $year, ')
          ..write('month: $month, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('familyMode: $familyMode, ')
          ..write('familyPayerName: $familyPayerName, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    year,
    month,
    createdAt,
    updatedAt,
    familyMode,
    familyPayerName,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthlyPlanRow &&
          other.id == this.id &&
          other.year == this.year &&
          other.month == this.month &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.familyMode == this.familyMode &&
          other.familyPayerName == this.familyPayerName &&
          other.notes == this.notes);
}

class MonthlyPlansCompanion extends UpdateCompanion<MonthlyPlanRow> {
  final Value<int> id;
  final Value<int> year;
  final Value<int> month;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> familyMode;
  final Value<String> familyPayerName;
  final Value<String?> notes;
  const MonthlyPlansCompanion({
    this.id = const Value.absent(),
    this.year = const Value.absent(),
    this.month = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.familyMode = const Value.absent(),
    this.familyPayerName = const Value.absent(),
    this.notes = const Value.absent(),
  });
  MonthlyPlansCompanion.insert({
    this.id = const Value.absent(),
    required int year,
    required int month,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.familyMode = const Value.absent(),
    this.familyPayerName = const Value.absent(),
    this.notes = const Value.absent(),
  }) : year = Value(year),
       month = Value(month);
  static Insertable<MonthlyPlanRow> custom({
    Expression<int>? id,
    Expression<int>? year,
    Expression<int>? month,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? familyMode,
    Expression<String>? familyPayerName,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (year != null) 'year': year,
      if (month != null) 'month': month,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (familyMode != null) 'family_mode': familyMode,
      if (familyPayerName != null) 'family_payer_name': familyPayerName,
      if (notes != null) 'notes': notes,
    });
  }

  MonthlyPlansCompanion copyWith({
    Value<int>? id,
    Value<int>? year,
    Value<int>? month,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? familyMode,
    Value<String>? familyPayerName,
    Value<String?>? notes,
  }) {
    return MonthlyPlansCompanion(
      id: id ?? this.id,
      year: year ?? this.year,
      month: month ?? this.month,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      familyMode: familyMode ?? this.familyMode,
      familyPayerName: familyPayerName ?? this.familyPayerName,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (month.present) {
      map['month'] = Variable<int>(month.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (familyMode.present) {
      map['family_mode'] = Variable<String>(familyMode.value);
    }
    if (familyPayerName.present) {
      map['family_payer_name'] = Variable<String>(familyPayerName.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthlyPlansCompanion(')
          ..write('id: $id, ')
          ..write('year: $year, ')
          ..write('month: $month, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('familyMode: $familyMode, ')
          ..write('familyPayerName: $familyPayerName, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $DayTypesTable extends DayTypes
    with TableInfo<$DayTypesTable, DayTypeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayTypesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isWorkDayMeta = const VerificationMeta(
    'isWorkDay',
  );
  @override
  late final GeneratedColumn<bool> isWorkDay = GeneratedColumn<bool>(
    'is_work_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_work_day" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isSystemMeta = const VerificationMeta(
    'isSystem',
  );
  @override
  late final GeneratedColumn<bool> isSystem = GeneratedColumn<bool>(
    'is_system',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_system" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    name,
    isWorkDay,
    isSystem,
    isActive,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayTypeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_work_day')) {
      context.handle(
        _isWorkDayMeta,
        isWorkDay.isAcceptableOrUnknown(data['is_work_day']!, _isWorkDayMeta),
      );
    }
    if (data.containsKey('is_system')) {
      context.handle(
        _isSystemMeta,
        isSystem.isAcceptableOrUnknown(data['is_system']!, _isSystemMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DayTypeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayTypeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isWorkDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_work_day'],
      )!,
      isSystem: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_system'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $DayTypesTable createAlias(String alias) {
    return $DayTypesTable(attachedDatabase, alias);
  }
}

class DayTypeRow extends DataClass implements Insertable<DayTypeRow> {
  final int id;
  final String code;
  final String name;
  final bool isWorkDay;
  final bool isSystem;
  final bool isActive;
  final int sortOrder;
  const DayTypeRow({
    required this.id,
    required this.code,
    required this.name,
    required this.isWorkDay,
    required this.isSystem,
    required this.isActive,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['is_work_day'] = Variable<bool>(isWorkDay);
    map['is_system'] = Variable<bool>(isSystem);
    map['is_active'] = Variable<bool>(isActive);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  DayTypesCompanion toCompanion(bool nullToAbsent) {
    return DayTypesCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      isWorkDay: Value(isWorkDay),
      isSystem: Value(isSystem),
      isActive: Value(isActive),
      sortOrder: Value(sortOrder),
    );
  }

  factory DayTypeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayTypeRow(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      isWorkDay: serializer.fromJson<bool>(json['isWorkDay']),
      isSystem: serializer.fromJson<bool>(json['isSystem']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'isWorkDay': serializer.toJson<bool>(isWorkDay),
      'isSystem': serializer.toJson<bool>(isSystem),
      'isActive': serializer.toJson<bool>(isActive),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  DayTypeRow copyWith({
    int? id,
    String? code,
    String? name,
    bool? isWorkDay,
    bool? isSystem,
    bool? isActive,
    int? sortOrder,
  }) => DayTypeRow(
    id: id ?? this.id,
    code: code ?? this.code,
    name: name ?? this.name,
    isWorkDay: isWorkDay ?? this.isWorkDay,
    isSystem: isSystem ?? this.isSystem,
    isActive: isActive ?? this.isActive,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  DayTypeRow copyWithCompanion(DayTypesCompanion data) {
    return DayTypeRow(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      isWorkDay: data.isWorkDay.present ? data.isWorkDay.value : this.isWorkDay,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayTypeRow(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('isWorkDay: $isWorkDay, ')
          ..write('isSystem: $isSystem, ')
          ..write('isActive: $isActive, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, code, name, isWorkDay, isSystem, isActive, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayTypeRow &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.isWorkDay == this.isWorkDay &&
          other.isSystem == this.isSystem &&
          other.isActive == this.isActive &&
          other.sortOrder == this.sortOrder);
}

class DayTypesCompanion extends UpdateCompanion<DayTypeRow> {
  final Value<int> id;
  final Value<String> code;
  final Value<String> name;
  final Value<bool> isWorkDay;
  final Value<bool> isSystem;
  final Value<bool> isActive;
  final Value<int> sortOrder;
  const DayTypesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.isWorkDay = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.isActive = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  DayTypesCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    required String name,
    this.isWorkDay = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.isActive = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : code = Value(code),
       name = Value(name);
  static Insertable<DayTypeRow> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<bool>? isWorkDay,
    Expression<bool>? isSystem,
    Expression<bool>? isActive,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (isWorkDay != null) 'is_work_day': isWorkDay,
      if (isSystem != null) 'is_system': isSystem,
      if (isActive != null) 'is_active': isActive,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  DayTypesCompanion copyWith({
    Value<int>? id,
    Value<String>? code,
    Value<String>? name,
    Value<bool>? isWorkDay,
    Value<bool>? isSystem,
    Value<bool>? isActive,
    Value<int>? sortOrder,
  }) {
    return DayTypesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      isWorkDay: isWorkDay ?? this.isWorkDay,
      isSystem: isSystem ?? this.isSystem,
      isActive: isActive ?? this.isActive,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isWorkDay.present) {
      map['is_work_day'] = Variable<bool>(isWorkDay.value);
    }
    if (isSystem.present) {
      map['is_system'] = Variable<bool>(isSystem.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayTypesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('isWorkDay: $isWorkDay, ')
          ..write('isSystem: $isSystem, ')
          ..write('isActive: $isActive, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $CalendarDaysTable extends CalendarDays
    with TableInfo<$CalendarDaysTable, CalendarDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalendarDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _monthlyPlanIdMeta = const VerificationMeta(
    'monthlyPlanId',
  );
  @override
  late final GeneratedColumn<int> monthlyPlanId = GeneratedColumn<int>(
    'monthly_plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES monthly_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayTypeIdMeta = const VerificationMeta(
    'dayTypeId',
  );
  @override
  late final GeneratedColumn<int> dayTypeId = GeneratedColumn<int>(
    'day_type_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES day_types (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [monthlyPlanId, date, dayTypeId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calendar_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<CalendarDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('monthly_plan_id')) {
      context.handle(
        _monthlyPlanIdMeta,
        monthlyPlanId.isAcceptableOrUnknown(
          data['monthly_plan_id']!,
          _monthlyPlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyPlanIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('day_type_id')) {
      context.handle(
        _dayTypeIdMeta,
        dayTypeId.isAcceptableOrUnknown(data['day_type_id']!, _dayTypeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dayTypeIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {monthlyPlanId, date};
  @override
  CalendarDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalendarDayRow(
      monthlyPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_plan_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      dayTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_type_id'],
      )!,
    );
  }

  @override
  $CalendarDaysTable createAlias(String alias) {
    return $CalendarDaysTable(attachedDatabase, alias);
  }
}

class CalendarDayRow extends DataClass implements Insertable<CalendarDayRow> {
  final int monthlyPlanId;
  final String date;
  final int dayTypeId;
  const CalendarDayRow({
    required this.monthlyPlanId,
    required this.date,
    required this.dayTypeId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['monthly_plan_id'] = Variable<int>(monthlyPlanId);
    map['date'] = Variable<String>(date);
    map['day_type_id'] = Variable<int>(dayTypeId);
    return map;
  }

  CalendarDaysCompanion toCompanion(bool nullToAbsent) {
    return CalendarDaysCompanion(
      monthlyPlanId: Value(monthlyPlanId),
      date: Value(date),
      dayTypeId: Value(dayTypeId),
    );
  }

  factory CalendarDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalendarDayRow(
      monthlyPlanId: serializer.fromJson<int>(json['monthlyPlanId']),
      date: serializer.fromJson<String>(json['date']),
      dayTypeId: serializer.fromJson<int>(json['dayTypeId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'monthlyPlanId': serializer.toJson<int>(monthlyPlanId),
      'date': serializer.toJson<String>(date),
      'dayTypeId': serializer.toJson<int>(dayTypeId),
    };
  }

  CalendarDayRow copyWith({int? monthlyPlanId, String? date, int? dayTypeId}) =>
      CalendarDayRow(
        monthlyPlanId: monthlyPlanId ?? this.monthlyPlanId,
        date: date ?? this.date,
        dayTypeId: dayTypeId ?? this.dayTypeId,
      );
  CalendarDayRow copyWithCompanion(CalendarDaysCompanion data) {
    return CalendarDayRow(
      monthlyPlanId: data.monthlyPlanId.present
          ? data.monthlyPlanId.value
          : this.monthlyPlanId,
      date: data.date.present ? data.date.value : this.date,
      dayTypeId: data.dayTypeId.present ? data.dayTypeId.value : this.dayTypeId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalendarDayRow(')
          ..write('monthlyPlanId: $monthlyPlanId, ')
          ..write('date: $date, ')
          ..write('dayTypeId: $dayTypeId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(monthlyPlanId, date, dayTypeId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalendarDayRow &&
          other.monthlyPlanId == this.monthlyPlanId &&
          other.date == this.date &&
          other.dayTypeId == this.dayTypeId);
}

class CalendarDaysCompanion extends UpdateCompanion<CalendarDayRow> {
  final Value<int> monthlyPlanId;
  final Value<String> date;
  final Value<int> dayTypeId;
  final Value<int> rowid;
  const CalendarDaysCompanion({
    this.monthlyPlanId = const Value.absent(),
    this.date = const Value.absent(),
    this.dayTypeId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalendarDaysCompanion.insert({
    required int monthlyPlanId,
    required String date,
    required int dayTypeId,
    this.rowid = const Value.absent(),
  }) : monthlyPlanId = Value(monthlyPlanId),
       date = Value(date),
       dayTypeId = Value(dayTypeId);
  static Insertable<CalendarDayRow> custom({
    Expression<int>? monthlyPlanId,
    Expression<String>? date,
    Expression<int>? dayTypeId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (monthlyPlanId != null) 'monthly_plan_id': monthlyPlanId,
      if (date != null) 'date': date,
      if (dayTypeId != null) 'day_type_id': dayTypeId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalendarDaysCompanion copyWith({
    Value<int>? monthlyPlanId,
    Value<String>? date,
    Value<int>? dayTypeId,
    Value<int>? rowid,
  }) {
    return CalendarDaysCompanion(
      monthlyPlanId: monthlyPlanId ?? this.monthlyPlanId,
      date: date ?? this.date,
      dayTypeId: dayTypeId ?? this.dayTypeId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (monthlyPlanId.present) {
      map['monthly_plan_id'] = Variable<int>(monthlyPlanId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (dayTypeId.present) {
      map['day_type_id'] = Variable<int>(dayTypeId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalendarDaysCompanion(')
          ..write('monthlyPlanId: $monthlyPlanId, ')
          ..write('date: $date, ')
          ..write('dayTypeId: $dayTypeId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CalendarWeekdaysTable extends CalendarWeekdays
    with TableInfo<$CalendarWeekdaysTable, CalendarWeekdayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalendarWeekdaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _monthlyPlanIdMeta = const VerificationMeta(
    'monthlyPlanId',
  );
  @override
  late final GeneratedColumn<int> monthlyPlanId = GeneratedColumn<int>(
    'monthly_plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES monthly_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    false,
    check: () => ComparableExpr(weekday).isBetweenValues(1, 7),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayTypeIdMeta = const VerificationMeta(
    'dayTypeId',
  );
  @override
  late final GeneratedColumn<int> dayTypeId = GeneratedColumn<int>(
    'day_type_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES day_types (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [monthlyPlanId, weekday, dayTypeId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calendar_weekdays';
  @override
  VerificationContext validateIntegrity(
    Insertable<CalendarWeekdayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('monthly_plan_id')) {
      context.handle(
        _monthlyPlanIdMeta,
        monthlyPlanId.isAcceptableOrUnknown(
          data['monthly_plan_id']!,
          _monthlyPlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyPlanIdMeta);
    }
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdayMeta);
    }
    if (data.containsKey('day_type_id')) {
      context.handle(
        _dayTypeIdMeta,
        dayTypeId.isAcceptableOrUnknown(data['day_type_id']!, _dayTypeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dayTypeIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {monthlyPlanId, weekday};
  @override
  CalendarWeekdayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalendarWeekdayRow(
      monthlyPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_plan_id'],
      )!,
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      dayTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_type_id'],
      )!,
    );
  }

  @override
  $CalendarWeekdaysTable createAlias(String alias) {
    return $CalendarWeekdaysTable(attachedDatabase, alias);
  }
}

class CalendarWeekdayRow extends DataClass
    implements Insertable<CalendarWeekdayRow> {
  final int monthlyPlanId;
  final int weekday;
  final int dayTypeId;
  const CalendarWeekdayRow({
    required this.monthlyPlanId,
    required this.weekday,
    required this.dayTypeId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['monthly_plan_id'] = Variable<int>(monthlyPlanId);
    map['weekday'] = Variable<int>(weekday);
    map['day_type_id'] = Variable<int>(dayTypeId);
    return map;
  }

  CalendarWeekdaysCompanion toCompanion(bool nullToAbsent) {
    return CalendarWeekdaysCompanion(
      monthlyPlanId: Value(monthlyPlanId),
      weekday: Value(weekday),
      dayTypeId: Value(dayTypeId),
    );
  }

  factory CalendarWeekdayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalendarWeekdayRow(
      monthlyPlanId: serializer.fromJson<int>(json['monthlyPlanId']),
      weekday: serializer.fromJson<int>(json['weekday']),
      dayTypeId: serializer.fromJson<int>(json['dayTypeId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'monthlyPlanId': serializer.toJson<int>(monthlyPlanId),
      'weekday': serializer.toJson<int>(weekday),
      'dayTypeId': serializer.toJson<int>(dayTypeId),
    };
  }

  CalendarWeekdayRow copyWith({
    int? monthlyPlanId,
    int? weekday,
    int? dayTypeId,
  }) => CalendarWeekdayRow(
    monthlyPlanId: monthlyPlanId ?? this.monthlyPlanId,
    weekday: weekday ?? this.weekday,
    dayTypeId: dayTypeId ?? this.dayTypeId,
  );
  CalendarWeekdayRow copyWithCompanion(CalendarWeekdaysCompanion data) {
    return CalendarWeekdayRow(
      monthlyPlanId: data.monthlyPlanId.present
          ? data.monthlyPlanId.value
          : this.monthlyPlanId,
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      dayTypeId: data.dayTypeId.present ? data.dayTypeId.value : this.dayTypeId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalendarWeekdayRow(')
          ..write('monthlyPlanId: $monthlyPlanId, ')
          ..write('weekday: $weekday, ')
          ..write('dayTypeId: $dayTypeId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(monthlyPlanId, weekday, dayTypeId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalendarWeekdayRow &&
          other.monthlyPlanId == this.monthlyPlanId &&
          other.weekday == this.weekday &&
          other.dayTypeId == this.dayTypeId);
}

class CalendarWeekdaysCompanion extends UpdateCompanion<CalendarWeekdayRow> {
  final Value<int> monthlyPlanId;
  final Value<int> weekday;
  final Value<int> dayTypeId;
  final Value<int> rowid;
  const CalendarWeekdaysCompanion({
    this.monthlyPlanId = const Value.absent(),
    this.weekday = const Value.absent(),
    this.dayTypeId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalendarWeekdaysCompanion.insert({
    required int monthlyPlanId,
    required int weekday,
    required int dayTypeId,
    this.rowid = const Value.absent(),
  }) : monthlyPlanId = Value(monthlyPlanId),
       weekday = Value(weekday),
       dayTypeId = Value(dayTypeId);
  static Insertable<CalendarWeekdayRow> custom({
    Expression<int>? monthlyPlanId,
    Expression<int>? weekday,
    Expression<int>? dayTypeId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (monthlyPlanId != null) 'monthly_plan_id': monthlyPlanId,
      if (weekday != null) 'weekday': weekday,
      if (dayTypeId != null) 'day_type_id': dayTypeId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalendarWeekdaysCompanion copyWith({
    Value<int>? monthlyPlanId,
    Value<int>? weekday,
    Value<int>? dayTypeId,
    Value<int>? rowid,
  }) {
    return CalendarWeekdaysCompanion(
      monthlyPlanId: monthlyPlanId ?? this.monthlyPlanId,
      weekday: weekday ?? this.weekday,
      dayTypeId: dayTypeId ?? this.dayTypeId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (monthlyPlanId.present) {
      map['monthly_plan_id'] = Variable<int>(monthlyPlanId.value);
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (dayTypeId.present) {
      map['day_type_id'] = Variable<int>(dayTypeId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalendarWeekdaysCompanion(')
          ..write('monthlyPlanId: $monthlyPlanId, ')
          ..write('weekday: $weekday, ')
          ..write('dayTypeId: $dayTypeId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IncomePlansTable extends IncomePlans
    with TableInfo<$IncomePlansTable, IncomePlanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IncomePlansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _monthlyPlanIdMeta = const VerificationMeta(
    'monthlyPlanId',
  );
  @override
  late final GeneratedColumn<int> monthlyPlanId = GeneratedColumn<int>(
    'monthly_plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES monthly_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _amountSatangMeta = const VerificationMeta(
    'amountSatang',
  );
  @override
  late final GeneratedColumn<int> amountSatang = GeneratedColumn<int>(
    'amount_satang',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _allWorkdaysMeta = const VerificationMeta(
    'allWorkdays',
  );
  @override
  late final GeneratedColumn<bool> allWorkdays = GeneratedColumn<bool>(
    'all_workdays',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("all_workdays" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isFamilySupportMeta = const VerificationMeta(
    'isFamilySupport',
  );
  @override
  late final GeneratedColumn<bool> isFamilySupport = GeneratedColumn<bool>(
    'is_family_support',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_family_support" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    monthlyPlanId,
    title,
    kind,
    amountSatang,
    dueDate,
    allWorkdays,
    isFamilySupport,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'income_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<IncomePlanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('monthly_plan_id')) {
      context.handle(
        _monthlyPlanIdMeta,
        monthlyPlanId.isAcceptableOrUnknown(
          data['monthly_plan_id']!,
          _monthlyPlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyPlanIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount_satang')) {
      context.handle(
        _amountSatangMeta,
        amountSatang.isAcceptableOrUnknown(
          data['amount_satang']!,
          _amountSatangMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountSatangMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('all_workdays')) {
      context.handle(
        _allWorkdaysMeta,
        allWorkdays.isAcceptableOrUnknown(
          data['all_workdays']!,
          _allWorkdaysMeta,
        ),
      );
    }
    if (data.containsKey('is_family_support')) {
      context.handle(
        _isFamilySupportMeta,
        isFamilySupport.isAcceptableOrUnknown(
          data['is_family_support']!,
          _isFamilySupportMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {monthlyPlanId, title, kind},
  ];
  @override
  IncomePlanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IncomePlanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monthlyPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_plan_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amountSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_satang'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_date'],
      ),
      allWorkdays: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}all_workdays'],
      )!,
      isFamilySupport: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_family_support'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $IncomePlansTable createAlias(String alias) {
    return $IncomePlansTable(attachedDatabase, alias);
  }
}

class IncomePlanRow extends DataClass implements Insertable<IncomePlanRow> {
  final int id;
  final int monthlyPlanId;
  final String title;
  final String kind;
  final int amountSatang;
  final String? dueDate;
  final bool allWorkdays;
  final bool isFamilySupport;
  final bool isActive;
  const IncomePlanRow({
    required this.id,
    required this.monthlyPlanId,
    required this.title,
    required this.kind,
    required this.amountSatang,
    this.dueDate,
    required this.allWorkdays,
    required this.isFamilySupport,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['monthly_plan_id'] = Variable<int>(monthlyPlanId);
    map['title'] = Variable<String>(title);
    map['kind'] = Variable<String>(kind);
    map['amount_satang'] = Variable<int>(amountSatang);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(dueDate);
    }
    map['all_workdays'] = Variable<bool>(allWorkdays);
    map['is_family_support'] = Variable<bool>(isFamilySupport);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  IncomePlansCompanion toCompanion(bool nullToAbsent) {
    return IncomePlansCompanion(
      id: Value(id),
      monthlyPlanId: Value(monthlyPlanId),
      title: Value(title),
      kind: Value(kind),
      amountSatang: Value(amountSatang),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      allWorkdays: Value(allWorkdays),
      isFamilySupport: Value(isFamilySupport),
      isActive: Value(isActive),
    );
  }

  factory IncomePlanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IncomePlanRow(
      id: serializer.fromJson<int>(json['id']),
      monthlyPlanId: serializer.fromJson<int>(json['monthlyPlanId']),
      title: serializer.fromJson<String>(json['title']),
      kind: serializer.fromJson<String>(json['kind']),
      amountSatang: serializer.fromJson<int>(json['amountSatang']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      allWorkdays: serializer.fromJson<bool>(json['allWorkdays']),
      isFamilySupport: serializer.fromJson<bool>(json['isFamilySupport']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monthlyPlanId': serializer.toJson<int>(monthlyPlanId),
      'title': serializer.toJson<String>(title),
      'kind': serializer.toJson<String>(kind),
      'amountSatang': serializer.toJson<int>(amountSatang),
      'dueDate': serializer.toJson<String?>(dueDate),
      'allWorkdays': serializer.toJson<bool>(allWorkdays),
      'isFamilySupport': serializer.toJson<bool>(isFamilySupport),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  IncomePlanRow copyWith({
    int? id,
    int? monthlyPlanId,
    String? title,
    String? kind,
    int? amountSatang,
    Value<String?> dueDate = const Value.absent(),
    bool? allWorkdays,
    bool? isFamilySupport,
    bool? isActive,
  }) => IncomePlanRow(
    id: id ?? this.id,
    monthlyPlanId: monthlyPlanId ?? this.monthlyPlanId,
    title: title ?? this.title,
    kind: kind ?? this.kind,
    amountSatang: amountSatang ?? this.amountSatang,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    allWorkdays: allWorkdays ?? this.allWorkdays,
    isFamilySupport: isFamilySupport ?? this.isFamilySupport,
    isActive: isActive ?? this.isActive,
  );
  IncomePlanRow copyWithCompanion(IncomePlansCompanion data) {
    return IncomePlanRow(
      id: data.id.present ? data.id.value : this.id,
      monthlyPlanId: data.monthlyPlanId.present
          ? data.monthlyPlanId.value
          : this.monthlyPlanId,
      title: data.title.present ? data.title.value : this.title,
      kind: data.kind.present ? data.kind.value : this.kind,
      amountSatang: data.amountSatang.present
          ? data.amountSatang.value
          : this.amountSatang,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      allWorkdays: data.allWorkdays.present
          ? data.allWorkdays.value
          : this.allWorkdays,
      isFamilySupport: data.isFamilySupport.present
          ? data.isFamilySupport.value
          : this.isFamilySupport,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IncomePlanRow(')
          ..write('id: $id, ')
          ..write('monthlyPlanId: $monthlyPlanId, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('amountSatang: $amountSatang, ')
          ..write('dueDate: $dueDate, ')
          ..write('allWorkdays: $allWorkdays, ')
          ..write('isFamilySupport: $isFamilySupport, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    monthlyPlanId,
    title,
    kind,
    amountSatang,
    dueDate,
    allWorkdays,
    isFamilySupport,
    isActive,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IncomePlanRow &&
          other.id == this.id &&
          other.monthlyPlanId == this.monthlyPlanId &&
          other.title == this.title &&
          other.kind == this.kind &&
          other.amountSatang == this.amountSatang &&
          other.dueDate == this.dueDate &&
          other.allWorkdays == this.allWorkdays &&
          other.isFamilySupport == this.isFamilySupport &&
          other.isActive == this.isActive);
}

class IncomePlansCompanion extends UpdateCompanion<IncomePlanRow> {
  final Value<int> id;
  final Value<int> monthlyPlanId;
  final Value<String> title;
  final Value<String> kind;
  final Value<int> amountSatang;
  final Value<String?> dueDate;
  final Value<bool> allWorkdays;
  final Value<bool> isFamilySupport;
  final Value<bool> isActive;
  const IncomePlansCompanion({
    this.id = const Value.absent(),
    this.monthlyPlanId = const Value.absent(),
    this.title = const Value.absent(),
    this.kind = const Value.absent(),
    this.amountSatang = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.allWorkdays = const Value.absent(),
    this.isFamilySupport = const Value.absent(),
    this.isActive = const Value.absent(),
  });
  IncomePlansCompanion.insert({
    this.id = const Value.absent(),
    required int monthlyPlanId,
    required String title,
    required String kind,
    required int amountSatang,
    this.dueDate = const Value.absent(),
    this.allWorkdays = const Value.absent(),
    this.isFamilySupport = const Value.absent(),
    this.isActive = const Value.absent(),
  }) : monthlyPlanId = Value(monthlyPlanId),
       title = Value(title),
       kind = Value(kind),
       amountSatang = Value(amountSatang);
  static Insertable<IncomePlanRow> custom({
    Expression<int>? id,
    Expression<int>? monthlyPlanId,
    Expression<String>? title,
    Expression<String>? kind,
    Expression<int>? amountSatang,
    Expression<String>? dueDate,
    Expression<bool>? allWorkdays,
    Expression<bool>? isFamilySupport,
    Expression<bool>? isActive,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthlyPlanId != null) 'monthly_plan_id': monthlyPlanId,
      if (title != null) 'title': title,
      if (kind != null) 'kind': kind,
      if (amountSatang != null) 'amount_satang': amountSatang,
      if (dueDate != null) 'due_date': dueDate,
      if (allWorkdays != null) 'all_workdays': allWorkdays,
      if (isFamilySupport != null) 'is_family_support': isFamilySupport,
      if (isActive != null) 'is_active': isActive,
    });
  }

  IncomePlansCompanion copyWith({
    Value<int>? id,
    Value<int>? monthlyPlanId,
    Value<String>? title,
    Value<String>? kind,
    Value<int>? amountSatang,
    Value<String?>? dueDate,
    Value<bool>? allWorkdays,
    Value<bool>? isFamilySupport,
    Value<bool>? isActive,
  }) {
    return IncomePlansCompanion(
      id: id ?? this.id,
      monthlyPlanId: monthlyPlanId ?? this.monthlyPlanId,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      amountSatang: amountSatang ?? this.amountSatang,
      dueDate: dueDate ?? this.dueDate,
      allWorkdays: allWorkdays ?? this.allWorkdays,
      isFamilySupport: isFamilySupport ?? this.isFamilySupport,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monthlyPlanId.present) {
      map['monthly_plan_id'] = Variable<int>(monthlyPlanId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amountSatang.present) {
      map['amount_satang'] = Variable<int>(amountSatang.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (allWorkdays.present) {
      map['all_workdays'] = Variable<bool>(allWorkdays.value);
    }
    if (isFamilySupport.present) {
      map['is_family_support'] = Variable<bool>(isFamilySupport.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IncomePlansCompanion(')
          ..write('id: $id, ')
          ..write('monthlyPlanId: $monthlyPlanId, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('amountSatang: $amountSatang, ')
          ..write('dueDate: $dueDate, ')
          ..write('allWorkdays: $allWorkdays, ')
          ..write('isFamilySupport: $isFamilySupport, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }
}

class $IncomePlanDayTypesTable extends IncomePlanDayTypes
    with TableInfo<$IncomePlanDayTypesTable, IncomePlanDayType> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IncomePlanDayTypesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _incomePlanIdMeta = const VerificationMeta(
    'incomePlanId',
  );
  @override
  late final GeneratedColumn<int> incomePlanId = GeneratedColumn<int>(
    'income_plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES income_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dayTypeIdMeta = const VerificationMeta(
    'dayTypeId',
  );
  @override
  late final GeneratedColumn<int> dayTypeId = GeneratedColumn<int>(
    'day_type_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES day_types (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [incomePlanId, dayTypeId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'income_plan_day_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<IncomePlanDayType> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('income_plan_id')) {
      context.handle(
        _incomePlanIdMeta,
        incomePlanId.isAcceptableOrUnknown(
          data['income_plan_id']!,
          _incomePlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_incomePlanIdMeta);
    }
    if (data.containsKey('day_type_id')) {
      context.handle(
        _dayTypeIdMeta,
        dayTypeId.isAcceptableOrUnknown(data['day_type_id']!, _dayTypeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dayTypeIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {incomePlanId, dayTypeId};
  @override
  IncomePlanDayType map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IncomePlanDayType(
      incomePlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}income_plan_id'],
      )!,
      dayTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_type_id'],
      )!,
    );
  }

  @override
  $IncomePlanDayTypesTable createAlias(String alias) {
    return $IncomePlanDayTypesTable(attachedDatabase, alias);
  }
}

class IncomePlanDayType extends DataClass
    implements Insertable<IncomePlanDayType> {
  final int incomePlanId;
  final int dayTypeId;
  const IncomePlanDayType({
    required this.incomePlanId,
    required this.dayTypeId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['income_plan_id'] = Variable<int>(incomePlanId);
    map['day_type_id'] = Variable<int>(dayTypeId);
    return map;
  }

  IncomePlanDayTypesCompanion toCompanion(bool nullToAbsent) {
    return IncomePlanDayTypesCompanion(
      incomePlanId: Value(incomePlanId),
      dayTypeId: Value(dayTypeId),
    );
  }

  factory IncomePlanDayType.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IncomePlanDayType(
      incomePlanId: serializer.fromJson<int>(json['incomePlanId']),
      dayTypeId: serializer.fromJson<int>(json['dayTypeId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'incomePlanId': serializer.toJson<int>(incomePlanId),
      'dayTypeId': serializer.toJson<int>(dayTypeId),
    };
  }

  IncomePlanDayType copyWith({int? incomePlanId, int? dayTypeId}) =>
      IncomePlanDayType(
        incomePlanId: incomePlanId ?? this.incomePlanId,
        dayTypeId: dayTypeId ?? this.dayTypeId,
      );
  IncomePlanDayType copyWithCompanion(IncomePlanDayTypesCompanion data) {
    return IncomePlanDayType(
      incomePlanId: data.incomePlanId.present
          ? data.incomePlanId.value
          : this.incomePlanId,
      dayTypeId: data.dayTypeId.present ? data.dayTypeId.value : this.dayTypeId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IncomePlanDayType(')
          ..write('incomePlanId: $incomePlanId, ')
          ..write('dayTypeId: $dayTypeId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(incomePlanId, dayTypeId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IncomePlanDayType &&
          other.incomePlanId == this.incomePlanId &&
          other.dayTypeId == this.dayTypeId);
}

class IncomePlanDayTypesCompanion extends UpdateCompanion<IncomePlanDayType> {
  final Value<int> incomePlanId;
  final Value<int> dayTypeId;
  final Value<int> rowid;
  const IncomePlanDayTypesCompanion({
    this.incomePlanId = const Value.absent(),
    this.dayTypeId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IncomePlanDayTypesCompanion.insert({
    required int incomePlanId,
    required int dayTypeId,
    this.rowid = const Value.absent(),
  }) : incomePlanId = Value(incomePlanId),
       dayTypeId = Value(dayTypeId);
  static Insertable<IncomePlanDayType> custom({
    Expression<int>? incomePlanId,
    Expression<int>? dayTypeId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (incomePlanId != null) 'income_plan_id': incomePlanId,
      if (dayTypeId != null) 'day_type_id': dayTypeId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IncomePlanDayTypesCompanion copyWith({
    Value<int>? incomePlanId,
    Value<int>? dayTypeId,
    Value<int>? rowid,
  }) {
    return IncomePlanDayTypesCompanion(
      incomePlanId: incomePlanId ?? this.incomePlanId,
      dayTypeId: dayTypeId ?? this.dayTypeId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (incomePlanId.present) {
      map['income_plan_id'] = Variable<int>(incomePlanId.value);
    }
    if (dayTypeId.present) {
      map['day_type_id'] = Variable<int>(dayTypeId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IncomePlanDayTypesCompanion(')
          ..write('incomePlanId: $incomePlanId, ')
          ..write('dayTypeId: $dayTypeId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IncomeReceiptsTable extends IncomeReceipts
    with TableInfo<$IncomeReceiptsTable, IncomeReceiptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IncomeReceiptsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _incomePlanIdMeta = const VerificationMeta(
    'incomePlanId',
  );
  @override
  late final GeneratedColumn<int> incomePlanId = GeneratedColumn<int>(
    'income_plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES income_plans (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _amountSatangMeta = const VerificationMeta(
    'amountSatang',
  );
  @override
  late final GeneratedColumn<int> amountSatang = GeneratedColumn<int>(
    'amount_satang',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedDateMeta = const VerificationMeta(
    'receivedDate',
  );
  @override
  late final GeneratedColumn<String> receivedDate = GeneratedColumn<String>(
    'received_date',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    incomePlanId,
    amountSatang,
    receivedDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'income_receipts';
  @override
  VerificationContext validateIntegrity(
    Insertable<IncomeReceiptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('income_plan_id')) {
      context.handle(
        _incomePlanIdMeta,
        incomePlanId.isAcceptableOrUnknown(
          data['income_plan_id']!,
          _incomePlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_incomePlanIdMeta);
    }
    if (data.containsKey('amount_satang')) {
      context.handle(
        _amountSatangMeta,
        amountSatang.isAcceptableOrUnknown(
          data['amount_satang']!,
          _amountSatangMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountSatangMeta);
    }
    if (data.containsKey('received_date')) {
      context.handle(
        _receivedDateMeta,
        receivedDate.isAcceptableOrUnknown(
          data['received_date']!,
          _receivedDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_receivedDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IncomeReceiptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IncomeReceiptRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      incomePlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}income_plan_id'],
      )!,
      amountSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_satang'],
      )!,
      receivedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}received_date'],
      )!,
    );
  }

  @override
  $IncomeReceiptsTable createAlias(String alias) {
    return $IncomeReceiptsTable(attachedDatabase, alias);
  }
}

class IncomeReceiptRow extends DataClass
    implements Insertable<IncomeReceiptRow> {
  final int id;
  final int incomePlanId;
  final int amountSatang;
  final String receivedDate;
  const IncomeReceiptRow({
    required this.id,
    required this.incomePlanId,
    required this.amountSatang,
    required this.receivedDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['income_plan_id'] = Variable<int>(incomePlanId);
    map['amount_satang'] = Variable<int>(amountSatang);
    map['received_date'] = Variable<String>(receivedDate);
    return map;
  }

  IncomeReceiptsCompanion toCompanion(bool nullToAbsent) {
    return IncomeReceiptsCompanion(
      id: Value(id),
      incomePlanId: Value(incomePlanId),
      amountSatang: Value(amountSatang),
      receivedDate: Value(receivedDate),
    );
  }

  factory IncomeReceiptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IncomeReceiptRow(
      id: serializer.fromJson<int>(json['id']),
      incomePlanId: serializer.fromJson<int>(json['incomePlanId']),
      amountSatang: serializer.fromJson<int>(json['amountSatang']),
      receivedDate: serializer.fromJson<String>(json['receivedDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'incomePlanId': serializer.toJson<int>(incomePlanId),
      'amountSatang': serializer.toJson<int>(amountSatang),
      'receivedDate': serializer.toJson<String>(receivedDate),
    };
  }

  IncomeReceiptRow copyWith({
    int? id,
    int? incomePlanId,
    int? amountSatang,
    String? receivedDate,
  }) => IncomeReceiptRow(
    id: id ?? this.id,
    incomePlanId: incomePlanId ?? this.incomePlanId,
    amountSatang: amountSatang ?? this.amountSatang,
    receivedDate: receivedDate ?? this.receivedDate,
  );
  IncomeReceiptRow copyWithCompanion(IncomeReceiptsCompanion data) {
    return IncomeReceiptRow(
      id: data.id.present ? data.id.value : this.id,
      incomePlanId: data.incomePlanId.present
          ? data.incomePlanId.value
          : this.incomePlanId,
      amountSatang: data.amountSatang.present
          ? data.amountSatang.value
          : this.amountSatang,
      receivedDate: data.receivedDate.present
          ? data.receivedDate.value
          : this.receivedDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IncomeReceiptRow(')
          ..write('id: $id, ')
          ..write('incomePlanId: $incomePlanId, ')
          ..write('amountSatang: $amountSatang, ')
          ..write('receivedDate: $receivedDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, incomePlanId, amountSatang, receivedDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IncomeReceiptRow &&
          other.id == this.id &&
          other.incomePlanId == this.incomePlanId &&
          other.amountSatang == this.amountSatang &&
          other.receivedDate == this.receivedDate);
}

class IncomeReceiptsCompanion extends UpdateCompanion<IncomeReceiptRow> {
  final Value<int> id;
  final Value<int> incomePlanId;
  final Value<int> amountSatang;
  final Value<String> receivedDate;
  const IncomeReceiptsCompanion({
    this.id = const Value.absent(),
    this.incomePlanId = const Value.absent(),
    this.amountSatang = const Value.absent(),
    this.receivedDate = const Value.absent(),
  });
  IncomeReceiptsCompanion.insert({
    this.id = const Value.absent(),
    required int incomePlanId,
    required int amountSatang,
    required String receivedDate,
  }) : incomePlanId = Value(incomePlanId),
       amountSatang = Value(amountSatang),
       receivedDate = Value(receivedDate);
  static Insertable<IncomeReceiptRow> custom({
    Expression<int>? id,
    Expression<int>? incomePlanId,
    Expression<int>? amountSatang,
    Expression<String>? receivedDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (incomePlanId != null) 'income_plan_id': incomePlanId,
      if (amountSatang != null) 'amount_satang': amountSatang,
      if (receivedDate != null) 'received_date': receivedDate,
    });
  }

  IncomeReceiptsCompanion copyWith({
    Value<int>? id,
    Value<int>? incomePlanId,
    Value<int>? amountSatang,
    Value<String>? receivedDate,
  }) {
    return IncomeReceiptsCompanion(
      id: id ?? this.id,
      incomePlanId: incomePlanId ?? this.incomePlanId,
      amountSatang: amountSatang ?? this.amountSatang,
      receivedDate: receivedDate ?? this.receivedDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (incomePlanId.present) {
      map['income_plan_id'] = Variable<int>(incomePlanId.value);
    }
    if (amountSatang.present) {
      map['amount_satang'] = Variable<int>(amountSatang.value);
    }
    if (receivedDate.present) {
      map['received_date'] = Variable<String>(receivedDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IncomeReceiptsCompanion(')
          ..write('id: $id, ')
          ..write('incomePlanId: $incomePlanId, ')
          ..write('amountSatang: $amountSatang, ')
          ..write('receivedDate: $receivedDate')
          ..write(')'))
        .toString();
  }
}

class $ExpenseCategoriesTable extends ExpenseCategories
    with TableInfo<$ExpenseCategoriesTable, ExpenseCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseCategoriesTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseCategoryRow> instance, {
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseCategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseCategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $ExpenseCategoriesTable createAlias(String alias) {
    return $ExpenseCategoriesTable(attachedDatabase, alias);
  }
}

class ExpenseCategoryRow extends DataClass
    implements Insertable<ExpenseCategoryRow> {
  final int id;
  final String name;
  const ExpenseCategoryRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  ExpenseCategoriesCompanion toCompanion(bool nullToAbsent) {
    return ExpenseCategoriesCompanion(id: Value(id), name: Value(name));
  }

  factory ExpenseCategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseCategoryRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  ExpenseCategoryRow copyWith({int? id, String? name}) =>
      ExpenseCategoryRow(id: id ?? this.id, name: name ?? this.name);
  ExpenseCategoryRow copyWithCompanion(ExpenseCategoriesCompanion data) {
    return ExpenseCategoryRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoryRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseCategoryRow &&
          other.id == this.id &&
          other.name == this.name);
}

class ExpenseCategoriesCompanion extends UpdateCompanion<ExpenseCategoryRow> {
  final Value<int> id;
  final Value<String> name;
  const ExpenseCategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  ExpenseCategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<ExpenseCategoryRow> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  ExpenseCategoriesCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return ExpenseCategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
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
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $ExpensePlansTable extends ExpensePlans
    with TableInfo<$ExpensePlansTable, ExpensePlanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensePlansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _monthlyPlanIdMeta = const VerificationMeta(
    'monthlyPlanId',
  );
  @override
  late final GeneratedColumn<int> monthlyPlanId = GeneratedColumn<int>(
    'monthly_plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES monthly_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_categories (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, monthlyPlanId, categoryId, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpensePlanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('monthly_plan_id')) {
      context.handle(
        _monthlyPlanIdMeta,
        monthlyPlanId.isAcceptableOrUnknown(
          data['monthly_plan_id']!,
          _monthlyPlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyPlanIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpensePlanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpensePlanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monthlyPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_plan_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $ExpensePlansTable createAlias(String alias) {
    return $ExpensePlansTable(attachedDatabase, alias);
  }
}

class ExpensePlanRow extends DataClass implements Insertable<ExpensePlanRow> {
  final int id;
  final int monthlyPlanId;
  final int categoryId;
  final String name;
  const ExpensePlanRow({
    required this.id,
    required this.monthlyPlanId,
    required this.categoryId,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['monthly_plan_id'] = Variable<int>(monthlyPlanId);
    map['category_id'] = Variable<int>(categoryId);
    map['name'] = Variable<String>(name);
    return map;
  }

  ExpensePlansCompanion toCompanion(bool nullToAbsent) {
    return ExpensePlansCompanion(
      id: Value(id),
      monthlyPlanId: Value(monthlyPlanId),
      categoryId: Value(categoryId),
      name: Value(name),
    );
  }

  factory ExpensePlanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpensePlanRow(
      id: serializer.fromJson<int>(json['id']),
      monthlyPlanId: serializer.fromJson<int>(json['monthlyPlanId']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monthlyPlanId': serializer.toJson<int>(monthlyPlanId),
      'categoryId': serializer.toJson<int>(categoryId),
      'name': serializer.toJson<String>(name),
    };
  }

  ExpensePlanRow copyWith({
    int? id,
    int? monthlyPlanId,
    int? categoryId,
    String? name,
  }) => ExpensePlanRow(
    id: id ?? this.id,
    monthlyPlanId: monthlyPlanId ?? this.monthlyPlanId,
    categoryId: categoryId ?? this.categoryId,
    name: name ?? this.name,
  );
  ExpensePlanRow copyWithCompanion(ExpensePlansCompanion data) {
    return ExpensePlanRow(
      id: data.id.present ? data.id.value : this.id,
      monthlyPlanId: data.monthlyPlanId.present
          ? data.monthlyPlanId.value
          : this.monthlyPlanId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpensePlanRow(')
          ..write('id: $id, ')
          ..write('monthlyPlanId: $monthlyPlanId, ')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, monthlyPlanId, categoryId, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpensePlanRow &&
          other.id == this.id &&
          other.monthlyPlanId == this.monthlyPlanId &&
          other.categoryId == this.categoryId &&
          other.name == this.name);
}

class ExpensePlansCompanion extends UpdateCompanion<ExpensePlanRow> {
  final Value<int> id;
  final Value<int> monthlyPlanId;
  final Value<int> categoryId;
  final Value<String> name;
  const ExpensePlansCompanion({
    this.id = const Value.absent(),
    this.monthlyPlanId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.name = const Value.absent(),
  });
  ExpensePlansCompanion.insert({
    this.id = const Value.absent(),
    required int monthlyPlanId,
    required int categoryId,
    required String name,
  }) : monthlyPlanId = Value(monthlyPlanId),
       categoryId = Value(categoryId),
       name = Value(name);
  static Insertable<ExpensePlanRow> custom({
    Expression<int>? id,
    Expression<int>? monthlyPlanId,
    Expression<int>? categoryId,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthlyPlanId != null) 'monthly_plan_id': monthlyPlanId,
      if (categoryId != null) 'category_id': categoryId,
      if (name != null) 'name': name,
    });
  }

  ExpensePlansCompanion copyWith({
    Value<int>? id,
    Value<int>? monthlyPlanId,
    Value<int>? categoryId,
    Value<String>? name,
  }) {
    return ExpensePlansCompanion(
      id: id ?? this.id,
      monthlyPlanId: monthlyPlanId ?? this.monthlyPlanId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monthlyPlanId.present) {
      map['monthly_plan_id'] = Variable<int>(monthlyPlanId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensePlansCompanion(')
          ..write('id: $id, ')
          ..write('monthlyPlanId: $monthlyPlanId, ')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $ExpensePlanVersionsTable extends ExpensePlanVersions
    with TableInfo<$ExpensePlanVersionsTable, ExpenseVersionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensePlanVersionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _expensePlanIdMeta = const VerificationMeta(
    'expensePlanId',
  );
  @override
  late final GeneratedColumn<int> expensePlanId = GeneratedColumn<int>(
    'expense_plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _effectiveFromMeta = const VerificationMeta(
    'effectiveFrom',
  );
  @override
  late final GeneratedColumn<String> effectiveFrom = GeneratedColumn<String>(
    'effective_from',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startsOnMeta = const VerificationMeta(
    'startsOn',
  );
  @override
  late final GeneratedColumn<String> startsOn = GeneratedColumn<String>(
    'starts_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endsOnMeta = const VerificationMeta('endsOn');
  @override
  late final GeneratedColumn<String> endsOn = GeneratedColumn<String>(
    'ends_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weekdaysMaskMeta = const VerificationMeta(
    'weekdaysMask',
  );
  @override
  late final GeneratedColumn<int> weekdaysMask = GeneratedColumn<int>(
    'weekdays_mask',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultSatangMeta = const VerificationMeta(
    'defaultSatang',
  );
  @override
  late final GeneratedColumn<int> defaultSatang = GeneratedColumn<int>(
    'default_satang',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultPayerMeta = const VerificationMeta(
    'defaultPayer',
  );
  @override
  late final GeneratedColumn<String> defaultPayer = GeneratedColumn<String>(
    'default_payer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    expensePlanId,
    effectiveFrom,
    isActive,
    kind,
    startsOn,
    endsOn,
    weekdaysMask,
    defaultSatang,
    defaultPayer,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_plan_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseVersionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('expense_plan_id')) {
      context.handle(
        _expensePlanIdMeta,
        expensePlanId.isAcceptableOrUnknown(
          data['expense_plan_id']!,
          _expensePlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expensePlanIdMeta);
    }
    if (data.containsKey('effective_from')) {
      context.handle(
        _effectiveFromMeta,
        effectiveFrom.isAcceptableOrUnknown(
          data['effective_from']!,
          _effectiveFromMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveFromMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    } else if (isInserting) {
      context.missing(_isActiveMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('starts_on')) {
      context.handle(
        _startsOnMeta,
        startsOn.isAcceptableOrUnknown(data['starts_on']!, _startsOnMeta),
      );
    }
    if (data.containsKey('ends_on')) {
      context.handle(
        _endsOnMeta,
        endsOn.isAcceptableOrUnknown(data['ends_on']!, _endsOnMeta),
      );
    }
    if (data.containsKey('weekdays_mask')) {
      context.handle(
        _weekdaysMaskMeta,
        weekdaysMask.isAcceptableOrUnknown(
          data['weekdays_mask']!,
          _weekdaysMaskMeta,
        ),
      );
    }
    if (data.containsKey('default_satang')) {
      context.handle(
        _defaultSatangMeta,
        defaultSatang.isAcceptableOrUnknown(
          data['default_satang']!,
          _defaultSatangMeta,
        ),
      );
    }
    if (data.containsKey('default_payer')) {
      context.handle(
        _defaultPayerMeta,
        defaultPayer.isAcceptableOrUnknown(
          data['default_payer']!,
          _defaultPayerMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {expensePlanId, effectiveFrom},
  ];
  @override
  ExpenseVersionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseVersionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      expensePlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expense_plan_id'],
      )!,
      effectiveFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_from'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      ),
      startsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}starts_on'],
      ),
      endsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ends_on'],
      ),
      weekdaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays_mask'],
      ),
      defaultSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_satang'],
      ),
      defaultPayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_payer'],
      ),
    );
  }

  @override
  $ExpensePlanVersionsTable createAlias(String alias) {
    return $ExpensePlanVersionsTable(attachedDatabase, alias);
  }
}

class ExpenseVersionRow extends DataClass
    implements Insertable<ExpenseVersionRow> {
  final int id;
  final int expensePlanId;
  final String effectiveFrom;
  final bool isActive;
  final String? kind;
  final String? startsOn;
  final String? endsOn;
  final int? weekdaysMask;
  final int? defaultSatang;
  final String? defaultPayer;
  const ExpenseVersionRow({
    required this.id,
    required this.expensePlanId,
    required this.effectiveFrom,
    required this.isActive,
    this.kind,
    this.startsOn,
    this.endsOn,
    this.weekdaysMask,
    this.defaultSatang,
    this.defaultPayer,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['expense_plan_id'] = Variable<int>(expensePlanId);
    map['effective_from'] = Variable<String>(effectiveFrom);
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    if (!nullToAbsent || startsOn != null) {
      map['starts_on'] = Variable<String>(startsOn);
    }
    if (!nullToAbsent || endsOn != null) {
      map['ends_on'] = Variable<String>(endsOn);
    }
    if (!nullToAbsent || weekdaysMask != null) {
      map['weekdays_mask'] = Variable<int>(weekdaysMask);
    }
    if (!nullToAbsent || defaultSatang != null) {
      map['default_satang'] = Variable<int>(defaultSatang);
    }
    if (!nullToAbsent || defaultPayer != null) {
      map['default_payer'] = Variable<String>(defaultPayer);
    }
    return map;
  }

  ExpensePlanVersionsCompanion toCompanion(bool nullToAbsent) {
    return ExpensePlanVersionsCompanion(
      id: Value(id),
      expensePlanId: Value(expensePlanId),
      effectiveFrom: Value(effectiveFrom),
      isActive: Value(isActive),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      startsOn: startsOn == null && nullToAbsent
          ? const Value.absent()
          : Value(startsOn),
      endsOn: endsOn == null && nullToAbsent
          ? const Value.absent()
          : Value(endsOn),
      weekdaysMask: weekdaysMask == null && nullToAbsent
          ? const Value.absent()
          : Value(weekdaysMask),
      defaultSatang: defaultSatang == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultSatang),
      defaultPayer: defaultPayer == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultPayer),
    );
  }

  factory ExpenseVersionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseVersionRow(
      id: serializer.fromJson<int>(json['id']),
      expensePlanId: serializer.fromJson<int>(json['expensePlanId']),
      effectiveFrom: serializer.fromJson<String>(json['effectiveFrom']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      kind: serializer.fromJson<String?>(json['kind']),
      startsOn: serializer.fromJson<String?>(json['startsOn']),
      endsOn: serializer.fromJson<String?>(json['endsOn']),
      weekdaysMask: serializer.fromJson<int?>(json['weekdaysMask']),
      defaultSatang: serializer.fromJson<int?>(json['defaultSatang']),
      defaultPayer: serializer.fromJson<String?>(json['defaultPayer']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'expensePlanId': serializer.toJson<int>(expensePlanId),
      'effectiveFrom': serializer.toJson<String>(effectiveFrom),
      'isActive': serializer.toJson<bool>(isActive),
      'kind': serializer.toJson<String?>(kind),
      'startsOn': serializer.toJson<String?>(startsOn),
      'endsOn': serializer.toJson<String?>(endsOn),
      'weekdaysMask': serializer.toJson<int?>(weekdaysMask),
      'defaultSatang': serializer.toJson<int?>(defaultSatang),
      'defaultPayer': serializer.toJson<String?>(defaultPayer),
    };
  }

  ExpenseVersionRow copyWith({
    int? id,
    int? expensePlanId,
    String? effectiveFrom,
    bool? isActive,
    Value<String?> kind = const Value.absent(),
    Value<String?> startsOn = const Value.absent(),
    Value<String?> endsOn = const Value.absent(),
    Value<int?> weekdaysMask = const Value.absent(),
    Value<int?> defaultSatang = const Value.absent(),
    Value<String?> defaultPayer = const Value.absent(),
  }) => ExpenseVersionRow(
    id: id ?? this.id,
    expensePlanId: expensePlanId ?? this.expensePlanId,
    effectiveFrom: effectiveFrom ?? this.effectiveFrom,
    isActive: isActive ?? this.isActive,
    kind: kind.present ? kind.value : this.kind,
    startsOn: startsOn.present ? startsOn.value : this.startsOn,
    endsOn: endsOn.present ? endsOn.value : this.endsOn,
    weekdaysMask: weekdaysMask.present ? weekdaysMask.value : this.weekdaysMask,
    defaultSatang: defaultSatang.present
        ? defaultSatang.value
        : this.defaultSatang,
    defaultPayer: defaultPayer.present ? defaultPayer.value : this.defaultPayer,
  );
  ExpenseVersionRow copyWithCompanion(ExpensePlanVersionsCompanion data) {
    return ExpenseVersionRow(
      id: data.id.present ? data.id.value : this.id,
      expensePlanId: data.expensePlanId.present
          ? data.expensePlanId.value
          : this.expensePlanId,
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      kind: data.kind.present ? data.kind.value : this.kind,
      startsOn: data.startsOn.present ? data.startsOn.value : this.startsOn,
      endsOn: data.endsOn.present ? data.endsOn.value : this.endsOn,
      weekdaysMask: data.weekdaysMask.present
          ? data.weekdaysMask.value
          : this.weekdaysMask,
      defaultSatang: data.defaultSatang.present
          ? data.defaultSatang.value
          : this.defaultSatang,
      defaultPayer: data.defaultPayer.present
          ? data.defaultPayer.value
          : this.defaultPayer,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseVersionRow(')
          ..write('id: $id, ')
          ..write('expensePlanId: $expensePlanId, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('isActive: $isActive, ')
          ..write('kind: $kind, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('defaultSatang: $defaultSatang, ')
          ..write('defaultPayer: $defaultPayer')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    expensePlanId,
    effectiveFrom,
    isActive,
    kind,
    startsOn,
    endsOn,
    weekdaysMask,
    defaultSatang,
    defaultPayer,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseVersionRow &&
          other.id == this.id &&
          other.expensePlanId == this.expensePlanId &&
          other.effectiveFrom == this.effectiveFrom &&
          other.isActive == this.isActive &&
          other.kind == this.kind &&
          other.startsOn == this.startsOn &&
          other.endsOn == this.endsOn &&
          other.weekdaysMask == this.weekdaysMask &&
          other.defaultSatang == this.defaultSatang &&
          other.defaultPayer == this.defaultPayer);
}

class ExpensePlanVersionsCompanion extends UpdateCompanion<ExpenseVersionRow> {
  final Value<int> id;
  final Value<int> expensePlanId;
  final Value<String> effectiveFrom;
  final Value<bool> isActive;
  final Value<String?> kind;
  final Value<String?> startsOn;
  final Value<String?> endsOn;
  final Value<int?> weekdaysMask;
  final Value<int?> defaultSatang;
  final Value<String?> defaultPayer;
  const ExpensePlanVersionsCompanion({
    this.id = const Value.absent(),
    this.expensePlanId = const Value.absent(),
    this.effectiveFrom = const Value.absent(),
    this.isActive = const Value.absent(),
    this.kind = const Value.absent(),
    this.startsOn = const Value.absent(),
    this.endsOn = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.defaultSatang = const Value.absent(),
    this.defaultPayer = const Value.absent(),
  });
  ExpensePlanVersionsCompanion.insert({
    this.id = const Value.absent(),
    required int expensePlanId,
    required String effectiveFrom,
    required bool isActive,
    this.kind = const Value.absent(),
    this.startsOn = const Value.absent(),
    this.endsOn = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.defaultSatang = const Value.absent(),
    this.defaultPayer = const Value.absent(),
  }) : expensePlanId = Value(expensePlanId),
       effectiveFrom = Value(effectiveFrom),
       isActive = Value(isActive);
  static Insertable<ExpenseVersionRow> custom({
    Expression<int>? id,
    Expression<int>? expensePlanId,
    Expression<String>? effectiveFrom,
    Expression<bool>? isActive,
    Expression<String>? kind,
    Expression<String>? startsOn,
    Expression<String>? endsOn,
    Expression<int>? weekdaysMask,
    Expression<int>? defaultSatang,
    Expression<String>? defaultPayer,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expensePlanId != null) 'expense_plan_id': expensePlanId,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (isActive != null) 'is_active': isActive,
      if (kind != null) 'kind': kind,
      if (startsOn != null) 'starts_on': startsOn,
      if (endsOn != null) 'ends_on': endsOn,
      if (weekdaysMask != null) 'weekdays_mask': weekdaysMask,
      if (defaultSatang != null) 'default_satang': defaultSatang,
      if (defaultPayer != null) 'default_payer': defaultPayer,
    });
  }

  ExpensePlanVersionsCompanion copyWith({
    Value<int>? id,
    Value<int>? expensePlanId,
    Value<String>? effectiveFrom,
    Value<bool>? isActive,
    Value<String?>? kind,
    Value<String?>? startsOn,
    Value<String?>? endsOn,
    Value<int?>? weekdaysMask,
    Value<int?>? defaultSatang,
    Value<String?>? defaultPayer,
  }) {
    return ExpensePlanVersionsCompanion(
      id: id ?? this.id,
      expensePlanId: expensePlanId ?? this.expensePlanId,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      isActive: isActive ?? this.isActive,
      kind: kind ?? this.kind,
      startsOn: startsOn ?? this.startsOn,
      endsOn: endsOn ?? this.endsOn,
      weekdaysMask: weekdaysMask ?? this.weekdaysMask,
      defaultSatang: defaultSatang ?? this.defaultSatang,
      defaultPayer: defaultPayer ?? this.defaultPayer,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (expensePlanId.present) {
      map['expense_plan_id'] = Variable<int>(expensePlanId.value);
    }
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<String>(effectiveFrom.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (startsOn.present) {
      map['starts_on'] = Variable<String>(startsOn.value);
    }
    if (endsOn.present) {
      map['ends_on'] = Variable<String>(endsOn.value);
    }
    if (weekdaysMask.present) {
      map['weekdays_mask'] = Variable<int>(weekdaysMask.value);
    }
    if (defaultSatang.present) {
      map['default_satang'] = Variable<int>(defaultSatang.value);
    }
    if (defaultPayer.present) {
      map['default_payer'] = Variable<String>(defaultPayer.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensePlanVersionsCompanion(')
          ..write('id: $id, ')
          ..write('expensePlanId: $expensePlanId, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('isActive: $isActive, ')
          ..write('kind: $kind, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('defaultSatang: $defaultSatang, ')
          ..write('defaultPayer: $defaultPayer')
          ..write(')'))
        .toString();
  }
}

class $ExpensePlanRulesTable extends ExpensePlanRules
    with TableInfo<$ExpensePlanRulesTable, ExpenseRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensePlanRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionIdMeta = const VerificationMeta(
    'versionId',
  );
  @override
  late final GeneratedColumn<int> versionId = GeneratedColumn<int>(
    'version_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_plan_versions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dayTypeIdMeta = const VerificationMeta(
    'dayTypeId',
  );
  @override
  late final GeneratedColumn<int> dayTypeId = GeneratedColumn<int>(
    'day_type_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES day_types (id)',
    ),
  );
  static const VerificationMeta _amountSatangMeta = const VerificationMeta(
    'amountSatang',
  );
  @override
  late final GeneratedColumn<int> amountSatang = GeneratedColumn<int>(
    'amount_satang',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payerMeta = const VerificationMeta('payer');
  @override
  late final GeneratedColumn<String> payer = GeneratedColumn<String>(
    'payer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    versionId,
    dayTypeId,
    amountSatang,
    payer,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_plan_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseRuleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version_id')) {
      context.handle(
        _versionIdMeta,
        versionId.isAcceptableOrUnknown(data['version_id']!, _versionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_versionIdMeta);
    }
    if (data.containsKey('day_type_id')) {
      context.handle(
        _dayTypeIdMeta,
        dayTypeId.isAcceptableOrUnknown(data['day_type_id']!, _dayTypeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dayTypeIdMeta);
    }
    if (data.containsKey('amount_satang')) {
      context.handle(
        _amountSatangMeta,
        amountSatang.isAcceptableOrUnknown(
          data['amount_satang']!,
          _amountSatangMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountSatangMeta);
    }
    if (data.containsKey('payer')) {
      context.handle(
        _payerMeta,
        payer.isAcceptableOrUnknown(data['payer']!, _payerMeta),
      );
    } else if (isInserting) {
      context.missing(_payerMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {versionId, dayTypeId};
  @override
  ExpenseRuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseRuleRow(
      versionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version_id'],
      )!,
      dayTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_type_id'],
      )!,
      amountSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_satang'],
      )!,
      payer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payer'],
      )!,
    );
  }

  @override
  $ExpensePlanRulesTable createAlias(String alias) {
    return $ExpensePlanRulesTable(attachedDatabase, alias);
  }
}

class ExpenseRuleRow extends DataClass implements Insertable<ExpenseRuleRow> {
  final int versionId;
  final int dayTypeId;
  final int amountSatang;
  final String payer;
  const ExpenseRuleRow({
    required this.versionId,
    required this.dayTypeId,
    required this.amountSatang,
    required this.payer,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version_id'] = Variable<int>(versionId);
    map['day_type_id'] = Variable<int>(dayTypeId);
    map['amount_satang'] = Variable<int>(amountSatang);
    map['payer'] = Variable<String>(payer);
    return map;
  }

  ExpensePlanRulesCompanion toCompanion(bool nullToAbsent) {
    return ExpensePlanRulesCompanion(
      versionId: Value(versionId),
      dayTypeId: Value(dayTypeId),
      amountSatang: Value(amountSatang),
      payer: Value(payer),
    );
  }

  factory ExpenseRuleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseRuleRow(
      versionId: serializer.fromJson<int>(json['versionId']),
      dayTypeId: serializer.fromJson<int>(json['dayTypeId']),
      amountSatang: serializer.fromJson<int>(json['amountSatang']),
      payer: serializer.fromJson<String>(json['payer']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'versionId': serializer.toJson<int>(versionId),
      'dayTypeId': serializer.toJson<int>(dayTypeId),
      'amountSatang': serializer.toJson<int>(amountSatang),
      'payer': serializer.toJson<String>(payer),
    };
  }

  ExpenseRuleRow copyWith({
    int? versionId,
    int? dayTypeId,
    int? amountSatang,
    String? payer,
  }) => ExpenseRuleRow(
    versionId: versionId ?? this.versionId,
    dayTypeId: dayTypeId ?? this.dayTypeId,
    amountSatang: amountSatang ?? this.amountSatang,
    payer: payer ?? this.payer,
  );
  ExpenseRuleRow copyWithCompanion(ExpensePlanRulesCompanion data) {
    return ExpenseRuleRow(
      versionId: data.versionId.present ? data.versionId.value : this.versionId,
      dayTypeId: data.dayTypeId.present ? data.dayTypeId.value : this.dayTypeId,
      amountSatang: data.amountSatang.present
          ? data.amountSatang.value
          : this.amountSatang,
      payer: data.payer.present ? data.payer.value : this.payer,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseRuleRow(')
          ..write('versionId: $versionId, ')
          ..write('dayTypeId: $dayTypeId, ')
          ..write('amountSatang: $amountSatang, ')
          ..write('payer: $payer')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(versionId, dayTypeId, amountSatang, payer);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseRuleRow &&
          other.versionId == this.versionId &&
          other.dayTypeId == this.dayTypeId &&
          other.amountSatang == this.amountSatang &&
          other.payer == this.payer);
}

class ExpensePlanRulesCompanion extends UpdateCompanion<ExpenseRuleRow> {
  final Value<int> versionId;
  final Value<int> dayTypeId;
  final Value<int> amountSatang;
  final Value<String> payer;
  final Value<int> rowid;
  const ExpensePlanRulesCompanion({
    this.versionId = const Value.absent(),
    this.dayTypeId = const Value.absent(),
    this.amountSatang = const Value.absent(),
    this.payer = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpensePlanRulesCompanion.insert({
    required int versionId,
    required int dayTypeId,
    required int amountSatang,
    required String payer,
    this.rowid = const Value.absent(),
  }) : versionId = Value(versionId),
       dayTypeId = Value(dayTypeId),
       amountSatang = Value(amountSatang),
       payer = Value(payer);
  static Insertable<ExpenseRuleRow> custom({
    Expression<int>? versionId,
    Expression<int>? dayTypeId,
    Expression<int>? amountSatang,
    Expression<String>? payer,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (versionId != null) 'version_id': versionId,
      if (dayTypeId != null) 'day_type_id': dayTypeId,
      if (amountSatang != null) 'amount_satang': amountSatang,
      if (payer != null) 'payer': payer,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpensePlanRulesCompanion copyWith({
    Value<int>? versionId,
    Value<int>? dayTypeId,
    Value<int>? amountSatang,
    Value<String>? payer,
    Value<int>? rowid,
  }) {
    return ExpensePlanRulesCompanion(
      versionId: versionId ?? this.versionId,
      dayTypeId: dayTypeId ?? this.dayTypeId,
      amountSatang: amountSatang ?? this.amountSatang,
      payer: payer ?? this.payer,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (versionId.present) {
      map['version_id'] = Variable<int>(versionId.value);
    }
    if (dayTypeId.present) {
      map['day_type_id'] = Variable<int>(dayTypeId.value);
    }
    if (amountSatang.present) {
      map['amount_satang'] = Variable<int>(amountSatang.value);
    }
    if (payer.present) {
      map['payer'] = Variable<String>(payer.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensePlanRulesCompanion(')
          ..write('versionId: $versionId, ')
          ..write('dayTypeId: $dayTypeId, ')
          ..write('amountSatang: $amountSatang, ')
          ..write('payer: $payer, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpenseRecordsTable extends ExpenseRecords
    with TableInfo<$ExpenseRecordsTable, ExpenseRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseRecordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _monthlyPlanIdMeta = const VerificationMeta(
    'monthlyPlanId',
  );
  @override
  late final GeneratedColumn<int> monthlyPlanId = GeneratedColumn<int>(
    'monthly_plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES monthly_plans (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _expensePlanIdMeta = const VerificationMeta(
    'expensePlanId',
  );
  @override
  late final GeneratedColumn<int> expensePlanId = GeneratedColumn<int>(
    'expense_plan_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_plans (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualSatangMeta = const VerificationMeta(
    'actualSatang',
  );
  @override
  late final GeneratedColumn<int> actualSatang = GeneratedColumn<int>(
    'actual_satang',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payerMeta = const VerificationMeta('payer');
  @override
  late final GeneratedColumn<String> payer = GeneratedColumn<String>(
    'payer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isAutomaticMeta = const VerificationMeta(
    'isAutomatic',
  );
  @override
  late final GeneratedColumn<bool> isAutomatic = GeneratedColumn<bool>(
    'is_automatic',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_automatic" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    monthlyPlanId,
    expensePlanId,
    date,
    name,
    category,
    actualSatang,
    payer,
    notes,
    isAutomatic,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('monthly_plan_id')) {
      context.handle(
        _monthlyPlanIdMeta,
        monthlyPlanId.isAcceptableOrUnknown(
          data['monthly_plan_id']!,
          _monthlyPlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyPlanIdMeta);
    }
    if (data.containsKey('expense_plan_id')) {
      context.handle(
        _expensePlanIdMeta,
        expensePlanId.isAcceptableOrUnknown(
          data['expense_plan_id']!,
          _expensePlanIdMeta,
        ),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('actual_satang')) {
      context.handle(
        _actualSatangMeta,
        actualSatang.isAcceptableOrUnknown(
          data['actual_satang']!,
          _actualSatangMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualSatangMeta);
    }
    if (data.containsKey('payer')) {
      context.handle(
        _payerMeta,
        payer.isAcceptableOrUnknown(data['payer']!, _payerMeta),
      );
    } else if (isInserting) {
      context.missing(_payerMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_automatic')) {
      context.handle(
        _isAutomaticMeta,
        isAutomatic.isAcceptableOrUnknown(
          data['is_automatic']!,
          _isAutomaticMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {expensePlanId, date},
  ];
  @override
  ExpenseRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseRecordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monthlyPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_plan_id'],
      )!,
      expensePlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expense_plan_id'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      actualSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_satang'],
      )!,
      payer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payer'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      isAutomatic: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_automatic'],
      )!,
    );
  }

  @override
  $ExpenseRecordsTable createAlias(String alias) {
    return $ExpenseRecordsTable(attachedDatabase, alias);
  }
}

class ExpenseRecordRow extends DataClass
    implements Insertable<ExpenseRecordRow> {
  final int id;
  final int monthlyPlanId;
  final int? expensePlanId;
  final String date;
  final String name;
  final String category;
  final int actualSatang;
  final String payer;
  final String? notes;
  final bool isAutomatic;
  const ExpenseRecordRow({
    required this.id,
    required this.monthlyPlanId,
    this.expensePlanId,
    required this.date,
    required this.name,
    required this.category,
    required this.actualSatang,
    required this.payer,
    this.notes,
    required this.isAutomatic,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['monthly_plan_id'] = Variable<int>(monthlyPlanId);
    if (!nullToAbsent || expensePlanId != null) {
      map['expense_plan_id'] = Variable<int>(expensePlanId);
    }
    map['date'] = Variable<String>(date);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['actual_satang'] = Variable<int>(actualSatang);
    map['payer'] = Variable<String>(payer);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_automatic'] = Variable<bool>(isAutomatic);
    return map;
  }

  ExpenseRecordsCompanion toCompanion(bool nullToAbsent) {
    return ExpenseRecordsCompanion(
      id: Value(id),
      monthlyPlanId: Value(monthlyPlanId),
      expensePlanId: expensePlanId == null && nullToAbsent
          ? const Value.absent()
          : Value(expensePlanId),
      date: Value(date),
      name: Value(name),
      category: Value(category),
      actualSatang: Value(actualSatang),
      payer: Value(payer),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      isAutomatic: Value(isAutomatic),
    );
  }

  factory ExpenseRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseRecordRow(
      id: serializer.fromJson<int>(json['id']),
      monthlyPlanId: serializer.fromJson<int>(json['monthlyPlanId']),
      expensePlanId: serializer.fromJson<int?>(json['expensePlanId']),
      date: serializer.fromJson<String>(json['date']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      actualSatang: serializer.fromJson<int>(json['actualSatang']),
      payer: serializer.fromJson<String>(json['payer']),
      notes: serializer.fromJson<String?>(json['notes']),
      isAutomatic: serializer.fromJson<bool>(json['isAutomatic']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monthlyPlanId': serializer.toJson<int>(monthlyPlanId),
      'expensePlanId': serializer.toJson<int?>(expensePlanId),
      'date': serializer.toJson<String>(date),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'actualSatang': serializer.toJson<int>(actualSatang),
      'payer': serializer.toJson<String>(payer),
      'notes': serializer.toJson<String?>(notes),
      'isAutomatic': serializer.toJson<bool>(isAutomatic),
    };
  }

  ExpenseRecordRow copyWith({
    int? id,
    int? monthlyPlanId,
    Value<int?> expensePlanId = const Value.absent(),
    String? date,
    String? name,
    String? category,
    int? actualSatang,
    String? payer,
    Value<String?> notes = const Value.absent(),
    bool? isAutomatic,
  }) => ExpenseRecordRow(
    id: id ?? this.id,
    monthlyPlanId: monthlyPlanId ?? this.monthlyPlanId,
    expensePlanId: expensePlanId.present
        ? expensePlanId.value
        : this.expensePlanId,
    date: date ?? this.date,
    name: name ?? this.name,
    category: category ?? this.category,
    actualSatang: actualSatang ?? this.actualSatang,
    payer: payer ?? this.payer,
    notes: notes.present ? notes.value : this.notes,
    isAutomatic: isAutomatic ?? this.isAutomatic,
  );
  ExpenseRecordRow copyWithCompanion(ExpenseRecordsCompanion data) {
    return ExpenseRecordRow(
      id: data.id.present ? data.id.value : this.id,
      monthlyPlanId: data.monthlyPlanId.present
          ? data.monthlyPlanId.value
          : this.monthlyPlanId,
      expensePlanId: data.expensePlanId.present
          ? data.expensePlanId.value
          : this.expensePlanId,
      date: data.date.present ? data.date.value : this.date,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      actualSatang: data.actualSatang.present
          ? data.actualSatang.value
          : this.actualSatang,
      payer: data.payer.present ? data.payer.value : this.payer,
      notes: data.notes.present ? data.notes.value : this.notes,
      isAutomatic: data.isAutomatic.present
          ? data.isAutomatic.value
          : this.isAutomatic,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseRecordRow(')
          ..write('id: $id, ')
          ..write('monthlyPlanId: $monthlyPlanId, ')
          ..write('expensePlanId: $expensePlanId, ')
          ..write('date: $date, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('actualSatang: $actualSatang, ')
          ..write('payer: $payer, ')
          ..write('notes: $notes, ')
          ..write('isAutomatic: $isAutomatic')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    monthlyPlanId,
    expensePlanId,
    date,
    name,
    category,
    actualSatang,
    payer,
    notes,
    isAutomatic,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseRecordRow &&
          other.id == this.id &&
          other.monthlyPlanId == this.monthlyPlanId &&
          other.expensePlanId == this.expensePlanId &&
          other.date == this.date &&
          other.name == this.name &&
          other.category == this.category &&
          other.actualSatang == this.actualSatang &&
          other.payer == this.payer &&
          other.notes == this.notes &&
          other.isAutomatic == this.isAutomatic);
}

class ExpenseRecordsCompanion extends UpdateCompanion<ExpenseRecordRow> {
  final Value<int> id;
  final Value<int> monthlyPlanId;
  final Value<int?> expensePlanId;
  final Value<String> date;
  final Value<String> name;
  final Value<String> category;
  final Value<int> actualSatang;
  final Value<String> payer;
  final Value<String?> notes;
  final Value<bool> isAutomatic;
  const ExpenseRecordsCompanion({
    this.id = const Value.absent(),
    this.monthlyPlanId = const Value.absent(),
    this.expensePlanId = const Value.absent(),
    this.date = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.actualSatang = const Value.absent(),
    this.payer = const Value.absent(),
    this.notes = const Value.absent(),
    this.isAutomatic = const Value.absent(),
  });
  ExpenseRecordsCompanion.insert({
    this.id = const Value.absent(),
    required int monthlyPlanId,
    this.expensePlanId = const Value.absent(),
    required String date,
    required String name,
    required String category,
    required int actualSatang,
    required String payer,
    this.notes = const Value.absent(),
    this.isAutomatic = const Value.absent(),
  }) : monthlyPlanId = Value(monthlyPlanId),
       date = Value(date),
       name = Value(name),
       category = Value(category),
       actualSatang = Value(actualSatang),
       payer = Value(payer);
  static Insertable<ExpenseRecordRow> custom({
    Expression<int>? id,
    Expression<int>? monthlyPlanId,
    Expression<int>? expensePlanId,
    Expression<String>? date,
    Expression<String>? name,
    Expression<String>? category,
    Expression<int>? actualSatang,
    Expression<String>? payer,
    Expression<String>? notes,
    Expression<bool>? isAutomatic,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthlyPlanId != null) 'monthly_plan_id': monthlyPlanId,
      if (expensePlanId != null) 'expense_plan_id': expensePlanId,
      if (date != null) 'date': date,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (actualSatang != null) 'actual_satang': actualSatang,
      if (payer != null) 'payer': payer,
      if (notes != null) 'notes': notes,
      if (isAutomatic != null) 'is_automatic': isAutomatic,
    });
  }

  ExpenseRecordsCompanion copyWith({
    Value<int>? id,
    Value<int>? monthlyPlanId,
    Value<int?>? expensePlanId,
    Value<String>? date,
    Value<String>? name,
    Value<String>? category,
    Value<int>? actualSatang,
    Value<String>? payer,
    Value<String?>? notes,
    Value<bool>? isAutomatic,
  }) {
    return ExpenseRecordsCompanion(
      id: id ?? this.id,
      monthlyPlanId: monthlyPlanId ?? this.monthlyPlanId,
      expensePlanId: expensePlanId ?? this.expensePlanId,
      date: date ?? this.date,
      name: name ?? this.name,
      category: category ?? this.category,
      actualSatang: actualSatang ?? this.actualSatang,
      payer: payer ?? this.payer,
      notes: notes ?? this.notes,
      isAutomatic: isAutomatic ?? this.isAutomatic,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monthlyPlanId.present) {
      map['monthly_plan_id'] = Variable<int>(monthlyPlanId.value);
    }
    if (expensePlanId.present) {
      map['expense_plan_id'] = Variable<int>(expensePlanId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (actualSatang.present) {
      map['actual_satang'] = Variable<int>(actualSatang.value);
    }
    if (payer.present) {
      map['payer'] = Variable<String>(payer.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isAutomatic.present) {
      map['is_automatic'] = Variable<bool>(isAutomatic.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseRecordsCompanion(')
          ..write('id: $id, ')
          ..write('monthlyPlanId: $monthlyPlanId, ')
          ..write('expensePlanId: $expensePlanId, ')
          ..write('date: $date, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('actualSatang: $actualSatang, ')
          ..write('payer: $payer, ')
          ..write('notes: $notes, ')
          ..write('isAutomatic: $isAutomatic')
          ..write(')'))
        .toString();
  }
}

class $FamilyModeChangesTable extends FamilyModeChanges
    with TableInfo<$FamilyModeChangesTable, FamilyModeChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FamilyModeChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _monthlyPlanIdMeta = const VerificationMeta(
    'monthlyPlanId',
  );
  @override
  late final GeneratedColumn<int> monthlyPlanId = GeneratedColumn<int>(
    'monthly_plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES monthly_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _effectiveFromMeta = const VerificationMeta(
    'effectiveFrom',
  );
  @override
  late final GeneratedColumn<String> effectiveFrom = GeneratedColumn<String>(
    'effective_from',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [monthlyPlanId, effectiveFrom, mode];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'family_mode_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<FamilyModeChangeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('monthly_plan_id')) {
      context.handle(
        _monthlyPlanIdMeta,
        monthlyPlanId.isAcceptableOrUnknown(
          data['monthly_plan_id']!,
          _monthlyPlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyPlanIdMeta);
    }
    if (data.containsKey('effective_from')) {
      context.handle(
        _effectiveFromMeta,
        effectiveFrom.isAcceptableOrUnknown(
          data['effective_from']!,
          _effectiveFromMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveFromMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {monthlyPlanId, effectiveFrom};
  @override
  FamilyModeChangeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FamilyModeChangeRow(
      monthlyPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_plan_id'],
      )!,
      effectiveFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_from'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
    );
  }

  @override
  $FamilyModeChangesTable createAlias(String alias) {
    return $FamilyModeChangesTable(attachedDatabase, alias);
  }
}

class FamilyModeChangeRow extends DataClass
    implements Insertable<FamilyModeChangeRow> {
  final int monthlyPlanId;
  final String effectiveFrom;
  final String mode;
  const FamilyModeChangeRow({
    required this.monthlyPlanId,
    required this.effectiveFrom,
    required this.mode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['monthly_plan_id'] = Variable<int>(monthlyPlanId);
    map['effective_from'] = Variable<String>(effectiveFrom);
    map['mode'] = Variable<String>(mode);
    return map;
  }

  FamilyModeChangesCompanion toCompanion(bool nullToAbsent) {
    return FamilyModeChangesCompanion(
      monthlyPlanId: Value(monthlyPlanId),
      effectiveFrom: Value(effectiveFrom),
      mode: Value(mode),
    );
  }

  factory FamilyModeChangeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FamilyModeChangeRow(
      monthlyPlanId: serializer.fromJson<int>(json['monthlyPlanId']),
      effectiveFrom: serializer.fromJson<String>(json['effectiveFrom']),
      mode: serializer.fromJson<String>(json['mode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'monthlyPlanId': serializer.toJson<int>(monthlyPlanId),
      'effectiveFrom': serializer.toJson<String>(effectiveFrom),
      'mode': serializer.toJson<String>(mode),
    };
  }

  FamilyModeChangeRow copyWith({
    int? monthlyPlanId,
    String? effectiveFrom,
    String? mode,
  }) => FamilyModeChangeRow(
    monthlyPlanId: monthlyPlanId ?? this.monthlyPlanId,
    effectiveFrom: effectiveFrom ?? this.effectiveFrom,
    mode: mode ?? this.mode,
  );
  FamilyModeChangeRow copyWithCompanion(FamilyModeChangesCompanion data) {
    return FamilyModeChangeRow(
      monthlyPlanId: data.monthlyPlanId.present
          ? data.monthlyPlanId.value
          : this.monthlyPlanId,
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
      mode: data.mode.present ? data.mode.value : this.mode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FamilyModeChangeRow(')
          ..write('monthlyPlanId: $monthlyPlanId, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('mode: $mode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(monthlyPlanId, effectiveFrom, mode);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FamilyModeChangeRow &&
          other.monthlyPlanId == this.monthlyPlanId &&
          other.effectiveFrom == this.effectiveFrom &&
          other.mode == this.mode);
}

class FamilyModeChangesCompanion extends UpdateCompanion<FamilyModeChangeRow> {
  final Value<int> monthlyPlanId;
  final Value<String> effectiveFrom;
  final Value<String> mode;
  final Value<int> rowid;
  const FamilyModeChangesCompanion({
    this.monthlyPlanId = const Value.absent(),
    this.effectiveFrom = const Value.absent(),
    this.mode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FamilyModeChangesCompanion.insert({
    required int monthlyPlanId,
    required String effectiveFrom,
    required String mode,
    this.rowid = const Value.absent(),
  }) : monthlyPlanId = Value(monthlyPlanId),
       effectiveFrom = Value(effectiveFrom),
       mode = Value(mode);
  static Insertable<FamilyModeChangeRow> custom({
    Expression<int>? monthlyPlanId,
    Expression<String>? effectiveFrom,
    Expression<String>? mode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (monthlyPlanId != null) 'monthly_plan_id': monthlyPlanId,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (mode != null) 'mode': mode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FamilyModeChangesCompanion copyWith({
    Value<int>? monthlyPlanId,
    Value<String>? effectiveFrom,
    Value<String>? mode,
    Value<int>? rowid,
  }) {
    return FamilyModeChangesCompanion(
      monthlyPlanId: monthlyPlanId ?? this.monthlyPlanId,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      mode: mode ?? this.mode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (monthlyPlanId.present) {
      map['monthly_plan_id'] = Variable<int>(monthlyPlanId.value);
    }
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<String>(effectiveFrom.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FamilyModeChangesCompanion(')
          ..write('monthlyPlanId: $monthlyPlanId, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('mode: $mode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FamilyPaymentsTable extends FamilyPayments
    with TableInfo<$FamilyPaymentsTable, FamilyPaymentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FamilyPaymentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _monthlyPlanIdMeta = const VerificationMeta(
    'monthlyPlanId',
  );
  @override
  late final GeneratedColumn<int> monthlyPlanId = GeneratedColumn<int>(
    'monthly_plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES monthly_plans (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountSatangMeta = const VerificationMeta(
    'amountSatang',
  );
  @override
  late final GeneratedColumn<int> amountSatang = GeneratedColumn<int>(
    'amount_satang',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    monthlyPlanId,
    date,
    amountSatang,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'family_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<FamilyPaymentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('monthly_plan_id')) {
      context.handle(
        _monthlyPlanIdMeta,
        monthlyPlanId.isAcceptableOrUnknown(
          data['monthly_plan_id']!,
          _monthlyPlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyPlanIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('amount_satang')) {
      context.handle(
        _amountSatangMeta,
        amountSatang.isAcceptableOrUnknown(
          data['amount_satang']!,
          _amountSatangMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountSatangMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FamilyPaymentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FamilyPaymentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monthlyPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_plan_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      amountSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_satang'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $FamilyPaymentsTable createAlias(String alias) {
    return $FamilyPaymentsTable(attachedDatabase, alias);
  }
}

class FamilyPaymentRow extends DataClass
    implements Insertable<FamilyPaymentRow> {
  final int id;
  final int monthlyPlanId;
  final String date;
  final int amountSatang;
  final String? notes;
  const FamilyPaymentRow({
    required this.id,
    required this.monthlyPlanId,
    required this.date,
    required this.amountSatang,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['monthly_plan_id'] = Variable<int>(monthlyPlanId);
    map['date'] = Variable<String>(date);
    map['amount_satang'] = Variable<int>(amountSatang);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  FamilyPaymentsCompanion toCompanion(bool nullToAbsent) {
    return FamilyPaymentsCompanion(
      id: Value(id),
      monthlyPlanId: Value(monthlyPlanId),
      date: Value(date),
      amountSatang: Value(amountSatang),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory FamilyPaymentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FamilyPaymentRow(
      id: serializer.fromJson<int>(json['id']),
      monthlyPlanId: serializer.fromJson<int>(json['monthlyPlanId']),
      date: serializer.fromJson<String>(json['date']),
      amountSatang: serializer.fromJson<int>(json['amountSatang']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monthlyPlanId': serializer.toJson<int>(monthlyPlanId),
      'date': serializer.toJson<String>(date),
      'amountSatang': serializer.toJson<int>(amountSatang),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  FamilyPaymentRow copyWith({
    int? id,
    int? monthlyPlanId,
    String? date,
    int? amountSatang,
    Value<String?> notes = const Value.absent(),
  }) => FamilyPaymentRow(
    id: id ?? this.id,
    monthlyPlanId: monthlyPlanId ?? this.monthlyPlanId,
    date: date ?? this.date,
    amountSatang: amountSatang ?? this.amountSatang,
    notes: notes.present ? notes.value : this.notes,
  );
  FamilyPaymentRow copyWithCompanion(FamilyPaymentsCompanion data) {
    return FamilyPaymentRow(
      id: data.id.present ? data.id.value : this.id,
      monthlyPlanId: data.monthlyPlanId.present
          ? data.monthlyPlanId.value
          : this.monthlyPlanId,
      date: data.date.present ? data.date.value : this.date,
      amountSatang: data.amountSatang.present
          ? data.amountSatang.value
          : this.amountSatang,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FamilyPaymentRow(')
          ..write('id: $id, ')
          ..write('monthlyPlanId: $monthlyPlanId, ')
          ..write('date: $date, ')
          ..write('amountSatang: $amountSatang, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, monthlyPlanId, date, amountSatang, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FamilyPaymentRow &&
          other.id == this.id &&
          other.monthlyPlanId == this.monthlyPlanId &&
          other.date == this.date &&
          other.amountSatang == this.amountSatang &&
          other.notes == this.notes);
}

class FamilyPaymentsCompanion extends UpdateCompanion<FamilyPaymentRow> {
  final Value<int> id;
  final Value<int> monthlyPlanId;
  final Value<String> date;
  final Value<int> amountSatang;
  final Value<String?> notes;
  const FamilyPaymentsCompanion({
    this.id = const Value.absent(),
    this.monthlyPlanId = const Value.absent(),
    this.date = const Value.absent(),
    this.amountSatang = const Value.absent(),
    this.notes = const Value.absent(),
  });
  FamilyPaymentsCompanion.insert({
    this.id = const Value.absent(),
    required int monthlyPlanId,
    required String date,
    required int amountSatang,
    this.notes = const Value.absent(),
  }) : monthlyPlanId = Value(monthlyPlanId),
       date = Value(date),
       amountSatang = Value(amountSatang);
  static Insertable<FamilyPaymentRow> custom({
    Expression<int>? id,
    Expression<int>? monthlyPlanId,
    Expression<String>? date,
    Expression<int>? amountSatang,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthlyPlanId != null) 'monthly_plan_id': monthlyPlanId,
      if (date != null) 'date': date,
      if (amountSatang != null) 'amount_satang': amountSatang,
      if (notes != null) 'notes': notes,
    });
  }

  FamilyPaymentsCompanion copyWith({
    Value<int>? id,
    Value<int>? monthlyPlanId,
    Value<String>? date,
    Value<int>? amountSatang,
    Value<String?>? notes,
  }) {
    return FamilyPaymentsCompanion(
      id: id ?? this.id,
      monthlyPlanId: monthlyPlanId ?? this.monthlyPlanId,
      date: date ?? this.date,
      amountSatang: amountSatang ?? this.amountSatang,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monthlyPlanId.present) {
      map['monthly_plan_id'] = Variable<int>(monthlyPlanId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (amountSatang.present) {
      map['amount_satang'] = Variable<int>(amountSatang.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FamilyPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('monthlyPlanId: $monthlyPlanId, ')
          ..write('date: $date, ')
          ..write('amountSatang: $amountSatang, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $MonthlyPlansTable monthlyPlans = $MonthlyPlansTable(this);
  late final $DayTypesTable dayTypes = $DayTypesTable(this);
  late final $CalendarDaysTable calendarDays = $CalendarDaysTable(this);
  late final $CalendarWeekdaysTable calendarWeekdays = $CalendarWeekdaysTable(
    this,
  );
  late final $IncomePlansTable incomePlans = $IncomePlansTable(this);
  late final $IncomePlanDayTypesTable incomePlanDayTypes =
      $IncomePlanDayTypesTable(this);
  late final $IncomeReceiptsTable incomeReceipts = $IncomeReceiptsTable(this);
  late final $ExpenseCategoriesTable expenseCategories =
      $ExpenseCategoriesTable(this);
  late final $ExpensePlansTable expensePlans = $ExpensePlansTable(this);
  late final $ExpensePlanVersionsTable expensePlanVersions =
      $ExpensePlanVersionsTable(this);
  late final $ExpensePlanRulesTable expensePlanRules = $ExpensePlanRulesTable(
    this,
  );
  late final $ExpenseRecordsTable expenseRecords = $ExpenseRecordsTable(this);
  late final $FamilyModeChangesTable familyModeChanges =
      $FamilyModeChangesTable(this);
  late final $FamilyPaymentsTable familyPayments = $FamilyPaymentsTable(this);
  late final AppSettingsDao appSettingsDao = AppSettingsDao(
    this as AppDatabase,
  );
  late final MonthlyPlanDao monthlyPlanDao = MonthlyPlanDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appSettings,
    monthlyPlans,
    dayTypes,
    calendarDays,
    calendarWeekdays,
    incomePlans,
    incomePlanDayTypes,
    incomeReceipts,
    expenseCategories,
    expensePlans,
    expensePlanVersions,
    expensePlanRules,
    expenseRecords,
    familyModeChanges,
    familyPayments,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'monthly_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('calendar_days', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'monthly_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('calendar_weekdays', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'monthly_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('income_plans', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'income_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('income_plan_day_types', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'monthly_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('expense_plans', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'expense_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('expense_plan_versions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'expense_plan_versions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('expense_plan_rules', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'expense_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('expense_records', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'monthly_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('family_mode_changes', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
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
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTable,
                    AppSettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;
typedef $$MonthlyPlansTableCreateCompanionBuilder =
    MonthlyPlansCompanion Function({
      Value<int> id,
      required int year,
      required int month,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> familyMode,
      Value<String> familyPayerName,
      Value<String?> notes,
    });
typedef $$MonthlyPlansTableUpdateCompanionBuilder =
    MonthlyPlansCompanion Function({
      Value<int> id,
      Value<int> year,
      Value<int> month,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> familyMode,
      Value<String> familyPayerName,
      Value<String?> notes,
    });

final class $$MonthlyPlansTableReferences
    extends BaseReferences<_$AppDatabase, $MonthlyPlansTable, MonthlyPlanRow> {
  $$MonthlyPlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CalendarDaysTable, List<CalendarDayRow>>
  _calendarDaysRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.calendarDays,
    aliasName: 'monthly_plans__id__calendar_days__monthly_plan_id',
  );

  $$CalendarDaysTableProcessedTableManager get calendarDaysRefs {
    final manager = $$CalendarDaysTableTableManager(
      $_db,
      $_db.calendarDays,
    ).filter((f) => f.monthlyPlanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_calendarDaysRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CalendarWeekdaysTable, List<CalendarWeekdayRow>>
  _calendarWeekdaysRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.calendarWeekdays,
    aliasName: 'monthly_plans__id__calendar_weekdays__monthly_plan_id',
  );

  $$CalendarWeekdaysTableProcessedTableManager get calendarWeekdaysRefs {
    final manager = $$CalendarWeekdaysTableTableManager(
      $_db,
      $_db.calendarWeekdays,
    ).filter((f) => f.monthlyPlanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _calendarWeekdaysRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IncomePlansTable, List<IncomePlanRow>>
  _incomePlansRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.incomePlans,
    aliasName: 'monthly_plans__id__income_plans__monthly_plan_id',
  );

  $$IncomePlansTableProcessedTableManager get incomePlansRefs {
    final manager = $$IncomePlansTableTableManager(
      $_db,
      $_db.incomePlans,
    ).filter((f) => f.monthlyPlanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_incomePlansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExpensePlansTable, List<ExpensePlanRow>>
  _expensePlansRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.expensePlans,
    aliasName: 'monthly_plans__id__expense_plans__monthly_plan_id',
  );

  $$ExpensePlansTableProcessedTableManager get expensePlansRefs {
    final manager = $$ExpensePlansTableTableManager(
      $_db,
      $_db.expensePlans,
    ).filter((f) => f.monthlyPlanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_expensePlansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExpenseRecordsTable, List<ExpenseRecordRow>>
  _expenseRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.expenseRecords,
    aliasName: 'monthly_plans__id__expense_records__monthly_plan_id',
  );

  $$ExpenseRecordsTableProcessedTableManager get expenseRecordsRefs {
    final manager = $$ExpenseRecordsTableTableManager(
      $_db,
      $_db.expenseRecords,
    ).filter((f) => f.monthlyPlanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_expenseRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FamilyModeChangesTable, List<FamilyModeChangeRow>>
  _familyModeChangesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.familyModeChanges,
        aliasName: 'monthly_plans__id__family_mode_changes__monthly_plan_id',
      );

  $$FamilyModeChangesTableProcessedTableManager get familyModeChangesRefs {
    final manager = $$FamilyModeChangesTableTableManager(
      $_db,
      $_db.familyModeChanges,
    ).filter((f) => f.monthlyPlanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _familyModeChangesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FamilyPaymentsTable, List<FamilyPaymentRow>>
  _familyPaymentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.familyPayments,
    aliasName: 'monthly_plans__id__family_payments__monthly_plan_id',
  );

  $$FamilyPaymentsTableProcessedTableManager get familyPaymentsRefs {
    final manager = $$FamilyPaymentsTableTableManager(
      $_db,
      $_db.familyPayments,
    ).filter((f) => f.monthlyPlanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_familyPaymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MonthlyPlansTableFilterComposer
    extends Composer<_$AppDatabase, $MonthlyPlansTable> {
  $$MonthlyPlansTableFilterComposer({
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

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyMode => $composableBuilder(
    column: $table.familyMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyPayerName => $composableBuilder(
    column: $table.familyPayerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> calendarDaysRefs(
    Expression<bool> Function($$CalendarDaysTableFilterComposer f) f,
  ) {
    final $$CalendarDaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.calendarDays,
      getReferencedColumn: (t) => t.monthlyPlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CalendarDaysTableFilterComposer(
            $db: $db,
            $table: $db.calendarDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> calendarWeekdaysRefs(
    Expression<bool> Function($$CalendarWeekdaysTableFilterComposer f) f,
  ) {
    final $$CalendarWeekdaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.calendarWeekdays,
      getReferencedColumn: (t) => t.monthlyPlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CalendarWeekdaysTableFilterComposer(
            $db: $db,
            $table: $db.calendarWeekdays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> incomePlansRefs(
    Expression<bool> Function($$IncomePlansTableFilterComposer f) f,
  ) {
    final $$IncomePlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.incomePlans,
      getReferencedColumn: (t) => t.monthlyPlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomePlansTableFilterComposer(
            $db: $db,
            $table: $db.incomePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> expensePlansRefs(
    Expression<bool> Function($$ExpensePlansTableFilterComposer f) f,
  ) {
    final $$ExpensePlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expensePlans,
      getReferencedColumn: (t) => t.monthlyPlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlansTableFilterComposer(
            $db: $db,
            $table: $db.expensePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> expenseRecordsRefs(
    Expression<bool> Function($$ExpenseRecordsTableFilterComposer f) f,
  ) {
    final $$ExpenseRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenseRecords,
      getReferencedColumn: (t) => t.monthlyPlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseRecordsTableFilterComposer(
            $db: $db,
            $table: $db.expenseRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> familyModeChangesRefs(
    Expression<bool> Function($$FamilyModeChangesTableFilterComposer f) f,
  ) {
    final $$FamilyModeChangesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.familyModeChanges,
      getReferencedColumn: (t) => t.monthlyPlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamilyModeChangesTableFilterComposer(
            $db: $db,
            $table: $db.familyModeChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> familyPaymentsRefs(
    Expression<bool> Function($$FamilyPaymentsTableFilterComposer f) f,
  ) {
    final $$FamilyPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.familyPayments,
      getReferencedColumn: (t) => t.monthlyPlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamilyPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.familyPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MonthlyPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthlyPlansTable> {
  $$MonthlyPlansTableOrderingComposer({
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

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyMode => $composableBuilder(
    column: $table.familyMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyPayerName => $composableBuilder(
    column: $table.familyPayerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MonthlyPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthlyPlansTable> {
  $$MonthlyPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get familyMode => $composableBuilder(
    column: $table.familyMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get familyPayerName => $composableBuilder(
    column: $table.familyPayerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  Expression<T> calendarDaysRefs<T extends Object>(
    Expression<T> Function($$CalendarDaysTableAnnotationComposer a) f,
  ) {
    final $$CalendarDaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.calendarDays,
      getReferencedColumn: (t) => t.monthlyPlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CalendarDaysTableAnnotationComposer(
            $db: $db,
            $table: $db.calendarDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> calendarWeekdaysRefs<T extends Object>(
    Expression<T> Function($$CalendarWeekdaysTableAnnotationComposer a) f,
  ) {
    final $$CalendarWeekdaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.calendarWeekdays,
      getReferencedColumn: (t) => t.monthlyPlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CalendarWeekdaysTableAnnotationComposer(
            $db: $db,
            $table: $db.calendarWeekdays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> incomePlansRefs<T extends Object>(
    Expression<T> Function($$IncomePlansTableAnnotationComposer a) f,
  ) {
    final $$IncomePlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.incomePlans,
      getReferencedColumn: (t) => t.monthlyPlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomePlansTableAnnotationComposer(
            $db: $db,
            $table: $db.incomePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> expensePlansRefs<T extends Object>(
    Expression<T> Function($$ExpensePlansTableAnnotationComposer a) f,
  ) {
    final $$ExpensePlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expensePlans,
      getReferencedColumn: (t) => t.monthlyPlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlansTableAnnotationComposer(
            $db: $db,
            $table: $db.expensePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> expenseRecordsRefs<T extends Object>(
    Expression<T> Function($$ExpenseRecordsTableAnnotationComposer a) f,
  ) {
    final $$ExpenseRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenseRecords,
      getReferencedColumn: (t) => t.monthlyPlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.expenseRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> familyModeChangesRefs<T extends Object>(
    Expression<T> Function($$FamilyModeChangesTableAnnotationComposer a) f,
  ) {
    final $$FamilyModeChangesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.familyModeChanges,
          getReferencedColumn: (t) => t.monthlyPlanId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FamilyModeChangesTableAnnotationComposer(
                $db: $db,
                $table: $db.familyModeChanges,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> familyPaymentsRefs<T extends Object>(
    Expression<T> Function($$FamilyPaymentsTableAnnotationComposer a) f,
  ) {
    final $$FamilyPaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.familyPayments,
      getReferencedColumn: (t) => t.monthlyPlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamilyPaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.familyPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MonthlyPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthlyPlansTable,
          MonthlyPlanRow,
          $$MonthlyPlansTableFilterComposer,
          $$MonthlyPlansTableOrderingComposer,
          $$MonthlyPlansTableAnnotationComposer,
          $$MonthlyPlansTableCreateCompanionBuilder,
          $$MonthlyPlansTableUpdateCompanionBuilder,
          (MonthlyPlanRow, $$MonthlyPlansTableReferences),
          MonthlyPlanRow,
          PrefetchHooks Function({
            bool calendarDaysRefs,
            bool calendarWeekdaysRefs,
            bool incomePlansRefs,
            bool expensePlansRefs,
            bool expenseRecordsRefs,
            bool familyModeChangesRefs,
            bool familyPaymentsRefs,
          })
        > {
  $$MonthlyPlansTableTableManager(_$AppDatabase db, $MonthlyPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthlyPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthlyPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MonthlyPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<int> month = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> familyMode = const Value.absent(),
                Value<String> familyPayerName = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => MonthlyPlansCompanion(
                id: id,
                year: year,
                month: month,
                createdAt: createdAt,
                updatedAt: updatedAt,
                familyMode: familyMode,
                familyPayerName: familyPayerName,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int year,
                required int month,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> familyMode = const Value.absent(),
                Value<String> familyPayerName = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => MonthlyPlansCompanion.insert(
                id: id,
                year: year,
                month: month,
                createdAt: createdAt,
                updatedAt: updatedAt,
                familyMode: familyMode,
                familyPayerName: familyPayerName,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MonthlyPlansTable, MonthlyPlanRow>(table),
                  $$MonthlyPlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                calendarDaysRefs = false,
                calendarWeekdaysRefs = false,
                incomePlansRefs = false,
                expensePlansRefs = false,
                expenseRecordsRefs = false,
                familyModeChangesRefs = false,
                familyPaymentsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (calendarDaysRefs) db.calendarDays,
                    if (calendarWeekdaysRefs) db.calendarWeekdays,
                    if (incomePlansRefs) db.incomePlans,
                    if (expensePlansRefs) db.expensePlans,
                    if (expenseRecordsRefs) db.expenseRecords,
                    if (familyModeChangesRefs) db.familyModeChanges,
                    if (familyPaymentsRefs) db.familyPayments,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (calendarDaysRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthlyPlanRow,
                          $MonthlyPlansTable,
                          CalendarDayRow,
                          $CalendarDaysTable
                        >(
                          currentTable: table,
                          referencedTable: $$MonthlyPlansTableReferences
                              ._calendarDaysRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MonthlyPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).calendarDaysRefs,
                          currentColumn: 'id',
                          referencedColumn: 'monthly_plan_id',
                          typedResults: items,
                        ),
                      if (calendarWeekdaysRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthlyPlanRow,
                          $MonthlyPlansTable,
                          CalendarWeekdayRow,
                          $CalendarWeekdaysTable
                        >(
                          currentTable: table,
                          referencedTable: $$MonthlyPlansTableReferences
                              ._calendarWeekdaysRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MonthlyPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).calendarWeekdaysRefs,
                          currentColumn: 'id',
                          referencedColumn: 'monthly_plan_id',
                          typedResults: items,
                        ),
                      if (incomePlansRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthlyPlanRow,
                          $MonthlyPlansTable,
                          IncomePlanRow,
                          $IncomePlansTable
                        >(
                          currentTable: table,
                          referencedTable: $$MonthlyPlansTableReferences
                              ._incomePlansRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MonthlyPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).incomePlansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'monthly_plan_id',
                          typedResults: items,
                        ),
                      if (expensePlansRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthlyPlanRow,
                          $MonthlyPlansTable,
                          ExpensePlanRow,
                          $ExpensePlansTable
                        >(
                          currentTable: table,
                          referencedTable: $$MonthlyPlansTableReferences
                              ._expensePlansRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MonthlyPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).expensePlansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'monthly_plan_id',
                          typedResults: items,
                        ),
                      if (expenseRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthlyPlanRow,
                          $MonthlyPlansTable,
                          ExpenseRecordRow,
                          $ExpenseRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MonthlyPlansTableReferences
                              ._expenseRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MonthlyPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).expenseRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'monthly_plan_id',
                          typedResults: items,
                        ),
                      if (familyModeChangesRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthlyPlanRow,
                          $MonthlyPlansTable,
                          FamilyModeChangeRow,
                          $FamilyModeChangesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MonthlyPlansTableReferences
                              ._familyModeChangesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MonthlyPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).familyModeChangesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'monthly_plan_id',
                          typedResults: items,
                        ),
                      if (familyPaymentsRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthlyPlanRow,
                          $MonthlyPlansTable,
                          FamilyPaymentRow,
                          $FamilyPaymentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MonthlyPlansTableReferences
                              ._familyPaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MonthlyPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).familyPaymentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'monthly_plan_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MonthlyPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthlyPlansTable,
      MonthlyPlanRow,
      $$MonthlyPlansTableFilterComposer,
      $$MonthlyPlansTableOrderingComposer,
      $$MonthlyPlansTableAnnotationComposer,
      $$MonthlyPlansTableCreateCompanionBuilder,
      $$MonthlyPlansTableUpdateCompanionBuilder,
      (MonthlyPlanRow, $$MonthlyPlansTableReferences),
      MonthlyPlanRow,
      PrefetchHooks Function({
        bool calendarDaysRefs,
        bool calendarWeekdaysRefs,
        bool incomePlansRefs,
        bool expensePlansRefs,
        bool expenseRecordsRefs,
        bool familyModeChangesRefs,
        bool familyPaymentsRefs,
      })
    >;
typedef $$DayTypesTableCreateCompanionBuilder = DayTypesCompanion Function({
  Value<int> id,
  required String code,
  required String name,
  Value<bool> isWorkDay,
  Value<bool> isSystem,
  Value<bool> isActive,
  Value<int> sortOrder,
});
typedef $$DayTypesTableUpdateCompanionBuilder = DayTypesCompanion Function({
  Value<int> id,
  Value<String> code,
  Value<String> name,
  Value<bool> isWorkDay,
  Value<bool> isSystem,
  Value<bool> isActive,
  Value<int> sortOrder,
});

final class $$DayTypesTableReferences
    extends BaseReferences<_$AppDatabase, $DayTypesTable, DayTypeRow> {
  $$DayTypesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CalendarDaysTable, List<CalendarDayRow>>
  _calendarDaysRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.calendarDays,
    aliasName: 'day_types__id__calendar_days__day_type_id',
  );

  $$CalendarDaysTableProcessedTableManager get calendarDaysRefs {
    final manager = $$CalendarDaysTableTableManager(
      $_db,
      $_db.calendarDays,
    ).filter((f) => f.dayTypeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_calendarDaysRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CalendarWeekdaysTable, List<CalendarWeekdayRow>>
  _calendarWeekdaysRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.calendarWeekdays,
    aliasName: 'day_types__id__calendar_weekdays__day_type_id',
  );

  $$CalendarWeekdaysTableProcessedTableManager get calendarWeekdaysRefs {
    final manager = $$CalendarWeekdaysTableTableManager(
      $_db,
      $_db.calendarWeekdays,
    ).filter((f) => f.dayTypeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _calendarWeekdaysRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IncomePlanDayTypesTable, List<IncomePlanDayType>>
  _incomePlanDayTypesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.incomePlanDayTypes,
        aliasName: 'day_types__id__income_plan_day_types__day_type_id',
      );

  $$IncomePlanDayTypesTableProcessedTableManager get incomePlanDayTypesRefs {
    final manager = $$IncomePlanDayTypesTableTableManager(
      $_db,
      $_db.incomePlanDayTypes,
    ).filter((f) => f.dayTypeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _incomePlanDayTypesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExpensePlanRulesTable, List<ExpenseRuleRow>>
  _expensePlanRulesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.expensePlanRules,
    aliasName: 'day_types__id__expense_plan_rules__day_type_id',
  );

  $$ExpensePlanRulesTableProcessedTableManager get expensePlanRulesRefs {
    final manager = $$ExpensePlanRulesTableTableManager(
      $_db,
      $_db.expensePlanRules,
    ).filter((f) => f.dayTypeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _expensePlanRulesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DayTypesTableFilterComposer
    extends Composer<_$AppDatabase, $DayTypesTable> {
  $$DayTypesTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isWorkDay => $composableBuilder(
    column: $table.isWorkDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> calendarDaysRefs(
    Expression<bool> Function($$CalendarDaysTableFilterComposer f) f,
  ) {
    final $$CalendarDaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.calendarDays,
      getReferencedColumn: (t) => t.dayTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CalendarDaysTableFilterComposer(
            $db: $db,
            $table: $db.calendarDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> calendarWeekdaysRefs(
    Expression<bool> Function($$CalendarWeekdaysTableFilterComposer f) f,
  ) {
    final $$CalendarWeekdaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.calendarWeekdays,
      getReferencedColumn: (t) => t.dayTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CalendarWeekdaysTableFilterComposer(
            $db: $db,
            $table: $db.calendarWeekdays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> incomePlanDayTypesRefs(
    Expression<bool> Function($$IncomePlanDayTypesTableFilterComposer f) f,
  ) {
    final $$IncomePlanDayTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.incomePlanDayTypes,
      getReferencedColumn: (t) => t.dayTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomePlanDayTypesTableFilterComposer(
            $db: $db,
            $table: $db.incomePlanDayTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> expensePlanRulesRefs(
    Expression<bool> Function($$ExpensePlanRulesTableFilterComposer f) f,
  ) {
    final $$ExpensePlanRulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expensePlanRules,
      getReferencedColumn: (t) => t.dayTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlanRulesTableFilterComposer(
            $db: $db,
            $table: $db.expensePlanRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DayTypesTableOrderingComposer
    extends Composer<_$AppDatabase, $DayTypesTable> {
  $$DayTypesTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isWorkDay => $composableBuilder(
    column: $table.isWorkDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DayTypesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayTypesTable> {
  $$DayTypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isWorkDay =>
      $composableBuilder(column: $table.isWorkDay, builder: (column) => column);

  GeneratedColumn<bool> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> calendarDaysRefs<T extends Object>(
    Expression<T> Function($$CalendarDaysTableAnnotationComposer a) f,
  ) {
    final $$CalendarDaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.calendarDays,
      getReferencedColumn: (t) => t.dayTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CalendarDaysTableAnnotationComposer(
            $db: $db,
            $table: $db.calendarDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> calendarWeekdaysRefs<T extends Object>(
    Expression<T> Function($$CalendarWeekdaysTableAnnotationComposer a) f,
  ) {
    final $$CalendarWeekdaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.calendarWeekdays,
      getReferencedColumn: (t) => t.dayTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CalendarWeekdaysTableAnnotationComposer(
            $db: $db,
            $table: $db.calendarWeekdays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> incomePlanDayTypesRefs<T extends Object>(
    Expression<T> Function($$IncomePlanDayTypesTableAnnotationComposer a) f,
  ) {
    final $$IncomePlanDayTypesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.incomePlanDayTypes,
          getReferencedColumn: (t) => t.dayTypeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$IncomePlanDayTypesTableAnnotationComposer(
                $db: $db,
                $table: $db.incomePlanDayTypes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> expensePlanRulesRefs<T extends Object>(
    Expression<T> Function($$ExpensePlanRulesTableAnnotationComposer a) f,
  ) {
    final $$ExpensePlanRulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expensePlanRules,
      getReferencedColumn: (t) => t.dayTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlanRulesTableAnnotationComposer(
            $db: $db,
            $table: $db.expensePlanRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DayTypesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayTypesTable,
          DayTypeRow,
          $$DayTypesTableFilterComposer,
          $$DayTypesTableOrderingComposer,
          $$DayTypesTableAnnotationComposer,
          $$DayTypesTableCreateCompanionBuilder,
          $$DayTypesTableUpdateCompanionBuilder,
          (DayTypeRow, $$DayTypesTableReferences),
          DayTypeRow,
          PrefetchHooks Function({
            bool calendarDaysRefs,
            bool calendarWeekdaysRefs,
            bool incomePlanDayTypesRefs,
            bool expensePlanRulesRefs,
          })
        > {
  $$DayTypesTableTableManager(_$AppDatabase db, $DayTypesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayTypesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayTypesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isWorkDay = const Value.absent(),
                Value<bool> isSystem = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => DayTypesCompanion(
                id: id,
                code: code,
                name: name,
                isWorkDay: isWorkDay,
                isSystem: isSystem,
                isActive: isActive,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String code,
                required String name,
                Value<bool> isWorkDay = const Value.absent(),
                Value<bool> isSystem = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => DayTypesCompanion.insert(
                id: id,
                code: code,
                name: name,
                isWorkDay: isWorkDay,
                isSystem: isSystem,
                isActive: isActive,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayTypesTable, DayTypeRow>(table),
                  $$DayTypesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                calendarDaysRefs = false,
                calendarWeekdaysRefs = false,
                incomePlanDayTypesRefs = false,
                expensePlanRulesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (calendarDaysRefs) db.calendarDays,
                    if (calendarWeekdaysRefs) db.calendarWeekdays,
                    if (incomePlanDayTypesRefs) db.incomePlanDayTypes,
                    if (expensePlanRulesRefs) db.expensePlanRules,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (calendarDaysRefs)
                        await $_getPrefetchedDataByColumns<
                          DayTypeRow,
                          $DayTypesTable,
                          CalendarDayRow,
                          $CalendarDaysTable
                        >(
                          currentTable: table,
                          referencedTable: $$DayTypesTableReferences
                              ._calendarDaysRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DayTypesTableReferences(
                                db,
                                table,
                                p0,
                              ).calendarDaysRefs,
                          currentColumn: 'id',
                          referencedColumn: 'day_type_id',
                          typedResults: items,
                        ),
                      if (calendarWeekdaysRefs)
                        await $_getPrefetchedDataByColumns<
                          DayTypeRow,
                          $DayTypesTable,
                          CalendarWeekdayRow,
                          $CalendarWeekdaysTable
                        >(
                          currentTable: table,
                          referencedTable: $$DayTypesTableReferences
                              ._calendarWeekdaysRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DayTypesTableReferences(
                                db,
                                table,
                                p0,
                              ).calendarWeekdaysRefs,
                          currentColumn: 'id',
                          referencedColumn: 'day_type_id',
                          typedResults: items,
                        ),
                      if (incomePlanDayTypesRefs)
                        await $_getPrefetchedDataByColumns<
                          DayTypeRow,
                          $DayTypesTable,
                          IncomePlanDayType,
                          $IncomePlanDayTypesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DayTypesTableReferences
                              ._incomePlanDayTypesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DayTypesTableReferences(
                                db,
                                table,
                                p0,
                              ).incomePlanDayTypesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'day_type_id',
                          typedResults: items,
                        ),
                      if (expensePlanRulesRefs)
                        await $_getPrefetchedDataByColumns<
                          DayTypeRow,
                          $DayTypesTable,
                          ExpenseRuleRow,
                          $ExpensePlanRulesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DayTypesTableReferences
                              ._expensePlanRulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DayTypesTableReferences(
                                db,
                                table,
                                p0,
                              ).expensePlanRulesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'day_type_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DayTypesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayTypesTable,
      DayTypeRow,
      $$DayTypesTableFilterComposer,
      $$DayTypesTableOrderingComposer,
      $$DayTypesTableAnnotationComposer,
      $$DayTypesTableCreateCompanionBuilder,
      $$DayTypesTableUpdateCompanionBuilder,
      (DayTypeRow, $$DayTypesTableReferences),
      DayTypeRow,
      PrefetchHooks Function({
        bool calendarDaysRefs,
        bool calendarWeekdaysRefs,
        bool incomePlanDayTypesRefs,
        bool expensePlanRulesRefs,
      })
    >;
typedef $$CalendarDaysTableCreateCompanionBuilder =
    CalendarDaysCompanion Function({
      required int monthlyPlanId,
      required String date,
      required int dayTypeId,
      Value<int> rowid,
    });
typedef $$CalendarDaysTableUpdateCompanionBuilder =
    CalendarDaysCompanion Function({
      Value<int> monthlyPlanId,
      Value<String> date,
      Value<int> dayTypeId,
      Value<int> rowid,
    });

final class $$CalendarDaysTableReferences
    extends BaseReferences<_$AppDatabase, $CalendarDaysTable, CalendarDayRow> {
  $$CalendarDaysTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MonthlyPlansTable _monthlyPlanIdTable(_$AppDatabase db) => db
      .monthlyPlans
      .createAlias('calendar_days__monthly_plan_id__monthly_plans__id');

  $$MonthlyPlansTableProcessedTableManager get monthlyPlanId {
    final $_column = $_itemColumn<int>('monthly_plan_id')!;

    final manager = $$MonthlyPlansTableTableManager(
      $_db,
      $_db.monthlyPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthlyPlanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DayTypesTable _dayTypeIdTable(_$AppDatabase db) =>
      db.dayTypes.createAlias('calendar_days__day_type_id__day_types__id');

  $$DayTypesTableProcessedTableManager get dayTypeId {
    final $_column = $_itemColumn<int>('day_type_id')!;

    final manager = $$DayTypesTableTableManager(
      $_db,
      $_db.dayTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dayTypeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CalendarDaysTableFilterComposer
    extends Composer<_$AppDatabase, $CalendarDaysTable> {
  $$CalendarDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  $$MonthlyPlansTableFilterComposer get monthlyPlanId {
    final $$MonthlyPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableFilterComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DayTypesTableFilterComposer get dayTypeId {
    final $$DayTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dayTypeId,
      referencedTable: $db.dayTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayTypesTableFilterComposer(
            $db: $db,
            $table: $db.dayTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CalendarDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $CalendarDaysTable> {
  $$CalendarDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  $$MonthlyPlansTableOrderingComposer get monthlyPlanId {
    final $$MonthlyPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableOrderingComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DayTypesTableOrderingComposer get dayTypeId {
    final $$DayTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dayTypeId,
      referencedTable: $db.dayTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayTypesTableOrderingComposer(
            $db: $db,
            $table: $db.dayTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CalendarDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $CalendarDaysTable> {
  $$CalendarDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  $$MonthlyPlansTableAnnotationComposer get monthlyPlanId {
    final $$MonthlyPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DayTypesTableAnnotationComposer get dayTypeId {
    final $$DayTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dayTypeId,
      referencedTable: $db.dayTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.dayTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CalendarDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CalendarDaysTable,
          CalendarDayRow,
          $$CalendarDaysTableFilterComposer,
          $$CalendarDaysTableOrderingComposer,
          $$CalendarDaysTableAnnotationComposer,
          $$CalendarDaysTableCreateCompanionBuilder,
          $$CalendarDaysTableUpdateCompanionBuilder,
          (CalendarDayRow, $$CalendarDaysTableReferences),
          CalendarDayRow,
          PrefetchHooks Function({bool monthlyPlanId, bool dayTypeId})
        > {
  $$CalendarDaysTableTableManager(_$AppDatabase db, $CalendarDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalendarDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalendarDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalendarDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> monthlyPlanId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> dayTypeId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalendarDaysCompanion(
                monthlyPlanId: monthlyPlanId,
                date: date,
                dayTypeId: dayTypeId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int monthlyPlanId,
                required String date,
                required int dayTypeId,
                Value<int> rowid = const Value.absent(),
              }) => CalendarDaysCompanion.insert(
                monthlyPlanId: monthlyPlanId,
                date: date,
                dayTypeId: dayTypeId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CalendarDaysTable, CalendarDayRow>(table),
                  $$CalendarDaysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({monthlyPlanId = false, dayTypeId = false}) {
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
                    if (monthlyPlanId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.monthlyPlanId,
                        referencedTable: $$CalendarDaysTableReferences
                            ._monthlyPlanIdTable(db),
                        referencedColumn: $$CalendarDaysTableReferences
                            ._monthlyPlanIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (dayTypeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.dayTypeId,
                        referencedTable: $$CalendarDaysTableReferences
                            ._dayTypeIdTable(db),
                        referencedColumn: $$CalendarDaysTableReferences
                            ._dayTypeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$CalendarDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CalendarDaysTable,
      CalendarDayRow,
      $$CalendarDaysTableFilterComposer,
      $$CalendarDaysTableOrderingComposer,
      $$CalendarDaysTableAnnotationComposer,
      $$CalendarDaysTableCreateCompanionBuilder,
      $$CalendarDaysTableUpdateCompanionBuilder,
      (CalendarDayRow, $$CalendarDaysTableReferences),
      CalendarDayRow,
      PrefetchHooks Function({bool monthlyPlanId, bool dayTypeId})
    >;
typedef $$CalendarWeekdaysTableCreateCompanionBuilder =
    CalendarWeekdaysCompanion Function({
      required int monthlyPlanId,
      required int weekday,
      required int dayTypeId,
      Value<int> rowid,
    });
typedef $$CalendarWeekdaysTableUpdateCompanionBuilder =
    CalendarWeekdaysCompanion Function({
      Value<int> monthlyPlanId,
      Value<int> weekday,
      Value<int> dayTypeId,
      Value<int> rowid,
    });

final class $$CalendarWeekdaysTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CalendarWeekdaysTable,
          CalendarWeekdayRow
        > {
  $$CalendarWeekdaysTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MonthlyPlansTable _monthlyPlanIdTable(_$AppDatabase db) => db
      .monthlyPlans
      .createAlias('calendar_weekdays__monthly_plan_id__monthly_plans__id');

  $$MonthlyPlansTableProcessedTableManager get monthlyPlanId {
    final $_column = $_itemColumn<int>('monthly_plan_id')!;

    final manager = $$MonthlyPlansTableTableManager(
      $_db,
      $_db.monthlyPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthlyPlanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DayTypesTable _dayTypeIdTable(_$AppDatabase db) =>
      db.dayTypes.createAlias('calendar_weekdays__day_type_id__day_types__id');

  $$DayTypesTableProcessedTableManager get dayTypeId {
    final $_column = $_itemColumn<int>('day_type_id')!;

    final manager = $$DayTypesTableTableManager(
      $_db,
      $_db.dayTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dayTypeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CalendarWeekdaysTableFilterComposer
    extends Composer<_$AppDatabase, $CalendarWeekdaysTable> {
  $$CalendarWeekdaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  $$MonthlyPlansTableFilterComposer get monthlyPlanId {
    final $$MonthlyPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableFilterComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DayTypesTableFilterComposer get dayTypeId {
    final $$DayTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dayTypeId,
      referencedTable: $db.dayTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayTypesTableFilterComposer(
            $db: $db,
            $table: $db.dayTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CalendarWeekdaysTableOrderingComposer
    extends Composer<_$AppDatabase, $CalendarWeekdaysTable> {
  $$CalendarWeekdaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  $$MonthlyPlansTableOrderingComposer get monthlyPlanId {
    final $$MonthlyPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableOrderingComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DayTypesTableOrderingComposer get dayTypeId {
    final $$DayTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dayTypeId,
      referencedTable: $db.dayTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayTypesTableOrderingComposer(
            $db: $db,
            $table: $db.dayTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CalendarWeekdaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $CalendarWeekdaysTable> {
  $$CalendarWeekdaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  $$MonthlyPlansTableAnnotationComposer get monthlyPlanId {
    final $$MonthlyPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DayTypesTableAnnotationComposer get dayTypeId {
    final $$DayTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dayTypeId,
      referencedTable: $db.dayTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.dayTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CalendarWeekdaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CalendarWeekdaysTable,
          CalendarWeekdayRow,
          $$CalendarWeekdaysTableFilterComposer,
          $$CalendarWeekdaysTableOrderingComposer,
          $$CalendarWeekdaysTableAnnotationComposer,
          $$CalendarWeekdaysTableCreateCompanionBuilder,
          $$CalendarWeekdaysTableUpdateCompanionBuilder,
          (CalendarWeekdayRow, $$CalendarWeekdaysTableReferences),
          CalendarWeekdayRow,
          PrefetchHooks Function({bool monthlyPlanId, bool dayTypeId})
        > {
  $$CalendarWeekdaysTableTableManager(
    _$AppDatabase db,
    $CalendarWeekdaysTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalendarWeekdaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalendarWeekdaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalendarWeekdaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> monthlyPlanId = const Value.absent(),
                Value<int> weekday = const Value.absent(),
                Value<int> dayTypeId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalendarWeekdaysCompanion(
                monthlyPlanId: monthlyPlanId,
                weekday: weekday,
                dayTypeId: dayTypeId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int monthlyPlanId,
                required int weekday,
                required int dayTypeId,
                Value<int> rowid = const Value.absent(),
              }) => CalendarWeekdaysCompanion.insert(
                monthlyPlanId: monthlyPlanId,
                weekday: weekday,
                dayTypeId: dayTypeId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CalendarWeekdaysTable, CalendarWeekdayRow>(
                    table,
                  ),
                  $$CalendarWeekdaysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({monthlyPlanId = false, dayTypeId = false}) {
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
                    if (monthlyPlanId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.monthlyPlanId,
                        referencedTable: $$CalendarWeekdaysTableReferences
                            ._monthlyPlanIdTable(db),
                        referencedColumn: $$CalendarWeekdaysTableReferences
                            ._monthlyPlanIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (dayTypeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.dayTypeId,
                        referencedTable: $$CalendarWeekdaysTableReferences
                            ._dayTypeIdTable(db),
                        referencedColumn: $$CalendarWeekdaysTableReferences
                            ._dayTypeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$CalendarWeekdaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CalendarWeekdaysTable,
      CalendarWeekdayRow,
      $$CalendarWeekdaysTableFilterComposer,
      $$CalendarWeekdaysTableOrderingComposer,
      $$CalendarWeekdaysTableAnnotationComposer,
      $$CalendarWeekdaysTableCreateCompanionBuilder,
      $$CalendarWeekdaysTableUpdateCompanionBuilder,
      (CalendarWeekdayRow, $$CalendarWeekdaysTableReferences),
      CalendarWeekdayRow,
      PrefetchHooks Function({bool monthlyPlanId, bool dayTypeId})
    >;
typedef $$IncomePlansTableCreateCompanionBuilder =
    IncomePlansCompanion Function({
      Value<int> id,
      required int monthlyPlanId,
      required String title,
      required String kind,
      required int amountSatang,
      Value<String?> dueDate,
      Value<bool> allWorkdays,
      Value<bool> isFamilySupport,
      Value<bool> isActive,
    });
typedef $$IncomePlansTableUpdateCompanionBuilder =
    IncomePlansCompanion Function({
      Value<int> id,
      Value<int> monthlyPlanId,
      Value<String> title,
      Value<String> kind,
      Value<int> amountSatang,
      Value<String?> dueDate,
      Value<bool> allWorkdays,
      Value<bool> isFamilySupport,
      Value<bool> isActive,
    });

final class $$IncomePlansTableReferences
    extends BaseReferences<_$AppDatabase, $IncomePlansTable, IncomePlanRow> {
  $$IncomePlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MonthlyPlansTable _monthlyPlanIdTable(_$AppDatabase db) => db
      .monthlyPlans
      .createAlias('income_plans__monthly_plan_id__monthly_plans__id');

  $$MonthlyPlansTableProcessedTableManager get monthlyPlanId {
    final $_column = $_itemColumn<int>('monthly_plan_id')!;

    final manager = $$MonthlyPlansTableTableManager(
      $_db,
      $_db.monthlyPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthlyPlanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$IncomePlanDayTypesTable, List<IncomePlanDayType>>
  _incomePlanDayTypesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.incomePlanDayTypes,
        aliasName: 'income_plans__id__income_plan_day_types__income_plan_id',
      );

  $$IncomePlanDayTypesTableProcessedTableManager get incomePlanDayTypesRefs {
    final manager = $$IncomePlanDayTypesTableTableManager(
      $_db,
      $_db.incomePlanDayTypes,
    ).filter((f) => f.incomePlanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _incomePlanDayTypesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IncomeReceiptsTable, List<IncomeReceiptRow>>
  _incomeReceiptsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.incomeReceipts,
    aliasName: 'income_plans__id__income_receipts__income_plan_id',
  );

  $$IncomeReceiptsTableProcessedTableManager get incomeReceiptsRefs {
    final manager = $$IncomeReceiptsTableTableManager(
      $_db,
      $_db.incomeReceipts,
    ).filter((f) => f.incomePlanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_incomeReceiptsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$IncomePlansTableFilterComposer
    extends Composer<_$AppDatabase, $IncomePlansTable> {
  $$IncomePlansTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allWorkdays => $composableBuilder(
    column: $table.allWorkdays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFamilySupport => $composableBuilder(
    column: $table.isFamilySupport,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  $$MonthlyPlansTableFilterComposer get monthlyPlanId {
    final $$MonthlyPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableFilterComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> incomePlanDayTypesRefs(
    Expression<bool> Function($$IncomePlanDayTypesTableFilterComposer f) f,
  ) {
    final $$IncomePlanDayTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.incomePlanDayTypes,
      getReferencedColumn: (t) => t.incomePlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomePlanDayTypesTableFilterComposer(
            $db: $db,
            $table: $db.incomePlanDayTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> incomeReceiptsRefs(
    Expression<bool> Function($$IncomeReceiptsTableFilterComposer f) f,
  ) {
    final $$IncomeReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.incomeReceipts,
      getReferencedColumn: (t) => t.incomePlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomeReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.incomeReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IncomePlansTableOrderingComposer
    extends Composer<_$AppDatabase, $IncomePlansTable> {
  $$IncomePlansTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allWorkdays => $composableBuilder(
    column: $table.allWorkdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFamilySupport => $composableBuilder(
    column: $table.isFamilySupport,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  $$MonthlyPlansTableOrderingComposer get monthlyPlanId {
    final $$MonthlyPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableOrderingComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncomePlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $IncomePlansTable> {
  $$IncomePlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<bool> get allWorkdays => $composableBuilder(
    column: $table.allWorkdays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFamilySupport => $composableBuilder(
    column: $table.isFamilySupport,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  $$MonthlyPlansTableAnnotationComposer get monthlyPlanId {
    final $$MonthlyPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> incomePlanDayTypesRefs<T extends Object>(
    Expression<T> Function($$IncomePlanDayTypesTableAnnotationComposer a) f,
  ) {
    final $$IncomePlanDayTypesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.incomePlanDayTypes,
          getReferencedColumn: (t) => t.incomePlanId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$IncomePlanDayTypesTableAnnotationComposer(
                $db: $db,
                $table: $db.incomePlanDayTypes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> incomeReceiptsRefs<T extends Object>(
    Expression<T> Function($$IncomeReceiptsTableAnnotationComposer a) f,
  ) {
    final $$IncomeReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.incomeReceipts,
      getReferencedColumn: (t) => t.incomePlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomeReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.incomeReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IncomePlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IncomePlansTable,
          IncomePlanRow,
          $$IncomePlansTableFilterComposer,
          $$IncomePlansTableOrderingComposer,
          $$IncomePlansTableAnnotationComposer,
          $$IncomePlansTableCreateCompanionBuilder,
          $$IncomePlansTableUpdateCompanionBuilder,
          (IncomePlanRow, $$IncomePlansTableReferences),
          IncomePlanRow,
          PrefetchHooks Function({
            bool monthlyPlanId,
            bool incomePlanDayTypesRefs,
            bool incomeReceiptsRefs,
          })
        > {
  $$IncomePlansTableTableManager(_$AppDatabase db, $IncomePlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IncomePlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IncomePlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IncomePlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> monthlyPlanId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> amountSatang = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<bool> allWorkdays = const Value.absent(),
                Value<bool> isFamilySupport = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
              }) => IncomePlansCompanion(
                id: id,
                monthlyPlanId: monthlyPlanId,
                title: title,
                kind: kind,
                amountSatang: amountSatang,
                dueDate: dueDate,
                allWorkdays: allWorkdays,
                isFamilySupport: isFamilySupport,
                isActive: isActive,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int monthlyPlanId,
                required String title,
                required String kind,
                required int amountSatang,
                Value<String?> dueDate = const Value.absent(),
                Value<bool> allWorkdays = const Value.absent(),
                Value<bool> isFamilySupport = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
              }) => IncomePlansCompanion.insert(
                id: id,
                monthlyPlanId: monthlyPlanId,
                title: title,
                kind: kind,
                amountSatang: amountSatang,
                dueDate: dueDate,
                allWorkdays: allWorkdays,
                isFamilySupport: isFamilySupport,
                isActive: isActive,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IncomePlansTable, IncomePlanRow>(table),
                  $$IncomePlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                monthlyPlanId = false,
                incomePlanDayTypesRefs = false,
                incomeReceiptsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (incomePlanDayTypesRefs) db.incomePlanDayTypes,
                    if (incomeReceiptsRefs) db.incomeReceipts,
                  ],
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
                        if (monthlyPlanId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.monthlyPlanId,
                            referencedTable: $$IncomePlansTableReferences
                                ._monthlyPlanIdTable(db),
                            referencedColumn: $$IncomePlansTableReferences
                                ._monthlyPlanIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (incomePlanDayTypesRefs)
                        await $_getPrefetchedDataByColumns<
                          IncomePlanRow,
                          $IncomePlansTable,
                          IncomePlanDayType,
                          $IncomePlanDayTypesTable
                        >(
                          currentTable: table,
                          referencedTable: $$IncomePlansTableReferences
                              ._incomePlanDayTypesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IncomePlansTableReferences(
                                db,
                                table,
                                p0,
                              ).incomePlanDayTypesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'income_plan_id',
                          typedResults: items,
                        ),
                      if (incomeReceiptsRefs)
                        await $_getPrefetchedDataByColumns<
                          IncomePlanRow,
                          $IncomePlansTable,
                          IncomeReceiptRow,
                          $IncomeReceiptsTable
                        >(
                          currentTable: table,
                          referencedTable: $$IncomePlansTableReferences
                              ._incomeReceiptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IncomePlansTableReferences(
                                db,
                                table,
                                p0,
                              ).incomeReceiptsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'income_plan_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$IncomePlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IncomePlansTable,
      IncomePlanRow,
      $$IncomePlansTableFilterComposer,
      $$IncomePlansTableOrderingComposer,
      $$IncomePlansTableAnnotationComposer,
      $$IncomePlansTableCreateCompanionBuilder,
      $$IncomePlansTableUpdateCompanionBuilder,
      (IncomePlanRow, $$IncomePlansTableReferences),
      IncomePlanRow,
      PrefetchHooks Function({
        bool monthlyPlanId,
        bool incomePlanDayTypesRefs,
        bool incomeReceiptsRefs,
      })
    >;
typedef $$IncomePlanDayTypesTableCreateCompanionBuilder =
    IncomePlanDayTypesCompanion Function({
      required int incomePlanId,
      required int dayTypeId,
      Value<int> rowid,
    });
typedef $$IncomePlanDayTypesTableUpdateCompanionBuilder =
    IncomePlanDayTypesCompanion Function({
      Value<int> incomePlanId,
      Value<int> dayTypeId,
      Value<int> rowid,
    });

final class $$IncomePlanDayTypesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $IncomePlanDayTypesTable,
          IncomePlanDayType
        > {
  $$IncomePlanDayTypesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $IncomePlansTable _incomePlanIdTable(_$AppDatabase db) => db
      .incomePlans
      .createAlias('income_plan_day_types__income_plan_id__income_plans__id');

  $$IncomePlansTableProcessedTableManager get incomePlanId {
    final $_column = $_itemColumn<int>('income_plan_id')!;

    final manager = $$IncomePlansTableTableManager(
      $_db,
      $_db.incomePlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_incomePlanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DayTypesTable _dayTypeIdTable(_$AppDatabase db) => db.dayTypes
      .createAlias('income_plan_day_types__day_type_id__day_types__id');

  $$DayTypesTableProcessedTableManager get dayTypeId {
    final $_column = $_itemColumn<int>('day_type_id')!;

    final manager = $$DayTypesTableTableManager(
      $_db,
      $_db.dayTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dayTypeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$IncomePlanDayTypesTableFilterComposer
    extends Composer<_$AppDatabase, $IncomePlanDayTypesTable> {
  $$IncomePlanDayTypesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$IncomePlansTableFilterComposer get incomePlanId {
    final $$IncomePlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incomePlanId,
      referencedTable: $db.incomePlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomePlansTableFilterComposer(
            $db: $db,
            $table: $db.incomePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DayTypesTableFilterComposer get dayTypeId {
    final $$DayTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dayTypeId,
      referencedTable: $db.dayTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayTypesTableFilterComposer(
            $db: $db,
            $table: $db.dayTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncomePlanDayTypesTableOrderingComposer
    extends Composer<_$AppDatabase, $IncomePlanDayTypesTable> {
  $$IncomePlanDayTypesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$IncomePlansTableOrderingComposer get incomePlanId {
    final $$IncomePlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incomePlanId,
      referencedTable: $db.incomePlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomePlansTableOrderingComposer(
            $db: $db,
            $table: $db.incomePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DayTypesTableOrderingComposer get dayTypeId {
    final $$DayTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dayTypeId,
      referencedTable: $db.dayTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayTypesTableOrderingComposer(
            $db: $db,
            $table: $db.dayTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncomePlanDayTypesTableAnnotationComposer
    extends Composer<_$AppDatabase, $IncomePlanDayTypesTable> {
  $$IncomePlanDayTypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$IncomePlansTableAnnotationComposer get incomePlanId {
    final $$IncomePlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incomePlanId,
      referencedTable: $db.incomePlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomePlansTableAnnotationComposer(
            $db: $db,
            $table: $db.incomePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DayTypesTableAnnotationComposer get dayTypeId {
    final $$DayTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dayTypeId,
      referencedTable: $db.dayTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.dayTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncomePlanDayTypesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IncomePlanDayTypesTable,
          IncomePlanDayType,
          $$IncomePlanDayTypesTableFilterComposer,
          $$IncomePlanDayTypesTableOrderingComposer,
          $$IncomePlanDayTypesTableAnnotationComposer,
          $$IncomePlanDayTypesTableCreateCompanionBuilder,
          $$IncomePlanDayTypesTableUpdateCompanionBuilder,
          (IncomePlanDayType, $$IncomePlanDayTypesTableReferences),
          IncomePlanDayType,
          PrefetchHooks Function({bool incomePlanId, bool dayTypeId})
        > {
  $$IncomePlanDayTypesTableTableManager(
    _$AppDatabase db,
    $IncomePlanDayTypesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IncomePlanDayTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IncomePlanDayTypesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IncomePlanDayTypesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> incomePlanId = const Value.absent(),
                Value<int> dayTypeId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IncomePlanDayTypesCompanion(
                incomePlanId: incomePlanId,
                dayTypeId: dayTypeId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int incomePlanId,
                required int dayTypeId,
                Value<int> rowid = const Value.absent(),
              }) => IncomePlanDayTypesCompanion.insert(
                incomePlanId: incomePlanId,
                dayTypeId: dayTypeId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IncomePlanDayTypesTable, IncomePlanDayType>(
                    table,
                  ),
                  $$IncomePlanDayTypesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({incomePlanId = false, dayTypeId = false}) {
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
                    if (incomePlanId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.incomePlanId,
                        referencedTable: $$IncomePlanDayTypesTableReferences
                            ._incomePlanIdTable(db),
                        referencedColumn: $$IncomePlanDayTypesTableReferences
                            ._incomePlanIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (dayTypeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.dayTypeId,
                        referencedTable: $$IncomePlanDayTypesTableReferences
                            ._dayTypeIdTable(db),
                        referencedColumn: $$IncomePlanDayTypesTableReferences
                            ._dayTypeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$IncomePlanDayTypesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IncomePlanDayTypesTable,
      IncomePlanDayType,
      $$IncomePlanDayTypesTableFilterComposer,
      $$IncomePlanDayTypesTableOrderingComposer,
      $$IncomePlanDayTypesTableAnnotationComposer,
      $$IncomePlanDayTypesTableCreateCompanionBuilder,
      $$IncomePlanDayTypesTableUpdateCompanionBuilder,
      (IncomePlanDayType, $$IncomePlanDayTypesTableReferences),
      IncomePlanDayType,
      PrefetchHooks Function({bool incomePlanId, bool dayTypeId})
    >;
typedef $$IncomeReceiptsTableCreateCompanionBuilder =
    IncomeReceiptsCompanion Function({
      Value<int> id,
      required int incomePlanId,
      required int amountSatang,
      required String receivedDate,
    });
typedef $$IncomeReceiptsTableUpdateCompanionBuilder =
    IncomeReceiptsCompanion Function({
      Value<int> id,
      Value<int> incomePlanId,
      Value<int> amountSatang,
      Value<String> receivedDate,
    });

final class $$IncomeReceiptsTableReferences
    extends
        BaseReferences<_$AppDatabase, $IncomeReceiptsTable, IncomeReceiptRow> {
  $$IncomeReceiptsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $IncomePlansTable _incomePlanIdTable(_$AppDatabase db) => db
      .incomePlans
      .createAlias('income_receipts__income_plan_id__income_plans__id');

  $$IncomePlansTableProcessedTableManager get incomePlanId {
    final $_column = $_itemColumn<int>('income_plan_id')!;

    final manager = $$IncomePlansTableTableManager(
      $_db,
      $_db.incomePlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_incomePlanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$IncomeReceiptsTableFilterComposer
    extends Composer<_$AppDatabase, $IncomeReceiptsTable> {
  $$IncomeReceiptsTableFilterComposer({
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

  ColumnFilters<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receivedDate => $composableBuilder(
    column: $table.receivedDate,
    builder: (column) => ColumnFilters(column),
  );

  $$IncomePlansTableFilterComposer get incomePlanId {
    final $$IncomePlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incomePlanId,
      referencedTable: $db.incomePlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomePlansTableFilterComposer(
            $db: $db,
            $table: $db.incomePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncomeReceiptsTableOrderingComposer
    extends Composer<_$AppDatabase, $IncomeReceiptsTable> {
  $$IncomeReceiptsTableOrderingComposer({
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

  ColumnOrderings<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receivedDate => $composableBuilder(
    column: $table.receivedDate,
    builder: (column) => ColumnOrderings(column),
  );

  $$IncomePlansTableOrderingComposer get incomePlanId {
    final $$IncomePlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incomePlanId,
      referencedTable: $db.incomePlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomePlansTableOrderingComposer(
            $db: $db,
            $table: $db.incomePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncomeReceiptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $IncomeReceiptsTable> {
  $$IncomeReceiptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get receivedDate => $composableBuilder(
    column: $table.receivedDate,
    builder: (column) => column,
  );

  $$IncomePlansTableAnnotationComposer get incomePlanId {
    final $$IncomePlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incomePlanId,
      referencedTable: $db.incomePlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomePlansTableAnnotationComposer(
            $db: $db,
            $table: $db.incomePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncomeReceiptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IncomeReceiptsTable,
          IncomeReceiptRow,
          $$IncomeReceiptsTableFilterComposer,
          $$IncomeReceiptsTableOrderingComposer,
          $$IncomeReceiptsTableAnnotationComposer,
          $$IncomeReceiptsTableCreateCompanionBuilder,
          $$IncomeReceiptsTableUpdateCompanionBuilder,
          (IncomeReceiptRow, $$IncomeReceiptsTableReferences),
          IncomeReceiptRow,
          PrefetchHooks Function({bool incomePlanId})
        > {
  $$IncomeReceiptsTableTableManager(
    _$AppDatabase db,
    $IncomeReceiptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IncomeReceiptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IncomeReceiptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IncomeReceiptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> incomePlanId = const Value.absent(),
                Value<int> amountSatang = const Value.absent(),
                Value<String> receivedDate = const Value.absent(),
              }) => IncomeReceiptsCompanion(
                id: id,
                incomePlanId: incomePlanId,
                amountSatang: amountSatang,
                receivedDate: receivedDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int incomePlanId,
                required int amountSatang,
                required String receivedDate,
              }) => IncomeReceiptsCompanion.insert(
                id: id,
                incomePlanId: incomePlanId,
                amountSatang: amountSatang,
                receivedDate: receivedDate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IncomeReceiptsTable, IncomeReceiptRow>(table),
                  $$IncomeReceiptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({incomePlanId = false}) {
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
                    if (incomePlanId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.incomePlanId,
                        referencedTable: $$IncomeReceiptsTableReferences
                            ._incomePlanIdTable(db),
                        referencedColumn: $$IncomeReceiptsTableReferences
                            ._incomePlanIdTable(db)
                            .id,
                      ) as T;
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

typedef $$IncomeReceiptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IncomeReceiptsTable,
      IncomeReceiptRow,
      $$IncomeReceiptsTableFilterComposer,
      $$IncomeReceiptsTableOrderingComposer,
      $$IncomeReceiptsTableAnnotationComposer,
      $$IncomeReceiptsTableCreateCompanionBuilder,
      $$IncomeReceiptsTableUpdateCompanionBuilder,
      (IncomeReceiptRow, $$IncomeReceiptsTableReferences),
      IncomeReceiptRow,
      PrefetchHooks Function({bool incomePlanId})
    >;
typedef $$ExpenseCategoriesTableCreateCompanionBuilder =
    ExpenseCategoriesCompanion Function({Value<int> id, required String name});
typedef $$ExpenseCategoriesTableUpdateCompanionBuilder =
    ExpenseCategoriesCompanion Function({Value<int> id, Value<String> name});

final class $$ExpenseCategoriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExpenseCategoriesTable,
          ExpenseCategoryRow
        > {
  $$ExpenseCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ExpensePlansTable, List<ExpensePlanRow>>
  _expensePlansRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.expensePlans,
    aliasName: 'expense_categories__id__expense_plans__category_id',
  );

  $$ExpensePlansTableProcessedTableManager get expensePlansRefs {
    final manager = $$ExpensePlansTableTableManager(
      $_db,
      $_db.expensePlans,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_expensePlansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExpenseCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableFilterComposer({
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

  Expression<bool> expensePlansRefs(
    Expression<bool> Function($$ExpensePlansTableFilterComposer f) f,
  ) {
    final $$ExpensePlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expensePlans,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlansTableFilterComposer(
            $db: $db,
            $table: $db.expensePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExpenseCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableOrderingComposer({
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
}

class $$ExpenseCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableAnnotationComposer({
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

  Expression<T> expensePlansRefs<T extends Object>(
    Expression<T> Function($$ExpensePlansTableAnnotationComposer a) f,
  ) {
    final $$ExpensePlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expensePlans,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlansTableAnnotationComposer(
            $db: $db,
            $table: $db.expensePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExpenseCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpenseCategoriesTable,
          ExpenseCategoryRow,
          $$ExpenseCategoriesTableFilterComposer,
          $$ExpenseCategoriesTableOrderingComposer,
          $$ExpenseCategoriesTableAnnotationComposer,
          $$ExpenseCategoriesTableCreateCompanionBuilder,
          $$ExpenseCategoriesTableUpdateCompanionBuilder,
          (ExpenseCategoryRow, $$ExpenseCategoriesTableReferences),
          ExpenseCategoryRow,
          PrefetchHooks Function({bool expensePlansRefs})
        > {
  $$ExpenseCategoriesTableTableManager(
    _$AppDatabase db,
    $ExpenseCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenseCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) => ExpenseCategoriesCompanion(id: id, name: name),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
          }) => ExpenseCategoriesCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpenseCategoriesTable, ExpenseCategoryRow>(
                    table,
                  ),
                  $$ExpenseCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({expensePlansRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (expensePlansRefs) db.expensePlans],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (expensePlansRefs)
                    await $_getPrefetchedDataByColumns<
                      ExpenseCategoryRow,
                      $ExpenseCategoriesTable,
                      ExpensePlanRow,
                      $ExpensePlansTable
                    >(
                      currentTable: table,
                      referencedTable: $$ExpenseCategoriesTableReferences
                          ._expensePlansRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ExpenseCategoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).expensePlansRefs,
                      currentColumn: 'id',
                      referencedColumn: 'category_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ExpenseCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpenseCategoriesTable,
      ExpenseCategoryRow,
      $$ExpenseCategoriesTableFilterComposer,
      $$ExpenseCategoriesTableOrderingComposer,
      $$ExpenseCategoriesTableAnnotationComposer,
      $$ExpenseCategoriesTableCreateCompanionBuilder,
      $$ExpenseCategoriesTableUpdateCompanionBuilder,
      (ExpenseCategoryRow, $$ExpenseCategoriesTableReferences),
      ExpenseCategoryRow,
      PrefetchHooks Function({bool expensePlansRefs})
    >;
typedef $$ExpensePlansTableCreateCompanionBuilder =
    ExpensePlansCompanion Function({
      Value<int> id,
      required int monthlyPlanId,
      required int categoryId,
      required String name,
    });
typedef $$ExpensePlansTableUpdateCompanionBuilder =
    ExpensePlansCompanion Function({
      Value<int> id,
      Value<int> monthlyPlanId,
      Value<int> categoryId,
      Value<String> name,
    });

final class $$ExpensePlansTableReferences
    extends BaseReferences<_$AppDatabase, $ExpensePlansTable, ExpensePlanRow> {
  $$ExpensePlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MonthlyPlansTable _monthlyPlanIdTable(_$AppDatabase db) => db
      .monthlyPlans
      .createAlias('expense_plans__monthly_plan_id__monthly_plans__id');

  $$MonthlyPlansTableProcessedTableManager get monthlyPlanId {
    final $_column = $_itemColumn<int>('monthly_plan_id')!;

    final manager = $$MonthlyPlansTableTableManager(
      $_db,
      $_db.monthlyPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthlyPlanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExpenseCategoriesTable _categoryIdTable(_$AppDatabase db) => db
      .expenseCategories
      .createAlias('expense_plans__category_id__expense_categories__id');

  $$ExpenseCategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$ExpenseCategoriesTableTableManager(
      $_db,
      $_db.expenseCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ExpensePlanVersionsTable, List<ExpenseVersionRow>>
  _expensePlanVersionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.expensePlanVersions,
        aliasName: 'expense_plans__id__expense_plan_versions__expense_plan_id',
      );

  $$ExpensePlanVersionsTableProcessedTableManager get expensePlanVersionsRefs {
    final manager = $$ExpensePlanVersionsTableTableManager(
      $_db,
      $_db.expensePlanVersions,
    ).filter((f) => f.expensePlanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _expensePlanVersionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExpenseRecordsTable, List<ExpenseRecordRow>>
  _expenseRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.expenseRecords,
    aliasName: 'expense_plans__id__expense_records__expense_plan_id',
  );

  $$ExpenseRecordsTableProcessedTableManager get expenseRecordsRefs {
    final manager = $$ExpenseRecordsTableTableManager(
      $_db,
      $_db.expenseRecords,
    ).filter((f) => f.expensePlanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_expenseRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExpensePlansTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensePlansTable> {
  $$ExpensePlansTableFilterComposer({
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

  $$MonthlyPlansTableFilterComposer get monthlyPlanId {
    final $$MonthlyPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableFilterComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseCategoriesTableFilterComposer get categoryId {
    final $$ExpenseCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> expensePlanVersionsRefs(
    Expression<bool> Function($$ExpensePlanVersionsTableFilterComposer f) f,
  ) {
    final $$ExpensePlanVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expensePlanVersions,
      getReferencedColumn: (t) => t.expensePlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlanVersionsTableFilterComposer(
            $db: $db,
            $table: $db.expensePlanVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> expenseRecordsRefs(
    Expression<bool> Function($$ExpenseRecordsTableFilterComposer f) f,
  ) {
    final $$ExpenseRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenseRecords,
      getReferencedColumn: (t) => t.expensePlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseRecordsTableFilterComposer(
            $db: $db,
            $table: $db.expenseRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExpensePlansTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensePlansTable> {
  $$ExpensePlansTableOrderingComposer({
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

  $$MonthlyPlansTableOrderingComposer get monthlyPlanId {
    final $$MonthlyPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableOrderingComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseCategoriesTableOrderingComposer get categoryId {
    final $$ExpenseCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensePlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensePlansTable> {
  $$ExpensePlansTableAnnotationComposer({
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

  $$MonthlyPlansTableAnnotationComposer get monthlyPlanId {
    final $$MonthlyPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseCategoriesTableAnnotationComposer get categoryId {
    final $$ExpenseCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.expenseCategories,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> expensePlanVersionsRefs<T extends Object>(
    Expression<T> Function($$ExpensePlanVersionsTableAnnotationComposer a) f,
  ) {
    final $$ExpensePlanVersionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.expensePlanVersions,
          getReferencedColumn: (t) => t.expensePlanId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpensePlanVersionsTableAnnotationComposer(
                $db: $db,
                $table: $db.expensePlanVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> expenseRecordsRefs<T extends Object>(
    Expression<T> Function($$ExpenseRecordsTableAnnotationComposer a) f,
  ) {
    final $$ExpenseRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenseRecords,
      getReferencedColumn: (t) => t.expensePlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.expenseRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExpensePlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensePlansTable,
          ExpensePlanRow,
          $$ExpensePlansTableFilterComposer,
          $$ExpensePlansTableOrderingComposer,
          $$ExpensePlansTableAnnotationComposer,
          $$ExpensePlansTableCreateCompanionBuilder,
          $$ExpensePlansTableUpdateCompanionBuilder,
          (ExpensePlanRow, $$ExpensePlansTableReferences),
          ExpensePlanRow,
          PrefetchHooks Function({
            bool monthlyPlanId,
            bool categoryId,
            bool expensePlanVersionsRefs,
            bool expenseRecordsRefs,
          })
        > {
  $$ExpensePlansTableTableManager(_$AppDatabase db, $ExpensePlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensePlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensePlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensePlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> monthlyPlanId = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<String> name = const Value.absent(),
              }) => ExpensePlansCompanion(
                id: id,
                monthlyPlanId: monthlyPlanId,
                categoryId: categoryId,
                name: name,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int monthlyPlanId,
                required int categoryId,
                required String name,
              }) => ExpensePlansCompanion.insert(
                id: id,
                monthlyPlanId: monthlyPlanId,
                categoryId: categoryId,
                name: name,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpensePlansTable, ExpensePlanRow>(table),
                  $$ExpensePlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                monthlyPlanId = false,
                categoryId = false,
                expensePlanVersionsRefs = false,
                expenseRecordsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (expensePlanVersionsRefs) db.expensePlanVersions,
                    if (expenseRecordsRefs) db.expenseRecords,
                  ],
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
                        if (monthlyPlanId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.monthlyPlanId,
                            referencedTable: $$ExpensePlansTableReferences
                                ._monthlyPlanIdTable(db),
                            referencedColumn: $$ExpensePlansTableReferences
                                ._monthlyPlanIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$ExpensePlansTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$ExpensePlansTableReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (expensePlanVersionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ExpensePlanRow,
                          $ExpensePlansTable,
                          ExpenseVersionRow,
                          $ExpensePlanVersionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExpensePlansTableReferences
                              ._expensePlanVersionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExpensePlansTableReferences(
                                db,
                                table,
                                p0,
                              ).expensePlanVersionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'expense_plan_id',
                          typedResults: items,
                        ),
                      if (expenseRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          ExpensePlanRow,
                          $ExpensePlansTable,
                          ExpenseRecordRow,
                          $ExpenseRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExpensePlansTableReferences
                              ._expenseRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExpensePlansTableReferences(
                                db,
                                table,
                                p0,
                              ).expenseRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'expense_plan_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExpensePlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensePlansTable,
      ExpensePlanRow,
      $$ExpensePlansTableFilterComposer,
      $$ExpensePlansTableOrderingComposer,
      $$ExpensePlansTableAnnotationComposer,
      $$ExpensePlansTableCreateCompanionBuilder,
      $$ExpensePlansTableUpdateCompanionBuilder,
      (ExpensePlanRow, $$ExpensePlansTableReferences),
      ExpensePlanRow,
      PrefetchHooks Function({
        bool monthlyPlanId,
        bool categoryId,
        bool expensePlanVersionsRefs,
        bool expenseRecordsRefs,
      })
    >;
typedef $$ExpensePlanVersionsTableCreateCompanionBuilder =
    ExpensePlanVersionsCompanion Function({
      Value<int> id,
      required int expensePlanId,
      required String effectiveFrom,
      required bool isActive,
      Value<String?> kind,
      Value<String?> startsOn,
      Value<String?> endsOn,
      Value<int?> weekdaysMask,
      Value<int?> defaultSatang,
      Value<String?> defaultPayer,
    });
typedef $$ExpensePlanVersionsTableUpdateCompanionBuilder =
    ExpensePlanVersionsCompanion Function({
      Value<int> id,
      Value<int> expensePlanId,
      Value<String> effectiveFrom,
      Value<bool> isActive,
      Value<String?> kind,
      Value<String?> startsOn,
      Value<String?> endsOn,
      Value<int?> weekdaysMask,
      Value<int?> defaultSatang,
      Value<String?> defaultPayer,
    });

final class $$ExpensePlanVersionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExpensePlanVersionsTable,
          ExpenseVersionRow
        > {
  $$ExpensePlanVersionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExpensePlansTable _expensePlanIdTable(_$AppDatabase db) => db
      .expensePlans
      .createAlias('expense_plan_versions__expense_plan_id__expense_plans__id');

  $$ExpensePlansTableProcessedTableManager get expensePlanId {
    final $_column = $_itemColumn<int>('expense_plan_id')!;

    final manager = $$ExpensePlansTableTableManager(
      $_db,
      $_db.expensePlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_expensePlanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ExpensePlanRulesTable, List<ExpenseRuleRow>>
  _expensePlanRulesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.expensePlanRules,
    aliasName: 'expense_plan_versions__id__expense_plan_rules__version_id',
  );

  $$ExpensePlanRulesTableProcessedTableManager get expensePlanRulesRefs {
    final manager = $$ExpensePlanRulesTableTableManager(
      $_db,
      $_db.expensePlanRules,
    ).filter((f) => f.versionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _expensePlanRulesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExpensePlanVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensePlanVersionsTable> {
  $$ExpensePlanVersionsTableFilterComposer({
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

  ColumnFilters<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultSatang => $composableBuilder(
    column: $table.defaultSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultPayer => $composableBuilder(
    column: $table.defaultPayer,
    builder: (column) => ColumnFilters(column),
  );

  $$ExpensePlansTableFilterComposer get expensePlanId {
    final $$ExpensePlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.expensePlanId,
      referencedTable: $db.expensePlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlansTableFilterComposer(
            $db: $db,
            $table: $db.expensePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> expensePlanRulesRefs(
    Expression<bool> Function($$ExpensePlanRulesTableFilterComposer f) f,
  ) {
    final $$ExpensePlanRulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expensePlanRules,
      getReferencedColumn: (t) => t.versionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlanRulesTableFilterComposer(
            $db: $db,
            $table: $db.expensePlanRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExpensePlanVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensePlanVersionsTable> {
  $$ExpensePlanVersionsTableOrderingComposer({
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

  ColumnOrderings<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultSatang => $composableBuilder(
    column: $table.defaultSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultPayer => $composableBuilder(
    column: $table.defaultPayer,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExpensePlansTableOrderingComposer get expensePlanId {
    final $$ExpensePlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.expensePlanId,
      referencedTable: $db.expensePlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlansTableOrderingComposer(
            $db: $db,
            $table: $db.expensePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensePlanVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensePlanVersionsTable> {
  $$ExpensePlanVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get startsOn =>
      $composableBuilder(column: $table.startsOn, builder: (column) => column);

  GeneratedColumn<String> get endsOn =>
      $composableBuilder(column: $table.endsOn, builder: (column) => column);

  GeneratedColumn<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultSatang => $composableBuilder(
    column: $table.defaultSatang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultPayer => $composableBuilder(
    column: $table.defaultPayer,
    builder: (column) => column,
  );

  $$ExpensePlansTableAnnotationComposer get expensePlanId {
    final $$ExpensePlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.expensePlanId,
      referencedTable: $db.expensePlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlansTableAnnotationComposer(
            $db: $db,
            $table: $db.expensePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> expensePlanRulesRefs<T extends Object>(
    Expression<T> Function($$ExpensePlanRulesTableAnnotationComposer a) f,
  ) {
    final $$ExpensePlanRulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expensePlanRules,
      getReferencedColumn: (t) => t.versionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlanRulesTableAnnotationComposer(
            $db: $db,
            $table: $db.expensePlanRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExpensePlanVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensePlanVersionsTable,
          ExpenseVersionRow,
          $$ExpensePlanVersionsTableFilterComposer,
          $$ExpensePlanVersionsTableOrderingComposer,
          $$ExpensePlanVersionsTableAnnotationComposer,
          $$ExpensePlanVersionsTableCreateCompanionBuilder,
          $$ExpensePlanVersionsTableUpdateCompanionBuilder,
          (ExpenseVersionRow, $$ExpensePlanVersionsTableReferences),
          ExpenseVersionRow,
          PrefetchHooks Function({
            bool expensePlanId,
            bool expensePlanRulesRefs,
          })
        > {
  $$ExpensePlanVersionsTableTableManager(
    _$AppDatabase db,
    $ExpensePlanVersionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensePlanVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensePlanVersionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ExpensePlanVersionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> expensePlanId = const Value.absent(),
                Value<String> effectiveFrom = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String?> startsOn = const Value.absent(),
                Value<String?> endsOn = const Value.absent(),
                Value<int?> weekdaysMask = const Value.absent(),
                Value<int?> defaultSatang = const Value.absent(),
                Value<String?> defaultPayer = const Value.absent(),
              }) => ExpensePlanVersionsCompanion(
                id: id,
                expensePlanId: expensePlanId,
                effectiveFrom: effectiveFrom,
                isActive: isActive,
                kind: kind,
                startsOn: startsOn,
                endsOn: endsOn,
                weekdaysMask: weekdaysMask,
                defaultSatang: defaultSatang,
                defaultPayer: defaultPayer,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int expensePlanId,
                required String effectiveFrom,
                required bool isActive,
                Value<String?> kind = const Value.absent(),
                Value<String?> startsOn = const Value.absent(),
                Value<String?> endsOn = const Value.absent(),
                Value<int?> weekdaysMask = const Value.absent(),
                Value<int?> defaultSatang = const Value.absent(),
                Value<String?> defaultPayer = const Value.absent(),
              }) => ExpensePlanVersionsCompanion.insert(
                id: id,
                expensePlanId: expensePlanId,
                effectiveFrom: effectiveFrom,
                isActive: isActive,
                kind: kind,
                startsOn: startsOn,
                endsOn: endsOn,
                weekdaysMask: weekdaysMask,
                defaultSatang: defaultSatang,
                defaultPayer: defaultPayer,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpensePlanVersionsTable, ExpenseVersionRow>(
                    table,
                  ),
                  $$ExpensePlanVersionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({expensePlanId = false, expensePlanRulesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (expensePlanRulesRefs) db.expensePlanRules,
                  ],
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
                        if (expensePlanId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.expensePlanId,
                            referencedTable:
                                $$ExpensePlanVersionsTableReferences
                                    ._expensePlanIdTable(db),
                            referencedColumn:
                                $$ExpensePlanVersionsTableReferences
                                    ._expensePlanIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (expensePlanRulesRefs)
                        await $_getPrefetchedDataByColumns<
                          ExpenseVersionRow,
                          $ExpensePlanVersionsTable,
                          ExpenseRuleRow,
                          $ExpensePlanRulesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExpensePlanVersionsTableReferences
                              ._expensePlanRulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExpensePlanVersionsTableReferences(
                                db,
                                table,
                                p0,
                              ).expensePlanRulesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'version_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExpensePlanVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensePlanVersionsTable,
      ExpenseVersionRow,
      $$ExpensePlanVersionsTableFilterComposer,
      $$ExpensePlanVersionsTableOrderingComposer,
      $$ExpensePlanVersionsTableAnnotationComposer,
      $$ExpensePlanVersionsTableCreateCompanionBuilder,
      $$ExpensePlanVersionsTableUpdateCompanionBuilder,
      (ExpenseVersionRow, $$ExpensePlanVersionsTableReferences),
      ExpenseVersionRow,
      PrefetchHooks Function({bool expensePlanId, bool expensePlanRulesRefs})
    >;
typedef $$ExpensePlanRulesTableCreateCompanionBuilder =
    ExpensePlanRulesCompanion Function({
      required int versionId,
      required int dayTypeId,
      required int amountSatang,
      required String payer,
      Value<int> rowid,
    });
typedef $$ExpensePlanRulesTableUpdateCompanionBuilder =
    ExpensePlanRulesCompanion Function({
      Value<int> versionId,
      Value<int> dayTypeId,
      Value<int> amountSatang,
      Value<String> payer,
      Value<int> rowid,
    });

final class $$ExpensePlanRulesTableReferences
    extends
        BaseReferences<_$AppDatabase, $ExpensePlanRulesTable, ExpenseRuleRow> {
  $$ExpensePlanRulesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExpensePlanVersionsTable _versionIdTable(_$AppDatabase db) => db
      .expensePlanVersions
      .createAlias('expense_plan_rules__version_id__expense_plan_versions__id');

  $$ExpensePlanVersionsTableProcessedTableManager get versionId {
    final $_column = $_itemColumn<int>('version_id')!;

    final manager = $$ExpensePlanVersionsTableTableManager(
      $_db,
      $_db.expensePlanVersions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_versionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DayTypesTable _dayTypeIdTable(_$AppDatabase db) =>
      db.dayTypes.createAlias('expense_plan_rules__day_type_id__day_types__id');

  $$DayTypesTableProcessedTableManager get dayTypeId {
    final $_column = $_itemColumn<int>('day_type_id')!;

    final manager = $$DayTypesTableTableManager(
      $_db,
      $_db.dayTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dayTypeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExpensePlanRulesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensePlanRulesTable> {
  $$ExpensePlanRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payer => $composableBuilder(
    column: $table.payer,
    builder: (column) => ColumnFilters(column),
  );

  $$ExpensePlanVersionsTableFilterComposer get versionId {
    final $$ExpensePlanVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.versionId,
      referencedTable: $db.expensePlanVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlanVersionsTableFilterComposer(
            $db: $db,
            $table: $db.expensePlanVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DayTypesTableFilterComposer get dayTypeId {
    final $$DayTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dayTypeId,
      referencedTable: $db.dayTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayTypesTableFilterComposer(
            $db: $db,
            $table: $db.dayTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensePlanRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensePlanRulesTable> {
  $$ExpensePlanRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payer => $composableBuilder(
    column: $table.payer,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExpensePlanVersionsTableOrderingComposer get versionId {
    final $$ExpensePlanVersionsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.versionId,
          referencedTable: $db.expensePlanVersions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpensePlanVersionsTableOrderingComposer(
                $db: $db,
                $table: $db.expensePlanVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$DayTypesTableOrderingComposer get dayTypeId {
    final $$DayTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dayTypeId,
      referencedTable: $db.dayTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayTypesTableOrderingComposer(
            $db: $db,
            $table: $db.dayTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensePlanRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensePlanRulesTable> {
  $$ExpensePlanRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payer =>
      $composableBuilder(column: $table.payer, builder: (column) => column);

  $$ExpensePlanVersionsTableAnnotationComposer get versionId {
    final $$ExpensePlanVersionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.versionId,
          referencedTable: $db.expensePlanVersions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpensePlanVersionsTableAnnotationComposer(
                $db: $db,
                $table: $db.expensePlanVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$DayTypesTableAnnotationComposer get dayTypeId {
    final $$DayTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dayTypeId,
      referencedTable: $db.dayTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.dayTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensePlanRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensePlanRulesTable,
          ExpenseRuleRow,
          $$ExpensePlanRulesTableFilterComposer,
          $$ExpensePlanRulesTableOrderingComposer,
          $$ExpensePlanRulesTableAnnotationComposer,
          $$ExpensePlanRulesTableCreateCompanionBuilder,
          $$ExpensePlanRulesTableUpdateCompanionBuilder,
          (ExpenseRuleRow, $$ExpensePlanRulesTableReferences),
          ExpenseRuleRow,
          PrefetchHooks Function({bool versionId, bool dayTypeId})
        > {
  $$ExpensePlanRulesTableTableManager(
    _$AppDatabase db,
    $ExpensePlanRulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensePlanRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensePlanRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensePlanRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> versionId = const Value.absent(),
                Value<int> dayTypeId = const Value.absent(),
                Value<int> amountSatang = const Value.absent(),
                Value<String> payer = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensePlanRulesCompanion(
                versionId: versionId,
                dayTypeId: dayTypeId,
                amountSatang: amountSatang,
                payer: payer,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int versionId,
                required int dayTypeId,
                required int amountSatang,
                required String payer,
                Value<int> rowid = const Value.absent(),
              }) => ExpensePlanRulesCompanion.insert(
                versionId: versionId,
                dayTypeId: dayTypeId,
                amountSatang: amountSatang,
                payer: payer,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpensePlanRulesTable, ExpenseRuleRow>(table),
                  $$ExpensePlanRulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({versionId = false, dayTypeId = false}) {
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
                    if (versionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.versionId,
                        referencedTable: $$ExpensePlanRulesTableReferences
                            ._versionIdTable(db),
                        referencedColumn: $$ExpensePlanRulesTableReferences
                            ._versionIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (dayTypeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.dayTypeId,
                        referencedTable: $$ExpensePlanRulesTableReferences
                            ._dayTypeIdTable(db),
                        referencedColumn: $$ExpensePlanRulesTableReferences
                            ._dayTypeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$ExpensePlanRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensePlanRulesTable,
      ExpenseRuleRow,
      $$ExpensePlanRulesTableFilterComposer,
      $$ExpensePlanRulesTableOrderingComposer,
      $$ExpensePlanRulesTableAnnotationComposer,
      $$ExpensePlanRulesTableCreateCompanionBuilder,
      $$ExpensePlanRulesTableUpdateCompanionBuilder,
      (ExpenseRuleRow, $$ExpensePlanRulesTableReferences),
      ExpenseRuleRow,
      PrefetchHooks Function({bool versionId, bool dayTypeId})
    >;
typedef $$ExpenseRecordsTableCreateCompanionBuilder =
    ExpenseRecordsCompanion Function({
      Value<int> id,
      required int monthlyPlanId,
      Value<int?> expensePlanId,
      required String date,
      required String name,
      required String category,
      required int actualSatang,
      required String payer,
      Value<String?> notes,
      Value<bool> isAutomatic,
    });
typedef $$ExpenseRecordsTableUpdateCompanionBuilder =
    ExpenseRecordsCompanion Function({
      Value<int> id,
      Value<int> monthlyPlanId,
      Value<int?> expensePlanId,
      Value<String> date,
      Value<String> name,
      Value<String> category,
      Value<int> actualSatang,
      Value<String> payer,
      Value<String?> notes,
      Value<bool> isAutomatic,
    });

final class $$ExpenseRecordsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ExpenseRecordsTable, ExpenseRecordRow> {
  $$ExpenseRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MonthlyPlansTable _monthlyPlanIdTable(_$AppDatabase db) => db
      .monthlyPlans
      .createAlias('expense_records__monthly_plan_id__monthly_plans__id');

  $$MonthlyPlansTableProcessedTableManager get monthlyPlanId {
    final $_column = $_itemColumn<int>('monthly_plan_id')!;

    final manager = $$MonthlyPlansTableTableManager(
      $_db,
      $_db.monthlyPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthlyPlanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExpensePlansTable _expensePlanIdTable(_$AppDatabase db) => db
      .expensePlans
      .createAlias('expense_records__expense_plan_id__expense_plans__id');

  $$ExpensePlansTableProcessedTableManager? get expensePlanId {
    final $_column = $_itemColumn<int>('expense_plan_id');
    if ($_column == null) return null;
    final manager = $$ExpensePlansTableTableManager(
      $_db,
      $_db.expensePlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_expensePlanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExpenseRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ExpenseRecordsTable> {
  $$ExpenseRecordsTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualSatang => $composableBuilder(
    column: $table.actualSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payer => $composableBuilder(
    column: $table.payer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAutomatic => $composableBuilder(
    column: $table.isAutomatic,
    builder: (column) => ColumnFilters(column),
  );

  $$MonthlyPlansTableFilterComposer get monthlyPlanId {
    final $$MonthlyPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableFilterComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpensePlansTableFilterComposer get expensePlanId {
    final $$ExpensePlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.expensePlanId,
      referencedTable: $db.expensePlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlansTableFilterComposer(
            $db: $db,
            $table: $db.expensePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpenseRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpenseRecordsTable> {
  $$ExpenseRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualSatang => $composableBuilder(
    column: $table.actualSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payer => $composableBuilder(
    column: $table.payer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAutomatic => $composableBuilder(
    column: $table.isAutomatic,
    builder: (column) => ColumnOrderings(column),
  );

  $$MonthlyPlansTableOrderingComposer get monthlyPlanId {
    final $$MonthlyPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableOrderingComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpensePlansTableOrderingComposer get expensePlanId {
    final $$ExpensePlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.expensePlanId,
      referencedTable: $db.expensePlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlansTableOrderingComposer(
            $db: $db,
            $table: $db.expensePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpenseRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpenseRecordsTable> {
  $$ExpenseRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get actualSatang => $composableBuilder(
    column: $table.actualSatang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payer =>
      $composableBuilder(column: $table.payer, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isAutomatic => $composableBuilder(
    column: $table.isAutomatic,
    builder: (column) => column,
  );

  $$MonthlyPlansTableAnnotationComposer get monthlyPlanId {
    final $$MonthlyPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpensePlansTableAnnotationComposer get expensePlanId {
    final $$ExpensePlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.expensePlanId,
      referencedTable: $db.expensePlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensePlansTableAnnotationComposer(
            $db: $db,
            $table: $db.expensePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpenseRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpenseRecordsTable,
          ExpenseRecordRow,
          $$ExpenseRecordsTableFilterComposer,
          $$ExpenseRecordsTableOrderingComposer,
          $$ExpenseRecordsTableAnnotationComposer,
          $$ExpenseRecordsTableCreateCompanionBuilder,
          $$ExpenseRecordsTableUpdateCompanionBuilder,
          (ExpenseRecordRow, $$ExpenseRecordsTableReferences),
          ExpenseRecordRow,
          PrefetchHooks Function({bool monthlyPlanId, bool expensePlanId})
        > {
  $$ExpenseRecordsTableTableManager(
    _$AppDatabase db,
    $ExpenseRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenseRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> monthlyPlanId = const Value.absent(),
                Value<int?> expensePlanId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> actualSatang = const Value.absent(),
                Value<String> payer = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isAutomatic = const Value.absent(),
              }) => ExpenseRecordsCompanion(
                id: id,
                monthlyPlanId: monthlyPlanId,
                expensePlanId: expensePlanId,
                date: date,
                name: name,
                category: category,
                actualSatang: actualSatang,
                payer: payer,
                notes: notes,
                isAutomatic: isAutomatic,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int monthlyPlanId,
                Value<int?> expensePlanId = const Value.absent(),
                required String date,
                required String name,
                required String category,
                required int actualSatang,
                required String payer,
                Value<String?> notes = const Value.absent(),
                Value<bool> isAutomatic = const Value.absent(),
              }) => ExpenseRecordsCompanion.insert(
                id: id,
                monthlyPlanId: monthlyPlanId,
                expensePlanId: expensePlanId,
                date: date,
                name: name,
                category: category,
                actualSatang: actualSatang,
                payer: payer,
                notes: notes,
                isAutomatic: isAutomatic,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpenseRecordsTable, ExpenseRecordRow>(table),
                  $$ExpenseRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({monthlyPlanId = false, expensePlanId = false}) {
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
                        if (monthlyPlanId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.monthlyPlanId,
                            referencedTable: $$ExpenseRecordsTableReferences
                                ._monthlyPlanIdTable(db),
                            referencedColumn: $$ExpenseRecordsTableReferences
                                ._monthlyPlanIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (expensePlanId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.expensePlanId,
                            referencedTable: $$ExpenseRecordsTableReferences
                                ._expensePlanIdTable(db),
                            referencedColumn: $$ExpenseRecordsTableReferences
                                ._expensePlanIdTable(db)
                                .id,
                          ) as T;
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

typedef $$ExpenseRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpenseRecordsTable,
      ExpenseRecordRow,
      $$ExpenseRecordsTableFilterComposer,
      $$ExpenseRecordsTableOrderingComposer,
      $$ExpenseRecordsTableAnnotationComposer,
      $$ExpenseRecordsTableCreateCompanionBuilder,
      $$ExpenseRecordsTableUpdateCompanionBuilder,
      (ExpenseRecordRow, $$ExpenseRecordsTableReferences),
      ExpenseRecordRow,
      PrefetchHooks Function({bool monthlyPlanId, bool expensePlanId})
    >;
typedef $$FamilyModeChangesTableCreateCompanionBuilder =
    FamilyModeChangesCompanion Function({
      required int monthlyPlanId,
      required String effectiveFrom,
      required String mode,
      Value<int> rowid,
    });
typedef $$FamilyModeChangesTableUpdateCompanionBuilder =
    FamilyModeChangesCompanion Function({
      Value<int> monthlyPlanId,
      Value<String> effectiveFrom,
      Value<String> mode,
      Value<int> rowid,
    });

final class $$FamilyModeChangesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FamilyModeChangesTable,
          FamilyModeChangeRow
        > {
  $$FamilyModeChangesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MonthlyPlansTable _monthlyPlanIdTable(_$AppDatabase db) => db
      .monthlyPlans
      .createAlias('family_mode_changes__monthly_plan_id__monthly_plans__id');

  $$MonthlyPlansTableProcessedTableManager get monthlyPlanId {
    final $_column = $_itemColumn<int>('monthly_plan_id')!;

    final manager = $$MonthlyPlansTableTableManager(
      $_db,
      $_db.monthlyPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthlyPlanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FamilyModeChangesTableFilterComposer
    extends Composer<_$AppDatabase, $FamilyModeChangesTable> {
  $$FamilyModeChangesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  $$MonthlyPlansTableFilterComposer get monthlyPlanId {
    final $$MonthlyPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableFilterComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FamilyModeChangesTableOrderingComposer
    extends Composer<_$AppDatabase, $FamilyModeChangesTable> {
  $$FamilyModeChangesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  $$MonthlyPlansTableOrderingComposer get monthlyPlanId {
    final $$MonthlyPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableOrderingComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FamilyModeChangesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FamilyModeChangesTable> {
  $$FamilyModeChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  $$MonthlyPlansTableAnnotationComposer get monthlyPlanId {
    final $$MonthlyPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FamilyModeChangesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FamilyModeChangesTable,
          FamilyModeChangeRow,
          $$FamilyModeChangesTableFilterComposer,
          $$FamilyModeChangesTableOrderingComposer,
          $$FamilyModeChangesTableAnnotationComposer,
          $$FamilyModeChangesTableCreateCompanionBuilder,
          $$FamilyModeChangesTableUpdateCompanionBuilder,
          (FamilyModeChangeRow, $$FamilyModeChangesTableReferences),
          FamilyModeChangeRow,
          PrefetchHooks Function({bool monthlyPlanId})
        > {
  $$FamilyModeChangesTableTableManager(
    _$AppDatabase db,
    $FamilyModeChangesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FamilyModeChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FamilyModeChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FamilyModeChangesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> monthlyPlanId = const Value.absent(),
                Value<String> effectiveFrom = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamilyModeChangesCompanion(
                monthlyPlanId: monthlyPlanId,
                effectiveFrom: effectiveFrom,
                mode: mode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int monthlyPlanId,
                required String effectiveFrom,
                required String mode,
                Value<int> rowid = const Value.absent(),
              }) => FamilyModeChangesCompanion.insert(
                monthlyPlanId: monthlyPlanId,
                effectiveFrom: effectiveFrom,
                mode: mode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FamilyModeChangesTable, FamilyModeChangeRow>(
                    table,
                  ),
                  $$FamilyModeChangesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({monthlyPlanId = false}) {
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
                    if (monthlyPlanId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.monthlyPlanId,
                        referencedTable: $$FamilyModeChangesTableReferences
                            ._monthlyPlanIdTable(db),
                        referencedColumn: $$FamilyModeChangesTableReferences
                            ._monthlyPlanIdTable(db)
                            .id,
                      ) as T;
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

typedef $$FamilyModeChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FamilyModeChangesTable,
      FamilyModeChangeRow,
      $$FamilyModeChangesTableFilterComposer,
      $$FamilyModeChangesTableOrderingComposer,
      $$FamilyModeChangesTableAnnotationComposer,
      $$FamilyModeChangesTableCreateCompanionBuilder,
      $$FamilyModeChangesTableUpdateCompanionBuilder,
      (FamilyModeChangeRow, $$FamilyModeChangesTableReferences),
      FamilyModeChangeRow,
      PrefetchHooks Function({bool monthlyPlanId})
    >;
typedef $$FamilyPaymentsTableCreateCompanionBuilder =
    FamilyPaymentsCompanion Function({
      Value<int> id,
      required int monthlyPlanId,
      required String date,
      required int amountSatang,
      Value<String?> notes,
    });
typedef $$FamilyPaymentsTableUpdateCompanionBuilder =
    FamilyPaymentsCompanion Function({
      Value<int> id,
      Value<int> monthlyPlanId,
      Value<String> date,
      Value<int> amountSatang,
      Value<String?> notes,
    });

final class $$FamilyPaymentsTableReferences
    extends
        BaseReferences<_$AppDatabase, $FamilyPaymentsTable, FamilyPaymentRow> {
  $$FamilyPaymentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MonthlyPlansTable _monthlyPlanIdTable(_$AppDatabase db) => db
      .monthlyPlans
      .createAlias('family_payments__monthly_plan_id__monthly_plans__id');

  $$MonthlyPlansTableProcessedTableManager get monthlyPlanId {
    final $_column = $_itemColumn<int>('monthly_plan_id')!;

    final manager = $$MonthlyPlansTableTableManager(
      $_db,
      $_db.monthlyPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthlyPlanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FamilyPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $FamilyPaymentsTable> {
  $$FamilyPaymentsTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$MonthlyPlansTableFilterComposer get monthlyPlanId {
    final $$MonthlyPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableFilterComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FamilyPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $FamilyPaymentsTable> {
  $$FamilyPaymentsTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$MonthlyPlansTableOrderingComposer get monthlyPlanId {
    final $$MonthlyPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableOrderingComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FamilyPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FamilyPaymentsTable> {
  $$FamilyPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$MonthlyPlansTableAnnotationComposer get monthlyPlanId {
    final $$MonthlyPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthlyPlanId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FamilyPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FamilyPaymentsTable,
          FamilyPaymentRow,
          $$FamilyPaymentsTableFilterComposer,
          $$FamilyPaymentsTableOrderingComposer,
          $$FamilyPaymentsTableAnnotationComposer,
          $$FamilyPaymentsTableCreateCompanionBuilder,
          $$FamilyPaymentsTableUpdateCompanionBuilder,
          (FamilyPaymentRow, $$FamilyPaymentsTableReferences),
          FamilyPaymentRow,
          PrefetchHooks Function({bool monthlyPlanId})
        > {
  $$FamilyPaymentsTableTableManager(
    _$AppDatabase db,
    $FamilyPaymentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FamilyPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FamilyPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FamilyPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> monthlyPlanId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> amountSatang = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => FamilyPaymentsCompanion(
                id: id,
                monthlyPlanId: monthlyPlanId,
                date: date,
                amountSatang: amountSatang,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int monthlyPlanId,
                required String date,
                required int amountSatang,
                Value<String?> notes = const Value.absent(),
              }) => FamilyPaymentsCompanion.insert(
                id: id,
                monthlyPlanId: monthlyPlanId,
                date: date,
                amountSatang: amountSatang,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FamilyPaymentsTable, FamilyPaymentRow>(table),
                  $$FamilyPaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({monthlyPlanId = false}) {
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
                    if (monthlyPlanId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.monthlyPlanId,
                        referencedTable: $$FamilyPaymentsTableReferences
                            ._monthlyPlanIdTable(db),
                        referencedColumn: $$FamilyPaymentsTableReferences
                            ._monthlyPlanIdTable(db)
                            .id,
                      ) as T;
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

typedef $$FamilyPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FamilyPaymentsTable,
      FamilyPaymentRow,
      $$FamilyPaymentsTableFilterComposer,
      $$FamilyPaymentsTableOrderingComposer,
      $$FamilyPaymentsTableAnnotationComposer,
      $$FamilyPaymentsTableCreateCompanionBuilder,
      $$FamilyPaymentsTableUpdateCompanionBuilder,
      (FamilyPaymentRow, $$FamilyPaymentsTableReferences),
      FamilyPaymentRow,
      PrefetchHooks Function({bool monthlyPlanId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$MonthlyPlansTableTableManager get monthlyPlans =>
      $$MonthlyPlansTableTableManager(_db, _db.monthlyPlans);
  $$DayTypesTableTableManager get dayTypes =>
      $$DayTypesTableTableManager(_db, _db.dayTypes);
  $$CalendarDaysTableTableManager get calendarDays =>
      $$CalendarDaysTableTableManager(_db, _db.calendarDays);
  $$CalendarWeekdaysTableTableManager get calendarWeekdays =>
      $$CalendarWeekdaysTableTableManager(_db, _db.calendarWeekdays);
  $$IncomePlansTableTableManager get incomePlans =>
      $$IncomePlansTableTableManager(_db, _db.incomePlans);
  $$IncomePlanDayTypesTableTableManager get incomePlanDayTypes =>
      $$IncomePlanDayTypesTableTableManager(_db, _db.incomePlanDayTypes);
  $$IncomeReceiptsTableTableManager get incomeReceipts =>
      $$IncomeReceiptsTableTableManager(_db, _db.incomeReceipts);
  $$ExpenseCategoriesTableTableManager get expenseCategories =>
      $$ExpenseCategoriesTableTableManager(_db, _db.expenseCategories);
  $$ExpensePlansTableTableManager get expensePlans =>
      $$ExpensePlansTableTableManager(_db, _db.expensePlans);
  $$ExpensePlanVersionsTableTableManager get expensePlanVersions =>
      $$ExpensePlanVersionsTableTableManager(_db, _db.expensePlanVersions);
  $$ExpensePlanRulesTableTableManager get expensePlanRules =>
      $$ExpensePlanRulesTableTableManager(_db, _db.expensePlanRules);
  $$ExpenseRecordsTableTableManager get expenseRecords =>
      $$ExpenseRecordsTableTableManager(_db, _db.expenseRecords);
  $$FamilyModeChangesTableTableManager get familyModeChanges =>
      $$FamilyModeChangesTableTableManager(_db, _db.familyModeChanges);
  $$FamilyPaymentsTableTableManager get familyPayments =>
      $$FamilyPaymentsTableTableManager(_db, _db.familyPayments);
}
