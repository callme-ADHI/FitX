import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/calc/adaptive_scheduler.dart';
import '../../domain/calc/plan_calc.dart';
import '../../domain/calc/strength_calc.dart';
import '../../domain/calc/unit_converter.dart';
import '../../domain/models/entities.dart';
import '../../domain/models/enums.dart';
import '../widgets/fitx_components.dart';
import '../widgets/weight_trend_chart.dart';

/// Screen 3: Dashboard (Home).
/// Open obsidian command canvas featuring a giant Chrono Twin-Arc dial,
/// rolling 7-day momentum strip, active alerts, workout launchpad with live
/// exercise preview, segmented macro donut ring, and wide weight trajectory.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileStreamProvider).valueOrNull;
    final goal = ref.watch(goalStreamProvider).valueOrNull;
    final nutrition = ref.watch(effectiveNutritionProvider);
    final nextSession = ref.watch(nextSessionRecommendationProvider);
    final prescribedExercises = ref.watch(suggestedSessionExercisesProvider);
    final ledgers = ref.watch(ledgersStreamProvider).valueOrNull ?? [];
    final dailyStatuses = ref.watch(dailyStatusesStreamProvider).valueOrNull ?? [];
    final skipAlerts = ref.watch(skipAlertsStreamProvider).valueOrNull ?? [];
    final plateauAlerts =
        (ref.watch(plateauAlertsStreamProvider).valueOrNull ?? [])
            .where((a) => a.status == PlateauAlertStatus.pendingConfirmation)
            .toList();
    final consistency = ref.watch(consistencyScoreProvider);
    final weights = ref.watch(weightEntriesStreamProvider).valueOrNull ?? [];
    final latestBf = ref.watch(latestBodyFatProvider);
    final equipment = ref.watch(effectiveEquipmentContextProvider);

    if (profile == null || goal == null || nutrition == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final now = DateTime.now();
    final weekStart = AdaptiveScheduler.rollingWeekStart(
      userStartDate: profile.startDate,
      forDate: now,
    );

    final rollingPoints = StrengthCalc.computeRollingWeightSeries(weights);
    final latestRollingAvg = rollingPoints.isEmpty
        ? profile.weightKg
        : rollingPoints.last.rolling7DayAvgKg;
    final startWeight =
        weights.isNotEmpty ? weights.first.weightKg : profile.weightKg;
    final weightDelta = latestRollingAvg - startWeight;

    double loggedSets = 0;
    double targetSets = 0;
    for (final l in ledgers) {
      if (l.effectiveTargetSets > 0) {
        loggedSets += math.min(l.totalLoggedSets, l.effectiveTargetSets);
        targetSets += l.effectiveTargetSets;
      }
    }
    final weeklyVolumePct =
        targetSets <= 0 ? 0.0 : (loggedSets / targetSets).clamp(0.0, 1.0);

    final currentWeek = (now.difference(profile.startDate).inDays ~/ 7) + 1;
    final alertCount = skipAlerts.length + plateauAlerts.length;

    final suggested = nextSession?.suggestedMuscles ?? const [];
    final focusTitle = suggested.isEmpty
        ? 'Targets Complete'
        : suggested
            .take(2)
            .map((e) => e.ledger.muscleGroup.label)
            .join(' & ');

    return Scaffold(
      body: Stack(
        children: [
          // Top atmospheric crimson radial spotlight bleeding cleanly into #0A0A0A
          Positioned(
            top: -90,
            left: -40,
            right: -40,
            height: 380,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.2),
                    radius: 0.95,
                    colors: [
                      FitxColors.primary.withValues(alpha: 0.22),
                      FitxColors.primaryVariant.withValues(alpha: 0.08),
                      FitxColors.background.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 104),
              children: [
                // 0. TOP GREETING BAR
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.name != null
                                ? 'FitX · ${profile.name}'
                                : 'FitX',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.0,
                              color: FitxColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Week $currentWeek · ${goal.goalType.label}',
                            style: const TextStyle(
                              color: FitxColors.textSecondary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _CircleActionButton(
                      tooltip: 'Extra Activity Quick-Log',
                      icon: Icons.bolt_rounded,
                      onTap: () => context.go('/log/extra'),
                    ),
                    const SizedBox(width: 8),
                    _CircleActionButton(
                      tooltip: 'Open Alerts',
                      icon: Icons.notifications_none_rounded,
                      badgeCount: alertCount,
                      onTap: () => context.go('/alerts'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 1. HERO CHRONO DIAL + HAIRLINE TRIO (Borderless focal anchor)
                Center(
                  child: FitxChronoDial(
                    volumeProgress: weeklyVolumePct,
                    consistencyProgress: consistency,
                    setsLabel: targetSets > 0
                        ? '${loggedSets.round()} / ${targetSets.round()} sets'
                        : '${profile.trainingDaysPerWeek}d / wk plan',
                    size: 184,
                  ),
                ),
                const SizedBox(height: 8),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _HairlineStat(
                          label: 'CONSISTENCY',
                          value: '${(consistency * 100).round()}%',
                          accent: consistency >= 0.8
                              ? FitxColors.success
                              : FitxColors.secondary,
                          onTap: () => context.go('/progress'),
                        ),
                      ),
                      const VerticalDivider(
                        color: FitxColors.borderSubtle,
                        thickness: 1,
                        width: 1,
                        indent: 6,
                        endIndent: 6,
                      ),
                      Expanded(
                        child: _HairlineStat(
                          label: 'WEIGHT',
                          value: UnitConverter.formatWeight(
                            latestRollingAvg,
                            profile.unitPreference,
                          ),
                          accent: FitxColors.textPrimary,
                          onTap: () => context.go('/progress'),
                        ),
                      ),
                      const VerticalDivider(
                        color: FitxColors.borderSubtle,
                        thickness: 1,
                        width: 1,
                        indent: 6,
                        endIndent: 6,
                      ),
                      Expanded(
                        child: _HairlineStat(
                          label: 'DAILY FUEL',
                          value: '${nutrition.target.caloriesKcal.round()}',
                          unitSuffix: 'kcal',
                          accent: FitxColors.primary,
                          onTap: () => context.go('/plan'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 2. 7-DAY ROLLING MOMENTUM BARS
                _RollingMomentumRow(
                  weekStart: weekStart,
                  now: now,
                  statuses: dailyStatuses,
                ),
                const SizedBox(height: 18),

                // 3. ACTIVE ALERTS (Amber secondary spine when active)
                if (plateauAlerts.isNotEmpty || skipAlerts.isNotEmpty) ...[
                  ...plateauAlerts.map((alert) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _AmberAlertCard(
                        title: alert.isOvertraining
                            ? 'Overtraining · ${alert.muscleGroupOrLift}'
                            : 'Plateau · ${alert.muscleGroupOrLift}',
                        badge: alert.isOvertraining ? 'Urgent' : 'Deload',
                        body: alert.notes ??
                            'Stagnation detected — confirm a 5–7 day active deload.',
                        trailingAction: TextButton(
                          onPressed: () => context.go('/alerts'),
                          child: const Text(
                            'All alerts',
                            style: TextStyle(
                              color: FitxColors.danger,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        actions: Row(
                          children: [
                            Expanded(
                              child: _TonalButton(
                                label: 'Dismiss',
                                onTap: () => ref
                                    .read(repositoryProvider)
                                    .respondToPlateauAlert(
                                      alert: alert,
                                      confirmDeload: false,
                                    ),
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
                      ),
                    );
                  }),
                  ...skipAlerts.map((alert) {
                    final isEscalated =
                        alert.severity == SkipAlertSeverity.escalated;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _AmberAlertCard(
                        onTap: () => context.go('/alerts'),
                        title: 'Skip Pattern · ${alert.muscleGroup.label}',
                        badge: alert.severity.label,
                        body: isEscalated
                            ? 'Missed ${(alert.missRateLast14Days * 100).round()}% of scheduled opportunities over 14d.'
                            : 'Missed ${alert.missesLast7Days}× in 7d (${alert.consecutiveMisses} consecutive).',
                      ),
                    );
                  }),
                  const SizedBox(height: 6),
                ],

                // 4. WORKOUT LAUNCHPAD CARD (Action Focus + Live Exercises)
                _WorkoutLaunchpadCard(
                  focusTitle: focusTitle,
                  extraMusclesCount: math.max(0, suggested.length - 2),
                  equipment: equipment,
                  onToggleEquipment: () {
                    final next = equipment == EquipmentContext.gym
                        ? EquipmentContext.home
                        : EquipmentContext.gym;
                    ref
                        .read(sessionEquipmentProvider.notifier)
                        .selectForSession(next);
                  },
                  exercises: prescribedExercises,
                  unitPreference: profile.unitPreference,
                  onStartWorkout: () => context.go('/log'),
                  onViewPlan: () => context.go('/plan'),
                ),
                const SizedBox(height: 16),

                // 5. DAILY FUEL DONUT CARD (Macros + Donut Ring)
                _StudioCard(
                  onTap: () => context.go('/plan'),
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'DAILY FUEL',
                            style: TextStyle(
                              color: FitxColors.textMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Row(
                            children: [
                              _SoftPill(
                                text: goal.dietType.label,
                                color: FitxColors.primary,
                                tint: FitxColors.primary.withValues(alpha: 0.14),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 16,
                                color: FitxColors.textSecondary,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          FitxMacroDonutRing(
                            calories: nutrition.target.caloriesKcal,
                            proteinGrams: nutrition.target.proteinGrams,
                            carbGrams: nutrition.target.carbGrams,
                            fatGrams: nutrition.target.fatGrams,
                            size: 112,
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _MacroDetailLine(
                                  label: 'Protein',
                                  grams: nutrition.target.proteinGrams,
                                  color: FitxColors.primary,
                                  note:
                                      '${nutrition.proteinPerKg.toStringAsFixed(1)} g/kg',
                                ),
                                const SizedBox(height: 11),
                                _MacroDetailLine(
                                  label: 'Carbs',
                                  grams: nutrition.target.carbGrams,
                                  color: FitxColors.textSecondary,
                                ),
                                const SizedBox(height: 11),
                                _MacroDetailLine(
                                  label: 'Fats',
                                  grams: nutrition.target.fatGrams,
                                  color: FitxColors.secondary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 6. FULL-WIDTH WEIGHT TRAJECTORY WAVE CARD
                _StudioCard(
                  onTap: () => context.go('/progress'),
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '7-DAY WEIGHT TRAJECTORY',
                            style: TextStyle(
                              color: FitxColors.textMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Row(
                            children: [
                              if (latestBf != null) ...[
                                _SoftPill(
                                  text:
                                      '${latestBf.bodyFatPercent.toStringAsFixed(1)}% BF',
                                  color: FitxColors.secondary,
                                  tint: FitxColors.secondary
                                      .withValues(alpha: 0.14),
                                ),
                                const SizedBox(width: 6),
                              ],
                              const Icon(
                                Icons.north_east_rounded,
                                size: 15,
                                color: FitxColors.textSecondary,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            UnitConverter.formatWeight(
                              latestRollingAvg,
                              profile.unitPreference,
                            ),
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              color: FitxColors.textPrimary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(width: 10),
                          _SoftPill(
                            text:
                                '${weightDelta >= 0 ? '+' : ''}${UnitConverter.formatWeight(weightDelta, profile.unitPreference)} vs start',
                            color: FitxColors.textSecondary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      WeightSparkline(points: rollingPoints, height: 84),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HairlineStat extends StatelessWidget {
  const _HairlineStat({
    required this.label,
    required this.value,
    this.unitSuffix,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final String value;
  final String? unitSuffix;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: FitxColors.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: accent,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (unitSuffix != null) ...[
                  const SizedBox(width: 3),
                  Text(
                    unitSuffix!,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: FitxColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RollingMomentumRow extends StatelessWidget {
  const _RollingMomentumRow({
    required this.weekStart,
    required this.now,
    required this.statuses,
  });

  final DateTime weekStart;
  final DateTime now;
  final List<DailyMuscleStatus> statuses;

  static const _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final todayKey = FitxFormatters.dayKey(now);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF121214),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.055)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(7, (idx) {
          final day = weekStart.add(Duration(days: idx));
          final dayKey = FitxFormatters.dayKey(day);
          final isToday = dayKey == todayKey;

          final dayRecords = statuses.where(
            (s) => FitxFormatters.dayKey(s.date) == dayKey,
          );
          final trained = dayRecords.any(
            (s) => s.status == DailyMuscleStatusType.trained,
          );
          final partial = !trained &&
              dayRecords.any(
                (s) => s.status == DailyMuscleStatusType.partial,
              );

          final Color barColor;
          final double barHeight;
          if (trained) {
            barColor = FitxColors.primary;
            barHeight = 24;
          } else if (partial) {
            barColor = FitxColors.secondary;
            barHeight = 16;
          } else if (isToday) {
            barColor = FitxColors.primary.withValues(alpha: 0.35);
            barHeight = 18;
          } else {
            barColor = Colors.white.withValues(alpha: 0.08);
            barHeight = 10;
          }

          return SizedBox(
            width: 36,
            child: Column(
              children: [
                SizedBox(
                  height: 28,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: 10,
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(999),
                        border: isToday && !trained
                            ? Border.all(color: FitxColors.primary, width: 1.2)
                            : null,
                        boxShadow: trained
                            ? [
                                BoxShadow(
                                  color:
                                      FitxColors.primary.withValues(alpha: 0.4),
                                  blurRadius: 8,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _weekdays[(day.weekday - 1).clamp(0, 6)],
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                    color: isToday || trained
                        ? FitxColors.textPrimary
                        : FitxColors.textMuted,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _WorkoutLaunchpadCard extends StatelessWidget {
  const _WorkoutLaunchpadCard({
    required this.focusTitle,
    required this.extraMusclesCount,
    required this.equipment,
    required this.onToggleEquipment,
    required this.exercises,
    required this.unitPreference,
    required this.onStartWorkout,
    required this.onViewPlan,
  });

  final String focusTitle;
  final int extraMusclesCount;
  final EquipmentContext equipment;
  final VoidCallback onToggleEquipment;
  final List<PlannedSessionExercise> exercises;
  final UnitPreference unitPreference;
  final VoidCallback onStartWorkout;
  final VoidCallback onViewPlan;

  @override
  Widget build(BuildContext context) {
    final preview = exercises.take(3).toList();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: FitxColors.primary.withValues(alpha: 0.30),
          width: 1,
        ),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF231113),
            Color(0xFF151214),
            Color(0xFF101012),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: FitxColors.primary.withValues(alpha: 0.12),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "TODAY'S SESSION",
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.3,
                      color: FitxColors.textSecondary,
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: onToggleEquipment,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            equipment.label,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: FitxColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.sync_rounded,
                            size: 12,
                            color: FitxColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                extraMusclesCount > 0
                    ? '$focusTitle +$extraMusclesCount'
                    : focusTitle,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  height: 1.12,
                  color: FitxColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              if (preview.isEmpty)
                const Text(
                  'All rolling 7-day volume targets complete — enjoy active recovery or extra conditioning.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: FitxColors.textSecondary,
                    height: 1.35,
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.30),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                  child: Column(
                    children: preview.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final item = entry.value;
                      final weightLabel = item.targetWeightKg != null
                          ? ' · ${UnitConverter.formatWeight(item.targetWeightKg!, unitPreference)}'
                          : '';
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: idx == preview.length - 1 ? 0 : 9,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 3,
                              height: 16,
                              decoration: BoxDecoration(
                                color: FitxColors.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item.exercise.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: FitxColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${item.targetSets}×${item.targetRepsLabel}$weightLabel',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: FitxColors.textSecondary,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: FitxColors.primary.withValues(alpha: 0.32),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: FilledButton.icon(
                        onPressed: onStartWorkout,
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.play_arrow_rounded, size: 20),
                        label: const Text('Start Workout'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: _TonalButton(
                      label: 'Full Plan',
                      height: 48,
                      onTap: onViewPlan,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MacroDetailLine extends StatelessWidget {
  const _MacroDetailLine({
    required this.label,
    required this.grams,
    required this.color,
    this.note,
  });

  final String label;
  final double grams;
  final Color color;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: FitxColors.textPrimary,
          ),
        ),
        if (note != null) ...[
          const SizedBox(width: 6),
          Text(
            note!,
            style: const TextStyle(
              fontSize: 11,
              color: FitxColors.textMuted,
            ),
          ),
        ],
        const Spacer(),
        Text(
          '${grams.round()}g',
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: FitxColors.textPrimary,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _StudioCard extends StatelessWidget {
  const _StudioCard({
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF161619),
            Color(0xFF111113),
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
          width: 1,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

class _AmberAlertCard extends StatelessWidget {
  const _AmberAlertCard({
    required this.title,
    required this.badge,
    required this.body,
    this.trailingAction,
    this.actions,
    this.onTap,
  });

  final String title;
  final String badge;
  final String body;
  final Widget? trailingAction;
  final Widget? actions;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 3,
            decoration: const BoxDecoration(
              color: FitxColors.danger,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: FitxColors.danger,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: FitxColors.danger,
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                      _SoftPill(
                        text: badge,
                        color: FitxColors.danger,
                        tint: FitxColors.danger.withValues(alpha: 0.14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    body,
                    style: const TextStyle(
                      color: FitxColors.textSecondary,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                  if (trailingAction != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: trailingAction,
                    ),
                  if (actions != null) ...[
                    const SizedBox(height: 10),
                    actions!,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF17140D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FitxColors.danger.withValues(alpha: 0.25),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.badgeCount = 0,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0xFF161618),
        shape: CircleBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Center(
              child: Badge.count(
                count: badgeCount,
                isLabelVisible: badgeCount > 0,
                backgroundColor: FitxColors.danger,
                textColor: FitxColors.background,
                child: Icon(
                  icon,
                  size: 19,
                  color: FitxColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TonalButton extends StatelessWidget {
  const _TonalButton({
    required this.label,
    required this.onTap,
    this.height = 42,
  });

  final String label;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.075),
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: height,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                color: FitxColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SoftPill extends StatelessWidget {
  const _SoftPill({
    required this.text,
    required this.color,
    this.tint,
  });

  final String text;
  final Color color;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tint ?? Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
