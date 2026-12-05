import 'dart:math' as math;

import '../models/entities.dart';
import '../models/enums.dart';
import 'calc_constants.dart';

class MuscleReadinessItem {
  const MuscleReadinessItem({
    required this.ledger,
    required this.recoveryHoursRequired,
    required this.hoursSinceLastTrained,
    required this.isRecovered,
  });

  final MuscleLedger ledger;
  final int recoveryHoursRequired;
  final int? hoursSinceLastTrained;
  final bool isRecovered;

  double get deficitSets => ledger.remainingSets;
}

class NextSessionRecommendation {
  const NextSessionRecommendation({
    required this.suggestedMuscles,
    required this.volumeBehindMuscles,
    required this.recoveringMuscles,
    required this.recommendedSetsPerMuscle,
  });

  final List<MuscleReadinessItem> suggestedMuscles;
  final List<MuscleReadinessItem> volumeBehindMuscles;
  final List<MuscleReadinessItem> recoveringMuscles;
  final Map<MuscleGroup, int> recommendedSetsPerMuscle;
}

/// Deterministic rolling-ledger adaptive scheduler (Section 5).
/// Explicitly avoids fixed Monday-Sunday weekly calendars.
class AdaptiveScheduler {
  AdaptiveScheduler._();

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Computes the rolling 7-day window start anchored to [userStartDate]
  /// (never hard-reset on Monday).
  static DateTime rollingWeekStart({
    required DateTime userStartDate,
    required DateTime forDate,
  }) {
    final anchor = dateOnly(userStartDate);
    final target = dateOnly(forDate);
    final diffDays = target.difference(anchor).inDays;
    if (diffDays <= 0) return anchor;
    final weekIndex = diffDays ~/ 7;
    return anchor.add(Duration(days: weekIndex * 7));
  }

  /// Rolls over a [MuscleLedger] if the rolling 7-day period has advanced.
  /// Unfulfilled sets are NOT forgiven: they carry forward into [carriedForwardSets].
  static MuscleLedger rollOverLedgerIfNeeded({
    required MuscleLedger ledger,
    required DateTime userStartDate,
    required DateTime now,
  }) {
    final currentPeriodStart = rollingWeekStart(
      userStartDate: userStartDate,
      forDate: now,
    );
    final ledgerStart = dateOnly(ledger.weekStartDate);
    if (!currentPeriodStart.isAfter(ledgerStart)) {
      return ledger;
    }

    final daysElapsed = currentPeriodStart.difference(ledgerStart).inDays;
    final periodsElapsed = math.max(1, daysElapsed ~/ 7);

    final unfulfilledLastPeriod =
        math.max(0.0, ledger.effectiveTargetSets - ledger.totalLoggedSets);
    final extraMissedPeriodsSets = (periodsElapsed - 1) * ledger.targetSets;
    final newCarriedForward = unfulfilledLastPeriod + extraMissedPeriodsSets;

    return MuscleLedger(
      muscleGroup: ledger.muscleGroup,
      weekStartDate: currentPeriodStart,
      completedSets: 0.0,
      bonusSets: 0.0,
      targetSets: ledger.targetSets,
      carriedForwardSets: newCarriedForward,
      lastTrainedDate: ledger.lastTrainedDate,
    );
  }

  /// Suggests the next session's muscle groups:
  /// Furthest behind target (targetSets + carriedForward - completedSets - bonusSets,
  /// highest first) AND recovered (>= configured recovery hours since last trained).
  static NextSessionRecommendation suggestNextSession({
    required List<MuscleLedger> ledgers,
    required Map<MuscleGroup, int> recoveryHoursByMuscle,
    required int trainingDaysPerWeek,
    required DateTime now,
  }) {
    final items = ledgers.map((ledger) {
      final reqHours = recoveryHoursByMuscle[ledger.muscleGroup] ??
          CalcConstants.defaultRecoveryHours;
      final hoursSince = ledger.lastTrainedDate == null
          ? null
          : now.difference(ledger.lastTrainedDate!).inHours;
      final isRecovered =
          hoursSince == null || hoursSince >= reqHours;

      return MuscleReadinessItem(
        ledger: ledger,
        recoveryHoursRequired: reqHours,
        hoursSinceLastTrained: hoursSince,
        isRecovered: isRecovered,
      );
    }).toList();

    final behind = items.where((i) => i.deficitSets > 0.05).toList()
      ..sort((a, b) => b.deficitSets.compareTo(a.deficitSets));

    final recovering = behind.where((i) => !i.isRecovered).toList();

    final recoveredCandidates = items.where((i) => i.isRecovered).toList()
      ..sort((a, b) {
        final deficitCmp = b.deficitSets.compareTo(a.deficitSets);
        if (deficitCmp != 0) return deficitCmp;
        // Tie-break: longest time since last trained first
        final aHours = a.hoursSinceLastTrained ?? 99999;
        final bHours = b.hoursSinceLastTrained ?? 99999;
        return bHours.compareTo(aHours);
      });

    final behindRecovered =
        recoveredCandidates.where((i) => i.deficitSets > 0.05).toList();

    final maxGroups = trainingDaysPerWeek <= 3
        ? 4
        : (trainingDaysPerWeek == 4 ? 3 : 3);

    final selected = (behindRecovered.isNotEmpty
            ? behindRecovered
            : recoveredCandidates)
        .take(maxGroups)
        .toList();

    final recommendedSets = <MuscleGroup, int>{};
    for (final item in selected) {
      // Minimum 2 sessions/week target -> recommend half of remaining deficit (min 2, max 6)
      final remaining = item.deficitSets;
      final setsForSession = remaining <= 0
          ? 2
          : (remaining / 2.0).ceil().clamp(2, 6);
      recommendedSets[item.ledger.muscleGroup] = setsForSession;
    }

    return NextSessionRecommendation(
      suggestedMuscles: selected,
      volumeBehindMuscles: behind,
      recoveringMuscles: recovering,
      recommendedSetsPerMuscle: recommendedSets,
    );
  }

  /// Evaluates daily statuses for missed days up to yesterday without creating
  /// false misses on legitimate rest days within the user's [trainingDaysPerWeek] budget,
  /// while catching both missed training days and avoided muscle groups.
  static List<DailyMuscleStatus> evaluateMissingDailyStatuses({
    required DateTime userStartDate,
    required DateTime upToDayInclusive,
    required int trainingDaysPerWeek,
    required List<MuscleLedger> currentLedgers,
    required Map<MuscleGroup, int> recoveryHoursByMuscle,
    required List<SessionLog> sessions,
    required List<DailyMuscleStatus> existingStatuses,
  }) {
    final start = dateOnly(userStartDate);
    final end = dateOnly(upToDayInclusive);
    if (end.isBefore(start)) return const [];

    // Inspect at most the last 14 days up to yesterday
    final windowStart = end.subtract(const Duration(days: 13));
    final scanStart = windowStart.isAfter(start) ? windowStart : start;

    final existingKeys = <String>{
      for (final s in existingStatuses)
        '${dateOnly(s.date).toIso8601String()}_${s.muscleGroup.name}',
    };

    final sessionDays = <DateTime>{
      for (final s in sessions) dateOnly(s.date),
    };

    // Track last trained day per muscle across sessions
    final lastTrainedByMuscle = <MuscleGroup, DateTime>{};
    final sortedSessions = [...sessions]
      ..sort((a, b) => a.date.compareTo(b.date));

    final ledgerByMuscle = {
      for (final l in currentLedgers) l.muscleGroup: l,
    };

    final generated = <DailyMuscleStatus>[];
    final totalDays = end.difference(scanStart).inDays + 1;

    for (var offset = 0; offset < totalDays; offset++) {
      final day = scanStart.add(Duration(days: offset));

      // Advance known last trained dates up to this day
      for (final s in sortedSessions) {
        final sDay = dateOnly(s.date);
        if (!sDay.isAfter(day)) {
          // Recorded via session logging directly; still keep date lookup if needed
        }
      }

      final weekStart = rollingWeekStart(userStartDate: start, forDate: day);
      final dayInWeek = day.difference(weekStart).inDays; // 0..6
      final sessionsInWeekSoFar = sessionDays
          .where((d) => !d.isBefore(weekStart) && !d.isAfter(day))
          .length;
      final remainingDaysInWeek = 6 - dayInWeek;
      final hadSessionToday = sessionDays.contains(day);
      final missedScheduledDay = !hadSessionToday &&
          (sessionsInWeekSoFar + remainingDaysInWeek < trainingDaysPerWeek);

      // Find muscles due & overdue on this day
      for (final group in MuscleGroup.values) {
        final key = '${day.toIso8601String()}_${group.name}';
        if (existingKeys.contains(key)) continue;

        final ledger = ledgerByMuscle[group];
        if (ledger == null || ledger.remainingSets <= 0.05) continue;

        final reqHours =
            recoveryHoursByMuscle[group] ?? CalcConstants.defaultRecoveryHours;
        final lastTrained = ledger.lastTrainedDate ?? lastTrainedByMuscle[group];
        final hoursSince = lastTrained == null
            ? (day.difference(start).inHours + reqHours)
            : day.difference(dateOnly(lastTrained)).inHours;

        final overdueAvoidanceHours = math.max(reqHours * 2, 96);
        final isAvoided = hoursSince >= overdueAvoidanceHours;

        // Mark missed if user missed a required workout day (for top-behind recovered groups)
        // OR if this specific muscle group is overdue beyond 2x recovery / 96h
        if (isAvoided || (missedScheduledDay && hoursSince >= reqHours)) {
          final scheduledSets =
              (ledger.targetSets / CalcConstants.minWeeklyFrequencyPerMuscle)
                  .ceilToDouble();
          generated.add(
            DailyMuscleStatus(
              date: day,
              muscleGroup: group,
              status: DailyMuscleStatusType.missed,
              setsLogged: 0.0,
              setsScheduled: scheduledSets,
            ),
          );
          existingKeys.add(key);
        }
      }
    }

    return generated;
  }

  /// Computes behavioral skip-frequency alerts per Section 5 item 6:
  /// - 3+ misses in last 7 days -> warning
  /// - >50% miss rate over rolling 14-day window -> escalated
  static List<SkipAlert> computeSkipAlerts({
    required List<DailyMuscleStatus> statuses,
    required DateTime asOf,
  }) {
    final endDay = dateOnly(asOf);
    final start7d = endDay.subtract(const Duration(days: 6));
    final start14d = endDay.subtract(const Duration(days: 13));

    final alerts = <SkipAlert>[];

    for (final group in MuscleGroup.values) {
      final groupStatuses = statuses
          .where((s) => s.muscleGroup == group)
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      final window7d = groupStatuses.where((s) {
        final d = dateOnly(s.date);
        return !d.isBefore(start7d) && !d.isAfter(endDay);
      }).toList();

      final window14d = groupStatuses.where((s) {
        final d = dateOnly(s.date);
        return !d.isBefore(start14d) && !d.isAfter(endDay);
      }).toList();

      final misses7d = window7d
          .where((s) => s.status == DailyMuscleStatusType.missed)
          .length;
      final misses14d = window14d
          .where((s) => s.status == DailyMuscleStatusType.missed)
          .length;
      final missRate14d =
          window14d.isEmpty ? 0.0 : misses14d / window14d.length;

      int consecutive = 0;
      for (var i = groupStatuses.length - 1; i >= 0; i--) {
        if (groupStatuses[i].status == DailyMuscleStatusType.missed) {
          consecutive++;
        } else {
          break;
        }
      }

      final isEscalated = window14d.length >= 4 &&
          missRate14d > CalcConstants.skipEscalatedRateThreshold14Days;
      final isWarning = misses7d >= CalcConstants.skipWarningThreshold7Days;

      if (isEscalated || isWarning) {
        alerts.add(
          SkipAlert(
            id: 'skip_${group.name}_${endDay.toIso8601String()}',
            muscleGroup: group,
            consecutiveMisses: consecutive,
            triggeredDate: endDay,
            severity: isEscalated
                ? SkipAlertSeverity.escalated
                : SkipAlertSeverity.warning,
            missesLast7Days: misses7d,
            missRateLast14Days: missRate14d,
          ),
        );
      }
    }

    return alerts;
  }
}
