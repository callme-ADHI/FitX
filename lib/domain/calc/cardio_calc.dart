import 'dart:math' as math;

import '../../data/seed/exercise_catalog.dart';
import '../models/entities.dart';
import '../models/enums.dart';
import 'adaptive_scheduler.dart';
import 'calc_constants.dart';

enum AcwrZone {
  building('Baseline Building'),
  underloaded('Low (<0.80)'),
  sweetSpot('Sweet Spot (0.80–1.30)'),
  elevated('Elevated (1.30–1.50)'),
  danger('High Risk (>1.50)');

  const AcwrZone(this.label);
  final String label;
}

class GoalConditioningProfile {
  const GoalConditioningProfile({
    required this.goalType,
    required this.cardioPriority,
    required this.weeklyTargetSessions,
    required this.frequencyRangeLabel,
    required this.maxHighIntensityPerWeek,
    required this.allowHighIntensity,
    required this.isMaintainConvention,
    required this.guidanceNote,
  });

  final GoalType goalType;
  final GoalPriorityLevel cardioPriority;
  final int weeklyTargetSessions;
  final String frequencyRangeLabel;
  final int maxHighIntensityPerWeek;
  final bool allowHighIntensity;
  final bool isMaintainConvention;
  final String guidanceNote;
}

class CardioLedger {
  const CardioLedger({
    required this.profile,
    required this.weekStartDate,
    required this.completedSessionsThisWeek,
    required this.targetSessionsThisWeek,
    required this.lowOrModerateSessionsThisWeek,
    required this.highIntensitySessionsThisWeek,
    required this.minutesThisWeek,
    required this.caloriesBurnedThisWeek,
    required this.acute7DayLoad,
    required this.chronic28DayWeeklyAvgLoad,
    required this.acwr,
    required this.acwrZone,
    required this.trainedToday,
    this.lastSessionDate,
  });

  final GoalConditioningProfile profile;
  final DateTime weekStartDate;
  final int completedSessionsThisWeek;
  final int targetSessionsThisWeek;
  final int lowOrModerateSessionsThisWeek;
  final int highIntensitySessionsThisWeek;
  final double minutesThisWeek;
  final double caloriesBurnedThisWeek;
  final double acute7DayLoad;
  final double chronic28DayWeeklyAvgLoad;
  final double? acwr;
  final AcwrZone acwrZone;
  final bool trainedToday;
  final DateTime? lastSessionDate;

  int get remainingSessions =>
      math.max(0, targetSessionsThisWeek - completedSessionsThisWeek);
  double get completionPercent => targetSessionsThisWeek <= 0
      ? 1.0
      : (completedSessionsThisWeek / targetSessionsThisWeek).clamp(0.0, 1.0);
  bool get isDangerAcwr => acwrZone == AcwrZone.danger;
  bool get isHighRiskOrElevated =>
      acwrZone == AcwrZone.danger || acwrZone == AcwrZone.elevated;
}

class CardioSpikeCheck {
  const CardioSpikeCheck({
    required this.isSpike,
    this.reason,
  });

  final bool isSpike;
  final String? reason;
}

class HybridInterferenceReport {
  const HybridInterferenceReport({
    required this.isHybridGoal,
    required this.cardioCapReached,
    required this.hasStrengthToday,
    required this.hasLowerBodyStrengthToday,
    required this.hasCardioToday,
    required this.hasHardCardioToday,
    required this.runningMildInterferenceFlag,
    required this.lowerBodyStaggerConflict,
    required this.notes,
  });

  final bool isHybridGoal;
  final bool cardioCapReached;
  final bool hasStrengthToday;
  final bool hasLowerBodyStrengthToday;
  final bool hasCardioToday;
  final bool hasHardCardioToday;
  final bool runningMildInterferenceFlag;
  final bool lowerBodyStaggerConflict;
  final List<String> notes;

  bool get hasAnyWarning =>
      cardioCapReached ||
      lowerBodyStaggerConflict ||
      runningMildInterferenceFlag ||
      notes.isNotEmpty;
}

/// Pure deterministic Conditioning & Cardio Engine (Section 7 + Section 9 Step 6).
class CardioCalc {
  CardioCalc._();

  /// MET × weightKg × (durationMinutes / 60).
  static double estimateCaloriesBurned({
    required CardioActivityType type,
    required double weightKg,
    required double durationMinutes,
  }) {
    if (weightKg <= 0 || durationMinutes <= 0) return 0.0;
    return type.met * weightKg * (durationMinutes / 60.0);
  }

  /// Training impulse unit for ACWR (MET-minutes).
  static double sessionLoad(CardioSession session) =>
      session.type.met * session.durationMinutes;

  static GoalConditioningProfile conditioningProfileForGoal(GoalType goalType) {
    return switch (goalType) {
      GoalType.stamina => const GoalConditioningProfile(
          goalType: GoalType.stamina,
          cardioPriority: GoalPriorityLevel.highest,
          weeklyTargetSessions: 5,
          frequencyRangeLabel: '4–5/wk (80/20 Polarized)',
          maxHighIntensityPerWeek: 1,
          allowHighIntensity: true,
          isMaintainConvention: false,
          guidanceNote:
              '80% low/moderate Zone 2 + 20% high-intensity intervals; resistance scaled to 0.7× maintenance (2×/wk full body).',
        ),
      GoalType.cut => const GoalConditioningProfile(
          goalType: GoalType.cut,
          cardioPriority: GoalPriorityLevel.high,
          weeklyTargetSessions: 4,
          frequencyRangeLabel: '3–4/wk (Zone 2 Priority)',
          maxHighIntensityPerWeek: 1,
          allowHighIntensity: true,
          isMaintainConvention: false,
          guidanceNote:
              'Mostly Zone 2 cardio (low joint/recovery cost) + optional 1 high-intensity day; resistance multipliers capped at 1.0×.',
        ),
      GoalType.bulk => const GoalConditioningProfile(
          goalType: GoalType.bulk,
          cardioPriority: GoalPriorityLevel.low,
          weeklyTargetSessions: 1,
          frequencyRangeLabel: '1–2/wk (Low Intensity Cap)',
          maxHighIntensityPerWeek: 0,
          allowHighIntensity: false,
          isMaintainConvention: false,
          guidanceNote:
              'Low-intensity walks/easy jogs only — capped so conditioning never cuts into hypertrophy recovery.',
        ),
      GoalType.recomp => const GoalConditioningProfile(
          goalType: GoalType.recomp,
          cardioPriority: GoalPriorityLevel.moderate,
          weeklyTargetSessions: 2,
          frequencyRangeLabel: '2–3/wk (Mixed Z2 + Intervals)',
          maxHighIntensityPerWeek: 1,
          allowHighIntensity: true,
          isMaintainConvention: false,
          guidanceNote:
              'Mixed Zone 2 + occasional intervals paired with primary resistance volume.',
        ),
      GoalType.maintain => const GoalConditioningProfile(
          goalType: GoalType.maintain,
          cardioPriority: GoalPriorityLevel.moderate,
          weeklyTargetSessions: 3,
          frequencyRangeLabel: '2–3/wk (~150 min/wk)',
          maxHighIntensityPerWeek: 1,
          allowHighIntensity: true,
          isMaintainConvention: true,
          guidanceNote:
              'Industry Convention (general public-health guideline): ~150 min/wk moderate-intensity activity alongside resistance.',
        ),
      GoalType.hybrid => const GoalConditioningProfile(
          goalType: GoalType.hybrid,
          cardioPriority: GoalPriorityLevel.high,
          weeklyTargetSessions: CalcConstants.hybridMaxCardioSessionsPerWeek,
          frequencyRangeLabel: '≤3/wk (Cap: 1 Z2 Long · 1 Tempo · 1 HIIT)',
          maxHighIntensityPerWeek: 1,
          allowHighIntensity: true,
          isMaintainConvention: false,
          guidanceNote:
              'Capped at ≤3 cardio sessions/wk to minimize strength interference (Wilson 2012). Prefer cycling/rowing/swimming; do strength first & separate same-day sessions by 6–8h+ (min ≥20m). Stagger hard cardio away from leg days.',
        ),
    };
  }

  /// Evaluates evidence-backed Hybrid concurrent training rules
  /// (Wilson 2012, Huiberts 2023, Sabag et al., Gao & Yu 2023).
  static HybridInterferenceReport evaluateHybridInterference({
    required GoalType goalType,
    required CardioLedger? cardioLedger,
    required List<SessionLog> resistanceSessions,
    required List<CardioSession> cardioSessions,
    required List<MuscleLedger> ledgers,
    required DateTime now,
    bool loggingCardio = false,
    CardioActivityType? candidateCardioType,
    CardioIntensityZone? candidateCardioZone,
    Set<MuscleGroup> selectedResistanceMuscles = const {},
  }) {
    final isHybrid = goalType == GoalType.hybrid;
    final today = AdaptiveScheduler.dateOnly(now);

    final todaysResistance = resistanceSessions
        .where((s) => AdaptiveScheduler.dateOnly(s.date) == today)
        .toList();
    final hasStrengthToday = todaysResistance.isNotEmpty;

    var hasLowerBodyToday = false;
    for (final s in todaysResistance) {
      for (final exLog in s.exercises) {
        final ex = ExerciseCatalog.findById(exLog.exerciseId);
        if (ex != null &&
            (ex.primaryMuscle == MuscleGroup.quads ||
                ex.primaryMuscle == MuscleGroup.hamstrings ||
                ex.primaryMuscle == MuscleGroup.glutes)) {
          hasLowerBodyToday = true;
          break;
        }
      }
      if (hasLowerBodyToday) break;
    }
    if (!hasLowerBodyToday) {
      hasLowerBodyToday = ledgers.any(
        (l) =>
            (l.muscleGroup == MuscleGroup.quads ||
                l.muscleGroup == MuscleGroup.hamstrings ||
                l.muscleGroup == MuscleGroup.glutes) &&
            l.lastTrainedDate != null &&
            AdaptiveScheduler.dateOnly(l.lastTrainedDate!) == today,
      );
    }

    final todaysCardio = cardioSessions
        .where((s) => AdaptiveScheduler.dateOnly(s.date) == today)
        .toList();
    final hasCardioToday = todaysCardio.isNotEmpty;
    final hasHardCardioToday = todaysCardio.any(
      (s) => s.intensityZone != CardioIntensityZone.low,
    );

    final capReached = isHybrid &&
        (cardioLedger?.completedSessionsThisWeek ?? 0) >=
            CalcConstants.hybridMaxCardioSessionsPerWeek;

    final candidateIsRunning = candidateCardioType == CardioActivityType.run ||
        candidateCardioType == CardioActivityType.fastRun ||
        candidateCardioType == CardioActivityType.jog;
    final runningFlag = isHybrid && loggingCardio && candidateIsRunning;

    final candidateLowerSelected = selectedResistanceMuscles.any(
      (m) =>
          m == MuscleGroup.quads ||
          m == MuscleGroup.hamstrings ||
          m == MuscleGroup.glutes,
    );
    final candidateHardCardio = loggingCardio &&
        candidateCardioZone != null &&
        candidateCardioZone != CardioIntensityZone.low;

    final lowerStaggerConflict = isHybrid &&
        ((hasLowerBodyToday && candidateHardCardio) ||
            (hasHardCardioToday && candidateLowerSelected));

    final notes = <String>[];
    if (isHybrid) {
      if (capReached && loggingCardio) {
        notes.add(
          'Hybrid cardio cap reached (${CalcConstants.hybridMaxCardioSessionsPerWeek}/wk): exceeding 3 endurance sessions/week increases hypertrophy & strength interference (Wilson 2012).',
        );
      }
      if (loggingCardio && hasStrengthToday) {
        notes.add(
          'Strength already logged today — good sequence (strength first). Leave 6–8h+ separation (or ≥20 min gap in same session) before endurance work.',
        );
      } else if (!loggingCardio && hasCardioToday) {
        notes.add(
          'Cardio already logged today — for concurrent goals, strength BEFORE cardio in a day is preferred; leave 6–8h+ (or ≥20 min) between bouts.',
        );
      }
      if (lowerStaggerConflict) {
        notes.add(
          'Lower-body strength + hard cardio on the same day increases lower-body interference risk (Huiberts 2023). Stagger leg training and hard conditioning across separate days when possible.',
        );
      }
      if (runningFlag) {
        notes.add(
          'Soft preference: cycling, rowing, or swimming creates mildly less interference with strength/hypertrophy than running — running remains allowed.',
        );
      }
    }

    return HybridInterferenceReport(
      isHybridGoal: isHybrid,
      cardioCapReached: capReached,
      hasStrengthToday: hasStrengthToday,
      hasLowerBodyStrengthToday: hasLowerBodyToday,
      hasCardioToday: hasCardioToday,
      hasHardCardioToday: hasHardCardioToday,
      runningMildInterferenceFlag: runningFlag,
      lowerBodyStaggerConflict: lowerStaggerConflict,
      notes: notes,
    );
  }

  static CardioLedger computeCardioLedger({
    required GoalType goalType,
    required DateTime userStartDate,
    required List<CardioSession> sessions,
    required DateTime now,
  }) {
    final profile = conditioningProfileForGoal(goalType);
    final today = AdaptiveScheduler.dateOnly(now);
    final weekStart = AdaptiveScheduler.rollingWeekStart(
      userStartDate: userStartDate,
      forDate: now,
    );

    final thisWeekSessions = sessions.where((s) {
      final d = AdaptiveScheduler.dateOnly(s.date);
      return !d.isBefore(weekStart) && !d.isAfter(today);
    }).toList();

    var lowMod = 0;
    var high = 0;
    var minutes = 0.0;
    var kcal = 0.0;
    var trainedToday = false;
    DateTime? latestDate;

    for (final s in sessions) {
      if (latestDate == null || s.date.isAfter(latestDate)) {
        latestDate = s.date;
      }
      if (AdaptiveScheduler.dateOnly(s.date) == today) {
        trainedToday = true;
      }
    }

    for (final s in thisWeekSessions) {
      minutes += s.durationMinutes;
      kcal += s.estimatedCaloriesBurned;
      if (s.intensityZone == CardioIntensityZone.high) {
        high++;
      } else {
        lowMod++;
      }
    }

    // ACWR: 7-day acute load / 28-day chronic weekly average
    final acuteStart = today.subtract(const Duration(days: 6));
    final chronicStart = today.subtract(const Duration(days: 27));

    var acuteLoad = 0.0;
    var chronicTotalLoad = 0.0;
    for (final s in sessions) {
      final d = AdaptiveScheduler.dateOnly(s.date);
      if (d.isAfter(today)) continue;
      final load = sessionLoad(s);
      if (!d.isBefore(acuteStart)) acuteLoad += load;
      if (!d.isBefore(chronicStart)) chronicTotalLoad += load;
    }

    final chronicWeeklyAvg = chronicTotalLoad / 4.0;
    double? acwr;
    var acwrZone = AcwrZone.building;

    if (chronicWeeklyAvg > 0 && sessions.length >= 4) {
      acwr = acuteLoad / chronicWeeklyAvg;
      if (acwr > CalcConstants.acwrDangerThreshold) {
        acwrZone = AcwrZone.danger;
      } else if (acwr > CalcConstants.acwrSweetSpotMax) {
        acwrZone = AcwrZone.elevated;
      } else if (acwr >= CalcConstants.acwrSweetSpotMin) {
        acwrZone = AcwrZone.sweetSpot;
      } else {
        acwrZone = AcwrZone.underloaded;
      }
    }

    return CardioLedger(
      profile: profile,
      weekStartDate: weekStart,
      completedSessionsThisWeek: thisWeekSessions.length,
      targetSessionsThisWeek: profile.weeklyTargetSessions,
      lowOrModerateSessionsThisWeek: lowMod,
      highIntensitySessionsThisWeek: high,
      minutesThisWeek: minutes,
      caloriesBurnedThisWeek: kcal,
      acute7DayLoad: acuteLoad,
      chronic28DayWeeklyAvgLoad: chronicWeeklyAvg,
      acwr: acwr,
      acwrZone: acwrZone,
      trainedToday: trainedToday,
      lastSessionDate: latestDate,
    );
  }

  /// Flags (never blocks) any single session >10% longer or further than the
  /// longest/furthest session recorded in the trailing 30 days.
  static CardioSpikeCheck checkSingleSessionSpike({
    required double candidateDurationMinutes,
    double? candidateDistanceKm,
    required List<CardioSession> history,
    required DateTime asOf,
  }) {
    final today = AdaptiveScheduler.dateOnly(asOf);
    final windowStart = today.subtract(const Duration(days: 30));

    final trailing30 = history.where((s) {
      final d = AdaptiveScheduler.dateOnly(s.date);
      return !d.isBefore(windowStart) && !d.isAfter(today);
    }).toList();

    if (trailing30.isEmpty) {
      return const CardioSpikeCheck(isSpike: false);
    }

    final maxDuration =
        trailing30.map((s) => s.durationMinutes).reduce(math.max);
    final durationLimit =
        maxDuration * (1.0 + CalcConstants.singleSessionSpikeThresholdRatio);

    final reasons = <String>[];
    if (candidateDurationMinutes > durationLimit) {
      reasons.add(
        '${candidateDurationMinutes.round()} min is >10% longer than your 30-day max (${maxDuration.round()} min)',
      );
    }

    if (candidateDistanceKm != null && candidateDistanceKm > 0) {
      final distances = trailing30
          .where((s) => s.distanceKm != null && s.distanceKm! > 0)
          .map((s) => s.distanceKm!)
          .toList();
      if (distances.isNotEmpty) {
        final maxDist = distances.reduce(math.max);
        final distLimit =
            maxDist * (1.0 + CalcConstants.singleSessionSpikeThresholdRatio);
        if (candidateDistanceKm > distLimit) {
          reasons.add(
            '${candidateDistanceKm.toStringAsFixed(1)} km is >10% further than your 30-day max (${maxDist.toStringAsFixed(1)} km)',
          );
        }
      }
    }

    if (reasons.isEmpty) {
      return const CardioSpikeCheck(isSpike: false);
    }
    return CardioSpikeCheck(
      isSpike: true,
      reason:
          'Single-session spike guardrail: ${reasons.join(' & ')}. Elevated overuse risk — consider trimming or pacing.',
    );
  }

  /// Section 9 Step 6: Detects cardio pace/duration stagnation across 3–4
  /// consecutive sessions of the same activity type and raises a PlateauAlert
  /// recommending a lower-volume recovery week.
  static List<PlateauAlert> evaluateCardioPlateaus({
    required List<CardioSession> sessions,
    required Set<String> activeOrDismissedAlertKeys,
    required DateTime checkDate,
  }) {
    final currentDay = AdaptiveScheduler.dateOnly(checkDate);
    final byType = <CardioActivityType, List<CardioSession>>{};
    for (final s in sessions) {
      (byType[s.type] ??= []).add(s);
    }

    final alerts = <PlateauAlert>[];
    for (final entry in byType.entries) {
      final type = entry.key;
      final label = 'Cardio · ${type.label}';
      if (activeOrDismissedAlertKeys.contains(label)) continue;

      final sorted = [...entry.value]..sort((a, b) => a.date.compareTo(b.date));
      if (sorted.length < CalcConstants.cardioPlateauSessionCount) continue;

      final window = sorted.sublist(
        math.max(0, sorted.length - 4),
      );
      final withPace = window
          .where((s) => s.paceMinPerKm != null)
          .toList();

      bool plateaued = false;
      String reason = '';

      if (withPace.length >= CalcConstants.cardioPlateauSessionCount) {
        final paces = withPace.map((s) => s.paceMinPerKm!).toList();
        var worseningOrFlat = true;
        for (var i = 1; i < paces.length; i++) {
          // Lower pace (min/km) is faster; meaningful improvement >= 0.05 min/km faster
          if (paces[i] < paces[i - 1] - 0.05) {
            worseningOrFlat = false;
            break;
          }
        }
        if (worseningOrFlat) {
          plateaued = true;
          reason =
              'Pace on ${type.label} (${paces.first.toStringAsFixed(2)} → ${paces.last.toStringAsFixed(2)} min/km) remained flat or slower across ${paces.length} consecutive sessions — schedule a lower-volume Zone 2 recovery week.';
        }
      } else {
        final durations = window.map((s) => s.durationMinutes).toList();
        var decliningOrFlat = true;
        for (var i = 1; i < durations.length; i++) {
          if (durations[i] > durations[i - 1] + 0.5) {
            decliningOrFlat = false;
            break;
          }
        }
        if (decliningOrFlat) {
          plateaued = true;
          reason =
              'Work duration on ${type.label} (${durations.first.round()} → ${durations.last.round()} min) remained flat or declined across ${durations.length} consecutive sessions — take a lower-volume recovery week.';
        }
      }

      if (plateaued) {
        alerts.add(
          PlateauAlert(
            id: 'cardio_plateau_${type.name}_${currentDay.millisecondsSinceEpoch}',
            muscleGroupOrLift: label,
            triggeredDate: currentDay,
            status: PlateauAlertStatus.pendingConfirmation,
            isOvertraining: false,
            notes: reason,
          ),
        );
      }
    }

    return alerts;
  }
}
