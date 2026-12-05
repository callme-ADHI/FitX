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

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        FitxCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              MetricValue(
                label: 'Goal Route',
                value: goal.goalType.label,
                valueColor: FitxColors.primary,
                subtitle:
                    '${displayCheckpoints.length} waypoints · Week $currentWeek active',
              ),
              if (plan != null)
                MinimalTag(
                  UnitConverter.formatWeight(
                    plan.resolvedTargetWeightKg,
                    profile.unitPreference,
                  ),
                  color: FitxColors.primary,
                  borderColor: FitxColors.primary,
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionLabel('Projected Route & Waypoints'),
        const SizedBox(height: 10),
        if (displayCheckpoints.isEmpty)
          const Text(
            'No checkpoints computed yet.',
            style: TextStyle(color: FitxColors.textMuted),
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
                    ? FitxColors.dangerVariant
                    : (isPast ? FitxColors.success : FitxColors.border));

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 30,
                    child: Column(
                      children: [
                        Container(
                          width: isCurrent ? 14 : 10,
                          height: isCurrent ? 14 : 10,
                          margin: const EdgeInsets.only(top: 14),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCurrent || isPast
                                ? nodeColor
                                : FitxColors.background,
                            border: Border.all(
                              color: nodeColor,
                              width: 2,
                            ),
                          ),
                        ),
                        if (!isLast)
                          Expanded(
                            child: Container(
                              width: 1.5,
                              color: isPast
                                  ? FitxColors.success.withValues(alpha: 0.5)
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
                        padding: const EdgeInsets.all(12),
                        borderColor: isCurrent
                            ? FitxColors.primary
                            : (cp.isMaintenanceBreak
                                ? FitxColors.dangerVariant.withValues(alpha: 0.6)
                                : FitxColors.border),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Week ${cp.weekNumber}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    MinimalTag(
                                      cp.phaseLabel,
                                      color: cp.isMaintenanceBreak
                                          ? FitxColors.dangerVariant
                                          : FitxColors.textSecondary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  FitxFormatters.shortDate(estimatedDate),
                                  style: const TextStyle(
                                    color: FitxColors.textMuted,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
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
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: isCurrent
                                        ? FitxColors.primary
                                        : FitxColors.textPrimary,
                                  ),
                                ),
                                if (cp.projectedKeyLift != null)
                                  Text(
                                    'Key lift: ${UnitConverter.formatWeight(cp.projectedKeyLift!, profile.unitPreference)}',
                                    style: const TextStyle(
                                      color: FitxColors.textMuted,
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
