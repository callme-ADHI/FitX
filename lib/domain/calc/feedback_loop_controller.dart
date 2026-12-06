import '../models/entities.dart';
import '../models/enums.dart';
import 'calc_constants.dart';
import 'cardio_calc.dart';
import 'strength_calc.dart';

class WeeklyFeedbackResult {
  const WeeklyFeedbackResult({
    required this.calorieAdjustmentDelta,
    required this.newDailyCalories,
    required this.adjustmentLogEntry,
    required this.plateauAlertsToRaise,
    required this.summary,
  });

  final double calorieAdjustmentDelta;
  final double newDailyCalories;
  final AdjustmentLogEntry? adjustmentLogEntry;
  final List<PlateauAlert> plateauAlertsToRaise;
  final String summary;
}

/// Weekly feedback-loop controller (Section 8).
/// Purely deterministic: compares 7-day rolling weight average (and lift trends
/// for recomp) against predicted progress, handles all goal types (cut, bulk,
/// maintain/stamina, recomp), and keeps calorie rules separate from PlateauAlert.
class FeedbackLoopController {
  FeedbackLoopController._();

  static WeeklyFeedbackResult evaluateWeeklyCheck({
    required Goal goal,
    required double predictedWeeklyWeightChangeKg,
    required List<WeightEntry> weightEntries,
    required Map<String, List<({DateTime date, double e1RmKg})>> liftHistories,
    List<CardioSession> cardioSessions = const [],
    required Set<String> activeOrDismissedAlertLifts,
    required DateTime checkDate,
  }) {
    final currentDay = DateTime(checkDate.year, checkDate.month, checkDate.day);
    final prevWeekDay = currentDay.subtract(const Duration(days: 7));

    final current7dAvg =
        StrengthCalc.computeRolling7DayAverageWeight(weightEntries, currentDay);
    final prev7dAvg =
        StrengthCalc.computeRolling7DayAverageWeight(weightEntries, prevWeekDay);

    double calorieDelta = 0.0;
    AdjustmentLogEntry? logEntry;
    var summary = 'No weekly calorie adjustment needed.';

    // 1–3. Compare 7-day rolling average weight delta vs predicted rate across all goal types
    if (current7dAvg != null && prev7dAvg != null) {
      final actualWeeklyDelta = current7dAvg - prev7dAvg;

      switch (goal.goalType) {
        case GoalType.cut:
          final targetLoss = predictedWeeklyWeightChangeKg.abs().clamp(0.1, 2.0);
          final actualLoss = -actualWeeklyDelta;
          final lowerBound =
              targetLoss * (1.0 - CalcConstants.feedbackDeadbandRatio);
          final upperBound =
              targetLoss * (1.0 + CalcConstants.feedbackDeadbandRatio);

          if (actualLoss >= lowerBound && actualLoss <= upperBound) {
            summary =
                'Fat-loss pace (${actualLoss.toStringAsFixed(2)} kg/wk) is within ±20% of target (${targetLoss.toStringAsFixed(2)} kg/wk).';
          } else if (actualLoss < lowerBound) {
            calorieDelta = -CalcConstants.feedbackCalorieStepLow;
            final nextCal =
                (goal.currentDailyCalories + calorieDelta).clamp(1200.0, 6000.0);
            calorieDelta = nextCal - goal.currentDailyCalories;
            if (calorieDelta.abs() > 1.0) {
              logEntry = AdjustmentLogEntry(
                id: 'adj_cal_${currentDay.millisecondsSinceEpoch}',
                date: currentDay,
                reason:
                    'Weight loss was slower than target this week (${actualLoss.toStringAsFixed(2)} vs ${targetLoss.toStringAsFixed(2)} kg/wk) — reduced ${calorieDelta.abs().round()} kcal/day.',
                oldValue: '${goal.currentDailyCalories.round()} kcal',
                newValue: '${nextCal.round()} kcal',
                affectedMetric: AffectedMetric.calories,
              );
              summary = logEntry.reason;
            }
          } else {
            calorieDelta = CalcConstants.feedbackCalorieStepProtectMuscle;
            final nextCal = goal.currentDailyCalories + calorieDelta;
            logEntry = AdjustmentLogEntry(
              id: 'adj_cal_${currentDay.millisecondsSinceEpoch}',
              date: currentDay,
              reason:
                  'Weight loss was faster than target this week — added ${calorieDelta.round()} kcal/day to protect muscle mass',
              oldValue: '${goal.currentDailyCalories.round()} kcal',
              newValue: '${nextCal.round()} kcal',
              affectedMetric: AffectedMetric.calories,
            );
            summary = logEntry.reason;
          }
          break;

        case GoalType.bulk:
          final targetGain = predictedWeeklyWeightChangeKg.clamp(0.05, 1.5);
          final actualGain = actualWeeklyDelta;
          final lowerBound =
              targetGain * (1.0 - CalcConstants.feedbackDeadbandRatio);
          final upperBound =
              targetGain * (1.0 + CalcConstants.feedbackDeadbandRatio);

          if (actualGain >= lowerBound && actualGain <= upperBound) {
            summary =
                'Lean-gain pace (${actualGain.toStringAsFixed(2)} kg/wk) is within ±20% of target.';
          } else if (actualGain < lowerBound) {
            calorieDelta = CalcConstants.feedbackCalorieStepLow;
            final nextCal = goal.currentDailyCalories + calorieDelta;
            logEntry = AdjustmentLogEntry(
              id: 'adj_cal_${currentDay.millisecondsSinceEpoch}',
              date: currentDay,
              reason:
                  'Weight gain was slower than target this week (${actualGain.toStringAsFixed(2)} vs ${targetGain.toStringAsFixed(2)} kg/wk) — added ${calorieDelta.round()} kcal/day.',
              oldValue: '${goal.currentDailyCalories.round()} kcal',
              newValue: '${nextCal.round()} kcal',
              affectedMetric: AffectedMetric.calories,
            );
            summary = logEntry.reason;
          } else {
            calorieDelta = -CalcConstants.feedbackCalorieStepLow;
            final nextCal =
                (goal.currentDailyCalories + calorieDelta).clamp(1200.0, 6000.0);
            calorieDelta = nextCal - goal.currentDailyCalories;
            logEntry = AdjustmentLogEntry(
              id: 'adj_cal_${currentDay.millisecondsSinceEpoch}',
              date: currentDay,
              reason:
                  'Weight gain exceeded target pace by >20% — reduced ${calorieDelta.abs().round()} kcal/day to limit excess fat gain.',
              oldValue: '${goal.currentDailyCalories.round()} kcal',
              newValue: '${nextCal.round()} kcal',
              affectedMetric: AffectedMetric.calories,
            );
            summary = logEntry.reason;
          }
          break;

        case GoalType.maintain:
        case GoalType.stamina:
          const tol = CalcConstants.maintainWeeklyDriftToleranceKg;
          if (actualWeeklyDelta.abs() <= tol) {
            summary =
                'Weight is stable within ±${tol.toStringAsFixed(2)} kg/wk at maintenance.';
          } else if (actualWeeklyDelta > tol) {
            calorieDelta = -CalcConstants.feedbackCalorieStepLow;
            final nextCal =
                (goal.currentDailyCalories + calorieDelta).clamp(1200.0, 6000.0);
            calorieDelta = nextCal - goal.currentDailyCalories;
            logEntry = AdjustmentLogEntry(
              id: 'adj_cal_${currentDay.millisecondsSinceEpoch}',
              date: currentDay,
              reason:
                  'Maintenance drift (+${actualWeeklyDelta.toStringAsFixed(2)} kg/wk) — reduced ${calorieDelta.abs().round()} kcal/day toward weight stability.',
              oldValue: '${goal.currentDailyCalories.round()} kcal',
              newValue: '${nextCal.round()} kcal',
              affectedMetric: AffectedMetric.calories,
            );
            summary = logEntry.reason;
          } else {
            calorieDelta = CalcConstants.feedbackCalorieStepLow;
            final nextCal = goal.currentDailyCalories + calorieDelta;
            logEntry = AdjustmentLogEntry(
              id: 'adj_cal_${currentDay.millisecondsSinceEpoch}',
              date: currentDay,
              reason:
                  'Maintenance drift (${actualWeeklyDelta.toStringAsFixed(2)} kg/wk) — added ${calorieDelta.round()} kcal/day toward weight stability.',
              oldValue: '${goal.currentDailyCalories.round()} kcal',
              newValue: '${nextCal.round()} kcal',
              affectedMetric: AffectedMetric.calories,
            );
            summary = logEntry.reason;
          }
          break;

        case GoalType.recomp:
        case GoalType.hybrid:
          // Compare BOTH weight trend AND lift e1RM strength trend (Section 8 3d + Hybrid)
          final isHybrid = goal.goalType == GoalType.hybrid;
          final targetLoss =
              predictedWeeklyWeightChangeKg.abs().clamp(0.15, 0.35);
          final maxSafeLoss =
              targetLoss * (1.0 + CalcConstants.feedbackDeadbandRatio);
          final actualLoss = -actualWeeklyDelta;
          final liftsFlatOrUp = _areTrackedLiftsFlatOrImproving(liftHistories);

          if (actualLoss > maxSafeLoss) {
            // Dropping too fast -> treat like 3a (muscle-loss risk)
            calorieDelta = CalcConstants.feedbackCalorieStepProtectMuscle;
            final nextCal = goal.currentDailyCalories + calorieDelta;
            logEntry = AdjustmentLogEntry(
              id: 'adj_cal_${currentDay.millisecondsSinceEpoch}',
              date: currentDay,
              reason:
                  'Weight loss during ${goal.goalType.label.toLowerCase()} was too fast (${actualLoss.toStringAsFixed(2)} kg/wk) — added ${calorieDelta.round()} kcal/day to protect muscle mass.',
              oldValue: '${goal.currentDailyCalories.round()} kcal',
              newValue: '${nextCal.round()} kcal',
              affectedMetric: AffectedMetric.calories,
            );
            summary = logEntry.reason;
          } else if (actualWeeklyDelta >
              CalcConstants.maintainWeeklyDriftToleranceKg * 1.2) {
            calorieDelta = -CalcConstants.feedbackCalorieStepLow;
            final nextCal =
                (goal.currentDailyCalories + calorieDelta).clamp(1200.0, 6000.0);
            calorieDelta = nextCal - goal.currentDailyCalories;
            logEntry = AdjustmentLogEntry(
              id: 'adj_cal_${currentDay.millisecondsSinceEpoch}',
              date: currentDay,
              reason:
                  'Weight drifted upward (+${actualWeeklyDelta.toStringAsFixed(2)} kg/wk) — reduced ${calorieDelta.abs().round()} kcal/day.',
              oldValue: '${goal.currentDailyCalories.round()} kcal',
              newValue: '${nextCal.round()} kcal',
              affectedMetric: AffectedMetric.calories,
            );
            summary = logEntry.reason;
          } else {
            summary = liftsFlatOrUp
                ? (isHybrid
                    ? 'Hybrid weight & lift trends are on track (proactive deload cadence: every 4–6 wks) — no calorie change.'
                    : 'Recomp on track: weight steady/slightly down and lift e1RMs are maintained or rising — no calorie change.')
                : 'Weight is within target band; lift/cardio stalls are flagged separately for deload review.';
          }
          break;
      }
    } else {
      summary =
          'Need weight logs spanning both this week and last week for 7-day rolling feedback.';
    }

    // 5. Lift progression check: NEVER auto-adjust calories for a lift stall;
    // raise a separate PlateauAlert (user must confirm).
    final plateauAlerts = <PlateauAlert>[];
    for (final entry in liftHistories.entries) {
      final liftName = entry.key;
      if (activeOrDismissedAlertLifts.contains(liftName)) continue;
      final eval = StrengthCalc.evaluatePlateauAndOvertraining(
        history: entry.value,
      );
      if (eval.plateauDetected) {
        plateauAlerts.add(
          PlateauAlert(
            id: 'plateau_${liftName.hashCode}_${currentDay.millisecondsSinceEpoch}',
            muscleGroupOrLift: liftName,
            triggeredDate: currentDay,
            status: PlateauAlertStatus.pendingConfirmation,
            isOvertraining: false,
            notes: eval.reason,
          ),
        );
      }
    }

    // 6. Cardio plateau check (Section 9 Step 6): pace/duration flat or slowing
    // across 3-4 consecutive sessions of the same cardio activity type.
    if (cardioSessions.isNotEmpty) {
      plateauAlerts.addAll(
        CardioCalc.evaluateCardioPlateaus(
          sessions: cardioSessions,
          activeOrDismissedAlertKeys: activeOrDismissedAlertLifts,
          checkDate: currentDay,
        ),
      );
    }

    return WeeklyFeedbackResult(
      calorieAdjustmentDelta: calorieDelta,
      newDailyCalories: goal.currentDailyCalories + calorieDelta,
      adjustmentLogEntry: logEntry,
      plateauAlertsToRaise: plateauAlerts,
      summary: summary,
    );
  }

  static bool _areTrackedLiftsFlatOrImproving(
    Map<String, List<({DateTime date, double e1RmKg})>> liftHistories,
  ) {
    if (liftHistories.isEmpty) return true;
    int risingOrFlat = 0;
    int evaluated = 0;
    for (final history in liftHistories.values) {
      if (history.length < 2) continue;
      final sorted = [...history]..sort((a, b) => a.date.compareTo(b.date));
      evaluated++;
      if (sorted.last.e1RmKg >= sorted[sorted.length - 2].e1RmKg - 0.5) {
        risingOrFlat++;
      }
    }
    if (evaluated == 0) return true;
    return risingOrFlat >= (evaluated / 2).ceil();
  }
}
