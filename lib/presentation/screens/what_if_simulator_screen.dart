import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/calc/plan_calc.dart';
import '../../domain/calc/unit_converter.dart';
import '../widgets/fitx_components.dart';

/// Screen 10: What-If Simulator.
/// Live interactive sliders for training days/week and calorie intake,
/// recomputing timeline, macros, and checkpoints using the exact same
/// PlanCalc engine used at onboarding (no separate simulation engine).
class WhatIfSimulatorScreen extends ConsumerStatefulWidget {
  const WhatIfSimulatorScreen({super.key});

  @override
  ConsumerState<WhatIfSimulatorScreen> createState() =>
      _WhatIfSimulatorScreenState();
}

class _WhatIfSimulatorScreenState extends ConsumerState<WhatIfSimulatorScreen> {
  int? _simDays;
  double? _simCalories;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileStreamProvider).valueOrNull;
    final goal = ref.watch(goalStreamProvider).valueOrNull;
    final basePlan = ref.watch(computedPlanProvider);
    final measuredBf = ref.watch(latestBodyFatProvider)?.bodyFatPercent;

    if (profile == null || goal == null || basePlan == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final days = _simDays ?? profile.trainingDaysPerWeek;
    final calories =
        (_simCalories ?? basePlan.targetDailyCalories).clamp(1200.0, 4500.0);

    final simPlan = PlanCalc.computePlan(
      profile: profile,
      goal: goal,
      measuredBodyFatPercent: measuredBf,
      overrideTrainingDaysPerWeek: days,
      overrideDailyCalories: calories,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('What-If Simulator'),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _simDays = null;
                _simCalories = null;
              });
            },
            child: const Text(
              'Reset',
              style: TextStyle(color: FitxColors.accent),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 112),
        children: [
          const Text(
            'Runs the exact same deterministic PlanCalc engine as onboarding — adjust sliders to inspect timeline and macro trade-offs without modifying your saved plan.',
            style: TextStyle(color: FitxColors.textSecondary, fontSize: 12.5),
          ),
          const SizedBox(height: 16),
          FitxCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionLabel('Training Days / Week: $days'),
                Slider(
                  value: days.toDouble(),
                  min: 1,
                  max: 7,
                  divisions: 6,
                  label: '$days d/wk',
                  onChanged: (v) => setState(() => _simDays = v.round()),
                ),
                const SizedBox(height: 8),
                SectionLabel('Daily Calorie Intake: ${calories.round()} kcal'),
                Slider(
                  value: calories,
                  min: 1200,
                  max: 4500,
                  divisions: 66,
                  label: '${calories.round()} kcal',
                  onChanged: (v) =>
                      setState(() => _simCalories = (v / 25).round() * 25.0),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          FitxCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    MetricValue(
                      label: 'Simulated Timeline',
                      value: '${simPlan.projectedWeeks} weeks',
                      subtitle:
                          'Baseline: ${basePlan.projectedWeeks} weeks',
                    ),
                    MetricValue(
                      label: 'Weekly Weight Rate',
                      value: UnitConverter.formatWeightDelta(
                        simPlan.weeklyWeightChangeKg,
                        profile.unitPreference,
                      ),
                      subtitle:
                          'TDEE ~${simPlan.tdee.round()} kcal',
                    ),
                  ],
                ),
                const Divider(height: 22),
                Text(
                  '${simPlan.targetDailyCalories.round()} kcal (${goal.dietType.label}): '
                  '${simPlan.proteinGrams.round()}g P · '
                  '${simPlan.carbGrams.round()}g C · '
                  '${simPlan.fatGrams.round()}g F (≥0.5 g/kg floor)',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  simPlan.nutritionTarget.mealSplit
                      .map((m) => '${m.mealName}: ${m.caloriesKcal.round()} kcal')
                      .join(' · '),
                  style: const TextStyle(
                    color: FitxColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                if (simPlan.dietBreaks.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Scheduled maintenance breaks: ${simPlan.dietBreaks.length} (weeks ${simPlan.dietBreaks.map((b) => b.startWeek).join(', ')})',
                    style: const TextStyle(
                      color: FitxColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                ...simPlan.explanationLines.map(
                  (line) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• $line',
                      style: const TextStyle(
                        color: FitxColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          const SectionLabel('Simulated Sample Waypoints'),
          const SizedBox(height: 8),
          ...simPlan.checkpoints.where((c) {
            return c.weekNumber == 0 ||
                c.weekNumber == simPlan.checkpoints.last.weekNumber ||
                c.weekNumber % 4 == 0 ||
                c.isMaintenanceBreak;
          }).map((cp) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FitxCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Week ${cp.weekNumber} · ${cp.phaseLabel}',
                      style: const TextStyle(fontSize: 13),
                    ),
                    Text(
                      UnitConverter.formatWeight(
                        cp.projectedWeightKg,
                        profile.unitPreference,
                      ),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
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
