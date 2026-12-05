import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/seed/exercise_catalog.dart';
import '../../domain/calc/body_metrics_calc.dart';
import '../../domain/calc/strength_calc.dart';
import '../../domain/calc/unit_converter.dart';
import '../../domain/models/entities.dart';
import '../../domain/models/enums.dart';
import '../widgets/body_silhouette_painter.dart';
import '../widgets/fitx_components.dart';
import '../widgets/strength_trend_chart.dart';
import '../widgets/weight_trend_chart.dart';
import 'adjustment_log_screen.dart';
import 'transformation_map_screen.dart';

/// Screen 8: Progress Tracker (with nested tabs for Transformation Map & Adjustment Log).
class ProgressTrackerScreen extends ConsumerStatefulWidget {
  const ProgressTrackerScreen({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

  @override
  ConsumerState<ProgressTrackerScreen> createState() =>
      _ProgressTrackerScreenState();
}

class _ProgressTrackerScreenState extends ConsumerState<ProgressTrackerScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _weightController = TextEditingController();
  final _waistController = TextEditingController();
  final _neckController = TextEditingController();
  final _hipController = TextEditingController();

  String? _selectedExerciseId;
  OneRmFormula _formula = OneRmFormula.epley;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 2),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _weightController.dispose();
    _waistController.dispose();
    _neckController.dispose();
    _hipController.dispose();
    super.dispose();
  }

  Future<void> _logWeight(UserProfile profile) async {
    final val = double.tryParse(_weightController.text.trim());
    if (val == null || val <= 0) return;
    final kg = UnitConverter.fromInputWeight(val, profile.unitPreference);
    await ref.read(repositoryProvider).logWeight(kg);
    if (!mounted) return;
    _weightController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Weight logged.')),
    );
  }

  Future<void> _logMeasurements(UserProfile profile) async {
    final waistInput = double.tryParse(_waistController.text.trim());
    if (waistInput == null || waistInput <= 0) return;

    final neckInput = double.tryParse(_neckController.text.trim());
    final hipInput = double.tryParse(_hipController.text.trim());

    final entry = MeasurementEntry(
      date: DateTime.now(),
      waistCm: UnitConverter.fromInputLength(waistInput, profile.unitPreference),
      neckCm: neckInput != null && neckInput > 0
          ? UnitConverter.fromInputLength(neckInput, profile.unitPreference)
          : null,
      hipCm: hipInput != null && hipInput > 0
          ? UnitConverter.fromInputLength(hipInput, profile.unitPreference)
          : null,
    );

    await ref.read(repositoryProvider).logMeasurement(entry);
    if (!mounted) return;
    _waistController.clear();
    _neckController.clear();
    _hipController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tape measurements saved & BF%/BMR updated.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileStreamProvider).valueOrNull;
    final goal = ref.watch(goalStreamProvider).valueOrNull;
    final plan = ref.watch(computedPlanProvider);
    final weights = ref.watch(weightEntriesStreamProvider).valueOrNull ?? [];
    final measurements =
        ref.watch(measurementsStreamProvider).valueOrNull ?? [];
    final bfResult = ref.watch(latestBodyFatProvider);
    final sessions = ref.watch(sessionsStreamProvider).valueOrNull ?? [];

    if (profile == null || goal == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final rollingPoints = StrengthCalc.computeRollingWeightSeries(weights);
    final startingWeightKg =
        weights.isNotEmpty ? weights.first.weightKg : profile.weightKg;

    final double? ffmi = bfResult == null
        ? null
        : BodyMetricsCalc.calculateFfmi(
            weightKg: profile.weightKg,
            heightCm: profile.heightCm,
            bodyFatPercent: bfResult.bodyFatPercent,
          );

    final loggedExerciseIds = <String>{};
    for (final s in sessions) {
      for (final e in s.exercises) {
        loggedExerciseIds.add(e.exerciseId);
      }
    }
    final exerciseChoices = loggedExerciseIds.isEmpty
        ? ['chest_01', 'quad_01', 'back_01', 'shld_01']
        : loggedExerciseIds.toList();
    final activeExId = (_selectedExerciseId != null &&
            exerciseChoices.contains(_selectedExerciseId))
        ? _selectedExerciseId!
        : exerciseChoices.first;
    final activeExercise =
        ExerciseCatalog.findById(activeExId) ?? ExerciseCatalog.all.first;

    final liftPoints = <({DateTime date, double e1RmKg})>[];
    final ascSessions = [...sessions]..sort((a, b) => a.date.compareTo(b.date));
    for (final s in ascSessions) {
      for (final e in s.exercises) {
        if (e.exerciseId == activeExercise.id && e.sets.isNotEmpty) {
          final e1rm = StrengthCalc.bestSession1RmKg(
            sets: e.sets,
            isDeadlift: activeExercise.isDeadlift,
            formula: _formula,
          );
          if (e1rm > 0) {
            liftPoints.add((date: s.date, e1RmKg: e1rm));
          }
        }
      }
    }

    final standardKey =
        ExerciseCatalog.communityStandardKeyForExercise(activeExercise);
    final communityTier = (standardKey != null && liftPoints.isNotEmpty)
        ? StrengthCalc.classifyCommunityStrengthStandard(
            liftKey: standardKey,
            sex: profile.sex,
            e1RmKg: liftPoints.last.e1RmKg,
            bodyWeightKg: profile.weightKg,
          )
        : null;

    final latestMeasurement = measurements.isEmpty ? null : measurements.last;
    final whtr = latestMeasurement == null
        ? null
        : BodyMetricsCalc.calculateWhtr(
            waistCm: latestMeasurement.waistCm,
            heightCm: profile.heightCm,
          );

    final weightUnit = UnitConverter.weightUnitLabel(profile.unitPreference);
    final lengthUnit = UnitConverter.lengthUnitLabel(profile.unitPreference);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: FitxColors.primary,
          labelColor: FitxColors.primary,
          unselectedLabelColor: FitxColors.textSecondary,
          dividerColor: FitxColors.borderSubtle,
          tabs: const [
            Tab(text: 'Metrics'),
            Tab(text: 'Route Map'),
            Tab(text: 'Adjustments'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              // 1. BODY SILHOUETTE MORPH
              const SectionLabel('Body Silhouette Morph'),
              const SizedBox(height: 8),
              FitxCard(
                child: Row(
                  children: [
                    BodySilhouetteMorph(
                      sex: profile.sex,
                      preset: goal.bodyTypePreset,
                      currentWeightKg: profile.weightKg,
                      startingWeightKg: startingWeightKg,
                      currentBfPercent: bfResult?.bodyFatPercent,
                      ffmi: ffmi,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MetricValue(
                            label: 'Current Weight',
                            value: UnitConverter.formatWeight(
                              profile.weightKg,
                              profile.unitPreference,
                            ),
                            valueColor: FitxColors.primary,
                            subtitle:
                                'Start: ${UnitConverter.formatWeight(startingWeightKg, profile.unitPreference)}',
                          ),
                          const SizedBox(height: 12),
                          MetricValue(
                            label: 'Estimated BF%',
                            value: bfResult != null
                                ? '${bfResult.bodyFatPercent.toStringAsFixed(1)}%'
                                : 'Log tape',
                            subtitle: bfResult?.method.label ??
                                'US Navy or RFM fallback',
                          ),
                          if (ffmi != null) ...[
                            const SizedBox(height: 12),
                            MetricValue(
                              label: 'FFMI',
                              value: ffmi.toStringAsFixed(1),
                              subtitle: BodyMetricsCalc.classifyFfmi(
                                ffmi,
                                profile.sex,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 2. WEIGHT LOG & 7-DAY ROLLING AVERAGE CHART
              const SectionLabel('Weight Trend (7-Day Rolling Average)'),
              const SizedBox(height: 8),
              FitxCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _weightController,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Log Weight ($weightUnit)',
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        FilledButton(
                          onPressed: () => _logWeight(profile),
                          child: const Text('Log'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    WeightRollingAverageChart(
                      points: rollingPoints,
                      unitPreference: profile.unitPreference,
                      targetWeightKg: plan?.resolvedTargetWeightKg,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 3. STRENGTH TREND PER LIFT (e1RM OVER TIME)
              const SectionLabel('Strength Trend (e1RM)'),
              const SizedBox(height: 8),
              FitxCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: activeExercise.id,
                      dropdownColor: FitxColors.surfaceVariant,
                      decoration: const InputDecoration(
                        labelText: 'Tracked Lift',
                        isDense: true,
                      ),
                      items: exerciseChoices
                          .map((id) => ExerciseCatalog.findById(id))
                          .whereType<Exercise>()
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.id,
                              child: Text(
                                e.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedExerciseId = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        ...OneRmFormula.values.map((f) {
                          final selected = f == _formula;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(f.label),
                              selected: selected,
                              backgroundColor: FitxColors.surfaceVariant,
                              selectedColor: FitxColors.primary,
                              labelStyle: TextStyle(
                                fontSize: 11.5,
                                color: selected
                                    ? FitxColors.textPrimary
                                    : FitxColors.textSecondary,
                              ),
                              onSelected: (_) => setState(() => _formula = f),
                            ),
                          );
                        }),
                        if (activeExercise.isDeadlift)
                          const Flexible(
                            child: MinimalTag(
                              'Conservative estimate (+10% adj)',
                              color: FitxColors.primary,
                              borderColor: FitxColors.primary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    StrengthTrendChart(
                      points: liftPoints,
                      unitPreference: profile.unitPreference,
                    ),
                    if (communityTier != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Community strength standards (not scientific): $communityTier',
                        style: const TextStyle(
                          color: FitxColors.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 4. BODY MEASUREMENT LOG (US NAVY + RFM FALLBACK)
              const SectionLabel('Body Measurements (Tape)'),
              const SizedBox(height: 8),
              FitxCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _waistController,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Waist ($lengthUnit)',
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _neckController,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Neck (opt, $lengthUnit)',
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (profile.sex == Sex.female) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: _hipController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Hip ($lengthUnit, for US Navy)',
                          isDense: true,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Omitting neck uses Relative Fat Mass (RFM) fallback automatically.',
                            style: TextStyle(
                              color: FitxColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () => _logMeasurements(profile),
                          child: const Text('Save Tape'),
                        ),
                      ],
                    ),
                    if (bfResult != null) ...[
                      const Divider(height: 22),
                      Text(
                        'BF%: ${bfResult.bodyFatPercent.toStringAsFixed(1)}% (${bfResult.method.label})'
                        '${bfResult.isApproximateExtreme ? ' · approx at extremes' : ''}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ACE: ${BodyMetricsCalc.classifyBodyFatAce(bfResult.bodyFatPercent, profile.sex)} · '
                        'Clinical: ${BodyMetricsCalc.classifyBodyFatClinical(bfResult.bodyFatPercent, profile.sex)}',
                        style: const TextStyle(
                          color: FitxColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      if (whtr != null)
                        Text(
                          'WHtR: ${whtr.toStringAsFixed(2)} (${BodyMetricsCalc.classifyWhtr(whtr)})',
                          style: const TextStyle(
                            color: FitxColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      if (measurements.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            'Latest entry: ${FitxFormatters.fullDate(measurements.last.date)} · '
                            'Waist ${UnitConverter.formatLength(measurements.last.waistCm, profile.unitPreference)}',
                            style: const TextStyle(
                              color: FitxColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const TransformationMapBody(),
          const AdjustmentLogBody(),
        ],
      ),
    );
  }
}
