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
  final _calorieController = TextEditingController();

  GoalType _goalType = GoalType.cut;
  BodyTypePreset _preset = BodyTypePreset.lean;
  TimelinePreference _timeline = TimelinePreference.sustainable;
  DietType _dietType = DietType.balanced;
  double? _customCalories;
  bool _hasCustomCalories = false;
  bool _initialized = false;
  bool _formBuiltOnce = false;
  bool _saving = false;

  @override
  void dispose() {
    _targetWeightController.dispose();
    _targetBfController.dispose();
    _calorieController.dispose();
    super.dispose();
  }

  void _syncAutoCaloriesIfNeeded(UserProfile profile, double? measuredBf) {
    if (_hasCustomCalories) return;
    final autoCalories = PlanCalc.computePlan(
      profile: profile,
      goal: _draftGoal(profile),
      measuredBodyFatPercent: measuredBf,
    ).targetDailyCalories;
    final autoText = autoCalories.round().toString();
    if (_calorieController.text != autoText) {
      _calorieController.text = autoText;
    }
  }

  void _scheduleAutoCaloriesSync(UserProfile profile, double? measuredBf) {
    if (_hasCustomCalories) return;
    final autoText = PlanCalc.computePlan(
      profile: profile,
      goal: _draftGoal(profile),
      measuredBodyFatPercent: measuredBf,
    ).targetDailyCalories.round().toString();
    if (_calorieController.text == autoText) return;
    if (!_formBuiltOnce) {
      _calorieController.text = autoText;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _hasCustomCalories) return;
      final latestText = PlanCalc.computePlan(
        profile: profile,
        goal: _draftGoal(profile),
        measuredBodyFatPercent: measuredBf,
      ).targetDailyCalories.round().toString();
      if (_calorieController.text != latestText) {
        _calorieController.text = latestText;
      }
    });
  }

  void _initFromExisting(
    UserProfile profile,
    Goal? existing,
    double? measuredBf,
  ) {
    if (_initialized || existing == null) return;
    _initialized = true;
    final targetWText = existing.targetWeightKg != null
        ? UnitConverter.toDisplayWeight(
            existing.targetWeightKg!,
            profile.unitPreference,
          ).toStringAsFixed(1)
        : null;
    final targetBfText = existing.targetBFPercent?.toStringAsFixed(1);
    final calorieText = existing.currentDailyCalories.round().toString();

    void applyState() {
      _goalType = existing.goalType;
      _preset = existing.bodyTypePreset;
      _timeline = existing.timelinePreference;
      _dietType = existing.dietType;
      if (targetWText != null) _targetWeightController.text = targetWText;
      if (targetBfText != null) _targetBfController.text = targetBfText;
      final formulaDefault = PlanCalc.computePlan(
        profile: profile,
        goal: _draftGoal(profile),
        measuredBodyFatPercent: measuredBf,
      ).targetDailyCalories;
      _customCalories = existing.currentDailyCalories;
      _hasCustomCalories =
          (existing.currentDailyCalories - formulaDefault).abs() >= 10;
      _calorieController.text = calorieText;
    }

    if (!_formBuiltOnce) {
      applyState();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(applyState);
      });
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
      currentDailyCalories: _customCalories ?? 2000,
      createdDate: DateTime.now(),
    );
  }

  Future<void> _save(UserProfile profile, double selectedCalories) async {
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
            customDailyCalories: _hasCustomCalories ? selectedCalories : null,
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
    final profileAsync = ref.watch(profileStreamProvider);
    final goalAsync = ref.watch(goalStreamProvider);
    final measurementsAsync = ref.watch(measurementsStreamProvider);
    final profile = profileAsync.valueOrNull;
    final existingGoal = goalAsync.valueOrNull;
    final measuredBf = ref.watch(latestBodyFatProvider)?.bodyFatPercent;

    if (profileAsync.isLoading ||
        goalAsync.isLoading ||
        measurementsAsync.isLoading ||
        profile == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    _initFromExisting(profile, existingGoal, measuredBf);

    final draftGoal = _draftGoal(profile);
    final formulaPlan = PlanCalc.computePlan(
      profile: profile,
      goal: draftGoal,
      measuredBodyFatPercent: measuredBf,
    );
    final activeCalories = (_hasCustomCalories && _customCalories != null)
        ? _customCalories!
        : formulaPlan.targetDailyCalories;

    _scheduleAutoCaloriesSync(profile, measuredBf);

    final preview = PlanCalc.computePlan(
      profile: profile,
      goal: draftGoal,
      measuredBodyFatPercent: measuredBf,
      overrideDailyCalories: _hasCustomCalories ? activeCalories : null,
    );

    final wrongDirectionForCut =
        _goalType == GoalType.cut && preview.weeklyWeightChangeKg >= 0;
    final wrongDirectionForBulk =
        _goalType == GoalType.bulk && preview.weeklyWeightChangeKg <= 0;
    const sliderMin = 1200.0;
    const sliderMax = 4500.0;
    _formBuiltOnce = true;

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
                  onTap: () => setState(() {
                    _goalType = g;
                    _syncAutoCaloriesIfNeeded(profile, measuredBf);
                  }),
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
            if (_goalType == GoalType.hybrid) ...[
              FitxCard(
                borderColor: FitxColors.secondary,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hybrid Framing · Broad Capability',
                      style: TextStyle(
                        color: FitxColors.secondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Trains muscle/V-shape, stamina, and flexibility together — expect steadier, slower progress per dimension than a dedicated cut, bulk, or pure endurance block.',
                      style: TextStyle(
                        color: FitxColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Rules: ≤3 cardio sessions/wk (cycling/rowing/swimming preferred), strength first + 6–8h+ (or ≥20m) separation, proactive deloads every 4–6 wks, and required post-workout stretching (2–4 min/muscle, max 10 min/wk).'
                      '${profile.trainingDaysPerWeek != 5 ? ' Consensus split: 5 training days / 2 rest days (you selected ${profile.trainingDaysPerWeek}d/wk).' : ''}',
                      style: const TextStyle(
                        color: FitxColors.textMuted,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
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
                  onTap: () => setState(() {
                    _preset = p;
                    _syncAutoCaloriesIfNeeded(profile, measuredBf);
                  }),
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
                  onTap: () => setState(() {
                    _dietType = d;
                    _syncAutoCaloriesIfNeeded(profile, measuredBf);
                  }),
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
                    onChanged: (_) => setState(() {
                      _syncAutoCaloriesIfNeeded(profile, measuredBf);
                    }),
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
                    onChanged: (_) => setState(() {
                      _syncAutoCaloriesIfNeeded(profile, measuredBf);
                    }),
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
                      onTap: () => setState(() {
                        _timeline = t;
                        _syncAutoCaloriesIfNeeded(profile, measuredBf);
                      }),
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

            // User-editable Daily Calorie Intake + Instant Weeks Preview
            SectionLabel(
              'Daily Calorie Intake',
              trailing: _hasCustomCalories
                  ? TextButton(
                      onPressed: () => setState(() {
                        _hasCustomCalories = false;
                        _customCalories = formulaPlan.targetDailyCalories;
                        _calorieController.text =
                            formulaPlan.targetDailyCalories.round().toString();
                      }),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 24),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Reset Auto (${formulaPlan.targetDailyCalories.round()})',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: FitxColors.primary,
                        ),
                      ),
                    )
                  : const MinimalTag(
                      'Engine Default',
                      color: FitxColors.textSecondary,
                    ),
            ),
            const SizedBox(height: 8),
            FitxCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _calorieController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Daily Intake (kcal)',
                            helperText:
                                'TDEE ${preview.tdee.round()} kcal · Recommended ${formulaPlan.targetDailyCalories.round()} kcal',
                          ),
                          onChanged: (val) {
                            final parsed = double.tryParse(val.trim());
                            if (parsed != null &&
                                parsed >= 1000 &&
                                parsed <= 6000) {
                              setState(() {
                                _hasCustomCalories = true;
                                _customCalories = parsed;
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () {
                          final next =
                              (activeCalories - 100).clamp(sliderMin, sliderMax);
                          setState(() {
                            _hasCustomCalories = true;
                            _customCalories = next;
                            _calorieController.text = next.round().toString();
                          });
                        },
                        child: const Text('-100'),
                      ),
                      const SizedBox(width: 6),
                      OutlinedButton(
                        onPressed: () {
                          final next =
                              (activeCalories + 100).clamp(sliderMin, sliderMax);
                          setState(() {
                            _hasCustomCalories = true;
                            _customCalories = next;
                            _calorieController.text = next.round().toString();
                          });
                        },
                        child: const Text('+100'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Slider(
                    value: activeCalories.clamp(sliderMin, sliderMax),
                    min: sliderMin,
                    max: sliderMax,
                    divisions: 132,
                    label: '${activeCalories.round()} kcal',
                    onChanged: (v) {
                      final snapped = (v / 25).round() * 25.0;
                      setState(() {
                        _hasCustomCalories = true;
                        _customCalories = snapped;
                        _calorieController.text = snapped.round().toString();
                      });
                    },
                  ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      MetricValue(
                        label: 'Chosen Intake',
                        value:
                            '${preview.targetDailyCalories.round()} kcal',
                        subtitle:
                            '${preview.proteinGrams.round()}g P · ${preview.carbGrams.round()}g C · ${preview.fatGrams.round()}g F',
                      ),
                      MetricValue(
                        label: 'Weeks Needed',
                        value: (wrongDirectionForCut || wrongDirectionForBulk)
                            ? 'Paused'
                            : '${preview.projectedWeeks} wks',
                        subtitle: UnitConverter.formatWeightDelta(
                          preview.weeklyWeightChangeKg,
                          profile.unitPreference,
                        ),
                      ),
                    ],
                  ),
                  if (wrongDirectionForCut) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Intake (${activeCalories.round()} kcal) is at/above TDEE (${preview.tdee.round()} kcal) — lower intake to cut weight.',
                      style: const TextStyle(
                        color: FitxColors.warning,
                        fontSize: 12,
                      ),
                    ),
                  ] else if (wrongDirectionForBulk) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Intake (${activeCalories.round()} kcal) is at/below TDEE (${preview.tdee.round()} kcal) — raise intake to gain weight.',
                      style: const TextStyle(
                        color: FitxColors.warning,
                        fontSize: 12,
                      ),
                    ),
                  ],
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
              onPressed:
                  _saving ? null : () => _save(profile, activeCalories),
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
