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
import '../../domain/calc/cardio_calc.dart';
import '../../domain/calc/flexibility_calc.dart';
import '../../domain/calc/plan_calc.dart';
import '../../domain/calc/strength_calc.dart';
import '../../domain/calc/unit_converter.dart';
import '../../domain/models/entities.dart';
import '../../domain/models/enums.dart';
import '../widgets/fitx_components.dart';
import '../widgets/strength_trend_chart.dart';

enum _PlanHorizon { weekly, monthly }

/// Shared rolling-window set aggregator used by both Monthly Plan and 4-Wk Drilldown.
double _loggedSetsInWindow({
  required MuscleGroup muscle,
  required DateTime windowStart,
  required DateTime windowEnd,
  required List<SessionLog> sessions,
  required List<ExtraActivityLog> extraActivities,
}) {
  var totalSets = 0.0;
  for (final s in sessions) {
    final d = AdaptiveScheduler.dateOnly(s.date);
    if (!d.isBefore(windowStart) && d.isBefore(windowEnd)) {
      for (final exLog in s.exercises) {
        final ex = ExerciseCatalog.findById(exLog.exerciseId);
        if (ex == null) continue;
        if (ex.primaryMuscle == muscle) {
          totalSets += exLog.sets.length;
        } else if (ex.secondaryMuscles.contains(muscle)) {
          totalSets +=
              exLog.sets.length * CalcConstants.secondaryMuscleSetCredit;
        }
      }
    }
  }
  for (final extra in extraActivities) {
    final d = AdaptiveScheduler.dateOnly(extra.date);
    if (!d.isBefore(windowStart) &&
        d.isBefore(windowEnd) &&
        extra.muscleGroupTag == muscle) {
      totalSets += extra.bonusSetCredit;
    }
  }
  return totalSets;
}

/// Screen 5: Workout Plan.
/// Supports toggling between Weekly Plan (live rolling 7-day execution) and
/// Monthly Plan (4-week volume, conditioning, checkpoint & nutrition blueprint).
class WorkoutPlanScreen extends ConsumerStatefulWidget {
  const WorkoutPlanScreen({super.key});

  @override
  ConsumerState<WorkoutPlanScreen> createState() => _WorkoutPlanScreenState();
}

class _WorkoutPlanScreenState extends ConsumerState<WorkoutPlanScreen> {
  _PlanHorizon _horizon = _PlanHorizon.weekly;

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
  Widget build(BuildContext context) {
    final profile = ref.watch(profileStreamProvider).valueOrNull;
    final goal = ref.watch(goalStreamProvider).valueOrNull;
    final plan = ref.watch(computedPlanProvider);
    final ledgers = ref.watch(ledgersStreamProvider).valueOrNull ?? [];
    final recovery = ref.watch(recoverySettingsStreamProvider).valueOrNull ?? {};
    final nextSession = ref.watch(nextSessionRecommendationProvider);
    final suggestedExercises = ref.watch(suggestedSessionExercisesProvider);
    final nutrition = ref.watch(effectiveNutritionProvider);
    final cardioLedger = ref.watch(cardioLedgerProvider);
    final flexLedger = ref.watch(flexibilityLedgerProvider);
    final equipment = ref.watch(effectiveEquipmentContextProvider);
    final skipAlerts = ref.watch(skipAlertsStreamProvider).valueOrNull ?? [];
    final plateauAlerts =
        (ref.watch(plateauAlertsStreamProvider).valueOrNull ?? [])
            .where((a) => a.status == PlateauAlertStatus.pendingConfirmation)
            .toList();
    final sessions = ref.watch(sessionsStreamProvider).valueOrNull ?? [];
    final extras = ref.watch(extraActivitiesStreamProvider).valueOrNull ?? [];
    final checkpoints =
        ref.watch(checkpointsStreamProvider).valueOrNull ?? const [];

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
          _PlanHorizonToggle(
            horizon: _horizon,
            onChanged: (next) => setState(() => _horizon = next),
          ),
          const SizedBox(height: 14),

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

          if (_horizon == _PlanHorizon.monthly) ...[
            _MonthlyPlanView(
              profile: profile,
              goal: goal,
              plan: plan,
              ledgers: sortedLedgers,
              cardioLedger: cardioLedger,
              nutrition: nutrition,
              sessions: sessions,
              extraActivities: extras,
              checkpoints: checkpoints,
              weekStart: weekStart,
              onSelectMuscle: (ledger) => _openMuscleDrillDown(
                context,
                ledger: ledger,
                profile: profile,
                sessions: sessions,
                extraActivities: extras,
              ),
            ),
          ] else ...[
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

          // 2. NEXT SUGGESTED SESSION (WHY + FULL EXERCISE PRESCRIPTION + CARDIO PRIORITY)
          if (cardioLedger != null) ...[
            const SectionLabel('Conditioning & Cardio Ledger (Section 7)'),
            const SizedBox(height: 8),
            FitxCard(
              borderColor: cardioLedger.isDangerAcwr
                  ? FitxColors.danger
                  : FitxColors.border,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${cardioLedger.profile.cardioPriority.label} Priority · ${cardioLedger.profile.frequencyRangeLabel}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      MinimalTag(
                        '${cardioLedger.completedSessionsThisWeek}/${cardioLedger.targetSessionsThisWeek} sessions',
                        color: cardioLedger.remainingSessions == 0
                            ? FitxColors.success
                            : FitxColors.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cardioLedger.profile.guidanceNote,
                    style: const TextStyle(
                      color: FitxColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      MinimalTag(
                        '${cardioLedger.minutesThisWeek.round()} min · ${cardioLedger.caloriesBurnedThisWeek.round()} kcal',
                      ),
                      MinimalTag(
                        'Z2/Mod: ${cardioLedger.lowOrModerateSessionsThisWeek} · High: ${cardioLedger.highIntensitySessionsThisWeek}',
                      ),
                      MinimalTag(
                        cardioLedger.acwr == null
                            ? 'ACWR: ${cardioLedger.acwrZone.label}'
                            : 'ACWR ${cardioLedger.acwr!.toStringAsFixed(2)} · ${cardioLedger.acwrZone.label}',
                        color: cardioLedger.isDangerAcwr
                            ? FitxColors.danger
                            : (cardioLedger.acwrZone.name == 'sweetSpot'
                                ? FitxColors.success
                                : FitxColors.textSecondary),
                      ),
                      if (cardioLedger.profile.isMaintainConvention)
                        const MinimalTag(
                          '150 min/wk Industry Convention',
                          color: FitxColors.secondary,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],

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
                  if (nextSession.hybridGuidanceNotes.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: FitxColors.secondary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: FitxColors.secondary.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: nextSession.hybridGuidanceNotes
                            .map(
                              (note) => Padding(
                                padding: const EdgeInsets.only(bottom: 3),
                                child: Text(
                                  '• $note',
                                  style: const TextStyle(
                                    color: FitxColors.textPrimary,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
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
                                '${item.exercise.primaryMuscle.label}'
                                '${item.ladderStatus != null ? ' · Tier ${item.ladderStatus!.currentTier}/${item.ladderStatus!.maxTier}' : ''}'
                                ' · ${item.progressionReason}',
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

          // FLEXIBILITY & MOBILITY MODULE (Afonso 2024/2025, Thomas 2024, Medeiros)
          if (flexLedger != null) ...[
            SectionLabel(
              'Flexibility & Mobility Dose',
              trailing: MinimalTag(
                flexLedger.isRequired ? 'Required' : 'Optional',
                color: flexLedger.isRequired
                    ? FitxColors.secondary
                    : FitxColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            FitxCard(
              borderColor: flexLedger.isRequired
                  ? FitxColors.secondary.withValues(alpha: 0.6)
                  : FitxColors.border,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '2–4 min passive static holds post-workout when warm · ≥2×/wk (≥2 wks for chronic ROM) · capped at 10 min/wk per muscle.',
                    style: TextStyle(
                      color: FitxColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  if (flexLedger.isBodyweightGapNotice) ...[
                    const SizedBox(height: 6),
                    const Text(
                      'Home / bodyweight-only note: Unloaded bodyweight resistance alone does not drive joint ROM gains — treat post-workout stretching as non-optional.',
                      style: TextStyle(
                        color: FitxColors.secondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      MinimalTag(
                        '${(flexLedger.totalSecondsThisWeek / 60).toStringAsFixed(1)} min stretched this wk',
                        color: FitxColors.primary,
                      ),
                      MinimalTag(
                        '${flexLedger.musclesMeetingMinFrequency}/12 muscles ≥2×/wk',
                      ),
                    ],
                  ),
                  if (nextSession != null &&
                      nextSession.suggestedMuscles.isNotEmpty) ...[
                    const Divider(height: 18),
                    ...nextSession.suggestedMuscles.take(3).map((m) {
                      final item = flexLedger.forMuscle(m.ledger.muscleGroup);
                      final recSec =
                          FlexibilityCalc.recommendSessionDurationSeconds(
                        item: item,
                      );
                      final loggedMin =
                          (item.loggedSecondsThisWeek / 60).toStringAsFixed(1);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '• ${m.ledger.muscleGroup.label}: '
                          '${recSec == 0 ? '10 min/wk cap reached — skip extra stretching' : '${(recSec / 60).toStringAsFixed(0)} min passive hold ($loggedMin/10.0 min wk)'}',
                          style: const TextStyle(
                            color: FitxColors.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],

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
                      Expanded(
                        child: MetricValue(
                          label: 'Daily Intake & Macros',
                          value:
                              '${nutrition.target.caloriesKcal.round()} kcal',
                          valueColor: FitxColors.primary,
                          subtitle:
                              '${nutrition.target.proteinGrams.round()}g protein / '
                              '${nutrition.target.carbGrams.round()}g carbs / '
                              '${nutrition.target.fatGrams.round()}g fat',
                        ),
                      ),
                      const SizedBox(width: 8),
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
        ],
      ),
    );
  }
}

class _PlanHorizonToggle extends StatelessWidget {
  const _PlanHorizonToggle({
    required this.horizon,
    required this.onChanged,
  });

  final _PlanHorizon horizon;
  final ValueChanged<_PlanHorizon> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: FitxColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: FitxColors.border),
      ),
      child: Row(
        children: [
          _buildSegment(
            label: 'Weekly Plan',
            selected: horizon == _PlanHorizon.weekly,
            onTap: () => onChanged(_PlanHorizon.weekly),
          ),
          _buildSegment(
            label: 'Monthly Plan (4 Wks)',
            selected: horizon == _PlanHorizon.monthly,
            onTap: () => onChanged(_PlanHorizon.monthly),
          ),
        ],
      ),
    );
  }

  Widget _buildSegment({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: selected ? FitxColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected
                    ? FitxColors.textPrimary
                    : FitxColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthlyPlanView extends StatelessWidget {
  const _MonthlyPlanView({
    required this.profile,
    required this.goal,
    required this.plan,
    required this.ledgers,
    required this.cardioLedger,
    required this.nutrition,
    required this.sessions,
    required this.extraActivities,
    required this.checkpoints,
    required this.weekStart,
    required this.onSelectMuscle,
  });

  final UserProfile profile;
  final Goal goal;
  final ComputedPlan? plan;
  final List<MuscleLedger> ledgers;
  final CardioLedger? cardioLedger;
  final ({
    NutritionTarget target,
    double proteinPerKg,
    NutritionFoodGuidance guidance,
  })? nutrition;
  final List<SessionLog> sessions;
  final List<ExtraActivityLog> extraActivities;
  final List<PlanCheckpoint> checkpoints;
  final DateTime weekStart;
  final ValueChanged<MuscleLedger> onSelectMuscle;

  @override
  Widget build(BuildContext context) {
    final monthEnd = weekStart.add(const Duration(days: 27));
    final currentWeekNum = math.max(
      1,
      (weekStart.difference(AdaptiveScheduler.dateOnly(profile.startDate)).inDays ~/ 7) +
          1,
    );
    final rolling28Start = weekStart.subtract(const Duration(days: 21));
    final rolling28End = weekStart.add(const Duration(days: 7));

    final monthlyResistanceSets = ledgers.fold<double>(
      0.0,
      (sum, l) => sum + (l.targetSets * 4),
    );
    final monthlyLogged28d = ledgers.fold<double>(
      0.0,
      (sum, l) =>
          sum +
          _loggedSetsInWindow(
            muscle: l.muscleGroup,
            windowStart: rolling28Start,
            windowEnd: rolling28End,
            sessions: sessions,
            extraActivities: extraActivities,
          ),
    );

    final allCheckpoints =
        checkpoints.isNotEmpty ? checkpoints : (plan?.checkpoints ?? const []);
    final upcoming4 = allCheckpoints
        .where(
          (c) =>
              c.weekNumber >= currentWeekNum &&
              c.weekNumber < currentWeekNum + 4,
        )
        .toList();
    final breaksInMonth = (plan?.dietBreaks ?? const <DietBreakWindow>[])
        .where(
          (b) =>
              b.startWeek >= currentWeekNum &&
              b.startWeek < currentWeekNum + 4,
        )
        .toList();

    final weeklyDeltaKg = plan?.weeklyWeightChangeKg ?? 0.0;
    final prevCpWeight = allCheckpoints
        .where((c) => c.weekNumber == currentWeekNum - 1)
        .map((c) => c.projectedWeightKg)
        .firstOrNull;
    final baselineStartKg = prevCpWeight ??
        (upcoming4.isNotEmpty
            ? upcoming4.first.projectedWeightKg -
                (upcoming4.first.isMaintenanceBreak ? 0.0 : weeklyDeltaKg)
            : profile.weightKg);
    final projected4WkDelta = upcoming4.isNotEmpty
        ? upcoming4.last.projectedWeightKg - baselineStartKg
        : weeklyDeltaKg * 4;

    final sortedByTarget = [...ledgers]
      ..sort((a, b) => b.targetSets.compareTo(a.targetSets));

    final cardioProfile = cardioLedger?.profile ?? plan?.conditioningProfile;
    final monthlyCardioTarget = (cardioProfile?.weeklyTargetSessions ?? 0) * 4;
    final monthlyMaxHiit = (cardioProfile?.maxHighIntensityPerWeek ?? 0) * 4;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. 4-WEEK BLOCK SUMMARY
        FitxCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '4-Week Plan · Weeks $currentWeekNum–${currentWeekNum + 3}',
                          style: const TextStyle(
                            color: FitxColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${FitxFormatters.shortDate(weekStart)} – ${FitxFormatters.shortDate(monthEnd)}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  MinimalTag(goal.bodyTypePreset.label),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: MetricValue(
                      label: '4-Wk Volume',
                      value: '${FitxFormatters.setsCount(monthlyResistanceSets)} sets',
                      subtitle: '${profile.trainingDaysPerWeek * 4} resistance days',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: MetricValue(
                      label: '4-Wk Weight Δ',
                      value: UnitConverter.formatWeightDelta(
                        projected4WkDelta,
                        profile.unitPreference,
                      ),
                      valueColor: FitxColors.secondary,
                      subtitle: plan == null
                          ? 'Deterministic rate'
                          : '${plan!.projectedWeeks} wks total goal',
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              Text(
                'Rolling 28-day completed volume: ${FitxFormatters.setsCount(monthlyLogged28d)} sets across all muscle groups.',
                style: const TextStyle(
                  color: FitxColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 2. MONTHLY CONDITIONING PLAN
        if (cardioProfile != null) ...[
          const SectionLabel('4-Week Conditioning & Cardio Target'),
          const SizedBox(height: 8),
          FitxCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${cardioProfile.cardioPriority.label} Priority · ${cardioProfile.frequencyRangeLabel}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    MinimalTag(
                      '$monthlyCardioTarget sessions / 4 wks',
                      color: FitxColors.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  cardioProfile.guidanceNote,
                  style: const TextStyle(
                    color: FitxColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    MinimalTag(
                      monthlyMaxHiit == 0
                          ? 'Zone 2 / Low Intensity Only'
                          : 'Max $monthlyMaxHiit high-intensity / 4 wks',
                    ),
                    if (cardioLedger != null)
                      MinimalTag(
                        '28d avg load: ${cardioLedger!.chronic28DayWeeklyAvgLoad.round()} AU/wk',
                      ),
                    if (cardioProfile.isMaintainConvention)
                      const MinimalTag(
                        '600 min / 4 wks (150m/wk)',
                        color: FitxColors.secondary,
                      ),
                    if (goal.goalType == GoalType.hybrid)
                      const MinimalTag(
                        'Tighter Deloads: Every 4–6 Wks',
                        color: FitxColors.secondary,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],

        // 3. MONTHLY NUTRITION & DIET BREAK SCHEDULE
        if (nutrition != null) ...[
          const SectionLabel('Monthly Nutrition & Refeed Cadence'),
          const SizedBox(height: 8),
          FitxCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: MetricValue(
                        label: 'Daily Budget (${goal.goalType.label})',
                        value:
                            '${nutrition!.target.caloriesKcal.round()} kcal / day',
                        valueColor: FitxColors.primary,
                        subtitle:
                            '~${(nutrition!.target.caloriesKcal * 28).round()} kcal / 28-day block · '
                            '${nutrition!.target.proteinGrams.round()}P / '
                            '${nutrition!.target.carbGrams.round()}C / '
                            '${nutrition!.target.fatGrams.round()}F',
                      ),
                    ),
                    const SizedBox(width: 8),
                    MinimalTag(nutrition!.target.dietType.label),
                  ],
                ),
                if (breaksInMonth.isNotEmpty) ...[
                  const Divider(height: 18),
                  ...breaksInMonth.map((b) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          'Scheduled Diet Break: Week ${b.startWeek} (${b.durationWeeks} wk at maintenance TDEE) to support adherence & metabolism.',
                          style: const TextStyle(
                            color: FitxColors.secondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],

        // 4. 4-WEEK MILESTONE CHECKPOINTS
        const SectionLabel('Next 4 Weekly Checkpoints'),
        const SizedBox(height: 8),
        FitxCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (upcoming4.isEmpty)
                const Text(
                  'Log measurements or rebuild your goal to populate 4-week checkpoints.',
                  style: TextStyle(color: FitxColors.textSecondary, fontSize: 12.5),
                )
              else
                ...upcoming4.map((cp) {
                  final offsetWeeks = cp.weekNumber - currentWeekNum;
                  final cpStart = weekStart.add(Duration(days: offsetWeeks * 7));
                  final cpEnd = cpStart.add(const Duration(days: 6));
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Week ${cp.weekNumber} · ${FitxFormatters.shortDate(cpStart)} – ${FitxFormatters.shortDate(cpEnd)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              if (cp.projectedKeyLift != null)
                                Text(
                                  'Proj. weight ${UnitConverter.formatWeight(cp.projectedWeightKg, profile.unitPreference)} · Key lift ~${UnitConverter.formatWeight(cp.projectedKeyLift!, profile.unitPreference)}',
                                  style: const TextStyle(
                                    color: FitxColors.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                )
                              else
                                Text(
                                  'Projected weight ${UnitConverter.formatWeight(cp.projectedWeightKg, profile.unitPreference)}',
                                  style: const TextStyle(
                                    color: FitxColors.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        MinimalTag(
                          cp.isMaintenanceBreak
                              ? 'Diet Break'
                              : (cp.isDeload ? 'Deload (4–6 wk)' : cp.phaseLabel),
                          color: (cp.isMaintenanceBreak || cp.isDeload)
                              ? FitxColors.secondary
                              : FitxColors.textPrimary,
                        ),
                      ],
                    ),
                  );
                }),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.go('/progress?tab=1'),
                      child: const Text('Transformation Map'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.push('/plan/simulator'),
                      child: const Text('What-If Simulator'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 5. 4-WEEK PER-MUSCLE VOLUME TARGETS
        const SectionLabel('4-Week Muscle Volume Targets (Tap for History)'),
        const SizedBox(height: 8),
        ...sortedByTarget.map((ledger) {
          final target28 = ledger.targetSets * 4;
          final logged28 = _loggedSetsInWindow(
            muscle: ledger.muscleGroup,
            windowStart: rolling28Start,
            windowEnd: rolling28End,
            sessions: sessions,
            extraActivities: extraActivities,
          );
          final ratio = target28 <= 0 ? 1.0 : (logged28 / target28).clamp(0.0, 1.0);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FitxCard(
              padding: const EdgeInsets.all(14),
              onTap: () => onSelectMuscle(ledger),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          ledger.muscleGroup.label,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Text(
                        '${FitxFormatters.setsCount(target28)} sets / 4 wks '
                        '(${FitxFormatters.setsCount(ledger.targetSets)}/wk)',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                          color: FitxColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: ratio,
                    backgroundColor: FitxColors.surfaceElevated,
                    color: ratio >= 1.0 ? FitxColors.success : FitxColors.accent,
                    minHeight: 5,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Last 28d logged: ${FitxFormatters.setsCount(logged28)} sets '
                    '(${(ratio * 100).round()}% of 4-week target)',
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
      ],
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
      final totalSets = _loggedSetsInWindow(
        muscle: ledger.muscleGroup,
        windowStart: wStart,
        windowEnd: wEnd,
        sessions: sessions,
        extraActivities: extraActivities,
      );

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
