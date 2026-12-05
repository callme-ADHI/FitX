import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/calc/calc_constants.dart';
import '../../domain/calc/volume_calc.dart';
import '../../domain/models/enums.dart';
import '../widgets/fitx_components.dart';

/// Screen 7: Extra Activity Quick-Log.
/// Logs ad-hoc activities (e.g. "100 push-ups"), auto-suggests editable muscle
/// group tag, computes bonus set credit via named config constants, and keeps
/// bonus credits visually distinguished from real resistance sets.
class ExtraActivityScreen extends ConsumerStatefulWidget {
  const ExtraActivityScreen({super.key});

  @override
  ConsumerState<ExtraActivityScreen> createState() =>
      _ExtraActivityScreenState();
}

class _ExtraActivityScreenState extends ConsumerState<ExtraActivityScreen> {
  final _descController = TextEditingController(text: '100 push-ups');
  final _qtyController = TextEditingController(text: '100');

  ExtraActivityType _type = ExtraActivityType.repsOnly;
  MuscleGroup _selectedMuscle = MuscleGroup.chest;
  bool _manualTagOverride = false;
  bool _saving = false;

  @override
  void dispose() {
    _descController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  void _onDescriptionChanged(String text) {
    if (!_manualTagOverride) {
      setState(() {
        _selectedMuscle = VolumeCalc.suggestMuscleGroupFromActivity(text);
      });
    } else {
      setState(() {});
    }
  }

  Future<void> _submit() async {
    final desc = _descController.text.trim();
    final qty = double.tryParse(_qtyController.text.trim());
    if (desc.isEmpty || qty == null || qty <= 0 || _saving) return;

    setState(() => _saving = true);
    try {
      await ref.read(repositoryProvider).logExtraActivity(
            activityType: _type,
            description: desc,
            muscleGroupTag: _selectedMuscle,
            quantity: qty,
          );
      if (!mounted) return;
      _descController.clear();
      _qtyController.clear();
      _manualTagOverride = false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Extra activity logged & bonus sets added to ledger.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final logs = ref.watch(extraActivitiesStreamProvider).valueOrNull ?? [];
    final qty = double.tryParse(_qtyController.text.trim()) ?? 0.0;
    final previewCredit = VolumeCalc.computeBonusSetCredit(
      activityType: _type,
      quantity: qty,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Extra Activity Quick-Log')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 112),
        children: [
          FitxCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('Activity Type'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ExtraActivityType.values.map((t) {
                    final selected = t == _type;
                    return ChoiceChip(
                      label: Text(t.label),
                      selected: selected,
                      backgroundColor: FitxColors.surfaceElevated,
                      selectedColor: FitxColors.accent,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: selected
                            ? FitxColors.textPrimary
                            : FitxColors.textSecondary,
                      ),
                      onSelected: (_) => setState(() => _type = t),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _descController,
                  onChanged: _onDescriptionChanged,
                  decoration: const InputDecoration(
                    labelText: 'Activity Description',
                    hintText: 'e.g. 100 push-ups, 30 min run, 40 pull-ups',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _qtyController,
                  onChanged: (_) => setState(() {}),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: switch (_type) {
                      ExtraActivityType.repsOnly => 'Total Reps',
                      ExtraActivityType.duration => 'Duration (minutes)',
                      ExtraActivityType.distance => 'Distance (km)',
                    },
                  ),
                ),
                const SizedBox(height: 14),
                SectionLabel(
                  'Muscle Group Tag (${_manualTagOverride ? 'Manual' : 'Auto-Suggested'})',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: MuscleGroup.values.map((m) {
                    final selected = m == _selectedMuscle;
                    return ChoiceChip(
                      label: Text(m.label),
                      selected: selected,
                      backgroundColor: FitxColors.surfaceElevated,
                      selectedColor: FitxColors.accent,
                      labelStyle: TextStyle(
                        fontSize: 11.5,
                        color: selected
                            ? FitxColors.textPrimary
                            : FitxColors.textSecondary,
                      ),
                      onSelected: (_) {
                        setState(() {
                          _selectedMuscle = m;
                          _manualTagOverride = true;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: FitxColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: FitxColors.border),
                  ),
                  child: Text(
                    'Extra: ${_descController.text.isEmpty ? 'Activity' : _descController.text} → '
                    '+${FitxFormatters.setsCount(previewCredit)} bonus sets to ${_selectedMuscle.label}\n'
                    'Rule: floor(reps / ${CalcConstants.repsPerBonusSet}) · Visually distinct from gym hard sets',
                    style: const TextStyle(
                      color: FitxColors.bonus,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _submit,
                    child: Text(_saving ? 'Logging...' : 'Log Extra Activity'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionLabel('Extra Activity History'),
          const SizedBox(height: 8),
          if (logs.isEmpty)
            const Text(
              'No ad-hoc activities logged yet.',
              style: TextStyle(color: FitxColors.textMuted, fontSize: 13),
            )
          else
            ...logs.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FitxCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Extra: ${item.description} → +${FitxFormatters.setsCount(item.bonusSetCredit)} bonus sets to ${item.muscleGroupTag.label}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${FitxFormatters.fullDate(item.date)} · ${item.activityType.label}',
                              style: const TextStyle(
                                color: FitxColors.textMuted,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      MinimalTag(
                        '+${FitxFormatters.setsCount(item.bonusSetCredit)} bonus',
                        color: FitxColors.bonus,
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
