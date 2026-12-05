import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../widgets/fitx_components.dart';

/// Screen 9: Adjustment Log (embeddable inside Progress tab or standalone).
class AdjustmentLogScreen extends ConsumerWidget {
  const AdjustmentLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adjustment Log'),
        actions: [
          TextButton(
            onPressed: () async {
              final result = await ref
                  .read(repositoryProvider)
                  .runManualWeeklyFeedbackCheck();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    result?.summary ?? 'Weekly check completed.',
                  ),
                ),
              );
            },
            child: const Text(
              'Run Check',
              style: TextStyle(color: FitxColors.primary),
            ),
          ),
        ],
      ),
      body: const AdjustmentLogBody(),
    );
  }
}

class AdjustmentLogBody extends ConsumerWidget {
  const AdjustmentLogBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adjustments = ref.watch(adjustmentsStreamProvider).valueOrNull ?? [];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Every calorie or volume change comes from a fixed feedback-loop rule and records its exact reason here.',
                style: TextStyle(color: FitxColors.textSecondary, fontSize: 12.5),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () async {
                final result = await ref
                    .read(repositoryProvider)
                    .runManualWeeklyFeedbackCheck();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      result?.summary ?? 'Weekly check completed.',
                    ),
                  ),
                );
              },
              child: const Text('Run Check'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (adjustments.isEmpty)
          const FitxCard(
            child: Text(
              'No automatic adjustments logged yet. Weekly feedback checks compare your 7-day rolling weight average against the projected rate (±20% deadband).',
              style: TextStyle(color: FitxColors.textSecondary, fontSize: 13),
            ),
          )
        else
          ...adjustments.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FitxCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        MinimalTag(
                          entry.affectedMetric.label,
                          color: FitxColors.primary,
                          borderColor: FitxColors.primary,
                        ),
                        Text(
                          FitxFormatters.fullDate(entry.date),
                          style: const TextStyle(
                            color: FitxColors.textMuted,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      entry.reason,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${entry.oldValue}  →  ${entry.newValue}',
                      style: const TextStyle(
                        color: FitxColors.primary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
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
