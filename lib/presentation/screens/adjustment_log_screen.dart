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
      appBar: AppBar(title: const Text('Adjustment Log')),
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
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 96),
      children: [
        FitxHeroSurface(
          accentColor: FitxColors.primary,
          borderRadius: 18,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'FEEDBACK-LOOP CONTROLLER',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: FitxColors.textMuted,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Every calorie or volume change comes from a deterministic rule (±20% deadband) and records its exact reason here.',
                style: TextStyle(
                  color: FitxColors.textSecondary,
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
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
                  icon: const Icon(Icons.tune_rounded, size: 17),
                  label: const Text('Run Weekly Feedback Check'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FitxHudHeader(
          'Audit History',
          actionLabel: '${adjustments.length} entries',
          actionColor: FitxColors.textSecondary,
          onActionTap: adjustments.isEmpty ? null : () {},
        ),
        const SizedBox(height: 10),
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
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        MinimalTag(
                          entry.affectedMetric.label,
                          color: FitxColors.primary,
                          borderColor:
                              FitxColors.primary.withValues(alpha: 0.5),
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
                    const SizedBox(height: 10),
                    Text(
                      entry.reason,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: FitxColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: FitxColors.borderSubtle),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            entry.oldValue,
                            style: const TextStyle(
                              color: FitxColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: FitxColors.secondary,
                            ),
                          ),
                          Text(
                            entry.newValue,
                            style: const TextStyle(
                              color: FitxColors.primary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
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
      ],
    );
  }
}
