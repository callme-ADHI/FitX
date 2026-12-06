import 'dart:math' as math;

import '../models/entities.dart';
import '../models/enums.dart';
import 'adaptive_scheduler.dart';
import 'calc_constants.dart';

class FlexibilityLedgerItem {
  const FlexibilityLedgerItem({
    required this.target,
    required this.loggedSecondsThisWeek,
    required this.sessionsThisWeek,
  });

  final FlexibilityTarget target;
  final int loggedSecondsThisWeek;
  final int sessionsThisWeek;

  int get weeklyCapSeconds => target.maxWeeklySeconds;

  int get remainingAllowedSeconds =>
      math.max(0, weeklyCapSeconds - loggedSecondsThisWeek);

  bool get isCapReached => remainingAllowedSeconds <= 0;

  bool get isMinFrequencyMet =>
      sessionsThisWeek >= target.minSessionsPerWeek &&
      loggedSecondsThisWeek >=
          target.minSessionsPerWeek * CalcConstants.flexibilityMinSecondsPerSession;

  double get capProgress => weeklyCapSeconds <= 0
      ? 0.0
      : (loggedSecondsThisWeek / weeklyCapSeconds).clamp(0.0, 1.0);
}

class FlexibilityLedger {
  const FlexibilityLedger({
    required this.weekStartDate,
    required this.isRequired,
    required this.isBodyweightGapNotice,
    required this.itemsByMuscle,
  });

  final DateTime weekStartDate;
  final bool isRequired;
  final bool isBodyweightGapNotice;
  final Map<MuscleGroup, FlexibilityLedgerItem> itemsByMuscle;

  int get totalSecondsThisWeek => itemsByMuscle.values
      .fold(0, (sum, item) => sum + item.loggedSecondsThisWeek);

  int get musclesMeetingMinFrequency =>
      itemsByMuscle.values.where((item) => item.isMinFrequencyMet).length;

  FlexibilityLedgerItem forMuscle(MuscleGroup muscle) => itemsByMuscle[muscle]!;
}

class FlexibilityPrescription {
  const FlexibilityPrescription({
    required this.muscleGroup,
    required this.recommendedSeconds,
    required this.remainingWeeklyCapSeconds,
    required this.loggedWeeklySeconds,
    required this.preferredTechnique,
    required this.passiveCue,
    required this.capReached,
  });

  final MuscleGroup muscleGroup;
  final int recommendedSeconds; // 0 when 10 min/wk cap is reached
  final int remainingWeeklyCapSeconds;
  final int loggedWeeklySeconds;
  final FlexibilityTechnique preferredTechnique;
  final String passiveCue;
  final bool capReached;
}

/// Pure Flexibility / Mobility dose-response engine (Section 7 + Research Addendum).
/// Evidence: Afonso et al. 2024/2025 (2-4 min/session, hard cap 10 min/wk/muscle),
/// Thomas et al. 2024 (>=2x/wk for >=2 wks chronic ROM), Medeiros et al. (passive > active),
/// RT-ROM meta-analysis (bodyweight-only training needs dedicated stretching).
class FlexibilityCalc {
  FlexibilityCalc._();

  static const Map<MuscleGroup, String> _passiveCues = {
    MuscleGroup.chest:
        'Doorframe passive pec stretch — lean gently forward letting frame support end-range.',
    MuscleGroup.back:
        'Overhead bar/doorframe passive lat hang or child’s pose floor stretch.',
    MuscleGroup.shoulders:
        'Floor sleeper stretch or doorway posterior-shoulder passive hold.',
    MuscleGroup.biceps:
        'Wall-anchored palm-behind passive biceps/anterior shoulder hold.',
    MuscleGroup.triceps:
        'Wall or towel-assisted overhead passive triceps hold.',
    MuscleGroup.quads:
        'Couch/wall-supported passive half-kneeling quad stretch.',
    MuscleGroup.hamstrings:
        'Supine strap/towel or elevated-heel passive hamstring hold (back flat).',
    MuscleGroup.glutes:
        'Floor pigeon pose or seated figure-4 gravity-assisted hold.',
    MuscleGroup.calves:
        'Stair-edge or slant-board gravity-assisted heel-drop passive hold.',
    MuscleGroup.abs:
        'Floor sphinx/prone prop-up using arms to hold gentle abdominal stretch.',
    MuscleGroup.forearms:
        'Kneeling floor/table passive wrist-flexor & extensor lean.',
    MuscleGroup.traps:
        'Seated hand-under-chair anchor + gentle opposite-ear gravity tilt.',
  };

  static String passiveHoldCueFor(MuscleGroup muscle) =>
      _passiveCues[muscle] ??
      'Floor/wall/strap-assisted passive static hold at mild tension (post-workout when warm).';

  static FlexibilityTarget defaultTargetForMuscle(MuscleGroup muscle) {
    return FlexibilityTarget(
      muscleGroup: muscle,
      targetSecondsPerSession: CalcConstants.flexibilityDefaultSecondsPerSession,
      minSessionsPerWeek: CalcConstants.flexibilityMinSessionsPerWeek,
      maxWeeklySeconds: CalcConstants.flexibilityWeeklyCapSeconds,
      preferredTechnique: FlexibilityTechnique.staticPassive,
    );
  }

  /// Flexibility is REQUIRED for `hybrid` goal and non-optional for Home/bodyweight-only
  /// users because unloaded bodyweight resistance alone does not drive ROM gains.
  static bool isFlexibilityRequired({
    required GoalType goalType,
    required EquipmentContext equipmentContext,
  }) {
    return goalType == GoalType.hybrid ||
        equipmentContext == EquipmentContext.home;
  }

  static FlexibilityLedger computeLedger({
    required GoalType goalType,
    required EquipmentContext equipmentContext,
    required DateTime userStartDate,
    required List<FlexibilityLog> logs,
    required DateTime now,
  }) {
    final today = AdaptiveScheduler.dateOnly(now);
    final weekStart = AdaptiveScheduler.rollingWeekStart(
      userStartDate: userStartDate,
      forDate: now,
    );

    final secByMuscle = <MuscleGroup, int>{
      for (final m in MuscleGroup.values) m: 0,
    };
    final sessionsByMuscle = <MuscleGroup, int>{
      for (final m in MuscleGroup.values) m: 0,
    };

    for (final log in logs) {
      final d = AdaptiveScheduler.dateOnly(log.date);
      if (!d.isBefore(weekStart) && !d.isAfter(today)) {
        secByMuscle[log.muscleGroup] =
            (secByMuscle[log.muscleGroup] ?? 0) + math.max(0, log.durationSeconds);
        sessionsByMuscle[log.muscleGroup] =
            (sessionsByMuscle[log.muscleGroup] ?? 0) + 1;
      }
    }

    final items = <MuscleGroup, FlexibilityLedgerItem>{};
    for (final m in MuscleGroup.values) {
      items[m] = FlexibilityLedgerItem(
        target: defaultTargetForMuscle(m),
        loggedSecondsThisWeek: secByMuscle[m] ?? 0,
        sessionsThisWeek: sessionsByMuscle[m] ?? 0,
      );
    }

    return FlexibilityLedger(
      weekStartDate: weekStart,
      isRequired: isFlexibilityRequired(
        goalType: goalType,
        equipmentContext: equipmentContext,
      ),
      isBodyweightGapNotice: equipmentContext == EquipmentContext.home,
      itemsByMuscle: items,
    );
  }

  /// Returns 0 when the ~10 min/wk/muscle cap is reached; otherwise 2-4 min (120-240s),
  /// clamped cleanly so total weekly volume never crosses 600s/muscle.
  static int recommendSessionDurationSeconds({
    required FlexibilityLedgerItem item,
    int desiredSeconds = CalcConstants.flexibilityDefaultSecondsPerSession,
  }) {
    final remaining = item.remainingAllowedSeconds;
    if (remaining <= 0) return 0;
    final clampedDesired = desiredSeconds.clamp(
      CalcConstants.flexibilityMinSecondsPerSession,
      CalcConstants.flexibilityMaxSecondsPerSession,
    );
    return math.min(clampedDesired, remaining);
  }

  /// Builds post-workout (warm muscle) stretching suggestions, respecting the
  /// 10 min/wk/muscle hard cap (never over-prescribing beyond cap).
  static List<FlexibilityPrescription> buildPostWorkoutSuggestions({
    required List<MuscleGroup> trainedMuscles,
    required FlexibilityLedger ledger,
  }) {
    final unique = <MuscleGroup>[];
    for (final m in trainedMuscles) {
      if (!unique.contains(m)) unique.add(m);
    }
    if (unique.isEmpty) {
      unique.addAll([
        MuscleGroup.hamstrings,
        MuscleGroup.quads,
        MuscleGroup.calves,
      ]);
    }

    return unique.map((m) {
      final item = ledger.forMuscle(m);
      final recSec = recommendSessionDurationSeconds(item: item);
      return FlexibilityPrescription(
        muscleGroup: m,
        recommendedSeconds: recSec,
        remainingWeeklyCapSeconds: item.remainingAllowedSeconds,
        loggedWeeklySeconds: item.loggedSecondsThisWeek,
        preferredTechnique: FlexibilityTechnique.staticPassive,
        passiveCue: passiveHoldCueFor(m),
        capReached: item.isCapReached,
      );
    }).toList();
  }
}
