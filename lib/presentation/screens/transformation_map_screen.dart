import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/calc/unit_converter.dart';
import '../widgets/fitx_components.dart';

/// Screen 4: Transformation Map (embeddable inside Progress tab or standalone).
class TransformationMapScreen extends StatelessWidget {
  const TransformationMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transformation Map')),
      body: const TransformationMapBody(),
    );
  }
}

class TransformationMapBody extends ConsumerWidget {
  const TransformationMapBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileStreamProvider).valueOrNull;
    final goal = ref.watch(goalStreamProvider).valueOrNull;
    final checkpoints = ref.watch(checkpointsStreamProvider).valueOrNull ?? [];
    final plan = ref.watch(computedPlanProvider);

    if (profile == null || goal == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final displayCheckpoints =
        checkpoints.isNotEmpty ? checkpoints : (plan?.checkpoints ?? const []);
    final currentWeek =
        (DateTime.now().difference(profile.startDate).inDays ~/ 7)
            .clamp(0, 999);
    final totalWeeks = displayCheckpoints.isEmpty
        ? 1
        : displayCheckpoints.last.weekNumber.clamp(1, 999);
    final routeProgress = (currentWeek / totalWeeks).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 96),
      children: [
        FitxHeroSurface(
          accentColor: FitxColors.primary,
          borderRadius: 20,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TRANSFORMATION ROUTE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: FitxColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      goal.goalType.label,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                        color: FitxColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Week $currentWeek · ${displayCheckpoints.length} waypoints',
                      style: const TextStyle(
                        fontSize: 12,
                        color: FitxColors.textSecondary,
                      ),
                    ),
                    if (plan != null) ...[
                      const SizedBox(height: 10),
                      MinimalTag(
                        'Target: ${UnitConverter.formatWeight(plan.resolvedTargetWeightKg, profile.unitPreference)}',
                        color: FitxColors.secondary,
                        borderColor:
                            FitxColors.secondary.withValues(alpha: 0.45),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FitxTelemetryRing(
                progress: routeProgress,
                centerValue: '${(routeProgress * 100).round()}%',
                caption: 'ROUTE',
                accentColor: FitxColors.primary,
                size: 82,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const FitxHudHeader('Projected Route & Waypoints'),
        const SizedBox(height: 12),
        if (displayCheckpoints.isEmpty)
          const FitxCard(
            child: Text(
              'No checkpoints computed yet.',
              style: TextStyle(color: FitxColors.textMuted),
            ),
          )
        else
          ...displayCheckpoints.asMap().entries.map((entry) {
            final idx = entry.key;
            final cp = entry.value;
            final isLast = idx == displayCheckpoints.length - 1;
            final isCurrent = cp.weekNumber == currentWeek;
            final isPast = cp.weekNumber < currentWeek;
            final estimatedDate =
                profile.startDate.add(Duration(days: cp.weekNumber * 7));

            final nodeColor = isCurrent
                ? FitxColors.primary
                : (cp.isMaintenanceBreak
                    ? FitxColors.secondary
                    : (isPast ? FitxColors.success : FitxColors.border));

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 28,
                    child: Column(
                      children: [
                        Container(
                          width: isCurrent ? 14 : 10,
                          height: isCurrent ? 14 : 10,
                          margin: const EdgeInsets.only(top: 16),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCurrent || isPast
                                ? nodeColor
                                : FitxColors.background,
                            border: Border.all(
                              color: nodeColor,
                              width: 2,
                            ),
                            boxShadow: isCurrent
                                ? [
                                    BoxShadow(
                                      color: FitxColors.primary
                                          .withValues(alpha: 0.45),
                                      blurRadius: 8,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                        if (!isLast)
                          Expanded(
                            child: Container(
                              width: 1.5,
                              color: isPast
                                  ? FitxColors.success.withValues(alpha: 0.55)
                                  : FitxColors.border,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: FitxCard(
                        padding: const EdgeInsets.all(14),
                        borderColor: isCurrent
                            ? FitxColors.primary
                            : (cp.isMaintenanceBreak
                                ? FitxColors.secondary.withValues(alpha: 0.55)
                                : FitxColors.border),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        'Week ${cp.weekNumber}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                          color: isCurrent
                                              ? FitxColors.primary
                                              : FitxColors.textPrimary,
                                        ),
                                      ),
                                      MinimalTag(
                                        cp.phaseLabel,
                                        color: cp.isMaintenanceBreak
                                            ? FitxColors.secondary
                                            : (isCurrent
                                                ? FitxColors.primary
                                                : FitxColors.textSecondary),
                                        borderColor: cp.isMaintenanceBreak
                                            ? FitxColors.secondary
                                                .withValues(alpha: 0.5)
                                            : FitxColors.border,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    FitxFormatters.shortDate(estimatedDate),
                                    style: const TextStyle(
                                      color: FitxColors.textMuted,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  UnitConverter.formatWeight(
                                    cp.projectedWeightKg,
                                    profile.unitPreference,
                                  ),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                    color: isCurrent
                                        ? FitxColors.primary
                                        : FitxColors.textPrimary,
                                  ),
                                ),
                                if (cp.projectedKeyLift != null)
                                  Text(
                                    'Key lift: ${UnitConverter.formatWeight(cp.projectedKeyLift!, profile.unitPreference)}',
                                    style: const TextStyle(
                                      color: FitxColors.textSecondary,
                                      fontSize: 11,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
