import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/calc/calc_constants.dart';
import '../../domain/calc/flexibility_calc.dart';
import '../../domain/models/enums.dart';
import 'fitx_components.dart';

/// Post-workout static stretching modal (Section 4 Screen 6 + Section 7 Flexibility Module).
/// Enforces passive hold preference, warm post-workout timing, and the 10 min/wk/muscle cap.
class FlexibilityStretchSheet extends StatefulWidget {
  const FlexibilityStretchSheet({
    super.key,
    required this.trainedMuscles,
    required this.ledger,
    required this.onSave,
  });

  final List<MuscleGroup> trainedMuscles;
  final FlexibilityLedger ledger;
  final Future<void> Function(
    List<
        ({
          MuscleGroup muscleGroup,
          int durationSeconds,
          FlexibilityTechnique technique,
        })>
    entries,
  ) onSave;

  @override
  State<FlexibilityStretchSheet> createState() =>
      _FlexibilityStretchSheetState();
}

class _FlexibilityStretchSheetState extends State<FlexibilityStretchSheet> {
  late final List<FlexibilityPrescription> _items;
  late final Map<MuscleGroup, int> _selectedDurationSec;
  final Map<MuscleGroup, bool> _completed = <MuscleGroup, bool>{};

  MuscleGroup? _activeMuscle;
  int _timerRemainingSec = 0;
  Timer? _timer;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _items = FlexibilityCalc.buildPostWorkoutSuggestions(
      trainedMuscles: widget.trainedMuscles,
      ledger: widget.ledger,
    );
    _selectedDurationSec = {
      for (final item in _items)
        item.muscleGroup: item.recommendedSeconds,
    };
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startOrToggleTimer(FlexibilityPrescription item) {
    final targetSec = _selectedDurationSec[item.muscleGroup] ?? 0;
    if (targetSec <= 0 || item.capReached) return;

    if (_activeMuscle == item.muscleGroup && _timer != null) {
      _timer?.cancel();
      setState(() => _timer = null);
      return;
    }

    _timer?.cancel();
    setState(() {
      _activeMuscle = item.muscleGroup;
      _timerRemainingSec = targetSec;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_timerRemainingSec <= 1) {
        t.cancel();
        setState(() {
          _timer = null;
          _timerRemainingSec = 0;
          _completed[item.muscleGroup] = true;
        });
      } else {
        setState(() => _timerRemainingSec--);
      }
    });
  }

  Future<void> _saveSelected() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final toLog = <({
        MuscleGroup muscleGroup,
        int durationSeconds,
        FlexibilityTechnique technique,
      })>[];
      for (final item in _items) {
        final isDone = _completed[item.muscleGroup] ?? false;
        final sec = _selectedDurationSec[item.muscleGroup] ?? 0;
        if (isDone && sec > 0) {
          toLog.add((
            muscleGroup: item.muscleGroup,
            durationSeconds: sec,
            technique: item.preferredTechnique,
          ));
        }
      }
      if (toLog.isNotEmpty) {
        await widget.onSave(toLog);
      }
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = _completed.values.where((v) => v).length;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: FitxColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Stretch trained muscles? 2–4 min each',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                MinimalTag(
                  widget.ledger.isRequired ? 'Required' : 'Post-Workout',
                  color: widget.ledger.isRequired
                      ? FitxColors.secondary
                      : FitxColors.primary,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              widget.ledger.isBodyweightGapNotice
                  ? 'Muscles are warm now. Bodyweight-only training lacks external load ROM gains — passive static stretching is non-optional here (capped at 10 min/wk/muscle).'
                  : 'Muscles are warm now — passive static holds (≥2×/wk for ≥2 wks) drive long-term ROM gains. Hard capped at 10 min/wk per muscle.',
              style: const TextStyle(
                color: FitxColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 14),
            ..._items.map((item) {
              final sec = _selectedDurationSec[item.muscleGroup] ?? 0;
              final isDone = _completed[item.muscleGroup] ?? false;
              final isRunning =
                  _activeMuscle == item.muscleGroup && _timer != null;
              final loggedMin =
                  (item.loggedWeeklySeconds / 60.0).toStringAsFixed(1);

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FitxCard(
                  padding: const EdgeInsets.all(12),
                  borderColor:
                      isDone ? FitxColors.success : FitxColors.border,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.muscleGroup.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Text(
                            '$loggedMin / 10.0 min wk',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: item.capReached
                                  ? FitxColors.secondary
                                  : FitxColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.passiveCue,
                        style: const TextStyle(
                          color: FitxColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (item.capReached)
                        const Text(
                          'Weekly 10 min/muscle cap reached — no added ROM benefit beyond this.',
                          style: TextStyle(
                            color: FitxColors.secondary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      else ...[
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (final presetSec in {
                              CalcConstants.flexibilityMinSecondsPerSession
                                  .clamp(30, item.remainingWeeklyCapSeconds),
                              CalcConstants.flexibilityDefaultSecondsPerSession
                                  .clamp(30, item.remainingWeeklyCapSeconds),
                              CalcConstants.flexibilityMaxSecondsPerSession
                                  .clamp(30, item.remainingWeeklyCapSeconds),
                            })
                              ChoiceChip(
                                label: Text(
                                  presetSec % 60 == 0
                                      ? '${presetSec ~/ 60} min'
                                      : '${(presetSec / 60).toStringAsFixed(1)} min',
                                ),
                                selected: sec == presetSec,
                                selectedColor: FitxColors.primary,
                                backgroundColor: FitxColors.surfaceVariant,
                                labelStyle: const TextStyle(fontSize: 11),
                                onSelected: (_) {
                                  setState(() {
                                    _selectedDurationSec[item.muscleGroup] =
                                        presetSec;
                                  });
                                },
                              ),
                            OutlinedButton.icon(
                              onPressed: () => _startOrToggleTimer(item),
                              icon: Icon(
                                isRunning
                                    ? Icons.pause
                                    : Icons.timer_outlined,
                                size: 15,
                              ),
                              label: Text(
                                isRunning
                                    ? FitxFormatters.durationMmSs(
                                        _timerRemainingSec,
                                      )
                                    : 'Timer ${FitxFormatters.durationMmSs(sec)}',
                              ),
                            ),
                            FilterChip(
                              label: Text(isDone ? 'Stretched' : 'Mark Done'),
                              selected: isDone,
                              selectedColor: FitxColors.success,
                              onSelected: (v) => setState(
                                () => _completed[item.muscleGroup] = v,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        _saving ? null : () => Navigator.of(context).pop(),
                    child: const Text('Skip for Now'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: (_saving || completedCount == 0)
                        ? null
                        : _saveSelected,
                    child: Text(
                      _saving
                          ? 'Saving...'
                          : 'Save Stretches ($completedCount)',
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
