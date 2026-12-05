import 'package:flutter_test/flutter_test.dart';
import 'package:fitx/domain/calc/strength_calc.dart';
import 'package:fitx/domain/models/entities.dart';
import 'package:fitx/domain/models/enums.dart';

void main() {
  group('StrengthCalc', () {
    test('Epley and Brzycki 1RM formulas compute exact values', () {
      // Epley: 100 * (1 + 6/30) = 120
      expect(StrengthCalc.estimate1RmEpley(100, 6), closeTo(120.0, 0.01));
      expect(StrengthCalc.estimate1RmEpley(100, 1), closeTo(100.0, 0.01));

      // Brzycki: 100 * 36 / (37 - 7) = 120
      expect(StrengthCalc.estimate1RmBrzycki(100, 7), closeTo(120.0, 0.01));
    });

    test('Deadlift 1RM applies +10% validation correction & conservative label', () {
      final est = StrengthCalc.estimate1Rm(
        weightKg: 150,
        reps: 5,
        isDeadlift: true,
        formula: OneRmFormula.epley,
      );
      // Raw Epley: 150 * (1 + 5/30) = 175.0 -> +10% = 192.5
      expect(est.estimated1RmKg, closeTo(192.5, 0.01));
      expect(est.appliedDeadliftCorrection, isTrue);
      expect(est.isConservativeEstimate, isTrue);

      final benchEst = StrengthCalc.estimate1Rm(
        weightKg: 100,
        reps: 5,
        isDeadlift: false,
      );
      expect(benchEst.appliedDeadliftCorrection, isFalse);
      expect(benchEst.isConservativeEstimate, isFalse);
    });

    test('7-day rolling weight average computes accurate window mean', () {
      final base = DateTime(2026, 3, 1);
      final entries = [
        WeightEntry(date: base, weightKg: 80.0),
        WeightEntry(date: base.add(const Duration(days: 2)), weightKg: 79.4),
        WeightEntry(date: base.add(const Duration(days: 5)), weightKg: 79.1),
        WeightEntry(date: base.add(const Duration(days: 9)), weightKg: 78.5),
      ];

      final avgDay6 = StrengthCalc.computeRolling7DayAverageWeight(
        entries,
        base.add(const Duration(days: 6)),
      );
      expect(avgDay6, closeTo((80.0 + 79.4 + 79.1) / 3.0, 0.001));

      // On day 9, window is [day 3, day 9], so day 0 & day 2 drop out
      final avgDay9 = StrengthCalc.computeRolling7DayAverageWeight(
        entries,
        base.add(const Duration(days: 9)),
      );
      expect(avgDay9, closeTo((79.1 + 78.5) / 2.0, 0.001));
    });

    test('Novice adds load; intermediate/advanced uses Double Progression on stall', () {
      final novice = StrengthCalc.evaluateProgressiveOverload(
        experienceLevel: ExperienceLevel.novice,
        primaryMuscle: MuscleGroup.quads,
        recentSessionBestE1Rms: const [100, 105],
        hitTargetRepsAndSetsLastSession: true,
      );
      expect(novice.suggestAddLoad, isTrue);
      expect(novice.headline, contains('5–10 lb'));

      final interStall = StrengthCalc.evaluateProgressiveOverload(
        experienceLevel: ExperienceLevel.intermediate,
        primaryMuscle: MuscleGroup.chest,
        recentSessionBestE1Rms: const [100, 100],
        hitTargetRepsAndSetsLastSession: true,
      );
      expect(interStall.suggestAddReps, isTrue);
      expect(interStall.headline, contains('Double Progression'));
    });

    test('Detects plateau (3+ weeks / 2+ flat sessions) & separate overtraining flag', () {
      final start = DateTime(2026, 1, 1);
      final plateauHistory = [
        (date: start, e1RmKg: 110.0),
        (date: start.add(const Duration(days: 10)), e1RmKg: 110.0),
        (date: start.add(const Duration(days: 22)), e1RmKg: 109.5),
      ];
      final plateauEval = StrengthCalc.evaluatePlateauAndOvertraining(
        history: plateauHistory,
      );
      expect(plateauEval.plateauDetected, isTrue);
      expect(plateauEval.overtrainingDetected, isFalse);
      expect(plateauEval.recommendedDeloadDays, contains('active'));

      // >=10% drop + persistent soreness/joint pain -> Overtraining
      final overtrainingHistory = [
        (date: start, e1RmKg: 120.0),
        (date: start.add(const Duration(days: 7)), e1RmKg: 106.0),
      ];
      final otEval = StrengthCalc.evaluatePlateauAndOvertraining(
        history: overtrainingHistory,
        hasPersistentSorenessOrJointPain: true,
      );
      expect(otEval.overtrainingDetected, isTrue);
    });
  });
}
