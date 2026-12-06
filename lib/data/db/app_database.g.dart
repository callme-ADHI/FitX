// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserProfileRowsTable extends UserProfileRows
    with TableInfo<$UserProfileRowsTable, UserProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfileRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _heightCmMeta =
      const VerificationMeta('heightCm');
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
      'height_cm', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _weightKgMeta =
      const VerificationMeta('weightKg');
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
      'weight_kg', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
      'age', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
      'sex', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _activityLevelMeta =
      const VerificationMeta('activityLevel');
  @override
  late final GeneratedColumn<String> activityLevel = GeneratedColumn<String>(
      'activity_level', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _experienceLevelMeta =
      const VerificationMeta('experienceLevel');
  @override
  late final GeneratedColumn<String> experienceLevel = GeneratedColumn<String>(
      'experience_level', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _trainingDaysPerWeekMeta =
      const VerificationMeta('trainingDaysPerWeek');
  @override
  late final GeneratedColumn<int> trainingDaysPerWeek = GeneratedColumn<int>(
      'training_days_per_week', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _equipmentContextMeta =
      const VerificationMeta('equipmentContext');
  @override
  late final GeneratedColumn<String> equipmentContext = GeneratedColumn<String>(
      'equipment_context', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _unitPreferenceMeta =
      const VerificationMeta('unitPreference');
  @override
  late final GeneratedColumn<String> unitPreference = GeneratedColumn<String>(
      'unit_preference', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
      'start_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
      'notifications_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("notifications_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _navStyleMeta =
      const VerificationMeta('navStyle');
  @override
  late final GeneratedColumn<String> navStyle = GeneratedColumn<String>(
      'nav_style', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('standard'));
  static const VerificationMeta _radialHapticsEnabledMeta =
      const VerificationMeta('radialHapticsEnabled');
  @override
  late final GeneratedColumn<bool> radialHapticsEnabled = GeneratedColumn<bool>(
      'radial_haptics_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("radial_haptics_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _radialSoundEnabledMeta =
      const VerificationMeta('radialSoundEnabled');
  @override
  late final GeneratedColumn<bool> radialSoundEnabled = GeneratedColumn<bool>(
      'radial_sound_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("radial_sound_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _hasPullUpBarMeta =
      const VerificationMeta('hasPullUpBar');
  @override
  late final GeneratedColumn<bool> hasPullUpBar = GeneratedColumn<bool>(
      'has_pull_up_bar', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("has_pull_up_bar" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        heightCm,
        weightKg,
        age,
        sex,
        activityLevel,
        experienceLevel,
        trainingDaysPerWeek,
        equipmentContext,
        unitPreference,
        startDate,
        notificationsEnabled,
        navStyle,
        radialHapticsEnabled,
        radialSoundEnabled,
        hasPullUpBar
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profile_rows';
  @override
  VerificationContext validateIntegrity(Insertable<UserProfileRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    }
    if (data.containsKey('height_cm')) {
      context.handle(_heightCmMeta,
          heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta));
    } else if (isInserting) {
      context.missing(_heightCmMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(_weightKgMeta,
          weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta));
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('age')) {
      context.handle(
          _ageMeta, age.isAcceptableOrUnknown(data['age']!, _ageMeta));
    } else if (isInserting) {
      context.missing(_ageMeta);
    }
    if (data.containsKey('sex')) {
      context.handle(
          _sexMeta, sex.isAcceptableOrUnknown(data['sex']!, _sexMeta));
    } else if (isInserting) {
      context.missing(_sexMeta);
    }
    if (data.containsKey('activity_level')) {
      context.handle(
          _activityLevelMeta,
          activityLevel.isAcceptableOrUnknown(
              data['activity_level']!, _activityLevelMeta));
    } else if (isInserting) {
      context.missing(_activityLevelMeta);
    }
    if (data.containsKey('experience_level')) {
      context.handle(
          _experienceLevelMeta,
          experienceLevel.isAcceptableOrUnknown(
              data['experience_level']!, _experienceLevelMeta));
    } else if (isInserting) {
      context.missing(_experienceLevelMeta);
    }
    if (data.containsKey('training_days_per_week')) {
      context.handle(
          _trainingDaysPerWeekMeta,
          trainingDaysPerWeek.isAcceptableOrUnknown(
              data['training_days_per_week']!, _trainingDaysPerWeekMeta));
    } else if (isInserting) {
      context.missing(_trainingDaysPerWeekMeta);
    }
    if (data.containsKey('equipment_context')) {
      context.handle(
          _equipmentContextMeta,
          equipmentContext.isAcceptableOrUnknown(
              data['equipment_context']!, _equipmentContextMeta));
    } else if (isInserting) {
      context.missing(_equipmentContextMeta);
    }
    if (data.containsKey('unit_preference')) {
      context.handle(
          _unitPreferenceMeta,
          unitPreference.isAcceptableOrUnknown(
              data['unit_preference']!, _unitPreferenceMeta));
    } else if (isInserting) {
      context.missing(_unitPreferenceMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
          _notificationsEnabledMeta,
          notificationsEnabled.isAcceptableOrUnknown(
              data['notifications_enabled']!, _notificationsEnabledMeta));
    }
    if (data.containsKey('nav_style')) {
      context.handle(_navStyleMeta,
          navStyle.isAcceptableOrUnknown(data['nav_style']!, _navStyleMeta));
    }
    if (data.containsKey('radial_haptics_enabled')) {
      context.handle(
          _radialHapticsEnabledMeta,
          radialHapticsEnabled.isAcceptableOrUnknown(
              data['radial_haptics_enabled']!, _radialHapticsEnabledMeta));
    }
    if (data.containsKey('radial_sound_enabled')) {
      context.handle(
          _radialSoundEnabledMeta,
          radialSoundEnabled.isAcceptableOrUnknown(
              data['radial_sound_enabled']!, _radialSoundEnabledMeta));
    }
    if (data.containsKey('has_pull_up_bar')) {
      context.handle(
          _hasPullUpBarMeta,
          hasPullUpBar.isAcceptableOrUnknown(
              data['has_pull_up_bar']!, _hasPullUpBarMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfileRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name']),
      heightCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}height_cm'])!,
      weightKg: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}weight_kg'])!,
      age: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}age'])!,
      sex: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sex'])!,
      activityLevel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}activity_level'])!,
      experienceLevel: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}experience_level'])!,
      trainingDaysPerWeek: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}training_days_per_week'])!,
      equipmentContext: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}equipment_context'])!,
      unitPreference: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}unit_preference'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}start_date'])!,
      notificationsEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}notifications_enabled'])!,
      navStyle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nav_style'])!,
      radialHapticsEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}radial_haptics_enabled'])!,
      radialSoundEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}radial_sound_enabled'])!,
      hasPullUpBar: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}has_pull_up_bar'])!,
    );
  }

  @override
  $UserProfileRowsTable createAlias(String alias) {
    return $UserProfileRowsTable(attachedDatabase, alias);
  }
}

class UserProfileRow extends DataClass implements Insertable<UserProfileRow> {
  final String id;
  final String? name;
  final double heightCm;
  final double weightKg;
  final int age;
  final String sex;
  final String activityLevel;
  final String experienceLevel;
  final int trainingDaysPerWeek;
  final String equipmentContext;
  final String unitPreference;
  final DateTime startDate;
  final bool notificationsEnabled;
  final String navStyle;
  final bool radialHapticsEnabled;
  final bool radialSoundEnabled;
  final bool hasPullUpBar;
  const UserProfileRow(
      {required this.id,
      this.name,
      required this.heightCm,
      required this.weightKg,
      required this.age,
      required this.sex,
      required this.activityLevel,
      required this.experienceLevel,
      required this.trainingDaysPerWeek,
      required this.equipmentContext,
      required this.unitPreference,
      required this.startDate,
      required this.notificationsEnabled,
      required this.navStyle,
      required this.radialHapticsEnabled,
      required this.radialSoundEnabled,
      required this.hasPullUpBar});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    map['height_cm'] = Variable<double>(heightCm);
    map['weight_kg'] = Variable<double>(weightKg);
    map['age'] = Variable<int>(age);
    map['sex'] = Variable<String>(sex);
    map['activity_level'] = Variable<String>(activityLevel);
    map['experience_level'] = Variable<String>(experienceLevel);
    map['training_days_per_week'] = Variable<int>(trainingDaysPerWeek);
    map['equipment_context'] = Variable<String>(equipmentContext);
    map['unit_preference'] = Variable<String>(unitPreference);
    map['start_date'] = Variable<DateTime>(startDate);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    map['nav_style'] = Variable<String>(navStyle);
    map['radial_haptics_enabled'] = Variable<bool>(radialHapticsEnabled);
    map['radial_sound_enabled'] = Variable<bool>(radialSoundEnabled);
    map['has_pull_up_bar'] = Variable<bool>(hasPullUpBar);
    return map;
  }

  UserProfileRowsCompanion toCompanion(bool nullToAbsent) {
    return UserProfileRowsCompanion(
      id: Value(id),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      heightCm: Value(heightCm),
      weightKg: Value(weightKg),
      age: Value(age),
      sex: Value(sex),
      activityLevel: Value(activityLevel),
      experienceLevel: Value(experienceLevel),
      trainingDaysPerWeek: Value(trainingDaysPerWeek),
      equipmentContext: Value(equipmentContext),
      unitPreference: Value(unitPreference),
      startDate: Value(startDate),
      notificationsEnabled: Value(notificationsEnabled),
      navStyle: Value(navStyle),
      radialHapticsEnabled: Value(radialHapticsEnabled),
      radialSoundEnabled: Value(radialSoundEnabled),
      hasPullUpBar: Value(hasPullUpBar),
    );
  }

  factory UserProfileRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfileRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String?>(json['name']),
      heightCm: serializer.fromJson<double>(json['heightCm']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      age: serializer.fromJson<int>(json['age']),
      sex: serializer.fromJson<String>(json['sex']),
      activityLevel: serializer.fromJson<String>(json['activityLevel']),
      experienceLevel: serializer.fromJson<String>(json['experienceLevel']),
      trainingDaysPerWeek:
          serializer.fromJson<int>(json['trainingDaysPerWeek']),
      equipmentContext: serializer.fromJson<String>(json['equipmentContext']),
      unitPreference: serializer.fromJson<String>(json['unitPreference']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      notificationsEnabled:
          serializer.fromJson<bool>(json['notificationsEnabled']),
      navStyle: serializer.fromJson<String>(json['navStyle']),
      radialHapticsEnabled:
          serializer.fromJson<bool>(json['radialHapticsEnabled']),
      radialSoundEnabled: serializer.fromJson<bool>(json['radialSoundEnabled']),
      hasPullUpBar: serializer.fromJson<bool>(json['hasPullUpBar']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String?>(name),
      'heightCm': serializer.toJson<double>(heightCm),
      'weightKg': serializer.toJson<double>(weightKg),
      'age': serializer.toJson<int>(age),
      'sex': serializer.toJson<String>(sex),
      'activityLevel': serializer.toJson<String>(activityLevel),
      'experienceLevel': serializer.toJson<String>(experienceLevel),
      'trainingDaysPerWeek': serializer.toJson<int>(trainingDaysPerWeek),
      'equipmentContext': serializer.toJson<String>(equipmentContext),
      'unitPreference': serializer.toJson<String>(unitPreference),
      'startDate': serializer.toJson<DateTime>(startDate),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
      'navStyle': serializer.toJson<String>(navStyle),
      'radialHapticsEnabled': serializer.toJson<bool>(radialHapticsEnabled),
      'radialSoundEnabled': serializer.toJson<bool>(radialSoundEnabled),
      'hasPullUpBar': serializer.toJson<bool>(hasPullUpBar),
    };
  }

  UserProfileRow copyWith(
          {String? id,
          Value<String?> name = const Value.absent(),
          double? heightCm,
          double? weightKg,
          int? age,
          String? sex,
          String? activityLevel,
          String? experienceLevel,
          int? trainingDaysPerWeek,
          String? equipmentContext,
          String? unitPreference,
          DateTime? startDate,
          bool? notificationsEnabled,
          String? navStyle,
          bool? radialHapticsEnabled,
          bool? radialSoundEnabled,
          bool? hasPullUpBar}) =>
      UserProfileRow(
        id: id ?? this.id,
        name: name.present ? name.value : this.name,
        heightCm: heightCm ?? this.heightCm,
        weightKg: weightKg ?? this.weightKg,
        age: age ?? this.age,
        sex: sex ?? this.sex,
        activityLevel: activityLevel ?? this.activityLevel,
        experienceLevel: experienceLevel ?? this.experienceLevel,
        trainingDaysPerWeek: trainingDaysPerWeek ?? this.trainingDaysPerWeek,
        equipmentContext: equipmentContext ?? this.equipmentContext,
        unitPreference: unitPreference ?? this.unitPreference,
        startDate: startDate ?? this.startDate,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        navStyle: navStyle ?? this.navStyle,
        radialHapticsEnabled: radialHapticsEnabled ?? this.radialHapticsEnabled,
        radialSoundEnabled: radialSoundEnabled ?? this.radialSoundEnabled,
        hasPullUpBar: hasPullUpBar ?? this.hasPullUpBar,
      );
  UserProfileRow copyWithCompanion(UserProfileRowsCompanion data) {
    return UserProfileRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      age: data.age.present ? data.age.value : this.age,
      sex: data.sex.present ? data.sex.value : this.sex,
      activityLevel: data.activityLevel.present
          ? data.activityLevel.value
          : this.activityLevel,
      experienceLevel: data.experienceLevel.present
          ? data.experienceLevel.value
          : this.experienceLevel,
      trainingDaysPerWeek: data.trainingDaysPerWeek.present
          ? data.trainingDaysPerWeek.value
          : this.trainingDaysPerWeek,
      equipmentContext: data.equipmentContext.present
          ? data.equipmentContext.value
          : this.equipmentContext,
      unitPreference: data.unitPreference.present
          ? data.unitPreference.value
          : this.unitPreference,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
      navStyle: data.navStyle.present ? data.navStyle.value : this.navStyle,
      radialHapticsEnabled: data.radialHapticsEnabled.present
          ? data.radialHapticsEnabled.value
          : this.radialHapticsEnabled,
      radialSoundEnabled: data.radialSoundEnabled.present
          ? data.radialSoundEnabled.value
          : this.radialSoundEnabled,
      hasPullUpBar: data.hasPullUpBar.present
          ? data.hasPullUpBar.value
          : this.hasPullUpBar,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('age: $age, ')
          ..write('sex: $sex, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('experienceLevel: $experienceLevel, ')
          ..write('trainingDaysPerWeek: $trainingDaysPerWeek, ')
          ..write('equipmentContext: $equipmentContext, ')
          ..write('unitPreference: $unitPreference, ')
          ..write('startDate: $startDate, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('navStyle: $navStyle, ')
          ..write('radialHapticsEnabled: $radialHapticsEnabled, ')
          ..write('radialSoundEnabled: $radialSoundEnabled, ')
          ..write('hasPullUpBar: $hasPullUpBar')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      heightCm,
      weightKg,
      age,
      sex,
      activityLevel,
      experienceLevel,
      trainingDaysPerWeek,
      equipmentContext,
      unitPreference,
      startDate,
      notificationsEnabled,
      navStyle,
      radialHapticsEnabled,
      radialSoundEnabled,
      hasPullUpBar);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfileRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.heightCm == this.heightCm &&
          other.weightKg == this.weightKg &&
          other.age == this.age &&
          other.sex == this.sex &&
          other.activityLevel == this.activityLevel &&
          other.experienceLevel == this.experienceLevel &&
          other.trainingDaysPerWeek == this.trainingDaysPerWeek &&
          other.equipmentContext == this.equipmentContext &&
          other.unitPreference == this.unitPreference &&
          other.startDate == this.startDate &&
          other.notificationsEnabled == this.notificationsEnabled &&
          other.navStyle == this.navStyle &&
          other.radialHapticsEnabled == this.radialHapticsEnabled &&
          other.radialSoundEnabled == this.radialSoundEnabled &&
          other.hasPullUpBar == this.hasPullUpBar);
}

class UserProfileRowsCompanion extends UpdateCompanion<UserProfileRow> {
  final Value<String> id;
  final Value<String?> name;
  final Value<double> heightCm;
  final Value<double> weightKg;
  final Value<int> age;
  final Value<String> sex;
  final Value<String> activityLevel;
  final Value<String> experienceLevel;
  final Value<int> trainingDaysPerWeek;
  final Value<String> equipmentContext;
  final Value<String> unitPreference;
  final Value<DateTime> startDate;
  final Value<bool> notificationsEnabled;
  final Value<String> navStyle;
  final Value<bool> radialHapticsEnabled;
  final Value<bool> radialSoundEnabled;
  final Value<bool> hasPullUpBar;
  final Value<int> rowid;
  const UserProfileRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.age = const Value.absent(),
    this.sex = const Value.absent(),
    this.activityLevel = const Value.absent(),
    this.experienceLevel = const Value.absent(),
    this.trainingDaysPerWeek = const Value.absent(),
    this.equipmentContext = const Value.absent(),
    this.unitPreference = const Value.absent(),
    this.startDate = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.navStyle = const Value.absent(),
    this.radialHapticsEnabled = const Value.absent(),
    this.radialSoundEnabled = const Value.absent(),
    this.hasPullUpBar = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProfileRowsCompanion.insert({
    required String id,
    this.name = const Value.absent(),
    required double heightCm,
    required double weightKg,
    required int age,
    required String sex,
    required String activityLevel,
    required String experienceLevel,
    required int trainingDaysPerWeek,
    required String equipmentContext,
    required String unitPreference,
    required DateTime startDate,
    this.notificationsEnabled = const Value.absent(),
    this.navStyle = const Value.absent(),
    this.radialHapticsEnabled = const Value.absent(),
    this.radialSoundEnabled = const Value.absent(),
    this.hasPullUpBar = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        heightCm = Value(heightCm),
        weightKg = Value(weightKg),
        age = Value(age),
        sex = Value(sex),
        activityLevel = Value(activityLevel),
        experienceLevel = Value(experienceLevel),
        trainingDaysPerWeek = Value(trainingDaysPerWeek),
        equipmentContext = Value(equipmentContext),
        unitPreference = Value(unitPreference),
        startDate = Value(startDate);
  static Insertable<UserProfileRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? heightCm,
    Expression<double>? weightKg,
    Expression<int>? age,
    Expression<String>? sex,
    Expression<String>? activityLevel,
    Expression<String>? experienceLevel,
    Expression<int>? trainingDaysPerWeek,
    Expression<String>? equipmentContext,
    Expression<String>? unitPreference,
    Expression<DateTime>? startDate,
    Expression<bool>? notificationsEnabled,
    Expression<String>? navStyle,
    Expression<bool>? radialHapticsEnabled,
    Expression<bool>? radialSoundEnabled,
    Expression<bool>? hasPullUpBar,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (heightCm != null) 'height_cm': heightCm,
      if (weightKg != null) 'weight_kg': weightKg,
      if (age != null) 'age': age,
      if (sex != null) 'sex': sex,
      if (activityLevel != null) 'activity_level': activityLevel,
      if (experienceLevel != null) 'experience_level': experienceLevel,
      if (trainingDaysPerWeek != null)
        'training_days_per_week': trainingDaysPerWeek,
      if (equipmentContext != null) 'equipment_context': equipmentContext,
      if (unitPreference != null) 'unit_preference': unitPreference,
      if (startDate != null) 'start_date': startDate,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
      if (navStyle != null) 'nav_style': navStyle,
      if (radialHapticsEnabled != null)
        'radial_haptics_enabled': radialHapticsEnabled,
      if (radialSoundEnabled != null)
        'radial_sound_enabled': radialSoundEnabled,
      if (hasPullUpBar != null) 'has_pull_up_bar': hasPullUpBar,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProfileRowsCompanion copyWith(
      {Value<String>? id,
      Value<String?>? name,
      Value<double>? heightCm,
      Value<double>? weightKg,
      Value<int>? age,
      Value<String>? sex,
      Value<String>? activityLevel,
      Value<String>? experienceLevel,
      Value<int>? trainingDaysPerWeek,
      Value<String>? equipmentContext,
      Value<String>? unitPreference,
      Value<DateTime>? startDate,
      Value<bool>? notificationsEnabled,
      Value<String>? navStyle,
      Value<bool>? radialHapticsEnabled,
      Value<bool>? radialSoundEnabled,
      Value<bool>? hasPullUpBar,
      Value<int>? rowid}) {
    return UserProfileRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      age: age ?? this.age,
      sex: sex ?? this.sex,
      activityLevel: activityLevel ?? this.activityLevel,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      trainingDaysPerWeek: trainingDaysPerWeek ?? this.trainingDaysPerWeek,
      equipmentContext: equipmentContext ?? this.equipmentContext,
      unitPreference: unitPreference ?? this.unitPreference,
      startDate: startDate ?? this.startDate,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      navStyle: navStyle ?? this.navStyle,
      radialHapticsEnabled: radialHapticsEnabled ?? this.radialHapticsEnabled,
      radialSoundEnabled: radialSoundEnabled ?? this.radialSoundEnabled,
      hasPullUpBar: hasPullUpBar ?? this.hasPullUpBar,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (activityLevel.present) {
      map['activity_level'] = Variable<String>(activityLevel.value);
    }
    if (experienceLevel.present) {
      map['experience_level'] = Variable<String>(experienceLevel.value);
    }
    if (trainingDaysPerWeek.present) {
      map['training_days_per_week'] = Variable<int>(trainingDaysPerWeek.value);
    }
    if (equipmentContext.present) {
      map['equipment_context'] = Variable<String>(equipmentContext.value);
    }
    if (unitPreference.present) {
      map['unit_preference'] = Variable<String>(unitPreference.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    if (navStyle.present) {
      map['nav_style'] = Variable<String>(navStyle.value);
    }
    if (radialHapticsEnabled.present) {
      map['radial_haptics_enabled'] =
          Variable<bool>(radialHapticsEnabled.value);
    }
    if (radialSoundEnabled.present) {
      map['radial_sound_enabled'] = Variable<bool>(radialSoundEnabled.value);
    }
    if (hasPullUpBar.present) {
      map['has_pull_up_bar'] = Variable<bool>(hasPullUpBar.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('age: $age, ')
          ..write('sex: $sex, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('experienceLevel: $experienceLevel, ')
          ..write('trainingDaysPerWeek: $trainingDaysPerWeek, ')
          ..write('equipmentContext: $equipmentContext, ')
          ..write('unitPreference: $unitPreference, ')
          ..write('startDate: $startDate, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('navStyle: $navStyle, ')
          ..write('radialHapticsEnabled: $radialHapticsEnabled, ')
          ..write('radialSoundEnabled: $radialSoundEnabled, ')
          ..write('hasPullUpBar: $hasPullUpBar, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalRowsTable extends GoalRows with TableInfo<$GoalRowsTable, GoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _goalTypeMeta =
      const VerificationMeta('goalType');
  @override
  late final GeneratedColumn<String> goalType = GeneratedColumn<String>(
      'goal_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bodyTypePresetMeta =
      const VerificationMeta('bodyTypePreset');
  @override
  late final GeneratedColumn<String> bodyTypePreset = GeneratedColumn<String>(
      'body_type_preset', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _targetWeightKgMeta =
      const VerificationMeta('targetWeightKg');
  @override
  late final GeneratedColumn<double> targetWeightKg = GeneratedColumn<double>(
      'target_weight_kg', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _targetBfPercentMeta =
      const VerificationMeta('targetBfPercent');
  @override
  late final GeneratedColumn<double> targetBfPercent = GeneratedColumn<double>(
      'target_bf_percent', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _timelinePreferenceMeta =
      const VerificationMeta('timelinePreference');
  @override
  late final GeneratedColumn<String> timelinePreference =
      GeneratedColumn<String>('timeline_preference', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dietTypeMeta =
      const VerificationMeta('dietType');
  @override
  late final GeneratedColumn<String> dietType = GeneratedColumn<String>(
      'diet_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('balanced'));
  static const VerificationMeta _currentDailyCaloriesMeta =
      const VerificationMeta('currentDailyCalories');
  @override
  late final GeneratedColumn<double> currentDailyCalories =
      GeneratedColumn<double>('current_daily_calories', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _createdDateMeta =
      const VerificationMeta('createdDate');
  @override
  late final GeneratedColumn<DateTime> createdDate = GeneratedColumn<DateTime>(
      'created_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _lastFeedbackCheckDateMeta =
      const VerificationMeta('lastFeedbackCheckDate');
  @override
  late final GeneratedColumn<DateTime> lastFeedbackCheckDate =
      GeneratedColumn<DateTime>('last_feedback_check_date', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        goalType,
        bodyTypePreset,
        targetWeightKg,
        targetBfPercent,
        timelinePreference,
        dietType,
        currentDailyCalories,
        createdDate,
        lastFeedbackCheckDate
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_rows';
  @override
  VerificationContext validateIntegrity(Insertable<GoalRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('goal_type')) {
      context.handle(_goalTypeMeta,
          goalType.isAcceptableOrUnknown(data['goal_type']!, _goalTypeMeta));
    } else if (isInserting) {
      context.missing(_goalTypeMeta);
    }
    if (data.containsKey('body_type_preset')) {
      context.handle(
          _bodyTypePresetMeta,
          bodyTypePreset.isAcceptableOrUnknown(
              data['body_type_preset']!, _bodyTypePresetMeta));
    } else if (isInserting) {
      context.missing(_bodyTypePresetMeta);
    }
    if (data.containsKey('target_weight_kg')) {
      context.handle(
          _targetWeightKgMeta,
          targetWeightKg.isAcceptableOrUnknown(
              data['target_weight_kg']!, _targetWeightKgMeta));
    }
    if (data.containsKey('target_bf_percent')) {
      context.handle(
          _targetBfPercentMeta,
          targetBfPercent.isAcceptableOrUnknown(
              data['target_bf_percent']!, _targetBfPercentMeta));
    }
    if (data.containsKey('timeline_preference')) {
      context.handle(
          _timelinePreferenceMeta,
          timelinePreference.isAcceptableOrUnknown(
              data['timeline_preference']!, _timelinePreferenceMeta));
    } else if (isInserting) {
      context.missing(_timelinePreferenceMeta);
    }
    if (data.containsKey('diet_type')) {
      context.handle(_dietTypeMeta,
          dietType.isAcceptableOrUnknown(data['diet_type']!, _dietTypeMeta));
    }
    if (data.containsKey('current_daily_calories')) {
      context.handle(
          _currentDailyCaloriesMeta,
          currentDailyCalories.isAcceptableOrUnknown(
              data['current_daily_calories']!, _currentDailyCaloriesMeta));
    } else if (isInserting) {
      context.missing(_currentDailyCaloriesMeta);
    }
    if (data.containsKey('created_date')) {
      context.handle(
          _createdDateMeta,
          createdDate.isAcceptableOrUnknown(
              data['created_date']!, _createdDateMeta));
    } else if (isInserting) {
      context.missing(_createdDateMeta);
    }
    if (data.containsKey('last_feedback_check_date')) {
      context.handle(
          _lastFeedbackCheckDateMeta,
          lastFeedbackCheckDate.isAcceptableOrUnknown(
              data['last_feedback_check_date']!, _lastFeedbackCheckDateMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      goalType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal_type'])!,
      bodyTypePreset: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}body_type_preset'])!,
      targetWeightKg: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}target_weight_kg']),
      targetBfPercent: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}target_bf_percent']),
      timelinePreference: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}timeline_preference'])!,
      dietType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}diet_type'])!,
      currentDailyCalories: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}current_daily_calories'])!,
      createdDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_date'])!,
      lastFeedbackCheckDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}last_feedback_check_date']),
    );
  }

  @override
  $GoalRowsTable createAlias(String alias) {
    return $GoalRowsTable(attachedDatabase, alias);
  }
}

class GoalRow extends DataClass implements Insertable<GoalRow> {
  final String id;
  final String userId;
  final String goalType;
  final String bodyTypePreset;
  final double? targetWeightKg;
  final double? targetBfPercent;
  final String timelinePreference;
  final String dietType;
  final double currentDailyCalories;
  final DateTime createdDate;
  final DateTime? lastFeedbackCheckDate;
  const GoalRow(
      {required this.id,
      required this.userId,
      required this.goalType,
      required this.bodyTypePreset,
      this.targetWeightKg,
      this.targetBfPercent,
      required this.timelinePreference,
      required this.dietType,
      required this.currentDailyCalories,
      required this.createdDate,
      this.lastFeedbackCheckDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['goal_type'] = Variable<String>(goalType);
    map['body_type_preset'] = Variable<String>(bodyTypePreset);
    if (!nullToAbsent || targetWeightKg != null) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg);
    }
    if (!nullToAbsent || targetBfPercent != null) {
      map['target_bf_percent'] = Variable<double>(targetBfPercent);
    }
    map['timeline_preference'] = Variable<String>(timelinePreference);
    map['diet_type'] = Variable<String>(dietType);
    map['current_daily_calories'] = Variable<double>(currentDailyCalories);
    map['created_date'] = Variable<DateTime>(createdDate);
    if (!nullToAbsent || lastFeedbackCheckDate != null) {
      map['last_feedback_check_date'] =
          Variable<DateTime>(lastFeedbackCheckDate);
    }
    return map;
  }

  GoalRowsCompanion toCompanion(bool nullToAbsent) {
    return GoalRowsCompanion(
      id: Value(id),
      userId: Value(userId),
      goalType: Value(goalType),
      bodyTypePreset: Value(bodyTypePreset),
      targetWeightKg: targetWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(targetWeightKg),
      targetBfPercent: targetBfPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(targetBfPercent),
      timelinePreference: Value(timelinePreference),
      dietType: Value(dietType),
      currentDailyCalories: Value(currentDailyCalories),
      createdDate: Value(createdDate),
      lastFeedbackCheckDate: lastFeedbackCheckDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFeedbackCheckDate),
    );
  }

  factory GoalRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      goalType: serializer.fromJson<String>(json['goalType']),
      bodyTypePreset: serializer.fromJson<String>(json['bodyTypePreset']),
      targetWeightKg: serializer.fromJson<double?>(json['targetWeightKg']),
      targetBfPercent: serializer.fromJson<double?>(json['targetBfPercent']),
      timelinePreference:
          serializer.fromJson<String>(json['timelinePreference']),
      dietType: serializer.fromJson<String>(json['dietType']),
      currentDailyCalories:
          serializer.fromJson<double>(json['currentDailyCalories']),
      createdDate: serializer.fromJson<DateTime>(json['createdDate']),
      lastFeedbackCheckDate:
          serializer.fromJson<DateTime?>(json['lastFeedbackCheckDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'goalType': serializer.toJson<String>(goalType),
      'bodyTypePreset': serializer.toJson<String>(bodyTypePreset),
      'targetWeightKg': serializer.toJson<double?>(targetWeightKg),
      'targetBfPercent': serializer.toJson<double?>(targetBfPercent),
      'timelinePreference': serializer.toJson<String>(timelinePreference),
      'dietType': serializer.toJson<String>(dietType),
      'currentDailyCalories': serializer.toJson<double>(currentDailyCalories),
      'createdDate': serializer.toJson<DateTime>(createdDate),
      'lastFeedbackCheckDate':
          serializer.toJson<DateTime?>(lastFeedbackCheckDate),
    };
  }

  GoalRow copyWith(
          {String? id,
          String? userId,
          String? goalType,
          String? bodyTypePreset,
          Value<double?> targetWeightKg = const Value.absent(),
          Value<double?> targetBfPercent = const Value.absent(),
          String? timelinePreference,
          String? dietType,
          double? currentDailyCalories,
          DateTime? createdDate,
          Value<DateTime?> lastFeedbackCheckDate = const Value.absent()}) =>
      GoalRow(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        goalType: goalType ?? this.goalType,
        bodyTypePreset: bodyTypePreset ?? this.bodyTypePreset,
        targetWeightKg:
            targetWeightKg.present ? targetWeightKg.value : this.targetWeightKg,
        targetBfPercent: targetBfPercent.present
            ? targetBfPercent.value
            : this.targetBfPercent,
        timelinePreference: timelinePreference ?? this.timelinePreference,
        dietType: dietType ?? this.dietType,
        currentDailyCalories: currentDailyCalories ?? this.currentDailyCalories,
        createdDate: createdDate ?? this.createdDate,
        lastFeedbackCheckDate: lastFeedbackCheckDate.present
            ? lastFeedbackCheckDate.value
            : this.lastFeedbackCheckDate,
      );
  GoalRow copyWithCompanion(GoalRowsCompanion data) {
    return GoalRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      goalType: data.goalType.present ? data.goalType.value : this.goalType,
      bodyTypePreset: data.bodyTypePreset.present
          ? data.bodyTypePreset.value
          : this.bodyTypePreset,
      targetWeightKg: data.targetWeightKg.present
          ? data.targetWeightKg.value
          : this.targetWeightKg,
      targetBfPercent: data.targetBfPercent.present
          ? data.targetBfPercent.value
          : this.targetBfPercent,
      timelinePreference: data.timelinePreference.present
          ? data.timelinePreference.value
          : this.timelinePreference,
      dietType: data.dietType.present ? data.dietType.value : this.dietType,
      currentDailyCalories: data.currentDailyCalories.present
          ? data.currentDailyCalories.value
          : this.currentDailyCalories,
      createdDate:
          data.createdDate.present ? data.createdDate.value : this.createdDate,
      lastFeedbackCheckDate: data.lastFeedbackCheckDate.present
          ? data.lastFeedbackCheckDate.value
          : this.lastFeedbackCheckDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('goalType: $goalType, ')
          ..write('bodyTypePreset: $bodyTypePreset, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('targetBfPercent: $targetBfPercent, ')
          ..write('timelinePreference: $timelinePreference, ')
          ..write('dietType: $dietType, ')
          ..write('currentDailyCalories: $currentDailyCalories, ')
          ..write('createdDate: $createdDate, ')
          ..write('lastFeedbackCheckDate: $lastFeedbackCheckDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      userId,
      goalType,
      bodyTypePreset,
      targetWeightKg,
      targetBfPercent,
      timelinePreference,
      dietType,
      currentDailyCalories,
      createdDate,
      lastFeedbackCheckDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.goalType == this.goalType &&
          other.bodyTypePreset == this.bodyTypePreset &&
          other.targetWeightKg == this.targetWeightKg &&
          other.targetBfPercent == this.targetBfPercent &&
          other.timelinePreference == this.timelinePreference &&
          other.dietType == this.dietType &&
          other.currentDailyCalories == this.currentDailyCalories &&
          other.createdDate == this.createdDate &&
          other.lastFeedbackCheckDate == this.lastFeedbackCheckDate);
}

class GoalRowsCompanion extends UpdateCompanion<GoalRow> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> goalType;
  final Value<String> bodyTypePreset;
  final Value<double?> targetWeightKg;
  final Value<double?> targetBfPercent;
  final Value<String> timelinePreference;
  final Value<String> dietType;
  final Value<double> currentDailyCalories;
  final Value<DateTime> createdDate;
  final Value<DateTime?> lastFeedbackCheckDate;
  final Value<int> rowid;
  const GoalRowsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.goalType = const Value.absent(),
    this.bodyTypePreset = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.targetBfPercent = const Value.absent(),
    this.timelinePreference = const Value.absent(),
    this.dietType = const Value.absent(),
    this.currentDailyCalories = const Value.absent(),
    this.createdDate = const Value.absent(),
    this.lastFeedbackCheckDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalRowsCompanion.insert({
    required String id,
    required String userId,
    required String goalType,
    required String bodyTypePreset,
    this.targetWeightKg = const Value.absent(),
    this.targetBfPercent = const Value.absent(),
    required String timelinePreference,
    this.dietType = const Value.absent(),
    required double currentDailyCalories,
    required DateTime createdDate,
    this.lastFeedbackCheckDate = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        goalType = Value(goalType),
        bodyTypePreset = Value(bodyTypePreset),
        timelinePreference = Value(timelinePreference),
        currentDailyCalories = Value(currentDailyCalories),
        createdDate = Value(createdDate);
  static Insertable<GoalRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? goalType,
    Expression<String>? bodyTypePreset,
    Expression<double>? targetWeightKg,
    Expression<double>? targetBfPercent,
    Expression<String>? timelinePreference,
    Expression<String>? dietType,
    Expression<double>? currentDailyCalories,
    Expression<DateTime>? createdDate,
    Expression<DateTime>? lastFeedbackCheckDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (goalType != null) 'goal_type': goalType,
      if (bodyTypePreset != null) 'body_type_preset': bodyTypePreset,
      if (targetWeightKg != null) 'target_weight_kg': targetWeightKg,
      if (targetBfPercent != null) 'target_bf_percent': targetBfPercent,
      if (timelinePreference != null) 'timeline_preference': timelinePreference,
      if (dietType != null) 'diet_type': dietType,
      if (currentDailyCalories != null)
        'current_daily_calories': currentDailyCalories,
      if (createdDate != null) 'created_date': createdDate,
      if (lastFeedbackCheckDate != null)
        'last_feedback_check_date': lastFeedbackCheckDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalRowsCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? goalType,
      Value<String>? bodyTypePreset,
      Value<double?>? targetWeightKg,
      Value<double?>? targetBfPercent,
      Value<String>? timelinePreference,
      Value<String>? dietType,
      Value<double>? currentDailyCalories,
      Value<DateTime>? createdDate,
      Value<DateTime?>? lastFeedbackCheckDate,
      Value<int>? rowid}) {
    return GoalRowsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      goalType: goalType ?? this.goalType,
      bodyTypePreset: bodyTypePreset ?? this.bodyTypePreset,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      targetBfPercent: targetBfPercent ?? this.targetBfPercent,
      timelinePreference: timelinePreference ?? this.timelinePreference,
      dietType: dietType ?? this.dietType,
      currentDailyCalories: currentDailyCalories ?? this.currentDailyCalories,
      createdDate: createdDate ?? this.createdDate,
      lastFeedbackCheckDate:
          lastFeedbackCheckDate ?? this.lastFeedbackCheckDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (goalType.present) {
      map['goal_type'] = Variable<String>(goalType.value);
    }
    if (bodyTypePreset.present) {
      map['body_type_preset'] = Variable<String>(bodyTypePreset.value);
    }
    if (targetWeightKg.present) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg.value);
    }
    if (targetBfPercent.present) {
      map['target_bf_percent'] = Variable<double>(targetBfPercent.value);
    }
    if (timelinePreference.present) {
      map['timeline_preference'] = Variable<String>(timelinePreference.value);
    }
    if (dietType.present) {
      map['diet_type'] = Variable<String>(dietType.value);
    }
    if (currentDailyCalories.present) {
      map['current_daily_calories'] =
          Variable<double>(currentDailyCalories.value);
    }
    if (createdDate.present) {
      map['created_date'] = Variable<DateTime>(createdDate.value);
    }
    if (lastFeedbackCheckDate.present) {
      map['last_feedback_check_date'] =
          Variable<DateTime>(lastFeedbackCheckDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalRowsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('goalType: $goalType, ')
          ..write('bodyTypePreset: $bodyTypePreset, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('targetBfPercent: $targetBfPercent, ')
          ..write('timelinePreference: $timelinePreference, ')
          ..write('dietType: $dietType, ')
          ..write('currentDailyCalories: $currentDailyCalories, ')
          ..write('createdDate: $createdDate, ')
          ..write('lastFeedbackCheckDate: $lastFeedbackCheckDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExerciseRowsTable extends ExerciseRows
    with TableInfo<$ExerciseRowsTable, ExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _primaryMuscleMeta =
      const VerificationMeta('primaryMuscle');
  @override
  late final GeneratedColumn<String> primaryMuscle = GeneratedColumn<String>(
      'primary_muscle', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _secondaryMusclesCsvMeta =
      const VerificationMeta('secondaryMusclesCsv');
  @override
  late final GeneratedColumn<String> secondaryMusclesCsv =
      GeneratedColumn<String>('secondary_muscles_csv', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _equipmentNeededMeta =
      const VerificationMeta('equipmentNeeded');
  @override
  late final GeneratedColumn<String> equipmentNeeded = GeneratedColumn<String>(
      'equipment_needed', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _difficultyMeta =
      const VerificationMeta('difficulty');
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
      'difficulty', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bodyweightProgressionTierMeta =
      const VerificationMeta('bodyweightProgressionTier');
  @override
  late final GeneratedColumn<int> bodyweightProgressionTier =
      GeneratedColumn<int>('bodyweight_progression_tier', aliasedName, true,
          type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _isDeadliftMeta =
      const VerificationMeta('isDeadlift');
  @override
  late final GeneratedColumn<bool> isDeadlift = GeneratedColumn<bool>(
      'is_deadlift', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deadlift" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isCompoundMeta =
      const VerificationMeta('isCompound');
  @override
  late final GeneratedColumn<bool> isCompound = GeneratedColumn<bool>(
      'is_compound', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_compound" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        primaryMuscle,
        secondaryMusclesCsv,
        equipmentNeeded,
        difficulty,
        bodyweightProgressionTier,
        isDeadlift,
        isCompound
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_rows';
  @override
  VerificationContext validateIntegrity(Insertable<ExerciseRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('primary_muscle')) {
      context.handle(
          _primaryMuscleMeta,
          primaryMuscle.isAcceptableOrUnknown(
              data['primary_muscle']!, _primaryMuscleMeta));
    } else if (isInserting) {
      context.missing(_primaryMuscleMeta);
    }
    if (data.containsKey('secondary_muscles_csv')) {
      context.handle(
          _secondaryMusclesCsvMeta,
          secondaryMusclesCsv.isAcceptableOrUnknown(
              data['secondary_muscles_csv']!, _secondaryMusclesCsvMeta));
    } else if (isInserting) {
      context.missing(_secondaryMusclesCsvMeta);
    }
    if (data.containsKey('equipment_needed')) {
      context.handle(
          _equipmentNeededMeta,
          equipmentNeeded.isAcceptableOrUnknown(
              data['equipment_needed']!, _equipmentNeededMeta));
    } else if (isInserting) {
      context.missing(_equipmentNeededMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
          _difficultyMeta,
          difficulty.isAcceptableOrUnknown(
              data['difficulty']!, _difficultyMeta));
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('bodyweight_progression_tier')) {
      context.handle(
          _bodyweightProgressionTierMeta,
          bodyweightProgressionTier.isAcceptableOrUnknown(
              data['bodyweight_progression_tier']!,
              _bodyweightProgressionTierMeta));
    }
    if (data.containsKey('is_deadlift')) {
      context.handle(
          _isDeadliftMeta,
          isDeadlift.isAcceptableOrUnknown(
              data['is_deadlift']!, _isDeadliftMeta));
    }
    if (data.containsKey('is_compound')) {
      context.handle(
          _isCompoundMeta,
          isCompound.isAcceptableOrUnknown(
              data['is_compound']!, _isCompoundMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      primaryMuscle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}primary_muscle'])!,
      secondaryMusclesCsv: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}secondary_muscles_csv'])!,
      equipmentNeeded: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}equipment_needed'])!,
      difficulty: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}difficulty'])!,
      bodyweightProgressionTier: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}bodyweight_progression_tier']),
      isDeadlift: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deadlift'])!,
      isCompound: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_compound'])!,
    );
  }

  @override
  $ExerciseRowsTable createAlias(String alias) {
    return $ExerciseRowsTable(attachedDatabase, alias);
  }
}

class ExerciseRow extends DataClass implements Insertable<ExerciseRow> {
  final String id;
  final String name;
  final String primaryMuscle;
  final String secondaryMusclesCsv;
  final String equipmentNeeded;
  final String difficulty;
  final int? bodyweightProgressionTier;
  final bool isDeadlift;
  final bool isCompound;
  const ExerciseRow(
      {required this.id,
      required this.name,
      required this.primaryMuscle,
      required this.secondaryMusclesCsv,
      required this.equipmentNeeded,
      required this.difficulty,
      this.bodyweightProgressionTier,
      required this.isDeadlift,
      required this.isCompound});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['primary_muscle'] = Variable<String>(primaryMuscle);
    map['secondary_muscles_csv'] = Variable<String>(secondaryMusclesCsv);
    map['equipment_needed'] = Variable<String>(equipmentNeeded);
    map['difficulty'] = Variable<String>(difficulty);
    if (!nullToAbsent || bodyweightProgressionTier != null) {
      map['bodyweight_progression_tier'] =
          Variable<int>(bodyweightProgressionTier);
    }
    map['is_deadlift'] = Variable<bool>(isDeadlift);
    map['is_compound'] = Variable<bool>(isCompound);
    return map;
  }

  ExerciseRowsCompanion toCompanion(bool nullToAbsent) {
    return ExerciseRowsCompanion(
      id: Value(id),
      name: Value(name),
      primaryMuscle: Value(primaryMuscle),
      secondaryMusclesCsv: Value(secondaryMusclesCsv),
      equipmentNeeded: Value(equipmentNeeded),
      difficulty: Value(difficulty),
      bodyweightProgressionTier:
          bodyweightProgressionTier == null && nullToAbsent
              ? const Value.absent()
              : Value(bodyweightProgressionTier),
      isDeadlift: Value(isDeadlift),
      isCompound: Value(isCompound),
    );
  }

  factory ExerciseRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      primaryMuscle: serializer.fromJson<String>(json['primaryMuscle']),
      secondaryMusclesCsv:
          serializer.fromJson<String>(json['secondaryMusclesCsv']),
      equipmentNeeded: serializer.fromJson<String>(json['equipmentNeeded']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      bodyweightProgressionTier:
          serializer.fromJson<int?>(json['bodyweightProgressionTier']),
      isDeadlift: serializer.fromJson<bool>(json['isDeadlift']),
      isCompound: serializer.fromJson<bool>(json['isCompound']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'primaryMuscle': serializer.toJson<String>(primaryMuscle),
      'secondaryMusclesCsv': serializer.toJson<String>(secondaryMusclesCsv),
      'equipmentNeeded': serializer.toJson<String>(equipmentNeeded),
      'difficulty': serializer.toJson<String>(difficulty),
      'bodyweightProgressionTier':
          serializer.toJson<int?>(bodyweightProgressionTier),
      'isDeadlift': serializer.toJson<bool>(isDeadlift),
      'isCompound': serializer.toJson<bool>(isCompound),
    };
  }

  ExerciseRow copyWith(
          {String? id,
          String? name,
          String? primaryMuscle,
          String? secondaryMusclesCsv,
          String? equipmentNeeded,
          String? difficulty,
          Value<int?> bodyweightProgressionTier = const Value.absent(),
          bool? isDeadlift,
          bool? isCompound}) =>
      ExerciseRow(
        id: id ?? this.id,
        name: name ?? this.name,
        primaryMuscle: primaryMuscle ?? this.primaryMuscle,
        secondaryMusclesCsv: secondaryMusclesCsv ?? this.secondaryMusclesCsv,
        equipmentNeeded: equipmentNeeded ?? this.equipmentNeeded,
        difficulty: difficulty ?? this.difficulty,
        bodyweightProgressionTier: bodyweightProgressionTier.present
            ? bodyweightProgressionTier.value
            : this.bodyweightProgressionTier,
        isDeadlift: isDeadlift ?? this.isDeadlift,
        isCompound: isCompound ?? this.isCompound,
      );
  ExerciseRow copyWithCompanion(ExerciseRowsCompanion data) {
    return ExerciseRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      primaryMuscle: data.primaryMuscle.present
          ? data.primaryMuscle.value
          : this.primaryMuscle,
      secondaryMusclesCsv: data.secondaryMusclesCsv.present
          ? data.secondaryMusclesCsv.value
          : this.secondaryMusclesCsv,
      equipmentNeeded: data.equipmentNeeded.present
          ? data.equipmentNeeded.value
          : this.equipmentNeeded,
      difficulty:
          data.difficulty.present ? data.difficulty.value : this.difficulty,
      bodyweightProgressionTier: data.bodyweightProgressionTier.present
          ? data.bodyweightProgressionTier.value
          : this.bodyweightProgressionTier,
      isDeadlift:
          data.isDeadlift.present ? data.isDeadlift.value : this.isDeadlift,
      isCompound:
          data.isCompound.present ? data.isCompound.value : this.isCompound,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('primaryMuscle: $primaryMuscle, ')
          ..write('secondaryMusclesCsv: $secondaryMusclesCsv, ')
          ..write('equipmentNeeded: $equipmentNeeded, ')
          ..write('difficulty: $difficulty, ')
          ..write('bodyweightProgressionTier: $bodyweightProgressionTier, ')
          ..write('isDeadlift: $isDeadlift, ')
          ..write('isCompound: $isCompound')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      primaryMuscle,
      secondaryMusclesCsv,
      equipmentNeeded,
      difficulty,
      bodyweightProgressionTier,
      isDeadlift,
      isCompound);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.primaryMuscle == this.primaryMuscle &&
          other.secondaryMusclesCsv == this.secondaryMusclesCsv &&
          other.equipmentNeeded == this.equipmentNeeded &&
          other.difficulty == this.difficulty &&
          other.bodyweightProgressionTier == this.bodyweightProgressionTier &&
          other.isDeadlift == this.isDeadlift &&
          other.isCompound == this.isCompound);
}

class ExerciseRowsCompanion extends UpdateCompanion<ExerciseRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> primaryMuscle;
  final Value<String> secondaryMusclesCsv;
  final Value<String> equipmentNeeded;
  final Value<String> difficulty;
  final Value<int?> bodyweightProgressionTier;
  final Value<bool> isDeadlift;
  final Value<bool> isCompound;
  final Value<int> rowid;
  const ExerciseRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.primaryMuscle = const Value.absent(),
    this.secondaryMusclesCsv = const Value.absent(),
    this.equipmentNeeded = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.bodyweightProgressionTier = const Value.absent(),
    this.isDeadlift = const Value.absent(),
    this.isCompound = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseRowsCompanion.insert({
    required String id,
    required String name,
    required String primaryMuscle,
    required String secondaryMusclesCsv,
    required String equipmentNeeded,
    required String difficulty,
    this.bodyweightProgressionTier = const Value.absent(),
    this.isDeadlift = const Value.absent(),
    this.isCompound = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        primaryMuscle = Value(primaryMuscle),
        secondaryMusclesCsv = Value(secondaryMusclesCsv),
        equipmentNeeded = Value(equipmentNeeded),
        difficulty = Value(difficulty);
  static Insertable<ExerciseRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? primaryMuscle,
    Expression<String>? secondaryMusclesCsv,
    Expression<String>? equipmentNeeded,
    Expression<String>? difficulty,
    Expression<int>? bodyweightProgressionTier,
    Expression<bool>? isDeadlift,
    Expression<bool>? isCompound,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (primaryMuscle != null) 'primary_muscle': primaryMuscle,
      if (secondaryMusclesCsv != null)
        'secondary_muscles_csv': secondaryMusclesCsv,
      if (equipmentNeeded != null) 'equipment_needed': equipmentNeeded,
      if (difficulty != null) 'difficulty': difficulty,
      if (bodyweightProgressionTier != null)
        'bodyweight_progression_tier': bodyweightProgressionTier,
      if (isDeadlift != null) 'is_deadlift': isDeadlift,
      if (isCompound != null) 'is_compound': isCompound,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseRowsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? primaryMuscle,
      Value<String>? secondaryMusclesCsv,
      Value<String>? equipmentNeeded,
      Value<String>? difficulty,
      Value<int?>? bodyweightProgressionTier,
      Value<bool>? isDeadlift,
      Value<bool>? isCompound,
      Value<int>? rowid}) {
    return ExerciseRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      primaryMuscle: primaryMuscle ?? this.primaryMuscle,
      secondaryMusclesCsv: secondaryMusclesCsv ?? this.secondaryMusclesCsv,
      equipmentNeeded: equipmentNeeded ?? this.equipmentNeeded,
      difficulty: difficulty ?? this.difficulty,
      bodyweightProgressionTier:
          bodyweightProgressionTier ?? this.bodyweightProgressionTier,
      isDeadlift: isDeadlift ?? this.isDeadlift,
      isCompound: isCompound ?? this.isCompound,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (primaryMuscle.present) {
      map['primary_muscle'] = Variable<String>(primaryMuscle.value);
    }
    if (secondaryMusclesCsv.present) {
      map['secondary_muscles_csv'] =
          Variable<String>(secondaryMusclesCsv.value);
    }
    if (equipmentNeeded.present) {
      map['equipment_needed'] = Variable<String>(equipmentNeeded.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (bodyweightProgressionTier.present) {
      map['bodyweight_progression_tier'] =
          Variable<int>(bodyweightProgressionTier.value);
    }
    if (isDeadlift.present) {
      map['is_deadlift'] = Variable<bool>(isDeadlift.value);
    }
    if (isCompound.present) {
      map['is_compound'] = Variable<bool>(isCompound.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('primaryMuscle: $primaryMuscle, ')
          ..write('secondaryMusclesCsv: $secondaryMusclesCsv, ')
          ..write('equipmentNeeded: $equipmentNeeded, ')
          ..write('difficulty: $difficulty, ')
          ..write('bodyweightProgressionTier: $bodyweightProgressionTier, ')
          ..write('isDeadlift: $isDeadlift, ')
          ..write('isCompound: $isCompound, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MuscleLedgerRowsTable extends MuscleLedgerRows
    with TableInfo<$MuscleLedgerRowsTable, MuscleLedgerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MuscleLedgerRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _muscleGroupMeta =
      const VerificationMeta('muscleGroup');
  @override
  late final GeneratedColumn<String> muscleGroup = GeneratedColumn<String>(
      'muscle_group', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _weekStartDateMeta =
      const VerificationMeta('weekStartDate');
  @override
  late final GeneratedColumn<DateTime> weekStartDate =
      GeneratedColumn<DateTime>('week_start_date', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _completedSetsMeta =
      const VerificationMeta('completedSets');
  @override
  late final GeneratedColumn<double> completedSets = GeneratedColumn<double>(
      'completed_sets', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _bonusSetsMeta =
      const VerificationMeta('bonusSets');
  @override
  late final GeneratedColumn<double> bonusSets = GeneratedColumn<double>(
      'bonus_sets', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _targetSetsMeta =
      const VerificationMeta('targetSets');
  @override
  late final GeneratedColumn<double> targetSets = GeneratedColumn<double>(
      'target_sets', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _carriedForwardSetsMeta =
      const VerificationMeta('carriedForwardSets');
  @override
  late final GeneratedColumn<double> carriedForwardSets =
      GeneratedColumn<double>('carried_forward_sets', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  static const VerificationMeta _lastTrainedDateMeta =
      const VerificationMeta('lastTrainedDate');
  @override
  late final GeneratedColumn<DateTime> lastTrainedDate =
      GeneratedColumn<DateTime>('last_trained_date', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        muscleGroup,
        weekStartDate,
        completedSets,
        bonusSets,
        targetSets,
        carriedForwardSets,
        lastTrainedDate
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'muscle_ledger_rows';
  @override
  VerificationContext validateIntegrity(Insertable<MuscleLedgerRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('muscle_group')) {
      context.handle(
          _muscleGroupMeta,
          muscleGroup.isAcceptableOrUnknown(
              data['muscle_group']!, _muscleGroupMeta));
    } else if (isInserting) {
      context.missing(_muscleGroupMeta);
    }
    if (data.containsKey('week_start_date')) {
      context.handle(
          _weekStartDateMeta,
          weekStartDate.isAcceptableOrUnknown(
              data['week_start_date']!, _weekStartDateMeta));
    } else if (isInserting) {
      context.missing(_weekStartDateMeta);
    }
    if (data.containsKey('completed_sets')) {
      context.handle(
          _completedSetsMeta,
          completedSets.isAcceptableOrUnknown(
              data['completed_sets']!, _completedSetsMeta));
    }
    if (data.containsKey('bonus_sets')) {
      context.handle(_bonusSetsMeta,
          bonusSets.isAcceptableOrUnknown(data['bonus_sets']!, _bonusSetsMeta));
    }
    if (data.containsKey('target_sets')) {
      context.handle(
          _targetSetsMeta,
          targetSets.isAcceptableOrUnknown(
              data['target_sets']!, _targetSetsMeta));
    } else if (isInserting) {
      context.missing(_targetSetsMeta);
    }
    if (data.containsKey('carried_forward_sets')) {
      context.handle(
          _carriedForwardSetsMeta,
          carriedForwardSets.isAcceptableOrUnknown(
              data['carried_forward_sets']!, _carriedForwardSetsMeta));
    }
    if (data.containsKey('last_trained_date')) {
      context.handle(
          _lastTrainedDateMeta,
          lastTrainedDate.isAcceptableOrUnknown(
              data['last_trained_date']!, _lastTrainedDateMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {muscleGroup};
  @override
  MuscleLedgerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MuscleLedgerRow(
      muscleGroup: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}muscle_group'])!,
      weekStartDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}week_start_date'])!,
      completedSets: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}completed_sets'])!,
      bonusSets: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}bonus_sets'])!,
      targetSets: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}target_sets'])!,
      carriedForwardSets: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}carried_forward_sets'])!,
      lastTrainedDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_trained_date']),
    );
  }

  @override
  $MuscleLedgerRowsTable createAlias(String alias) {
    return $MuscleLedgerRowsTable(attachedDatabase, alias);
  }
}

class MuscleLedgerRow extends DataClass implements Insertable<MuscleLedgerRow> {
  final String muscleGroup;
  final DateTime weekStartDate;
  final double completedSets;
  final double bonusSets;
  final double targetSets;
  final double carriedForwardSets;
  final DateTime? lastTrainedDate;
  const MuscleLedgerRow(
      {required this.muscleGroup,
      required this.weekStartDate,
      required this.completedSets,
      required this.bonusSets,
      required this.targetSets,
      required this.carriedForwardSets,
      this.lastTrainedDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['muscle_group'] = Variable<String>(muscleGroup);
    map['week_start_date'] = Variable<DateTime>(weekStartDate);
    map['completed_sets'] = Variable<double>(completedSets);
    map['bonus_sets'] = Variable<double>(bonusSets);
    map['target_sets'] = Variable<double>(targetSets);
    map['carried_forward_sets'] = Variable<double>(carriedForwardSets);
    if (!nullToAbsent || lastTrainedDate != null) {
      map['last_trained_date'] = Variable<DateTime>(lastTrainedDate);
    }
    return map;
  }

  MuscleLedgerRowsCompanion toCompanion(bool nullToAbsent) {
    return MuscleLedgerRowsCompanion(
      muscleGroup: Value(muscleGroup),
      weekStartDate: Value(weekStartDate),
      completedSets: Value(completedSets),
      bonusSets: Value(bonusSets),
      targetSets: Value(targetSets),
      carriedForwardSets: Value(carriedForwardSets),
      lastTrainedDate: lastTrainedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastTrainedDate),
    );
  }

  factory MuscleLedgerRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MuscleLedgerRow(
      muscleGroup: serializer.fromJson<String>(json['muscleGroup']),
      weekStartDate: serializer.fromJson<DateTime>(json['weekStartDate']),
      completedSets: serializer.fromJson<double>(json['completedSets']),
      bonusSets: serializer.fromJson<double>(json['bonusSets']),
      targetSets: serializer.fromJson<double>(json['targetSets']),
      carriedForwardSets:
          serializer.fromJson<double>(json['carriedForwardSets']),
      lastTrainedDate: serializer.fromJson<DateTime?>(json['lastTrainedDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'muscleGroup': serializer.toJson<String>(muscleGroup),
      'weekStartDate': serializer.toJson<DateTime>(weekStartDate),
      'completedSets': serializer.toJson<double>(completedSets),
      'bonusSets': serializer.toJson<double>(bonusSets),
      'targetSets': serializer.toJson<double>(targetSets),
      'carriedForwardSets': serializer.toJson<double>(carriedForwardSets),
      'lastTrainedDate': serializer.toJson<DateTime?>(lastTrainedDate),
    };
  }

  MuscleLedgerRow copyWith(
          {String? muscleGroup,
          DateTime? weekStartDate,
          double? completedSets,
          double? bonusSets,
          double? targetSets,
          double? carriedForwardSets,
          Value<DateTime?> lastTrainedDate = const Value.absent()}) =>
      MuscleLedgerRow(
        muscleGroup: muscleGroup ?? this.muscleGroup,
        weekStartDate: weekStartDate ?? this.weekStartDate,
        completedSets: completedSets ?? this.completedSets,
        bonusSets: bonusSets ?? this.bonusSets,
        targetSets: targetSets ?? this.targetSets,
        carriedForwardSets: carriedForwardSets ?? this.carriedForwardSets,
        lastTrainedDate: lastTrainedDate.present
            ? lastTrainedDate.value
            : this.lastTrainedDate,
      );
  MuscleLedgerRow copyWithCompanion(MuscleLedgerRowsCompanion data) {
    return MuscleLedgerRow(
      muscleGroup:
          data.muscleGroup.present ? data.muscleGroup.value : this.muscleGroup,
      weekStartDate: data.weekStartDate.present
          ? data.weekStartDate.value
          : this.weekStartDate,
      completedSets: data.completedSets.present
          ? data.completedSets.value
          : this.completedSets,
      bonusSets: data.bonusSets.present ? data.bonusSets.value : this.bonusSets,
      targetSets:
          data.targetSets.present ? data.targetSets.value : this.targetSets,
      carriedForwardSets: data.carriedForwardSets.present
          ? data.carriedForwardSets.value
          : this.carriedForwardSets,
      lastTrainedDate: data.lastTrainedDate.present
          ? data.lastTrainedDate.value
          : this.lastTrainedDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MuscleLedgerRow(')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('weekStartDate: $weekStartDate, ')
          ..write('completedSets: $completedSets, ')
          ..write('bonusSets: $bonusSets, ')
          ..write('targetSets: $targetSets, ')
          ..write('carriedForwardSets: $carriedForwardSets, ')
          ..write('lastTrainedDate: $lastTrainedDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(muscleGroup, weekStartDate, completedSets,
      bonusSets, targetSets, carriedForwardSets, lastTrainedDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MuscleLedgerRow &&
          other.muscleGroup == this.muscleGroup &&
          other.weekStartDate == this.weekStartDate &&
          other.completedSets == this.completedSets &&
          other.bonusSets == this.bonusSets &&
          other.targetSets == this.targetSets &&
          other.carriedForwardSets == this.carriedForwardSets &&
          other.lastTrainedDate == this.lastTrainedDate);
}

class MuscleLedgerRowsCompanion extends UpdateCompanion<MuscleLedgerRow> {
  final Value<String> muscleGroup;
  final Value<DateTime> weekStartDate;
  final Value<double> completedSets;
  final Value<double> bonusSets;
  final Value<double> targetSets;
  final Value<double> carriedForwardSets;
  final Value<DateTime?> lastTrainedDate;
  final Value<int> rowid;
  const MuscleLedgerRowsCompanion({
    this.muscleGroup = const Value.absent(),
    this.weekStartDate = const Value.absent(),
    this.completedSets = const Value.absent(),
    this.bonusSets = const Value.absent(),
    this.targetSets = const Value.absent(),
    this.carriedForwardSets = const Value.absent(),
    this.lastTrainedDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MuscleLedgerRowsCompanion.insert({
    required String muscleGroup,
    required DateTime weekStartDate,
    this.completedSets = const Value.absent(),
    this.bonusSets = const Value.absent(),
    required double targetSets,
    this.carriedForwardSets = const Value.absent(),
    this.lastTrainedDate = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : muscleGroup = Value(muscleGroup),
        weekStartDate = Value(weekStartDate),
        targetSets = Value(targetSets);
  static Insertable<MuscleLedgerRow> custom({
    Expression<String>? muscleGroup,
    Expression<DateTime>? weekStartDate,
    Expression<double>? completedSets,
    Expression<double>? bonusSets,
    Expression<double>? targetSets,
    Expression<double>? carriedForwardSets,
    Expression<DateTime>? lastTrainedDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (muscleGroup != null) 'muscle_group': muscleGroup,
      if (weekStartDate != null) 'week_start_date': weekStartDate,
      if (completedSets != null) 'completed_sets': completedSets,
      if (bonusSets != null) 'bonus_sets': bonusSets,
      if (targetSets != null) 'target_sets': targetSets,
      if (carriedForwardSets != null)
        'carried_forward_sets': carriedForwardSets,
      if (lastTrainedDate != null) 'last_trained_date': lastTrainedDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MuscleLedgerRowsCompanion copyWith(
      {Value<String>? muscleGroup,
      Value<DateTime>? weekStartDate,
      Value<double>? completedSets,
      Value<double>? bonusSets,
      Value<double>? targetSets,
      Value<double>? carriedForwardSets,
      Value<DateTime?>? lastTrainedDate,
      Value<int>? rowid}) {
    return MuscleLedgerRowsCompanion(
      muscleGroup: muscleGroup ?? this.muscleGroup,
      weekStartDate: weekStartDate ?? this.weekStartDate,
      completedSets: completedSets ?? this.completedSets,
      bonusSets: bonusSets ?? this.bonusSets,
      targetSets: targetSets ?? this.targetSets,
      carriedForwardSets: carriedForwardSets ?? this.carriedForwardSets,
      lastTrainedDate: lastTrainedDate ?? this.lastTrainedDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (muscleGroup.present) {
      map['muscle_group'] = Variable<String>(muscleGroup.value);
    }
    if (weekStartDate.present) {
      map['week_start_date'] = Variable<DateTime>(weekStartDate.value);
    }
    if (completedSets.present) {
      map['completed_sets'] = Variable<double>(completedSets.value);
    }
    if (bonusSets.present) {
      map['bonus_sets'] = Variable<double>(bonusSets.value);
    }
    if (targetSets.present) {
      map['target_sets'] = Variable<double>(targetSets.value);
    }
    if (carriedForwardSets.present) {
      map['carried_forward_sets'] = Variable<double>(carriedForwardSets.value);
    }
    if (lastTrainedDate.present) {
      map['last_trained_date'] = Variable<DateTime>(lastTrainedDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MuscleLedgerRowsCompanion(')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('weekStartDate: $weekStartDate, ')
          ..write('completedSets: $completedSets, ')
          ..write('bonusSets: $bonusSets, ')
          ..write('targetSets: $targetSets, ')
          ..write('carriedForwardSets: $carriedForwardSets, ')
          ..write('lastTrainedDate: $lastTrainedDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyMuscleStatusRowsTable extends DailyMuscleStatusRows
    with TableInfo<$DailyMuscleStatusRowsTable, DailyMuscleStatusRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyMuscleStatusRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta =
      const VerificationMeta('dateKey');
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
      'date_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _muscleGroupMeta =
      const VerificationMeta('muscleGroup');
  @override
  late final GeneratedColumn<String> muscleGroup = GeneratedColumn<String>(
      'muscle_group', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _setsLoggedMeta =
      const VerificationMeta('setsLogged');
  @override
  late final GeneratedColumn<double> setsLogged = GeneratedColumn<double>(
      'sets_logged', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _setsScheduledMeta =
      const VerificationMeta('setsScheduled');
  @override
  late final GeneratedColumn<double> setsScheduled = GeneratedColumn<double>(
      'sets_scheduled', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  @override
  List<GeneratedColumn> get $columns =>
      [dateKey, date, muscleGroup, status, setsLogged, setsScheduled];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_muscle_status_rows';
  @override
  VerificationContext validateIntegrity(
      Insertable<DailyMuscleStatusRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(_dateKeyMeta,
          dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta));
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('muscle_group')) {
      context.handle(
          _muscleGroupMeta,
          muscleGroup.isAcceptableOrUnknown(
              data['muscle_group']!, _muscleGroupMeta));
    } else if (isInserting) {
      context.missing(_muscleGroupMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('sets_logged')) {
      context.handle(
          _setsLoggedMeta,
          setsLogged.isAcceptableOrUnknown(
              data['sets_logged']!, _setsLoggedMeta));
    }
    if (data.containsKey('sets_scheduled')) {
      context.handle(
          _setsScheduledMeta,
          setsScheduled.isAcceptableOrUnknown(
              data['sets_scheduled']!, _setsScheduledMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey, muscleGroup};
  @override
  DailyMuscleStatusRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyMuscleStatusRow(
      dateKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date_key'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      muscleGroup: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}muscle_group'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      setsLogged: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}sets_logged'])!,
      setsScheduled: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}sets_scheduled'])!,
    );
  }

  @override
  $DailyMuscleStatusRowsTable createAlias(String alias) {
    return $DailyMuscleStatusRowsTable(attachedDatabase, alias);
  }
}

class DailyMuscleStatusRow extends DataClass
    implements Insertable<DailyMuscleStatusRow> {
  final String dateKey;
  final DateTime date;
  final String muscleGroup;
  final String status;
  final double setsLogged;
  final double setsScheduled;
  const DailyMuscleStatusRow(
      {required this.dateKey,
      required this.date,
      required this.muscleGroup,
      required this.status,
      required this.setsLogged,
      required this.setsScheduled});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<String>(dateKey);
    map['date'] = Variable<DateTime>(date);
    map['muscle_group'] = Variable<String>(muscleGroup);
    map['status'] = Variable<String>(status);
    map['sets_logged'] = Variable<double>(setsLogged);
    map['sets_scheduled'] = Variable<double>(setsScheduled);
    return map;
  }

  DailyMuscleStatusRowsCompanion toCompanion(bool nullToAbsent) {
    return DailyMuscleStatusRowsCompanion(
      dateKey: Value(dateKey),
      date: Value(date),
      muscleGroup: Value(muscleGroup),
      status: Value(status),
      setsLogged: Value(setsLogged),
      setsScheduled: Value(setsScheduled),
    );
  }

  factory DailyMuscleStatusRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyMuscleStatusRow(
      dateKey: serializer.fromJson<String>(json['dateKey']),
      date: serializer.fromJson<DateTime>(json['date']),
      muscleGroup: serializer.fromJson<String>(json['muscleGroup']),
      status: serializer.fromJson<String>(json['status']),
      setsLogged: serializer.fromJson<double>(json['setsLogged']),
      setsScheduled: serializer.fromJson<double>(json['setsScheduled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<String>(dateKey),
      'date': serializer.toJson<DateTime>(date),
      'muscleGroup': serializer.toJson<String>(muscleGroup),
      'status': serializer.toJson<String>(status),
      'setsLogged': serializer.toJson<double>(setsLogged),
      'setsScheduled': serializer.toJson<double>(setsScheduled),
    };
  }

  DailyMuscleStatusRow copyWith(
          {String? dateKey,
          DateTime? date,
          String? muscleGroup,
          String? status,
          double? setsLogged,
          double? setsScheduled}) =>
      DailyMuscleStatusRow(
        dateKey: dateKey ?? this.dateKey,
        date: date ?? this.date,
        muscleGroup: muscleGroup ?? this.muscleGroup,
        status: status ?? this.status,
        setsLogged: setsLogged ?? this.setsLogged,
        setsScheduled: setsScheduled ?? this.setsScheduled,
      );
  DailyMuscleStatusRow copyWithCompanion(DailyMuscleStatusRowsCompanion data) {
    return DailyMuscleStatusRow(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      date: data.date.present ? data.date.value : this.date,
      muscleGroup:
          data.muscleGroup.present ? data.muscleGroup.value : this.muscleGroup,
      status: data.status.present ? data.status.value : this.status,
      setsLogged:
          data.setsLogged.present ? data.setsLogged.value : this.setsLogged,
      setsScheduled: data.setsScheduled.present
          ? data.setsScheduled.value
          : this.setsScheduled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyMuscleStatusRow(')
          ..write('dateKey: $dateKey, ')
          ..write('date: $date, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('status: $status, ')
          ..write('setsLogged: $setsLogged, ')
          ..write('setsScheduled: $setsScheduled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      dateKey, date, muscleGroup, status, setsLogged, setsScheduled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyMuscleStatusRow &&
          other.dateKey == this.dateKey &&
          other.date == this.date &&
          other.muscleGroup == this.muscleGroup &&
          other.status == this.status &&
          other.setsLogged == this.setsLogged &&
          other.setsScheduled == this.setsScheduled);
}

class DailyMuscleStatusRowsCompanion
    extends UpdateCompanion<DailyMuscleStatusRow> {
  final Value<String> dateKey;
  final Value<DateTime> date;
  final Value<String> muscleGroup;
  final Value<String> status;
  final Value<double> setsLogged;
  final Value<double> setsScheduled;
  final Value<int> rowid;
  const DailyMuscleStatusRowsCompanion({
    this.dateKey = const Value.absent(),
    this.date = const Value.absent(),
    this.muscleGroup = const Value.absent(),
    this.status = const Value.absent(),
    this.setsLogged = const Value.absent(),
    this.setsScheduled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyMuscleStatusRowsCompanion.insert({
    required String dateKey,
    required DateTime date,
    required String muscleGroup,
    required String status,
    this.setsLogged = const Value.absent(),
    this.setsScheduled = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : dateKey = Value(dateKey),
        date = Value(date),
        muscleGroup = Value(muscleGroup),
        status = Value(status);
  static Insertable<DailyMuscleStatusRow> custom({
    Expression<String>? dateKey,
    Expression<DateTime>? date,
    Expression<String>? muscleGroup,
    Expression<String>? status,
    Expression<double>? setsLogged,
    Expression<double>? setsScheduled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (date != null) 'date': date,
      if (muscleGroup != null) 'muscle_group': muscleGroup,
      if (status != null) 'status': status,
      if (setsLogged != null) 'sets_logged': setsLogged,
      if (setsScheduled != null) 'sets_scheduled': setsScheduled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyMuscleStatusRowsCompanion copyWith(
      {Value<String>? dateKey,
      Value<DateTime>? date,
      Value<String>? muscleGroup,
      Value<String>? status,
      Value<double>? setsLogged,
      Value<double>? setsScheduled,
      Value<int>? rowid}) {
    return DailyMuscleStatusRowsCompanion(
      dateKey: dateKey ?? this.dateKey,
      date: date ?? this.date,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      status: status ?? this.status,
      setsLogged: setsLogged ?? this.setsLogged,
      setsScheduled: setsScheduled ?? this.setsScheduled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (muscleGroup.present) {
      map['muscle_group'] = Variable<String>(muscleGroup.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (setsLogged.present) {
      map['sets_logged'] = Variable<double>(setsLogged.value);
    }
    if (setsScheduled.present) {
      map['sets_scheduled'] = Variable<double>(setsScheduled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyMuscleStatusRowsCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('date: $date, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('status: $status, ')
          ..write('setsLogged: $setsLogged, ')
          ..write('setsScheduled: $setsScheduled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSessionRowsTable extends WorkoutSessionRows
    with TableInfo<$WorkoutSessionRowsTable, WorkoutSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _equipmentContextMeta =
      const VerificationMeta('equipmentContext');
  @override
  late final GeneratedColumn<String> equipmentContext = GeneratedColumn<String>(
      'equipment_context', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [id, date, equipmentContext, notes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_session_rows';
  @override
  VerificationContext validateIntegrity(Insertable<WorkoutSessionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('equipment_context')) {
      context.handle(
          _equipmentContextMeta,
          equipmentContext.isAcceptableOrUnknown(
              data['equipment_context']!, _equipmentContextMeta));
    } else if (isInserting) {
      context.missing(_equipmentContextMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSessionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      equipmentContext: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}equipment_context'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
    );
  }

  @override
  $WorkoutSessionRowsTable createAlias(String alias) {
    return $WorkoutSessionRowsTable(attachedDatabase, alias);
  }
}

class WorkoutSessionRow extends DataClass
    implements Insertable<WorkoutSessionRow> {
  final String id;
  final DateTime date;
  final String equipmentContext;
  final String? notes;
  const WorkoutSessionRow(
      {required this.id,
      required this.date,
      required this.equipmentContext,
      this.notes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<DateTime>(date);
    map['equipment_context'] = Variable<String>(equipmentContext);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  WorkoutSessionRowsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionRowsCompanion(
      id: Value(id),
      date: Value(date),
      equipmentContext: Value(equipmentContext),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
    );
  }

  factory WorkoutSessionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSessionRow(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      equipmentContext: serializer.fromJson<String>(json['equipmentContext']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<DateTime>(date),
      'equipmentContext': serializer.toJson<String>(equipmentContext),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  WorkoutSessionRow copyWith(
          {String? id,
          DateTime? date,
          String? equipmentContext,
          Value<String?> notes = const Value.absent()}) =>
      WorkoutSessionRow(
        id: id ?? this.id,
        date: date ?? this.date,
        equipmentContext: equipmentContext ?? this.equipmentContext,
        notes: notes.present ? notes.value : this.notes,
      );
  WorkoutSessionRow copyWithCompanion(WorkoutSessionRowsCompanion data) {
    return WorkoutSessionRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      equipmentContext: data.equipmentContext.present
          ? data.equipmentContext.value
          : this.equipmentContext,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('equipmentContext: $equipmentContext, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, equipmentContext, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSessionRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.equipmentContext == this.equipmentContext &&
          other.notes == this.notes);
}

class WorkoutSessionRowsCompanion extends UpdateCompanion<WorkoutSessionRow> {
  final Value<String> id;
  final Value<DateTime> date;
  final Value<String> equipmentContext;
  final Value<String?> notes;
  final Value<int> rowid;
  const WorkoutSessionRowsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.equipmentContext = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSessionRowsCompanion.insert({
    required String id,
    required DateTime date,
    required String equipmentContext,
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        equipmentContext = Value(equipmentContext);
  static Insertable<WorkoutSessionRow> custom({
    Expression<String>? id,
    Expression<DateTime>? date,
    Expression<String>? equipmentContext,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (equipmentContext != null) 'equipment_context': equipmentContext,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSessionRowsCompanion copyWith(
      {Value<String>? id,
      Value<DateTime>? date,
      Value<String>? equipmentContext,
      Value<String?>? notes,
      Value<int>? rowid}) {
    return WorkoutSessionRowsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      equipmentContext: equipmentContext ?? this.equipmentContext,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (equipmentContext.present) {
      map['equipment_context'] = Variable<String>(equipmentContext.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionRowsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('equipmentContext: $equipmentContext, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionExerciseRowsTable extends SessionExerciseRows
    with TableInfo<$SessionExerciseRowsTable, SessionExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionExerciseRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _sessionIdMeta =
      const VerificationMeta('sessionId');
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
      'session_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _exerciseIdMeta =
      const VerificationMeta('exerciseId');
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
      'exercise_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, sessionId, exerciseId, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_exercise_rows';
  @override
  VerificationContext validateIntegrity(Insertable<SessionExerciseRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(_sessionIdMeta,
          sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta));
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
          _exerciseIdMeta,
          exerciseId.isAcceptableOrUnknown(
              data['exercise_id']!, _exerciseIdMeta));
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionExerciseRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      sessionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}session_id'])!,
      exerciseId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}exercise_id'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $SessionExerciseRowsTable createAlias(String alias) {
    return $SessionExerciseRowsTable(attachedDatabase, alias);
  }
}

class SessionExerciseRow extends DataClass
    implements Insertable<SessionExerciseRow> {
  final int id;
  final String sessionId;
  final String exerciseId;
  final int sortOrder;
  const SessionExerciseRow(
      {required this.id,
      required this.sessionId,
      required this.exerciseId,
      required this.sortOrder});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  SessionExerciseRowsCompanion toCompanion(bool nullToAbsent) {
    return SessionExerciseRowsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      exerciseId: Value(exerciseId),
      sortOrder: Value(sortOrder),
    );
  }

  factory SessionExerciseRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionExerciseRow(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  SessionExerciseRow copyWith(
          {int? id, String? sessionId, String? exerciseId, int? sortOrder}) =>
      SessionExerciseRow(
        id: id ?? this.id,
        sessionId: sessionId ?? this.sessionId,
        exerciseId: exerciseId ?? this.exerciseId,
        sortOrder: sortOrder ?? this.sortOrder,
      );
  SessionExerciseRow copyWithCompanion(SessionExerciseRowsCompanion data) {
    return SessionExerciseRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      exerciseId:
          data.exerciseId.present ? data.exerciseId.value : this.exerciseId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionExerciseRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sessionId, exerciseId, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionExerciseRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.exerciseId == this.exerciseId &&
          other.sortOrder == this.sortOrder);
}

class SessionExerciseRowsCompanion extends UpdateCompanion<SessionExerciseRow> {
  final Value<int> id;
  final Value<String> sessionId;
  final Value<String> exerciseId;
  final Value<int> sortOrder;
  const SessionExerciseRowsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  SessionExerciseRowsCompanion.insert({
    this.id = const Value.absent(),
    required String sessionId,
    required String exerciseId,
    required int sortOrder,
  })  : sessionId = Value(sessionId),
        exerciseId = Value(exerciseId),
        sortOrder = Value(sortOrder);
  static Insertable<SessionExerciseRow> custom({
    Expression<int>? id,
    Expression<String>? sessionId,
    Expression<String>? exerciseId,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  SessionExerciseRowsCompanion copyWith(
      {Value<int>? id,
      Value<String>? sessionId,
      Value<String>? exerciseId,
      Value<int>? sortOrder}) {
    return SessionExerciseRowsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      exerciseId: exerciseId ?? this.exerciseId,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionExerciseRowsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $LoggedSetRowsTable extends LoggedSetRows
    with TableInfo<$LoggedSetRowsTable, LoggedSetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoggedSetRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _sessionExerciseIdMeta =
      const VerificationMeta('sessionExerciseId');
  @override
  late final GeneratedColumn<int> sessionExerciseId = GeneratedColumn<int>(
      'session_exercise_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _setIndexMeta =
      const VerificationMeta('setIndex');
  @override
  late final GeneratedColumn<int> setIndex = GeneratedColumn<int>(
      'set_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
      'reps', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _weightKgMeta =
      const VerificationMeta('weightKg');
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
      'weight_kg', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _rpeMeta = const VerificationMeta('rpe');
  @override
  late final GeneratedColumn<double> rpe = GeneratedColumn<double>(
      'rpe', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, sessionExerciseId, setIndex, reps, weightKg, rpe];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'logged_set_rows';
  @override
  VerificationContext validateIntegrity(Insertable<LoggedSetRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_exercise_id')) {
      context.handle(
          _sessionExerciseIdMeta,
          sessionExerciseId.isAcceptableOrUnknown(
              data['session_exercise_id']!, _sessionExerciseIdMeta));
    } else if (isInserting) {
      context.missing(_sessionExerciseIdMeta);
    }
    if (data.containsKey('set_index')) {
      context.handle(_setIndexMeta,
          setIndex.isAcceptableOrUnknown(data['set_index']!, _setIndexMeta));
    } else if (isInserting) {
      context.missing(_setIndexMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
          _repsMeta, reps.isAcceptableOrUnknown(data['reps']!, _repsMeta));
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(_weightKgMeta,
          weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta));
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('rpe')) {
      context.handle(
          _rpeMeta, rpe.isAcceptableOrUnknown(data['rpe']!, _rpeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoggedSetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoggedSetRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      sessionExerciseId: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}session_exercise_id'])!,
      setIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}set_index'])!,
      reps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reps'])!,
      weightKg: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}weight_kg'])!,
      rpe: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rpe']),
    );
  }

  @override
  $LoggedSetRowsTable createAlias(String alias) {
    return $LoggedSetRowsTable(attachedDatabase, alias);
  }
}

class LoggedSetRow extends DataClass implements Insertable<LoggedSetRow> {
  final int id;
  final int sessionExerciseId;
  final int setIndex;
  final int reps;
  final double weightKg;
  final double? rpe;
  const LoggedSetRow(
      {required this.id,
      required this.sessionExerciseId,
      required this.setIndex,
      required this.reps,
      required this.weightKg,
      this.rpe});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_exercise_id'] = Variable<int>(sessionExerciseId);
    map['set_index'] = Variable<int>(setIndex);
    map['reps'] = Variable<int>(reps);
    map['weight_kg'] = Variable<double>(weightKg);
    if (!nullToAbsent || rpe != null) {
      map['rpe'] = Variable<double>(rpe);
    }
    return map;
  }

  LoggedSetRowsCompanion toCompanion(bool nullToAbsent) {
    return LoggedSetRowsCompanion(
      id: Value(id),
      sessionExerciseId: Value(sessionExerciseId),
      setIndex: Value(setIndex),
      reps: Value(reps),
      weightKg: Value(weightKg),
      rpe: rpe == null && nullToAbsent ? const Value.absent() : Value(rpe),
    );
  }

  factory LoggedSetRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoggedSetRow(
      id: serializer.fromJson<int>(json['id']),
      sessionExerciseId: serializer.fromJson<int>(json['sessionExerciseId']),
      setIndex: serializer.fromJson<int>(json['setIndex']),
      reps: serializer.fromJson<int>(json['reps']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      rpe: serializer.fromJson<double?>(json['rpe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionExerciseId': serializer.toJson<int>(sessionExerciseId),
      'setIndex': serializer.toJson<int>(setIndex),
      'reps': serializer.toJson<int>(reps),
      'weightKg': serializer.toJson<double>(weightKg),
      'rpe': serializer.toJson<double?>(rpe),
    };
  }

  LoggedSetRow copyWith(
          {int? id,
          int? sessionExerciseId,
          int? setIndex,
          int? reps,
          double? weightKg,
          Value<double?> rpe = const Value.absent()}) =>
      LoggedSetRow(
        id: id ?? this.id,
        sessionExerciseId: sessionExerciseId ?? this.sessionExerciseId,
        setIndex: setIndex ?? this.setIndex,
        reps: reps ?? this.reps,
        weightKg: weightKg ?? this.weightKg,
        rpe: rpe.present ? rpe.value : this.rpe,
      );
  LoggedSetRow copyWithCompanion(LoggedSetRowsCompanion data) {
    return LoggedSetRow(
      id: data.id.present ? data.id.value : this.id,
      sessionExerciseId: data.sessionExerciseId.present
          ? data.sessionExerciseId.value
          : this.sessionExerciseId,
      setIndex: data.setIndex.present ? data.setIndex.value : this.setIndex,
      reps: data.reps.present ? data.reps.value : this.reps,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      rpe: data.rpe.present ? data.rpe.value : this.rpe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoggedSetRow(')
          ..write('id: $id, ')
          ..write('sessionExerciseId: $sessionExerciseId, ')
          ..write('setIndex: $setIndex, ')
          ..write('reps: $reps, ')
          ..write('weightKg: $weightKg, ')
          ..write('rpe: $rpe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sessionExerciseId, setIndex, reps, weightKg, rpe);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoggedSetRow &&
          other.id == this.id &&
          other.sessionExerciseId == this.sessionExerciseId &&
          other.setIndex == this.setIndex &&
          other.reps == this.reps &&
          other.weightKg == this.weightKg &&
          other.rpe == this.rpe);
}

class LoggedSetRowsCompanion extends UpdateCompanion<LoggedSetRow> {
  final Value<int> id;
  final Value<int> sessionExerciseId;
  final Value<int> setIndex;
  final Value<int> reps;
  final Value<double> weightKg;
  final Value<double?> rpe;
  const LoggedSetRowsCompanion({
    this.id = const Value.absent(),
    this.sessionExerciseId = const Value.absent(),
    this.setIndex = const Value.absent(),
    this.reps = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.rpe = const Value.absent(),
  });
  LoggedSetRowsCompanion.insert({
    this.id = const Value.absent(),
    required int sessionExerciseId,
    required int setIndex,
    required int reps,
    required double weightKg,
    this.rpe = const Value.absent(),
  })  : sessionExerciseId = Value(sessionExerciseId),
        setIndex = Value(setIndex),
        reps = Value(reps),
        weightKg = Value(weightKg);
  static Insertable<LoggedSetRow> custom({
    Expression<int>? id,
    Expression<int>? sessionExerciseId,
    Expression<int>? setIndex,
    Expression<int>? reps,
    Expression<double>? weightKg,
    Expression<double>? rpe,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionExerciseId != null) 'session_exercise_id': sessionExerciseId,
      if (setIndex != null) 'set_index': setIndex,
      if (reps != null) 'reps': reps,
      if (weightKg != null) 'weight_kg': weightKg,
      if (rpe != null) 'rpe': rpe,
    });
  }

  LoggedSetRowsCompanion copyWith(
      {Value<int>? id,
      Value<int>? sessionExerciseId,
      Value<int>? setIndex,
      Value<int>? reps,
      Value<double>? weightKg,
      Value<double?>? rpe}) {
    return LoggedSetRowsCompanion(
      id: id ?? this.id,
      sessionExerciseId: sessionExerciseId ?? this.sessionExerciseId,
      setIndex: setIndex ?? this.setIndex,
      reps: reps ?? this.reps,
      weightKg: weightKg ?? this.weightKg,
      rpe: rpe ?? this.rpe,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionExerciseId.present) {
      map['session_exercise_id'] = Variable<int>(sessionExerciseId.value);
    }
    if (setIndex.present) {
      map['set_index'] = Variable<int>(setIndex.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (rpe.present) {
      map['rpe'] = Variable<double>(rpe.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoggedSetRowsCompanion(')
          ..write('id: $id, ')
          ..write('sessionExerciseId: $sessionExerciseId, ')
          ..write('setIndex: $setIndex, ')
          ..write('reps: $reps, ')
          ..write('weightKg: $weightKg, ')
          ..write('rpe: $rpe')
          ..write(')'))
        .toString();
  }
}

class $ExtraActivityLogRowsTable extends ExtraActivityLogRows
    with TableInfo<$ExtraActivityLogRowsTable, ExtraActivityLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExtraActivityLogRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _activityTypeMeta =
      const VerificationMeta('activityType');
  @override
  late final GeneratedColumn<String> activityType = GeneratedColumn<String>(
      'activity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _muscleGroupTagMeta =
      const VerificationMeta('muscleGroupTag');
  @override
  late final GeneratedColumn<String> muscleGroupTag = GeneratedColumn<String>(
      'muscle_group_tag', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
      'quantity', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _bonusSetCreditMeta =
      const VerificationMeta('bonusSetCredit');
  @override
  late final GeneratedColumn<double> bonusSetCredit = GeneratedColumn<double>(
      'bonus_set_credit', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        date,
        activityType,
        description,
        muscleGroupTag,
        quantity,
        bonusSetCredit
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'extra_activity_log_rows';
  @override
  VerificationContext validateIntegrity(
      Insertable<ExtraActivityLogRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('activity_type')) {
      context.handle(
          _activityTypeMeta,
          activityType.isAcceptableOrUnknown(
              data['activity_type']!, _activityTypeMeta));
    } else if (isInserting) {
      context.missing(_activityTypeMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('muscle_group_tag')) {
      context.handle(
          _muscleGroupTagMeta,
          muscleGroupTag.isAcceptableOrUnknown(
              data['muscle_group_tag']!, _muscleGroupTagMeta));
    } else if (isInserting) {
      context.missing(_muscleGroupTagMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('bonus_set_credit')) {
      context.handle(
          _bonusSetCreditMeta,
          bonusSetCredit.isAcceptableOrUnknown(
              data['bonus_set_credit']!, _bonusSetCreditMeta));
    } else if (isInserting) {
      context.missing(_bonusSetCreditMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExtraActivityLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExtraActivityLogRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      activityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}activity_type'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      muscleGroupTag: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}muscle_group_tag'])!,
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantity'])!,
      bonusSetCredit: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}bonus_set_credit'])!,
    );
  }

  @override
  $ExtraActivityLogRowsTable createAlias(String alias) {
    return $ExtraActivityLogRowsTable(attachedDatabase, alias);
  }
}

class ExtraActivityLogRow extends DataClass
    implements Insertable<ExtraActivityLogRow> {
  final String id;
  final DateTime date;
  final String activityType;
  final String description;
  final String muscleGroupTag;
  final double quantity;
  final double bonusSetCredit;
  const ExtraActivityLogRow(
      {required this.id,
      required this.date,
      required this.activityType,
      required this.description,
      required this.muscleGroupTag,
      required this.quantity,
      required this.bonusSetCredit});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<DateTime>(date);
    map['activity_type'] = Variable<String>(activityType);
    map['description'] = Variable<String>(description);
    map['muscle_group_tag'] = Variable<String>(muscleGroupTag);
    map['quantity'] = Variable<double>(quantity);
    map['bonus_set_credit'] = Variable<double>(bonusSetCredit);
    return map;
  }

  ExtraActivityLogRowsCompanion toCompanion(bool nullToAbsent) {
    return ExtraActivityLogRowsCompanion(
      id: Value(id),
      date: Value(date),
      activityType: Value(activityType),
      description: Value(description),
      muscleGroupTag: Value(muscleGroupTag),
      quantity: Value(quantity),
      bonusSetCredit: Value(bonusSetCredit),
    );
  }

  factory ExtraActivityLogRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExtraActivityLogRow(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      activityType: serializer.fromJson<String>(json['activityType']),
      description: serializer.fromJson<String>(json['description']),
      muscleGroupTag: serializer.fromJson<String>(json['muscleGroupTag']),
      quantity: serializer.fromJson<double>(json['quantity']),
      bonusSetCredit: serializer.fromJson<double>(json['bonusSetCredit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<DateTime>(date),
      'activityType': serializer.toJson<String>(activityType),
      'description': serializer.toJson<String>(description),
      'muscleGroupTag': serializer.toJson<String>(muscleGroupTag),
      'quantity': serializer.toJson<double>(quantity),
      'bonusSetCredit': serializer.toJson<double>(bonusSetCredit),
    };
  }

  ExtraActivityLogRow copyWith(
          {String? id,
          DateTime? date,
          String? activityType,
          String? description,
          String? muscleGroupTag,
          double? quantity,
          double? bonusSetCredit}) =>
      ExtraActivityLogRow(
        id: id ?? this.id,
        date: date ?? this.date,
        activityType: activityType ?? this.activityType,
        description: description ?? this.description,
        muscleGroupTag: muscleGroupTag ?? this.muscleGroupTag,
        quantity: quantity ?? this.quantity,
        bonusSetCredit: bonusSetCredit ?? this.bonusSetCredit,
      );
  ExtraActivityLogRow copyWithCompanion(ExtraActivityLogRowsCompanion data) {
    return ExtraActivityLogRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      activityType: data.activityType.present
          ? data.activityType.value
          : this.activityType,
      description:
          data.description.present ? data.description.value : this.description,
      muscleGroupTag: data.muscleGroupTag.present
          ? data.muscleGroupTag.value
          : this.muscleGroupTag,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      bonusSetCredit: data.bonusSetCredit.present
          ? data.bonusSetCredit.value
          : this.bonusSetCredit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExtraActivityLogRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('activityType: $activityType, ')
          ..write('description: $description, ')
          ..write('muscleGroupTag: $muscleGroupTag, ')
          ..write('quantity: $quantity, ')
          ..write('bonusSetCredit: $bonusSetCredit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, activityType, description,
      muscleGroupTag, quantity, bonusSetCredit);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExtraActivityLogRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.activityType == this.activityType &&
          other.description == this.description &&
          other.muscleGroupTag == this.muscleGroupTag &&
          other.quantity == this.quantity &&
          other.bonusSetCredit == this.bonusSetCredit);
}

class ExtraActivityLogRowsCompanion
    extends UpdateCompanion<ExtraActivityLogRow> {
  final Value<String> id;
  final Value<DateTime> date;
  final Value<String> activityType;
  final Value<String> description;
  final Value<String> muscleGroupTag;
  final Value<double> quantity;
  final Value<double> bonusSetCredit;
  final Value<int> rowid;
  const ExtraActivityLogRowsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.activityType = const Value.absent(),
    this.description = const Value.absent(),
    this.muscleGroupTag = const Value.absent(),
    this.quantity = const Value.absent(),
    this.bonusSetCredit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExtraActivityLogRowsCompanion.insert({
    required String id,
    required DateTime date,
    required String activityType,
    required String description,
    required String muscleGroupTag,
    required double quantity,
    required double bonusSetCredit,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        activityType = Value(activityType),
        description = Value(description),
        muscleGroupTag = Value(muscleGroupTag),
        quantity = Value(quantity),
        bonusSetCredit = Value(bonusSetCredit);
  static Insertable<ExtraActivityLogRow> custom({
    Expression<String>? id,
    Expression<DateTime>? date,
    Expression<String>? activityType,
    Expression<String>? description,
    Expression<String>? muscleGroupTag,
    Expression<double>? quantity,
    Expression<double>? bonusSetCredit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (activityType != null) 'activity_type': activityType,
      if (description != null) 'description': description,
      if (muscleGroupTag != null) 'muscle_group_tag': muscleGroupTag,
      if (quantity != null) 'quantity': quantity,
      if (bonusSetCredit != null) 'bonus_set_credit': bonusSetCredit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExtraActivityLogRowsCompanion copyWith(
      {Value<String>? id,
      Value<DateTime>? date,
      Value<String>? activityType,
      Value<String>? description,
      Value<String>? muscleGroupTag,
      Value<double>? quantity,
      Value<double>? bonusSetCredit,
      Value<int>? rowid}) {
    return ExtraActivityLogRowsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      activityType: activityType ?? this.activityType,
      description: description ?? this.description,
      muscleGroupTag: muscleGroupTag ?? this.muscleGroupTag,
      quantity: quantity ?? this.quantity,
      bonusSetCredit: bonusSetCredit ?? this.bonusSetCredit,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (activityType.present) {
      map['activity_type'] = Variable<String>(activityType.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (muscleGroupTag.present) {
      map['muscle_group_tag'] = Variable<String>(muscleGroupTag.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (bonusSetCredit.present) {
      map['bonus_set_credit'] = Variable<double>(bonusSetCredit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExtraActivityLogRowsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('activityType: $activityType, ')
          ..write('description: $description, ')
          ..write('muscleGroupTag: $muscleGroupTag, ')
          ..write('quantity: $quantity, ')
          ..write('bonusSetCredit: $bonusSetCredit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardioSessionRowsTable extends CardioSessionRows
    with TableInfo<$CardioSessionRowsTable, CardioSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardioSessionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _durationMinutesMeta =
      const VerificationMeta('durationMinutes');
  @override
  late final GeneratedColumn<double> durationMinutes = GeneratedColumn<double>(
      'duration_minutes', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _distanceKmMeta =
      const VerificationMeta('distanceKm');
  @override
  late final GeneratedColumn<double> distanceKm = GeneratedColumn<double>(
      'distance_km', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _intensityZoneMeta =
      const VerificationMeta('intensityZone');
  @override
  late final GeneratedColumn<String> intensityZone = GeneratedColumn<String>(
      'intensity_zone', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _estimatedCaloriesBurnedMeta =
      const VerificationMeta('estimatedCaloriesBurned');
  @override
  late final GeneratedColumn<double> estimatedCaloriesBurned =
      GeneratedColumn<double>('estimated_calories_burned', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        date,
        type,
        durationMinutes,
        distanceKm,
        intensityZone,
        estimatedCaloriesBurned,
        notes
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cardio_session_rows';
  @override
  VerificationContext validateIntegrity(Insertable<CardioSessionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
          _durationMinutesMeta,
          durationMinutes.isAcceptableOrUnknown(
              data['duration_minutes']!, _durationMinutesMeta));
    } else if (isInserting) {
      context.missing(_durationMinutesMeta);
    }
    if (data.containsKey('distance_km')) {
      context.handle(
          _distanceKmMeta,
          distanceKm.isAcceptableOrUnknown(
              data['distance_km']!, _distanceKmMeta));
    }
    if (data.containsKey('intensity_zone')) {
      context.handle(
          _intensityZoneMeta,
          intensityZone.isAcceptableOrUnknown(
              data['intensity_zone']!, _intensityZoneMeta));
    } else if (isInserting) {
      context.missing(_intensityZoneMeta);
    }
    if (data.containsKey('estimated_calories_burned')) {
      context.handle(
          _estimatedCaloriesBurnedMeta,
          estimatedCaloriesBurned.isAcceptableOrUnknown(
              data['estimated_calories_burned']!,
              _estimatedCaloriesBurnedMeta));
    } else if (isInserting) {
      context.missing(_estimatedCaloriesBurnedMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardioSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardioSessionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      durationMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}duration_minutes'])!,
      distanceKm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}distance_km']),
      intensityZone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}intensity_zone'])!,
      estimatedCaloriesBurned: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}estimated_calories_burned'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
    );
  }

  @override
  $CardioSessionRowsTable createAlias(String alias) {
    return $CardioSessionRowsTable(attachedDatabase, alias);
  }
}

class CardioSessionRow extends DataClass
    implements Insertable<CardioSessionRow> {
  final String id;
  final DateTime date;
  final String type;
  final double durationMinutes;
  final double? distanceKm;
  final String intensityZone;
  final double estimatedCaloriesBurned;
  final String? notes;
  const CardioSessionRow(
      {required this.id,
      required this.date,
      required this.type,
      required this.durationMinutes,
      this.distanceKm,
      required this.intensityZone,
      required this.estimatedCaloriesBurned,
      this.notes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<DateTime>(date);
    map['type'] = Variable<String>(type);
    map['duration_minutes'] = Variable<double>(durationMinutes);
    if (!nullToAbsent || distanceKm != null) {
      map['distance_km'] = Variable<double>(distanceKm);
    }
    map['intensity_zone'] = Variable<String>(intensityZone);
    map['estimated_calories_burned'] =
        Variable<double>(estimatedCaloriesBurned);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  CardioSessionRowsCompanion toCompanion(bool nullToAbsent) {
    return CardioSessionRowsCompanion(
      id: Value(id),
      date: Value(date),
      type: Value(type),
      durationMinutes: Value(durationMinutes),
      distanceKm: distanceKm == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceKm),
      intensityZone: Value(intensityZone),
      estimatedCaloriesBurned: Value(estimatedCaloriesBurned),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
    );
  }

  factory CardioSessionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardioSessionRow(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      type: serializer.fromJson<String>(json['type']),
      durationMinutes: serializer.fromJson<double>(json['durationMinutes']),
      distanceKm: serializer.fromJson<double?>(json['distanceKm']),
      intensityZone: serializer.fromJson<String>(json['intensityZone']),
      estimatedCaloriesBurned:
          serializer.fromJson<double>(json['estimatedCaloriesBurned']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<DateTime>(date),
      'type': serializer.toJson<String>(type),
      'durationMinutes': serializer.toJson<double>(durationMinutes),
      'distanceKm': serializer.toJson<double?>(distanceKm),
      'intensityZone': serializer.toJson<String>(intensityZone),
      'estimatedCaloriesBurned':
          serializer.toJson<double>(estimatedCaloriesBurned),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  CardioSessionRow copyWith(
          {String? id,
          DateTime? date,
          String? type,
          double? durationMinutes,
          Value<double?> distanceKm = const Value.absent(),
          String? intensityZone,
          double? estimatedCaloriesBurned,
          Value<String?> notes = const Value.absent()}) =>
      CardioSessionRow(
        id: id ?? this.id,
        date: date ?? this.date,
        type: type ?? this.type,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        distanceKm: distanceKm.present ? distanceKm.value : this.distanceKm,
        intensityZone: intensityZone ?? this.intensityZone,
        estimatedCaloriesBurned:
            estimatedCaloriesBurned ?? this.estimatedCaloriesBurned,
        notes: notes.present ? notes.value : this.notes,
      );
  CardioSessionRow copyWithCompanion(CardioSessionRowsCompanion data) {
    return CardioSessionRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      type: data.type.present ? data.type.value : this.type,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      distanceKm:
          data.distanceKm.present ? data.distanceKm.value : this.distanceKm,
      intensityZone: data.intensityZone.present
          ? data.intensityZone.value
          : this.intensityZone,
      estimatedCaloriesBurned: data.estimatedCaloriesBurned.present
          ? data.estimatedCaloriesBurned.value
          : this.estimatedCaloriesBurned,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardioSessionRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('intensityZone: $intensityZone, ')
          ..write('estimatedCaloriesBurned: $estimatedCaloriesBurned, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, type, durationMinutes, distanceKm,
      intensityZone, estimatedCaloriesBurned, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardioSessionRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.type == this.type &&
          other.durationMinutes == this.durationMinutes &&
          other.distanceKm == this.distanceKm &&
          other.intensityZone == this.intensityZone &&
          other.estimatedCaloriesBurned == this.estimatedCaloriesBurned &&
          other.notes == this.notes);
}

class CardioSessionRowsCompanion extends UpdateCompanion<CardioSessionRow> {
  final Value<String> id;
  final Value<DateTime> date;
  final Value<String> type;
  final Value<double> durationMinutes;
  final Value<double?> distanceKm;
  final Value<String> intensityZone;
  final Value<double> estimatedCaloriesBurned;
  final Value<String?> notes;
  final Value<int> rowid;
  const CardioSessionRowsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.type = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.distanceKm = const Value.absent(),
    this.intensityZone = const Value.absent(),
    this.estimatedCaloriesBurned = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardioSessionRowsCompanion.insert({
    required String id,
    required DateTime date,
    required String type,
    required double durationMinutes,
    this.distanceKm = const Value.absent(),
    required String intensityZone,
    required double estimatedCaloriesBurned,
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        type = Value(type),
        durationMinutes = Value(durationMinutes),
        intensityZone = Value(intensityZone),
        estimatedCaloriesBurned = Value(estimatedCaloriesBurned);
  static Insertable<CardioSessionRow> custom({
    Expression<String>? id,
    Expression<DateTime>? date,
    Expression<String>? type,
    Expression<double>? durationMinutes,
    Expression<double>? distanceKm,
    Expression<String>? intensityZone,
    Expression<double>? estimatedCaloriesBurned,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (type != null) 'type': type,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (distanceKm != null) 'distance_km': distanceKm,
      if (intensityZone != null) 'intensity_zone': intensityZone,
      if (estimatedCaloriesBurned != null)
        'estimated_calories_burned': estimatedCaloriesBurned,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardioSessionRowsCompanion copyWith(
      {Value<String>? id,
      Value<DateTime>? date,
      Value<String>? type,
      Value<double>? durationMinutes,
      Value<double?>? distanceKm,
      Value<String>? intensityZone,
      Value<double>? estimatedCaloriesBurned,
      Value<String?>? notes,
      Value<int>? rowid}) {
    return CardioSessionRowsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      type: type ?? this.type,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      distanceKm: distanceKm ?? this.distanceKm,
      intensityZone: intensityZone ?? this.intensityZone,
      estimatedCaloriesBurned:
          estimatedCaloriesBurned ?? this.estimatedCaloriesBurned,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<double>(durationMinutes.value);
    }
    if (distanceKm.present) {
      map['distance_km'] = Variable<double>(distanceKm.value);
    }
    if (intensityZone.present) {
      map['intensity_zone'] = Variable<String>(intensityZone.value);
    }
    if (estimatedCaloriesBurned.present) {
      map['estimated_calories_burned'] =
          Variable<double>(estimatedCaloriesBurned.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardioSessionRowsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('intensityZone: $intensityZone, ')
          ..write('estimatedCaloriesBurned: $estimatedCaloriesBurned, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FlexibilityLogRowsTable extends FlexibilityLogRows
    with TableInfo<$FlexibilityLogRowsTable, FlexibilityLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FlexibilityLogRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _muscleGroupMeta =
      const VerificationMeta('muscleGroup');
  @override
  late final GeneratedColumn<String> muscleGroup = GeneratedColumn<String>(
      'muscle_group', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _durationSecondsMeta =
      const VerificationMeta('durationSeconds');
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
      'duration_seconds', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _techniqueMeta =
      const VerificationMeta('technique');
  @override
  late final GeneratedColumn<String> technique = GeneratedColumn<String>(
      'technique', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, date, muscleGroup, durationSeconds, technique];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'flexibility_log_rows';
  @override
  VerificationContext validateIntegrity(Insertable<FlexibilityLogRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('muscle_group')) {
      context.handle(
          _muscleGroupMeta,
          muscleGroup.isAcceptableOrUnknown(
              data['muscle_group']!, _muscleGroupMeta));
    } else if (isInserting) {
      context.missing(_muscleGroupMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
          _durationSecondsMeta,
          durationSeconds.isAcceptableOrUnknown(
              data['duration_seconds']!, _durationSecondsMeta));
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('technique')) {
      context.handle(_techniqueMeta,
          technique.isAcceptableOrUnknown(data['technique']!, _techniqueMeta));
    } else if (isInserting) {
      context.missing(_techniqueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FlexibilityLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FlexibilityLogRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      muscleGroup: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}muscle_group'])!,
      durationSeconds: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duration_seconds'])!,
      technique: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}technique'])!,
    );
  }

  @override
  $FlexibilityLogRowsTable createAlias(String alias) {
    return $FlexibilityLogRowsTable(attachedDatabase, alias);
  }
}

class FlexibilityLogRow extends DataClass
    implements Insertable<FlexibilityLogRow> {
  final String id;
  final DateTime date;
  final String muscleGroup;
  final int durationSeconds;
  final String technique;
  const FlexibilityLogRow(
      {required this.id,
      required this.date,
      required this.muscleGroup,
      required this.durationSeconds,
      required this.technique});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<DateTime>(date);
    map['muscle_group'] = Variable<String>(muscleGroup);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['technique'] = Variable<String>(technique);
    return map;
  }

  FlexibilityLogRowsCompanion toCompanion(bool nullToAbsent) {
    return FlexibilityLogRowsCompanion(
      id: Value(id),
      date: Value(date),
      muscleGroup: Value(muscleGroup),
      durationSeconds: Value(durationSeconds),
      technique: Value(technique),
    );
  }

  factory FlexibilityLogRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FlexibilityLogRow(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      muscleGroup: serializer.fromJson<String>(json['muscleGroup']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      technique: serializer.fromJson<String>(json['technique']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<DateTime>(date),
      'muscleGroup': serializer.toJson<String>(muscleGroup),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'technique': serializer.toJson<String>(technique),
    };
  }

  FlexibilityLogRow copyWith(
          {String? id,
          DateTime? date,
          String? muscleGroup,
          int? durationSeconds,
          String? technique}) =>
      FlexibilityLogRow(
        id: id ?? this.id,
        date: date ?? this.date,
        muscleGroup: muscleGroup ?? this.muscleGroup,
        durationSeconds: durationSeconds ?? this.durationSeconds,
        technique: technique ?? this.technique,
      );
  FlexibilityLogRow copyWithCompanion(FlexibilityLogRowsCompanion data) {
    return FlexibilityLogRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      muscleGroup:
          data.muscleGroup.present ? data.muscleGroup.value : this.muscleGroup,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      technique: data.technique.present ? data.technique.value : this.technique,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FlexibilityLogRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('technique: $technique')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, date, muscleGroup, durationSeconds, technique);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FlexibilityLogRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.muscleGroup == this.muscleGroup &&
          other.durationSeconds == this.durationSeconds &&
          other.technique == this.technique);
}

class FlexibilityLogRowsCompanion extends UpdateCompanion<FlexibilityLogRow> {
  final Value<String> id;
  final Value<DateTime> date;
  final Value<String> muscleGroup;
  final Value<int> durationSeconds;
  final Value<String> technique;
  final Value<int> rowid;
  const FlexibilityLogRowsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.muscleGroup = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.technique = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FlexibilityLogRowsCompanion.insert({
    required String id,
    required DateTime date,
    required String muscleGroup,
    required int durationSeconds,
    required String technique,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        muscleGroup = Value(muscleGroup),
        durationSeconds = Value(durationSeconds),
        technique = Value(technique);
  static Insertable<FlexibilityLogRow> custom({
    Expression<String>? id,
    Expression<DateTime>? date,
    Expression<String>? muscleGroup,
    Expression<int>? durationSeconds,
    Expression<String>? technique,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (muscleGroup != null) 'muscle_group': muscleGroup,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (technique != null) 'technique': technique,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FlexibilityLogRowsCompanion copyWith(
      {Value<String>? id,
      Value<DateTime>? date,
      Value<String>? muscleGroup,
      Value<int>? durationSeconds,
      Value<String>? technique,
      Value<int>? rowid}) {
    return FlexibilityLogRowsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      technique: technique ?? this.technique,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (muscleGroup.present) {
      map['muscle_group'] = Variable<String>(muscleGroup.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (technique.present) {
      map['technique'] = Variable<String>(technique.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FlexibilityLogRowsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('technique: $technique, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AdjustmentLogRowsTable extends AdjustmentLogRows
    with TableInfo<$AdjustmentLogRowsTable, AdjustmentLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdjustmentLogRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
      'reason', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _oldValueMeta =
      const VerificationMeta('oldValue');
  @override
  late final GeneratedColumn<String> oldValue = GeneratedColumn<String>(
      'old_value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _newValueMeta =
      const VerificationMeta('newValue');
  @override
  late final GeneratedColumn<String> newValue = GeneratedColumn<String>(
      'new_value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _affectedMetricMeta =
      const VerificationMeta('affectedMetric');
  @override
  late final GeneratedColumn<String> affectedMetric = GeneratedColumn<String>(
      'affected_metric', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, date, reason, oldValue, newValue, affectedMetric];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'adjustment_log_rows';
  @override
  VerificationContext validateIntegrity(Insertable<AdjustmentLogRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta,
          reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('old_value')) {
      context.handle(_oldValueMeta,
          oldValue.isAcceptableOrUnknown(data['old_value']!, _oldValueMeta));
    } else if (isInserting) {
      context.missing(_oldValueMeta);
    }
    if (data.containsKey('new_value')) {
      context.handle(_newValueMeta,
          newValue.isAcceptableOrUnknown(data['new_value']!, _newValueMeta));
    } else if (isInserting) {
      context.missing(_newValueMeta);
    }
    if (data.containsKey('affected_metric')) {
      context.handle(
          _affectedMetricMeta,
          affectedMetric.isAcceptableOrUnknown(
              data['affected_metric']!, _affectedMetricMeta));
    } else if (isInserting) {
      context.missing(_affectedMetricMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AdjustmentLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdjustmentLogRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      reason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reason'])!,
      oldValue: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}old_value'])!,
      newValue: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}new_value'])!,
      affectedMetric: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}affected_metric'])!,
    );
  }

  @override
  $AdjustmentLogRowsTable createAlias(String alias) {
    return $AdjustmentLogRowsTable(attachedDatabase, alias);
  }
}

class AdjustmentLogRow extends DataClass
    implements Insertable<AdjustmentLogRow> {
  final String id;
  final DateTime date;
  final String reason;
  final String oldValue;
  final String newValue;
  final String affectedMetric;
  const AdjustmentLogRow(
      {required this.id,
      required this.date,
      required this.reason,
      required this.oldValue,
      required this.newValue,
      required this.affectedMetric});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<DateTime>(date);
    map['reason'] = Variable<String>(reason);
    map['old_value'] = Variable<String>(oldValue);
    map['new_value'] = Variable<String>(newValue);
    map['affected_metric'] = Variable<String>(affectedMetric);
    return map;
  }

  AdjustmentLogRowsCompanion toCompanion(bool nullToAbsent) {
    return AdjustmentLogRowsCompanion(
      id: Value(id),
      date: Value(date),
      reason: Value(reason),
      oldValue: Value(oldValue),
      newValue: Value(newValue),
      affectedMetric: Value(affectedMetric),
    );
  }

  factory AdjustmentLogRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdjustmentLogRow(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      reason: serializer.fromJson<String>(json['reason']),
      oldValue: serializer.fromJson<String>(json['oldValue']),
      newValue: serializer.fromJson<String>(json['newValue']),
      affectedMetric: serializer.fromJson<String>(json['affectedMetric']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<DateTime>(date),
      'reason': serializer.toJson<String>(reason),
      'oldValue': serializer.toJson<String>(oldValue),
      'newValue': serializer.toJson<String>(newValue),
      'affectedMetric': serializer.toJson<String>(affectedMetric),
    };
  }

  AdjustmentLogRow copyWith(
          {String? id,
          DateTime? date,
          String? reason,
          String? oldValue,
          String? newValue,
          String? affectedMetric}) =>
      AdjustmentLogRow(
        id: id ?? this.id,
        date: date ?? this.date,
        reason: reason ?? this.reason,
        oldValue: oldValue ?? this.oldValue,
        newValue: newValue ?? this.newValue,
        affectedMetric: affectedMetric ?? this.affectedMetric,
      );
  AdjustmentLogRow copyWithCompanion(AdjustmentLogRowsCompanion data) {
    return AdjustmentLogRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      reason: data.reason.present ? data.reason.value : this.reason,
      oldValue: data.oldValue.present ? data.oldValue.value : this.oldValue,
      newValue: data.newValue.present ? data.newValue.value : this.newValue,
      affectedMetric: data.affectedMetric.present
          ? data.affectedMetric.value
          : this.affectedMetric,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdjustmentLogRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('reason: $reason, ')
          ..write('oldValue: $oldValue, ')
          ..write('newValue: $newValue, ')
          ..write('affectedMetric: $affectedMetric')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, date, reason, oldValue, newValue, affectedMetric);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdjustmentLogRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.reason == this.reason &&
          other.oldValue == this.oldValue &&
          other.newValue == this.newValue &&
          other.affectedMetric == this.affectedMetric);
}

class AdjustmentLogRowsCompanion extends UpdateCompanion<AdjustmentLogRow> {
  final Value<String> id;
  final Value<DateTime> date;
  final Value<String> reason;
  final Value<String> oldValue;
  final Value<String> newValue;
  final Value<String> affectedMetric;
  final Value<int> rowid;
  const AdjustmentLogRowsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.reason = const Value.absent(),
    this.oldValue = const Value.absent(),
    this.newValue = const Value.absent(),
    this.affectedMetric = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AdjustmentLogRowsCompanion.insert({
    required String id,
    required DateTime date,
    required String reason,
    required String oldValue,
    required String newValue,
    required String affectedMetric,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        reason = Value(reason),
        oldValue = Value(oldValue),
        newValue = Value(newValue),
        affectedMetric = Value(affectedMetric);
  static Insertable<AdjustmentLogRow> custom({
    Expression<String>? id,
    Expression<DateTime>? date,
    Expression<String>? reason,
    Expression<String>? oldValue,
    Expression<String>? newValue,
    Expression<String>? affectedMetric,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (reason != null) 'reason': reason,
      if (oldValue != null) 'old_value': oldValue,
      if (newValue != null) 'new_value': newValue,
      if (affectedMetric != null) 'affected_metric': affectedMetric,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AdjustmentLogRowsCompanion copyWith(
      {Value<String>? id,
      Value<DateTime>? date,
      Value<String>? reason,
      Value<String>? oldValue,
      Value<String>? newValue,
      Value<String>? affectedMetric,
      Value<int>? rowid}) {
    return AdjustmentLogRowsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      reason: reason ?? this.reason,
      oldValue: oldValue ?? this.oldValue,
      newValue: newValue ?? this.newValue,
      affectedMetric: affectedMetric ?? this.affectedMetric,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (oldValue.present) {
      map['old_value'] = Variable<String>(oldValue.value);
    }
    if (newValue.present) {
      map['new_value'] = Variable<String>(newValue.value);
    }
    if (affectedMetric.present) {
      map['affected_metric'] = Variable<String>(affectedMetric.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdjustmentLogRowsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('reason: $reason, ')
          ..write('oldValue: $oldValue, ')
          ..write('newValue: $newValue, ')
          ..write('affectedMetric: $affectedMetric, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanCheckpointRowsTable extends PlanCheckpointRows
    with TableInfo<$PlanCheckpointRowsTable, PlanCheckpointRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanCheckpointRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _weekNumberMeta =
      const VerificationMeta('weekNumber');
  @override
  late final GeneratedColumn<int> weekNumber = GeneratedColumn<int>(
      'week_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _projectedWeightKgMeta =
      const VerificationMeta('projectedWeightKg');
  @override
  late final GeneratedColumn<double> projectedWeightKg =
      GeneratedColumn<double>('projected_weight_kg', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _projectedKeyLiftMeta =
      const VerificationMeta('projectedKeyLift');
  @override
  late final GeneratedColumn<double> projectedKeyLift = GeneratedColumn<double>(
      'projected_key_lift', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _isMaintenanceBreakMeta =
      const VerificationMeta('isMaintenanceBreak');
  @override
  late final GeneratedColumn<bool> isMaintenanceBreak = GeneratedColumn<bool>(
      'is_maintenance_break', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_maintenance_break" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isDeloadMeta =
      const VerificationMeta('isDeload');
  @override
  late final GeneratedColumn<bool> isDeload = GeneratedColumn<bool>(
      'is_deload', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deload" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _phaseLabelMeta =
      const VerificationMeta('phaseLabel');
  @override
  late final GeneratedColumn<String> phaseLabel = GeneratedColumn<String>(
      'phase_label', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        weekNumber,
        projectedWeightKg,
        projectedKeyLift,
        isMaintenanceBreak,
        isDeload,
        phaseLabel
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_checkpoint_rows';
  @override
  VerificationContext validateIntegrity(Insertable<PlanCheckpointRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('week_number')) {
      context.handle(
          _weekNumberMeta,
          weekNumber.isAcceptableOrUnknown(
              data['week_number']!, _weekNumberMeta));
    }
    if (data.containsKey('projected_weight_kg')) {
      context.handle(
          _projectedWeightKgMeta,
          projectedWeightKg.isAcceptableOrUnknown(
              data['projected_weight_kg']!, _projectedWeightKgMeta));
    } else if (isInserting) {
      context.missing(_projectedWeightKgMeta);
    }
    if (data.containsKey('projected_key_lift')) {
      context.handle(
          _projectedKeyLiftMeta,
          projectedKeyLift.isAcceptableOrUnknown(
              data['projected_key_lift']!, _projectedKeyLiftMeta));
    }
    if (data.containsKey('is_maintenance_break')) {
      context.handle(
          _isMaintenanceBreakMeta,
          isMaintenanceBreak.isAcceptableOrUnknown(
              data['is_maintenance_break']!, _isMaintenanceBreakMeta));
    }
    if (data.containsKey('is_deload')) {
      context.handle(_isDeloadMeta,
          isDeload.isAcceptableOrUnknown(data['is_deload']!, _isDeloadMeta));
    }
    if (data.containsKey('phase_label')) {
      context.handle(
          _phaseLabelMeta,
          phaseLabel.isAcceptableOrUnknown(
              data['phase_label']!, _phaseLabelMeta));
    } else if (isInserting) {
      context.missing(_phaseLabelMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {weekNumber};
  @override
  PlanCheckpointRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanCheckpointRow(
      weekNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}week_number'])!,
      projectedWeightKg: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}projected_weight_kg'])!,
      projectedKeyLift: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}projected_key_lift']),
      isMaintenanceBreak: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_maintenance_break'])!,
      isDeload: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deload'])!,
      phaseLabel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phase_label'])!,
    );
  }

  @override
  $PlanCheckpointRowsTable createAlias(String alias) {
    return $PlanCheckpointRowsTable(attachedDatabase, alias);
  }
}

class PlanCheckpointRow extends DataClass
    implements Insertable<PlanCheckpointRow> {
  final int weekNumber;
  final double projectedWeightKg;
  final double? projectedKeyLift;
  final bool isMaintenanceBreak;
  final bool isDeload;
  final String phaseLabel;
  const PlanCheckpointRow(
      {required this.weekNumber,
      required this.projectedWeightKg,
      this.projectedKeyLift,
      required this.isMaintenanceBreak,
      required this.isDeload,
      required this.phaseLabel});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['week_number'] = Variable<int>(weekNumber);
    map['projected_weight_kg'] = Variable<double>(projectedWeightKg);
    if (!nullToAbsent || projectedKeyLift != null) {
      map['projected_key_lift'] = Variable<double>(projectedKeyLift);
    }
    map['is_maintenance_break'] = Variable<bool>(isMaintenanceBreak);
    map['is_deload'] = Variable<bool>(isDeload);
    map['phase_label'] = Variable<String>(phaseLabel);
    return map;
  }

  PlanCheckpointRowsCompanion toCompanion(bool nullToAbsent) {
    return PlanCheckpointRowsCompanion(
      weekNumber: Value(weekNumber),
      projectedWeightKg: Value(projectedWeightKg),
      projectedKeyLift: projectedKeyLift == null && nullToAbsent
          ? const Value.absent()
          : Value(projectedKeyLift),
      isMaintenanceBreak: Value(isMaintenanceBreak),
      isDeload: Value(isDeload),
      phaseLabel: Value(phaseLabel),
    );
  }

  factory PlanCheckpointRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanCheckpointRow(
      weekNumber: serializer.fromJson<int>(json['weekNumber']),
      projectedWeightKg: serializer.fromJson<double>(json['projectedWeightKg']),
      projectedKeyLift: serializer.fromJson<double?>(json['projectedKeyLift']),
      isMaintenanceBreak: serializer.fromJson<bool>(json['isMaintenanceBreak']),
      isDeload: serializer.fromJson<bool>(json['isDeload']),
      phaseLabel: serializer.fromJson<String>(json['phaseLabel']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'weekNumber': serializer.toJson<int>(weekNumber),
      'projectedWeightKg': serializer.toJson<double>(projectedWeightKg),
      'projectedKeyLift': serializer.toJson<double?>(projectedKeyLift),
      'isMaintenanceBreak': serializer.toJson<bool>(isMaintenanceBreak),
      'isDeload': serializer.toJson<bool>(isDeload),
      'phaseLabel': serializer.toJson<String>(phaseLabel),
    };
  }

  PlanCheckpointRow copyWith(
          {int? weekNumber,
          double? projectedWeightKg,
          Value<double?> projectedKeyLift = const Value.absent(),
          bool? isMaintenanceBreak,
          bool? isDeload,
          String? phaseLabel}) =>
      PlanCheckpointRow(
        weekNumber: weekNumber ?? this.weekNumber,
        projectedWeightKg: projectedWeightKg ?? this.projectedWeightKg,
        projectedKeyLift: projectedKeyLift.present
            ? projectedKeyLift.value
            : this.projectedKeyLift,
        isMaintenanceBreak: isMaintenanceBreak ?? this.isMaintenanceBreak,
        isDeload: isDeload ?? this.isDeload,
        phaseLabel: phaseLabel ?? this.phaseLabel,
      );
  PlanCheckpointRow copyWithCompanion(PlanCheckpointRowsCompanion data) {
    return PlanCheckpointRow(
      weekNumber:
          data.weekNumber.present ? data.weekNumber.value : this.weekNumber,
      projectedWeightKg: data.projectedWeightKg.present
          ? data.projectedWeightKg.value
          : this.projectedWeightKg,
      projectedKeyLift: data.projectedKeyLift.present
          ? data.projectedKeyLift.value
          : this.projectedKeyLift,
      isMaintenanceBreak: data.isMaintenanceBreak.present
          ? data.isMaintenanceBreak.value
          : this.isMaintenanceBreak,
      isDeload: data.isDeload.present ? data.isDeload.value : this.isDeload,
      phaseLabel:
          data.phaseLabel.present ? data.phaseLabel.value : this.phaseLabel,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanCheckpointRow(')
          ..write('weekNumber: $weekNumber, ')
          ..write('projectedWeightKg: $projectedWeightKg, ')
          ..write('projectedKeyLift: $projectedKeyLift, ')
          ..write('isMaintenanceBreak: $isMaintenanceBreak, ')
          ..write('isDeload: $isDeload, ')
          ..write('phaseLabel: $phaseLabel')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(weekNumber, projectedWeightKg,
      projectedKeyLift, isMaintenanceBreak, isDeload, phaseLabel);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanCheckpointRow &&
          other.weekNumber == this.weekNumber &&
          other.projectedWeightKg == this.projectedWeightKg &&
          other.projectedKeyLift == this.projectedKeyLift &&
          other.isMaintenanceBreak == this.isMaintenanceBreak &&
          other.isDeload == this.isDeload &&
          other.phaseLabel == this.phaseLabel);
}

class PlanCheckpointRowsCompanion extends UpdateCompanion<PlanCheckpointRow> {
  final Value<int> weekNumber;
  final Value<double> projectedWeightKg;
  final Value<double?> projectedKeyLift;
  final Value<bool> isMaintenanceBreak;
  final Value<bool> isDeload;
  final Value<String> phaseLabel;
  const PlanCheckpointRowsCompanion({
    this.weekNumber = const Value.absent(),
    this.projectedWeightKg = const Value.absent(),
    this.projectedKeyLift = const Value.absent(),
    this.isMaintenanceBreak = const Value.absent(),
    this.isDeload = const Value.absent(),
    this.phaseLabel = const Value.absent(),
  });
  PlanCheckpointRowsCompanion.insert({
    this.weekNumber = const Value.absent(),
    required double projectedWeightKg,
    this.projectedKeyLift = const Value.absent(),
    this.isMaintenanceBreak = const Value.absent(),
    this.isDeload = const Value.absent(),
    required String phaseLabel,
  })  : projectedWeightKg = Value(projectedWeightKg),
        phaseLabel = Value(phaseLabel);
  static Insertable<PlanCheckpointRow> custom({
    Expression<int>? weekNumber,
    Expression<double>? projectedWeightKg,
    Expression<double>? projectedKeyLift,
    Expression<bool>? isMaintenanceBreak,
    Expression<bool>? isDeload,
    Expression<String>? phaseLabel,
  }) {
    return RawValuesInsertable({
      if (weekNumber != null) 'week_number': weekNumber,
      if (projectedWeightKg != null) 'projected_weight_kg': projectedWeightKg,
      if (projectedKeyLift != null) 'projected_key_lift': projectedKeyLift,
      if (isMaintenanceBreak != null)
        'is_maintenance_break': isMaintenanceBreak,
      if (isDeload != null) 'is_deload': isDeload,
      if (phaseLabel != null) 'phase_label': phaseLabel,
    });
  }

  PlanCheckpointRowsCompanion copyWith(
      {Value<int>? weekNumber,
      Value<double>? projectedWeightKg,
      Value<double?>? projectedKeyLift,
      Value<bool>? isMaintenanceBreak,
      Value<bool>? isDeload,
      Value<String>? phaseLabel}) {
    return PlanCheckpointRowsCompanion(
      weekNumber: weekNumber ?? this.weekNumber,
      projectedWeightKg: projectedWeightKg ?? this.projectedWeightKg,
      projectedKeyLift: projectedKeyLift ?? this.projectedKeyLift,
      isMaintenanceBreak: isMaintenanceBreak ?? this.isMaintenanceBreak,
      isDeload: isDeload ?? this.isDeload,
      phaseLabel: phaseLabel ?? this.phaseLabel,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (weekNumber.present) {
      map['week_number'] = Variable<int>(weekNumber.value);
    }
    if (projectedWeightKg.present) {
      map['projected_weight_kg'] = Variable<double>(projectedWeightKg.value);
    }
    if (projectedKeyLift.present) {
      map['projected_key_lift'] = Variable<double>(projectedKeyLift.value);
    }
    if (isMaintenanceBreak.present) {
      map['is_maintenance_break'] = Variable<bool>(isMaintenanceBreak.value);
    }
    if (isDeload.present) {
      map['is_deload'] = Variable<bool>(isDeload.value);
    }
    if (phaseLabel.present) {
      map['phase_label'] = Variable<String>(phaseLabel.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanCheckpointRowsCompanion(')
          ..write('weekNumber: $weekNumber, ')
          ..write('projectedWeightKg: $projectedWeightKg, ')
          ..write('projectedKeyLift: $projectedKeyLift, ')
          ..write('isMaintenanceBreak: $isMaintenanceBreak, ')
          ..write('isDeload: $isDeload, ')
          ..write('phaseLabel: $phaseLabel')
          ..write(')'))
        .toString();
  }
}

class $WeightEntryRowsTable extends WeightEntryRows
    with TableInfo<$WeightEntryRowsTable, WeightEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightEntryRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _weightKgMeta =
      const VerificationMeta('weightKg');
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
      'weight_kg', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, date, weightKg];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weight_entry_rows';
  @override
  VerificationContext validateIntegrity(Insertable<WeightEntryRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(_weightKgMeta,
          weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta));
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeightEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightEntryRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      weightKg: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}weight_kg'])!,
    );
  }

  @override
  $WeightEntryRowsTable createAlias(String alias) {
    return $WeightEntryRowsTable(attachedDatabase, alias);
  }
}

class WeightEntryRow extends DataClass implements Insertable<WeightEntryRow> {
  final int id;
  final DateTime date;
  final double weightKg;
  const WeightEntryRow(
      {required this.id, required this.date, required this.weightKg});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    map['weight_kg'] = Variable<double>(weightKg);
    return map;
  }

  WeightEntryRowsCompanion toCompanion(bool nullToAbsent) {
    return WeightEntryRowsCompanion(
      id: Value(id),
      date: Value(date),
      weightKg: Value(weightKg),
    );
  }

  factory WeightEntryRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightEntryRow(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'weightKg': serializer.toJson<double>(weightKg),
    };
  }

  WeightEntryRow copyWith({int? id, DateTime? date, double? weightKg}) =>
      WeightEntryRow(
        id: id ?? this.id,
        date: date ?? this.date,
        weightKg: weightKg ?? this.weightKg,
      );
  WeightEntryRow copyWithCompanion(WeightEntryRowsCompanion data) {
    return WeightEntryRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightEntryRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('weightKg: $weightKg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, weightKg);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightEntryRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.weightKg == this.weightKg);
}

class WeightEntryRowsCompanion extends UpdateCompanion<WeightEntryRow> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<double> weightKg;
  const WeightEntryRowsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.weightKg = const Value.absent(),
  });
  WeightEntryRowsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime date,
    required double weightKg,
  })  : date = Value(date),
        weightKg = Value(weightKg);
  static Insertable<WeightEntryRow> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<double>? weightKg,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (weightKg != null) 'weight_kg': weightKg,
    });
  }

  WeightEntryRowsCompanion copyWith(
      {Value<int>? id, Value<DateTime>? date, Value<double>? weightKg}) {
    return WeightEntryRowsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      weightKg: weightKg ?? this.weightKg,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightEntryRowsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('weightKg: $weightKg')
          ..write(')'))
        .toString();
  }
}

class $MeasurementEntryRowsTable extends MeasurementEntryRows
    with TableInfo<$MeasurementEntryRowsTable, MeasurementEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeasurementEntryRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _neckCmMeta = const VerificationMeta('neckCm');
  @override
  late final GeneratedColumn<double> neckCm = GeneratedColumn<double>(
      'neck_cm', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _waistCmMeta =
      const VerificationMeta('waistCm');
  @override
  late final GeneratedColumn<double> waistCm = GeneratedColumn<double>(
      'waist_cm', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _hipCmMeta = const VerificationMeta('hipCm');
  @override
  late final GeneratedColumn<double> hipCm = GeneratedColumn<double>(
      'hip_cm', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [id, date, neckCm, waistCm, hipCm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'measurement_entry_rows';
  @override
  VerificationContext validateIntegrity(
      Insertable<MeasurementEntryRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('neck_cm')) {
      context.handle(_neckCmMeta,
          neckCm.isAcceptableOrUnknown(data['neck_cm']!, _neckCmMeta));
    }
    if (data.containsKey('waist_cm')) {
      context.handle(_waistCmMeta,
          waistCm.isAcceptableOrUnknown(data['waist_cm']!, _waistCmMeta));
    } else if (isInserting) {
      context.missing(_waistCmMeta);
    }
    if (data.containsKey('hip_cm')) {
      context.handle(
          _hipCmMeta, hipCm.isAcceptableOrUnknown(data['hip_cm']!, _hipCmMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MeasurementEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MeasurementEntryRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      neckCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}neck_cm']),
      waistCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}waist_cm'])!,
      hipCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}hip_cm']),
    );
  }

  @override
  $MeasurementEntryRowsTable createAlias(String alias) {
    return $MeasurementEntryRowsTable(attachedDatabase, alias);
  }
}

class MeasurementEntryRow extends DataClass
    implements Insertable<MeasurementEntryRow> {
  final int id;
  final DateTime date;
  final double? neckCm;
  final double waistCm;
  final double? hipCm;
  const MeasurementEntryRow(
      {required this.id,
      required this.date,
      this.neckCm,
      required this.waistCm,
      this.hipCm});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || neckCm != null) {
      map['neck_cm'] = Variable<double>(neckCm);
    }
    map['waist_cm'] = Variable<double>(waistCm);
    if (!nullToAbsent || hipCm != null) {
      map['hip_cm'] = Variable<double>(hipCm);
    }
    return map;
  }

  MeasurementEntryRowsCompanion toCompanion(bool nullToAbsent) {
    return MeasurementEntryRowsCompanion(
      id: Value(id),
      date: Value(date),
      neckCm:
          neckCm == null && nullToAbsent ? const Value.absent() : Value(neckCm),
      waistCm: Value(waistCm),
      hipCm:
          hipCm == null && nullToAbsent ? const Value.absent() : Value(hipCm),
    );
  }

  factory MeasurementEntryRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MeasurementEntryRow(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      neckCm: serializer.fromJson<double?>(json['neckCm']),
      waistCm: serializer.fromJson<double>(json['waistCm']),
      hipCm: serializer.fromJson<double?>(json['hipCm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'neckCm': serializer.toJson<double?>(neckCm),
      'waistCm': serializer.toJson<double>(waistCm),
      'hipCm': serializer.toJson<double?>(hipCm),
    };
  }

  MeasurementEntryRow copyWith(
          {int? id,
          DateTime? date,
          Value<double?> neckCm = const Value.absent(),
          double? waistCm,
          Value<double?> hipCm = const Value.absent()}) =>
      MeasurementEntryRow(
        id: id ?? this.id,
        date: date ?? this.date,
        neckCm: neckCm.present ? neckCm.value : this.neckCm,
        waistCm: waistCm ?? this.waistCm,
        hipCm: hipCm.present ? hipCm.value : this.hipCm,
      );
  MeasurementEntryRow copyWithCompanion(MeasurementEntryRowsCompanion data) {
    return MeasurementEntryRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      neckCm: data.neckCm.present ? data.neckCm.value : this.neckCm,
      waistCm: data.waistCm.present ? data.waistCm.value : this.waistCm,
      hipCm: data.hipCm.present ? data.hipCm.value : this.hipCm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementEntryRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('neckCm: $neckCm, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipCm: $hipCm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, neckCm, waistCm, hipCm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MeasurementEntryRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.neckCm == this.neckCm &&
          other.waistCm == this.waistCm &&
          other.hipCm == this.hipCm);
}

class MeasurementEntryRowsCompanion
    extends UpdateCompanion<MeasurementEntryRow> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<double?> neckCm;
  final Value<double> waistCm;
  final Value<double?> hipCm;
  const MeasurementEntryRowsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.neckCm = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.hipCm = const Value.absent(),
  });
  MeasurementEntryRowsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime date,
    this.neckCm = const Value.absent(),
    required double waistCm,
    this.hipCm = const Value.absent(),
  })  : date = Value(date),
        waistCm = Value(waistCm);
  static Insertable<MeasurementEntryRow> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<double>? neckCm,
    Expression<double>? waistCm,
    Expression<double>? hipCm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (neckCm != null) 'neck_cm': neckCm,
      if (waistCm != null) 'waist_cm': waistCm,
      if (hipCm != null) 'hip_cm': hipCm,
    });
  }

  MeasurementEntryRowsCompanion copyWith(
      {Value<int>? id,
      Value<DateTime>? date,
      Value<double?>? neckCm,
      Value<double>? waistCm,
      Value<double?>? hipCm}) {
    return MeasurementEntryRowsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      neckCm: neckCm ?? this.neckCm,
      waistCm: waistCm ?? this.waistCm,
      hipCm: hipCm ?? this.hipCm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (neckCm.present) {
      map['neck_cm'] = Variable<double>(neckCm.value);
    }
    if (waistCm.present) {
      map['waist_cm'] = Variable<double>(waistCm.value);
    }
    if (hipCm.present) {
      map['hip_cm'] = Variable<double>(hipCm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementEntryRowsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('neckCm: $neckCm, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipCm: $hipCm')
          ..write(')'))
        .toString();
  }
}

class $PlateauAlertRowsTable extends PlateauAlertRows
    with TableInfo<$PlateauAlertRowsTable, PlateauAlertRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlateauAlertRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _muscleGroupOrLiftMeta =
      const VerificationMeta('muscleGroupOrLift');
  @override
  late final GeneratedColumn<String> muscleGroupOrLift =
      GeneratedColumn<String>('muscle_group_or_lift', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _triggeredDateMeta =
      const VerificationMeta('triggeredDate');
  @override
  late final GeneratedColumn<DateTime> triggeredDate =
      GeneratedColumn<DateTime>('triggered_date', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isOvertrainingMeta =
      const VerificationMeta('isOvertraining');
  @override
  late final GeneratedColumn<bool> isOvertraining = GeneratedColumn<bool>(
      'is_overtraining', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_overtraining" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, muscleGroupOrLift, triggeredDate, status, isOvertraining, notes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plateau_alert_rows';
  @override
  VerificationContext validateIntegrity(Insertable<PlateauAlertRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('muscle_group_or_lift')) {
      context.handle(
          _muscleGroupOrLiftMeta,
          muscleGroupOrLift.isAcceptableOrUnknown(
              data['muscle_group_or_lift']!, _muscleGroupOrLiftMeta));
    } else if (isInserting) {
      context.missing(_muscleGroupOrLiftMeta);
    }
    if (data.containsKey('triggered_date')) {
      context.handle(
          _triggeredDateMeta,
          triggeredDate.isAcceptableOrUnknown(
              data['triggered_date']!, _triggeredDateMeta));
    } else if (isInserting) {
      context.missing(_triggeredDateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('is_overtraining')) {
      context.handle(
          _isOvertrainingMeta,
          isOvertraining.isAcceptableOrUnknown(
              data['is_overtraining']!, _isOvertrainingMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlateauAlertRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlateauAlertRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      muscleGroupOrLift: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}muscle_group_or_lift'])!,
      triggeredDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}triggered_date'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      isOvertraining: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_overtraining'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
    );
  }

  @override
  $PlateauAlertRowsTable createAlias(String alias) {
    return $PlateauAlertRowsTable(attachedDatabase, alias);
  }
}

class PlateauAlertRow extends DataClass implements Insertable<PlateauAlertRow> {
  final String id;
  final String muscleGroupOrLift;
  final DateTime triggeredDate;
  final String status;
  final bool isOvertraining;
  final String? notes;
  const PlateauAlertRow(
      {required this.id,
      required this.muscleGroupOrLift,
      required this.triggeredDate,
      required this.status,
      required this.isOvertraining,
      this.notes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['muscle_group_or_lift'] = Variable<String>(muscleGroupOrLift);
    map['triggered_date'] = Variable<DateTime>(triggeredDate);
    map['status'] = Variable<String>(status);
    map['is_overtraining'] = Variable<bool>(isOvertraining);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  PlateauAlertRowsCompanion toCompanion(bool nullToAbsent) {
    return PlateauAlertRowsCompanion(
      id: Value(id),
      muscleGroupOrLift: Value(muscleGroupOrLift),
      triggeredDate: Value(triggeredDate),
      status: Value(status),
      isOvertraining: Value(isOvertraining),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
    );
  }

  factory PlateauAlertRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlateauAlertRow(
      id: serializer.fromJson<String>(json['id']),
      muscleGroupOrLift: serializer.fromJson<String>(json['muscleGroupOrLift']),
      triggeredDate: serializer.fromJson<DateTime>(json['triggeredDate']),
      status: serializer.fromJson<String>(json['status']),
      isOvertraining: serializer.fromJson<bool>(json['isOvertraining']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'muscleGroupOrLift': serializer.toJson<String>(muscleGroupOrLift),
      'triggeredDate': serializer.toJson<DateTime>(triggeredDate),
      'status': serializer.toJson<String>(status),
      'isOvertraining': serializer.toJson<bool>(isOvertraining),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  PlateauAlertRow copyWith(
          {String? id,
          String? muscleGroupOrLift,
          DateTime? triggeredDate,
          String? status,
          bool? isOvertraining,
          Value<String?> notes = const Value.absent()}) =>
      PlateauAlertRow(
        id: id ?? this.id,
        muscleGroupOrLift: muscleGroupOrLift ?? this.muscleGroupOrLift,
        triggeredDate: triggeredDate ?? this.triggeredDate,
        status: status ?? this.status,
        isOvertraining: isOvertraining ?? this.isOvertraining,
        notes: notes.present ? notes.value : this.notes,
      );
  PlateauAlertRow copyWithCompanion(PlateauAlertRowsCompanion data) {
    return PlateauAlertRow(
      id: data.id.present ? data.id.value : this.id,
      muscleGroupOrLift: data.muscleGroupOrLift.present
          ? data.muscleGroupOrLift.value
          : this.muscleGroupOrLift,
      triggeredDate: data.triggeredDate.present
          ? data.triggeredDate.value
          : this.triggeredDate,
      status: data.status.present ? data.status.value : this.status,
      isOvertraining: data.isOvertraining.present
          ? data.isOvertraining.value
          : this.isOvertraining,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlateauAlertRow(')
          ..write('id: $id, ')
          ..write('muscleGroupOrLift: $muscleGroupOrLift, ')
          ..write('triggeredDate: $triggeredDate, ')
          ..write('status: $status, ')
          ..write('isOvertraining: $isOvertraining, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, muscleGroupOrLift, triggeredDate, status, isOvertraining, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlateauAlertRow &&
          other.id == this.id &&
          other.muscleGroupOrLift == this.muscleGroupOrLift &&
          other.triggeredDate == this.triggeredDate &&
          other.status == this.status &&
          other.isOvertraining == this.isOvertraining &&
          other.notes == this.notes);
}

class PlateauAlertRowsCompanion extends UpdateCompanion<PlateauAlertRow> {
  final Value<String> id;
  final Value<String> muscleGroupOrLift;
  final Value<DateTime> triggeredDate;
  final Value<String> status;
  final Value<bool> isOvertraining;
  final Value<String?> notes;
  final Value<int> rowid;
  const PlateauAlertRowsCompanion({
    this.id = const Value.absent(),
    this.muscleGroupOrLift = const Value.absent(),
    this.triggeredDate = const Value.absent(),
    this.status = const Value.absent(),
    this.isOvertraining = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlateauAlertRowsCompanion.insert({
    required String id,
    required String muscleGroupOrLift,
    required DateTime triggeredDate,
    required String status,
    this.isOvertraining = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        muscleGroupOrLift = Value(muscleGroupOrLift),
        triggeredDate = Value(triggeredDate),
        status = Value(status);
  static Insertable<PlateauAlertRow> custom({
    Expression<String>? id,
    Expression<String>? muscleGroupOrLift,
    Expression<DateTime>? triggeredDate,
    Expression<String>? status,
    Expression<bool>? isOvertraining,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (muscleGroupOrLift != null) 'muscle_group_or_lift': muscleGroupOrLift,
      if (triggeredDate != null) 'triggered_date': triggeredDate,
      if (status != null) 'status': status,
      if (isOvertraining != null) 'is_overtraining': isOvertraining,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlateauAlertRowsCompanion copyWith(
      {Value<String>? id,
      Value<String>? muscleGroupOrLift,
      Value<DateTime>? triggeredDate,
      Value<String>? status,
      Value<bool>? isOvertraining,
      Value<String?>? notes,
      Value<int>? rowid}) {
    return PlateauAlertRowsCompanion(
      id: id ?? this.id,
      muscleGroupOrLift: muscleGroupOrLift ?? this.muscleGroupOrLift,
      triggeredDate: triggeredDate ?? this.triggeredDate,
      status: status ?? this.status,
      isOvertraining: isOvertraining ?? this.isOvertraining,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (muscleGroupOrLift.present) {
      map['muscle_group_or_lift'] = Variable<String>(muscleGroupOrLift.value);
    }
    if (triggeredDate.present) {
      map['triggered_date'] = Variable<DateTime>(triggeredDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (isOvertraining.present) {
      map['is_overtraining'] = Variable<bool>(isOvertraining.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlateauAlertRowsCompanion(')
          ..write('id: $id, ')
          ..write('muscleGroupOrLift: $muscleGroupOrLift, ')
          ..write('triggeredDate: $triggeredDate, ')
          ..write('status: $status, ')
          ..write('isOvertraining: $isOvertraining, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SkipAlertRowsTable extends SkipAlertRows
    with TableInfo<$SkipAlertRowsTable, SkipAlertRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SkipAlertRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _muscleGroupMeta =
      const VerificationMeta('muscleGroup');
  @override
  late final GeneratedColumn<String> muscleGroup = GeneratedColumn<String>(
      'muscle_group', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _consecutiveMissesMeta =
      const VerificationMeta('consecutiveMisses');
  @override
  late final GeneratedColumn<int> consecutiveMisses = GeneratedColumn<int>(
      'consecutive_misses', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _triggeredDateMeta =
      const VerificationMeta('triggeredDate');
  @override
  late final GeneratedColumn<DateTime> triggeredDate =
      GeneratedColumn<DateTime>('triggered_date', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _severityMeta =
      const VerificationMeta('severity');
  @override
  late final GeneratedColumn<String> severity = GeneratedColumn<String>(
      'severity', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _missesLast7DaysMeta =
      const VerificationMeta('missesLast7Days');
  @override
  late final GeneratedColumn<int> missesLast7Days = GeneratedColumn<int>(
      'misses_last7_days', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _missRateLast14DaysMeta =
      const VerificationMeta('missRateLast14Days');
  @override
  late final GeneratedColumn<double> missRateLast14Days =
      GeneratedColumn<double>('miss_rate_last14_days', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        muscleGroup,
        consecutiveMisses,
        triggeredDate,
        severity,
        missesLast7Days,
        missRateLast14Days
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'skip_alert_rows';
  @override
  VerificationContext validateIntegrity(Insertable<SkipAlertRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('muscle_group')) {
      context.handle(
          _muscleGroupMeta,
          muscleGroup.isAcceptableOrUnknown(
              data['muscle_group']!, _muscleGroupMeta));
    } else if (isInserting) {
      context.missing(_muscleGroupMeta);
    }
    if (data.containsKey('consecutive_misses')) {
      context.handle(
          _consecutiveMissesMeta,
          consecutiveMisses.isAcceptableOrUnknown(
              data['consecutive_misses']!, _consecutiveMissesMeta));
    } else if (isInserting) {
      context.missing(_consecutiveMissesMeta);
    }
    if (data.containsKey('triggered_date')) {
      context.handle(
          _triggeredDateMeta,
          triggeredDate.isAcceptableOrUnknown(
              data['triggered_date']!, _triggeredDateMeta));
    } else if (isInserting) {
      context.missing(_triggeredDateMeta);
    }
    if (data.containsKey('severity')) {
      context.handle(_severityMeta,
          severity.isAcceptableOrUnknown(data['severity']!, _severityMeta));
    } else if (isInserting) {
      context.missing(_severityMeta);
    }
    if (data.containsKey('misses_last7_days')) {
      context.handle(
          _missesLast7DaysMeta,
          missesLast7Days.isAcceptableOrUnknown(
              data['misses_last7_days']!, _missesLast7DaysMeta));
    }
    if (data.containsKey('miss_rate_last14_days')) {
      context.handle(
          _missRateLast14DaysMeta,
          missRateLast14Days.isAcceptableOrUnknown(
              data['miss_rate_last14_days']!, _missRateLast14DaysMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SkipAlertRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SkipAlertRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      muscleGroup: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}muscle_group'])!,
      consecutiveMisses: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}consecutive_misses'])!,
      triggeredDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}triggered_date'])!,
      severity: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}severity'])!,
      missesLast7Days: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}misses_last7_days'])!,
      missRateLast14Days: attachedDatabase.typeMapping.read(DriftSqlType.double,
          data['${effectivePrefix}miss_rate_last14_days'])!,
    );
  }

  @override
  $SkipAlertRowsTable createAlias(String alias) {
    return $SkipAlertRowsTable(attachedDatabase, alias);
  }
}

class SkipAlertRow extends DataClass implements Insertable<SkipAlertRow> {
  final String id;
  final String muscleGroup;
  final int consecutiveMisses;
  final DateTime triggeredDate;
  final String severity;
  final int missesLast7Days;
  final double missRateLast14Days;
  const SkipAlertRow(
      {required this.id,
      required this.muscleGroup,
      required this.consecutiveMisses,
      required this.triggeredDate,
      required this.severity,
      required this.missesLast7Days,
      required this.missRateLast14Days});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['muscle_group'] = Variable<String>(muscleGroup);
    map['consecutive_misses'] = Variable<int>(consecutiveMisses);
    map['triggered_date'] = Variable<DateTime>(triggeredDate);
    map['severity'] = Variable<String>(severity);
    map['misses_last7_days'] = Variable<int>(missesLast7Days);
    map['miss_rate_last14_days'] = Variable<double>(missRateLast14Days);
    return map;
  }

  SkipAlertRowsCompanion toCompanion(bool nullToAbsent) {
    return SkipAlertRowsCompanion(
      id: Value(id),
      muscleGroup: Value(muscleGroup),
      consecutiveMisses: Value(consecutiveMisses),
      triggeredDate: Value(triggeredDate),
      severity: Value(severity),
      missesLast7Days: Value(missesLast7Days),
      missRateLast14Days: Value(missRateLast14Days),
    );
  }

  factory SkipAlertRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SkipAlertRow(
      id: serializer.fromJson<String>(json['id']),
      muscleGroup: serializer.fromJson<String>(json['muscleGroup']),
      consecutiveMisses: serializer.fromJson<int>(json['consecutiveMisses']),
      triggeredDate: serializer.fromJson<DateTime>(json['triggeredDate']),
      severity: serializer.fromJson<String>(json['severity']),
      missesLast7Days: serializer.fromJson<int>(json['missesLast7Days']),
      missRateLast14Days:
          serializer.fromJson<double>(json['missRateLast14Days']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'muscleGroup': serializer.toJson<String>(muscleGroup),
      'consecutiveMisses': serializer.toJson<int>(consecutiveMisses),
      'triggeredDate': serializer.toJson<DateTime>(triggeredDate),
      'severity': serializer.toJson<String>(severity),
      'missesLast7Days': serializer.toJson<int>(missesLast7Days),
      'missRateLast14Days': serializer.toJson<double>(missRateLast14Days),
    };
  }

  SkipAlertRow copyWith(
          {String? id,
          String? muscleGroup,
          int? consecutiveMisses,
          DateTime? triggeredDate,
          String? severity,
          int? missesLast7Days,
          double? missRateLast14Days}) =>
      SkipAlertRow(
        id: id ?? this.id,
        muscleGroup: muscleGroup ?? this.muscleGroup,
        consecutiveMisses: consecutiveMisses ?? this.consecutiveMisses,
        triggeredDate: triggeredDate ?? this.triggeredDate,
        severity: severity ?? this.severity,
        missesLast7Days: missesLast7Days ?? this.missesLast7Days,
        missRateLast14Days: missRateLast14Days ?? this.missRateLast14Days,
      );
  SkipAlertRow copyWithCompanion(SkipAlertRowsCompanion data) {
    return SkipAlertRow(
      id: data.id.present ? data.id.value : this.id,
      muscleGroup:
          data.muscleGroup.present ? data.muscleGroup.value : this.muscleGroup,
      consecutiveMisses: data.consecutiveMisses.present
          ? data.consecutiveMisses.value
          : this.consecutiveMisses,
      triggeredDate: data.triggeredDate.present
          ? data.triggeredDate.value
          : this.triggeredDate,
      severity: data.severity.present ? data.severity.value : this.severity,
      missesLast7Days: data.missesLast7Days.present
          ? data.missesLast7Days.value
          : this.missesLast7Days,
      missRateLast14Days: data.missRateLast14Days.present
          ? data.missRateLast14Days.value
          : this.missRateLast14Days,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SkipAlertRow(')
          ..write('id: $id, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('consecutiveMisses: $consecutiveMisses, ')
          ..write('triggeredDate: $triggeredDate, ')
          ..write('severity: $severity, ')
          ..write('missesLast7Days: $missesLast7Days, ')
          ..write('missRateLast14Days: $missRateLast14Days')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, muscleGroup, consecutiveMisses,
      triggeredDate, severity, missesLast7Days, missRateLast14Days);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SkipAlertRow &&
          other.id == this.id &&
          other.muscleGroup == this.muscleGroup &&
          other.consecutiveMisses == this.consecutiveMisses &&
          other.triggeredDate == this.triggeredDate &&
          other.severity == this.severity &&
          other.missesLast7Days == this.missesLast7Days &&
          other.missRateLast14Days == this.missRateLast14Days);
}

class SkipAlertRowsCompanion extends UpdateCompanion<SkipAlertRow> {
  final Value<String> id;
  final Value<String> muscleGroup;
  final Value<int> consecutiveMisses;
  final Value<DateTime> triggeredDate;
  final Value<String> severity;
  final Value<int> missesLast7Days;
  final Value<double> missRateLast14Days;
  final Value<int> rowid;
  const SkipAlertRowsCompanion({
    this.id = const Value.absent(),
    this.muscleGroup = const Value.absent(),
    this.consecutiveMisses = const Value.absent(),
    this.triggeredDate = const Value.absent(),
    this.severity = const Value.absent(),
    this.missesLast7Days = const Value.absent(),
    this.missRateLast14Days = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SkipAlertRowsCompanion.insert({
    required String id,
    required String muscleGroup,
    required int consecutiveMisses,
    required DateTime triggeredDate,
    required String severity,
    this.missesLast7Days = const Value.absent(),
    this.missRateLast14Days = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        muscleGroup = Value(muscleGroup),
        consecutiveMisses = Value(consecutiveMisses),
        triggeredDate = Value(triggeredDate),
        severity = Value(severity);
  static Insertable<SkipAlertRow> custom({
    Expression<String>? id,
    Expression<String>? muscleGroup,
    Expression<int>? consecutiveMisses,
    Expression<DateTime>? triggeredDate,
    Expression<String>? severity,
    Expression<int>? missesLast7Days,
    Expression<double>? missRateLast14Days,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (muscleGroup != null) 'muscle_group': muscleGroup,
      if (consecutiveMisses != null) 'consecutive_misses': consecutiveMisses,
      if (triggeredDate != null) 'triggered_date': triggeredDate,
      if (severity != null) 'severity': severity,
      if (missesLast7Days != null) 'misses_last7_days': missesLast7Days,
      if (missRateLast14Days != null)
        'miss_rate_last14_days': missRateLast14Days,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SkipAlertRowsCompanion copyWith(
      {Value<String>? id,
      Value<String>? muscleGroup,
      Value<int>? consecutiveMisses,
      Value<DateTime>? triggeredDate,
      Value<String>? severity,
      Value<int>? missesLast7Days,
      Value<double>? missRateLast14Days,
      Value<int>? rowid}) {
    return SkipAlertRowsCompanion(
      id: id ?? this.id,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      consecutiveMisses: consecutiveMisses ?? this.consecutiveMisses,
      triggeredDate: triggeredDate ?? this.triggeredDate,
      severity: severity ?? this.severity,
      missesLast7Days: missesLast7Days ?? this.missesLast7Days,
      missRateLast14Days: missRateLast14Days ?? this.missRateLast14Days,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (muscleGroup.present) {
      map['muscle_group'] = Variable<String>(muscleGroup.value);
    }
    if (consecutiveMisses.present) {
      map['consecutive_misses'] = Variable<int>(consecutiveMisses.value);
    }
    if (triggeredDate.present) {
      map['triggered_date'] = Variable<DateTime>(triggeredDate.value);
    }
    if (severity.present) {
      map['severity'] = Variable<String>(severity.value);
    }
    if (missesLast7Days.present) {
      map['misses_last7_days'] = Variable<int>(missesLast7Days.value);
    }
    if (missRateLast14Days.present) {
      map['miss_rate_last14_days'] = Variable<double>(missRateLast14Days.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SkipAlertRowsCompanion(')
          ..write('id: $id, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('consecutiveMisses: $consecutiveMisses, ')
          ..write('triggeredDate: $triggeredDate, ')
          ..write('severity: $severity, ')
          ..write('missesLast7Days: $missesLast7Days, ')
          ..write('missRateLast14Days: $missRateLast14Days, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MuscleRecoverySettingRowsTable extends MuscleRecoverySettingRows
    with TableInfo<$MuscleRecoverySettingRowsTable, MuscleRecoverySettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MuscleRecoverySettingRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _muscleGroupMeta =
      const VerificationMeta('muscleGroup');
  @override
  late final GeneratedColumn<String> muscleGroup = GeneratedColumn<String>(
      'muscle_group', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _recoveryHoursMeta =
      const VerificationMeta('recoveryHours');
  @override
  late final GeneratedColumn<int> recoveryHours = GeneratedColumn<int>(
      'recovery_hours', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [muscleGroup, recoveryHours];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'muscle_recovery_setting_rows';
  @override
  VerificationContext validateIntegrity(
      Insertable<MuscleRecoverySettingRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('muscle_group')) {
      context.handle(
          _muscleGroupMeta,
          muscleGroup.isAcceptableOrUnknown(
              data['muscle_group']!, _muscleGroupMeta));
    } else if (isInserting) {
      context.missing(_muscleGroupMeta);
    }
    if (data.containsKey('recovery_hours')) {
      context.handle(
          _recoveryHoursMeta,
          recoveryHours.isAcceptableOrUnknown(
              data['recovery_hours']!, _recoveryHoursMeta));
    } else if (isInserting) {
      context.missing(_recoveryHoursMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {muscleGroup};
  @override
  MuscleRecoverySettingRow map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MuscleRecoverySettingRow(
      muscleGroup: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}muscle_group'])!,
      recoveryHours: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}recovery_hours'])!,
    );
  }

  @override
  $MuscleRecoverySettingRowsTable createAlias(String alias) {
    return $MuscleRecoverySettingRowsTable(attachedDatabase, alias);
  }
}

class MuscleRecoverySettingRow extends DataClass
    implements Insertable<MuscleRecoverySettingRow> {
  final String muscleGroup;
  final int recoveryHours;
  const MuscleRecoverySettingRow(
      {required this.muscleGroup, required this.recoveryHours});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['muscle_group'] = Variable<String>(muscleGroup);
    map['recovery_hours'] = Variable<int>(recoveryHours);
    return map;
  }

  MuscleRecoverySettingRowsCompanion toCompanion(bool nullToAbsent) {
    return MuscleRecoverySettingRowsCompanion(
      muscleGroup: Value(muscleGroup),
      recoveryHours: Value(recoveryHours),
    );
  }

  factory MuscleRecoverySettingRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MuscleRecoverySettingRow(
      muscleGroup: serializer.fromJson<String>(json['muscleGroup']),
      recoveryHours: serializer.fromJson<int>(json['recoveryHours']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'muscleGroup': serializer.toJson<String>(muscleGroup),
      'recoveryHours': serializer.toJson<int>(recoveryHours),
    };
  }

  MuscleRecoverySettingRow copyWith(
          {String? muscleGroup, int? recoveryHours}) =>
      MuscleRecoverySettingRow(
        muscleGroup: muscleGroup ?? this.muscleGroup,
        recoveryHours: recoveryHours ?? this.recoveryHours,
      );
  MuscleRecoverySettingRow copyWithCompanion(
      MuscleRecoverySettingRowsCompanion data) {
    return MuscleRecoverySettingRow(
      muscleGroup:
          data.muscleGroup.present ? data.muscleGroup.value : this.muscleGroup,
      recoveryHours: data.recoveryHours.present
          ? data.recoveryHours.value
          : this.recoveryHours,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MuscleRecoverySettingRow(')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('recoveryHours: $recoveryHours')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(muscleGroup, recoveryHours);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MuscleRecoverySettingRow &&
          other.muscleGroup == this.muscleGroup &&
          other.recoveryHours == this.recoveryHours);
}

class MuscleRecoverySettingRowsCompanion
    extends UpdateCompanion<MuscleRecoverySettingRow> {
  final Value<String> muscleGroup;
  final Value<int> recoveryHours;
  final Value<int> rowid;
  const MuscleRecoverySettingRowsCompanion({
    this.muscleGroup = const Value.absent(),
    this.recoveryHours = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MuscleRecoverySettingRowsCompanion.insert({
    required String muscleGroup,
    required int recoveryHours,
    this.rowid = const Value.absent(),
  })  : muscleGroup = Value(muscleGroup),
        recoveryHours = Value(recoveryHours);
  static Insertable<MuscleRecoverySettingRow> custom({
    Expression<String>? muscleGroup,
    Expression<int>? recoveryHours,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (muscleGroup != null) 'muscle_group': muscleGroup,
      if (recoveryHours != null) 'recovery_hours': recoveryHours,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MuscleRecoverySettingRowsCompanion copyWith(
      {Value<String>? muscleGroup,
      Value<int>? recoveryHours,
      Value<int>? rowid}) {
    return MuscleRecoverySettingRowsCompanion(
      muscleGroup: muscleGroup ?? this.muscleGroup,
      recoveryHours: recoveryHours ?? this.recoveryHours,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (muscleGroup.present) {
      map['muscle_group'] = Variable<String>(muscleGroup.value);
    }
    if (recoveryHours.present) {
      map['recovery_hours'] = Variable<int>(recoveryHours.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MuscleRecoverySettingRowsCompanion(')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('recoveryHours: $recoveryHours, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NutritionTargetRowsTable extends NutritionTargetRows
    with TableInfo<$NutritionTargetRowsTable, NutritionTargetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NutritionTargetRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _caloriesKcalMeta =
      const VerificationMeta('caloriesKcal');
  @override
  late final GeneratedColumn<double> caloriesKcal = GeneratedColumn<double>(
      'calories_kcal', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _proteinGramsMeta =
      const VerificationMeta('proteinGrams');
  @override
  late final GeneratedColumn<double> proteinGrams = GeneratedColumn<double>(
      'protein_grams', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _carbGramsMeta =
      const VerificationMeta('carbGrams');
  @override
  late final GeneratedColumn<double> carbGrams = GeneratedColumn<double>(
      'carb_grams', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _fatGramsMeta =
      const VerificationMeta('fatGrams');
  @override
  late final GeneratedColumn<double> fatGrams = GeneratedColumn<double>(
      'fat_grams', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _dietTypeMeta =
      const VerificationMeta('dietType');
  @override
  late final GeneratedColumn<String> dietType = GeneratedColumn<String>(
      'diet_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _mealSplitJsonMeta =
      const VerificationMeta('mealSplitJson');
  @override
  late final GeneratedColumn<String> mealSplitJson = GeneratedColumn<String>(
      'meal_split_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        date,
        caloriesKcal,
        proteinGrams,
        carbGrams,
        fatGrams,
        dietType,
        mealSplitJson
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nutrition_target_rows';
  @override
  VerificationContext validateIntegrity(Insertable<NutritionTargetRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('calories_kcal')) {
      context.handle(
          _caloriesKcalMeta,
          caloriesKcal.isAcceptableOrUnknown(
              data['calories_kcal']!, _caloriesKcalMeta));
    } else if (isInserting) {
      context.missing(_caloriesKcalMeta);
    }
    if (data.containsKey('protein_grams')) {
      context.handle(
          _proteinGramsMeta,
          proteinGrams.isAcceptableOrUnknown(
              data['protein_grams']!, _proteinGramsMeta));
    } else if (isInserting) {
      context.missing(_proteinGramsMeta);
    }
    if (data.containsKey('carb_grams')) {
      context.handle(_carbGramsMeta,
          carbGrams.isAcceptableOrUnknown(data['carb_grams']!, _carbGramsMeta));
    } else if (isInserting) {
      context.missing(_carbGramsMeta);
    }
    if (data.containsKey('fat_grams')) {
      context.handle(_fatGramsMeta,
          fatGrams.isAcceptableOrUnknown(data['fat_grams']!, _fatGramsMeta));
    } else if (isInserting) {
      context.missing(_fatGramsMeta);
    }
    if (data.containsKey('diet_type')) {
      context.handle(_dietTypeMeta,
          dietType.isAcceptableOrUnknown(data['diet_type']!, _dietTypeMeta));
    } else if (isInserting) {
      context.missing(_dietTypeMeta);
    }
    if (data.containsKey('meal_split_json')) {
      context.handle(
          _mealSplitJsonMeta,
          mealSplitJson.isAcceptableOrUnknown(
              data['meal_split_json']!, _mealSplitJsonMeta));
    } else if (isInserting) {
      context.missing(_mealSplitJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NutritionTargetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NutritionTargetRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      caloriesKcal: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}calories_kcal'])!,
      proteinGrams: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}protein_grams'])!,
      carbGrams: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}carb_grams'])!,
      fatGrams: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}fat_grams'])!,
      dietType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}diet_type'])!,
      mealSplitJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}meal_split_json'])!,
    );
  }

  @override
  $NutritionTargetRowsTable createAlias(String alias) {
    return $NutritionTargetRowsTable(attachedDatabase, alias);
  }
}

class NutritionTargetRow extends DataClass
    implements Insertable<NutritionTargetRow> {
  final String id;
  final String userId;
  final DateTime date;
  final double caloriesKcal;
  final double proteinGrams;
  final double carbGrams;
  final double fatGrams;
  final String dietType;
  final String mealSplitJson;
  const NutritionTargetRow(
      {required this.id,
      required this.userId,
      required this.date,
      required this.caloriesKcal,
      required this.proteinGrams,
      required this.carbGrams,
      required this.fatGrams,
      required this.dietType,
      required this.mealSplitJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['date'] = Variable<DateTime>(date);
    map['calories_kcal'] = Variable<double>(caloriesKcal);
    map['protein_grams'] = Variable<double>(proteinGrams);
    map['carb_grams'] = Variable<double>(carbGrams);
    map['fat_grams'] = Variable<double>(fatGrams);
    map['diet_type'] = Variable<String>(dietType);
    map['meal_split_json'] = Variable<String>(mealSplitJson);
    return map;
  }

  NutritionTargetRowsCompanion toCompanion(bool nullToAbsent) {
    return NutritionTargetRowsCompanion(
      id: Value(id),
      userId: Value(userId),
      date: Value(date),
      caloriesKcal: Value(caloriesKcal),
      proteinGrams: Value(proteinGrams),
      carbGrams: Value(carbGrams),
      fatGrams: Value(fatGrams),
      dietType: Value(dietType),
      mealSplitJson: Value(mealSplitJson),
    );
  }

  factory NutritionTargetRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NutritionTargetRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      date: serializer.fromJson<DateTime>(json['date']),
      caloriesKcal: serializer.fromJson<double>(json['caloriesKcal']),
      proteinGrams: serializer.fromJson<double>(json['proteinGrams']),
      carbGrams: serializer.fromJson<double>(json['carbGrams']),
      fatGrams: serializer.fromJson<double>(json['fatGrams']),
      dietType: serializer.fromJson<String>(json['dietType']),
      mealSplitJson: serializer.fromJson<String>(json['mealSplitJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'date': serializer.toJson<DateTime>(date),
      'caloriesKcal': serializer.toJson<double>(caloriesKcal),
      'proteinGrams': serializer.toJson<double>(proteinGrams),
      'carbGrams': serializer.toJson<double>(carbGrams),
      'fatGrams': serializer.toJson<double>(fatGrams),
      'dietType': serializer.toJson<String>(dietType),
      'mealSplitJson': serializer.toJson<String>(mealSplitJson),
    };
  }

  NutritionTargetRow copyWith(
          {String? id,
          String? userId,
          DateTime? date,
          double? caloriesKcal,
          double? proteinGrams,
          double? carbGrams,
          double? fatGrams,
          String? dietType,
          String? mealSplitJson}) =>
      NutritionTargetRow(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        date: date ?? this.date,
        caloriesKcal: caloriesKcal ?? this.caloriesKcal,
        proteinGrams: proteinGrams ?? this.proteinGrams,
        carbGrams: carbGrams ?? this.carbGrams,
        fatGrams: fatGrams ?? this.fatGrams,
        dietType: dietType ?? this.dietType,
        mealSplitJson: mealSplitJson ?? this.mealSplitJson,
      );
  NutritionTargetRow copyWithCompanion(NutritionTargetRowsCompanion data) {
    return NutritionTargetRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      date: data.date.present ? data.date.value : this.date,
      caloriesKcal: data.caloriesKcal.present
          ? data.caloriesKcal.value
          : this.caloriesKcal,
      proteinGrams: data.proteinGrams.present
          ? data.proteinGrams.value
          : this.proteinGrams,
      carbGrams: data.carbGrams.present ? data.carbGrams.value : this.carbGrams,
      fatGrams: data.fatGrams.present ? data.fatGrams.value : this.fatGrams,
      dietType: data.dietType.present ? data.dietType.value : this.dietType,
      mealSplitJson: data.mealSplitJson.present
          ? data.mealSplitJson.value
          : this.mealSplitJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NutritionTargetRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('caloriesKcal: $caloriesKcal, ')
          ..write('proteinGrams: $proteinGrams, ')
          ..write('carbGrams: $carbGrams, ')
          ..write('fatGrams: $fatGrams, ')
          ..write('dietType: $dietType, ')
          ..write('mealSplitJson: $mealSplitJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, date, caloriesKcal, proteinGrams,
      carbGrams, fatGrams, dietType, mealSplitJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NutritionTargetRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.date == this.date &&
          other.caloriesKcal == this.caloriesKcal &&
          other.proteinGrams == this.proteinGrams &&
          other.carbGrams == this.carbGrams &&
          other.fatGrams == this.fatGrams &&
          other.dietType == this.dietType &&
          other.mealSplitJson == this.mealSplitJson);
}

class NutritionTargetRowsCompanion extends UpdateCompanion<NutritionTargetRow> {
  final Value<String> id;
  final Value<String> userId;
  final Value<DateTime> date;
  final Value<double> caloriesKcal;
  final Value<double> proteinGrams;
  final Value<double> carbGrams;
  final Value<double> fatGrams;
  final Value<String> dietType;
  final Value<String> mealSplitJson;
  final Value<int> rowid;
  const NutritionTargetRowsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.date = const Value.absent(),
    this.caloriesKcal = const Value.absent(),
    this.proteinGrams = const Value.absent(),
    this.carbGrams = const Value.absent(),
    this.fatGrams = const Value.absent(),
    this.dietType = const Value.absent(),
    this.mealSplitJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NutritionTargetRowsCompanion.insert({
    required String id,
    required String userId,
    required DateTime date,
    required double caloriesKcal,
    required double proteinGrams,
    required double carbGrams,
    required double fatGrams,
    required String dietType,
    required String mealSplitJson,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        date = Value(date),
        caloriesKcal = Value(caloriesKcal),
        proteinGrams = Value(proteinGrams),
        carbGrams = Value(carbGrams),
        fatGrams = Value(fatGrams),
        dietType = Value(dietType),
        mealSplitJson = Value(mealSplitJson);
  static Insertable<NutritionTargetRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<DateTime>? date,
    Expression<double>? caloriesKcal,
    Expression<double>? proteinGrams,
    Expression<double>? carbGrams,
    Expression<double>? fatGrams,
    Expression<String>? dietType,
    Expression<String>? mealSplitJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (date != null) 'date': date,
      if (caloriesKcal != null) 'calories_kcal': caloriesKcal,
      if (proteinGrams != null) 'protein_grams': proteinGrams,
      if (carbGrams != null) 'carb_grams': carbGrams,
      if (fatGrams != null) 'fat_grams': fatGrams,
      if (dietType != null) 'diet_type': dietType,
      if (mealSplitJson != null) 'meal_split_json': mealSplitJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NutritionTargetRowsCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<DateTime>? date,
      Value<double>? caloriesKcal,
      Value<double>? proteinGrams,
      Value<double>? carbGrams,
      Value<double>? fatGrams,
      Value<String>? dietType,
      Value<String>? mealSplitJson,
      Value<int>? rowid}) {
    return NutritionTargetRowsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      caloriesKcal: caloriesKcal ?? this.caloriesKcal,
      proteinGrams: proteinGrams ?? this.proteinGrams,
      carbGrams: carbGrams ?? this.carbGrams,
      fatGrams: fatGrams ?? this.fatGrams,
      dietType: dietType ?? this.dietType,
      mealSplitJson: mealSplitJson ?? this.mealSplitJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (caloriesKcal.present) {
      map['calories_kcal'] = Variable<double>(caloriesKcal.value);
    }
    if (proteinGrams.present) {
      map['protein_grams'] = Variable<double>(proteinGrams.value);
    }
    if (carbGrams.present) {
      map['carb_grams'] = Variable<double>(carbGrams.value);
    }
    if (fatGrams.present) {
      map['fat_grams'] = Variable<double>(fatGrams.value);
    }
    if (dietType.present) {
      map['diet_type'] = Variable<String>(dietType.value);
    }
    if (mealSplitJson.present) {
      map['meal_split_json'] = Variable<String>(mealSplitJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NutritionTargetRowsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('caloriesKcal: $caloriesKcal, ')
          ..write('proteinGrams: $proteinGrams, ')
          ..write('carbGrams: $carbGrams, ')
          ..write('fatGrams: $fatGrams, ')
          ..write('dietType: $dietType, ')
          ..write('mealSplitJson: $mealSplitJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserProfileRowsTable userProfileRows =
      $UserProfileRowsTable(this);
  late final $GoalRowsTable goalRows = $GoalRowsTable(this);
  late final $ExerciseRowsTable exerciseRows = $ExerciseRowsTable(this);
  late final $MuscleLedgerRowsTable muscleLedgerRows =
      $MuscleLedgerRowsTable(this);
  late final $DailyMuscleStatusRowsTable dailyMuscleStatusRows =
      $DailyMuscleStatusRowsTable(this);
  late final $WorkoutSessionRowsTable workoutSessionRows =
      $WorkoutSessionRowsTable(this);
  late final $SessionExerciseRowsTable sessionExerciseRows =
      $SessionExerciseRowsTable(this);
  late final $LoggedSetRowsTable loggedSetRows = $LoggedSetRowsTable(this);
  late final $ExtraActivityLogRowsTable extraActivityLogRows =
      $ExtraActivityLogRowsTable(this);
  late final $CardioSessionRowsTable cardioSessionRows =
      $CardioSessionRowsTable(this);
  late final $FlexibilityLogRowsTable flexibilityLogRows =
      $FlexibilityLogRowsTable(this);
  late final $AdjustmentLogRowsTable adjustmentLogRows =
      $AdjustmentLogRowsTable(this);
  late final $PlanCheckpointRowsTable planCheckpointRows =
      $PlanCheckpointRowsTable(this);
  late final $WeightEntryRowsTable weightEntryRows =
      $WeightEntryRowsTable(this);
  late final $MeasurementEntryRowsTable measurementEntryRows =
      $MeasurementEntryRowsTable(this);
  late final $PlateauAlertRowsTable plateauAlertRows =
      $PlateauAlertRowsTable(this);
  late final $SkipAlertRowsTable skipAlertRows = $SkipAlertRowsTable(this);
  late final $MuscleRecoverySettingRowsTable muscleRecoverySettingRows =
      $MuscleRecoverySettingRowsTable(this);
  late final $NutritionTargetRowsTable nutritionTargetRows =
      $NutritionTargetRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        userProfileRows,
        goalRows,
        exerciseRows,
        muscleLedgerRows,
        dailyMuscleStatusRows,
        workoutSessionRows,
        sessionExerciseRows,
        loggedSetRows,
        extraActivityLogRows,
        cardioSessionRows,
        flexibilityLogRows,
        adjustmentLogRows,
        planCheckpointRows,
        weightEntryRows,
        measurementEntryRows,
        plateauAlertRows,
        skipAlertRows,
        muscleRecoverySettingRows,
        nutritionTargetRows
      ];
}

typedef $$UserProfileRowsTableCreateCompanionBuilder = UserProfileRowsCompanion
    Function({
  required String id,
  Value<String?> name,
  required double heightCm,
  required double weightKg,
  required int age,
  required String sex,
  required String activityLevel,
  required String experienceLevel,
  required int trainingDaysPerWeek,
  required String equipmentContext,
  required String unitPreference,
  required DateTime startDate,
  Value<bool> notificationsEnabled,
  Value<String> navStyle,
  Value<bool> radialHapticsEnabled,
  Value<bool> radialSoundEnabled,
  Value<bool> hasPullUpBar,
  Value<int> rowid,
});
typedef $$UserProfileRowsTableUpdateCompanionBuilder = UserProfileRowsCompanion
    Function({
  Value<String> id,
  Value<String?> name,
  Value<double> heightCm,
  Value<double> weightKg,
  Value<int> age,
  Value<String> sex,
  Value<String> activityLevel,
  Value<String> experienceLevel,
  Value<int> trainingDaysPerWeek,
  Value<String> equipmentContext,
  Value<String> unitPreference,
  Value<DateTime> startDate,
  Value<bool> notificationsEnabled,
  Value<String> navStyle,
  Value<bool> radialHapticsEnabled,
  Value<bool> radialSoundEnabled,
  Value<bool> hasPullUpBar,
  Value<int> rowid,
});

class $$UserProfileRowsTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfileRowsTable> {
  $$UserProfileRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get heightCm => $composableBuilder(
      column: $table.heightCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get weightKg => $composableBuilder(
      column: $table.weightKg, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get age => $composableBuilder(
      column: $table.age, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sex => $composableBuilder(
      column: $table.sex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get activityLevel => $composableBuilder(
      column: $table.activityLevel, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get experienceLevel => $composableBuilder(
      column: $table.experienceLevel,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get trainingDaysPerWeek => $composableBuilder(
      column: $table.trainingDaysPerWeek,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get equipmentContext => $composableBuilder(
      column: $table.equipmentContext,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unitPreference => $composableBuilder(
      column: $table.unitPreference,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
      column: $table.notificationsEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get navStyle => $composableBuilder(
      column: $table.navStyle, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get radialHapticsEnabled => $composableBuilder(
      column: $table.radialHapticsEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get radialSoundEnabled => $composableBuilder(
      column: $table.radialSoundEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hasPullUpBar => $composableBuilder(
      column: $table.hasPullUpBar, builder: (column) => ColumnFilters(column));
}

class $$UserProfileRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfileRowsTable> {
  $$UserProfileRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get heightCm => $composableBuilder(
      column: $table.heightCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get weightKg => $composableBuilder(
      column: $table.weightKg, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get age => $composableBuilder(
      column: $table.age, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sex => $composableBuilder(
      column: $table.sex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get activityLevel => $composableBuilder(
      column: $table.activityLevel,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get experienceLevel => $composableBuilder(
      column: $table.experienceLevel,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get trainingDaysPerWeek => $composableBuilder(
      column: $table.trainingDaysPerWeek,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get equipmentContext => $composableBuilder(
      column: $table.equipmentContext,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unitPreference => $composableBuilder(
      column: $table.unitPreference,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
      column: $table.notificationsEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get navStyle => $composableBuilder(
      column: $table.navStyle, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get radialHapticsEnabled => $composableBuilder(
      column: $table.radialHapticsEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get radialSoundEnabled => $composableBuilder(
      column: $table.radialSoundEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hasPullUpBar => $composableBuilder(
      column: $table.hasPullUpBar,
      builder: (column) => ColumnOrderings(column));
}

class $$UserProfileRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfileRowsTable> {
  $$UserProfileRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<String> get activityLevel => $composableBuilder(
      column: $table.activityLevel, builder: (column) => column);

  GeneratedColumn<String> get experienceLevel => $composableBuilder(
      column: $table.experienceLevel, builder: (column) => column);

  GeneratedColumn<int> get trainingDaysPerWeek => $composableBuilder(
      column: $table.trainingDaysPerWeek, builder: (column) => column);

  GeneratedColumn<String> get equipmentContext => $composableBuilder(
      column: $table.equipmentContext, builder: (column) => column);

  GeneratedColumn<String> get unitPreference => $composableBuilder(
      column: $table.unitPreference, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
      column: $table.notificationsEnabled, builder: (column) => column);

  GeneratedColumn<String> get navStyle =>
      $composableBuilder(column: $table.navStyle, builder: (column) => column);

  GeneratedColumn<bool> get radialHapticsEnabled => $composableBuilder(
      column: $table.radialHapticsEnabled, builder: (column) => column);

  GeneratedColumn<bool> get radialSoundEnabled => $composableBuilder(
      column: $table.radialSoundEnabled, builder: (column) => column);

  GeneratedColumn<bool> get hasPullUpBar => $composableBuilder(
      column: $table.hasPullUpBar, builder: (column) => column);
}

class $$UserProfileRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserProfileRowsTable,
    UserProfileRow,
    $$UserProfileRowsTableFilterComposer,
    $$UserProfileRowsTableOrderingComposer,
    $$UserProfileRowsTableAnnotationComposer,
    $$UserProfileRowsTableCreateCompanionBuilder,
    $$UserProfileRowsTableUpdateCompanionBuilder,
    (
      UserProfileRow,
      BaseReferences<_$AppDatabase, $UserProfileRowsTable, UserProfileRow>
    ),
    UserProfileRow,
    PrefetchHooks Function()> {
  $$UserProfileRowsTableTableManager(
      _$AppDatabase db, $UserProfileRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfileRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfileRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfileRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> name = const Value.absent(),
            Value<double> heightCm = const Value.absent(),
            Value<double> weightKg = const Value.absent(),
            Value<int> age = const Value.absent(),
            Value<String> sex = const Value.absent(),
            Value<String> activityLevel = const Value.absent(),
            Value<String> experienceLevel = const Value.absent(),
            Value<int> trainingDaysPerWeek = const Value.absent(),
            Value<String> equipmentContext = const Value.absent(),
            Value<String> unitPreference = const Value.absent(),
            Value<DateTime> startDate = const Value.absent(),
            Value<bool> notificationsEnabled = const Value.absent(),
            Value<String> navStyle = const Value.absent(),
            Value<bool> radialHapticsEnabled = const Value.absent(),
            Value<bool> radialSoundEnabled = const Value.absent(),
            Value<bool> hasPullUpBar = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserProfileRowsCompanion(
            id: id,
            name: name,
            heightCm: heightCm,
            weightKg: weightKg,
            age: age,
            sex: sex,
            activityLevel: activityLevel,
            experienceLevel: experienceLevel,
            trainingDaysPerWeek: trainingDaysPerWeek,
            equipmentContext: equipmentContext,
            unitPreference: unitPreference,
            startDate: startDate,
            notificationsEnabled: notificationsEnabled,
            navStyle: navStyle,
            radialHapticsEnabled: radialHapticsEnabled,
            radialSoundEnabled: radialSoundEnabled,
            hasPullUpBar: hasPullUpBar,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> name = const Value.absent(),
            required double heightCm,
            required double weightKg,
            required int age,
            required String sex,
            required String activityLevel,
            required String experienceLevel,
            required int trainingDaysPerWeek,
            required String equipmentContext,
            required String unitPreference,
            required DateTime startDate,
            Value<bool> notificationsEnabled = const Value.absent(),
            Value<String> navStyle = const Value.absent(),
            Value<bool> radialHapticsEnabled = const Value.absent(),
            Value<bool> radialSoundEnabled = const Value.absent(),
            Value<bool> hasPullUpBar = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserProfileRowsCompanion.insert(
            id: id,
            name: name,
            heightCm: heightCm,
            weightKg: weightKg,
            age: age,
            sex: sex,
            activityLevel: activityLevel,
            experienceLevel: experienceLevel,
            trainingDaysPerWeek: trainingDaysPerWeek,
            equipmentContext: equipmentContext,
            unitPreference: unitPreference,
            startDate: startDate,
            notificationsEnabled: notificationsEnabled,
            navStyle: navStyle,
            radialHapticsEnabled: radialHapticsEnabled,
            radialSoundEnabled: radialSoundEnabled,
            hasPullUpBar: hasPullUpBar,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UserProfileRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UserProfileRowsTable,
    UserProfileRow,
    $$UserProfileRowsTableFilterComposer,
    $$UserProfileRowsTableOrderingComposer,
    $$UserProfileRowsTableAnnotationComposer,
    $$UserProfileRowsTableCreateCompanionBuilder,
    $$UserProfileRowsTableUpdateCompanionBuilder,
    (
      UserProfileRow,
      BaseReferences<_$AppDatabase, $UserProfileRowsTable, UserProfileRow>
    ),
    UserProfileRow,
    PrefetchHooks Function()>;
typedef $$GoalRowsTableCreateCompanionBuilder = GoalRowsCompanion Function({
  required String id,
  required String userId,
  required String goalType,
  required String bodyTypePreset,
  Value<double?> targetWeightKg,
  Value<double?> targetBfPercent,
  required String timelinePreference,
  Value<String> dietType,
  required double currentDailyCalories,
  required DateTime createdDate,
  Value<DateTime?> lastFeedbackCheckDate,
  Value<int> rowid,
});
typedef $$GoalRowsTableUpdateCompanionBuilder = GoalRowsCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String> goalType,
  Value<String> bodyTypePreset,
  Value<double?> targetWeightKg,
  Value<double?> targetBfPercent,
  Value<String> timelinePreference,
  Value<String> dietType,
  Value<double> currentDailyCalories,
  Value<DateTime> createdDate,
  Value<DateTime?> lastFeedbackCheckDate,
  Value<int> rowid,
});

class $$GoalRowsTableFilterComposer
    extends Composer<_$AppDatabase, $GoalRowsTable> {
  $$GoalRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get goalType => $composableBuilder(
      column: $table.goalType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bodyTypePreset => $composableBuilder(
      column: $table.bodyTypePreset,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get targetWeightKg => $composableBuilder(
      column: $table.targetWeightKg,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get targetBfPercent => $composableBuilder(
      column: $table.targetBfPercent,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get timelinePreference => $composableBuilder(
      column: $table.timelinePreference,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dietType => $composableBuilder(
      column: $table.dietType, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get currentDailyCalories => $composableBuilder(
      column: $table.currentDailyCalories,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdDate => $composableBuilder(
      column: $table.createdDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastFeedbackCheckDate => $composableBuilder(
      column: $table.lastFeedbackCheckDate,
      builder: (column) => ColumnFilters(column));
}

class $$GoalRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalRowsTable> {
  $$GoalRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get goalType => $composableBuilder(
      column: $table.goalType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bodyTypePreset => $composableBuilder(
      column: $table.bodyTypePreset,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get targetWeightKg => $composableBuilder(
      column: $table.targetWeightKg,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get targetBfPercent => $composableBuilder(
      column: $table.targetBfPercent,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get timelinePreference => $composableBuilder(
      column: $table.timelinePreference,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dietType => $composableBuilder(
      column: $table.dietType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get currentDailyCalories => $composableBuilder(
      column: $table.currentDailyCalories,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdDate => $composableBuilder(
      column: $table.createdDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastFeedbackCheckDate => $composableBuilder(
      column: $table.lastFeedbackCheckDate,
      builder: (column) => ColumnOrderings(column));
}

class $$GoalRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalRowsTable> {
  $$GoalRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get goalType =>
      $composableBuilder(column: $table.goalType, builder: (column) => column);

  GeneratedColumn<String> get bodyTypePreset => $composableBuilder(
      column: $table.bodyTypePreset, builder: (column) => column);

  GeneratedColumn<double> get targetWeightKg => $composableBuilder(
      column: $table.targetWeightKg, builder: (column) => column);

  GeneratedColumn<double> get targetBfPercent => $composableBuilder(
      column: $table.targetBfPercent, builder: (column) => column);

  GeneratedColumn<String> get timelinePreference => $composableBuilder(
      column: $table.timelinePreference, builder: (column) => column);

  GeneratedColumn<String> get dietType =>
      $composableBuilder(column: $table.dietType, builder: (column) => column);

  GeneratedColumn<double> get currentDailyCalories => $composableBuilder(
      column: $table.currentDailyCalories, builder: (column) => column);

  GeneratedColumn<DateTime> get createdDate => $composableBuilder(
      column: $table.createdDate, builder: (column) => column);

  GeneratedColumn<DateTime> get lastFeedbackCheckDate => $composableBuilder(
      column: $table.lastFeedbackCheckDate, builder: (column) => column);
}

class $$GoalRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $GoalRowsTable,
    GoalRow,
    $$GoalRowsTableFilterComposer,
    $$GoalRowsTableOrderingComposer,
    $$GoalRowsTableAnnotationComposer,
    $$GoalRowsTableCreateCompanionBuilder,
    $$GoalRowsTableUpdateCompanionBuilder,
    (GoalRow, BaseReferences<_$AppDatabase, $GoalRowsTable, GoalRow>),
    GoalRow,
    PrefetchHooks Function()> {
  $$GoalRowsTableTableManager(_$AppDatabase db, $GoalRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> goalType = const Value.absent(),
            Value<String> bodyTypePreset = const Value.absent(),
            Value<double?> targetWeightKg = const Value.absent(),
            Value<double?> targetBfPercent = const Value.absent(),
            Value<String> timelinePreference = const Value.absent(),
            Value<String> dietType = const Value.absent(),
            Value<double> currentDailyCalories = const Value.absent(),
            Value<DateTime> createdDate = const Value.absent(),
            Value<DateTime?> lastFeedbackCheckDate = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GoalRowsCompanion(
            id: id,
            userId: userId,
            goalType: goalType,
            bodyTypePreset: bodyTypePreset,
            targetWeightKg: targetWeightKg,
            targetBfPercent: targetBfPercent,
            timelinePreference: timelinePreference,
            dietType: dietType,
            currentDailyCalories: currentDailyCalories,
            createdDate: createdDate,
            lastFeedbackCheckDate: lastFeedbackCheckDate,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String goalType,
            required String bodyTypePreset,
            Value<double?> targetWeightKg = const Value.absent(),
            Value<double?> targetBfPercent = const Value.absent(),
            required String timelinePreference,
            Value<String> dietType = const Value.absent(),
            required double currentDailyCalories,
            required DateTime createdDate,
            Value<DateTime?> lastFeedbackCheckDate = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GoalRowsCompanion.insert(
            id: id,
            userId: userId,
            goalType: goalType,
            bodyTypePreset: bodyTypePreset,
            targetWeightKg: targetWeightKg,
            targetBfPercent: targetBfPercent,
            timelinePreference: timelinePreference,
            dietType: dietType,
            currentDailyCalories: currentDailyCalories,
            createdDate: createdDate,
            lastFeedbackCheckDate: lastFeedbackCheckDate,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$GoalRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $GoalRowsTable,
    GoalRow,
    $$GoalRowsTableFilterComposer,
    $$GoalRowsTableOrderingComposer,
    $$GoalRowsTableAnnotationComposer,
    $$GoalRowsTableCreateCompanionBuilder,
    $$GoalRowsTableUpdateCompanionBuilder,
    (GoalRow, BaseReferences<_$AppDatabase, $GoalRowsTable, GoalRow>),
    GoalRow,
    PrefetchHooks Function()>;
typedef $$ExerciseRowsTableCreateCompanionBuilder = ExerciseRowsCompanion
    Function({
  required String id,
  required String name,
  required String primaryMuscle,
  required String secondaryMusclesCsv,
  required String equipmentNeeded,
  required String difficulty,
  Value<int?> bodyweightProgressionTier,
  Value<bool> isDeadlift,
  Value<bool> isCompound,
  Value<int> rowid,
});
typedef $$ExerciseRowsTableUpdateCompanionBuilder = ExerciseRowsCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<String> primaryMuscle,
  Value<String> secondaryMusclesCsv,
  Value<String> equipmentNeeded,
  Value<String> difficulty,
  Value<int?> bodyweightProgressionTier,
  Value<bool> isDeadlift,
  Value<bool> isCompound,
  Value<int> rowid,
});

class $$ExerciseRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseRowsTable> {
  $$ExerciseRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get primaryMuscle => $composableBuilder(
      column: $table.primaryMuscle, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get secondaryMusclesCsv => $composableBuilder(
      column: $table.secondaryMusclesCsv,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get equipmentNeeded => $composableBuilder(
      column: $table.equipmentNeeded,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get bodyweightProgressionTier => $composableBuilder(
      column: $table.bodyweightProgressionTier,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeadlift => $composableBuilder(
      column: $table.isDeadlift, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isCompound => $composableBuilder(
      column: $table.isCompound, builder: (column) => ColumnFilters(column));
}

class $$ExerciseRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseRowsTable> {
  $$ExerciseRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get primaryMuscle => $composableBuilder(
      column: $table.primaryMuscle,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get secondaryMusclesCsv => $composableBuilder(
      column: $table.secondaryMusclesCsv,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get equipmentNeeded => $composableBuilder(
      column: $table.equipmentNeeded,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get bodyweightProgressionTier => $composableBuilder(
      column: $table.bodyweightProgressionTier,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeadlift => $composableBuilder(
      column: $table.isDeadlift, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isCompound => $composableBuilder(
      column: $table.isCompound, builder: (column) => ColumnOrderings(column));
}

class $$ExerciseRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseRowsTable> {
  $$ExerciseRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get primaryMuscle => $composableBuilder(
      column: $table.primaryMuscle, builder: (column) => column);

  GeneratedColumn<String> get secondaryMusclesCsv => $composableBuilder(
      column: $table.secondaryMusclesCsv, builder: (column) => column);

  GeneratedColumn<String> get equipmentNeeded => $composableBuilder(
      column: $table.equipmentNeeded, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => column);

  GeneratedColumn<int> get bodyweightProgressionTier => $composableBuilder(
      column: $table.bodyweightProgressionTier, builder: (column) => column);

  GeneratedColumn<bool> get isDeadlift => $composableBuilder(
      column: $table.isDeadlift, builder: (column) => column);

  GeneratedColumn<bool> get isCompound => $composableBuilder(
      column: $table.isCompound, builder: (column) => column);
}

class $$ExerciseRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ExerciseRowsTable,
    ExerciseRow,
    $$ExerciseRowsTableFilterComposer,
    $$ExerciseRowsTableOrderingComposer,
    $$ExerciseRowsTableAnnotationComposer,
    $$ExerciseRowsTableCreateCompanionBuilder,
    $$ExerciseRowsTableUpdateCompanionBuilder,
    (
      ExerciseRow,
      BaseReferences<_$AppDatabase, $ExerciseRowsTable, ExerciseRow>
    ),
    ExerciseRow,
    PrefetchHooks Function()> {
  $$ExerciseRowsTableTableManager(_$AppDatabase db, $ExerciseRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExerciseRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> primaryMuscle = const Value.absent(),
            Value<String> secondaryMusclesCsv = const Value.absent(),
            Value<String> equipmentNeeded = const Value.absent(),
            Value<String> difficulty = const Value.absent(),
            Value<int?> bodyweightProgressionTier = const Value.absent(),
            Value<bool> isDeadlift = const Value.absent(),
            Value<bool> isCompound = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ExerciseRowsCompanion(
            id: id,
            name: name,
            primaryMuscle: primaryMuscle,
            secondaryMusclesCsv: secondaryMusclesCsv,
            equipmentNeeded: equipmentNeeded,
            difficulty: difficulty,
            bodyweightProgressionTier: bodyweightProgressionTier,
            isDeadlift: isDeadlift,
            isCompound: isCompound,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String primaryMuscle,
            required String secondaryMusclesCsv,
            required String equipmentNeeded,
            required String difficulty,
            Value<int?> bodyweightProgressionTier = const Value.absent(),
            Value<bool> isDeadlift = const Value.absent(),
            Value<bool> isCompound = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ExerciseRowsCompanion.insert(
            id: id,
            name: name,
            primaryMuscle: primaryMuscle,
            secondaryMusclesCsv: secondaryMusclesCsv,
            equipmentNeeded: equipmentNeeded,
            difficulty: difficulty,
            bodyweightProgressionTier: bodyweightProgressionTier,
            isDeadlift: isDeadlift,
            isCompound: isCompound,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ExerciseRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ExerciseRowsTable,
    ExerciseRow,
    $$ExerciseRowsTableFilterComposer,
    $$ExerciseRowsTableOrderingComposer,
    $$ExerciseRowsTableAnnotationComposer,
    $$ExerciseRowsTableCreateCompanionBuilder,
    $$ExerciseRowsTableUpdateCompanionBuilder,
    (
      ExerciseRow,
      BaseReferences<_$AppDatabase, $ExerciseRowsTable, ExerciseRow>
    ),
    ExerciseRow,
    PrefetchHooks Function()>;
typedef $$MuscleLedgerRowsTableCreateCompanionBuilder
    = MuscleLedgerRowsCompanion Function({
  required String muscleGroup,
  required DateTime weekStartDate,
  Value<double> completedSets,
  Value<double> bonusSets,
  required double targetSets,
  Value<double> carriedForwardSets,
  Value<DateTime?> lastTrainedDate,
  Value<int> rowid,
});
typedef $$MuscleLedgerRowsTableUpdateCompanionBuilder
    = MuscleLedgerRowsCompanion Function({
  Value<String> muscleGroup,
  Value<DateTime> weekStartDate,
  Value<double> completedSets,
  Value<double> bonusSets,
  Value<double> targetSets,
  Value<double> carriedForwardSets,
  Value<DateTime?> lastTrainedDate,
  Value<int> rowid,
});

class $$MuscleLedgerRowsTableFilterComposer
    extends Composer<_$AppDatabase, $MuscleLedgerRowsTable> {
  $$MuscleLedgerRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get weekStartDate => $composableBuilder(
      column: $table.weekStartDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get completedSets => $composableBuilder(
      column: $table.completedSets, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get bonusSets => $composableBuilder(
      column: $table.bonusSets, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get targetSets => $composableBuilder(
      column: $table.targetSets, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get carriedForwardSets => $composableBuilder(
      column: $table.carriedForwardSets,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastTrainedDate => $composableBuilder(
      column: $table.lastTrainedDate,
      builder: (column) => ColumnFilters(column));
}

class $$MuscleLedgerRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $MuscleLedgerRowsTable> {
  $$MuscleLedgerRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get weekStartDate => $composableBuilder(
      column: $table.weekStartDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get completedSets => $composableBuilder(
      column: $table.completedSets,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get bonusSets => $composableBuilder(
      column: $table.bonusSets, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get targetSets => $composableBuilder(
      column: $table.targetSets, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get carriedForwardSets => $composableBuilder(
      column: $table.carriedForwardSets,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastTrainedDate => $composableBuilder(
      column: $table.lastTrainedDate,
      builder: (column) => ColumnOrderings(column));
}

class $$MuscleLedgerRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MuscleLedgerRowsTable> {
  $$MuscleLedgerRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => column);

  GeneratedColumn<DateTime> get weekStartDate => $composableBuilder(
      column: $table.weekStartDate, builder: (column) => column);

  GeneratedColumn<double> get completedSets => $composableBuilder(
      column: $table.completedSets, builder: (column) => column);

  GeneratedColumn<double> get bonusSets =>
      $composableBuilder(column: $table.bonusSets, builder: (column) => column);

  GeneratedColumn<double> get targetSets => $composableBuilder(
      column: $table.targetSets, builder: (column) => column);

  GeneratedColumn<double> get carriedForwardSets => $composableBuilder(
      column: $table.carriedForwardSets, builder: (column) => column);

  GeneratedColumn<DateTime> get lastTrainedDate => $composableBuilder(
      column: $table.lastTrainedDate, builder: (column) => column);
}

class $$MuscleLedgerRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MuscleLedgerRowsTable,
    MuscleLedgerRow,
    $$MuscleLedgerRowsTableFilterComposer,
    $$MuscleLedgerRowsTableOrderingComposer,
    $$MuscleLedgerRowsTableAnnotationComposer,
    $$MuscleLedgerRowsTableCreateCompanionBuilder,
    $$MuscleLedgerRowsTableUpdateCompanionBuilder,
    (
      MuscleLedgerRow,
      BaseReferences<_$AppDatabase, $MuscleLedgerRowsTable, MuscleLedgerRow>
    ),
    MuscleLedgerRow,
    PrefetchHooks Function()> {
  $$MuscleLedgerRowsTableTableManager(
      _$AppDatabase db, $MuscleLedgerRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MuscleLedgerRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MuscleLedgerRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MuscleLedgerRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> muscleGroup = const Value.absent(),
            Value<DateTime> weekStartDate = const Value.absent(),
            Value<double> completedSets = const Value.absent(),
            Value<double> bonusSets = const Value.absent(),
            Value<double> targetSets = const Value.absent(),
            Value<double> carriedForwardSets = const Value.absent(),
            Value<DateTime?> lastTrainedDate = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MuscleLedgerRowsCompanion(
            muscleGroup: muscleGroup,
            weekStartDate: weekStartDate,
            completedSets: completedSets,
            bonusSets: bonusSets,
            targetSets: targetSets,
            carriedForwardSets: carriedForwardSets,
            lastTrainedDate: lastTrainedDate,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String muscleGroup,
            required DateTime weekStartDate,
            Value<double> completedSets = const Value.absent(),
            Value<double> bonusSets = const Value.absent(),
            required double targetSets,
            Value<double> carriedForwardSets = const Value.absent(),
            Value<DateTime?> lastTrainedDate = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MuscleLedgerRowsCompanion.insert(
            muscleGroup: muscleGroup,
            weekStartDate: weekStartDate,
            completedSets: completedSets,
            bonusSets: bonusSets,
            targetSets: targetSets,
            carriedForwardSets: carriedForwardSets,
            lastTrainedDate: lastTrainedDate,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MuscleLedgerRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MuscleLedgerRowsTable,
    MuscleLedgerRow,
    $$MuscleLedgerRowsTableFilterComposer,
    $$MuscleLedgerRowsTableOrderingComposer,
    $$MuscleLedgerRowsTableAnnotationComposer,
    $$MuscleLedgerRowsTableCreateCompanionBuilder,
    $$MuscleLedgerRowsTableUpdateCompanionBuilder,
    (
      MuscleLedgerRow,
      BaseReferences<_$AppDatabase, $MuscleLedgerRowsTable, MuscleLedgerRow>
    ),
    MuscleLedgerRow,
    PrefetchHooks Function()>;
typedef $$DailyMuscleStatusRowsTableCreateCompanionBuilder
    = DailyMuscleStatusRowsCompanion Function({
  required String dateKey,
  required DateTime date,
  required String muscleGroup,
  required String status,
  Value<double> setsLogged,
  Value<double> setsScheduled,
  Value<int> rowid,
});
typedef $$DailyMuscleStatusRowsTableUpdateCompanionBuilder
    = DailyMuscleStatusRowsCompanion Function({
  Value<String> dateKey,
  Value<DateTime> date,
  Value<String> muscleGroup,
  Value<String> status,
  Value<double> setsLogged,
  Value<double> setsScheduled,
  Value<int> rowid,
});

class $$DailyMuscleStatusRowsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyMuscleStatusRowsTable> {
  $$DailyMuscleStatusRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get setsLogged => $composableBuilder(
      column: $table.setsLogged, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get setsScheduled => $composableBuilder(
      column: $table.setsScheduled, builder: (column) => ColumnFilters(column));
}

class $$DailyMuscleStatusRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyMuscleStatusRowsTable> {
  $$DailyMuscleStatusRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get setsLogged => $composableBuilder(
      column: $table.setsLogged, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get setsScheduled => $composableBuilder(
      column: $table.setsScheduled,
      builder: (column) => ColumnOrderings(column));
}

class $$DailyMuscleStatusRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyMuscleStatusRowsTable> {
  $$DailyMuscleStatusRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get setsLogged => $composableBuilder(
      column: $table.setsLogged, builder: (column) => column);

  GeneratedColumn<double> get setsScheduled => $composableBuilder(
      column: $table.setsScheduled, builder: (column) => column);
}

class $$DailyMuscleStatusRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DailyMuscleStatusRowsTable,
    DailyMuscleStatusRow,
    $$DailyMuscleStatusRowsTableFilterComposer,
    $$DailyMuscleStatusRowsTableOrderingComposer,
    $$DailyMuscleStatusRowsTableAnnotationComposer,
    $$DailyMuscleStatusRowsTableCreateCompanionBuilder,
    $$DailyMuscleStatusRowsTableUpdateCompanionBuilder,
    (
      DailyMuscleStatusRow,
      BaseReferences<_$AppDatabase, $DailyMuscleStatusRowsTable,
          DailyMuscleStatusRow>
    ),
    DailyMuscleStatusRow,
    PrefetchHooks Function()> {
  $$DailyMuscleStatusRowsTableTableManager(
      _$AppDatabase db, $DailyMuscleStatusRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyMuscleStatusRowsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyMuscleStatusRowsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyMuscleStatusRowsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> dateKey = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<String> muscleGroup = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<double> setsLogged = const Value.absent(),
            Value<double> setsScheduled = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DailyMuscleStatusRowsCompanion(
            dateKey: dateKey,
            date: date,
            muscleGroup: muscleGroup,
            status: status,
            setsLogged: setsLogged,
            setsScheduled: setsScheduled,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String dateKey,
            required DateTime date,
            required String muscleGroup,
            required String status,
            Value<double> setsLogged = const Value.absent(),
            Value<double> setsScheduled = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DailyMuscleStatusRowsCompanion.insert(
            dateKey: dateKey,
            date: date,
            muscleGroup: muscleGroup,
            status: status,
            setsLogged: setsLogged,
            setsScheduled: setsScheduled,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DailyMuscleStatusRowsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $DailyMuscleStatusRowsTable,
        DailyMuscleStatusRow,
        $$DailyMuscleStatusRowsTableFilterComposer,
        $$DailyMuscleStatusRowsTableOrderingComposer,
        $$DailyMuscleStatusRowsTableAnnotationComposer,
        $$DailyMuscleStatusRowsTableCreateCompanionBuilder,
        $$DailyMuscleStatusRowsTableUpdateCompanionBuilder,
        (
          DailyMuscleStatusRow,
          BaseReferences<_$AppDatabase, $DailyMuscleStatusRowsTable,
              DailyMuscleStatusRow>
        ),
        DailyMuscleStatusRow,
        PrefetchHooks Function()>;
typedef $$WorkoutSessionRowsTableCreateCompanionBuilder
    = WorkoutSessionRowsCompanion Function({
  required String id,
  required DateTime date,
  required String equipmentContext,
  Value<String?> notes,
  Value<int> rowid,
});
typedef $$WorkoutSessionRowsTableUpdateCompanionBuilder
    = WorkoutSessionRowsCompanion Function({
  Value<String> id,
  Value<DateTime> date,
  Value<String> equipmentContext,
  Value<String?> notes,
  Value<int> rowid,
});

class $$WorkoutSessionRowsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSessionRowsTable> {
  $$WorkoutSessionRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get equipmentContext => $composableBuilder(
      column: $table.equipmentContext,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));
}

class $$WorkoutSessionRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSessionRowsTable> {
  $$WorkoutSessionRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get equipmentContext => $composableBuilder(
      column: $table.equipmentContext,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));
}

class $$WorkoutSessionRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSessionRowsTable> {
  $$WorkoutSessionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get equipmentContext => $composableBuilder(
      column: $table.equipmentContext, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$WorkoutSessionRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WorkoutSessionRowsTable,
    WorkoutSessionRow,
    $$WorkoutSessionRowsTableFilterComposer,
    $$WorkoutSessionRowsTableOrderingComposer,
    $$WorkoutSessionRowsTableAnnotationComposer,
    $$WorkoutSessionRowsTableCreateCompanionBuilder,
    $$WorkoutSessionRowsTableUpdateCompanionBuilder,
    (
      WorkoutSessionRow,
      BaseReferences<_$AppDatabase, $WorkoutSessionRowsTable, WorkoutSessionRow>
    ),
    WorkoutSessionRow,
    PrefetchHooks Function()> {
  $$WorkoutSessionRowsTableTableManager(
      _$AppDatabase db, $WorkoutSessionRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSessionRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSessionRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutSessionRowsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<String> equipmentContext = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WorkoutSessionRowsCompanion(
            id: id,
            date: date,
            equipmentContext: equipmentContext,
            notes: notes,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required DateTime date,
            required String equipmentContext,
            Value<String?> notes = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WorkoutSessionRowsCompanion.insert(
            id: id,
            date: date,
            equipmentContext: equipmentContext,
            notes: notes,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$WorkoutSessionRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WorkoutSessionRowsTable,
    WorkoutSessionRow,
    $$WorkoutSessionRowsTableFilterComposer,
    $$WorkoutSessionRowsTableOrderingComposer,
    $$WorkoutSessionRowsTableAnnotationComposer,
    $$WorkoutSessionRowsTableCreateCompanionBuilder,
    $$WorkoutSessionRowsTableUpdateCompanionBuilder,
    (
      WorkoutSessionRow,
      BaseReferences<_$AppDatabase, $WorkoutSessionRowsTable, WorkoutSessionRow>
    ),
    WorkoutSessionRow,
    PrefetchHooks Function()>;
typedef $$SessionExerciseRowsTableCreateCompanionBuilder
    = SessionExerciseRowsCompanion Function({
  Value<int> id,
  required String sessionId,
  required String exerciseId,
  required int sortOrder,
});
typedef $$SessionExerciseRowsTableUpdateCompanionBuilder
    = SessionExerciseRowsCompanion Function({
  Value<int> id,
  Value<String> sessionId,
  Value<String> exerciseId,
  Value<int> sortOrder,
});

class $$SessionExerciseRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionExerciseRowsTable> {
  $$SessionExerciseRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sessionId => $composableBuilder(
      column: $table.sessionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get exerciseId => $composableBuilder(
      column: $table.exerciseId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$SessionExerciseRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionExerciseRowsTable> {
  $$SessionExerciseRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sessionId => $composableBuilder(
      column: $table.sessionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get exerciseId => $composableBuilder(
      column: $table.exerciseId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$SessionExerciseRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionExerciseRowsTable> {
  $$SessionExerciseRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
      column: $table.exerciseId, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$SessionExerciseRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SessionExerciseRowsTable,
    SessionExerciseRow,
    $$SessionExerciseRowsTableFilterComposer,
    $$SessionExerciseRowsTableOrderingComposer,
    $$SessionExerciseRowsTableAnnotationComposer,
    $$SessionExerciseRowsTableCreateCompanionBuilder,
    $$SessionExerciseRowsTableUpdateCompanionBuilder,
    (
      SessionExerciseRow,
      BaseReferences<_$AppDatabase, $SessionExerciseRowsTable,
          SessionExerciseRow>
    ),
    SessionExerciseRow,
    PrefetchHooks Function()> {
  $$SessionExerciseRowsTableTableManager(
      _$AppDatabase db, $SessionExerciseRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionExerciseRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionExerciseRowsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionExerciseRowsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> sessionId = const Value.absent(),
            Value<String> exerciseId = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
          }) =>
              SessionExerciseRowsCompanion(
            id: id,
            sessionId: sessionId,
            exerciseId: exerciseId,
            sortOrder: sortOrder,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String sessionId,
            required String exerciseId,
            required int sortOrder,
          }) =>
              SessionExerciseRowsCompanion.insert(
            id: id,
            sessionId: sessionId,
            exerciseId: exerciseId,
            sortOrder: sortOrder,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SessionExerciseRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SessionExerciseRowsTable,
    SessionExerciseRow,
    $$SessionExerciseRowsTableFilterComposer,
    $$SessionExerciseRowsTableOrderingComposer,
    $$SessionExerciseRowsTableAnnotationComposer,
    $$SessionExerciseRowsTableCreateCompanionBuilder,
    $$SessionExerciseRowsTableUpdateCompanionBuilder,
    (
      SessionExerciseRow,
      BaseReferences<_$AppDatabase, $SessionExerciseRowsTable,
          SessionExerciseRow>
    ),
    SessionExerciseRow,
    PrefetchHooks Function()>;
typedef $$LoggedSetRowsTableCreateCompanionBuilder = LoggedSetRowsCompanion
    Function({
  Value<int> id,
  required int sessionExerciseId,
  required int setIndex,
  required int reps,
  required double weightKg,
  Value<double?> rpe,
});
typedef $$LoggedSetRowsTableUpdateCompanionBuilder = LoggedSetRowsCompanion
    Function({
  Value<int> id,
  Value<int> sessionExerciseId,
  Value<int> setIndex,
  Value<int> reps,
  Value<double> weightKg,
  Value<double?> rpe,
});

class $$LoggedSetRowsTableFilterComposer
    extends Composer<_$AppDatabase, $LoggedSetRowsTable> {
  $$LoggedSetRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sessionExerciseId => $composableBuilder(
      column: $table.sessionExerciseId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get setIndex => $composableBuilder(
      column: $table.setIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reps => $composableBuilder(
      column: $table.reps, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get weightKg => $composableBuilder(
      column: $table.weightKg, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rpe => $composableBuilder(
      column: $table.rpe, builder: (column) => ColumnFilters(column));
}

class $$LoggedSetRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $LoggedSetRowsTable> {
  $$LoggedSetRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sessionExerciseId => $composableBuilder(
      column: $table.sessionExerciseId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get setIndex => $composableBuilder(
      column: $table.setIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reps => $composableBuilder(
      column: $table.reps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get weightKg => $composableBuilder(
      column: $table.weightKg, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rpe => $composableBuilder(
      column: $table.rpe, builder: (column) => ColumnOrderings(column));
}

class $$LoggedSetRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoggedSetRowsTable> {
  $$LoggedSetRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sessionExerciseId => $composableBuilder(
      column: $table.sessionExerciseId, builder: (column) => column);

  GeneratedColumn<int> get setIndex =>
      $composableBuilder(column: $table.setIndex, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get rpe =>
      $composableBuilder(column: $table.rpe, builder: (column) => column);
}

class $$LoggedSetRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LoggedSetRowsTable,
    LoggedSetRow,
    $$LoggedSetRowsTableFilterComposer,
    $$LoggedSetRowsTableOrderingComposer,
    $$LoggedSetRowsTableAnnotationComposer,
    $$LoggedSetRowsTableCreateCompanionBuilder,
    $$LoggedSetRowsTableUpdateCompanionBuilder,
    (
      LoggedSetRow,
      BaseReferences<_$AppDatabase, $LoggedSetRowsTable, LoggedSetRow>
    ),
    LoggedSetRow,
    PrefetchHooks Function()> {
  $$LoggedSetRowsTableTableManager(_$AppDatabase db, $LoggedSetRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoggedSetRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoggedSetRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoggedSetRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> sessionExerciseId = const Value.absent(),
            Value<int> setIndex = const Value.absent(),
            Value<int> reps = const Value.absent(),
            Value<double> weightKg = const Value.absent(),
            Value<double?> rpe = const Value.absent(),
          }) =>
              LoggedSetRowsCompanion(
            id: id,
            sessionExerciseId: sessionExerciseId,
            setIndex: setIndex,
            reps: reps,
            weightKg: weightKg,
            rpe: rpe,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int sessionExerciseId,
            required int setIndex,
            required int reps,
            required double weightKg,
            Value<double?> rpe = const Value.absent(),
          }) =>
              LoggedSetRowsCompanion.insert(
            id: id,
            sessionExerciseId: sessionExerciseId,
            setIndex: setIndex,
            reps: reps,
            weightKg: weightKg,
            rpe: rpe,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LoggedSetRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LoggedSetRowsTable,
    LoggedSetRow,
    $$LoggedSetRowsTableFilterComposer,
    $$LoggedSetRowsTableOrderingComposer,
    $$LoggedSetRowsTableAnnotationComposer,
    $$LoggedSetRowsTableCreateCompanionBuilder,
    $$LoggedSetRowsTableUpdateCompanionBuilder,
    (
      LoggedSetRow,
      BaseReferences<_$AppDatabase, $LoggedSetRowsTable, LoggedSetRow>
    ),
    LoggedSetRow,
    PrefetchHooks Function()>;
typedef $$ExtraActivityLogRowsTableCreateCompanionBuilder
    = ExtraActivityLogRowsCompanion Function({
  required String id,
  required DateTime date,
  required String activityType,
  required String description,
  required String muscleGroupTag,
  required double quantity,
  required double bonusSetCredit,
  Value<int> rowid,
});
typedef $$ExtraActivityLogRowsTableUpdateCompanionBuilder
    = ExtraActivityLogRowsCompanion Function({
  Value<String> id,
  Value<DateTime> date,
  Value<String> activityType,
  Value<String> description,
  Value<String> muscleGroupTag,
  Value<double> quantity,
  Value<double> bonusSetCredit,
  Value<int> rowid,
});

class $$ExtraActivityLogRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ExtraActivityLogRowsTable> {
  $$ExtraActivityLogRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get activityType => $composableBuilder(
      column: $table.activityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get muscleGroupTag => $composableBuilder(
      column: $table.muscleGroupTag,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get bonusSetCredit => $composableBuilder(
      column: $table.bonusSetCredit,
      builder: (column) => ColumnFilters(column));
}

class $$ExtraActivityLogRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExtraActivityLogRowsTable> {
  $$ExtraActivityLogRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get activityType => $composableBuilder(
      column: $table.activityType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get muscleGroupTag => $composableBuilder(
      column: $table.muscleGroupTag,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get bonusSetCredit => $composableBuilder(
      column: $table.bonusSetCredit,
      builder: (column) => ColumnOrderings(column));
}

class $$ExtraActivityLogRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExtraActivityLogRowsTable> {
  $$ExtraActivityLogRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get activityType => $composableBuilder(
      column: $table.activityType, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get muscleGroupTag => $composableBuilder(
      column: $table.muscleGroupTag, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get bonusSetCredit => $composableBuilder(
      column: $table.bonusSetCredit, builder: (column) => column);
}

class $$ExtraActivityLogRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ExtraActivityLogRowsTable,
    ExtraActivityLogRow,
    $$ExtraActivityLogRowsTableFilterComposer,
    $$ExtraActivityLogRowsTableOrderingComposer,
    $$ExtraActivityLogRowsTableAnnotationComposer,
    $$ExtraActivityLogRowsTableCreateCompanionBuilder,
    $$ExtraActivityLogRowsTableUpdateCompanionBuilder,
    (
      ExtraActivityLogRow,
      BaseReferences<_$AppDatabase, $ExtraActivityLogRowsTable,
          ExtraActivityLogRow>
    ),
    ExtraActivityLogRow,
    PrefetchHooks Function()> {
  $$ExtraActivityLogRowsTableTableManager(
      _$AppDatabase db, $ExtraActivityLogRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExtraActivityLogRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExtraActivityLogRowsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExtraActivityLogRowsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<String> activityType = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<String> muscleGroupTag = const Value.absent(),
            Value<double> quantity = const Value.absent(),
            Value<double> bonusSetCredit = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ExtraActivityLogRowsCompanion(
            id: id,
            date: date,
            activityType: activityType,
            description: description,
            muscleGroupTag: muscleGroupTag,
            quantity: quantity,
            bonusSetCredit: bonusSetCredit,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required DateTime date,
            required String activityType,
            required String description,
            required String muscleGroupTag,
            required double quantity,
            required double bonusSetCredit,
            Value<int> rowid = const Value.absent(),
          }) =>
              ExtraActivityLogRowsCompanion.insert(
            id: id,
            date: date,
            activityType: activityType,
            description: description,
            muscleGroupTag: muscleGroupTag,
            quantity: quantity,
            bonusSetCredit: bonusSetCredit,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ExtraActivityLogRowsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $ExtraActivityLogRowsTable,
        ExtraActivityLogRow,
        $$ExtraActivityLogRowsTableFilterComposer,
        $$ExtraActivityLogRowsTableOrderingComposer,
        $$ExtraActivityLogRowsTableAnnotationComposer,
        $$ExtraActivityLogRowsTableCreateCompanionBuilder,
        $$ExtraActivityLogRowsTableUpdateCompanionBuilder,
        (
          ExtraActivityLogRow,
          BaseReferences<_$AppDatabase, $ExtraActivityLogRowsTable,
              ExtraActivityLogRow>
        ),
        ExtraActivityLogRow,
        PrefetchHooks Function()>;
typedef $$CardioSessionRowsTableCreateCompanionBuilder
    = CardioSessionRowsCompanion Function({
  required String id,
  required DateTime date,
  required String type,
  required double durationMinutes,
  Value<double?> distanceKm,
  required String intensityZone,
  required double estimatedCaloriesBurned,
  Value<String?> notes,
  Value<int> rowid,
});
typedef $$CardioSessionRowsTableUpdateCompanionBuilder
    = CardioSessionRowsCompanion Function({
  Value<String> id,
  Value<DateTime> date,
  Value<String> type,
  Value<double> durationMinutes,
  Value<double?> distanceKm,
  Value<String> intensityZone,
  Value<double> estimatedCaloriesBurned,
  Value<String?> notes,
  Value<int> rowid,
});

class $$CardioSessionRowsTableFilterComposer
    extends Composer<_$AppDatabase, $CardioSessionRowsTable> {
  $$CardioSessionRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get durationMinutes => $composableBuilder(
      column: $table.durationMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get distanceKm => $composableBuilder(
      column: $table.distanceKm, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get intensityZone => $composableBuilder(
      column: $table.intensityZone, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get estimatedCaloriesBurned => $composableBuilder(
      column: $table.estimatedCaloriesBurned,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));
}

class $$CardioSessionRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $CardioSessionRowsTable> {
  $$CardioSessionRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get durationMinutes => $composableBuilder(
      column: $table.durationMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get distanceKm => $composableBuilder(
      column: $table.distanceKm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get intensityZone => $composableBuilder(
      column: $table.intensityZone,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get estimatedCaloriesBurned => $composableBuilder(
      column: $table.estimatedCaloriesBurned,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));
}

class $$CardioSessionRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardioSessionRowsTable> {
  $$CardioSessionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get durationMinutes => $composableBuilder(
      column: $table.durationMinutes, builder: (column) => column);

  GeneratedColumn<double> get distanceKm => $composableBuilder(
      column: $table.distanceKm, builder: (column) => column);

  GeneratedColumn<String> get intensityZone => $composableBuilder(
      column: $table.intensityZone, builder: (column) => column);

  GeneratedColumn<double> get estimatedCaloriesBurned => $composableBuilder(
      column: $table.estimatedCaloriesBurned, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$CardioSessionRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CardioSessionRowsTable,
    CardioSessionRow,
    $$CardioSessionRowsTableFilterComposer,
    $$CardioSessionRowsTableOrderingComposer,
    $$CardioSessionRowsTableAnnotationComposer,
    $$CardioSessionRowsTableCreateCompanionBuilder,
    $$CardioSessionRowsTableUpdateCompanionBuilder,
    (
      CardioSessionRow,
      BaseReferences<_$AppDatabase, $CardioSessionRowsTable, CardioSessionRow>
    ),
    CardioSessionRow,
    PrefetchHooks Function()> {
  $$CardioSessionRowsTableTableManager(
      _$AppDatabase db, $CardioSessionRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardioSessionRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardioSessionRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardioSessionRowsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<double> durationMinutes = const Value.absent(),
            Value<double?> distanceKm = const Value.absent(),
            Value<String> intensityZone = const Value.absent(),
            Value<double> estimatedCaloriesBurned = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CardioSessionRowsCompanion(
            id: id,
            date: date,
            type: type,
            durationMinutes: durationMinutes,
            distanceKm: distanceKm,
            intensityZone: intensityZone,
            estimatedCaloriesBurned: estimatedCaloriesBurned,
            notes: notes,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required DateTime date,
            required String type,
            required double durationMinutes,
            Value<double?> distanceKm = const Value.absent(),
            required String intensityZone,
            required double estimatedCaloriesBurned,
            Value<String?> notes = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CardioSessionRowsCompanion.insert(
            id: id,
            date: date,
            type: type,
            durationMinutes: durationMinutes,
            distanceKm: distanceKm,
            intensityZone: intensityZone,
            estimatedCaloriesBurned: estimatedCaloriesBurned,
            notes: notes,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CardioSessionRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CardioSessionRowsTable,
    CardioSessionRow,
    $$CardioSessionRowsTableFilterComposer,
    $$CardioSessionRowsTableOrderingComposer,
    $$CardioSessionRowsTableAnnotationComposer,
    $$CardioSessionRowsTableCreateCompanionBuilder,
    $$CardioSessionRowsTableUpdateCompanionBuilder,
    (
      CardioSessionRow,
      BaseReferences<_$AppDatabase, $CardioSessionRowsTable, CardioSessionRow>
    ),
    CardioSessionRow,
    PrefetchHooks Function()>;
typedef $$FlexibilityLogRowsTableCreateCompanionBuilder
    = FlexibilityLogRowsCompanion Function({
  required String id,
  required DateTime date,
  required String muscleGroup,
  required int durationSeconds,
  required String technique,
  Value<int> rowid,
});
typedef $$FlexibilityLogRowsTableUpdateCompanionBuilder
    = FlexibilityLogRowsCompanion Function({
  Value<String> id,
  Value<DateTime> date,
  Value<String> muscleGroup,
  Value<int> durationSeconds,
  Value<String> technique,
  Value<int> rowid,
});

class $$FlexibilityLogRowsTableFilterComposer
    extends Composer<_$AppDatabase, $FlexibilityLogRowsTable> {
  $$FlexibilityLogRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get durationSeconds => $composableBuilder(
      column: $table.durationSeconds,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get technique => $composableBuilder(
      column: $table.technique, builder: (column) => ColumnFilters(column));
}

class $$FlexibilityLogRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $FlexibilityLogRowsTable> {
  $$FlexibilityLogRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
      column: $table.durationSeconds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get technique => $composableBuilder(
      column: $table.technique, builder: (column) => ColumnOrderings(column));
}

class $$FlexibilityLogRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FlexibilityLogRowsTable> {
  $$FlexibilityLogRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
      column: $table.durationSeconds, builder: (column) => column);

  GeneratedColumn<String> get technique =>
      $composableBuilder(column: $table.technique, builder: (column) => column);
}

class $$FlexibilityLogRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FlexibilityLogRowsTable,
    FlexibilityLogRow,
    $$FlexibilityLogRowsTableFilterComposer,
    $$FlexibilityLogRowsTableOrderingComposer,
    $$FlexibilityLogRowsTableAnnotationComposer,
    $$FlexibilityLogRowsTableCreateCompanionBuilder,
    $$FlexibilityLogRowsTableUpdateCompanionBuilder,
    (
      FlexibilityLogRow,
      BaseReferences<_$AppDatabase, $FlexibilityLogRowsTable, FlexibilityLogRow>
    ),
    FlexibilityLogRow,
    PrefetchHooks Function()> {
  $$FlexibilityLogRowsTableTableManager(
      _$AppDatabase db, $FlexibilityLogRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FlexibilityLogRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FlexibilityLogRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FlexibilityLogRowsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<String> muscleGroup = const Value.absent(),
            Value<int> durationSeconds = const Value.absent(),
            Value<String> technique = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FlexibilityLogRowsCompanion(
            id: id,
            date: date,
            muscleGroup: muscleGroup,
            durationSeconds: durationSeconds,
            technique: technique,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required DateTime date,
            required String muscleGroup,
            required int durationSeconds,
            required String technique,
            Value<int> rowid = const Value.absent(),
          }) =>
              FlexibilityLogRowsCompanion.insert(
            id: id,
            date: date,
            muscleGroup: muscleGroup,
            durationSeconds: durationSeconds,
            technique: technique,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$FlexibilityLogRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FlexibilityLogRowsTable,
    FlexibilityLogRow,
    $$FlexibilityLogRowsTableFilterComposer,
    $$FlexibilityLogRowsTableOrderingComposer,
    $$FlexibilityLogRowsTableAnnotationComposer,
    $$FlexibilityLogRowsTableCreateCompanionBuilder,
    $$FlexibilityLogRowsTableUpdateCompanionBuilder,
    (
      FlexibilityLogRow,
      BaseReferences<_$AppDatabase, $FlexibilityLogRowsTable, FlexibilityLogRow>
    ),
    FlexibilityLogRow,
    PrefetchHooks Function()>;
typedef $$AdjustmentLogRowsTableCreateCompanionBuilder
    = AdjustmentLogRowsCompanion Function({
  required String id,
  required DateTime date,
  required String reason,
  required String oldValue,
  required String newValue,
  required String affectedMetric,
  Value<int> rowid,
});
typedef $$AdjustmentLogRowsTableUpdateCompanionBuilder
    = AdjustmentLogRowsCompanion Function({
  Value<String> id,
  Value<DateTime> date,
  Value<String> reason,
  Value<String> oldValue,
  Value<String> newValue,
  Value<String> affectedMetric,
  Value<int> rowid,
});

class $$AdjustmentLogRowsTableFilterComposer
    extends Composer<_$AppDatabase, $AdjustmentLogRowsTable> {
  $$AdjustmentLogRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get oldValue => $composableBuilder(
      column: $table.oldValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get newValue => $composableBuilder(
      column: $table.newValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get affectedMetric => $composableBuilder(
      column: $table.affectedMetric,
      builder: (column) => ColumnFilters(column));
}

class $$AdjustmentLogRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $AdjustmentLogRowsTable> {
  $$AdjustmentLogRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get oldValue => $composableBuilder(
      column: $table.oldValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get newValue => $composableBuilder(
      column: $table.newValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get affectedMetric => $composableBuilder(
      column: $table.affectedMetric,
      builder: (column) => ColumnOrderings(column));
}

class $$AdjustmentLogRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AdjustmentLogRowsTable> {
  $$AdjustmentLogRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get oldValue =>
      $composableBuilder(column: $table.oldValue, builder: (column) => column);

  GeneratedColumn<String> get newValue =>
      $composableBuilder(column: $table.newValue, builder: (column) => column);

  GeneratedColumn<String> get affectedMetric => $composableBuilder(
      column: $table.affectedMetric, builder: (column) => column);
}

class $$AdjustmentLogRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AdjustmentLogRowsTable,
    AdjustmentLogRow,
    $$AdjustmentLogRowsTableFilterComposer,
    $$AdjustmentLogRowsTableOrderingComposer,
    $$AdjustmentLogRowsTableAnnotationComposer,
    $$AdjustmentLogRowsTableCreateCompanionBuilder,
    $$AdjustmentLogRowsTableUpdateCompanionBuilder,
    (
      AdjustmentLogRow,
      BaseReferences<_$AppDatabase, $AdjustmentLogRowsTable, AdjustmentLogRow>
    ),
    AdjustmentLogRow,
    PrefetchHooks Function()> {
  $$AdjustmentLogRowsTableTableManager(
      _$AppDatabase db, $AdjustmentLogRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdjustmentLogRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AdjustmentLogRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AdjustmentLogRowsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<String> reason = const Value.absent(),
            Value<String> oldValue = const Value.absent(),
            Value<String> newValue = const Value.absent(),
            Value<String> affectedMetric = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AdjustmentLogRowsCompanion(
            id: id,
            date: date,
            reason: reason,
            oldValue: oldValue,
            newValue: newValue,
            affectedMetric: affectedMetric,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required DateTime date,
            required String reason,
            required String oldValue,
            required String newValue,
            required String affectedMetric,
            Value<int> rowid = const Value.absent(),
          }) =>
              AdjustmentLogRowsCompanion.insert(
            id: id,
            date: date,
            reason: reason,
            oldValue: oldValue,
            newValue: newValue,
            affectedMetric: affectedMetric,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AdjustmentLogRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AdjustmentLogRowsTable,
    AdjustmentLogRow,
    $$AdjustmentLogRowsTableFilterComposer,
    $$AdjustmentLogRowsTableOrderingComposer,
    $$AdjustmentLogRowsTableAnnotationComposer,
    $$AdjustmentLogRowsTableCreateCompanionBuilder,
    $$AdjustmentLogRowsTableUpdateCompanionBuilder,
    (
      AdjustmentLogRow,
      BaseReferences<_$AppDatabase, $AdjustmentLogRowsTable, AdjustmentLogRow>
    ),
    AdjustmentLogRow,
    PrefetchHooks Function()>;
typedef $$PlanCheckpointRowsTableCreateCompanionBuilder
    = PlanCheckpointRowsCompanion Function({
  Value<int> weekNumber,
  required double projectedWeightKg,
  Value<double?> projectedKeyLift,
  Value<bool> isMaintenanceBreak,
  Value<bool> isDeload,
  required String phaseLabel,
});
typedef $$PlanCheckpointRowsTableUpdateCompanionBuilder
    = PlanCheckpointRowsCompanion Function({
  Value<int> weekNumber,
  Value<double> projectedWeightKg,
  Value<double?> projectedKeyLift,
  Value<bool> isMaintenanceBreak,
  Value<bool> isDeload,
  Value<String> phaseLabel,
});

class $$PlanCheckpointRowsTableFilterComposer
    extends Composer<_$AppDatabase, $PlanCheckpointRowsTable> {
  $$PlanCheckpointRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get weekNumber => $composableBuilder(
      column: $table.weekNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get projectedWeightKg => $composableBuilder(
      column: $table.projectedWeightKg,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get projectedKeyLift => $composableBuilder(
      column: $table.projectedKeyLift,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isMaintenanceBreak => $composableBuilder(
      column: $table.isMaintenanceBreak,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeload => $composableBuilder(
      column: $table.isDeload, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phaseLabel => $composableBuilder(
      column: $table.phaseLabel, builder: (column) => ColumnFilters(column));
}

class $$PlanCheckpointRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanCheckpointRowsTable> {
  $$PlanCheckpointRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get weekNumber => $composableBuilder(
      column: $table.weekNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get projectedWeightKg => $composableBuilder(
      column: $table.projectedWeightKg,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get projectedKeyLift => $composableBuilder(
      column: $table.projectedKeyLift,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isMaintenanceBreak => $composableBuilder(
      column: $table.isMaintenanceBreak,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeload => $composableBuilder(
      column: $table.isDeload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phaseLabel => $composableBuilder(
      column: $table.phaseLabel, builder: (column) => ColumnOrderings(column));
}

class $$PlanCheckpointRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanCheckpointRowsTable> {
  $$PlanCheckpointRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get weekNumber => $composableBuilder(
      column: $table.weekNumber, builder: (column) => column);

  GeneratedColumn<double> get projectedWeightKg => $composableBuilder(
      column: $table.projectedWeightKg, builder: (column) => column);

  GeneratedColumn<double> get projectedKeyLift => $composableBuilder(
      column: $table.projectedKeyLift, builder: (column) => column);

  GeneratedColumn<bool> get isMaintenanceBreak => $composableBuilder(
      column: $table.isMaintenanceBreak, builder: (column) => column);

  GeneratedColumn<bool> get isDeload =>
      $composableBuilder(column: $table.isDeload, builder: (column) => column);

  GeneratedColumn<String> get phaseLabel => $composableBuilder(
      column: $table.phaseLabel, builder: (column) => column);
}

class $$PlanCheckpointRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PlanCheckpointRowsTable,
    PlanCheckpointRow,
    $$PlanCheckpointRowsTableFilterComposer,
    $$PlanCheckpointRowsTableOrderingComposer,
    $$PlanCheckpointRowsTableAnnotationComposer,
    $$PlanCheckpointRowsTableCreateCompanionBuilder,
    $$PlanCheckpointRowsTableUpdateCompanionBuilder,
    (
      PlanCheckpointRow,
      BaseReferences<_$AppDatabase, $PlanCheckpointRowsTable, PlanCheckpointRow>
    ),
    PlanCheckpointRow,
    PrefetchHooks Function()> {
  $$PlanCheckpointRowsTableTableManager(
      _$AppDatabase db, $PlanCheckpointRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanCheckpointRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanCheckpointRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanCheckpointRowsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> weekNumber = const Value.absent(),
            Value<double> projectedWeightKg = const Value.absent(),
            Value<double?> projectedKeyLift = const Value.absent(),
            Value<bool> isMaintenanceBreak = const Value.absent(),
            Value<bool> isDeload = const Value.absent(),
            Value<String> phaseLabel = const Value.absent(),
          }) =>
              PlanCheckpointRowsCompanion(
            weekNumber: weekNumber,
            projectedWeightKg: projectedWeightKg,
            projectedKeyLift: projectedKeyLift,
            isMaintenanceBreak: isMaintenanceBreak,
            isDeload: isDeload,
            phaseLabel: phaseLabel,
          ),
          createCompanionCallback: ({
            Value<int> weekNumber = const Value.absent(),
            required double projectedWeightKg,
            Value<double?> projectedKeyLift = const Value.absent(),
            Value<bool> isMaintenanceBreak = const Value.absent(),
            Value<bool> isDeload = const Value.absent(),
            required String phaseLabel,
          }) =>
              PlanCheckpointRowsCompanion.insert(
            weekNumber: weekNumber,
            projectedWeightKg: projectedWeightKg,
            projectedKeyLift: projectedKeyLift,
            isMaintenanceBreak: isMaintenanceBreak,
            isDeload: isDeload,
            phaseLabel: phaseLabel,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PlanCheckpointRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PlanCheckpointRowsTable,
    PlanCheckpointRow,
    $$PlanCheckpointRowsTableFilterComposer,
    $$PlanCheckpointRowsTableOrderingComposer,
    $$PlanCheckpointRowsTableAnnotationComposer,
    $$PlanCheckpointRowsTableCreateCompanionBuilder,
    $$PlanCheckpointRowsTableUpdateCompanionBuilder,
    (
      PlanCheckpointRow,
      BaseReferences<_$AppDatabase, $PlanCheckpointRowsTable, PlanCheckpointRow>
    ),
    PlanCheckpointRow,
    PrefetchHooks Function()>;
typedef $$WeightEntryRowsTableCreateCompanionBuilder = WeightEntryRowsCompanion
    Function({
  Value<int> id,
  required DateTime date,
  required double weightKg,
});
typedef $$WeightEntryRowsTableUpdateCompanionBuilder = WeightEntryRowsCompanion
    Function({
  Value<int> id,
  Value<DateTime> date,
  Value<double> weightKg,
});

class $$WeightEntryRowsTableFilterComposer
    extends Composer<_$AppDatabase, $WeightEntryRowsTable> {
  $$WeightEntryRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get weightKg => $composableBuilder(
      column: $table.weightKg, builder: (column) => ColumnFilters(column));
}

class $$WeightEntryRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $WeightEntryRowsTable> {
  $$WeightEntryRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get weightKg => $composableBuilder(
      column: $table.weightKg, builder: (column) => ColumnOrderings(column));
}

class $$WeightEntryRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeightEntryRowsTable> {
  $$WeightEntryRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);
}

class $$WeightEntryRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WeightEntryRowsTable,
    WeightEntryRow,
    $$WeightEntryRowsTableFilterComposer,
    $$WeightEntryRowsTableOrderingComposer,
    $$WeightEntryRowsTableAnnotationComposer,
    $$WeightEntryRowsTableCreateCompanionBuilder,
    $$WeightEntryRowsTableUpdateCompanionBuilder,
    (
      WeightEntryRow,
      BaseReferences<_$AppDatabase, $WeightEntryRowsTable, WeightEntryRow>
    ),
    WeightEntryRow,
    PrefetchHooks Function()> {
  $$WeightEntryRowsTableTableManager(
      _$AppDatabase db, $WeightEntryRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeightEntryRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeightEntryRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeightEntryRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<double> weightKg = const Value.absent(),
          }) =>
              WeightEntryRowsCompanion(
            id: id,
            date: date,
            weightKg: weightKg,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime date,
            required double weightKg,
          }) =>
              WeightEntryRowsCompanion.insert(
            id: id,
            date: date,
            weightKg: weightKg,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$WeightEntryRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WeightEntryRowsTable,
    WeightEntryRow,
    $$WeightEntryRowsTableFilterComposer,
    $$WeightEntryRowsTableOrderingComposer,
    $$WeightEntryRowsTableAnnotationComposer,
    $$WeightEntryRowsTableCreateCompanionBuilder,
    $$WeightEntryRowsTableUpdateCompanionBuilder,
    (
      WeightEntryRow,
      BaseReferences<_$AppDatabase, $WeightEntryRowsTable, WeightEntryRow>
    ),
    WeightEntryRow,
    PrefetchHooks Function()>;
typedef $$MeasurementEntryRowsTableCreateCompanionBuilder
    = MeasurementEntryRowsCompanion Function({
  Value<int> id,
  required DateTime date,
  Value<double?> neckCm,
  required double waistCm,
  Value<double?> hipCm,
});
typedef $$MeasurementEntryRowsTableUpdateCompanionBuilder
    = MeasurementEntryRowsCompanion Function({
  Value<int> id,
  Value<DateTime> date,
  Value<double?> neckCm,
  Value<double> waistCm,
  Value<double?> hipCm,
});

class $$MeasurementEntryRowsTableFilterComposer
    extends Composer<_$AppDatabase, $MeasurementEntryRowsTable> {
  $$MeasurementEntryRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get neckCm => $composableBuilder(
      column: $table.neckCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get waistCm => $composableBuilder(
      column: $table.waistCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get hipCm => $composableBuilder(
      column: $table.hipCm, builder: (column) => ColumnFilters(column));
}

class $$MeasurementEntryRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $MeasurementEntryRowsTable> {
  $$MeasurementEntryRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get neckCm => $composableBuilder(
      column: $table.neckCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get waistCm => $composableBuilder(
      column: $table.waistCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get hipCm => $composableBuilder(
      column: $table.hipCm, builder: (column) => ColumnOrderings(column));
}

class $$MeasurementEntryRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MeasurementEntryRowsTable> {
  $$MeasurementEntryRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get neckCm =>
      $composableBuilder(column: $table.neckCm, builder: (column) => column);

  GeneratedColumn<double> get waistCm =>
      $composableBuilder(column: $table.waistCm, builder: (column) => column);

  GeneratedColumn<double> get hipCm =>
      $composableBuilder(column: $table.hipCm, builder: (column) => column);
}

class $$MeasurementEntryRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MeasurementEntryRowsTable,
    MeasurementEntryRow,
    $$MeasurementEntryRowsTableFilterComposer,
    $$MeasurementEntryRowsTableOrderingComposer,
    $$MeasurementEntryRowsTableAnnotationComposer,
    $$MeasurementEntryRowsTableCreateCompanionBuilder,
    $$MeasurementEntryRowsTableUpdateCompanionBuilder,
    (
      MeasurementEntryRow,
      BaseReferences<_$AppDatabase, $MeasurementEntryRowsTable,
          MeasurementEntryRow>
    ),
    MeasurementEntryRow,
    PrefetchHooks Function()> {
  $$MeasurementEntryRowsTableTableManager(
      _$AppDatabase db, $MeasurementEntryRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MeasurementEntryRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MeasurementEntryRowsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MeasurementEntryRowsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<double?> neckCm = const Value.absent(),
            Value<double> waistCm = const Value.absent(),
            Value<double?> hipCm = const Value.absent(),
          }) =>
              MeasurementEntryRowsCompanion(
            id: id,
            date: date,
            neckCm: neckCm,
            waistCm: waistCm,
            hipCm: hipCm,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime date,
            Value<double?> neckCm = const Value.absent(),
            required double waistCm,
            Value<double?> hipCm = const Value.absent(),
          }) =>
              MeasurementEntryRowsCompanion.insert(
            id: id,
            date: date,
            neckCm: neckCm,
            waistCm: waistCm,
            hipCm: hipCm,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MeasurementEntryRowsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $MeasurementEntryRowsTable,
        MeasurementEntryRow,
        $$MeasurementEntryRowsTableFilterComposer,
        $$MeasurementEntryRowsTableOrderingComposer,
        $$MeasurementEntryRowsTableAnnotationComposer,
        $$MeasurementEntryRowsTableCreateCompanionBuilder,
        $$MeasurementEntryRowsTableUpdateCompanionBuilder,
        (
          MeasurementEntryRow,
          BaseReferences<_$AppDatabase, $MeasurementEntryRowsTable,
              MeasurementEntryRow>
        ),
        MeasurementEntryRow,
        PrefetchHooks Function()>;
typedef $$PlateauAlertRowsTableCreateCompanionBuilder
    = PlateauAlertRowsCompanion Function({
  required String id,
  required String muscleGroupOrLift,
  required DateTime triggeredDate,
  required String status,
  Value<bool> isOvertraining,
  Value<String?> notes,
  Value<int> rowid,
});
typedef $$PlateauAlertRowsTableUpdateCompanionBuilder
    = PlateauAlertRowsCompanion Function({
  Value<String> id,
  Value<String> muscleGroupOrLift,
  Value<DateTime> triggeredDate,
  Value<String> status,
  Value<bool> isOvertraining,
  Value<String?> notes,
  Value<int> rowid,
});

class $$PlateauAlertRowsTableFilterComposer
    extends Composer<_$AppDatabase, $PlateauAlertRowsTable> {
  $$PlateauAlertRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get muscleGroupOrLift => $composableBuilder(
      column: $table.muscleGroupOrLift,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get triggeredDate => $composableBuilder(
      column: $table.triggeredDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isOvertraining => $composableBuilder(
      column: $table.isOvertraining,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));
}

class $$PlateauAlertRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlateauAlertRowsTable> {
  $$PlateauAlertRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get muscleGroupOrLift => $composableBuilder(
      column: $table.muscleGroupOrLift,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get triggeredDate => $composableBuilder(
      column: $table.triggeredDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isOvertraining => $composableBuilder(
      column: $table.isOvertraining,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));
}

class $$PlateauAlertRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlateauAlertRowsTable> {
  $$PlateauAlertRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get muscleGroupOrLift => $composableBuilder(
      column: $table.muscleGroupOrLift, builder: (column) => column);

  GeneratedColumn<DateTime> get triggeredDate => $composableBuilder(
      column: $table.triggeredDate, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get isOvertraining => $composableBuilder(
      column: $table.isOvertraining, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$PlateauAlertRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PlateauAlertRowsTable,
    PlateauAlertRow,
    $$PlateauAlertRowsTableFilterComposer,
    $$PlateauAlertRowsTableOrderingComposer,
    $$PlateauAlertRowsTableAnnotationComposer,
    $$PlateauAlertRowsTableCreateCompanionBuilder,
    $$PlateauAlertRowsTableUpdateCompanionBuilder,
    (
      PlateauAlertRow,
      BaseReferences<_$AppDatabase, $PlateauAlertRowsTable, PlateauAlertRow>
    ),
    PlateauAlertRow,
    PrefetchHooks Function()> {
  $$PlateauAlertRowsTableTableManager(
      _$AppDatabase db, $PlateauAlertRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlateauAlertRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlateauAlertRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlateauAlertRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> muscleGroupOrLift = const Value.absent(),
            Value<DateTime> triggeredDate = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<bool> isOvertraining = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PlateauAlertRowsCompanion(
            id: id,
            muscleGroupOrLift: muscleGroupOrLift,
            triggeredDate: triggeredDate,
            status: status,
            isOvertraining: isOvertraining,
            notes: notes,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String muscleGroupOrLift,
            required DateTime triggeredDate,
            required String status,
            Value<bool> isOvertraining = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PlateauAlertRowsCompanion.insert(
            id: id,
            muscleGroupOrLift: muscleGroupOrLift,
            triggeredDate: triggeredDate,
            status: status,
            isOvertraining: isOvertraining,
            notes: notes,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PlateauAlertRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PlateauAlertRowsTable,
    PlateauAlertRow,
    $$PlateauAlertRowsTableFilterComposer,
    $$PlateauAlertRowsTableOrderingComposer,
    $$PlateauAlertRowsTableAnnotationComposer,
    $$PlateauAlertRowsTableCreateCompanionBuilder,
    $$PlateauAlertRowsTableUpdateCompanionBuilder,
    (
      PlateauAlertRow,
      BaseReferences<_$AppDatabase, $PlateauAlertRowsTable, PlateauAlertRow>
    ),
    PlateauAlertRow,
    PrefetchHooks Function()>;
typedef $$SkipAlertRowsTableCreateCompanionBuilder = SkipAlertRowsCompanion
    Function({
  required String id,
  required String muscleGroup,
  required int consecutiveMisses,
  required DateTime triggeredDate,
  required String severity,
  Value<int> missesLast7Days,
  Value<double> missRateLast14Days,
  Value<int> rowid,
});
typedef $$SkipAlertRowsTableUpdateCompanionBuilder = SkipAlertRowsCompanion
    Function({
  Value<String> id,
  Value<String> muscleGroup,
  Value<int> consecutiveMisses,
  Value<DateTime> triggeredDate,
  Value<String> severity,
  Value<int> missesLast7Days,
  Value<double> missRateLast14Days,
  Value<int> rowid,
});

class $$SkipAlertRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SkipAlertRowsTable> {
  $$SkipAlertRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get consecutiveMisses => $composableBuilder(
      column: $table.consecutiveMisses,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get triggeredDate => $composableBuilder(
      column: $table.triggeredDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get severity => $composableBuilder(
      column: $table.severity, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get missesLast7Days => $composableBuilder(
      column: $table.missesLast7Days,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get missRateLast14Days => $composableBuilder(
      column: $table.missRateLast14Days,
      builder: (column) => ColumnFilters(column));
}

class $$SkipAlertRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SkipAlertRowsTable> {
  $$SkipAlertRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get consecutiveMisses => $composableBuilder(
      column: $table.consecutiveMisses,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get triggeredDate => $composableBuilder(
      column: $table.triggeredDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get severity => $composableBuilder(
      column: $table.severity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get missesLast7Days => $composableBuilder(
      column: $table.missesLast7Days,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get missRateLast14Days => $composableBuilder(
      column: $table.missRateLast14Days,
      builder: (column) => ColumnOrderings(column));
}

class $$SkipAlertRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SkipAlertRowsTable> {
  $$SkipAlertRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => column);

  GeneratedColumn<int> get consecutiveMisses => $composableBuilder(
      column: $table.consecutiveMisses, builder: (column) => column);

  GeneratedColumn<DateTime> get triggeredDate => $composableBuilder(
      column: $table.triggeredDate, builder: (column) => column);

  GeneratedColumn<String> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<int> get missesLast7Days => $composableBuilder(
      column: $table.missesLast7Days, builder: (column) => column);

  GeneratedColumn<double> get missRateLast14Days => $composableBuilder(
      column: $table.missRateLast14Days, builder: (column) => column);
}

class $$SkipAlertRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SkipAlertRowsTable,
    SkipAlertRow,
    $$SkipAlertRowsTableFilterComposer,
    $$SkipAlertRowsTableOrderingComposer,
    $$SkipAlertRowsTableAnnotationComposer,
    $$SkipAlertRowsTableCreateCompanionBuilder,
    $$SkipAlertRowsTableUpdateCompanionBuilder,
    (
      SkipAlertRow,
      BaseReferences<_$AppDatabase, $SkipAlertRowsTable, SkipAlertRow>
    ),
    SkipAlertRow,
    PrefetchHooks Function()> {
  $$SkipAlertRowsTableTableManager(_$AppDatabase db, $SkipAlertRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SkipAlertRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SkipAlertRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SkipAlertRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> muscleGroup = const Value.absent(),
            Value<int> consecutiveMisses = const Value.absent(),
            Value<DateTime> triggeredDate = const Value.absent(),
            Value<String> severity = const Value.absent(),
            Value<int> missesLast7Days = const Value.absent(),
            Value<double> missRateLast14Days = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SkipAlertRowsCompanion(
            id: id,
            muscleGroup: muscleGroup,
            consecutiveMisses: consecutiveMisses,
            triggeredDate: triggeredDate,
            severity: severity,
            missesLast7Days: missesLast7Days,
            missRateLast14Days: missRateLast14Days,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String muscleGroup,
            required int consecutiveMisses,
            required DateTime triggeredDate,
            required String severity,
            Value<int> missesLast7Days = const Value.absent(),
            Value<double> missRateLast14Days = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SkipAlertRowsCompanion.insert(
            id: id,
            muscleGroup: muscleGroup,
            consecutiveMisses: consecutiveMisses,
            triggeredDate: triggeredDate,
            severity: severity,
            missesLast7Days: missesLast7Days,
            missRateLast14Days: missRateLast14Days,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SkipAlertRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SkipAlertRowsTable,
    SkipAlertRow,
    $$SkipAlertRowsTableFilterComposer,
    $$SkipAlertRowsTableOrderingComposer,
    $$SkipAlertRowsTableAnnotationComposer,
    $$SkipAlertRowsTableCreateCompanionBuilder,
    $$SkipAlertRowsTableUpdateCompanionBuilder,
    (
      SkipAlertRow,
      BaseReferences<_$AppDatabase, $SkipAlertRowsTable, SkipAlertRow>
    ),
    SkipAlertRow,
    PrefetchHooks Function()>;
typedef $$MuscleRecoverySettingRowsTableCreateCompanionBuilder
    = MuscleRecoverySettingRowsCompanion Function({
  required String muscleGroup,
  required int recoveryHours,
  Value<int> rowid,
});
typedef $$MuscleRecoverySettingRowsTableUpdateCompanionBuilder
    = MuscleRecoverySettingRowsCompanion Function({
  Value<String> muscleGroup,
  Value<int> recoveryHours,
  Value<int> rowid,
});

class $$MuscleRecoverySettingRowsTableFilterComposer
    extends Composer<_$AppDatabase, $MuscleRecoverySettingRowsTable> {
  $$MuscleRecoverySettingRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get recoveryHours => $composableBuilder(
      column: $table.recoveryHours, builder: (column) => ColumnFilters(column));
}

class $$MuscleRecoverySettingRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $MuscleRecoverySettingRowsTable> {
  $$MuscleRecoverySettingRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get recoveryHours => $composableBuilder(
      column: $table.recoveryHours,
      builder: (column) => ColumnOrderings(column));
}

class $$MuscleRecoverySettingRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MuscleRecoverySettingRowsTable> {
  $$MuscleRecoverySettingRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => column);

  GeneratedColumn<int> get recoveryHours => $composableBuilder(
      column: $table.recoveryHours, builder: (column) => column);
}

class $$MuscleRecoverySettingRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MuscleRecoverySettingRowsTable,
    MuscleRecoverySettingRow,
    $$MuscleRecoverySettingRowsTableFilterComposer,
    $$MuscleRecoverySettingRowsTableOrderingComposer,
    $$MuscleRecoverySettingRowsTableAnnotationComposer,
    $$MuscleRecoverySettingRowsTableCreateCompanionBuilder,
    $$MuscleRecoverySettingRowsTableUpdateCompanionBuilder,
    (
      MuscleRecoverySettingRow,
      BaseReferences<_$AppDatabase, $MuscleRecoverySettingRowsTable,
          MuscleRecoverySettingRow>
    ),
    MuscleRecoverySettingRow,
    PrefetchHooks Function()> {
  $$MuscleRecoverySettingRowsTableTableManager(
      _$AppDatabase db, $MuscleRecoverySettingRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MuscleRecoverySettingRowsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$MuscleRecoverySettingRowsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MuscleRecoverySettingRowsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> muscleGroup = const Value.absent(),
            Value<int> recoveryHours = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MuscleRecoverySettingRowsCompanion(
            muscleGroup: muscleGroup,
            recoveryHours: recoveryHours,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String muscleGroup,
            required int recoveryHours,
            Value<int> rowid = const Value.absent(),
          }) =>
              MuscleRecoverySettingRowsCompanion.insert(
            muscleGroup: muscleGroup,
            recoveryHours: recoveryHours,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MuscleRecoverySettingRowsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $MuscleRecoverySettingRowsTable,
        MuscleRecoverySettingRow,
        $$MuscleRecoverySettingRowsTableFilterComposer,
        $$MuscleRecoverySettingRowsTableOrderingComposer,
        $$MuscleRecoverySettingRowsTableAnnotationComposer,
        $$MuscleRecoverySettingRowsTableCreateCompanionBuilder,
        $$MuscleRecoverySettingRowsTableUpdateCompanionBuilder,
        (
          MuscleRecoverySettingRow,
          BaseReferences<_$AppDatabase, $MuscleRecoverySettingRowsTable,
              MuscleRecoverySettingRow>
        ),
        MuscleRecoverySettingRow,
        PrefetchHooks Function()>;
typedef $$NutritionTargetRowsTableCreateCompanionBuilder
    = NutritionTargetRowsCompanion Function({
  required String id,
  required String userId,
  required DateTime date,
  required double caloriesKcal,
  required double proteinGrams,
  required double carbGrams,
  required double fatGrams,
  required String dietType,
  required String mealSplitJson,
  Value<int> rowid,
});
typedef $$NutritionTargetRowsTableUpdateCompanionBuilder
    = NutritionTargetRowsCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<DateTime> date,
  Value<double> caloriesKcal,
  Value<double> proteinGrams,
  Value<double> carbGrams,
  Value<double> fatGrams,
  Value<String> dietType,
  Value<String> mealSplitJson,
  Value<int> rowid,
});

class $$NutritionTargetRowsTableFilterComposer
    extends Composer<_$AppDatabase, $NutritionTargetRowsTable> {
  $$NutritionTargetRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get caloriesKcal => $composableBuilder(
      column: $table.caloriesKcal, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get proteinGrams => $composableBuilder(
      column: $table.proteinGrams, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get carbGrams => $composableBuilder(
      column: $table.carbGrams, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get fatGrams => $composableBuilder(
      column: $table.fatGrams, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dietType => $composableBuilder(
      column: $table.dietType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mealSplitJson => $composableBuilder(
      column: $table.mealSplitJson, builder: (column) => ColumnFilters(column));
}

class $$NutritionTargetRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $NutritionTargetRowsTable> {
  $$NutritionTargetRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get caloriesKcal => $composableBuilder(
      column: $table.caloriesKcal,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get proteinGrams => $composableBuilder(
      column: $table.proteinGrams,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get carbGrams => $composableBuilder(
      column: $table.carbGrams, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get fatGrams => $composableBuilder(
      column: $table.fatGrams, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dietType => $composableBuilder(
      column: $table.dietType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mealSplitJson => $composableBuilder(
      column: $table.mealSplitJson,
      builder: (column) => ColumnOrderings(column));
}

class $$NutritionTargetRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NutritionTargetRowsTable> {
  $$NutritionTargetRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get caloriesKcal => $composableBuilder(
      column: $table.caloriesKcal, builder: (column) => column);

  GeneratedColumn<double> get proteinGrams => $composableBuilder(
      column: $table.proteinGrams, builder: (column) => column);

  GeneratedColumn<double> get carbGrams =>
      $composableBuilder(column: $table.carbGrams, builder: (column) => column);

  GeneratedColumn<double> get fatGrams =>
      $composableBuilder(column: $table.fatGrams, builder: (column) => column);

  GeneratedColumn<String> get dietType =>
      $composableBuilder(column: $table.dietType, builder: (column) => column);

  GeneratedColumn<String> get mealSplitJson => $composableBuilder(
      column: $table.mealSplitJson, builder: (column) => column);
}

class $$NutritionTargetRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NutritionTargetRowsTable,
    NutritionTargetRow,
    $$NutritionTargetRowsTableFilterComposer,
    $$NutritionTargetRowsTableOrderingComposer,
    $$NutritionTargetRowsTableAnnotationComposer,
    $$NutritionTargetRowsTableCreateCompanionBuilder,
    $$NutritionTargetRowsTableUpdateCompanionBuilder,
    (
      NutritionTargetRow,
      BaseReferences<_$AppDatabase, $NutritionTargetRowsTable,
          NutritionTargetRow>
    ),
    NutritionTargetRow,
    PrefetchHooks Function()> {
  $$NutritionTargetRowsTableTableManager(
      _$AppDatabase db, $NutritionTargetRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NutritionTargetRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NutritionTargetRowsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NutritionTargetRowsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<double> caloriesKcal = const Value.absent(),
            Value<double> proteinGrams = const Value.absent(),
            Value<double> carbGrams = const Value.absent(),
            Value<double> fatGrams = const Value.absent(),
            Value<String> dietType = const Value.absent(),
            Value<String> mealSplitJson = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NutritionTargetRowsCompanion(
            id: id,
            userId: userId,
            date: date,
            caloriesKcal: caloriesKcal,
            proteinGrams: proteinGrams,
            carbGrams: carbGrams,
            fatGrams: fatGrams,
            dietType: dietType,
            mealSplitJson: mealSplitJson,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required DateTime date,
            required double caloriesKcal,
            required double proteinGrams,
            required double carbGrams,
            required double fatGrams,
            required String dietType,
            required String mealSplitJson,
            Value<int> rowid = const Value.absent(),
          }) =>
              NutritionTargetRowsCompanion.insert(
            id: id,
            userId: userId,
            date: date,
            caloriesKcal: caloriesKcal,
            proteinGrams: proteinGrams,
            carbGrams: carbGrams,
            fatGrams: fatGrams,
            dietType: dietType,
            mealSplitJson: mealSplitJson,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$NutritionTargetRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $NutritionTargetRowsTable,
    NutritionTargetRow,
    $$NutritionTargetRowsTableFilterComposer,
    $$NutritionTargetRowsTableOrderingComposer,
    $$NutritionTargetRowsTableAnnotationComposer,
    $$NutritionTargetRowsTableCreateCompanionBuilder,
    $$NutritionTargetRowsTableUpdateCompanionBuilder,
    (
      NutritionTargetRow,
      BaseReferences<_$AppDatabase, $NutritionTargetRowsTable,
          NutritionTargetRow>
    ),
    NutritionTargetRow,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserProfileRowsTableTableManager get userProfileRows =>
      $$UserProfileRowsTableTableManager(_db, _db.userProfileRows);
  $$GoalRowsTableTableManager get goalRows =>
      $$GoalRowsTableTableManager(_db, _db.goalRows);
  $$ExerciseRowsTableTableManager get exerciseRows =>
      $$ExerciseRowsTableTableManager(_db, _db.exerciseRows);
  $$MuscleLedgerRowsTableTableManager get muscleLedgerRows =>
      $$MuscleLedgerRowsTableTableManager(_db, _db.muscleLedgerRows);
  $$DailyMuscleStatusRowsTableTableManager get dailyMuscleStatusRows =>
      $$DailyMuscleStatusRowsTableTableManager(_db, _db.dailyMuscleStatusRows);
  $$WorkoutSessionRowsTableTableManager get workoutSessionRows =>
      $$WorkoutSessionRowsTableTableManager(_db, _db.workoutSessionRows);
  $$SessionExerciseRowsTableTableManager get sessionExerciseRows =>
      $$SessionExerciseRowsTableTableManager(_db, _db.sessionExerciseRows);
  $$LoggedSetRowsTableTableManager get loggedSetRows =>
      $$LoggedSetRowsTableTableManager(_db, _db.loggedSetRows);
  $$ExtraActivityLogRowsTableTableManager get extraActivityLogRows =>
      $$ExtraActivityLogRowsTableTableManager(_db, _db.extraActivityLogRows);
  $$CardioSessionRowsTableTableManager get cardioSessionRows =>
      $$CardioSessionRowsTableTableManager(_db, _db.cardioSessionRows);
  $$FlexibilityLogRowsTableTableManager get flexibilityLogRows =>
      $$FlexibilityLogRowsTableTableManager(_db, _db.flexibilityLogRows);
  $$AdjustmentLogRowsTableTableManager get adjustmentLogRows =>
      $$AdjustmentLogRowsTableTableManager(_db, _db.adjustmentLogRows);
  $$PlanCheckpointRowsTableTableManager get planCheckpointRows =>
      $$PlanCheckpointRowsTableTableManager(_db, _db.planCheckpointRows);
  $$WeightEntryRowsTableTableManager get weightEntryRows =>
      $$WeightEntryRowsTableTableManager(_db, _db.weightEntryRows);
  $$MeasurementEntryRowsTableTableManager get measurementEntryRows =>
      $$MeasurementEntryRowsTableTableManager(_db, _db.measurementEntryRows);
  $$PlateauAlertRowsTableTableManager get plateauAlertRows =>
      $$PlateauAlertRowsTableTableManager(_db, _db.plateauAlertRows);
  $$SkipAlertRowsTableTableManager get skipAlertRows =>
      $$SkipAlertRowsTableTableManager(_db, _db.skipAlertRows);
  $$MuscleRecoverySettingRowsTableTableManager get muscleRecoverySettingRows =>
      $$MuscleRecoverySettingRowsTableTableManager(
          _db, _db.muscleRecoverySettingRows);
  $$NutritionTargetRowsTableTableManager get nutritionTargetRows =>
      $$NutritionTargetRowsTableTableManager(_db, _db.nutritionTargetRows);
}
