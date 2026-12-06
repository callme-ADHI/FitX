import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../core/utils/formatters.dart';
import '../../domain/calc/adaptive_scheduler.dart';
import '../../domain/calc/body_metrics_calc.dart';
import '../../domain/calc/calc_constants.dart';
import '../../domain/calc/cardio_calc.dart';
import '../../domain/calc/feedback_loop_controller.dart';
import '../../domain/calc/plan_calc.dart';
import '../../domain/calc/strength_calc.dart';
import '../../domain/calc/volume_calc.dart';
import '../../domain/models/entities.dart';
import '../../domain/models/enums.dart';
import '../seed/exercise_catalog.dart';
import '../db/app_database.dart';

/// Repository bridging Drift persistence with FitX's deterministic calc engine.
class FitxRepository {
  FitxRepository(this.db);

  final AppDatabase db;

  // ======================== STREAMS & READS ========================

  Stream<UserProfile?> watchProfile() {
    return (db.select(db.userProfileRows)..limit(1)).watchSingleOrNull().map(
          (row) => row == null ? null : _mapProfile(row),
        );
  }

  Future<UserProfile?> getProfile() async {
    final row = await (db.select(db.userProfileRows)..limit(1)).getSingleOrNull();
    return row == null ? null : _mapProfile(row);
  }

  Stream<Goal?> watchGoal() {
    return (db.select(db.goalRows)..limit(1)).watchSingleOrNull().map(
          (row) => row == null ? null : _mapGoal(row),
        );
  }

  Future<Goal?> getGoal() async {
    final row = await (db.select(db.goalRows)..limit(1)).getSingleOrNull();
    return row == null ? null : _mapGoal(row);
  }

  Stream<NutritionTarget?> watchLatestNutritionTarget() {
    return (db.select(db.nutritionTargetRows)
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(1))
        .watchSingleOrNull()
        .map((row) => row == null ? null : _mapNutritionTarget(row));
  }

  Stream<List<Exercise>> watchExercises() {
    return db.select(db.exerciseRows).watch().map((rows) {
      if (rows.isEmpty) return ExerciseCatalog.all;
      return rows.map(_mapExercise).toList();
    });
  }

  Stream<List<MuscleLedger>> watchLedgers() {
    return db.select(db.muscleLedgerRows).watch().map(
          (rows) => rows.map(_mapLedger).toList(),
        );
  }

  Future<List<MuscleLedger>> getLedgers() async {
    final rows = await db.select(db.muscleLedgerRows).get();
    return rows.map(_mapLedger).toList();
  }

  Stream<Map<MuscleGroup, int>> watchRecoverySettings() {
    return db.select(db.muscleRecoverySettingRows).watch().map((rows) {
      final map = {
        for (final m in MuscleGroup.values) m: CalcConstants.defaultRecoveryHours,
      };
      for (final row in rows) {
        map[MuscleGroup.values.byName(row.muscleGroup)] = row.recoveryHours;
      }
      return map;
    });
  }

  Future<Map<MuscleGroup, int>> getRecoverySettings() async {
    final rows = await db.select(db.muscleRecoverySettingRows).get();
    final map = {
      for (final m in MuscleGroup.values) m: CalcConstants.defaultRecoveryHours,
    };
    for (final row in rows) {
      map[MuscleGroup.values.byName(row.muscleGroup)] = row.recoveryHours;
    }
    return map;
  }

  Stream<List<WeightEntry>> watchWeightEntries() {
    return (db.select(db.weightEntryRows)
          ..orderBy([(t) => OrderingTerm.asc(t.date)]))
        .watch()
        .map(
          (rows) => rows
              .map((r) => WeightEntry(date: r.date, weightKg: r.weightKg))
              .toList(),
        );
  }

  Future<List<WeightEntry>> getWeightEntries() async {
    final rows = await (db.select(db.weightEntryRows)
          ..orderBy([(t) => OrderingTerm.asc(t.date)]))
        .get();
    return rows
        .map((r) => WeightEntry(date: r.date, weightKg: r.weightKg))
        .toList();
  }

  Stream<List<MeasurementEntry>> watchMeasurements() {
    return (db.select(db.measurementEntryRows)
          ..orderBy([(t) => OrderingTerm.asc(t.date)]))
        .watch()
        .map(
          (rows) => rows
              .map(
                (r) => MeasurementEntry(
                  date: r.date,
                  neckCm: r.neckCm,
                  waistCm: r.waistCm,
                  hipCm: r.hipCm,
                ),
              )
              .toList(),
        );
  }

  Future<MeasurementEntry?> getLatestMeasurement() async {
    final row = await (db.select(db.measurementEntryRows)
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(1))
        .getSingleOrNull();
    if (row == null) return null;
    return MeasurementEntry(
      date: row.date,
      neckCm: row.neckCm,
      waistCm: row.waistCm,
      hipCm: row.hipCm,
    );
  }

  Stream<List<AdjustmentLogEntry>> watchAdjustments() {
    return (db.select(db.adjustmentLogRows)
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch()
        .map((rows) => rows.map(_mapAdjustment).toList());
  }

  Stream<List<PlanCheckpoint>> watchCheckpoints() {
    return (db.select(db.planCheckpointRows)
          ..orderBy([(t) => OrderingTerm.asc(t.weekNumber)]))
        .watch()
        .map((rows) => rows.map(_mapCheckpoint).toList());
  }

  Stream<List<DailyMuscleStatus>> watchDailyStatuses() {
    return (db.select(db.dailyMuscleStatusRows)
          ..orderBy([(t) => OrderingTerm.asc(t.date)]))
        .watch()
        .map((rows) => rows.map(_mapDailyStatus).toList());
  }

  Future<List<DailyMuscleStatus>> getDailyStatuses() async {
    final rows = await (db.select(db.dailyMuscleStatusRows)
          ..orderBy([(t) => OrderingTerm.asc(t.date)]))
        .get();
    return rows.map(_mapDailyStatus).toList();
  }

  Stream<List<SkipAlert>> watchSkipAlerts() {
    return (db.select(db.skipAlertRows)
          ..orderBy([(t) => OrderingTerm.desc(t.triggeredDate)]))
        .watch()
        .map((rows) => rows.map(_mapSkipAlert).toList());
  }

  Stream<List<PlateauAlert>> watchPlateauAlerts() {
    return (db.select(db.plateauAlertRows)
          ..orderBy([(t) => OrderingTerm.desc(t.triggeredDate)]))
        .watch()
        .map((rows) => rows.map(_mapPlateauAlert).toList());
  }

  Stream<List<ExtraActivityLog>> watchExtraActivities() {
    return (db.select(db.extraActivityLogRows)
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch()
        .map((rows) => rows.map(_mapExtraActivity).toList());
  }

  Stream<List<CardioSession>> watchCardioSessions() {
    return (db.select(db.cardioSessionRows)
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch()
        .map((rows) => rows.map(_mapCardioSession).toList());
  }

  Future<List<CardioSession>> getCardioSessions() async {
    final rows = await (db.select(db.cardioSessionRows)
          ..orderBy([(t) => OrderingTerm.asc(t.date)]))
        .get();
    return rows.map(_mapCardioSession).toList();
  }

  Stream<List<FlexibilityLog>> watchFlexibilityLogs() {
    return (db.select(db.flexibilityLogRows)
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch()
        .map((rows) => rows.map(_mapFlexibilityLog).toList());
  }

  Future<List<FlexibilityLog>> getFlexibilityLogs() async {
    final rows = await (db.select(db.flexibilityLogRows)
          ..orderBy([(t) => OrderingTerm.asc(t.date)]))
        .get();
    return rows.map(_mapFlexibilityLog).toList();
  }

  Stream<List<SessionLog>> watchSessions() {
    return (db.select(db.workoutSessionRows)
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch()
        .asyncMap((sessionRows) async {
      final result = <SessionLog>[];
      for (final s in sessionRows) {
        result.add(await _hydrateSession(s));
      }
      return result;
    });
  }

  Future<List<SessionLog>> getSessions() async {
    final sessionRows = await (db.select(db.workoutSessionRows)
          ..orderBy([(t) => OrderingTerm.asc(t.date)]))
        .get();
    final result = <SessionLog>[];
    for (final s in sessionRows) {
      result.add(await _hydrateSession(s));
    }
    return result;
  }

  // ======================== WRITE OPERATIONS ========================

  Future<void> saveBodyProfile(UserProfile profile) async {
    await db.transaction(() async {
      await db.into(db.userProfileRows).insertOnConflictUpdate(
            UserProfileRowsCompanion.insert(
              id: profile.id,
              name: Value(profile.name),
              heightCm: profile.heightCm,
              weightKg: profile.weightKg,
              age: profile.age,
              sex: profile.sex.name,
              activityLevel: profile.activityLevel.name,
              experienceLevel: profile.experienceLevel.name,
              trainingDaysPerWeek: profile.trainingDaysPerWeek,
              equipmentContext: profile.equipmentContext.name,
              unitPreference: profile.unitPreference.name,
              startDate: profile.startDate,
              hasPullUpBar: Value(profile.hasPullUpBar),
              notificationsEnabled: Value(profile.notificationsEnabled),
              navStyle: Value(profile.navStyle.name),
              radialHapticsEnabled: Value(profile.radialHapticsEnabled),
              radialSoundEnabled: Value(profile.radialSoundEnabled),
            ),
          );

      // Record initial/updated weight entry if none logged today
      final todayKey = FitxFormatters.dayKey(DateTime.now());
      final existingWeights = await getWeightEntries();
      final hasToday = existingWeights
          .any((w) => FitxFormatters.dayKey(w.date) == todayKey);
      if (!hasToday) {
        await db.into(db.weightEntryRows).insert(
              WeightEntryRowsCompanion.insert(
                date: DateTime.now(),
                weightKg: profile.weightKg,
              ),
            );
      }

      // If a goal already exists, recalculate targets & checkpoints
      final existingGoal = await getGoal();
      if (existingGoal != null) {
        await _recalculatePlanAndTargets(
          profile: profile,
          goal: existingGoal,
          preserveCurrentCalories: false,
          reasonOnChange:
              'Profile stats updated — recalculated energy, macros, and weekly volume targets.',
        );
      }
    });
  }

  Future<void> saveGoalAndInitializePlan({
    required UserProfile profile,
    required Goal goal,
    double? customDailyCalories,
  }) async {
    await db.transaction(() async {
      await _recalculatePlanAndTargets(
        profile: profile,
        goal: goal,
        preserveCurrentCalories: customDailyCalories != null,
        overrideDailyCalories: customDailyCalories,
      );
    });
  }

  /// Updates user's daily calorie intake preference directly (from Settings),
  /// recomputes timeline weeks/checkpoints and macros, and logs an audit entry.
  /// Pass null to reset back to the deterministic engine recommendation.
  Future<void> updateCustomDailyCalories(double? caloriesKcal) async {
    await db.transaction(() async {
      final profile = await getProfile();
      final goal = await getGoal();
      if (profile == null || goal == null) return;

      final clamped = caloriesKcal?.clamp(1200.0, 6000.0);
      await _recalculatePlanAndTargets(
        profile: profile,
        goal: goal,
        preserveCurrentCalories: false,
        overrideDailyCalories: clamped,
        reasonOnChange: clamped == null
            ? 'Reset daily calories to deterministic engine default.'
            : 'Updated daily calorie intake preference.',
      );
    });
  }

  Future<void> _recalculatePlanAndTargets({
    required UserProfile profile,
    required Goal goal,
    required bool preserveCurrentCalories,
    double? overrideDailyCalories,
    String? reasonOnChange,
  }) async {
    final measurement = await getLatestMeasurement();
    final measuredBf = measurement == null
        ? null
        : BodyMetricsCalc.estimateBodyFatFromMeasurement(
            sex: profile.sex,
            heightCm: profile.heightCm,
            measurement: measurement,
          )?.bodyFatPercent;

    final effectiveOverride = overrideDailyCalories ??
        (preserveCurrentCalories && goal.currentDailyCalories > 0
            ? goal.currentDailyCalories
            : null);

    final plan = PlanCalc.computePlan(
      profile: profile,
      goal: goal,
      measuredBodyFatPercent: measuredBf,
      overrideDailyCalories: effectiveOverride,
    );

    final updatedGoal = goal.copyWith(
      currentDailyCalories: plan.targetDailyCalories,
    );

    await db.into(db.goalRows).insertOnConflictUpdate(
          GoalRowsCompanion.insert(
            id: updatedGoal.id,
            userId: updatedGoal.userId,
            goalType: updatedGoal.goalType.name,
            bodyTypePreset: updatedGoal.bodyTypePreset.name,
            targetWeightKg: Value(updatedGoal.targetWeightKg),
            targetBfPercent: Value(updatedGoal.targetBFPercent),
            timelinePreference: updatedGoal.timelinePreference.name,
            dietType: Value(updatedGoal.dietType.name),
            currentDailyCalories: updatedGoal.currentDailyCalories,
            createdDate: updatedGoal.createdDate,
            lastFeedbackCheckDate: Value(updatedGoal.lastFeedbackCheckDate),
          ),
        );

    final nutritionResult = PlanCalc.computeNutritionTarget(
      profile: profile,
      goal: updatedGoal,
      totalCalories: updatedGoal.currentDailyCalories,
    );
    await _saveNutritionTarget(nutritionResult.target);

    // Replace checkpoints
    await db.delete(db.planCheckpointRows).go();
    await db.batch((batch) {
      batch.insertAll(
        db.planCheckpointRows,
        plan.checkpoints
            .map(
              (c) => PlanCheckpointRowsCompanion.insert(
                weekNumber: Value(c.weekNumber),
                projectedWeightKg: c.projectedWeightKg,
                projectedKeyLift: Value(c.projectedKeyLift),
                isMaintenanceBreak: Value(c.isMaintenanceBreak),
                isDeload: Value(c.isDeload),
                phaseLabel: c.phaseLabel,
              ),
            )
            .toList(),
      );
    });

    // Initialize or update MuscleLedger targets without wiping logged progress
    final existingLedgers = {
      for (final l in await getLedgers()) l.muscleGroup: l,
    };
    final now = DateTime.now();
    final weekStart = AdaptiveScheduler.rollingWeekStart(
      userStartDate: profile.startDate,
      forDate: now,
    );

    await db.batch((batch) {
      for (final target in plan.weeklyVolumeTargets) {
        final existing = existingLedgers[target.muscleGroup];
        batch.insert(
          db.muscleLedgerRows,
          MuscleLedgerRowsCompanion.insert(
            muscleGroup: target.muscleGroup.name,
            weekStartDate: existing?.weekStartDate ?? weekStart,
            completedSets: Value(existing?.completedSets ?? 0.0),
            bonusSets: Value(existing?.bonusSets ?? 0.0),
            targetSets: target.finalTarget,
            carriedForwardSets: Value(existing?.carriedForwardSets ?? 0.0),
            lastTrainedDate: Value(existing?.lastTrainedDate),
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });

    if (reasonOnChange != null &&
        (goal.currentDailyCalories - plan.targetDailyCalories).abs() >= 5) {
      await db.into(db.adjustmentLogRows).insert(
            AdjustmentLogRowsCompanion.insert(
              id: 'adj_profile_${now.millisecondsSinceEpoch}',
              date: now,
              reason: reasonOnChange,
              oldValue: '${goal.currentDailyCalories.round()} kcal',
              newValue: '${plan.targetDailyCalories.round()} kcal',
              affectedMetric: AffectedMetric.target.name,
            ),
          );
    }
  }

  Future<void> _updateProfileFields(UserProfileRowsCompanion fields) async {
    final profile = await getProfile();
    if (profile == null) return;
    await (db.update(db.userProfileRows)
          ..where((t) => t.id.equals(profile.id)))
        .write(fields);
  }

  Future<void> updateUnitPreference(UnitPreference unit) =>
      _updateProfileFields(
        UserProfileRowsCompanion(unitPreference: Value(unit.name)),
      );

  Future<void> updateEquipmentContext(EquipmentContext context) =>
      _updateProfileFields(
        UserProfileRowsCompanion(equipmentContext: Value(context.name)),
      );

  Future<void> updateHasPullUpBar(bool enabled) => _updateProfileFields(
        UserProfileRowsCompanion(hasPullUpBar: Value(enabled)),
      );

  Future<void> updateNotificationsEnabled(bool enabled) =>
      _updateProfileFields(
        UserProfileRowsCompanion(notificationsEnabled: Value(enabled)),
      );

  Future<void> updateNavStyle(NavStyle navStyle) => _updateProfileFields(
        UserProfileRowsCompanion(navStyle: Value(navStyle.name)),
      );

  Future<void> updateRadialHapticsEnabled(bool enabled) =>
      _updateProfileFields(
        UserProfileRowsCompanion(radialHapticsEnabled: Value(enabled)),
      );

  Future<void> updateRadialSoundEnabled(bool enabled) => _updateProfileFields(
        UserProfileRowsCompanion(radialSoundEnabled: Value(enabled)),
      );

  Future<void> updateRecoveryHours(MuscleGroup group, int hours) async {
    await db.into(db.muscleRecoverySettingRows).insertOnConflictUpdate(
          MuscleRecoverySettingRowsCompanion.insert(
            muscleGroup: group.name,
            recoveryHours: hours.clamp(12, 120),
          ),
        );
  }

  Future<void> updateDietType(DietType dietType) async {
    final profile = await getProfile();
    final goal = await getGoal();
    if (profile == null || goal == null) return;
    final updatedGoal = goal.copyWith(dietType: dietType);
    await db.transaction(() async {
      await _recalculatePlanAndTargets(
        profile: profile,
        goal: updatedGoal,
        preserveCurrentCalories: true,
      );
    });
  }

  Future<void> _saveNutritionTarget(NutritionTarget target) async {
    final encodedSplits =
        jsonEncode(target.mealSplit.map((m) => m.toJson()).toList());
    await db.into(db.nutritionTargetRows).insertOnConflictUpdate(
          NutritionTargetRowsCompanion.insert(
            id: target.id,
            userId: target.userId,
            date: target.date,
            caloriesKcal: target.caloriesKcal,
            proteinGrams: target.proteinGrams,
            carbGrams: target.carbGrams,
            fatGrams: target.fatGrams,
            dietType: target.dietType.name,
            mealSplitJson: encodedSplits,
          ),
        );
  }

  Future<void> logWeight(double weightKg, {DateTime? date}) async {
    final ts = date ?? DateTime.now();
    await db.transaction(() async {
      await db.into(db.weightEntryRows).insert(
            WeightEntryRowsCompanion.insert(date: ts, weightKg: weightKg),
          );
      final profile = await getProfile();
      if (profile != null) {
        await (db.update(db.userProfileRows)
              ..where((t) => t.id.equals(profile.id)))
            .write(UserProfileRowsCompanion(weightKg: Value(weightKg)));
      }
    });
  }

  Future<void> logMeasurement(MeasurementEntry entry) async {
    await db.transaction(() async {
      await db.into(db.measurementEntryRows).insert(
            MeasurementEntryRowsCompanion.insert(
              date: entry.date,
              neckCm: Value(entry.neckCm),
              waistCm: entry.waistCm,
              hipCm: Value(entry.hipCm),
            ),
          );
      // Re-evaluate BMR (may switch Mifflin-St Jeor -> Katch-McArdle)
      final profile = await getProfile();
      final goal = await getGoal();
      if (profile != null && goal != null) {
        await _recalculatePlanAndTargets(
          profile: profile,
          goal: goal,
          preserveCurrentCalories: true,
        );
      }
    });
  }

  /// Logs a full workout session and updates ledgers, daily statuses, and
  /// checks for lift plateau or overtraining flags.
  Future<void> logWorkoutSession(
    SessionLog session, {
    bool persistentSorenessOrJointPain = false,
  }) async {
    await db.transaction(() async {
      final profile = await getProfile();
      if (profile == null) return;
      await _rollOverLedgersInternal(profile, session.date);

      await db.into(db.workoutSessionRows).insert(
            WorkoutSessionRowsCompanion.insert(
              id: session.id,
              date: session.date,
              equipmentContext: session.equipmentContext.name,
              notes: Value(session.notes),
            ),
          );

      final muscleCreditAdded = <MuscleGroup, double>{};

      for (var i = 0; i < session.exercises.length; i++) {
        final exLog = session.exercises[i];
        final sessionExerciseId = await db.into(db.sessionExerciseRows).insert(
              SessionExerciseRowsCompanion.insert(
                sessionId: session.id,
                exerciseId: exLog.exerciseId,
                sortOrder: i,
              ),
            );

        for (var sIdx = 0; sIdx < exLog.sets.length; sIdx++) {
          final set = exLog.sets[sIdx];
          await db.into(db.loggedSetRows).insert(
                LoggedSetRowsCompanion.insert(
                  sessionExerciseId: sessionExerciseId,
                  setIndex: sIdx,
                  reps: set.reps,
                  weightKg: set.weightKg,
                  rpe: Value(set.rpe),
                ),
              );
        }

        final exercise = ExerciseCatalog.findById(exLog.exerciseId);
        if (exercise != null && exLog.sets.isNotEmpty) {
          final setCount = exLog.sets.length.toDouble();
          muscleCreditAdded[exercise.primaryMuscle] =
              (muscleCreditAdded[exercise.primaryMuscle] ?? 0.0) + setCount;

          for (final sec in exercise.secondaryMuscles) {
            muscleCreditAdded[sec] = (muscleCreditAdded[sec] ?? 0.0) +
                setCount * CalcConstants.secondaryMuscleSetCredit;
          }
        }
      }

      // Update MuscleLedgers + DailyMuscleStatuses for trained groups
      final currentLedgers = {
        for (final l in await getLedgers()) l.muscleGroup: l,
      };
      final dayKey = FitxFormatters.dayKey(session.date);

      for (final entry in muscleCreditAdded.entries) {
        final ledger = currentLedgers[entry.key];
        if (ledger != null) {
          await (db.update(db.muscleLedgerRows)
                ..where((t) => t.muscleGroup.equals(entry.key.name)))
              .write(
            MuscleLedgerRowsCompanion(
              completedSets: Value(ledger.completedSets + entry.value),
              lastTrainedDate: Value(session.date),
            ),
          );

          final existingDaily = await (db.select(db.dailyMuscleStatusRows)
                ..where(
                  (t) =>
                      t.dateKey.equals(dayKey) &
                      t.muscleGroup.equals(entry.key.name),
                ))
              .getSingleOrNull();
          final totalSetsToday =
              (existingDaily?.setsLogged ?? 0.0) + entry.value;
          final scheduled =
              (ledger.targetSets / CalcConstants.minWeeklyFrequencyPerMuscle)
                  .ceilToDouble();
          final status = totalSetsToday >= math.max(2.0, scheduled * 0.5)
              ? DailyMuscleStatusType.trained
              : DailyMuscleStatusType.partial;

          await db.into(db.dailyMuscleStatusRows).insertOnConflictUpdate(
                DailyMuscleStatusRowsCompanion.insert(
                  dateKey: dayKey,
                  date: AdaptiveScheduler.dateOnly(session.date),
                  muscleGroup: entry.key.name,
                  status: status.name,
                  setsLogged: Value(totalSetsToday),
                  setsScheduled: Value(scheduled),
                ),
              );
        }
      }

      // Evaluate lift progression for plateau / overtraining
      await _checkLiftPlateausAfterSession(
        session: session,
        persistentSorenessOrJointPain: persistentSorenessOrJointPain,
      );
      await _recomputeAndSaveSkipAlerts(session.date);
    });
  }

  /// Logs an ad-hoc extra activity and credits bonus sets to the MuscleLedger.
  Future<void> logExtraActivity({
    required ExtraActivityType activityType,
    required String description,
    required MuscleGroup muscleGroupTag,
    required double quantity,
    DateTime? date,
  }) async {
    final ts = date ?? DateTime.now();
    final credit = VolumeCalc.computeBonusSetCredit(
      activityType: activityType,
      quantity: quantity,
    );

    await db.transaction(() async {
      final profile = await getProfile();
      if (profile != null) {
        await _rollOverLedgersInternal(profile, ts);
      }

      await db.into(db.extraActivityLogRows).insert(
            ExtraActivityLogRowsCompanion.insert(
              id: 'extra_${ts.millisecondsSinceEpoch}',
              date: ts,
              activityType: activityType.name,
              description: description,
              muscleGroupTag: muscleGroupTag.name,
              quantity: quantity,
              bonusSetCredit: credit,
            ),
          );

      if (credit > 0) {
        final ledgerRow = await (db.select(db.muscleLedgerRows)
              ..where((t) => t.muscleGroup.equals(muscleGroupTag.name)))
            .getSingleOrNull();
        if (ledgerRow != null) {
          await (db.update(db.muscleLedgerRows)
                ..where((t) => t.muscleGroup.equals(muscleGroupTag.name)))
              .write(
            MuscleLedgerRowsCompanion(
              bonusSets: Value(ledgerRow.bonusSets + credit),
            ),
          );
        }
      }
    });
  }

  /// Logs a cardio / conditioning session with deterministic MET calorie burn,
  /// checks single-session >10% spike guardrail, and checks for cardio plateaus.
  Future<CardioSpikeCheck> logCardioSession({
    required CardioActivityType type,
    required double durationMinutes,
    double? distanceKm,
    CardioIntensityZone? zoneOverride,
    String? notes,
    DateTime? date,
  }) async {
    final when = date ?? DateTime.now();
    late CardioSpikeCheck spikeCheck;

    await db.transaction(() async {
      final profile = await getProfile();
      final weightKg = profile?.weightKg ?? 75.0;
      final existing = await getCardioSessions();

      spikeCheck = CardioCalc.checkSingleSessionSpike(
        candidateDurationMinutes: durationMinutes,
        candidateDistanceKm: distanceKm,
        history: existing,
        asOf: when,
      );

      final zone = zoneOverride ?? type.defaultZone;
      final kcal = CardioCalc.estimateCaloriesBurned(
        type: type,
        weightKg: weightKg,
        durationMinutes: durationMinutes,
      );

      final session = CardioSession(
        id: 'cardio_${when.millisecondsSinceEpoch}',
        date: when,
        type: type,
        durationMinutes: durationMinutes,
        distanceKm: distanceKm,
        intensityZone: zone,
        estimatedCaloriesBurned: kcal,
        notes: notes,
      );

      await db.into(db.cardioSessionRows).insert(
            CardioSessionRowsCompanion.insert(
              id: session.id,
              date: session.date,
              type: session.type.name,
              durationMinutes: session.durationMinutes,
              distanceKm: Value(session.distanceKm),
              intensityZone: session.intensityZone.name,
              estimatedCaloriesBurned: session.estimatedCaloriesBurned,
              notes: Value(session.notes),
            ),
          );

      // Step 6 plateau check across consecutive cardio sessions of same type
      final allCardio = [...existing, session];
      final existingAlerts = await db.select(db.plateauAlertRows).get();
      final existingKeys = existingAlerts
          .where((a) => a.status != PlateauAlertStatus.dismissed.name)
          .map((a) => a.muscleGroupOrLift)
          .toSet();
      final cardioPlateaus = CardioCalc.evaluateCardioPlateaus(
        sessions: allCardio,
        activeOrDismissedAlertKeys: existingKeys,
        checkDate: when,
      );
      for (final alert in cardioPlateaus) {
        await db.into(db.plateauAlertRows).insertOnConflictUpdate(
              PlateauAlertRowsCompanion.insert(
                id: alert.id,
                muscleGroupOrLift: alert.muscleGroupOrLift,
                triggeredDate: alert.triggeredDate,
                status: alert.status.name,
                isOvertraining: Value(alert.isOvertraining),
                notes: Value(alert.notes),
              ),
            );
      }
    });

    return spikeCheck;
  }

  /// Persists passive/active/PNF stretch logs (typically post-workout when warm).
  Future<void> logFlexibilityEntries(
    List<
            ({
              MuscleGroup muscleGroup,
              int durationSeconds,
              FlexibilityTechnique technique,
            })>
        entries, {
    DateTime? date,
  }) async {
    if (entries.isEmpty) return;
    final when = date ?? DateTime.now();
    await db.batch((batch) {
      for (var i = 0; i < entries.length; i++) {
        final item = entries[i];
        if (item.durationSeconds <= 0) continue;
        batch.insert(
          db.flexibilityLogRows,
          FlexibilityLogRowsCompanion.insert(
            id: 'flex_${item.muscleGroup.name}_${when.millisecondsSinceEpoch}_$i',
            date: when,
            muscleGroup: item.muscleGroup.name,
            durationSeconds: item.durationSeconds,
            technique: item.technique.name,
          ),
        );
      }
    });
  }

  /// Confirms or dismisses a PlateauAlert. On confirm, applies an active deload
  /// (never full rest) to weekly targets or schedules a cardio recovery week.
  Future<void> respondToPlateauAlert({
    required PlateauAlert alert,
    required bool confirmDeload,
  }) async {
    await db.transaction(() async {
      final nextStatus = confirmDeload
          ? PlateauAlertStatus.confirmed
          : PlateauAlertStatus.dismissed;
      await (db.update(db.plateauAlertRows)
            ..where((t) => t.id.equals(alert.id)))
          .write(PlateauAlertRowsCompanion(status: Value(nextStatus.name)));

      if (confirmDeload) {
        final now = DateTime.now();
        final isCardioAlert = alert.muscleGroupOrLift.startsWith('Cardio · ');

        if (isCardioAlert) {
          await db.into(db.adjustmentLogRows).insert(
                AdjustmentLogRowsCompanion.insert(
                  id: 'adj_cardio_deload_${now.millisecondsSinceEpoch}',
                  date: now,
                  reason:
                      'User confirmed lower-volume Zone 2 recovery week for ${alert.muscleGroupOrLift} to resolve pace/output plateau.',
                  oldValue: 'Standard conditioning load',
                  newValue: 'Zone 2 recovery week (-35% volume)',
                  affectedMetric: AffectedMetric.deload.name,
                ),
              );
          return;
        }

        final reductionFactor = alert.isOvertraining ? 0.50 : 0.65;
        final pctStr = alert.isOvertraining ? '50%' : '35%';

        final ledgers = await getLedgers();
        for (final ledger in ledgers) {
          final reducedTarget =
              math.max(4.0, (ledger.targetSets * reductionFactor).roundToDouble());
          await (db.update(db.muscleLedgerRows)
                ..where((t) => t.muscleGroup.equals(ledger.muscleGroup.name)))
              .write(
            MuscleLedgerRowsCompanion(targetSets: Value(reducedTarget)),
          );
        }

        await db.into(db.adjustmentLogRows).insert(
              AdjustmentLogRowsCompanion.insert(
                id: 'adj_deload_${now.millisecondsSinceEpoch}',
                date: now,
                reason:
                    'User confirmed active 5–7 day deload for ${alert.muscleGroupOrLift} — reduced weekly volume by $pctStr (active training preserved per strength retention evidence).',
                oldValue: '100% volume',
                newValue: '${(reductionFactor * 100).round()}% volume (5–7d)',
                affectedMetric: AffectedMetric.deload.name,
              ),
            );
      }
    });
  }

  /// Runs daily ledger rollover, end-of-day missed status marking, skip alerts,
  /// and weekly feedback-loop evaluation when due.
  Future<void> runMaintenanceChecks({
    DateTime? nowOverride,
    bool forceWeeklyFeedbackCheck = false,
  }) async {
    final now = nowOverride ?? DateTime.now();
    await db.transaction(() async {
      final profile = await getProfile();
      final goal = await getGoal();
      if (profile == null || goal == null) return;

      await _rollOverLedgersInternal(profile, now);

      // Mark missed daily statuses up to yesterday
      final yesterday = AdaptiveScheduler.dateOnly(now)
          .subtract(const Duration(days: 1));
      final ledgers = await getLedgers();
      final recovery = await getRecoverySettings();
      final sessions = await getSessions();
      final existingStatuses = await getDailyStatuses();

      final newStatuses = AdaptiveScheduler.evaluateMissingDailyStatuses(
        userStartDate: profile.startDate,
        upToDayInclusive: yesterday,
        trainingDaysPerWeek: profile.trainingDaysPerWeek,
        currentLedgers: ledgers,
        recoveryHoursByMuscle: recovery,
        sessions: sessions,
        existingStatuses: existingStatuses,
      );

      if (newStatuses.isNotEmpty) {
        await db.batch((batch) {
          for (final s in newStatuses) {
            batch.insert(
              db.dailyMuscleStatusRows,
              DailyMuscleStatusRowsCompanion.insert(
                dateKey: FitxFormatters.dayKey(s.date),
                date: AdaptiveScheduler.dateOnly(s.date),
                muscleGroup: s.muscleGroup.name,
                status: s.status.name,
                setsLogged: Value(s.setsLogged),
                setsScheduled: Value(s.setsScheduled),
              ),
              mode: InsertMode.insertOrIgnore,
            );
          }
        });
      }

      await _recomputeAndSaveSkipAlerts(now);

      // Weekly Feedback Loop (Section 8)
      final lastCheck = goal.lastFeedbackCheckDate ?? goal.createdDate;
      final daysSinceFeedback = now.difference(lastCheck).inDays;
      if (forceWeeklyFeedbackCheck || daysSinceFeedback >= 7) {
        await _runWeeklyFeedbackInternal(
          profile: profile,
          goal: goal,
          sessions: sessions,
          checkDate: now,
        );
      }
    });
  }

  Future<WeeklyFeedbackResult?> runManualWeeklyFeedbackCheck() async {
    final profile = await getProfile();
    final goal = await getGoal();
    if (profile == null || goal == null) return null;
    final sessions = await getSessions();
    late WeeklyFeedbackResult result;
    await db.transaction(() async {
      result = await _runWeeklyFeedbackInternal(
        profile: profile,
        goal: goal,
        sessions: sessions,
        checkDate: DateTime.now(),
      );
    });
    return result;
  }

  Future<WeeklyFeedbackResult> _runWeeklyFeedbackInternal({
    required UserProfile profile,
    required Goal goal,
    required List<SessionLog> sessions,
    required DateTime checkDate,
  }) async {
    final measurement = await getLatestMeasurement();
    final measuredBf = measurement == null
        ? null
        : BodyMetricsCalc.estimateBodyFatFromMeasurement(
            sex: profile.sex,
            heightCm: profile.heightCm,
            measurement: measurement,
          )?.bodyFatPercent;

    final plan = PlanCalc.computePlan(
      profile: profile,
      goal: goal,
      measuredBodyFatPercent: measuredBf,
    );

    final weights = await getWeightEntries();
    final liftHistories = _buildLiftHistories(sessions);
    final cardioSessions = await getCardioSessions();
    final existingAlerts = await db.select(db.plateauAlertRows).get();
    final existingNames = existingAlerts
        .where((a) => a.status != PlateauAlertStatus.dismissed.name)
        .map((a) => a.muscleGroupOrLift)
        .toSet();

    final result = FeedbackLoopController.evaluateWeeklyCheck(
      goal: goal,
      predictedWeeklyWeightChangeKg: plan.weeklyWeightChangeKg,
      weightEntries: weights,
      liftHistories: liftHistories,
      cardioSessions: cardioSessions,
      activeOrDismissedAlertLifts: existingNames,
      checkDate: checkDate,
    );

    await (db.update(db.goalRows)..where((t) => t.id.equals(goal.id))).write(
      GoalRowsCompanion(
        currentDailyCalories: Value(result.newDailyCalories),
        lastFeedbackCheckDate: Value(checkDate),
      ),
    );

    final updatedNut = PlanCalc.computeNutritionTarget(
      profile: profile,
      goal: goal.copyWith(currentDailyCalories: result.newDailyCalories),
      totalCalories: result.newDailyCalories,
      date: checkDate,
    );
    await _saveNutritionTarget(updatedNut.target);

    if (result.adjustmentLogEntry != null) {
      final entry = result.adjustmentLogEntry!;
      await db.into(db.adjustmentLogRows).insert(
            AdjustmentLogRowsCompanion.insert(
              id: entry.id,
              date: entry.date,
              reason: entry.reason,
              oldValue: entry.oldValue,
              newValue: entry.newValue,
              affectedMetric: entry.affectedMetric.name,
            ),
          );
    }

    for (final alert in result.plateauAlertsToRaise) {
      await db.into(db.plateauAlertRows).insertOnConflictUpdate(
            PlateauAlertRowsCompanion.insert(
              id: alert.id,
              muscleGroupOrLift: alert.muscleGroupOrLift,
              triggeredDate: alert.triggeredDate,
              status: alert.status.name,
              isOvertraining: Value(alert.isOvertraining),
              notes: Value(alert.notes),
            ),
          );
    }

    return result;
  }

  Future<void> _rollOverLedgersInternal(
    UserProfile profile,
    DateTime now,
  ) async {
    final ledgers = await getLedgers();
    for (final ledger in ledgers) {
      final rolled = AdaptiveScheduler.rollOverLedgerIfNeeded(
        ledger: ledger,
        userStartDate: profile.startDate,
        now: now,
      );
      if (rolled != ledger) {
        await (db.update(db.muscleLedgerRows)
              ..where((t) => t.muscleGroup.equals(ledger.muscleGroup.name)))
            .write(
          MuscleLedgerRowsCompanion(
            weekStartDate: Value(rolled.weekStartDate),
            completedSets: Value(rolled.completedSets),
            bonusSets: Value(rolled.bonusSets),
            carriedForwardSets: Value(rolled.carriedForwardSets),
          ),
        );
      }
    }
  }

  Future<void> _recomputeAndSaveSkipAlerts(DateTime asOf) async {
    final statuses = await getDailyStatuses();
    final alerts = AdaptiveScheduler.computeSkipAlerts(
      statuses: statuses,
      asOf: asOf,
    );
    await db.delete(db.skipAlertRows).go();
    if (alerts.isNotEmpty) {
      await db.batch((batch) {
        for (final a in alerts) {
          batch.insert(
            db.skipAlertRows,
            SkipAlertRowsCompanion.insert(
              id: a.id,
              muscleGroup: a.muscleGroup.name,
              consecutiveMisses: a.consecutiveMisses,
              triggeredDate: a.triggeredDate,
              severity: a.severity.name,
              missesLast7Days: Value(a.missesLast7Days),
              missRateLast14Days: Value(a.missRateLast14Days),
            ),
          );
        }
      });
    }
  }

  Future<void> _checkLiftPlateausAfterSession({
    required SessionLog session,
    required bool persistentSorenessOrJointPain,
  }) async {
    final sessions = await getSessions();
    final liftHistories = _buildLiftHistories(sessions);
    final existingAlerts = await db.select(db.plateauAlertRows).get();
    final activeLifts = existingAlerts
        .where((a) => a.status == PlateauAlertStatus.pendingConfirmation.name)
        .map((a) => a.muscleGroupOrLift)
        .toSet();

    for (final exLog in session.exercises) {
      final ex = ExerciseCatalog.findById(exLog.exerciseId);
      if (ex == null) continue;
      final history = liftHistories[ex.name];
      if (history == null || history.length < 2) continue;

      final eval = StrengthCalc.evaluatePlateauAndOvertraining(
        history: history,
        hasPersistentSorenessOrJointPain: persistentSorenessOrJointPain,
      );

      if ((eval.overtrainingDetected || eval.plateauDetected) &&
          !activeLifts.contains(ex.name)) {
        await db.into(db.plateauAlertRows).insertOnConflictUpdate(
              PlateauAlertRowsCompanion.insert(
                id: 'plateau_${ex.id}_${session.date.millisecondsSinceEpoch}',
                muscleGroupOrLift: ex.name,
                triggeredDate: session.date,
                status: PlateauAlertStatus.pendingConfirmation.name,
                isOvertraining: Value(eval.overtrainingDetected),
                notes: Value(eval.reason),
              ),
            );
      }
    }
  }

  Map<String, List<({DateTime date, double e1RmKg})>> _buildLiftHistories(
    List<SessionLog> sessions,
  ) {
    final result = <String, List<({DateTime date, double e1RmKg})>>{};
    for (final session in sessions) {
      for (final exLog in session.exercises) {
        final ex = ExerciseCatalog.findById(exLog.exerciseId);
        if (ex == null || exLog.sets.isEmpty) continue;
        final best1Rm = StrengthCalc.bestSession1RmKg(
          sets: exLog.sets,
          isDeadlift: ex.isDeadlift,
        );
        if (best1Rm > 0) {
          result
              .putIfAbsent(ex.name, () => <({DateTime date, double e1RmKg})>[])
              .add((date: session.date, e1RmKg: best1Rm));
        }
      }
    }
    return result;
  }

  Future<SessionLog> _hydrateSession(WorkoutSessionRow row) async {
    final exRows = await (db.select(db.sessionExerciseRows)
          ..where((t) => t.sessionId.equals(row.id))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();

    final exercises = <SessionExerciseLog>[];
    for (final exRow in exRows) {
      final setRows = await (db.select(db.loggedSetRows)
            ..where((t) => t.sessionExerciseId.equals(exRow.id))
            ..orderBy([(t) => OrderingTerm.asc(t.setIndex)]))
          .get();
      exercises.add(
        SessionExerciseLog(
          exerciseId: exRow.exerciseId,
          sets: setRows
              .map(
                (s) => LoggedSetData(
                  reps: s.reps,
                  weightKg: s.weightKg,
                  rpe: s.rpe,
                ),
              )
              .toList(),
        ),
      );
    }

    return SessionLog(
      id: row.id,
      date: row.date,
      exercises: exercises,
      equipmentContext: EquipmentContext.values.byName(row.equipmentContext),
      notes: row.notes,
    );
  }

  // ======================== ROW MAPPERS ========================

  UserProfile _mapProfile(UserProfileRow row) => UserProfile(
        id: row.id,
        name: row.name,
        heightCm: row.heightCm,
        weightKg: row.weightKg,
        age: row.age,
        sex: Sex.values.byName(row.sex),
        activityLevel: ActivityLevel.values.byName(row.activityLevel),
        experienceLevel: ExperienceLevel.values.byName(row.experienceLevel),
        trainingDaysPerWeek: row.trainingDaysPerWeek,
        equipmentContext: EquipmentContext.values.byName(row.equipmentContext),
        unitPreference: UnitPreference.values.byName(row.unitPreference),
        startDate: row.startDate,
        hasPullUpBar: row.hasPullUpBar,
        notificationsEnabled: row.notificationsEnabled,
        navStyle: NavStyle.values.byName(row.navStyle),
        radialHapticsEnabled: row.radialHapticsEnabled,
        radialSoundEnabled: row.radialSoundEnabled,
      );

  Goal _mapGoal(GoalRow row) => Goal(
        id: row.id,
        userId: row.userId,
        goalType: GoalType.values.byName(row.goalType),
        bodyTypePreset: BodyTypePreset.values.byName(row.bodyTypePreset),
        targetWeightKg: row.targetWeightKg,
        targetBFPercent: row.targetBfPercent,
        timelinePreference:
            TimelinePreference.values.byName(row.timelinePreference),
        dietType: DietType.values.byName(row.dietType),
        currentDailyCalories: row.currentDailyCalories,
        createdDate: row.createdDate,
        lastFeedbackCheckDate: row.lastFeedbackCheckDate,
      );

  NutritionTarget _mapNutritionTarget(NutritionTargetRow row) {
    final decoded = (jsonDecode(row.mealSplitJson) as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(MealMacroSplit.fromJson)
        .toList();
    return NutritionTarget(
      id: row.id,
      userId: row.userId,
      date: row.date,
      caloriesKcal: row.caloriesKcal,
      proteinGrams: row.proteinGrams,
      carbGrams: row.carbGrams,
      fatGrams: row.fatGrams,
      dietType: DietType.values.byName(row.dietType),
      mealSplit: decoded,
    );
  }

  Exercise _mapExercise(ExerciseRow row) => Exercise(
        id: row.id,
        name: row.name,
        primaryMuscle: MuscleGroup.values.byName(row.primaryMuscle),
        secondaryMuscles: row.secondaryMusclesCsv
            .split(',')
            .where((s) => s.isNotEmpty)
            .map(MuscleGroup.values.byName)
            .toList(),
        equipmentNeeded: ExerciseEquipment.fromStorage(row.equipmentNeeded),
        difficulty: ExerciseDifficulty.values.byName(row.difficulty),
        bodyweightProgressionTier: row.bodyweightProgressionTier,
        isDeadlift: row.isDeadlift,
        isCompound: row.isCompound,
      );

  MuscleLedger _mapLedger(MuscleLedgerRow row) => MuscleLedger(
        muscleGroup: MuscleGroup.values.byName(row.muscleGroup),
        weekStartDate: row.weekStartDate,
        completedSets: row.completedSets,
        bonusSets: row.bonusSets,
        targetSets: row.targetSets,
        carriedForwardSets: row.carriedForwardSets,
        lastTrainedDate: row.lastTrainedDate,
      );

  DailyMuscleStatus _mapDailyStatus(DailyMuscleStatusRow row) =>
      DailyMuscleStatus(
        date: row.date,
        muscleGroup: MuscleGroup.values.byName(row.muscleGroup),
        status: DailyMuscleStatusType.values.byName(row.status),
        setsLogged: row.setsLogged,
        setsScheduled: row.setsScheduled,
      );

  AdjustmentLogEntry _mapAdjustment(AdjustmentLogRow row) =>
      AdjustmentLogEntry(
        id: row.id,
        date: row.date,
        reason: row.reason,
        oldValue: row.oldValue,
        newValue: row.newValue,
        affectedMetric: AffectedMetric.values.byName(row.affectedMetric),
      );

  PlanCheckpoint _mapCheckpoint(PlanCheckpointRow row) => PlanCheckpoint(
        weekNumber: row.weekNumber,
        projectedWeightKg: row.projectedWeightKg,
        projectedKeyLift: row.projectedKeyLift,
        isMaintenanceBreak: row.isMaintenanceBreak,
        isDeload: row.isDeload,
        phaseLabel: row.phaseLabel,
      );

  PlateauAlert _mapPlateauAlert(PlateauAlertRow row) => PlateauAlert(
        id: row.id,
        muscleGroupOrLift: row.muscleGroupOrLift,
        triggeredDate: row.triggeredDate,
        status: PlateauAlertStatus.values.byName(row.status),
        isOvertraining: row.isOvertraining,
        notes: row.notes,
      );

  SkipAlert _mapSkipAlert(SkipAlertRow row) => SkipAlert(
        id: row.id,
        muscleGroup: MuscleGroup.values.byName(row.muscleGroup),
        consecutiveMisses: row.consecutiveMisses,
        triggeredDate: row.triggeredDate,
        severity: SkipAlertSeverity.values.byName(row.severity),
        missesLast7Days: row.missesLast7Days,
        missRateLast14Days: row.missRateLast14Days,
      );

  ExtraActivityLog _mapExtraActivity(ExtraActivityLogRow row) =>
      ExtraActivityLog(
        id: row.id,
        date: row.date,
        activityType: ExtraActivityType.values.byName(row.activityType),
        description: row.description,
        muscleGroupTag: MuscleGroup.values.byName(row.muscleGroupTag),
        quantity: row.quantity,
        bonusSetCredit: row.bonusSetCredit,
      );

  CardioSession _mapCardioSession(CardioSessionRow row) => CardioSession(
        id: row.id,
        date: row.date,
        type: CardioActivityType.values.byName(row.type),
        durationMinutes: row.durationMinutes,
        distanceKm: row.distanceKm,
        intensityZone: CardioIntensityZone.values.byName(row.intensityZone),
        estimatedCaloriesBurned: row.estimatedCaloriesBurned,
        notes: row.notes,
      );

  FlexibilityLog _mapFlexibilityLog(FlexibilityLogRow row) => FlexibilityLog(
        id: row.id,
        date: row.date,
        muscleGroup: MuscleGroup.values.byName(row.muscleGroup),
        durationSeconds: row.durationSeconds,
        technique: FlexibilityTechnique.values.byName(row.technique),
      );
}
