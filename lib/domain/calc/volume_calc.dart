import 'dart:math' as math;

import '../models/entities.dart';
import '../models/enums.dart';
import 'calc_constants.dart';

/// Pure volume target, bonus-set credit, and consistency calculations.
class VolumeCalc {
  VolumeCalc._();

  /// Computes weekly hard-set targets per muscle group:
  /// finalTarget = min(22, baseTarget * bodyTypeMultiplier * experienceMultiplier),
  /// scaled down for `stamina` (0.7 maintenance full-body) and capped at 1.0x on `cut`.
  /// Note: `hybrid` preserves the full Section 6 multiplier table (no volume suppression).
  static List<WeeklyVolumeTarget> computeWeeklyVolumeTargets({
    required ExperienceLevel experienceLevel,
    required BodyTypePreset bodyTypePreset,
    GoalType? goalType,
  }) {
    final rawExpMult = CalcConstants.experienceVolumeMultipliers[experienceLevel]!;
    final bodyTable = CalcConstants.bodyTypeVolumeMultipliers[bodyTypePreset]!;

    return MuscleGroup.values.map((group) {
      final rawBodyMult = bodyTable[group] ?? 1.0;

      if (goalType == GoalType.stamina) {
        return WeeklyVolumeTarget(
          muscleGroup: group,
          baseTargetSets: CalcConstants.minResearchWeeklySets,
          bodyTypeMultiplier: 1.0,
          experienceMultiplier: CalcConstants.staminaResistanceMultiplierOverride,
          hardCapSets: CalcConstants.hardCapWeeklySets,
        );
      }

      if (goalType == GoalType.cut) {
        return WeeklyVolumeTarget(
          muscleGroup: group,
          baseTargetSets: CalcConstants.baseWeeklySetsMidpoint,
          bodyTypeMultiplier:
              math.min(CalcConstants.cutResistanceMultiplierCap, rawBodyMult),
          experienceMultiplier:
              math.min(CalcConstants.cutResistanceMultiplierCap, rawExpMult),
          hardCapSets: CalcConstants.hardCapWeeklySets,
        );
      }

      return WeeklyVolumeTarget(
        muscleGroup: group,
        baseTargetSets: CalcConstants.baseWeeklySetsMidpoint,
        bodyTypeMultiplier: rawBodyMult,
        experienceMultiplier: rawExpMult,
        hardCapSets: CalcConstants.hardCapWeeklySets,
      );
    }).toList();
  }

  /// Calculates bonus set credit for extra ad-hoc activities (Section 7).
  /// Uses named config constants (repsPerBonusSet = 18, within 15-20 range).
  static double computeBonusSetCredit({
    required ExtraActivityType activityType,
    required double quantity,
  }) {
    if (quantity <= 0) return 0.0;
    return switch (activityType) {
      ExtraActivityType.repsOnly =>
        (quantity / CalcConstants.repsPerBonusSet).floorToDouble(),
      ExtraActivityType.duration =>
        (quantity / CalcConstants.durationMinutesPerBonusSet).floorToDouble(),
      ExtraActivityType.distance =>
        (quantity / CalcConstants.distanceKmPerBonusSet).floorToDouble(),
    };
  }

  /// Auto-suggests the primary muscle group tag from an ad-hoc activity description.
  static MuscleGroup suggestMuscleGroupFromActivity(String description) {
    final text = description.toLowerCase();
    if (text.contains('push') ||
        text.contains('dip') ||
        text.contains('bench') ||
        text.contains('fly')) {
      return MuscleGroup.chest;
    }
    if (text.contains('pull') ||
        text.contains('chin') ||
        text.contains('row') ||
        text.contains('lat')) {
      return MuscleGroup.back;
    }
    if (text.contains('handstand') ||
        text.contains('pike') ||
        text.contains('ohp') ||
        text.contains('shoulder') ||
        text.contains('lateral')) {
      return MuscleGroup.shoulders;
    }
    if (text.contains('curl')) {
      return MuscleGroup.biceps;
    }
    if (text.contains('tricep') || text.contains('extension')) {
      return MuscleGroup.triceps;
    }
    if (text.contains('squat') ||
        text.contains('lunge') ||
        text.contains('run') ||
        text.contains('sprint') ||
        text.contains('cycle') ||
        text.contains('bike') ||
        text.contains('step')) {
      return MuscleGroup.quads;
    }
    if (text.contains('rdl') ||
        text.contains('hinge') ||
        text.contains('hamstring') ||
        text.contains('kettlebell swing')) {
      return MuscleGroup.hamstrings;
    }
    if (text.contains('glute') ||
        text.contains('bridge') ||
        text.contains('hip')) {
      return MuscleGroup.glutes;
    }
    if (text.contains('calf') ||
        text.contains('jump rope') ||
        text.contains('skipping')) {
      return MuscleGroup.calves;
    }
    if (text.contains('plank') ||
        text.contains('crunch') ||
        text.contains('sit-up') ||
        text.contains('situp') ||
        text.contains('ab') ||
        text.contains('core') ||
        text.contains('leg raise')) {
      return MuscleGroup.abs;
    }
    if (text.contains('hang') ||
        text.contains('grip') ||
        text.contains('wrist') ||
        text.contains('farmer')) {
      return MuscleGroup.forearms;
    }
    if (text.contains('shrug') || text.contains('trap')) {
      return MuscleGroup.traps;
    }
    return MuscleGroup.chest;
  }

  /// Consistency score = sessionsCompleted / sessionsScheduled over rolling 30-day window.
  static double computeConsistencyScoreFromCounts({
    required int sessionsCompleted,
    required int sessionsScheduled,
  }) {
    if (sessionsScheduled <= 0) return 1.0;
    return (sessionsCompleted / sessionsScheduled).clamp(0.0, 1.0);
  }

  /// Computes rolling 30-day consistency score from daily muscle statuses.
  static double computeConsistencyScore(
    List<DailyMuscleStatus> statuses, {
    required DateTime asOf,
    int windowDays = CalcConstants.consistencyWindowDays,
  }) {
    final endDay = DateTime(asOf.year, asOf.month, asOf.day);
    final startDay = endDay.subtract(Duration(days: windowDays - 1));

    final dayStatusMap = <DateTime, Set<DailyMuscleStatusType>>{};
    for (final s in statuses) {
      final day = DateTime(s.date.year, s.date.month, s.date.day);
      if (!day.isBefore(startDay) && !day.isAfter(endDay)) {
        dayStatusMap
            .putIfAbsent(day, () => <DailyMuscleStatusType>{})
            .add(s.status);
      }
    }

    if (dayStatusMap.isEmpty) return 1.0;

    int completed = 0;
    int scheduled = 0;
    for (final entry in dayStatusMap.entries) {
      final types = entry.value;
      final hadTraining = types.contains(DailyMuscleStatusType.trained) ||
          types.contains(DailyMuscleStatusType.partial);
      final hadMiss = types.contains(DailyMuscleStatusType.missed);
      if (hadTraining) {
        completed++;
        scheduled++;
      } else if (hadMiss) {
        scheduled++;
      }
    }

    return computeConsistencyScoreFromCounts(
      sessionsCompleted: completed,
      sessionsScheduled: scheduled,
    );
  }
}
