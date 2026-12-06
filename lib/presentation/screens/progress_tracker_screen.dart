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

/// Screen 8: Progress Tracker (Biometrics, Route Map & Adjustment Log tabs).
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
  void didUpdateWidget(covariant ProgressTrackerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextIdx = widget.initialTabIndex.clamp(0, 2);
    if (oldWidget.initialTabIndex != widget.initialTabIndex &&
        _tabController.index != nextIdx) {
      _tabController.animateTo(nextIdx);
    }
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
    final cardioSessions =
        ref.watch(cardioSessionsStreamProvider).valueOrNull ?? [];
    final cardioLedger = ref.watch(cardioLedgerProvider);

    if (profile == null || goal == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final rollingPoints = StrengthCalc.computeRollingWeightSeries(weights);
    final startingWeightKg =
        weights.isNotEmpty ? weights.first.weightKg : profile.weightKg;
    final weightDeltaKg = profile.weightKg - startingWeightKg;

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
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // EDITORIAL PROGRESS HEADER + SEGMENTED PILL TABS
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'BIOMETRICS & ADAPTATION',
                        style: TextStyle(
                          color: FitxColors.textSecondary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.3,
                        ),
                      ),
                      if (plan != null)
                        MinimalTag(
                          'Target ${UnitConverter.formatWeight(plan.resolvedTargetWeightKg, profile.unitPreference)}',
                          color: FitxColors.secondary,
                          borderColor:
                              FitxColors.secondary.withValues(alpha: 0.45),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Progress',
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.8,
                      color: FitxColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 42,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: FitxColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: FitxColors.border),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      indicator: BoxDecoration(
                        color: FitxColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      labelColor: FitxColors.textPrimary,
                      unselectedLabelColor: FitxColors.textSecondary,
                      labelStyle: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                      tabs: const [
                        Tab(text: 'Metrics'),
                        Tab(text: 'Route Map'),
                        Tab(text: 'Adjustments'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  ListView(
                    padding: const EdgeInsets.fromLTRB(18, 6, 18, 96),
                    children: [
                      // 1. HERO BIOMETRIC CHAMBER (Silhouette Morph + Vitals)
                      FitxHeroSurface(
                        accentColor: FitxColors.primary,
                        borderRadius: 20,
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            BodySilhouetteMorph(
                              sex: profile.sex,
                              preset: goal.bodyTypePreset,
                              currentWeightKg: profile.weightKg,
                              startingWeightKg: startingWeightKg,
                              currentBfPercent: bfResult?.bodyFatPercent,
                              ffmi: ffmi,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _VitalStatRow(
                                    eyebrow: 'CURRENT WEIGHT',
                                    value: UnitConverter.formatWeight(
                                      profile.weightKg,
                                      profile.unitPreference,
                                    ),
                                    badgeText:
                                        '${weightDeltaKg >= 0 ? '+' : ''}${UnitConverter.formatWeight(weightDeltaKg, profile.unitPreference)}',
                                    valueColor: FitxColors.textPrimary,
                                  ),
                                  const Divider(height: 20),
                                  _VitalStatRow(
                                    eyebrow: 'ESTIMATED BF%',
                                    value: bfResult != null
                                        ? '${bfResult.bodyFatPercent.toStringAsFixed(1)}%'
                                        : 'Log tape',
                                    subtitle: bfResult?.method.label ??
                                        'US Navy / RFM',
                                    valueColor: bfResult != null
                                        ? FitxColors.secondary
                                        : FitxColors.textSecondary,
                                  ),
                                  const Divider(height: 20),
                                  _VitalStatRow(
                                    eyebrow:
                                        ffmi != null ? 'FFMI INDEX' : 'PRESET',
                                    value: ffmi != null
                                        ? ffmi.toStringAsFixed(1)
                                        : goal.bodyTypePreset.label,
                                    subtitle: ffmi != null
                                        ? BodyMetricsCalc.classifyFfmi(
                                            ffmi,
                                            profile.sex,
                                          )
                                        : '${goal.goalType.label} route',
                                    valueColor: FitxColors.textPrimary,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 2. WEIGHT TREND LAB
                      const FitxHudHeader('Weight Trend (7-Day Rolling Avg)'),
                      const SizedBox(height: 10),
                      FitxCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Wrap(
                              spacing: 14,
                              runSpacing: 6,
                              children: [
                                _LegendDot(
                                  color: FitxColors.primary,
                                  label: '7d Rolling',
                                ),
                                _LegendDot(
                                  color: FitxColors.textMuted,
                                  label: 'Daily Weigh-In',
                                ),
                                _LegendDot(
                                  color: FitxColors.secondary,
                                  label: 'Target',
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            WeightRollingAverageChart(
                              points: rollingPoints,
                              unitPreference: profile.unitPreference,
                              targetWeightKg: plan?.resolvedTargetWeightKg,
                              height: 196,
                            ),
                            const Divider(height: 22),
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
                                SizedBox(
                                  height: 46,
                                  child: FilledButton(
                                    onPressed: () => _logWeight(profile),
                                    child: const Text('Log'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 3. STRENGTH e1RM LAB
                      FitxHudHeader(
                        'Strength Trend (e1RM)',
                        actionLabel: liftPoints.isNotEmpty
                            ? 'Peak ${UnitConverter.formatWeight(liftPoints.map((e) => e.e1RmKg).reduce((a, b) => a > b ? a : b), profile.unitPreference)}'
                            : null,
                        actionColor: FitxColors.secondary,
                        onActionTap: liftPoints.isNotEmpty ? () {} : null,
                      ),
                      const SizedBox(height: 10),
                      FitxCard(
                        padding: const EdgeInsets.all(16),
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
                                if (v != null) {
                                  setState(() => _selectedExerciseId = v);
                                }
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
                                      onSelected: (_) =>
                                          setState(() => _formula = f),
                                    ),
                                  );
                                }),
                                if (activeExercise.isDeadlift)
                                  const Flexible(
                                    child: MinimalTag(
                                      'Conservative estimate (+10% adj)',
                                      color: FitxColors.secondary,
                                      borderColor: FitxColors.secondary,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            StrengthTrendChart(
                              points: liftPoints,
                              unitPreference: profile.unitPreference,
                              height: 180,
                            ),
                            if (communityTier != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: FitxColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: FitxColors.borderSubtle,
                                  ),
                                ),
                                child: Text(
                                  'Community strength standards (not scientific): $communityTier',
                                  style: const TextStyle(
                                    color: FitxColors.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 4. CARDIO LOAD & ACWR TELEMETRY
                      if (cardioLedger != null) ...[
                        const FitxHudHeader('Conditioning Load & ACWR'),
                        const SizedBox(height: 10),
                        FitxCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    cardioLedger.acwr == null
                                        ? 'ACWR: ${cardioLedger.acwrZone.label}'
                                        : 'ACWR: ${cardioLedger.acwr!.toStringAsFixed(2)} (${cardioLedger.acwrZone.label})',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                      color: cardioLedger.isDangerAcwr
                                          ? FitxColors.danger
                                          : FitxColors.textPrimary,
                                    ),
                                  ),
                                  MinimalTag(
                                    '${cardioSessions.length} total',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'This week: ${cardioLedger.completedSessionsThisWeek}/${cardioLedger.targetSessionsThisWeek} sessions · '
                                '${cardioLedger.minutesThisWeek.round()} min · '
                                '${cardioLedger.caloriesBurnedThisWeek.round()} kcal burned',
                                style: const TextStyle(
                                  color: FitxColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '7d acute load: ${cardioLedger.acute7DayLoad.round()} MET-min · '
                                '28d weekly avg: ${cardioLedger.chronic28DayWeeklyAvgLoad.round()} MET-min (sweet spot 0.80–1.30)',
                                style: const TextStyle(
                                  color: FitxColors.textMuted,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // 5. BODY MEASUREMENTS & COMPOSITIONS
                      const FitxHudHeader('Body Measurements (Tape)'),
                      const SizedBox(height: 10),
                      FitxCard(
                        padding: const EdgeInsets.all(16),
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
                              const SizedBox(height: 10),
                              TextField(
                                controller: _hipController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'Hip ($lengthUnit, for US Navy)',
                                  isDense: true,
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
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
                                const SizedBox(width: 10),
                                FilledButton(
                                  onPressed: () => _logMeasurements(profile),
                                  child: const Text('Save Tape'),
                                ),
                              ],
                            ),
                            if (bfResult != null) ...[
                              const Divider(height: 24),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  MinimalTag(
                                    'BF%: ${bfResult.bodyFatPercent.toStringAsFixed(1)}% (${bfResult.method.label})',
                                    color: FitxColors.secondary,
                                    borderColor: FitxColors.secondary
                                        .withValues(alpha: 0.5),
                                  ),
                                  MinimalTag(
                                    'ACE: ${BodyMetricsCalc.classifyBodyFatAce(bfResult.bodyFatPercent, profile.sex)}',
                                    color: FitxColors.textPrimary,
                                  ),
                                  MinimalTag(
                                    'Clinical: ${BodyMetricsCalc.classifyBodyFatClinical(bfResult.bodyFatPercent, profile.sex)}',
                                  ),
                                  if (whtr != null)
                                    MinimalTag(
                                      'WHtR ${whtr.toStringAsFixed(2)} · ${BodyMetricsCalc.classifyWhtr(whtr)}',
                                    ),
                                ],
                              ),
                              if (bfResult.isApproximateExtreme)
                                const Padding(
                                  padding: EdgeInsets.only(top: 6),
                                  child: Text(
                                    'Approximate classification near extreme body-fat bounds.',
                                    style: TextStyle(
                                      color: FitxColors.textMuted,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              if (measurements.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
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
            ),
          ],
        ),
      ),
    );
  }
}

class _VitalStatRow extends StatelessWidget {
  const _VitalStatRow({
    required this.eyebrow,
    required this.value,
    this.subtitle,
    this.badgeText,
    required this.valueColor,
  });

  final String eyebrow;
  final String value;
  final String? subtitle;
  final String? badgeText;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.05,
            color: FitxColors.textMuted,
          ),
        ),
        const SizedBox(height: 3),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: valueColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (badgeText != null)
              MinimalTag(
                badgeText!,
                color: FitxColors.textPrimary,
              ),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: const TextStyle(
              fontSize: 11,
              color: FitxColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: FitxColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
