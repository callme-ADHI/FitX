import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/app_database.dart';
import '../data/repositories/fitx_repository.dart';
import '../data/seed/exercise_catalog.dart';
import '../domain/calc/adaptive_scheduler.dart';
import '../domain/calc/body_metrics_calc.dart';
import '../domain/calc/cardio_calc.dart';
import '../domain/calc/flexibility_calc.dart';
import '../domain/calc/plan_calc.dart';
import '../domain/calc/volume_calc.dart';
import '../domain/models/entities.dart';
import '../domain/models/enums.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final repositoryProvider = Provider<FitxRepository>((ref) {
  return FitxRepository(ref.watch(databaseProvider));
});

final profileStreamProvider = StreamProvider<UserProfile?>((ref) {
  return ref.watch(repositoryProvider).watchProfile();
});

final goalStreamProvider = StreamProvider<Goal?>((ref) {
  return ref.watch(repositoryProvider).watchGoal();
});

final nutritionTargetStreamProvider = StreamProvider<NutritionTarget?>((ref) {
  return ref.watch(repositoryProvider).watchLatestNutritionTarget();
});

final exercisesStreamProvider = StreamProvider<List<Exercise>>((ref) {
  return ref.watch(repositoryProvider).watchExercises();
});

final ledgersStreamProvider = StreamProvider<List<MuscleLedger>>((ref) {
  return ref.watch(repositoryProvider).watchLedgers();
});

final recoverySettingsStreamProvider =
    StreamProvider<Map<MuscleGroup, int>>((ref) {
  return ref.watch(repositoryProvider).watchRecoverySettings();
});

final weightEntriesStreamProvider = StreamProvider<List<WeightEntry>>((ref) {
  return ref.watch(repositoryProvider).watchWeightEntries();
});

final measurementsStreamProvider =
    StreamProvider<List<MeasurementEntry>>((ref) {
  return ref.watch(repositoryProvider).watchMeasurements();
});

final adjustmentsStreamProvider =
    StreamProvider<List<AdjustmentLogEntry>>((ref) {
  return ref.watch(repositoryProvider).watchAdjustments();
});

final checkpointsStreamProvider = StreamProvider<List<PlanCheckpoint>>((ref) {
  return ref.watch(repositoryProvider).watchCheckpoints();
});

final dailyStatusesStreamProvider =
    StreamProvider<List<DailyMuscleStatus>>((ref) {
  return ref.watch(repositoryProvider).watchDailyStatuses();
});

final skipAlertsStreamProvider = StreamProvider<List<SkipAlert>>((ref) {
  return ref.watch(repositoryProvider).watchSkipAlerts();
});

final plateauAlertsStreamProvider = StreamProvider<List<PlateauAlert>>((ref) {
  return ref.watch(repositoryProvider).watchPlateauAlerts();
});

final extraActivitiesStreamProvider =
    StreamProvider<List<ExtraActivityLog>>((ref) {
  return ref.watch(repositoryProvider).watchExtraActivities();
});

final sessionsStreamProvider = StreamProvider<List<SessionLog>>((ref) {
  return ref.watch(repositoryProvider).watchSessions();
});

final cardioSessionsStreamProvider =
    StreamProvider<List<CardioSession>>((ref) {
  return ref.watch(repositoryProvider).watchCardioSessions();
});

final flexibilityLogsStreamProvider =
    StreamProvider<List<FlexibilityLog>>((ref) {
  return ref.watch(repositoryProvider).watchFlexibilityLogs();
});

final cardioLedgerProvider = Provider<CardioLedger?>((ref) {
  final profile = ref.watch(profileStreamProvider).valueOrNull;
  final goal = ref.watch(goalStreamProvider).valueOrNull;
  if (profile == null || goal == null) return null;
  final cardioSessions =
      ref.watch(cardioSessionsStreamProvider).valueOrNull ?? [];
  return CardioCalc.computeCardioLedger(
    goalType: goal.goalType,
    userStartDate: profile.startDate,
    sessions: cardioSessions,
    now: DateTime.now(),
  );
});

/// Session-level equipment context asked per workout-planning session (Section 3).
class SessionEquipmentNotifier extends Notifier<EquipmentContext?> {
  @override
  EquipmentContext? build() => null;

  void selectForSession(EquipmentContext context) {
    state = context;
  }
}

final sessionEquipmentProvider =
    NotifierProvider<SessionEquipmentNotifier, EquipmentContext?>(
  SessionEquipmentNotifier.new,
);

final effectiveEquipmentContextProvider = Provider<EquipmentContext>((ref) {
  final sessionChoice = ref.watch(sessionEquipmentProvider);
  final profile = ref.watch(profileStreamProvider).valueOrNull;
  return sessionChoice ?? profile?.equipmentContext ?? EquipmentContext.gym;
});

/// Latest tape-derived BF% result (US Navy primary, RFM fallback).
final latestBodyFatProvider = Provider<BodyFatResult?>((ref) {
  final profile = ref.watch(profileStreamProvider).valueOrNull;
  final measurements = ref.watch(measurementsStreamProvider).valueOrNull ?? [];
  if (profile == null || measurements.isEmpty) return null;
  return BodyMetricsCalc.estimateBodyFatFromMeasurement(
    sex: profile.sex,
    heightCm: profile.heightCm,
    measurement: measurements.last,
  );
});

/// Live computed deterministic plan (reactive to profile, goal, custom calorie
/// preference, and latest tape BF%).
final computedPlanProvider = Provider<ComputedPlan?>((ref) {
  final profile = ref.watch(profileStreamProvider).valueOrNull;
  final goal = ref.watch(goalStreamProvider).valueOrNull;
  if (profile == null || goal == null) return null;

  final bf = ref.watch(latestBodyFatProvider)?.bodyFatPercent;
  return PlanCalc.computePlan(
    profile: profile,
    goal: goal,
    measuredBodyFatPercent: bf,
    overrideDailyCalories:
        goal.currentDailyCalories > 0 ? goal.currentDailyCalories : null,
  );
});

/// Active daily nutrition target (reflecting weekly calorie feedback adjustments
/// + macro breakdown + 4-meal split + food-source guidance).
final effectiveNutritionProvider = Provider<
    ({
      NutritionTarget target,
      double proteinPerKg,
      NutritionFoodGuidance guidance,
    })?>((ref) {
  final profile = ref.watch(profileStreamProvider).valueOrNull;
  final goal = ref.watch(goalStreamProvider).valueOrNull;
  if (profile == null || goal == null) return null;

  return PlanCalc.computeNutritionTarget(
    profile: profile,
    goal: goal,
    totalCalories: goal.currentDailyCalories,
  );
});

final flexibilityLedgerProvider = Provider<FlexibilityLedger?>((ref) {
  final profile = ref.watch(profileStreamProvider).valueOrNull;
  final goal = ref.watch(goalStreamProvider).valueOrNull;
  if (profile == null || goal == null) return null;
  final logs = ref.watch(flexibilityLogsStreamProvider).valueOrNull ?? [];
  final equipment = ref.watch(effectiveEquipmentContextProvider);
  return FlexibilityCalc.computeLedger(
    goalType: goal.goalType,
    equipmentContext: equipment,
    userStartDate: profile.startDate,
    logs: logs,
    now: DateTime.now(),
  );
});

/// Next session recommendation from the dual resistance + cardio scheduler.
final nextSessionRecommendationProvider =
    Provider<NextSessionRecommendation?>((ref) {
  final profile = ref.watch(profileStreamProvider).valueOrNull;
  final goal = ref.watch(goalStreamProvider).valueOrNull;
  final ledgers = ref.watch(ledgersStreamProvider).valueOrNull;
  final recovery = ref.watch(recoverySettingsStreamProvider).valueOrNull;
  final cardioLedger = ref.watch(cardioLedgerProvider);
  final cardioSessions =
      ref.watch(cardioSessionsStreamProvider).valueOrNull ?? [];
  final sessions = ref.watch(sessionsStreamProvider).valueOrNull ?? [];
  if (profile == null ||
      ledgers == null ||
      ledgers.isEmpty ||
      recovery == null) {
    return null;
  }

  return AdaptiveScheduler.suggestNextSession(
    ledgers: ledgers,
    recoveryHoursByMuscle: recovery,
    trainingDaysPerWeek: profile.trainingDaysPerWeek,
    now: DateTime.now(),
    goalType: goal?.goalType,
    cardioLedger: cardioLedger,
    cardioSessions: cardioSessions,
    sessions: sessions,
  );
});

/// Concrete exercise list + sets×reps + progressed target weight / ladder tier.
final suggestedSessionExercisesProvider =
    Provider<List<PlannedSessionExercise>>((ref) {
  final profile = ref.watch(profileStreamProvider).valueOrNull;
  final rec = ref.watch(nextSessionRecommendationProvider);
  if (profile == null || rec == null) return const [];

  final catalog =
      ref.watch(exercisesStreamProvider).valueOrNull ?? ExerciseCatalog.all;
  final equipment = ref.watch(effectiveEquipmentContextProvider);
  final sessions = ref.watch(sessionsStreamProvider).valueOrNull ?? [];

  return PlanCalc.buildSuggestedSessionExercises(
    recommendation: rec,
    catalog: catalog,
    equipmentContext: equipment,
    experienceLevel: profile.experienceLevel,
    sessionHistory: sessions,
    hasPullUpBar: profile.hasPullUpBar,
  );
});

/// Active navigation index & radial-overlay state shared by Standard and Radial nav.
final pageIndexProvider = StateProvider<int>((ref) => 0);
final navActiveProvider = StateProvider<bool>((ref) => false);

/// Active alert count for badging the Alerts tab (pending plateaus + skip alerts).
final activeAlertCountProvider = Provider<int>((ref) {
  final skipAlerts = ref.watch(skipAlertsStreamProvider).valueOrNull ?? [];
  final plateauAlerts =
      (ref.watch(plateauAlertsStreamProvider).valueOrNull ?? [])
          .where((a) => a.status == PlateauAlertStatus.pendingConfirmation)
          .length;
  return skipAlerts.length + plateauAlerts;
});

/// Rolling 30-day consistency score (0.0..1.0).
final consistencyScoreProvider = Provider<double>((ref) {
  final statuses = ref.watch(dailyStatusesStreamProvider).valueOrNull ?? [];
  return VolumeCalc.computeConsistencyScore(
    statuses,
    asOf: DateTime.now(),
  );
});
