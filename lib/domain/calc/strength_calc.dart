import 'dart:math' as math;

import '../models/entities.dart';
import '../models/enums.dart';
import 'calc_constants.dart';

class OneRmEstimate {
  const OneRmEstimate({
    required this.estimated1RmKg,
    required this.formula,
    required this.isConservativeEstimate,
    required this.appliedDeadliftCorrection,
  });

  final double estimated1RmKg;
  final OneRmFormula formula;
  final bool isConservativeEstimate;
  final bool appliedDeadliftCorrection;
}

class OverloadRecommendation {
  const OverloadRecommendation({
    required this.headline,
    required this.detail,
    required this.suggestAddLoad,
    required this.suggestAddReps,
  });

  final String headline;
  final String detail;
  final bool suggestAddLoad;
  final bool suggestAddReps;
}

class PlateauEvaluationResult {
  const PlateauEvaluationResult({
    required this.plateauDetected,
    required this.overtrainingDetected,
    required this.reason,
    this.recommendedDeloadVolumeReductionRange,
    this.recommendedDeloadDays,
  });

  final bool plateauDetected;
  final bool overtrainingDetected;
  final String reason;
  final String? recommendedDeloadVolumeReductionRange;
  final String? recommendedDeloadDays;
}

class RollingWeightPoint {
  const RollingWeightPoint({
    required this.date,
    required this.rawWeightKg,
    required this.rolling7DayAvgKg,
  });

  final DateTime date;
  final double rawWeightKg;
  final double rolling7DayAvgKg;
}

/// Deterministic 1RM, weight trend, progressive overload, and plateau engine.
class StrengthCalc {
  StrengthCalc._();

  static double estimate1RmEpley(double weightKg, int reps) {
    if (weightKg <= 0 || reps <= 0) return 0.0;
    if (reps == 1) return weightKg;
    return weightKg * (1.0 + reps / 30.0);
  }

  static double estimate1RmBrzycki(double weightKg, int reps) {
    if (weightKg <= 0 || reps <= 0) return 0.0;
    if (reps == 1) return weightKg;
    final denominator = math.max(1, 37 - reps);
    return weightKg * (36.0 / denominator);
  }

  /// Estimates 1RM using Epley or Brzycki, applying the +10% deadlift
  /// validation correction and tagging deadlift estimates as conservative.
  static OneRmEstimate estimate1Rm({
    required double weightKg,
    required int reps,
    bool isDeadlift = false,
    OneRmFormula formula = OneRmFormula.epley,
  }) {
    final raw = formula == OneRmFormula.epley
        ? estimate1RmEpley(weightKg, reps)
        : estimate1RmBrzycki(weightKg, reps);
    final adjusted =
        isDeadlift ? raw * CalcConstants.deadlift1RmCorrectionFactor : raw;

    return OneRmEstimate(
      estimated1RmKg: adjusted,
      formula: formula,
      isConservativeEstimate: isDeadlift,
      appliedDeadliftCorrection: isDeadlift,
    );
  }

  static double bestSession1RmKg({
    required List<LoggedSetData> sets,
    bool isDeadlift = false,
    OneRmFormula formula = OneRmFormula.epley,
  }) {
    double best = 0.0;
    for (final s in sets) {
      final est = estimate1Rm(
        weightKg: s.weightKg,
        reps: s.reps,
        isDeadlift: isDeadlift,
        formula: formula,
      ).estimated1RmKg;
      if (est > best) best = est;
    }
    return best;
  }

  /// Computes 7-day rolling average weight for all entries in ascending date order.
  static List<RollingWeightPoint> computeRollingWeightSeries(
    List<WeightEntry> entries,
  ) {
    if (entries.isEmpty) return const [];
    final sorted = [...entries]..sort((a, b) => a.date.compareTo(b.date));
    final points = <RollingWeightPoint>[];

    for (var i = 0; i < sorted.length; i++) {
      final current = sorted[i];
      final currentDay =
          DateTime(current.date.year, current.date.month, current.date.day);
      final windowStart = currentDay.subtract(const Duration(days: 6));

      double sum = 0.0;
      int count = 0;
      for (var j = 0; j <= i; j++) {
        final d = sorted[j].date;
        final dDay = DateTime(d.year, d.month, d.day);
        if (!dDay.isBefore(windowStart) && !dDay.isAfter(currentDay)) {
          sum += sorted[j].weightKg;
          count++;
        }
      }

      points.add(
        RollingWeightPoint(
          date: current.date,
          rawWeightKg: current.weightKg,
          rolling7DayAvgKg: count > 0 ? sum / count : current.weightKg,
        ),
      );
    }
    return points;
  }

  /// Returns the 7-day rolling average weight ending at [asOfDate].
  static double? computeRolling7DayAverageWeight(
    List<WeightEntry> entries,
    DateTime asOfDate,
  ) {
    final endDay = DateTime(asOfDate.year, asOfDate.month, asOfDate.day);
    final startDay = endDay.subtract(const Duration(days: 6));
    double sum = 0.0;
    int count = 0;

    for (final entry in entries) {
      final d = DateTime(entry.date.year, entry.date.month, entry.date.day);
      if (!d.isBefore(startDay) && !d.isAfter(endDay)) {
        sum += entry.weightKg;
        count++;
      }
    }
    if (count == 0) return null;
    return sum / count;
  }

  /// Classifies e1RM against community bodyweight-multiple benchmarks
  /// (StrengthLevel crowd-sourced standards, explicitly non-scientific).
  static String classifyCommunityStrengthStandard({
    required String liftKey,
    required Sex sex,
    required double e1RmKg,
    required double bodyWeightKg,
  }) {
    if (bodyWeightKg <= 0 || e1RmKg <= 0) return 'Unrated';
    final table = CalcConstants.communityStrengthMultiples[liftKey];
    if (table == null) return 'Community benchmark unavailable';
    final cutoffs = table[sex]!;
    final ratio = e1RmKg / bodyWeightKg;

    if (ratio < cutoffs[0]) return 'Untrained (community)';
    if (ratio < cutoffs[1]) return 'Beginner (community)';
    if (ratio < cutoffs[2]) return 'Novice (community)';
    if (ratio < cutoffs[3]) return 'Intermediate (community)';
    if (ratio < cutoffs[4]) return 'Advanced (community)';
    return 'Elite (community)';
  }

  /// Progressive overload guidance per Section 7.
  static OverloadRecommendation evaluateProgressiveOverload({
    required ExperienceLevel experienceLevel,
    required MuscleGroup primaryMuscle,
    required List<double> recentSessionBestE1Rms,
    required bool hitTargetRepsAndSetsLastSession,
  }) {
    if (experienceLevel == ExperienceLevel.novice) {
      if (hitTargetRepsAndSetsLastSession) {
        final loadStep = primaryMuscle.isLowerBody
            ? '+5–10 lb (+2.5–4.5 kg)'
            : '+2.5–5 lb (+1.25–2.25 kg)';
        return OverloadRecommendation(
          headline: 'Linear Progression: Add Load ($loadStep)',
          detail:
              'Novice rule: target sets/reps were hit — add $loadStep next session.',
          suggestAddLoad: true,
          suggestAddReps: false,
        );
      }
      return const OverloadRecommendation(
        headline: 'Repeat Load & Complete Target Reps',
        detail:
            'Hold current load until all target sets and reps are completed cleanly.',
        suggestAddLoad: false,
        suggestAddReps: true,
      );
    }

    // Intermediate / Advanced: Double Progression on session-to-session stall
    final stalled = recentSessionBestE1Rms.length >= 2 &&
        recentSessionBestE1Rms.last <=
            recentSessionBestE1Rms[recentSessionBestE1Rms.length - 2];
    if (stalled || !hitTargetRepsAndSetsLastSession) {
      return const OverloadRecommendation(
        headline: 'Double Progression: Push Reps First (8 → 12)',
        detail:
            'Intermediate/Advanced rule: add reps at fixed load (e.g. 8→12), then increase load and reset reps.',
        suggestAddLoad: false,
        suggestAddReps: true,
      );
    }

    final loadStep = primaryMuscle.isLowerBody
        ? '+5–10 lb (+2.5–4.5 kg)'
        : '+2.5–5 lb (+1.25–2.25 kg)';
    return OverloadRecommendation(
      headline: 'Ready to Add Load ($loadStep) & Reset Reps',
      detail:
          'Top of rep range achieved with positive e1RM trend — add $loadStep and reset to lower rep bound.',
      suggestAddLoad: true,
      suggestAddReps: false,
    );
  }

  /// Evaluates lift history (oldest → newest) for plateau (Section 7/8)
  /// and overtraining (≥10% drop + persistent soreness/joint pain).
  static PlateauEvaluationResult evaluatePlateauAndOvertraining({
    required List<({DateTime date, double e1RmKg})> history,
    bool hasPersistentSorenessOrJointPain = false,
  }) {
    if (history.length < 2) {
      return const PlateauEvaluationResult(
        plateauDetected: false,
        overtrainingDetected: false,
        reason: 'Insufficient lift history for trend detection.',
      );
    }

    final sorted = [...history]..sort((a, b) => a.date.compareTo(b.date));
    final latest = sorted.last;
    final previous = sorted[sorted.length - 2];

    // Rolling peak over prior sessions (excluding latest)
    double priorPeak = 0.0;
    for (var i = 0; i < sorted.length - 1; i++) {
      if (sorted[i].e1RmKg > priorPeak) {
        priorPeak = sorted[i].e1RmKg;
      }
    }

    // Overtraining check: >=10% performance drop + persistent soreness/joint pain
    if (priorPeak > 0 && hasPersistentSorenessOrJointPain) {
      final dropRatio = (priorPeak - latest.e1RmKg) / priorPeak;
      if (dropRatio >= CalcConstants.overtrainingDropPercentThreshold) {
        return PlateauEvaluationResult(
          plateauDetected: false,
          overtrainingDetected: true,
          reason:
              'Overtraining warning: e1RM dropped ${(dropRatio * 100).toStringAsFixed(1)}% (≥10%) with persistent soreness/joint pain. Suggest immediate active deload or 2–5 days rest.',
          recommendedDeloadVolumeReductionRange: '60–90% (high fatigue)',
          recommendedDeloadDays: '2–5 days rest or 5–7 days active deload',
        );
      }
    }

    // Check consecutive non-improving sessions at tail
    int consecutiveNonImproving = 0;
    for (var i = sorted.length - 1; i >= 1; i--) {
      if (sorted[i].e1RmKg <= sorted[i - 1].e1RmKg + 0.25) {
        consecutiveNonImproving++;
      } else {
        break;
      }
    }

    // Check span of stagnation from peak
    int peakIdx = 0;
    for (var i = 1; i < sorted.length; i++) {
      if (sorted[i].e1RmKg > sorted[peakIdx].e1RmKg + 0.25) {
        peakIdx = i;
      }
    }
    final stagnationDays = latest.date.difference(sorted[peakIdx].date).inDays;

    // Trigger per Section 7 (3+ weeks stagnation) OR Section 8 (2+ flat/declining sessions)
    if (stagnationDays >= 21 && sorted.length - 1 - peakIdx >= 2) {
      return PlateauEvaluationResult(
        plateauDetected: true,
        overtrainingDetected: false,
        reason:
            'No e1RM improvement across ${(stagnationDays / 7.0).toStringAsFixed(1)} weeks. Active deload recommended (cut volume 25–45% low fatigue / 60–90% high fatigue for 5–7 days, or cut load ~10% / +1–3 RIR).',
        recommendedDeloadVolumeReductionRange: '25–45% (or 60–90% high fatigue)',
        recommendedDeloadDays: '5–7 days (active, never full rest)',
      );
    }

    if (consecutiveNonImproving >= CalcConstants.plateauSessionStagnationThreshold &&
        latest.e1RmKg <= previous.e1RmKg + 0.25) {
      return PlateauEvaluationResult(
        plateauDetected: true,
        overtrainingDetected: false,
        reason:
            'Tracked lift e1RM was flat or declining for $consecutiveNonImproving consecutive sessions. Confirmation required before applying a 5–7 day active deload.',
        recommendedDeloadVolumeReductionRange: '25–45% (low fatigue)',
        recommendedDeloadDays: '5–7 days (active, never full rest)',
      );
    }

    return const PlateauEvaluationResult(
      plateauDetected: false,
      overtrainingDetected: false,
      reason: 'Progression is on track.',
    );
  }
}
