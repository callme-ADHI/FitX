import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/seed/exercise_catalog.dart';
import '../../domain/calc/strength_calc.dart';
import '../../domain/calc/unit_converter.dart';
import '../../domain/models/entities.dart';
import '../../domain/models/enums.dart';
import '../widgets/fitx_components.dart';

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
  const WorkoutSessionScreen({super.key});

  @override
  ConsumerState<WorkoutSessionScreen> createState() =>
      _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  final Set<MuscleGroup> _selectedMuscles = <MuscleGroup>{};
  final List<_DraftExercise> _loggedExercises = <_DraftExercise>[];
  final TextEditingController _searchController = TextEditingController();

  bool _seededFromSuggestion = false;
  bool _persistentSoreness = false;
  bool _saving = false;

  // Manual-start rest timer state
  Timer? _restTimer;
  int _restTargetSeconds = 90;
  int _restRemainingSeconds = 90;
  bool _timerRunning = false;

  @override
  void dispose() {
    _restTimer?.cancel();
    _searchController.dispose();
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

  Future<void> _saveSession(
    UserProfile profile,
    EquipmentContext equipment,
  ) async {
    if (_loggedExercises.isEmpty || _saving) return;
    setState(() => _saving = true);

    try {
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session saved to rolling volume ledger.')),
      );
      context.go('/dashboard');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileStreamProvider).valueOrNull;
    final equipment = ref.watch(effectiveEquipmentContextProvider);
    final nextSession = ref.watch(nextSessionRecommendationProvider);
    final sessions = ref.watch(sessionsStreamProvider).valueOrNull ?? [];

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_seededFromSuggestion &&
        nextSession != null &&
        nextSession.suggestedMuscles.isNotEmpty) {
      _seededFromSuggestion = true;
      _selectedMuscles.addAll(
        nextSession.suggestedMuscles.map((m) => m.ledger.muscleGroup),
      );
    }

    final filteredExercises = ExerciseCatalog.filter(
      targetMuscles: _selectedMuscles,
      equipmentContext: equipment,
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
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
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
                          '${overload.headline} — e1RM: ${UnitConverter.formatWeight(bestCurrentEstimate, profile.unitPreference)}'
                          '${draft.exercise.isDeadlift ? ' (conservative estimate)' : ''}',
                          style: const TextStyle(
                            color: FitxColors.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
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
      ),
    );
  }
}
