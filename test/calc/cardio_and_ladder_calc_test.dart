import 'package:flutter_test/flutter_test.dart';

import 'package:fitx/data/seed/exercise_catalog.dart';
import 'package:fitx/domain/calc/adaptive_scheduler.dart';
import 'package:fitx/domain/calc/bodyweight_ladder.dart';
import 'package:fitx/domain/calc/cardio_calc.dart';
import 'package:fitx/domain/calc/feedback_loop_controller.dart';
import 'package:fitx/domain/calc/volume_calc.dart';
import 'package:fitx/domain/models/entities.dart';
import 'package:fitx/domain/models/enums.dart';

void main() {
  group('BodyweightLadderCalc (Section 3)', () {
    test('Push ladder advances only after 2 consecutive 20+ rep sessions', () {
      final standardPushUp = ExerciseCatalog.findById('chest_15')!;
      final now = DateTime(2026, 4, 1);

      final oneSessionOnly = [
        SessionLog(
          id: 's1',
          date: now.subtract(const Duration(days: 3)),
          exercises: const [
            SessionExerciseLog(
              exerciseId: 'chest_15',
              sets: [LoggedSetData(reps: 22, weightKg: 0)],
            ),
          ],
        ),
      ];
      final evalOne = BodyweightLadderCalc.evaluateProgression(
        exercise: standardPushUp,
        sessionHistory: oneSessionOnly,
        equipmentContext: EquipmentContext.home,
        hasPullUpBar: false,
      )!;
      expect(evalOne.readyToAdvance, isFalse);

      final twoSessions = [
        ...oneSessionOnly,
        SessionLog(
          id: 's2',
          date: now.subtract(const Duration(days: 1)),
          exercises: const [
            SessionExerciseLog(
              exerciseId: 'chest_15',
              sets: [LoggedSetData(reps: 20, weightKg: 0)],
            ),
          ],
        ),
      ];
      final evalTwo = BodyweightLadderCalc.evaluateProgression(
        exercise: standardPushUp,
        sessionHistory: twoSessions,
        equipmentContext: EquipmentContext.home,
        hasPullUpBar: false,
      )!;
      expect(evalTwo.readyToAdvance, isTrue);
      expect(evalTwo.nextExercise?.id, equals('tri_17')); // Diamond Push-Up
    });

    test('Pull ladder advances sooner at 12+ reps x 2 sessions', () {
      final negPullUp = ExerciseCatalog.findById('back_22')!;
      final now = DateTime(2026, 4, 1);
      final sessions = [
        SessionLog(
          id: 's1',
          date: now.subtract(const Duration(days: 4)),
          exercises: const [
            SessionExerciseLog(
              exerciseId: 'back_22',
              sets: [LoggedSetData(reps: 12, weightKg: 0)],
            ),
          ],
        ),
        SessionLog(
          id: 's2',
          date: now.subtract(const Duration(days: 1)),
          exercises: const [
            SessionExerciseLog(
              exerciseId: 'back_22',
              sets: [LoggedSetData(reps: 13, weightKg: 0)],
            ),
          ],
        ),
      ];
      final eval = BodyweightLadderCalc.evaluateProgression(
        exercise: negPullUp,
        sessionHistory: sessions,
        equipmentContext: EquipmentContext.home,
        hasPullUpBar: true,
      )!;
      expect(eval.repCeiling, equals(12));
      expect(eval.readyToAdvance, isTrue);
      expect(eval.nextExercise?.id, equals('back_23'));
    });

    test('Core ladder blocks bar tier when Home hasPullUpBar is false', () {
      final lyingLegRaise = ExerciseCatalog.findById('abs_21')!;
      final now = DateTime(2026, 4, 1);
      final sessions = [
        SessionLog(
          id: 'c1',
          date: now.subtract(const Duration(days: 4)),
          exercises: const [
            SessionExerciseLog(
              exerciseId: 'abs_21',
              sets: [LoggedSetData(reps: 21, weightKg: 0)],
            ),
          ],
        ),
        SessionLog(
          id: 'c2',
          date: now.subtract(const Duration(days: 1)),
          exercises: const [
            SessionExerciseLog(
              exerciseId: 'abs_21',
              sets: [LoggedSetData(reps: 20, weightKg: 0)],
            ),
          ],
        ),
      ];
      final evalNoBar = BodyweightLadderCalc.evaluateProgression(
        exercise: lyingLegRaise,
        sessionHistory: sessions,
        equipmentContext: EquipmentContext.home,
        hasPullUpBar: false,
      )!;
      expect(evalNoBar.readyToAdvance, isFalse);
      expect(evalNoBar.blockedReason, contains('pull-up bar'));
    });
  });

  group('CardioCalc & Conditioning Engine (Section 7 & 9)', () {
    test('MET calorie estimation follows MET * weightKg * durationHours', () {
      final kcal = CardioCalc.estimateCaloriesBurned(
        type: CardioActivityType.run, // 9.8 MET
        weightKg: 70.0,
        durationMinutes: 30.0,
      );
      expect(kcal, closeTo(9.8 * 70.0 * 0.5, 0.01));
    });

    test('GoalType stamina uses 0.7 maintenance sets and cut caps multipliers <= 1.0x', () {
      final staminaTargets = VolumeCalc.computeWeeklyVolumeTargets(
        experienceLevel: ExperienceLevel.advanced,
        bodyTypePreset: BodyTypePreset.vTaper,
        goalType: GoalType.stamina,
      );
      expect(
        staminaTargets.first.finalTarget,
        closeTo(10.0 * 0.7, 0.01),
      );

      final cutTargets = VolumeCalc.computeWeeklyVolumeTargets(
        experienceLevel: ExperienceLevel.advanced,
        bodyTypePreset: BodyTypePreset.bulk,
        goalType: GoalType.cut,
      );
      // Even Advanced + Bulk preset caps <= 1.0x on Cut -> 14.0 sets/wk
      expect(
        cutTargets.firstWhere((t) => t.muscleGroup == MuscleGroup.chest).finalTarget,
        closeTo(14.0, 0.01),
      );
    });

    test('Dual scheduler prioritizes cardio over resistance on cut/stamina', () {
      final now = DateTime(2026, 4, 10, 10);
      final weekStart = DateTime(2026, 4, 6);
      final ledgers = [
        MuscleLedger(
          muscleGroup: MuscleGroup.chest,
          weekStartDate: weekStart,
          completedSets: 0,
          targetSets: 14,
        ),
      ];
      final cardioLedger = CardioCalc.computeCardioLedger(
        goalType: GoalType.stamina,
        userStartDate: weekStart,
        sessions: const [],
        now: now,
      );

      final staminaRec = AdaptiveScheduler.suggestNextSession(
        ledgers: ledgers,
        recoveryHoursByMuscle: const {MuscleGroup.chest: 48},
        trainingDaysPerWeek: 4,
        now: now,
        goalType: GoalType.stamina,
        cardioLedger: cardioLedger,
      );
      expect(staminaRec.isCardioPrimary, isTrue);

      final bulkLedger = CardioCalc.computeCardioLedger(
        goalType: GoalType.bulk,
        userStartDate: weekStart,
        sessions: const [],
        now: now,
      );
      final bulkRec = AdaptiveScheduler.suggestNextSession(
        ledgers: ledgers,
        recoveryHoursByMuscle: const {MuscleGroup.chest: 48},
        trainingDaysPerWeek: 4,
        now: now,
        goalType: GoalType.bulk,
        cardioLedger: bulkLedger,
      );
      expect(bulkRec.isCardioPrimary, isFalse);
    });

    test('ACWR danger (>1.50) and single-session >10% spike guardrail fire properly', () {
      final now = DateTime(2026, 4, 28, 12);
      final sessions = <CardioSession>[
        // Chronic base (weeks -3 to -1): 2x 30 min jogs per week
        for (final daysAgo in [25, 22, 18, 15, 11, 8])
          CardioSession(
            id: 'base_$daysAgo',
            date: now.subtract(Duration(days: daysAgo)),
            type: CardioActivityType.jog,
            durationMinutes: 30,
            intensityZone: CardioIntensityZone.moderate,
            estimatedCaloriesBurned: 245,
          ),
        // Huge spike this week: 3x 60 min runs -> acute load >> 1.50x chronic
        for (final daysAgo in [4, 2, 1])
          CardioSession(
            id: 'spike_$daysAgo',
            date: now.subtract(Duration(days: daysAgo)),
            type: CardioActivityType.fastRun,
            durationMinutes: 60,
            distanceKm: 10.0,
            intensityZone: CardioIntensityZone.high,
            estimatedCaloriesBurned: 800,
          ),
      ];

      final ledger = CardioCalc.computeCardioLedger(
        goalType: GoalType.stamina,
        userStartDate: now.subtract(const Duration(days: 28)),
        sessions: sessions,
        now: now,
      );
      expect(ledger.acwr, greaterThan(1.50));
      expect(ledger.acwrZone, equals(AcwrZone.danger));

      final spike = CardioCalc.checkSingleSessionSpike(
        candidateDurationMinutes: 70, // >10% over max 60 min
        candidateDistanceKm: 12.0, // >10% over max 10.0 km
        history: sessions,
        asOf: now,
      );
      expect(spike.isSpike, isTrue);
      expect(spike.reason, contains('>10%'));
    });

    test('FeedbackLoopController Step 6 raises PlateauAlert on 3+ stagnant cardio sessions', () {
      final now = DateTime(2026, 4, 20);
      final staminaGoal = Goal(
        id: 'g_stam',
        userId: 'u1',
        goalType: GoalType.stamina,
        bodyTypePreset: BodyTypePreset.athletic,
        timelinePreference: TimelinePreference.sustainable,
        currentDailyCalories: 2500,
        createdDate: now.subtract(const Duration(days: 28)),
      );

      // 4 consecutive 5 km runs getting slightly slower: 25:00 -> 25:30 -> 26:00 -> 26:15
      final cardioSessions = [
        CardioSession(
          id: 'r1',
          date: now.subtract(const Duration(days: 12)),
          type: CardioActivityType.run,
          durationMinutes: 25.0,
          distanceKm: 5.0,
          intensityZone: CardioIntensityZone.high,
          estimatedCaloriesBurned: 300,
        ),
        CardioSession(
          id: 'r2',
          date: now.subtract(const Duration(days: 9)),
          type: CardioActivityType.run,
          durationMinutes: 25.5,
          distanceKm: 5.0,
          intensityZone: CardioIntensityZone.high,
          estimatedCaloriesBurned: 305,
        ),
        CardioSession(
          id: 'r3',
          date: now.subtract(const Duration(days: 5)),
          type: CardioActivityType.run,
          durationMinutes: 26.0,
          distanceKm: 5.0,
          intensityZone: CardioIntensityZone.high,
          estimatedCaloriesBurned: 310,
        ),
        CardioSession(
          id: 'r4',
          date: now.subtract(const Duration(days: 1)),
          type: CardioActivityType.run,
          durationMinutes: 26.25,
          distanceKm: 5.0,
          intensityZone: CardioIntensityZone.high,
          estimatedCaloriesBurned: 312,
        ),
      ];

      final res = FeedbackLoopController.evaluateWeeklyCheck(
        goal: staminaGoal,
        predictedWeeklyWeightChangeKg: 0.0,
        weightEntries: const [],
        liftHistories: const {},
        cardioSessions: cardioSessions,
        activeOrDismissedAlertLifts: const {},
        checkDate: now,
      );

      expect(res.plateauAlertsToRaise, isNotEmpty);
      expect(
        res.plateauAlertsToRaise.first.muscleGroupOrLift,
        startsWith('Cardio · '),
      );
      expect(
        res.plateauAlertsToRaise.first.notes,
        contains('recovery week'),
      );
    });
  });
}
