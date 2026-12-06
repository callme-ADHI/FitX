import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../data/repositories/fitx_repository.dart';
import '../../domain/calc/calc_constants.dart';
import '../../domain/calc/plan_calc.dart';
import '../../domain/calc/unit_converter.dart';
import '../../domain/models/entities.dart';
import '../../domain/models/enums.dart';
import '../widgets/fitx_components.dart';

/// Screen 11: Settings / Profile.
/// Edit body stats (triggers recalculation), edit goal, select diet type,
/// toggle app-wide units, equipment context, notifications, navigation style
/// (Standard bar vs Radial Nexus-style gesture nav), and per-muscle recovery.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileStreamProvider).valueOrNull;
    final goal = ref.watch(goalStreamProvider).valueOrNull;
    final plan = ref.watch(computedPlanProvider);
    final measuredBf = ref.watch(latestBodyFatProvider)?.bodyFatPercent;
    final recovery = ref.watch(recoverySettingsStreamProvider).valueOrNull ?? {};

    if (profile == null || goal == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final repo = ref.read(repositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
        children: [
          const SectionLabel('Profile & Goal (Triggers Recalculation)'),
          const SizedBox(height: 8),
          FitxCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Edit Body Stats',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${UnitConverter.formatLength(profile.heightCm, profile.unitPreference)} · '
                    '${UnitConverter.formatWeight(profile.weightKg, profile.unitPreference)} · '
                    '${profile.experienceLevel.label} · ${profile.trainingDaysPerWeek}d/wk',
                    style: const TextStyle(
                      color: FitxColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 18),
                  onTap: () => context.push('/onboarding/body?edit=true'),
                ),
                const Divider(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Edit Goal & Body Type Preset',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${goal.goalType.label} · ${goal.bodyTypePreset.label} · ${goal.timelinePreference.label}',
                    style: const TextStyle(
                      color: FitxColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 18),
                  onTap: () => context.push('/onboarding/goal?edit=true'),
                ),
                const Divider(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Daily Calorie Intake',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    plan == null
                        ? '${goal.currentDailyCalories.round()} kcal / day'
                        : '${goal.currentDailyCalories.round()} kcal/day · ${plan.projectedWeeks} wks · '
                            '${plan.proteinGrams.round()}g P / ${plan.carbGrams.round()}g C / ${plan.fatGrams.round()}g F',
                    style: const TextStyle(
                      color: FitxColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  trailing: const Icon(Icons.edit_outlined, size: 18),
                  onTap: () => _openCalorieEditorDialog(
                    context,
                    repo: repo,
                    profile: profile,
                    goal: goal,
                    measuredBf: measuredBf,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          const SectionLabel('Navigation Style'),
          const SizedBox(height: 8),
          FitxCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: NavStyle.values.map((style) {
                final selected = style == profile.navStyle;
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: style == NavStyle.standard ? 8 : 0,
                  ),
                  child: FitxCard(
                    padding: const EdgeInsets.all(12),
                    borderColor:
                        selected ? FitxColors.primary : FitxColors.border,
                    onTap: () => repo.updateNavStyle(style),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                style.label,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
                                  color: selected
                                      ? FitxColors.primary
                                      : FitxColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                style.description,
                                style: const TextStyle(
                                  color: FitxColors.textSecondary,
                                  fontSize: 11.5,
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
                          color: selected
                              ? FitxColors.primary
                              : FitxColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          FitxCard(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Radial Vibration (Haptics)',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Tactile pulse on radial hold & moving across icons',
                    style: TextStyle(
                      color: FitxColors.textMuted,
                      fontSize: 11.5,
                    ),
                  ),
                  value: profile.radialHapticsEnabled,
                  onChanged: repo.updateRadialHapticsEnabled,
                ),
                const Divider(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Radial Tick Sound',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Mechanical tick audio when sliding from icon to icon',
                    style: TextStyle(
                      color: FitxColors.textMuted,
                      fontSize: 11.5,
                    ),
                  ),
                  value: profile.radialSoundEnabled,
                  onChanged: repo.updateRadialSoundEnabled,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          const SectionLabel('Diet Type (Food-Source Guidance)'),
          const SizedBox(height: 8),
          FitxCard(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: DietType.values.map((d) {
                final selected = d == goal.dietType;
                return ChoiceChip(
                  label: Text(d.label),
                  selected: selected,
                  backgroundColor: FitxColors.surfaceVariant,
                  selectedColor: FitxColors.primary,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: selected
                        ? FitxColors.textPrimary
                        : FitxColors.textSecondary,
                  ),
                  onSelected: (_) => repo.updateDietType(d),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 18),

          const SectionLabel('App Preferences'),
          const SizedBox(height: 8),
          FitxCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Units (Applied App-Wide)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: UnitPreference.values.map((u) {
                    final selected = u == profile.unitPreference;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: u == UnitPreference.metric ? 8 : 0,
                        ),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: selected
                                ? FitxColors.primary
                                : FitxColors.surfaceVariant,
                            foregroundColor: selected
                                ? FitxColors.textPrimary
                                : FitxColors.textSecondary,
                          ),
                          onPressed: () => repo.updateUnitPreference(u),
                          child: Text(
                            u.label,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const Divider(height: 22),
                const Text(
                  'Default Equipment Context',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: EquipmentContext.values.map((ctx) {
                    final selected = ctx == profile.equipmentContext;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: ctx == EquipmentContext.gym ? 8 : 0,
                        ),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: selected
                                ? FitxColors.primary
                                : FitxColors.surfaceVariant,
                            foregroundColor: selected
                                ? FitxColors.textPrimary
                                : FitxColors.textSecondary,
                          ),
                          onPressed: () {
                            repo.updateEquipmentContext(ctx);
                            ref
                                .read(sessionEquipmentProvider.notifier)
                                .selectForSession(ctx);
                          },
                          child: Text(ctx.label),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const Divider(height: 22),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Pull-Up Bar Available (Home)',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'When Off in Home mode, Back avoids bar pull-ups and uses inverted/band/floor options',
                    style: TextStyle(
                      color: FitxColors.textMuted,
                      fontSize: 11.5,
                    ),
                  ),
                  value: profile.hasPullUpBar,
                  onChanged: repo.updateHasPullUpBar,
                ),
                const Divider(height: 22),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Local Notifications',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Offline workout, plateau & recovery alerts',
                    style: TextStyle(
                      color: FitxColors.textMuted,
                      fontSize: 11.5,
                    ),
                  ),
                  value: profile.notificationsEnabled,
                  onChanged: repo.updateNotificationsEnabled,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          const SectionLabel('Per-Muscle Recovery Windows (Default 48h)'),
          const SizedBox(height: 8),
          FitxCard(
            child: Column(
              children: MuscleGroup.values.map((group) {
                final hours =
                    recovery[group] ?? CalcConstants.defaultRecoveryHours;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 96,
                        child: Text(
                          group.label,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: hours.toDouble(),
                          min: 24,
                          max: 96,
                          divisions: 6,
                          label: '${hours}h',
                          onChanged: (v) =>
                              repo.updateRecoveryHours(group, v.round()),
                        ),
                      ),
                      SizedBox(
                        width: 38,
                        child: Text(
                          '${hours}h',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: FitxColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openCalorieEditorDialog(
    BuildContext context, {
    required FitxRepository repo,
    required UserProfile profile,
    required Goal goal,
    required double? measuredBf,
  }) async {
    final result = await showDialog<({bool resetAuto, double? calories})>(
      context: context,
      builder: (_) => _CalorieEditorDialog(
        profile: profile,
        goal: goal,
        measuredBf: measuredBf,
      ),
    );
    if (result == null) return;
    if (result.resetAuto) {
      await repo.updateCustomDailyCalories(null);
    } else if (result.calories != null) {
      await repo.updateCustomDailyCalories(result.calories);
    }
  }
}

class _CalorieEditorDialog extends StatefulWidget {
  const _CalorieEditorDialog({
    required this.profile,
    required this.goal,
    required this.measuredBf,
  });

  final UserProfile profile;
  final Goal goal;
  final double? measuredBf;

  @override
  State<_CalorieEditorDialog> createState() => _CalorieEditorDialogState();
}

class _CalorieEditorDialogState extends State<_CalorieEditorDialog> {
  late double _draftCalories;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _draftCalories = widget.goal.currentDailyCalories.clamp(1200.0, 4500.0);
    _controller = TextEditingController(
      text: _draftCalories.round().toString(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setDraft(double calories) {
    final clamped = calories.clamp(1200.0, 4500.0);
    setState(() {
      _draftCalories = clamped;
      _controller.text = clamped.round().toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    final formulaDefault = PlanCalc.computePlan(
      profile: widget.profile,
      goal: widget.goal,
      measuredBodyFatPercent: widget.measuredBf,
    ).targetDailyCalories;
    final livePlan = PlanCalc.computePlan(
      profile: widget.profile,
      goal: widget.goal,
      measuredBodyFatPercent: widget.measuredBf,
      overrideDailyCalories: _draftCalories,
    );

    return AlertDialog(
      title: const Text('Daily Calorie Intake'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Engine recommended: ${formulaDefault.round()} kcal · TDEE ${livePlan.tdee.round()} kcal',
              style: const TextStyle(
                color: FitxColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Intake (kcal/day)',
                      isDense: true,
                    ),
                    onChanged: (v) {
                      final parsed = double.tryParse(v.trim());
                      if (parsed != null && parsed >= 1200 && parsed <= 4500) {
                        setState(() => _draftCalories = parsed);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 6),
                OutlinedButton(
                  onPressed: () => _setDraft(_draftCalories - 100),
                  child: const Text('-100'),
                ),
                const SizedBox(width: 4),
                OutlinedButton(
                  onPressed: () => _setDraft(_draftCalories + 100),
                  child: const Text('+100'),
                ),
              ],
            ),
            Slider(
              value: _draftCalories.clamp(1200.0, 4500.0),
              min: 1200,
              max: 4500,
              divisions: 132,
              onChanged: (v) => _setDraft((v / 25).round() * 25.0),
            ),
            const SizedBox(height: 6),
            Text(
              'Weeks needed: ${livePlan.projectedWeeks} wks (${UnitConverter.formatWeightDelta(livePlan.weeklyWeightChangeKg, widget.profile.unitPreference)}/wk)',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
                color: FitxColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Macros: ${livePlan.proteinGrams.round()}g P · ${livePlan.carbGrams.round()}g C · ${livePlan.fatGrams.round()}g F',
              style: const TextStyle(
                color: FitxColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(
            (resetAuto: true, calories: null),
          ),
          child: const Text('Reset Auto'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(
            (resetAuto: false, calories: _draftCalories),
          ),
          child: const Text('Save Calories'),
        ),
      ],
    );
  }
}
