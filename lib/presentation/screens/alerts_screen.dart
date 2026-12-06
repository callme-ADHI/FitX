import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/enums.dart';
import '../widgets/fitx_components.dart';

/// Top-level Alerts tab surfacing Plateau, Overtraining, Skip, and Volume Imbalance alerts.
/// Secondary amber (#B8860B) is reserved for alerts & warnings.
class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skipAlerts = ref.watch(skipAlertsStreamProvider).valueOrNull ?? [];
    final allPlateaus = ref.watch(plateauAlertsStreamProvider).valueOrNull ?? [];
    final pendingPlateaus = allPlateaus
        .where((a) => a.status == PlateauAlertStatus.pendingConfirmation)
        .toList();
    final resolvedPlateaus = allPlateaus
        .where((a) => a.status != PlateauAlertStatus.pendingConfirmation)
        .toList();
    final nextSession = ref.watch(nextSessionRecommendationProvider);
    final cardioLedger = ref.watch(cardioLedgerProvider);
    final behindMuscles = nextSession?.volumeBehindMuscles ?? const [];

    final hasAnyAlert = pendingPlateaus.isNotEmpty ||
        skipAlerts.isNotEmpty ||
        (cardioLedger?.isDangerAcwr ?? false);

    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (!hasAnyAlert)
            const FitxCard(
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: FitxColors.success,
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No active plateau, overtraining, or skip alerts right now.',
                      style: TextStyle(
                        color: FitxColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          if (cardioLedger != null && cardioLedger.isDangerAcwr) ...[
            const SectionLabel('Conditioning Overload (ACWR > 1.50)'),
            const SizedBox(height: 8),
            FitxCard(
              borderColor: FitxColors.danger,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Cardio ACWR Danger Zone',
                          style: TextStyle(
                            color: FitxColors.danger,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      MinimalTag(
                        'ACWR ${cardioLedger.acwr!.toStringAsFixed(2)}',
                        color: FitxColors.danger,
                        borderColor: FitxColors.danger,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Acute 7-day conditioning load exceeds 1.50× your 28-day rolling weekly average (sweet spot: 0.80–1.30). Switch to low Zone 2 walks until load normalizes.',
                    style: TextStyle(
                      color: FitxColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          if (pendingPlateaus.isNotEmpty) ...[
            const SectionLabel('Plateau & Overtraining Flags'),
            const SizedBox(height: 8),
            ...pendingPlateaus.map((alert) {
              final color = alert.isOvertraining
                  ? FitxColors.danger
                  : FitxColors.dangerVariant;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FitxCard(
                  borderColor: color,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              alert.isOvertraining
                                  ? 'Overtraining · ${alert.muscleGroupOrLift}'
                                  : 'Plateau · ${alert.muscleGroupOrLift}',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: color,
                              ),
                            ),
                          ),
                          MinimalTag(
                            alert.isOvertraining ? 'Urgent' : 'Confirm Deload',
                            color: color,
                            borderColor: color,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        alert.notes ??
                            'Confirm a 5–7 day active deload (reduced volume, never full rest).',
                        style: const TextStyle(
                          color: FitxColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Triggered ${FitxFormatters.fullDate(alert.triggeredDate)}',
                        style: const TextStyle(
                          color: FitxColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 12),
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
                              child: Text(
                                alert.muscleGroupOrLift
                                        .startsWith('Cardio · ')
                                    ? 'Confirm Zone 2 Recovery'
                                    : 'Apply Active Deload',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
          ],

          if (skipAlerts.isNotEmpty) ...[
            const SectionLabel('Behavioral Skip Alerts'),
            const SizedBox(height: 8),
            ...skipAlerts.map((alert) {
              final isEscalated = alert.severity == SkipAlertSeverity.escalated;
              final color =
                  isEscalated ? FitxColors.danger : FitxColors.dangerVariant;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FitxCard(
                  borderColor: color,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Avoidance · ${alert.muscleGroup.label}',
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          MinimalTag(
                            alert.severity.label,
                            color: color,
                            borderColor: color,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isEscalated
                            ? 'Missed ${(alert.missRateLast14Days * 100).round()}% of scheduled opportunities over a rolling 14-day window (>50% threshold).'
                            : 'Marked missed ${alert.missesLast7Days}× in the last 7 days (${alert.consecutiveMisses} consecutive).',
                        style: const TextStyle(
                          color: FitxColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => context.go('/log'),
                          child: Text('Log ${alert.muscleGroup.label} Session'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
          ],

          const SectionLabel('Rolling Volume Balance (Non-Skip)'),
          const SizedBox(height: 8),
          if (behindMuscles.isEmpty)
            const FitxCard(
              child: Text(
                'All muscle groups are caught up on their rolling 7-day targets.',
                style: TextStyle(color: FitxColors.textSecondary, fontSize: 13),
              ),
            )
          else
            FitxCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Muscles behind current rolling volume target (separate from behavioral skip flags):',
                    style: TextStyle(
                      color: FitxColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...behindMuscles.take(6).map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item.ledger.muscleGroup.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '${FitxFormatters.setsCount(item.deficitSets)} sets behind · '
                            '${item.isRecovered ? 'Recovered' : 'Recovering'}',
                            style: const TextStyle(
                              color: FitxColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

          if (resolvedPlateaus.isNotEmpty) ...[
            const SizedBox(height: 18),
            const SectionLabel('Resolved Plateau History'),
            const SizedBox(height: 8),
            ...resolvedPlateaus.map((alert) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FitxCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${alert.muscleGroupOrLift} · ${FitxFormatters.shortDate(alert.triggeredDate)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: FitxColors.textSecondary,
                          ),
                        ),
                      ),
                      MinimalTag(alert.status.label),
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
