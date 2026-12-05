import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/seed/exercise_catalog.dart';
import '../../domain/calc/adaptive_scheduler.dart';
import '../../domain/calc/calc_constants.dart';
import '../../domain/calc/strength_calc.dart';
import '../../domain/calc/unit_converter.dart';
import '../../domain/models/entities.dart';
import '../../domain/models/enums.dart';
import '../widgets/fitx_components.dart';
import '../widgets/strength_trend_chart.dart';

/// Screen 5: Workout Plan.
/// Shows:
/// 1) Inline active alerts (SkipAlerts, PlateauAlerts, volume imbalances)
/// 2) Next suggested session with WHY + actual filtered exercises, sets×reps & target weights
/// 3) This week's nutrition target alongside (calories + full macro grams + mealSplit + food guidance)
/// 4) This week's muscle ledger per muscle group with % complete, last-trained date, recovery status
/// 5) Tap any muscle group to drill into 4-week sets, completion %, and e1RM history
class WorkoutPlanScreen extends ConsumerWidget {
  const WorkoutPlanScreen({super.key});

  void _openMuscleDrillDown(
    BuildContext context, {
    required MuscleLedger ledger,
    required UserProfile profile,
    required List<SessionLog> sessions,
    required List<ExtraActivityLog> extraActivities,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FitxColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) {
        return _MuscleHistorySheet(
          ledger: ledger,
          profile: profile,
          sessions: sessions,
          extraActivities: extraActivities,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileStreamProvider).valueOrNull;
    final goal = ref.watch(goalStreamProvider).valueOrNull;
    final ledgers = ref.watch(ledgersStreamProvider).valueOrNull ?? [];
    final recovery = ref.watch(recoverySettingsStreamProvider).valueOrNull ?? {};
    final nextSession = ref.watch(nextSessionRecommendationProvider);
    final suggestedExercises = ref.watch(suggestedSessionExercisesProvider);
    final nutrition = ref.watch(effectiveNutritionProvider);
    final equipment = ref.watch(effectiveEquipmentContextProvider);
    final skipAlerts = ref.watch(skipAlertsStreamProvider).valueOrNull ?? [];
    final plateauAlerts =
        (ref.watch(plateauAlertsStreamProvider).valueOrNull ?? [])
            .where((a) => a.status == PlateauAlertStatus.pendingConfirmation)
            .toList();
    final sessions = ref.watch(sessionsStreamProvider).valueOrNull ?? [];
    final extras = ref.watch(extraActivitiesStreamProvider).valueOrNull ?? [];

    if (profile == null || goal == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final weekStart =
        ledgers.isNotEmpty ? ledgers.first.weekStartDate : profile.startDate;
    final weekEnd = weekStart.add(const Duration(days: 6));

    final sortedLedgers = [...ledgers]
      ..sort((a, b) => b.remainingSets.compareTo(a.remainingSets));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout & Nutrition Plan'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/plan/simulator'),
            icon: const Icon(
              Icons.science_outlined,
              size: 16,
              color: FitxColors.primary,
            ),
            label: const Text(
              'What-If',
              style: TextStyle(color: FitxColors.primary),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        children: [
          // 1. INLINE ACTIVE ALERTS (never buried in a separate tab)
          if (plateauAlerts.isNotEmpty || skipAlerts.isNotEmpty) ...[
            const SectionLabel('Plan Alerts'),
            const SizedBox(height: 8),
            ...plateauAlerts.map((alert) {
              final color =
                  alert.isOvertraining ? FitxColors.danger : FitxColors.warning;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FitxCard(
                  borderColor: color,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        alert.isOvertraining
                            ? 'Overtraining · ${alert.muscleGroupOrLift}'
                            : 'Plateau · ${alert.muscleGroupOrLift}',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w600,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        alert.notes ??
                            'Confirm active 5–7 day deload to restore strength.',
                        style: const TextStyle(
                          color: FitxColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => ref
                                  .read(repositoryProvider)
                                  .respondToPlateauAlert(
                                    alert: alert,
                                    confirmDeload: false,
                                  ),
                              child: const Text('Dismiss'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => ref
                                  .read(repositoryProvider)
                                  .respondToPlateauAlert(
                                    alert: alert,
                                    confirmDeload: true,
                                  ),
                              child: const Text('Apply Deload'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
            ...skipAlerts.map((alert) {
              final color = alert.severity == SkipAlertSeverity.escalated
                  ? FitxColors.danger
                  : FitxColors.warning;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FitxCard(
                  borderColor: color,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        alert.severity == SkipAlertSeverity.escalated
                            ? Icons.report_outlined
                            : Icons.warning_amber_rounded,
                        size: 18,
                        color: color,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Avoidance Alert (${alert.severity.label}): ${alert.muscleGroup.label} — '
                          '${alert.missesLast7Days}× missed in 7d (${(alert.missRateLast14Days * 100).round()}% in 14d).',
                          style: const TextStyle(
                            color: FitxColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
          ],

          // Rolling window header
          FitxCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rolling 7-Day Window',
                          style: TextStyle(
                            color: FitxColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${FitxFormatters.shortDate(weekStart)} – ${FitxFormatters.shortDate(weekEnd)}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    MinimalTag(goal.bodyTypePreset.label),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Anchored to your start date (never fixed Monday–Sunday). Skipped volume carries forward.',
                  style: TextStyle(
                    color: FitxColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Session equipment context selector
          const SectionLabel('Session Equipment Context'),
          const SizedBox(height: 8),
          Row(
            children: EquipmentContext.values.map((ctx) {
              final selected = ctx == equipment;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: ctx == EquipmentContext.gym ? 8 : 0,
                  ),
                  child: FitxCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    borderColor:
                        selected ? FitxColors.accent : FitxColors.border,
                    onTap: () => ref
                        .read(sessionEquipmentProvider.notifier)
                        .selectForSession(ctx),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          ctx.label,
                          style: TextStyle(
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                            fontSize: 13.5,
                          ),
                        ),
                        Icon(
                          selected ? Icons.check_circle : Icons.circle_outlined,
                          size: 16,
                          color: selected
                              ? FitxColors.accent
                              : FitxColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),

          // 2. NEXT SUGGESTED SESSION (WHY + FULL EXERCISE PRESCRIPTION)
          const SectionLabel('Next Suggested Session'),
          const SizedBox(height: 8),
          FitxCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (nextSession == null || nextSession.suggestedMuscles.isEmpty)
                  const Text(
                    'All recovered muscle groups have completed their rolling targets.',
                    style: TextStyle(color: FitxColors.textSecondary),
                  )
                else ...[
                  Text(
                    nextSession.suggestedMuscles
                        .map((m) => m.ledger.muscleGroup.label)
                        .join(' · '),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Why: ${nextSession.suggestedMuscles.map((m) => '${m.ledger.muscleGroup.label} (${FitxFormatters.setsCount(m.deficitSets)} sets behind, ${m.hoursSinceLastTrained == null ? 'ready' : '${m.hoursSinceLastTrained}h/${m.recoveryHoursRequired}h recovered'})').join('; ')}',
                    style: const TextStyle(
                      color: FitxColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const Divider(height: 20),
                  if (suggestedExercises.isEmpty)
                    const Text(
                      'No matching exercises found for selected context.',
                      style: TextStyle(color: FitxColors.textMuted),
                    )
                  else
                    ...suggestedExercises.map((item) {
                      final weightText = item.targetWeightKg != null
                          ? UnitConverter.formatWeight(
                              item.targetWeightKg!,
                              profile.unitPreference,
                            )
                          : 'RIR 1–2 load';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: FitxColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: FitxColors.borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.exercise.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                  MinimalTag(
                                    '${item.targetSets} × ${item.targetRepsLabel} · $weightText',
                                    color: FitxColors.textPrimary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item.exercise.primaryMuscle.label} · ${item.progressionReason}',
                                style: const TextStyle(
                                  color: FitxColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => context.go('/log'),
                      child: const Text('Start This Session in Logger'),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 3. THIS WEEK'S NUTRITION TARGET ALONGSIDE PLAN
          if (nutrition != null) ...[
            const SectionLabel("This Week's Nutrition Target"),
            const SizedBox(height: 8),
            FitxCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      MetricValue(
                        label: 'Daily Intake & Macros',
                        value:
                            '${nutrition.target.caloriesKcal.round()} kcal',
                        valueColor: FitxColors.primary,
                        subtitle:
                            '${nutrition.target.proteinGrams.round()}g protein / '
                            '${nutrition.target.carbGrams.round()}g carbs / '
                            '${nutrition.target.fatGrams.round()}g fat',
                      ),
                      MinimalTag(nutrition.target.dietType.label),
                    ],
                  ),
                  const Divider(height: 20),
                  const Text(
                    'Daily Meal Split',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...nutrition.target.mealSplit.map((meal) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            meal.mealName,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: FitxColors.textSecondary,
                            ),
                          ),
                          Text(
                            '${meal.caloriesKcal.round()} kcal · '
                            '${meal.proteinGrams.round()}P / ${meal.carbGrams.round()}C / ${meal.fatGrams.round()}F',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const Divider(height: 20),
                  const Text(
                    'Food-Source Guidance',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '• ${nutrition.guidance.proteinExamples}\n'
                    '• ${nutrition.guidance.carbExamples}\n'
                    '• ${nutrition.guidance.fatExamples}',
                    style: const TextStyle(
                      color: FitxColors.textSecondary,
                      fontSize: 11.5,
                      height: 1.45,
                    ),
                  ),
                  if (nutrition.guidance.supplementFlag != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      nutrition.guidance.supplementFlag!,
                      style: const TextStyle(
                        color: FitxColors.warning,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],

          // 4. FULL ROLLING LEDGER PER MUSCLE GROUP (tap to drill into history)
          const SectionLabel('Weekly Muscle Ledger (Tap Any for 4-Wk History)'),
          const SizedBox(height: 8),
          ...sortedLedgers.map((ledger) {
            final reqHours = recovery[ledger.muscleGroup] ??
                CalcConstants.defaultRecoveryHours;
            final hoursSince = ledger.lastTrainedDate == null
                ? null
                : DateTime.now().difference(ledger.lastTrainedDate!).inHours;
            final isRecovered =
                hoursSince == null || hoursSince >= reqHours;
            final recoveryText = isRecovered
                ? 'Ready (${reqHours}h)'
                : 'Recovering · ${reqHours - hoursSince}h left';
            final lastTrainedLabel = ledger.lastTrainedDate == null
                ? 'Never trained'
                : 'Last: ${FitxFormatters.shortDate(ledger.lastTrainedDate!)}';

            final effTarget = ledger.effectiveTargetSets <= 0
                ? 1.0
                : ledger.effectiveTargetSets;
            final realRatio =
                (ledger.completedSets / effTarget).clamp(0.0, 1.0);
            final totalRatio =
                (ledger.totalLoggedSets / effTarget).clamp(0.0, 1.0);
            final pctComplete = (ledger.completionPercent * 100).round();

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FitxCard(
                padding: const EdgeInsets.all(14),
                onTap: () => _openMuscleDrillDown(
                  context,
                  ledger: ledger,
                  profile: profile,
                  sessions: sessions,
                  extraActivities: extras,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              ledger.muscleGroup.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14.5,
                              ),
                            ),
                            const SizedBox(width: 8),
                            MinimalTag('$pctComplete%'),
                            if (ledger.carriedForwardSets > 0.05) ...[
                              const SizedBox(width: 6),
                              MinimalTag(
                                '+${FitxFormatters.setsCount(ledger.carriedForwardSets)} carried',
                                color: FitxColors.warning,
                                borderColor: FitxColors.warning,
                              ),
                            ],
                          ],
                        ),
                        Text(
                          '${FitxFormatters.setsCount(ledger.totalLoggedSets)} / ${FitxFormatters.setsCount(ledger.effectiveTargetSets)} sets',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        return Container(
                          height: 6,
                          width: w,
                          decoration: BoxDecoration(
                            color: FitxColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Stack(
                            children: [
                              Container(
                                width: w * totalRatio,
                                decoration: BoxDecoration(
                                  color: FitxColors.bonus.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              Container(
                                width: w * realRatio,
                                decoration: BoxDecoration(
                                  color: ledger.isCaughtUp
                                      ? FitxColors.positive
                                      : FitxColors.accent,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${FitxFormatters.setsCount(ledger.completedSets)} real'
                          '${ledger.bonusSets > 0 ? ' · +${FitxFormatters.setsCount(ledger.bonusSets)} extra' : ''}'
                          ' · $lastTrainedLabel',
                          style: const TextStyle(
                            color: FitxColors.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                        Text(
                          recoveryText,
                          style: TextStyle(
                            color: isRecovered
                                ? FitxColors.positive
                                : FitxColors.textMuted,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MuscleHistorySheet extends StatelessWidget {
  const _MuscleHistorySheet({
    required this.ledger,
    required this.profile,
    required this.sessions,
    required this.extraActivities,
  });

  final MuscleLedger ledger;
  final UserProfile profile;
  final List<SessionLog> sessions;
  final List<ExtraActivityLog> extraActivities;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final currentWeekStart = AdaptiveScheduler.rollingWeekStart(
      userStartDate: profile.startDate,
      forDate: now,
    );

    // Last 4 rolling 7-day weeks (oldest -> current)
    final weeklyBuckets = <({DateTime start, double sets, double pct})>[];
    for (var w = 3; w >= 0; w--) {
      final wStart = currentWeekStart.subtract(Duration(days: w * 7));
      final wEnd = wStart.add(const Duration(days: 7));
      double totalSets = 0.0;

      for (final s in sessions) {
        final d = AdaptiveScheduler.dateOnly(s.date);
        if (!d.isBefore(wStart) && d.isBefore(wEnd)) {
          for (final exLog in s.exercises) {
            final ex = ExerciseCatalog.findById(exLog.exerciseId);
            if (ex == null) continue;
            if (ex.primaryMuscle == ledger.muscleGroup) {
              totalSets += exLog.sets.length;
            } else if (ex.secondaryMuscles.contains(ledger.muscleGroup)) {
              totalSets +=
                  exLog.sets.length * CalcConstants.secondaryMuscleSetCredit;
            }
          }
        }
      }

      for (final extra in extraActivities) {
        final d = AdaptiveScheduler.dateOnly(extra.date);
        if (!d.isBefore(wStart) &&
            d.isBefore(wEnd) &&
            extra.muscleGroupTag == ledger.muscleGroup) {
          totalSets += extra.bonusSetCredit;
        }
      }

      final pct = ledger.targetSets <= 0
          ? 1.0
          : (totalSets / ledger.targetSets).clamp(0.0, 1.5);
      weeklyBuckets.add((start: wStart, sets: totalSets, pct: pct));
    }

    // Tracked primary-lift e1RM trend for this muscle group
    final liftPoints = <({DateTime date, double e1RmKg})>[];
    String? primaryLiftName;
    final ascSessions = [...sessions]..sort((a, b) => a.date.compareTo(b.date));
    for (final s in ascSessions) {
      double sessionBest = 0.0;
      for (final exLog in s.exercises) {
        final ex = ExerciseCatalog.findById(exLog.exerciseId);
        if (ex != null &&
            ex.primaryMuscle == ledger.muscleGroup &&
            exLog.sets.isNotEmpty) {
          primaryLiftName ??= ex.name;
          final e1rm = StrengthCalc.bestSession1RmKg(
            sets: exLog.sets,
            isDeadlift: ex.isDeadlift,
          );
          sessionBest = math.max(sessionBest, e1rm);
        }
      }
      if (sessionBest > 0) {
        liftPoints.add((date: s.date, e1RmKg: sessionBest));
      }
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: FitxColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${ledger.muscleGroup.label} · 4-Week History',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Base target: ${FitxFormatters.setsCount(ledger.targetSets)} sets/wk · '
              'Carried forward: ${FitxFormatters.setsCount(ledger.carriedForwardSets)} sets',
              style: const TextStyle(
                color: FitxColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 18),

            const SectionLabel('Last 4 Rolling Weeks Completion'),
            const SizedBox(height: 10),
            ...weeklyBuckets.map((b) {
              final wEnd = b.start.add(const Duration(days: 6));
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FitxCard(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${FitxFormatters.shortDate(b.start)} – ${FitxFormatters.shortDate(wEnd)}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '${FitxFormatters.setsCount(b.sets)} sets (${(b.pct * 100).round()}%)',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: b.pct.clamp(0.0, 1.0),
                        backgroundColor: FitxColors.surfaceElevated,
                        color: b.pct >= 1.0
                            ? FitxColors.positive
                            : FitxColors.accent,
                        minHeight: 5,
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 14),

            SectionLabel(
              primaryLiftName != null
                  ? 'Peak e1RM Trend (${ledger.muscleGroup.label})'
                  : 'Strength Trend',
            ),
            const SizedBox(height: 8),
            FitxCard(
              child: StrengthTrendChart(
                points: liftPoints,
                unitPreference: profile.unitPreference,
                height: 140,
              ),
            ),
          ],
        );
      },
    );
  }
}
