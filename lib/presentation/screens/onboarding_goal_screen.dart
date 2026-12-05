import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/calc/plan_calc.dart';
import '../../domain/calc/unit_converter.dart';
import '../../domain/models/entities.dart';
import '../../domain/models/enums.dart';
import '../widgets/fitx_components.dart';

/// Screen 2: Goal Selection (goal type, 5 fixed body type presets,
/// target weight/BF%, timeline preference, and diet type).
class OnboardingGoalScreen extends ConsumerStatefulWidget {
  const OnboardingGoalScreen({super.key, this.isEditMode = false});

  final bool isEditMode;

  @override
  ConsumerState<OnboardingGoalScreen> createState() =>
      _OnboardingGoalScreenState();
}

class _OnboardingGoalScreenState extends ConsumerState<OnboardingGoalScreen> {
  final _targetWeightController = TextEditingController();
  final _targetBfController = TextEditingController();

  GoalType _goalType = GoalType.cut;
  BodyTypePreset _preset = BodyTypePreset.lean;
  TimelinePreference _timeline = TimelinePreference.sustainable;
  DietType _dietType = DietType.balanced;
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _targetWeightController.dispose();
    _targetBfController.dispose();
    super.dispose();
  }

  void _initFromExisting(UserProfile profile, Goal? existing) {
    if (_initialized || existing == null) return;
    _initialized = true;
    _goalType = existing.goalType;
    _preset = existing.bodyTypePreset;
    _timeline = existing.timelinePreference;
    _dietType = existing.dietType;
    if (existing.targetWeightKg != null) {
      _targetWeightController.text = UnitConverter.toDisplayWeight(
        existing.targetWeightKg!,
        profile.unitPreference,
      ).toStringAsFixed(1);
    }
    if (existing.targetBFPercent != null) {
      _targetBfController.text = existing.targetBFPercent!.toStringAsFixed(1);
    }
  }

  Goal _draftGoal(UserProfile profile) {
    final wInput = double.tryParse(_targetWeightController.text.trim());
    final bfInput = double.tryParse(_targetBfController.text.trim());
    final targetWeightKg = wInput != null && wInput > 0
        ? UnitConverter.fromInputWeight(wInput, profile.unitPreference)
        : null;
    final targetBf = bfInput != null && bfInput > 2 && bfInput < 65
        ? bfInput
        : null;

    return Goal(
      id: 'local_goal',
      userId: profile.id,
      goalType: _goalType,
      bodyTypePreset: _preset,
      targetWeightKg: targetWeightKg,
      targetBFPercent: targetBf,
      timelinePreference: _timeline,
      dietType: _dietType,
      currentDailyCalories: 2000,
      createdDate: DateTime.now(),
    );
  }

  Future<void> _save(UserProfile profile) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final existingGoal = ref.read(goalStreamProvider).valueOrNull;
      final draft = _draftGoal(profile);
      final goal = draft.copyWith(
        id: existingGoal?.id ?? 'local_goal',
        createdDate: existingGoal?.createdDate ?? DateTime.now(),
      );
      await ref.read(repositoryProvider).saveGoalAndInitializePlan(
            profile: profile,
            goal: goal,
          );
      if (!mounted) return;
      if (widget.isEditMode) {
        context.pop();
      } else {
        context.go('/dashboard');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileStreamProvider).valueOrNull;
    final existingGoal = ref.watch(goalStreamProvider).valueOrNull;
    final measuredBf = ref.watch(latestBodyFatProvider)?.bodyFatPercent;

    if (profile == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    _initFromExisting(profile, existingGoal);
    final preview = PlanCalc.computePlan(
      profile: profile,
      goal: _draftGoal(profile),
      measuredBodyFatPercent: measuredBf,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditMode ? 'Update Goal' : 'FitX · Goal'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            const Text(
              'Select Direction & Preset',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 16),

            const SectionLabel('Goal Type'),
            const SizedBox(height: 8),
            ...GoalType.values.map((g) {
              final selected = g == _goalType;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FitxCard(
                  padding: const EdgeInsets.all(12),
                  borderColor: selected ? FitxColors.accent : FitxColors.border,
                  onTap: () => setState(() => _goalType = g),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              g.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              g.subtitle,
                              style: const TextStyle(
                                color: FitxColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        size: 18,
                        color:
                            selected ? FitxColors.accent : FitxColors.textMuted,
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),

            const SectionLabel('Body Type Preset (5 Fixed Volume Tables)'),
            const SizedBox(height: 8),
            ...BodyTypePreset.values.map((p) {
              final selected = p == _preset;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FitxCard(
                  padding: const EdgeInsets.all(12),
                  borderColor: selected ? FitxColors.accent : FitxColors.border,
                  onTap: () => setState(() => _preset = p),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              p.description,
                              style: const TextStyle(
                                color: FitxColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        selected ? Icons.check_circle : Icons.circle_outlined,
                        size: 18,
                        color:
                            selected ? FitxColors.accent : FitxColors.textMuted,
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),

            const SectionLabel('Diet Preference (Food-Source Guidance)'),
            const SizedBox(height: 8),
            ...DietType.values.map((d) {
              final selected = d == _dietType;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FitxCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  borderColor: selected ? FitxColors.accent : FitxColors.border,
                  onTap: () => setState(() => _dietType = d),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              d.description,
                              style: const TextStyle(
                                color: FitxColors.textSecondary,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        selected ? Icons.check_circle : Icons.circle_outlined,
                        size: 17,
                        color:
                            selected ? FitxColors.accent : FitxColors.textMuted,
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),

            const SectionLabel('Optional Targets'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _targetWeightController,
                    onChanged: (_) => setState(() {}),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText:
                          'Target Weight (${UnitConverter.weightUnitLabel(profile.unitPreference)})',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _targetBfController,
                    onChanged: (_) => setState(() {}),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Target BF% (opt)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            const SectionLabel('Timeline Preference'),
            const SizedBox(height: 8),
            Row(
              children: TimelinePreference.values.map((t) {
                final selected = t == _timeline;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: t == TimelinePreference.aggressive ? 8 : 0,
                    ),
                    child: FitxCard(
                      padding: const EdgeInsets.all(12),
                      borderColor:
                          selected ? FitxColors.accent : FitxColors.border,
                      onTap: () => setState(() => _timeline = t),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            t.description,
                            style: const TextStyle(
                              color: FitxColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Live deterministic calc engine preview (always full macro breakdown)
            const SectionLabel('Deterministic Engine Preview'),
            const SizedBox(height: 8),
            FitxCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      MetricValue(
                        label: 'Daily Nutrition Target',
                        value:
                            '${preview.targetDailyCalories.round()} kcal',
                        subtitle:
                            '${preview.proteinGrams.round()}g P · ${preview.carbGrams.round()}g C · ${preview.fatGrams.round()}g F',
                      ),
                      MetricValue(
                        label: 'Timeline',
                        value: '${preview.projectedWeeks} wks',
                        subtitle: UnitConverter.formatWeightDelta(
                          preview.weeklyWeightChangeKg,
                          profile.unitPreference,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Text(
                    'Protein: ${preview.foodGuidance.proteinExamples}',
                    style: const TextStyle(
                      color: FitxColors.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                  if (preview.foodGuidance.supplementFlag != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      preview.foodGuidance.supplementFlag!,
                      style: const TextStyle(
                        color: FitxColors.warning,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                  if (_goalType == GoalType.recomp) ...[
                    const SizedBox(height: 8),
                    Text(
                      preview.recompEligibility.reason,
                      style: TextStyle(
                        color: preview.recompEligibility.isEligible
                            ? FitxColors.positive
                            : FitxColors.warning,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            FilledButton(
              onPressed: _saving ? null : () => _save(profile),
              child: Text(
                _saving
                    ? 'Building Plan...'
                    : (widget.isEditMode
                        ? 'Update Goal & Plan'
                        : 'Initialize FitX Plan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
