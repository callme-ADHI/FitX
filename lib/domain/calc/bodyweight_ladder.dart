import 'dart:math' as math;

import '../../data/seed/exercise_catalog.dart';
import '../models/entities.dart';
import '../models/enums.dart';
import 'calc_constants.dart';

class BodyweightLadderStatus {
  const BodyweightLadderStatus({
    required this.group,
    required this.currentTier,
    required this.maxTier,
    required this.repCeiling,
    required this.consecutiveCeilingHits,
    required this.readyToAdvance,
    required this.currentExercise,
    this.nextExercise,
    this.blockedReason,
    required this.reason,
  });

  final BodyweightLadderGroup group;
  final int currentTier;
  final int maxTier;
  final int repCeiling;
  final int consecutiveCeilingHits;
  final bool readyToAdvance;
  final Exercise currentExercise;
  final Exercise? nextExercise;
  final String? blockedReason;
  final String reason;
}

/// Pure deterministic Bodyweight Progression Ladders (Section 3).
/// Advances tier after 2 consecutive sessions hitting the movement ceiling:
/// 20+ reps for Push/Squat/Core, 12+ reps for Pull.
class BodyweightLadderCalc {
  BodyweightLadderCalc._();

  static const Map<BodyweightLadderGroup, List<String>> ladderExerciseIds = {
    BodyweightLadderGroup.push: [
      'chest_21', // 1: Knee Push-Up
      'chest_15', // 2: Standard Push-Up
      'tri_17', // 3: Diamond Push-Up
      'chest_16', // 4: Decline Push-Up
      'chest_19', // 5: Archer Push-Up
    ],
    BodyweightLadderGroup.pull: [
      'back_21', // 1: Dead Hang
      'back_22', // 2: Negative Pull-Up
      'back_23', // 3: Band-Assisted Pull-Up
      'back_14', // 4: Wide-Grip Pull-Up
      'back_15', // 5: Weighted Pull-Up
    ],
    BodyweightLadderGroup.squat: [
      'quad_21', // 1: Bodyweight Squat
      'quad_22', // 2: Bodyweight Bulgarian Split Squat
      'quad_23', // 3: Box Pistol Squat Progression
      'quad_18', // 4: Pistol Squat (Single-Leg)
    ],
    BodyweightLadderGroup.core: [
      'abs_14', // 1: Forearm Plank Hold
      'abs_21', // 2: Lying Leg Raise
      'abs_06', // 3: Hanging Leg Raise
      'abs_09', // 4: Toes-to-Bar
    ],
  };

  static ({BodyweightLadderGroup group, int tier})? ladderPositionForExercise(
    String exerciseId,
  ) {
    for (final entry in ladderExerciseIds.entries) {
      final idx = entry.value.indexOf(exerciseId);
      if (idx != -1) {
        return (group: entry.key, tier: idx + 1);
      }
    }
    return null;
  }

  static BodyweightLadderStatus? evaluateProgression({
    required Exercise exercise,
    required List<SessionLog> sessionHistory,
    required EquipmentContext equipmentContext,
    bool hasPullUpBar = true,
  }) {
    final pos = ladderPositionForExercise(exercise.id);
    if (pos == null) return null;

    final chain = ladderExerciseIds[pos.group]!;
    final ceiling = pos.group == BodyweightLadderGroup.pull
        ? CalcConstants.ladderPullRepCeiling
        : CalcConstants.ladderPushCoreSquatRepCeiling;

    final ascSessions = [...sessionHistory]
      ..sort((a, b) => a.date.compareTo(b.date));

    final matchingTopReps = <int>[];
    for (final session in ascSessions) {
      for (final item in session.exercises) {
        if (item.exerciseId == exercise.id && item.sets.isNotEmpty) {
          final maxReps = item.sets.map((s) => s.reps).reduce(math.max);
          matchingTopReps.add(maxReps);
        }
      }
    }

    var streak = 0;
    for (var i = matchingTopReps.length - 1; i >= 0; i--) {
      if (matchingTopReps[i] >= ceiling) {
        streak++;
      } else {
        break;
      }
    }

    final isTopTier = pos.tier >= chain.length;
    final nextId = isTopTier ? null : chain[pos.tier];
    final nextExercise = nextId == null ? null : ExerciseCatalog.findById(nextId);

    final nextAccessible = nextExercise != null &&
        nextExercise.equipmentNeeded.matchesContext(
          equipmentContext,
          hasPullUpBar: hasPullUpBar,
        );

    final hitStreak =
        streak >= CalcConstants.ladderConsecutiveSessionsRequired;
    final readyToAdvance = !isTopTier && hitStreak && nextAccessible;

    String? blockedReason;
    String reason;
    if (isTopTier) {
      reason =
          'Top tier (${pos.group.label} ${pos.tier}/${chain.length}) reached — build reps or add external load.';
    } else if (hitStreak && nextExercise != null && !nextAccessible) {
      blockedReason = 'Next tier (${nextExercise.name}) requires a pull-up bar.';
      reason =
          'Hit $ceiling+ reps for $streak sessions in a row; pull-up bar access is currently turned off.';
    } else if (readyToAdvance) {
      final promoted = nextExercise;
      reason =
          'Hit $ceiling+ reps in $streak consecutive sessions — advance to Tier ${pos.tier + 1}: ${promoted.name}.';
    } else {
      reason =
          '${pos.group.label} Tier ${pos.tier}/${chain.length} · hit $ceiling+ reps across 2 consecutive sessions to unlock Tier ${pos.tier + 1}.';
    }

    return BodyweightLadderStatus(
      group: pos.group,
      currentTier: pos.tier,
      maxTier: chain.length,
      repCeiling: ceiling,
      consecutiveCeilingHits: streak,
      readyToAdvance: readyToAdvance,
      currentExercise: exercise,
      nextExercise: nextAccessible ? nextExercise : null,
      blockedReason: blockedReason,
      reason: reason,
    );
  }
}
