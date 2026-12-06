import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/calc/calc_constants.dart';
import '../../domain/models/enums.dart';
import '../seed/exercise_catalog.dart';

part 'app_database.g.dart';

@DataClassName('UserProfileRow')
class UserProfileRows extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().nullable()();
  RealColumn get heightCm => real()();
  RealColumn get weightKg => real()();
  IntColumn get age => integer()();
  TextColumn get sex => text()();
  TextColumn get activityLevel => text()();
  TextColumn get experienceLevel => text()();
  IntColumn get trainingDaysPerWeek => integer()();
  TextColumn get equipmentContext => text()();
  TextColumn get unitPreference => text()();
  DateTimeColumn get startDate => dateTime()();
  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant(true))();
  TextColumn get navStyle => text().withDefault(const Constant('standard'))();
  BoolColumn get radialHapticsEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get radialSoundEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get hasPullUpBar =>
      boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('GoalRow')
class GoalRows extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get goalType => text()();
  TextColumn get bodyTypePreset => text()();
  RealColumn get targetWeightKg => real().nullable()();
  RealColumn get targetBfPercent => real().nullable()();
  TextColumn get timelinePreference => text()();
  TextColumn get dietType => text().withDefault(const Constant('balanced'))();
  RealColumn get currentDailyCalories => real()();
  DateTimeColumn get createdDate => dateTime()();
  DateTimeColumn get lastFeedbackCheckDate => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ExerciseRow')
class ExerciseRows extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get primaryMuscle => text()();
  TextColumn get secondaryMusclesCsv => text()();
  TextColumn get equipmentNeeded => text()();
  TextColumn get difficulty => text()();
  IntColumn get bodyweightProgressionTier => integer().nullable()();
  BoolColumn get isDeadlift => boolean().withDefault(const Constant(false))();
  BoolColumn get isCompound => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MuscleLedgerRow')
class MuscleLedgerRows extends Table {
  TextColumn get muscleGroup => text()();
  DateTimeColumn get weekStartDate => dateTime()();
  RealColumn get completedSets => real().withDefault(const Constant(0.0))();
  RealColumn get bonusSets => real().withDefault(const Constant(0.0))();
  RealColumn get targetSets => real()();
  RealColumn get carriedForwardSets =>
      real().withDefault(const Constant(0.0))();
  DateTimeColumn get lastTrainedDate => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {muscleGroup};
}

@DataClassName('DailyMuscleStatusRow')
class DailyMuscleStatusRows extends Table {
  TextColumn get dateKey => text()(); // yyyy-MM-dd
  DateTimeColumn get date => dateTime()();
  TextColumn get muscleGroup => text()();
  TextColumn get status => text()();
  RealColumn get setsLogged => real().withDefault(const Constant(0.0))();
  RealColumn get setsScheduled => real().withDefault(const Constant(0.0))();

  @override
  Set<Column> get primaryKey => {dateKey, muscleGroup};
}

@DataClassName('WorkoutSessionRow')
class WorkoutSessionRows extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get equipmentContext => text()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SessionExerciseRow')
class SessionExerciseRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sessionId => text()();
  TextColumn get exerciseId => text()();
  IntColumn get sortOrder => integer()();
}

@DataClassName('LoggedSetRow')
class LoggedSetRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionExerciseId => integer()();
  IntColumn get setIndex => integer()();
  IntColumn get reps => integer()();
  RealColumn get weightKg => real()();
  RealColumn get rpe => real().nullable()();
}

@DataClassName('ExtraActivityLogRow')
class ExtraActivityLogRows extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get activityType => text()();
  TextColumn get description => text()();
  TextColumn get muscleGroupTag => text()();
  RealColumn get quantity => real()();
  RealColumn get bonusSetCredit => real()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AdjustmentLogRow')
class AdjustmentLogRows extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get reason => text()();
  TextColumn get oldValue => text()();
  TextColumn get newValue => text()();
  TextColumn get affectedMetric => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PlanCheckpointRow')
class PlanCheckpointRows extends Table {
  IntColumn get weekNumber => integer()();
  RealColumn get projectedWeightKg => real()();
  RealColumn get projectedKeyLift => real().nullable()();
  BoolColumn get isMaintenanceBreak =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isDeload =>
      boolean().withDefault(const Constant(false))();
  TextColumn get phaseLabel => text()();

  @override
  Set<Column> get primaryKey => {weekNumber};
}

@DataClassName('WeightEntryRow')
class WeightEntryRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  RealColumn get weightKg => real()();
}

@DataClassName('MeasurementEntryRow')
class MeasurementEntryRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  RealColumn get neckCm => real().nullable()();
  RealColumn get waistCm => real()();
  RealColumn get hipCm => real().nullable()();
}

@DataClassName('PlateauAlertRow')
class PlateauAlertRows extends Table {
  TextColumn get id => text()();
  TextColumn get muscleGroupOrLift => text()();
  DateTimeColumn get triggeredDate => dateTime()();
  TextColumn get status => text()();
  BoolColumn get isOvertraining =>
      boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SkipAlertRow')
class SkipAlertRows extends Table {
  TextColumn get id => text()();
  TextColumn get muscleGroup => text()();
  IntColumn get consecutiveMisses => integer()();
  DateTimeColumn get triggeredDate => dateTime()();
  TextColumn get severity => text()();
  IntColumn get missesLast7Days => integer().withDefault(const Constant(0))();
  RealColumn get missRateLast14Days =>
      real().withDefault(const Constant(0.0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MuscleRecoverySettingRow')
class MuscleRecoverySettingRows extends Table {
  TextColumn get muscleGroup => text()();
  IntColumn get recoveryHours => integer()();

  @override
  Set<Column> get primaryKey => {muscleGroup};
}

@DataClassName('NutritionTargetRow')
class NutritionTargetRows extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  DateTimeColumn get date => dateTime()();
  RealColumn get caloriesKcal => real()();
  RealColumn get proteinGrams => real()();
  RealColumn get carbGrams => real()();
  RealColumn get fatGrams => real()();
  TextColumn get dietType => text()();
  TextColumn get mealSplitJson => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CardioSessionRow')
class CardioSessionRows extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get type => text()();
  RealColumn get durationMinutes => real()();
  RealColumn get distanceKm => real().nullable()();
  TextColumn get intensityZone => text()();
  RealColumn get estimatedCaloriesBurned => real()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('FlexibilityLogRow')
class FlexibilityLogRows extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get muscleGroup => text()();
  IntColumn get durationSeconds => integer()();
  TextColumn get technique => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  UserProfileRows,
  GoalRows,
  ExerciseRows,
  MuscleLedgerRows,
  DailyMuscleStatusRows,
  WorkoutSessionRows,
  SessionExerciseRows,
  LoggedSetRows,
  ExtraActivityLogRows,
  CardioSessionRows,
  FlexibilityLogRows,
  AdjustmentLogRows,
  PlanCheckpointRows,
  WeightEntryRows,
  MeasurementEntryRows,
  PlateauAlertRows,
  SkipAlertRows,
  MuscleRecoverySettingRows,
  NutritionTargetRows,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'fitx_db'));

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _seedInitialData();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.addColumn(goalRows, goalRows.dietType);
            await m.createTable(nutritionTargetRows);
          }
          if (from < 3) {
            await m.addColumn(userProfileRows, userProfileRows.navStyle);
          }
          if (from < 4) {
            await m.addColumn(
              userProfileRows,
              userProfileRows.radialHapticsEnabled,
            );
            await m.addColumn(
              userProfileRows,
              userProfileRows.radialSoundEnabled,
            );
          }
          if (from < 5) {
            await m.addColumn(userProfileRows, userProfileRows.hasPullUpBar);
            await m.addColumn(
              exerciseRows,
              exerciseRows.bodyweightProgressionTier,
            );
            await m.createTable(cardioSessionRows);
            await _seedInitialData();
          }
          if (from < 6) {
            await m.addColumn(planCheckpointRows, planCheckpointRows.isDeload);
            await m.createTable(flexibilityLogRows);
          }
        },
      );

  Future<void> _seedInitialData() async {
    await batch((batch) {
      batch.insertAll(
        exerciseRows,
        ExerciseCatalog.all
            .map(
              (e) => ExerciseRowsCompanion.insert(
                id: e.id,
                name: e.name,
                primaryMuscle: e.primaryMuscle.name,
                secondaryMusclesCsv:
                    e.secondaryMuscles.map((m) => m.name).join(','),
                equipmentNeeded: e.equipmentNeeded.name,
                difficulty: e.difficulty.name,
                bodyweightProgressionTier:
                    Value(e.bodyweightProgressionTier),
                isDeadlift: Value(e.isDeadlift),
                isCompound: Value(e.isCompound),
              ),
            )
            .toList(),
        mode: InsertMode.insertOrReplace,
      );

      batch.insertAll(
        muscleRecoverySettingRows,
        MuscleGroup.values
            .map(
              (m) => MuscleRecoverySettingRowsCompanion.insert(
                muscleGroup: m.name,
                recoveryHours: CalcConstants.defaultRecoveryHours,
              ),
            )
            .toList(),
        mode: InsertMode.insertOrReplace,
      );
    });
  }
}
