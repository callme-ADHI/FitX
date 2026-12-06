import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/seed/exercise_catalog.dart';
import '../../domain/calc/bodyweight_ladder.dart';
import '../../domain/calc/cardio_calc.dart';
import '../../domain/calc/strength_calc.dart';
import '../../domain/calc/unit_converter.dart';
import '../../domain/models/entities.dart';
import '../../domain/models/enums.dart';
import '../widgets/fitx_components.dart';
import '../widgets/flexibility_stretch_sheet.dart';

class _DraftSet {
  _DraftSet({required this.reps, required this.weightInput, this.rpe});

  int reps;
  double weightInput;
  double? rpe;
}

class _DraftExercise {
  _DraftExercise({required this.exercise, required this.sets});

  final Exercise exercise;
  final List<_DraftSet> sets;
}

/// Screen 6: Workout Session / Logger.
/// Pick any muscle group(s) (pre-seeded from adaptive suggestion, freely editable),
/// filter 240+ curated exercises by equipment context, log sets/reps/weight/RPE
/// with progressive overload guidance, and use a manual-start rest timer.
class WorkoutSessionScreen extends ConsumerStatefulWidget {
  const WorkoutSessionScreen({
    super.key,
    this.initialMode,
    this.manualPick = false,
  });

  final String? initialMode;
  final bool manualPick;

  @override
  ConsumerState<WorkoutSessionScreen> createState() =>
      _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  final Set<MuscleGroup> _selectedMuscles = <MuscleGroup>{};
  final List<_DraftExercise> _loggedExercises = <_DraftExercise>[];
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _cardioMinutesController =
      TextEditingController(text: '35');
  final TextEditingController _cardioDistanceController =
      TextEditingController();

  bool _isCardioMode = false;
  CardioActivityType _cardioType = CardioActivityType.walk;
  CardioIntensityZone _cardioZone = CardioActivityType.walk.defaultZone;

  bool _seededFromSuggestion = false;
  bool _persistentSoreness = false;
  bool _saving = false;

  // Manual-start rest timer state
  Timer? _restTimer;
  int _restTargetSeconds = 90;
  int _restRemainingSeconds = 90;
  bool _timerRunning = false;

  @override
  void initState() {
    super.initState();
    _applyRouteIntent(resetSelection: false);
  }

  @override
  void didUpdateWidget(covariant WorkoutSessionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialMode != widget.initialMode ||
        oldWidget.manualPick != widget.manualPick) {
      _applyRouteIntent(resetSelection: true);
    }
  }

  void _applyRouteIntent({required bool resetSelection}) {
    if (widget.initialMode == 'cardio') {
      _isCardioMode = true;
      _seededFromSuggestion = true;
    } else if (widget.initialMode == 'resistance') {
      _isCardioMode = false;
      if (resetSelection) {
        _seededFromSuggestion = false;
        _selectedMuscles.clear();
      }
    } else if (widget.manualPick) {
      _isCardioMode = false;
      _seededFromSuggestion = true;
      _selectedMuscles.clear();
    }
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    _searchController.dispose();
    _cardioMinutesController.dispose();
    _cardioDistanceController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _restTimer?.cancel();
    if (_restRemainingSeconds <= 0) {
      _restRemainingSeconds = _restTargetSeconds;
    }
    setState(() => _timerRunning = true);
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_restRemainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _restRemainingSeconds = 0;
          _timerRunning = false;
        });
      } else {
        setState(() => _restRemainingSeconds--);
      }
    });
  }

  void _pauseTimer() {
    _restTimer?.cancel();
    setState(() => _timerRunning = false);
  }

  void _resetTimer([int? presetSeconds]) {
    _restTimer?.cancel();
    setState(() {
      if (presetSeconds != null) {
        _restTargetSeconds = presetSeconds;
      }
      _restRemainingSeconds = _restTargetSeconds;
      _timerRunning = false;
    });
  }

  void _addExercise(Exercise exercise, UnitPreference unit) {
    final alreadyAdded =
        _loggedExercises.any((d) => d.exercise.id == exercise.id);
    if (alreadyAdded) return;

    final defaultWeight = unit == UnitPreference.metric ? 40.0 : 90.0;
    setState(() {
      _loggedExercises.add(
        _DraftExercise(
          exercise: exercise,
          sets: [
            _DraftSet(reps: 10, weightInput: defaultWeight, rpe: 8.0),
            _DraftSet(reps: 10, weightInput: defaultWeight, rpe: 8.0),
          ],
        ),
      );
    });
  }

  List<double> _historicalE1RmsFor(String exerciseId, List<SessionLog> sessions) {
    final list = <double>[];
    final sorted = [...sessions]..sort((a, b) => a.date.compareTo(b.date));
    final ex = ExerciseCatalog.findById(exerciseId);
    for (final s in sorted) {
      for (final e in s.exercises) {
        if (e.exerciseId == exerciseId && e.sets.isNotEmpty) {
          list.add(
            StrengthCalc.bestSession1RmKg(
              sets: e.sets,
              isDeadlift: ex?.isDeadlift ?? false,
            ),
          );
        }
      }
    }
    return list;
  }

  Future<void> _showPostWorkoutStretchPrompt(
    List<MuscleGroup> trainedMuscles,
  ) async {
    final flexLedger = ref.read(flexibilityLedgerProvider);
    if (!mounted || flexLedger == null) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FitxColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => FlexibilityStretchSheet(
        trainedMuscles: trainedMuscles,
        ledger: flexLedger,
        onSave: (entries) =>
            ref.read(repositoryProvider).logFlexibilityEntries(entries),
      ),
    );
  }

  Future<void> _saveSession(
    UserProfile profile,
    EquipmentContext equipment,
  ) async {
    if (_loggedExercises.isEmpty || _saving) return;
    setState(() => _saving = true);

    try {
      final trainedMuscles = _loggedExercises
          .map((d) => d.exercise.primaryMuscle)
          .toList();
      final sessionExercises = _loggedExercises.map((draft) {
        return SessionExerciseLog(
          exerciseId: draft.exercise.id,
          sets: draft.sets
              .where((s) => s.reps > 0)
              .map(
                (s) => LoggedSetData(
                  reps: s.reps,
                  weightKg: UnitConverter.fromInputWeight(
                    s.weightInput,
                    profile.unitPreference,
                  ),
                  rpe: s.rpe,
                ),
              )
              .toList(),
        );
      }).where((e) => e.sets.isNotEmpty).toList();

      if (sessionExercises.isEmpty) return;

      final session = SessionLog(
        id: 'sess_${DateTime.now().millisecondsSinceEpoch}',
        date: DateTime.now(),
        exercises: sessionExercises,
        equipmentContext: equipment,
      );

      await ref.read(repositoryProvider).logWorkoutSession(
            session,
            persistentSorenessOrJointPain: _persistentSoreness,
          );

      if (!mounted) return;
      _restTimer?.cancel();
      setState(() {
        _loggedExercises.clear();
        _persistentSoreness = false;
        _timerRunning = false;
        _restRemainingSeconds = _restTargetSeconds;
      });
      await _showPostWorkoutStretchPrompt(trainedMuscles);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session saved to rolling volume ledger.')),
      );
      context.go('/dashboard');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveCardio(UserProfile profile) async {
    final mins = double.tryParse(_cardioMinutesController.text.trim());
    if (mins == null || mins <= 0 || _saving) return;

    final rawDist = double.tryParse(_cardioDistanceController.text.trim());
    final distKm = (rawDist != null && rawDist > 0)
        ? UnitConverter.fromInputDistance(rawDist, profile.unitPreference)
        : null;

    setState(() => _saving = true);
    try {
      final spike = await ref.read(repositoryProvider).logCardioSession(
            type: _cardioType,
            durationMinutes: mins,
            distanceKm: distKm,
            zoneOverride: _cardioZone,
          );
      if (!mounted) return;
      _cardioDistanceController.clear();
      await _showPostWorkoutStretchPrompt(const [
        MuscleGroup.quads,
        MuscleGroup.hamstrings,
        MuscleGroup.calves,
      ]);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            spike.isSpike
                ? 'Cardio saved (${_cardioType.label}). Caution: ${spike.reason}'
                : 'Cardio saved (${_cardioType.label}, ${mins.round()} min) & conditioning ledger updated.',
          ),
        ),
      );
      context.go('/dashboard');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileStreamProvider).valueOrNull;
    final goal = ref.watch(goalStreamProvider).valueOrNull;
    final equipment = ref.watch(effectiveEquipmentContextProvider);
    final nextSession = ref.watch(nextSessionRecommendationProvider);
    final sessions = ref.watch(sessionsStreamProvider).valueOrNull ?? [];
    final cardioSessions =
        ref.watch(cardioSessionsStreamProvider).valueOrNull ?? [];
    final ledgers = ref.watch(ledgersStreamProvider).valueOrNull ?? [];
    final cardioLedger = ref.watch(cardioLedgerProvider);
    final flexLedger = ref.watch(flexibilityLedgerProvider);

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_seededFromSuggestion && nextSession != null) {
      _seededFromSuggestion = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.initialMode == null &&
            !widget.manualPick &&
            nextSession.isCardioPrimary &&
            nextSession.cardioSuggestion != null) {
          setState(() {
            _isCardioMode = true;
            _cardioType = nextSession.cardioSuggestion!.recommendedType;
            _cardioZone = nextSession.cardioSuggestion!.recommendedZone;
            _cardioMinutesController.text =
                nextSession.cardioSuggestion!.recommendedDurationMinutes
                    .toString();
          });
        } else if (nextSession.suggestedMuscles.isNotEmpty) {
          setState(() {
            _selectedMuscles.addAll(
              nextSession.suggestedMuscles.map((m) => m.ledger.muscleGroup),
            );
          });
        }
      });
    }

    final filteredExercises = ExerciseCatalog.filter(
      targetMuscles: _selectedMuscles,
      equipmentContext: equipment,
      hasPullUpBar: profile.hasPullUpBar,
      query: _searchController.text,
    );

    final weightUnit = UnitConverter.weightUnitLabel(profile.unitPreference);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Logger'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/log/extra'),
            icon: const Icon(
              Icons.bolt_outlined,
              size: 17,
              color: FitxColors.primary,
            ),
            label: const Text(
              'Extra',
              style: TextStyle(color: FitxColors.primary),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ActionChip(
              backgroundColor: FitxColors.surfaceVariant,
              side: const BorderSide(color: FitxColors.border),
              label: Text(
                equipment.label,
                style: const TextStyle(fontSize: 12),
              ),
              onPressed: () {
                final next = equipment == EquipmentContext.gym
                    ? EquipmentContext.home
                    : EquipmentContext.gym;
                ref
                    .read(sessionEquipmentProvider.notifier)
                    .selectForSession(next);
              },
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Resistance')),
                  selected: !_isCardioMode,
                  selectedColor: FitxColors.primary,
                  backgroundColor: FitxColors.surfaceVariant,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: !_isCardioMode
                        ? FitxColors.textPrimary
                        : FitxColors.textSecondary,
                  ),
                  onSelected: (_) => setState(() => _isCardioMode = false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Cardio / Conditioning')),
                  selected: _isCardioMode,
                  selectedColor: FitxColors.primary,
                  backgroundColor: FitxColors.surfaceVariant,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _isCardioMode
                        ? FitxColors.textPrimary
                        : FitxColors.textSecondary,
                  ),
                  onSelected: (_) => setState(() => _isCardioMode = true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_isCardioMode)
            ..._buildCardioSection(
              profile: profile,
              goal: goal,
              ledgers: ledgers,
              sessions: sessions,
              cardioSessions: cardioSessions,
              cardioLedger: cardioLedger,
            )
          else ...[
            if (goal != null && goal.goalType == GoalType.hybrid) ...[
              ..._buildHybridBannerWidgets(
                CardioCalc.evaluateHybridInterference(
                  goalType: goal.goalType,
                  cardioLedger: cardioLedger,
                  resistanceSessions: sessions,
                  cardioSessions: cardioSessions,
                  ledgers: ledgers,
                  now: DateTime.now(),
                  loggingCardio: false,
                  selectedResistanceMuscles: {
                    ..._selectedMuscles,
                    ..._loggedExercises.map((e) => e.exercise.primaryMuscle),
                  },
                ),
              ),
            ],
            if (flexLedger != null &&
                (flexLedger.isRequired || _loggedExercises.isNotEmpty)) ...[
              FitxCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                borderColor: flexLedger.isRequired
                    ? FitxColors.secondary.withValues(alpha: 0.6)
                    : FitxColors.border,
                child: Row(
                  children: [
                    Icon(
                      Icons.self_improvement_outlined,
                      size: 18,
                      color: flexLedger.isRequired
                          ? FitxColors.secondary
                          : FitxColors.textSecondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        flexLedger.isBodyweightGapNotice
                            ? 'Bodyweight-only ROM gap: stretch trained muscles 2–4 min post-workout (cap 10m/wk).'
                            : 'Flexibility module: stretch warm muscles 2–4 min post-workout (cap 10m/wk).',
                        style: const TextStyle(
                          color: FitxColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _showPostWorkoutStretchPrompt(
                        _loggedExercises.isNotEmpty
                            ? _loggedExercises
                                .map((e) => e.exercise.primaryMuscle)
                                .toList()
                            : _selectedMuscles.toList(),
                      ),
                      child: const Text('Stretch'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            // Manual-start rest timer
            FitxCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'REST TIMER (MANUAL START)',
                          style: TextStyle(
                            color: FitxColors.textMuted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          FitxFormatters.durationMmSs(_restRemainingSeconds),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        OutlinedButton(
                          onPressed: _timerRunning ? _pauseTimer : _startTimer,
                          child: Text(_timerRunning ? 'Pause' : 'Start'),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Reset Timer',
                          onPressed: () => _resetTimer(),
                          icon: const Icon(Icons.refresh, size: 20),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [60, 90, 120, 180].map((sec) {
                    final selected = _restTargetSeconds == sec;
                    return ChoiceChip(
                      label: Text('${sec}s'),
                      selected: selected,
                      backgroundColor: FitxColors.surfaceElevated,
                      selectedColor: FitxColors.accent,
                      labelStyle: TextStyle(
                        fontSize: 11.5,
                        color: selected
                            ? FitxColors.textPrimary
                            : FitxColors.textSecondary,
                      ),
                      onSelected: (_) => _resetTimer(sec),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Muscle group selector (freely deviates from suggestion)
          const SectionLabel('Muscle Groups Trained Today'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: MuscleGroup.values.map((m) {
              final selected = _selectedMuscles.contains(m);
              return FilterChip(
                label: Text(m.label),
                selected: selected,
                backgroundColor: FitxColors.surface,
                selectedColor: FitxColors.accent,
                checkmarkColor: FitxColors.textPrimary,
                side: const BorderSide(color: FitxColors.border),
                labelStyle: TextStyle(
                  fontSize: 12,
                  color: selected
                      ? FitxColors.textPrimary
                      : FitxColors.textSecondary,
                ),
                onSelected: (val) {
                  setState(() {
                    if (val) {
                      _selectedMuscles.add(m);
                    } else {
                      _selectedMuscles.remove(m);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 18),

          // Active exercises logged in this session
          if (_loggedExercises.isNotEmpty) ...[
            const SectionLabel('Active Session Sets'),
            const SizedBox(height: 8),
            ..._loggedExercises.asMap().entries.map((entry) {
              final exIdx = entry.key;
              final draft = entry.value;
              final pastE1Rms = _historicalE1RmsFor(draft.exercise.id, sessions);
              final overload = StrengthCalc.evaluateProgressiveOverload(
                experienceLevel: profile.experienceLevel,
                primaryMuscle: draft.exercise.primaryMuscle,
                recentSessionBestE1Rms: pastE1Rms,
                hitTargetRepsAndSetsLastSession: true,
              );

              final bestCurrentEstimate = draft.sets.fold<double>(0.0, (acc, s) {
                final est = StrengthCalc.estimate1Rm(
                  weightKg: UnitConverter.fromInputWeight(
                    s.weightInput,
                    profile.unitPreference,
                  ),
                  reps: s.reps,
                  isDeadlift: draft.exercise.isDeadlift,
                ).estimated1RmKg;
                return est > acc ? est : acc;
              });

              final ladder = BodyweightLadderCalc.evaluateProgression(
                exercise: draft.exercise,
                sessionHistory: sessions,
                equipmentContext: equipment,
                hasPullUpBar: profile.hasPullUpBar,
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FitxCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  draft.exercise.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.5,
                                  ),
                                ),
                                Text(
                                  '${draft.exercise.primaryMuscle.label}'
                                  '${draft.exercise.secondaryMuscles.isEmpty ? '' : ' · +${draft.exercise.secondaryMuscles.map((e) => e.label).join(', ')}'}',
                                  style: const TextStyle(
                                    color: FitxColors.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () => setState(
                              () => _loggedExercises.removeAt(exIdx),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: FitxColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          ladder != null
                              ? ladder.reason
                              : '${overload.headline} — e1RM: ${UnitConverter.formatWeight(bestCurrentEstimate, profile.unitPreference)}'
                                  '${draft.exercise.isDeadlift ? ' (conservative estimate)' : ''}',
                          style: const TextStyle(
                            color: FitxColors.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                      if (ladder != null &&
                          ladder.readyToAdvance &&
                          ladder.nextExercise != null) ...[
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () {
                            final nextEx = ladder.nextExercise!;
                            setState(() {
                              _loggedExercises[exIdx] = _DraftExercise(
                                exercise: nextEx,
                                sets: [
                                  _DraftSet(
                                    reps: 8,
                                    weightInput: 0.0,
                                    rpe: 8.0,
                                  ),
                                  _DraftSet(
                                    reps: 8,
                                    weightInput: 0.0,
                                    rpe: 8.0,
                                  ),
                                ],
                              );
                            });
                          },
                          icon: const Icon(Icons.trending_up_rounded, size: 16),
                          label: Text(
                            'Advance to Tier ${ladder.currentTier + 1}: ${ladder.nextExercise!.name}',
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      ...draft.sets.asMap().entries.map((setEntry) {
                        final sIdx = setEntry.key;
                        final set = setEntry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 28,
                                child: Text(
                                  'S${sIdx + 1}',
                                  style: const TextStyle(
                                    color: FitxColors.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: TextFormField(
                                  initialValue:
                                      set.weightInput.toStringAsFixed(1),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: InputDecoration(
                                    labelText: weightUnit,
                                    isDense: true,
                                  ),
                                  onChanged: (v) {
                                    final parsed = double.tryParse(v);
                                    if (parsed != null) {
                                      setState(() => set.weightInput = parsed);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  initialValue: set.reps.toString(),
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Reps',
                                    isDense: true,
                                  ),
                                  onChanged: (v) {
                                    final parsed = int.tryParse(v);
                                    if (parsed != null) {
                                      setState(() => set.reps = parsed);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 64,
                                child: TextFormField(
                                  initialValue:
                                      set.rpe?.toStringAsFixed(1) ?? '',
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'RPE',
                                    isDense: true,
                                  ),
                                  onChanged: (v) {
                                    set.rpe = double.tryParse(v);
                                  },
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.remove_circle_outline,
                                  size: 18,
                                  color: FitxColors.textMuted,
                                ),
                                onPressed: draft.sets.length <= 1
                                    ? null
                                    : () => setState(
                                          () => draft.sets.removeAt(sIdx),
                                        ),
                              ),
                            ],
                          ),
                        );
                      }),
                      TextButton.icon(
                        onPressed: () {
                          final last = draft.sets.last;
                          setState(() {
                            draft.sets.add(
                              _DraftSet(
                                reps: last.reps,
                                weightInput: last.weightInput,
                                rpe: last.rpe,
                              ),
                            );
                          });
                        },
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add Set'),
                      ),
                    ],
                  ),
                ),
              );
            }),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Persistent soreness or joint pain today',
                style: TextStyle(fontSize: 13.5),
              ),
              subtitle: const Text(
                'Used with ≥10% lift drop for urgent overtraining check',
                style: TextStyle(fontSize: 11.5, color: FitxColors.textMuted),
              ),
              value: _persistentSoreness,
              onChanged: (v) => setState(() => _persistentSoreness = v),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed:
                  _saving ? null : () => _saveSession(profile, equipment),
              child: Text(
                _saving ? 'Saving Session...' : 'Complete & Save Session',
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Exercise library picker filtered by muscles + equipment context
          SectionLabel(
            'Exercise Library (${filteredExercises.length} · ${equipment.label})',
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Search curated exercises...',
              prefixIcon: Icon(Icons.search, size: 18),
            ),
          ),
          const SizedBox(height: 10),
          ...filteredExercises.take(40).map((ex) {
            final added = _loggedExercises.any((d) => d.exercise.id == ex.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FitxCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                onTap: () => _addExercise(ex, profile.unitPreference),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ex.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${ex.primaryMuscle.label} · ${ex.equipmentNeeded.label} · ${ex.difficulty.label}'
                            '${ex.isDeadlift ? ' · Deadlift (+10% 1RM adj)' : ''}',
                            style: const TextStyle(
                              color: FitxColors.textSecondary,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      added ? Icons.check_circle : Icons.add_circle_outline,
                      size: 20,
                      color: added ? FitxColors.positive : FitxColors.accent,
                    ),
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

  List<Widget> _buildHybridBannerWidgets(HybridInterferenceReport report) {
    if (!report.isHybridGoal || report.notes.isEmpty) return const [];
    final isAlert = report.cardioCapReached || report.lowerBodyStaggerConflict;
    final color = isAlert ? FitxColors.danger : FitxColors.secondary;
    return [
      FitxCard(
        borderColor: color,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isAlert
                  ? 'Hybrid Interference Guardrail'
                  : 'Hybrid Conditioning Guidance',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 4),
            ...report.notes.map(
              (n) => Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  '• $n',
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
      const SizedBox(height: 12),
    ];
  }

  List<Widget> _buildCardioSection({
    required UserProfile profile,
    required Goal? goal,
    required List<MuscleLedger> ledgers,
    required List<SessionLog> sessions,
    required List<CardioSession> cardioSessions,
    required CardioLedger? cardioLedger,
  }) {
    final mins = double.tryParse(_cardioMinutesController.text.trim()) ?? 0.0;
    final rawDist = double.tryParse(_cardioDistanceController.text.trim());
    final distKm = (rawDist != null && rawDist > 0)
        ? UnitConverter.fromInputDistance(rawDist, profile.unitPreference)
        : null;
    final estKcal = CardioCalc.estimateCaloriesBurned(
      type: _cardioType,
      weightKg: profile.weightKg,
      durationMinutes: mins,
    );
    final spikeCheck = CardioCalc.checkSingleSessionSpike(
      candidateDurationMinutes: mins,
      candidateDistanceKm: distKm,
      history: cardioSessions,
      asOf: DateTime.now(),
    );
    final hybridReport = goal == null
        ? null
        : CardioCalc.evaluateHybridInterference(
            goalType: goal.goalType,
            cardioLedger: cardioLedger,
            resistanceSessions: sessions,
            cardioSessions: cardioSessions,
            ledgers: ledgers,
            now: DateTime.now(),
            loggingCardio: true,
            candidateCardioType: _cardioType,
            candidateCardioZone: _cardioZone,
          );
    final distUnit = UnitConverter.distanceUnitLabel(profile.unitPreference);

    return [
      if (cardioLedger != null)
        FitxCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'This Week: ${cardioLedger.completedSessionsThisWeek}/${cardioLedger.targetSessionsThisWeek} sessions · ${cardioLedger.minutesThisWeek.round()} min',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      cardioLedger.acwr == null
                          ? 'ACWR: ${cardioLedger.acwrZone.label}'
                          : 'ACWR: ${cardioLedger.acwr!.toStringAsFixed(2)} (${cardioLedger.acwrZone.label})',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: cardioLedger.isDangerAcwr
                            ? FitxColors.danger
                            : FitxColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              MinimalTag(cardioLedger.profile.cardioPriority.label),
            ],
          ),
        ),
      const SizedBox(height: 12),
      if (hybridReport != null) ..._buildHybridBannerWidgets(hybridReport),
      const SectionLabel('Activity Type (Zero-Equipment & Low-Interference)'),
      const SizedBox(height: 8),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: CardioActivityType.values.map((t) {
          final selected = t == _cardioType;
          final preferTag = goal?.goalType == GoalType.hybrid && t.isLowInterference
              ? ' · Low Interf.'
              : '';
          return ChoiceChip(
            label: Text('${t.label} (${t.met} MET$preferTag)'),
            selected: selected,
            selectedColor: FitxColors.primary,
            backgroundColor: FitxColors.surfaceVariant,
            labelStyle: TextStyle(
              fontSize: 12,
              color:
                  selected ? FitxColors.textPrimary : FitxColors.textSecondary,
            ),
            onSelected: (_) => setState(() {
              _cardioType = t;
              _cardioZone = t.defaultZone;
            }),
          );
        }).toList(),
      ),
      const SizedBox(height: 16),
      const SectionLabel('Intensity Zone (80/20 Polarized Model)'),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: CardioIntensityZone.values.map((z) {
          final selected = z == _cardioZone;
          return ChoiceChip(
            label: Text(z.label),
            selected: selected,
            selectedColor: FitxColors.primary,
            backgroundColor: FitxColors.surfaceVariant,
            labelStyle: TextStyle(
              fontSize: 12,
              color:
                  selected ? FitxColors.textPrimary : FitxColors.textSecondary,
            ),
            onSelected: (_) => setState(() => _cardioZone = z),
          );
        }).toList(),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _cardioMinutesController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Duration (min)',
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _cardioDistanceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Distance (opt, $distUnit)',
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      FitxCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Estimated Burn (MET Formula)',
              style: TextStyle(color: FitxColors.textSecondary, fontSize: 12.5),
            ),
            Text(
              '~${estKcal.round()} kcal',
              style: const TextStyle(
                color: FitxColors.secondary,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
      if (spikeCheck.isSpike) ...[
        const SizedBox(height: 12),
        FitxCard(
          borderColor: FitxColors.danger,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 18,
                color: FitxColors.danger,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  spikeCheck.reason!,
                  style: const TextStyle(
                    color: FitxColors.danger,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 18),
      FilledButton(
        onPressed: _saving || mins <= 0 ? null : () => _saveCardio(profile),
        child: Text(
          _saving ? 'Saving Cardio...' : 'Complete & Save Cardio',
        ),
      ),
    ];
  }
}
