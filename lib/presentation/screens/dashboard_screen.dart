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
/// Athlete-first flagship layout: rolling 7-day momentum strip, active alerts,
/// crimson workout centerpiece with live exercise preview, balanced fueling &
/// adherence bento, and full-width rolling weight curve.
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

    final currentWeek =
        (now.difference(profile.startDate).inDays ~/ 7) + 1;
    final alertCount = skipAlerts.length + plateauAlerts.length;

    final suggested = nextSession?.suggestedMuscles ?? const [];
    final focusTitle = suggested.isEmpty
        ? 'Targets Complete'
        : suggested
            .take(2)
            .map((e) => e.ledger.muscleGroup.label)
            .join(' & ');

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 98),
          children: [
            // 0. TOP GREETING & QUICK ACTIONS
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name != null ? 'FitX · ${profile.name}' : 'FitX',
                        style: const TextStyle(
                          fontSize: 29,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1.0,
                          height: 1.08,
                          color: FitxColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: FitxColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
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

            // 1. 7-DAY ROLLING MOMENTUM STRIP
            _RollingWeekStrip(
              weekStart: weekStart,
              now: now,
              statuses: dailyStatuses,
              consistency: consistency,
            ),
            const SizedBox(height: 16),

            // 2. ACTIVE ALERTS STRIP (Amber secondary reserved strictly for alerts)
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
                final isEscalated = alert.severity == SkipAlertSeverity.escalated;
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

            // 3. HERO WORKOUT CENTERPIECE (With Prescribed Exercise Preview)
            _WorkoutHeroCard(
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
              loggedSets: loggedSets,
              targetSets: targetSets,
              weeklyVolumePct: weeklyVolumePct,
              exercises: prescribedExercises,
              unitPreference: profile.unitPreference,
              onStartWorkout: () => context.go('/log'),
              onViewPlan: () => context.go('/plan'),
            ),
            const SizedBox(height: 14),

            // 4. SPACIOUS 2-CARD BENTO ROW (DAILY FUELING | ADHERENCE & COMPOSITIONS)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 11,
                    child: _BentoSurface(
                      onTap: () => context.go('/plan'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                  letterSpacing: 1.0,
                                ),
                              ),
                              Text(
                                goal.dietType.label,
                                style: const TextStyle(
                                  color: FitxColors.primary,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '${nutrition.target.caloriesKcal.round()}',
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.9,
                                  color: FitxColors.textPrimary,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'kcal',
                                style: TextStyle(
                                  color: FitxColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _CompactMacroBar(
                            label: 'Protein',
                            grams: nutrition.target.proteinGrams,
                            color: FitxColors.primary,
                            maxGrams: math.max(
                              nutrition.target.proteinGrams,
                              math.max(
                                nutrition.target.carbGrams,
                                nutrition.target.fatGrams,
                              ),
                            ),
                          ),
                          const SizedBox(height: 7),
                          _CompactMacroBar(
                            label: 'Carbs',
                            grams: nutrition.target.carbGrams,
                            color: FitxColors.textSecondary,
                            maxGrams: math.max(
                              nutrition.target.proteinGrams,
                              math.max(
                                nutrition.target.carbGrams,
                                nutrition.target.fatGrams,
                              ),
                            ),
                          ),
                          const SizedBox(height: 7),
                          _CompactMacroBar(
                            label: 'Fats',
                            grams: nutrition.target.fatGrams,
                            color: FitxColors.secondary,
                            maxGrams: math.max(
                              nutrition.target.proteinGrams,
                              math.max(
                                nutrition.target.carbGrams,
                                nutrition.target.fatGrams,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 9,
                    child: _BentoSurface(
                      onTap: () => context.go('/progress'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'CONSISTENCY',
                            style: TextStyle(
                              color: FitxColors.textMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 6),
                          FitxTelemetryRing(
                            progress: consistency,
                            centerValue: '${(consistency * 100).round()}%',
                            caption: '30 DAYS',
                            accentColor: consistency >= 0.8
                                ? FitxColors.success
                                : FitxColors.primary,
                            size: 80,
                            strokeWidth: 5.5,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              latestBf != null
                                  ? '${latestBf.bodyFatPercent.toStringAsFixed(1)}% BF'
                                  : '${profile.trainingDaysPerWeek}d / week',
                              style: const TextStyle(
                                color: FitxColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 5. FULL-WIDTH WEIGHT TRAJECTORY CARD (Spacious wide curve)
            _BentoSurface(
              onTap: () => context.go('/progress'),
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '7-DAY WEIGHT TRAJECTORY',
                        style: TextStyle(
                          color: FitxColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            'Biometrics',
                            style: TextStyle(
                              color: FitxColors.textSecondary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(width: 2),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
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
                          fontSize: 26,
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
                  const SizedBox(height: 12),
                  WeightSparkline(points: rollingPoints, height: 82),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RollingWeekStrip extends StatelessWidget {
  const _RollingWeekStrip({
    required this.weekStart,
    required this.now,
    required this.statuses,
    required this.consistency,
  });

  final DateTime weekStart;
  final DateTime now;
  final List<DailyMuscleStatus> statuses;
  final double consistency;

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

          Color fill;
          Color border;
          Color labelColor;
          Widget inner;

          if (trained) {
            fill = FitxColors.primary;
            border = FitxColors.primary;
            labelColor = FitxColors.textPrimary;
            inner = const Icon(
              Icons.check_rounded,
              size: 13,
              color: FitxColors.textPrimary,
            );
          } else if (partial) {
            fill = FitxColors.secondary.withValues(alpha: 0.25);
            border = FitxColors.secondary;
            labelColor = FitxColors.secondary;
            inner = Text(
              '${day.day}',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: FitxColors.secondary,
              ),
            );
          } else if (isToday) {
            fill = FitxColors.primary.withValues(alpha: 0.14);
            border = FitxColors.primary;
            labelColor = FitxColors.textPrimary;
            inner = Text(
              '${day.day}',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: FitxColors.textPrimary,
              ),
            );
          } else {
            fill = Colors.white.withValues(alpha: 0.035);
            border = Colors.transparent;
            labelColor = FitxColors.textMuted;
            inner = Text(
              '${day.day}',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: FitxColors.textMuted,
              ),
            );
          }

          return Column(
            children: [
              Text(
                _weekdays[(day.weekday - 1).clamp(0, 6)],
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                  color: labelColor,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: fill,
                  border: Border.all(color: border, width: 1.4),
                  boxShadow: trained
                      ? [
                          BoxShadow(
                            color: FitxColors.primary.withValues(alpha: 0.28),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
                child: Center(child: inner),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _WorkoutHeroCard extends StatelessWidget {
  const _WorkoutHeroCard({
    required this.focusTitle,
    required this.extraMusclesCount,
    required this.equipment,
    required this.onToggleEquipment,
    required this.loggedSets,
    required this.targetSets,
    required this.weeklyVolumePct,
    required this.exercises,
    required this.unitPreference,
    required this.onStartWorkout,
    required this.onViewPlan,
  });

  final String focusTitle;
  final int extraMusclesCount;
  final EquipmentContext equipment;
  final VoidCallback onToggleEquipment;
  final double loggedSets;
  final double targetSets;
  final double weeklyVolumePct;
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
            Color(0xFF281214),
            Color(0xFF151213),
            Color(0xFF101012),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: FitxColors.primary.withValues(alpha: 0.12),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Stack(
          children: [
            Positioned(
              right: -36,
              top: -42,
              child: IgnorePointer(
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        FitxColors.primary.withValues(alpha: 0.25),
                        FitxColors.primary.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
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
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                              const SizedBox(height: 6),
                              Text(
                                preview.isEmpty
                                    ? 'Rolling weekly targets met — rest or light work.'
                                    : '${loggedSets.round()} of ${targetSets.round()} weekly sets complete',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: FitxColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        FitxTelemetryRing(
                          progress: weeklyVolumePct,
                          centerValue: '${(weeklyVolumePct * 100).round()}%',
                          caption: 'WEEK VOL',
                          accentColor: FitxColors.primary,
                          size: 76,
                          strokeWidth: 5.5,
                        ),
                      ],
                    ),
                    if (preview.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.28),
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
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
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
                                  color:
                                      FitxColors.primary.withValues(alpha: 0.30),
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
                              icon:
                                  const Icon(Icons.play_arrow_rounded, size: 20),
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
          ],
        ),
      ),
    );
  }
}

class _CompactMacroBar extends StatelessWidget {
  const _CompactMacroBar({
    required this.label,
    required this.grams,
    required this.color,
    required this.maxGrams,
  });

  final String label;
  final double grams;
  final Color color;
  final double maxGrams;

  @override
  Widget build(BuildContext context) {
    final ratio = maxGrams <= 0 ? 0.0 : (grams / maxGrams).clamp(0.08, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: FitxColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${grams.round()}g',
              style: const TextStyle(
                fontSize: 11.5,
                color: FitxColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 4.5,
            child: LinearProgressIndicator(
              value: ratio,
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
      ],
    );
  }
}

class _BentoSurface extends StatelessWidget {
  const _BentoSurface({
    required this.child,
    this.padding = const EdgeInsets.all(16),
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
        borderRadius: BorderRadius.circular(20),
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
        borderRadius: BorderRadius.circular(20),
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
          side: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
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
