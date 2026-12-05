import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/calc/strength_calc.dart';
import '../../domain/calc/unit_converter.dart';
import '../../domain/models/enums.dart';
import '../widgets/fitx_components.dart';
import '../widgets/weight_trend_chart.dart';

/// Screen 3: Dashboard (Home).
/// Surfaces active alerts first, today's adaptive suggestion, consistency score,
/// full daily nutrition breakdown (never bare calories), and 7-day rolling sparkline.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileStreamProvider).valueOrNull;
    final goal = ref.watch(goalStreamProvider).valueOrNull;
    final nutrition = ref.watch(effectiveNutritionProvider);
    final nextSession = ref.watch(nextSessionRecommendationProvider);
    final skipAlerts = ref.watch(skipAlertsStreamProvider).valueOrNull ?? [];
    final plateauAlerts =
        (ref.watch(plateauAlertsStreamProvider).valueOrNull ?? [])
            .where((a) => a.status == PlateauAlertStatus.pendingConfirmation)
            .toList();
    final consistency = ref.watch(consistencyScoreProvider);
    final weights = ref.watch(weightEntriesStreamProvider).valueOrNull ?? [];
    final equipment = ref.watch(effectiveEquipmentContextProvider);

    if (profile == null || goal == null || nutrition == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final rollingPoints = StrengthCalc.computeRollingWeightSeries(weights);
    final latestRollingAvg = rollingPoints.isEmpty
        ? profile.weightKg
        : rollingPoints.last.rolling7DayAvgKg;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          profile.name != null ? 'FitX · ${profile.name}' : 'FitX',
        ),
        actions: [
          if (skipAlerts.isNotEmpty || plateauAlerts.isNotEmpty)
            IconButton(
              tooltip: 'Open Alerts',
              onPressed: () => context.go('/alerts'),
              icon: Badge.count(
                count: skipAlerts.length + plateauAlerts.length,
                backgroundColor: FitxColors.danger,
                textColor: FitxColors.background,
                child: const Icon(Icons.notifications_none_outlined, size: 22),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        children: [
          // 1. ACTIVE ALERTS SURFACED FIRST (Amber secondary reserved for alerts)
          if (plateauAlerts.isNotEmpty || skipAlerts.isNotEmpty) ...[
            SectionLabel(
              'Active Alerts',
              trailing: GestureDetector(
                onTap: () => context.go('/alerts'),
                child: const Text(
                  'All Alerts →',
                  style: TextStyle(
                    color: FitxColors.dangerVariant,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            ...plateauAlerts.map((alert) {
              final border = alert.isOvertraining
                  ? FitxColors.danger
                  : FitxColors.dangerVariant;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FitxCard(
                  borderColor: border,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              alert.isOvertraining
                                  ? 'Overtraining Warning · ${alert.muscleGroupOrLift}'
                                  : 'Plateau Alert · ${alert.muscleGroupOrLift}',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                                color: border,
                              ),
                            ),
                          ),
                          MinimalTag(
                            alert.isOvertraining ? 'Urgent' : 'Confirm Deload',
                            color: border,
                            borderColor: border,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        alert.notes ??
                            'Stagnation detected — confirm a 5–7 day active deload.',
                        style: const TextStyle(
                          color: FitxColors.textSecondary,
                          fontSize: 12.5,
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
                              child: const Text('Apply Active Deload'),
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
              final isEscalated = alert.severity == SkipAlertSeverity.escalated;
              final color =
                  isEscalated ? FitxColors.danger : FitxColors.dangerVariant;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FitxCard(
                  borderColor: color,
                  onTap: () => context.go('/alerts'),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        isEscalated
                            ? Icons.report_outlined
                            : Icons.warning_amber_rounded,
                        color: color,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Behavioral Skip Pattern: ${alert.muscleGroup.label}',
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                MinimalTag(
                                  alert.severity.label,
                                  color: color,
                                  borderColor: color,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isEscalated
                                  ? 'Missed ${(alert.missRateLast14Days * 100).round()}% of scheduled opportunities over 14 days (>50% threshold).'
                                  : 'Marked missed ${alert.missesLast7Days}× in the last 7 days (${alert.consecutiveMisses} consecutive).',
                              style: const TextStyle(
                                color: FitxColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
          ],

          // Distinct plain Volume-Behind notice
          if (nextSession != null &&
              nextSession.volumeBehindMuscles.isNotEmpty) ...[
            FitxCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.data_usage_outlined,
                    size: 16,
                    color: FitxColors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Rolling volume balance: ${nextSession.volumeBehindMuscles.take(3).map((e) => '${e.ledger.muscleGroup.label} (${FitxFormatters.setsCount(e.deficitSets)} left)').join(' · ')}',
                      style: const TextStyle(
                        color: FitxColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // 2. TODAY'S ADAPTIVE PLAN (Red primary hero highlight)
          const SectionLabel("Today's Adaptive Session"),
          const SizedBox(height: 8),
          FitxCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Next Suggested Focus',
                      style: TextStyle(
                        color: FitxColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        final next = equipment == EquipmentContext.gym
                            ? EquipmentContext.home
                            : EquipmentContext.gym;
                        ref
                            .read(sessionEquipmentProvider.notifier)
                            .selectForSession(next);
                      },
                      child: MinimalTag(
                        'Context: ${equipment.label} ↻',
                        color: FitxColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (nextSession == null || nextSession.suggestedMuscles.isEmpty)
                  const Text(
                    'All rolling weekly targets are caught up.',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: nextSession.suggestedMuscles.map((item) {
                      final recSets = nextSession
                              .recommendedSetsPerMuscle[item.ledger.muscleGroup] ??
                          3;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: FitxColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: FitxColors.primary.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          '${item.ledger.muscleGroup.label} · ~$recSets sets',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: FitxColors.primary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => context.go('/log'),
                        child: const Text('Start Session'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () => context.go('/plan'),
                      child: const Text('Full Plan'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. CONSISTENCY & FULL NUTRITION TARGET (Red primary key metric, never bare calories)
          Row(
            children: [
              Expanded(
                child: FitxCard(
                  child: MetricValue(
                    label: '30d Consistency',
                    value: '${(consistency * 100).round()}%',
                    subtitle: '${profile.trainingDaysPerWeek}d/wk target',
                    valueColor: consistency >= 0.8
                        ? FitxColors.success
                        : FitxColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FitxCard(
                  onTap: () => context.go('/plan'),
                  child: MetricValue(
                    label: 'Nutrition (${goal.dietType.label})',
                    value: '${nutrition.target.caloriesKcal.round()} kcal',
                    valueColor: FitxColors.primary,
                    subtitle:
                        '${nutrition.target.proteinGrams.round()}g P / ${nutrition.target.carbGrams.round()}g C / ${nutrition.target.fatGrams.round()}g F',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 4. QUICK TREND SPARKLINE
          SectionLabel(
            '7-Day Weight Trend',
            trailing: GestureDetector(
              onTap: () => context.go('/progress'),
              child: const Text(
                'Details →',
                style: TextStyle(
                  color: FitxColors.primary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          FitxCard(
            onTap: () => context.go('/progress'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      UnitConverter.formatWeight(
                        latestRollingAvg,
                        profile.unitPreference,
                      ),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.5,
                      ),
                    ),
                    MinimalTag(goal.goalType.label),
                  ],
                ),
                const SizedBox(height: 10),
                WeightSparkline(points: rollingPoints),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
