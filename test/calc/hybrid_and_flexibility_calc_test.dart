import 'package:flutter_test/flutter_test.dart';

import 'package:fitx/domain/calc/adaptive_scheduler.dart';
import 'package:fitx/domain/calc/calc_constants.dart';
import 'package:fitx/domain/calc/cardio_calc.dart';
import 'package:fitx/domain/calc/feedback_loop_controller.dart';
import 'package:fitx/domain/calc/flexibility_calc.dart';
import 'package:fitx/domain/calc/plan_calc.dart';
import 'package:fitx/domain/calc/volume_calc.dart';
import 'package:fitx/domain/models/entities.dart';
import 'package:fitx/domain/models/enums.dart';

void main() {
  group('Hybrid Goal & Flexibility Engine', () {
    final start = DateTime(2026, 3, 1);

    test('Hybrid preserves Section 6 full volume multipliers and 12-wk 4-6 wk deload cadence',
        () {
      final targets = VolumeCalc.computeWeeklyVolumeTargets(
        experienceLevel: ExperienceLevel.intermediate,
        bodyTypePreset: BodyTypePreset.vTaper,
        goalType: GoalType.hybrid,
      );
      final shoulders =
          targets.firstWhere((t) => t.muscleGroup == MuscleGroup.shoulders);
      final legs = targets.firstWhere((t) => t.muscleGroup == MuscleGroup.quads);
      expect(shoulders.finalTarget, closeTo(18.2, 0.01));
      expect(legs.finalTarget, closeTo(11.9, 0.01));

      final profile = UserProfile(
        id: 'u1',
        heightCm: 178,
        weightKg: 78,
        age: 28,
        sex: Sex.male,
        activityLevel: ActivityLevel.moderate,
        experienceLevel: ExperienceLevel.intermediate,
        trainingDaysPerWeek: 5,
        equipmentContext: EquipmentContext.gym,
        unitPreference: UnitPreference.metric,
        startDate: start,
      );
      final goal = Goal(
        id: 'g1',
        userId: 'u1',
        goalType: GoalType.hybrid,
        bodyTypePreset: BodyTypePreset.vTaper,
        timelinePreference: TimelinePreference.sustainable,
        dietType: DietType.balanced,
        currentDailyCalories: 2600,
        createdDate: start,
      );

      final plan = PlanCalc.computePlan(profile: profile, goal: goal);
      expect(plan.projectedWeeks, equals(12));
      expect(plan.conditioningProfile.weeklyTargetSessions, equals(3));
      expect(plan.checkpoints.where((c) => c.isDeload).map((c) => c.weekNumber),
          containsAll([5, 10]));
    });

    test('Hybrid cardio cap <=3/wk, modality preference, and lower-body staggering rules hold',
        () {
      final now = DateTime(2026, 3, 4);
      final cardio3 = [
        CardioSession(
          id: 'c1',
          date: DateTime(2026, 3, 1),
          type: CardioActivityType.cycling,
          durationMinutes: 55,
          intensityZone: CardioIntensityZone.low,
          estimatedCaloriesBurned: 450,
        ),
        CardioSession(
          id: 'c2',
          date: DateTime(2026, 3, 2),
          type: CardioActivityType.rowing,
          durationMinutes: 35,
          intensityZone: CardioIntensityZone.moderate,
          estimatedCaloriesBurned: 300,
        ),
        CardioSession(
          id: 'c3',
          date: now,
          type: CardioActivityType.cycling,
          durationMinutes: 25,
          intensityZone: CardioIntensityZone.high,
          estimatedCaloriesBurned: 260,
        ),
      ];

      final cardioLedger = CardioCalc.computeCardioLedger(
        goalType: GoalType.hybrid,
        userStartDate: start,
        sessions: cardio3,
        now: now,
      );

      final report = CardioCalc.evaluateHybridInterference(
        goalType: GoalType.hybrid,
        cardioLedger: cardioLedger,
        resistanceSessions: const [],
        cardioSessions: cardio3,
        ledgers: const [],
        now: now,
        loggingCardio: true,
        candidateCardioType: CardioActivityType.run,
        candidateCardioZone: CardioIntensityZone.high,
      );
      expect(report.cardioCapReached, isTrue);
      expect(report.runningMildInterferenceFlag, isTrue);
      expect(report.notes.length, greaterThanOrEqualTo(2));

      // Scheduler staggers heavy lower body away when hard cardio happened today
      final ledgers = [
        MuscleLedger(
          muscleGroup: MuscleGroup.quads,
          weekStartDate: start,
          completedSets: 0,
          targetSets: 14,
        ),
        MuscleLedger(
          muscleGroup: MuscleGroup.chest,
          weekStartDate: start,
          completedSets: 4,
          targetSets: 14,
        ),
        MuscleLedger(
          muscleGroup: MuscleGroup.back,
          weekStartDate: start,
          completedSets: 4,
          targetSets: 16,
        ),
      ];
      final rec = AdaptiveScheduler.suggestNextSession(
        ledgers: ledgers,
        recoveryHoursByMuscle: {for (final m in MuscleGroup.values) m: 48},
        trainingDaysPerWeek: 5,
        now: now,
        goalType: GoalType.hybrid,
        cardioLedger: cardioLedger,
        cardioSessions: cardio3,
      );
      expect(rec.suggestedMuscles.first.ledger.muscleGroup, isNot(MuscleGroup.quads));
    });

    test('FlexibilityCalc enforces 10 min/wk/muscle hard cap, passive preference & bodyweight rule',
        () {
      final now = DateTime(2026, 3, 3);
      expect(
        FlexibilityCalc.isFlexibilityRequired(
          goalType: GoalType.hybrid,
          equipmentContext: EquipmentContext.gym,
        ),
        isTrue,
      );
      expect(
        FlexibilityCalc.isFlexibilityRequired(
          goalType: GoalType.bulk,
          equipmentContext: EquipmentContext.home,
        ),
        isTrue,
      );
      expect(
        FlexibilityCalc.isFlexibilityRequired(
          goalType: GoalType.bulk,
          equipmentContext: EquipmentContext.gym,
        ),
        isFalse,
      );

      final logs = [
        FlexibilityLog(
          id: 'f1',
          date: DateTime(2026, 3, 1),
          muscleGroup: MuscleGroup.hamstrings,
          durationSeconds: 300,
          technique: FlexibilityTechnique.staticPassive,
        ),
        FlexibilityLog(
          id: 'f2',
          date: DateTime(2026, 3, 2),
          muscleGroup: MuscleGroup.hamstrings,
          durationSeconds: 300,
          technique: FlexibilityTechnique.staticPassive,
        ),
        FlexibilityLog(
          id: 'f3',
          date: DateTime(2026, 3, 2),
          muscleGroup: MuscleGroup.chest,
          durationSeconds: 480,
          technique: FlexibilityTechnique.staticPassive,
        ),
      ];

      final ledger = FlexibilityCalc.computeLedger(
        goalType: GoalType.hybrid,
        equipmentContext: EquipmentContext.home,
        userStartDate: start,
        logs: logs,
        now: now,
      );

      final hamItem = ledger.forMuscle(MuscleGroup.hamstrings);
      expect(hamItem.loggedSecondsThisWeek, equals(600));
      expect(hamItem.isCapReached, isTrue);
      expect(hamItem.isMinFrequencyMet, isTrue);
      expect(
        FlexibilityCalc.recommendSessionDurationSeconds(item: hamItem),
        equals(0),
      );

      final chestItem = ledger.forMuscle(MuscleGroup.chest);
      expect(chestItem.remainingAllowedSeconds, equals(120));
      expect(
        FlexibilityCalc.recommendSessionDurationSeconds(item: chestItem),
        equals(120),
      );

      final suggestions = FlexibilityCalc.buildPostWorkoutSuggestions(
        trainedMuscles: const [MuscleGroup.hamstrings, MuscleGroup.chest],
        ledger: ledger,
      );
      expect(suggestions.first.capReached, isTrue);
      expect(suggestions.first.recommendedSeconds, equals(0));
      expect(suggestions.last.recommendedSeconds, equals(120));
      expect(
        CalcConstants.flexibilityWeeklyCapSeconds,
        equals(600),
      );
    });

    test('FeedbackLoopController evaluates Hybrid weight drift without breaking concurrent goals',
        () {
      final goal = Goal(
        id: 'g1',
        userId: 'u1',
        goalType: GoalType.hybrid,
        bodyTypePreset: BodyTypePreset.vTaper,
        timelinePreference: TimelinePreference.sustainable,
        currentDailyCalories: 2600,
        createdDate: DateTime(2026, 3, 1),
      );

      final now = DateTime(2026, 3, 15);
      final weights = [
        WeightEntry(date: now.subtract(const Duration(days: 10)), weightKg: 78.0),
        WeightEntry(date: now.subtract(const Duration(days: 9)), weightKg: 78.0),
        WeightEntry(date: now.subtract(const Duration(days: 1)), weightKg: 77.9),
        WeightEntry(date: now, weightKg: 77.95),
      ];

      final res = FeedbackLoopController.evaluateWeeklyCheck(
        goal: goal,
        predictedWeeklyWeightChangeKg: 0.0,
        weightEntries: weights,
        liftHistories: const {},
        activeOrDismissedAlertLifts: const {},
        checkDate: now,
      );
      expect(res.calorieAdjustmentDelta, equals(0.0));
      expect(res.summary, contains('4–6 wks'));
    });
  });
}
