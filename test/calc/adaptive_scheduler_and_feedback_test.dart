import 'package:flutter_test/flutter_test.dart';
import 'package:fitx/domain/calc/adaptive_scheduler.dart';
import 'package:fitx/domain/calc/feedback_loop_controller.dart';
import 'package:fitx/domain/models/entities.dart';
import 'package:fitx/domain/models/enums.dart';

void main() {
  group('AdaptiveScheduler', () {
    test('Rolling week start anchors to user startDate, NOT Monday', () {
      final start = DateTime(2026, 3, 4);
      final day6 = DateTime(2026, 3, 10);
      final day7 = DateTime(2026, 3, 11);

      expect(
        AdaptiveScheduler.rollingWeekStart(userStartDate: start, forDate: day6),
        DateTime(2026, 3, 4),
      );
      expect(
        AdaptiveScheduler.rollingWeekStart(userStartDate: start, forDate: day7),
        DateTime(2026, 3, 11),
      );
    });

    test('Skipped volume carries forward to carriedForwardSets on period rollover', () {
      final start = DateTime(2026, 3, 4);
      final ledger = MuscleLedger(
        muscleGroup: MuscleGroup.quads,
        weekStartDate: start,
        completedSets: 8.0,
        bonusSets: 2.0,
        targetSets: 14.0,
        carriedForwardSets: 0.0,
      );

      final rolled = AdaptiveScheduler.rollOverLedgerIfNeeded(
        ledger: ledger,
        userStartDate: start,
        now: start.add(const Duration(days: 7)),
      );

      expect(rolled.completedSets, 0.0);
      expect(rolled.bonusSets, 0.0);
      expect(rolled.carriedForwardSets, closeTo(4.0, 0.001));
      expect(rolled.effectiveTargetSets, closeTo(18.0, 0.001));
    });

    test('Next session suggestion picks recovered muscles furthest behind target', () {
      final now = DateTime(2026, 3, 10, 12);
      final ledgers = [
        MuscleLedger(
          muscleGroup: MuscleGroup.chest,
          weekStartDate: DateTime(2026, 3, 4),
          completedSets: 2,
          targetSets: 14,
          lastTrainedDate: now.subtract(const Duration(hours: 20)),
        ),
        MuscleLedger(
          muscleGroup: MuscleGroup.quads,
          weekStartDate: DateTime(2026, 3, 4),
          completedSets: 0,
          targetSets: 14,
          lastTrainedDate: now.subtract(const Duration(hours: 72)),
        ),
        MuscleLedger(
          muscleGroup: MuscleGroup.back,
          weekStartDate: DateTime(2026, 3, 4),
          completedSets: 6,
          targetSets: 14,
          lastTrainedDate: now.subtract(const Duration(hours: 50)),
        ),
      ];

      final recovery = {
        MuscleGroup.chest: 48,
        MuscleGroup.quads: 48,
        MuscleGroup.back: 48,
      };

      final rec = AdaptiveScheduler.suggestNextSession(
        ledgers: ledgers,
        recoveryHoursByMuscle: recovery,
        trainingDaysPerWeek: 4,
        now: now,
      );

      expect(
        rec.recoveringMuscles.map((m) => m.ledger.muscleGroup),
        contains(MuscleGroup.chest),
      );
      expect(rec.suggestedMuscles.first.ledger.muscleGroup, MuscleGroup.quads);
      expect(
        rec.suggestedMuscles.any((m) => m.ledger.muscleGroup == MuscleGroup.chest),
        isFalse,
      );
    });

    test('SkipAlert fires warning on 3+ misses in 7d and escalated on >50% over 14d', () {
      final asOf = DateTime(2026, 3, 20);
      final statuses = [
        for (final d in [14, 16, 18])
          DailyMuscleStatus(
            date: DateTime(2026, 3, d),
            muscleGroup: MuscleGroup.quads,
            status: DailyMuscleStatusType.missed,
            setsLogged: 0,
            setsScheduled: 6,
          ),
        DailyMuscleStatus(
          date: DateTime(2026, 3, 8),
          muscleGroup: MuscleGroup.calves,
          status: DailyMuscleStatusType.missed,
          setsLogged: 0,
          setsScheduled: 4,
        ),
        DailyMuscleStatus(
          date: DateTime(2026, 3, 10),
          muscleGroup: MuscleGroup.calves,
          status: DailyMuscleStatusType.missed,
          setsLogged: 0,
          setsScheduled: 4,
        ),
        DailyMuscleStatus(
          date: DateTime(2026, 3, 12),
          muscleGroup: MuscleGroup.calves,
          status: DailyMuscleStatusType.trained,
          setsLogged: 4,
          setsScheduled: 4,
        ),
        DailyMuscleStatus(
          date: DateTime(2026, 3, 14),
          muscleGroup: MuscleGroup.calves,
          status: DailyMuscleStatusType.trained,
          setsLogged: 4,
          setsScheduled: 4,
        ),
        DailyMuscleStatus(
          date: DateTime(2026, 3, 16),
          muscleGroup: MuscleGroup.calves,
          status: DailyMuscleStatusType.missed,
          setsLogged: 0,
          setsScheduled: 4,
        ),
        DailyMuscleStatus(
          date: DateTime(2026, 3, 18),
          muscleGroup: MuscleGroup.calves,
          status: DailyMuscleStatusType.missed,
          setsLogged: 0,
          setsScheduled: 4,
        ),
      ];

      final alerts = AdaptiveScheduler.computeSkipAlerts(
        statuses: statuses,
        asOf: asOf,
      );

      final quadsAlert =
          alerts.firstWhere((a) => a.muscleGroup == MuscleGroup.quads);
      expect(quadsAlert.severity, SkipAlertSeverity.warning);

      final calvesAlert =
          alerts.firstWhere((a) => a.muscleGroup == MuscleGroup.calves);
      expect(calvesAlert.severity, SkipAlertSeverity.escalated);
    });
  });

  group('FeedbackLoopController (cut, bulk, maintain, recomp)', () {
    final cutGoal = Goal(
      id: 'g1',
      userId: 'u1',
      goalType: GoalType.cut,
      bodyTypePreset: BodyTypePreset.lean,
      targetWeightKg: 75,
      timelinePreference: TimelinePreference.sustainable,
      currentDailyCalories: 2100,
      createdDate: DateTime(2026, 3, 1),
    );

    test('Within ±20% deadband produces no calorie adjustment', () {
      final checkDate = DateTime(2026, 3, 15);
      final weights = [
        WeightEntry(date: checkDate.subtract(const Duration(days: 7)), weightKg: 80.0),
        WeightEntry(date: checkDate, weightKg: 79.5),
      ];
      final res = FeedbackLoopController.evaluateWeeklyCheck(
        goal: cutGoal,
        predictedWeeklyWeightChangeKg: -0.5,
        weightEntries: weights,
        liftHistories: const {},
        activeOrDismissedAlertLifts: const {},
        checkDate: checkDate,
      );
      expect(res.calorieAdjustmentDelta, 0.0);
      expect(res.adjustmentLogEntry, isNull);
    });

    test('Too-fast cut adds 150 kcal/day with plain-English AdjustmentLogEntry', () {
      final checkDate = DateTime(2026, 3, 15);
      final weights = [
        WeightEntry(date: checkDate.subtract(const Duration(days: 7)), weightKg: 80.0),
        WeightEntry(date: checkDate, weightKg: 78.8),
      ];
      final res = FeedbackLoopController.evaluateWeeklyCheck(
        goal: cutGoal,
        predictedWeeklyWeightChangeKg: -0.5,
        weightEntries: weights,
        liftHistories: const {},
        activeOrDismissedAlertLifts: const {},
        checkDate: checkDate,
      );
      expect(res.calorieAdjustmentDelta, closeTo(150.0, 0.01));
      expect(res.newDailyCalories, closeTo(2250.0, 0.01));
      expect(res.adjustmentLogEntry, isNotNull);
      expect(res.adjustmentLogEntry!.reason, contains('added 150 kcal/day'));
    });

    test('Bulk handles both slow gain (+calories) and excessive gain (-calories)', () {
      final checkDate = DateTime(2026, 3, 15);
      final bulkGoal = cutGoal.copyWith(
        goalType: GoalType.bulk,
        currentDailyCalories: 2800,
      );

      final slowRes = FeedbackLoopController.evaluateWeeklyCheck(
        goal: bulkGoal,
        predictedWeeklyWeightChangeKg: 0.25,
        weightEntries: [
          WeightEntry(date: checkDate.subtract(const Duration(days: 7)), weightKg: 75.0),
          WeightEntry(date: checkDate, weightKg: 75.05),
        ],
        liftHistories: const {},
        activeOrDismissedAlertLifts: const {},
        checkDate: checkDate,
      );
      expect(slowRes.calorieAdjustmentDelta, greaterThan(0));
      expect(slowRes.adjustmentLogEntry, isNotNull);

      final fastRes = FeedbackLoopController.evaluateWeeklyCheck(
        goal: bulkGoal,
        predictedWeeklyWeightChangeKg: 0.25,
        weightEntries: [
          WeightEntry(date: checkDate.subtract(const Duration(days: 7)), weightKg: 75.0),
          WeightEntry(date: checkDate, weightKg: 75.9),
        ],
        liftHistories: const {},
        activeOrDismissedAlertLifts: const {},
        checkDate: checkDate,
      );
      expect(fastRes.calorieAdjustmentDelta, lessThan(0));
      expect(fastRes.adjustmentLogEntry, isNotNull);
    });

    test('Maintain adjusts calories on weight drift beyond stability tolerance', () {
      final checkDate = DateTime(2026, 3, 15);
      final maintainGoal = cutGoal.copyWith(
        goalType: GoalType.maintain,
        currentDailyCalories: 2400,
      );

      final driftUp = FeedbackLoopController.evaluateWeeklyCheck(
        goal: maintainGoal,
        predictedWeeklyWeightChangeKg: 0.0,
        weightEntries: [
          WeightEntry(date: checkDate.subtract(const Duration(days: 7)), weightKg: 75.0),
          WeightEntry(date: checkDate, weightKg: 75.5),
        ],
        liftHistories: const {},
        activeOrDismissedAlertLifts: const {},
        checkDate: checkDate,
      );
      expect(driftUp.calorieAdjustmentDelta, lessThan(0));
      expect(driftUp.adjustmentLogEntry, isNotNull);
    });

    test('Recomp evaluates both weight trend and lift strength; protects against fast weight drop', () {
      final checkDate = DateTime(2026, 3, 15);
      final recompGoal = cutGoal.copyWith(
        goalType: GoalType.recomp,
        currentDailyCalories: 2300,
      );

      final workingWell = FeedbackLoopController.evaluateWeeklyCheck(
        goal: recompGoal,
        predictedWeeklyWeightChangeKg: -0.2,
        weightEntries: [
          WeightEntry(date: checkDate.subtract(const Duration(days: 7)), weightKg: 78.0),
          WeightEntry(date: checkDate, weightKg: 77.85),
        ],
        liftHistories: {
          'Squat': [
            (date: DateTime(2026, 3, 8), e1RmKg: 110.0),
            (date: DateTime(2026, 3, 14), e1RmKg: 115.0),
          ],
        },
        activeOrDismissedAlertLifts: const {},
        checkDate: checkDate,
      );
      expect(workingWell.calorieAdjustmentDelta, 0.0);

      final droppingTooFast = FeedbackLoopController.evaluateWeeklyCheck(
        goal: recompGoal,
        predictedWeeklyWeightChangeKg: -0.2,
        weightEntries: [
          WeightEntry(date: checkDate.subtract(const Duration(days: 7)), weightKg: 78.0),
          WeightEntry(date: checkDate, weightKg: 76.9),
        ],
        liftHistories: const {},
        activeOrDismissedAlertLifts: const {},
        checkDate: checkDate,
      );
      expect(droppingTooFast.calorieAdjustmentDelta, closeTo(150.0, 0.01));
    });

    test('Flat/declining lift e1RM raises PlateauAlert without auto-adjusting', () {
      final checkDate = DateTime(2026, 3, 15);
      final res = FeedbackLoopController.evaluateWeeklyCheck(
        goal: cutGoal,
        predictedWeeklyWeightChangeKg: -0.5,
        weightEntries: const [],
        liftHistories: {
          'Barbell Flat Bench Press': [
            (date: DateTime(2026, 3, 1), e1RmKg: 100.0),
            (date: DateTime(2026, 3, 6), e1RmKg: 100.0),
            (date: DateTime(2026, 3, 12), e1RmKg: 97.5),
          ],
        },
        activeOrDismissedAlertLifts: const {},
        checkDate: checkDate,
      );
      expect(res.plateauAlertsToRaise.length, 1);
      expect(
        res.plateauAlertsToRaise.first.status,
        PlateauAlertStatus.pendingConfirmation,
      );
    });
  });
}
