import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/calc/unit_converter.dart';
import '../../domain/models/entities.dart';
import '../../domain/models/enums.dart';
import '../widgets/fitx_components.dart';

/// Screen 1: Onboarding — Body Capture.
class OnboardingBodyScreen extends ConsumerStatefulWidget {
  const OnboardingBodyScreen({super.key, this.isEditMode = false});

  final bool isEditMode;

  @override
  ConsumerState<OnboardingBodyScreen> createState() =>
      _OnboardingBodyScreenState();
}

class _OnboardingBodyScreenState extends ConsumerState<OnboardingBodyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _heightController = TextEditingController(text: '175');
  final _weightController = TextEditingController(text: '75');
  final _ageController = TextEditingController(text: '26');

  Sex _sex = Sex.male;
  ActivityLevel _activityLevel = ActivityLevel.moderate;
  ExperienceLevel _experienceLevel = ExperienceLevel.novice;
  int _trainingDays = 4;
  UnitPreference _unitPreference = UnitPreference.metric;
  EquipmentContext _equipmentContext = EquipmentContext.gym;
  bool _hasPullUpBar = true;
  bool _initializedFromExisting = false;
  bool _formBuiltOnce = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _loadExistingIfPresent(UserProfile? existing) {
    if (_initializedFromExisting || existing == null) return;
    _initializedFromExisting = true;
    void applyState() {
      _nameController.text = existing.name ?? '';
      _unitPreference = existing.unitPreference;
      _heightController.text = UnitConverter.toDisplayLength(
        existing.heightCm,
        _unitPreference,
      ).toStringAsFixed(1);
      _weightController.text = UnitConverter.toDisplayWeight(
        existing.weightKg,
        _unitPreference,
      ).toStringAsFixed(1);
      _ageController.text = existing.age.toString();
      _sex = existing.sex;
      _activityLevel = existing.activityLevel;
      _experienceLevel = existing.experienceLevel;
      _trainingDays = existing.trainingDaysPerWeek;
      _equipmentContext = existing.equipmentContext;
      _hasPullUpBar = existing.hasPullUpBar;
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

  void _toggleUnits(UnitPreference nextUnit) {
    if (nextUnit == _unitPreference) return;
    final currentH = double.tryParse(_heightController.text);
    final currentW = double.tryParse(_weightController.text);

    if (currentH != null) {
      final cm = UnitConverter.fromInputLength(currentH, _unitPreference);
      _heightController.text =
          UnitConverter.toDisplayLength(cm, nextUnit).toStringAsFixed(1);
    }
    if (currentW != null) {
      final kg = UnitConverter.fromInputWeight(currentW, _unitPreference);
      _weightController.text =
          UnitConverter.toDisplayWeight(kg, nextUnit).toStringAsFixed(1);
    }
    setState(() => _unitPreference = nextUnit);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    try {
      final existing = ref.read(profileStreamProvider).valueOrNull;
      final rawHeight = double.parse(_heightController.text.trim());
      final rawWeight = double.parse(_weightController.text.trim());
      final age = int.parse(_ageController.text.trim());

      final heightCm =
          UnitConverter.fromInputLength(rawHeight, _unitPreference);
      final weightKg =
          UnitConverter.fromInputWeight(rawWeight, _unitPreference);

      final nameText = _nameController.text.trim();
      final profile = UserProfile(
        id: existing?.id ?? 'local_user',
        name: nameText.isEmpty ? null : nameText,
        heightCm: heightCm,
        weightKg: weightKg,
        age: age,
        sex: _sex,
        activityLevel: _activityLevel,
        experienceLevel: _experienceLevel,
        trainingDaysPerWeek: _trainingDays,
        equipmentContext: _equipmentContext,
        unitPreference: _unitPreference,
        startDate: existing?.startDate ?? DateTime.now(),
        hasPullUpBar: _hasPullUpBar,
        notificationsEnabled: existing?.notificationsEnabled ?? true,
        navStyle: existing?.navStyle ?? NavStyle.standard,
        radialHapticsEnabled: existing?.radialHapticsEnabled ?? true,
        radialSoundEnabled: existing?.radialSoundEnabled ?? true,
      );

      await ref.read(repositoryProvider).saveBodyProfile(profile);
      if (!mounted) return;
      if (widget.isEditMode) {
        context.pop();
      } else {
        context.go('/onboarding/goal');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileStreamProvider);
    if (profileAsync.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    _loadExistingIfPresent(profileAsync.valueOrNull);
    _formBuiltOnce = true;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditMode ? 'Edit Body Stats' : 'FitX · Setup'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              const Text(
                'Body Baseline',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.6,
                  color: FitxColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Fully offline. Every target derives directly from your anthropometric baseline using cited formulas.',
                style: TextStyle(color: FitxColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 20),

              // Unit preference toggle
              const SectionLabel('Units'),
              const SizedBox(height: 8),
              Row(
                children: UnitPreference.values.map((u) {
                  final selected = u == _unitPreference;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: u == UnitPreference.metric ? 8 : 0,
                      ),
                      child: FitxCard(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        borderColor:
                            selected ? FitxColors.accent : FitxColors.border,
                        onTap: () => _toggleUnits(u),
                        child: Center(
                          child: Text(
                            u.label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w400,
                              color: selected
                                  ? FitxColors.textPrimary
                                  : FitxColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              const SectionLabel('Measurements & Demographics'),
              const SizedBox(height: 10),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name (optional)',
                  hintText: 'Local profile label',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _heightController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText:
                            'Height (${UnitConverter.lengthUnitLabel(_unitPreference)})',
                      ),
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        if (n == null || n <= 0) return 'Invalid height';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText:
                            'Weight (${UnitConverter.weightUnitLabel(_unitPreference)})',
                      ),
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        if (n == null || n <= 0) return 'Invalid weight';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Age'),
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        if (n == null || n < 13 || n > 100) {
                          return '13–100';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<Sex>(
                      initialValue: _sex,
                      decoration: const InputDecoration(labelText: 'Sex'),
                      dropdownColor: FitxColors.surfaceElevated,
                      items: Sex.values
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _sex = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const SectionLabel('Activity Level (TDEE Multiplier)'),
              const SizedBox(height: 8),
              ...ActivityLevel.values.map((level) {
                final selected = level == _activityLevel;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FitxCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    borderColor:
                        selected ? FitxColors.accent : FitxColors.border,
                    onTap: () => setState(() => _activityLevel = level),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                level.label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                level.description,
                                style: const TextStyle(
                                  color: FitxColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        MinimalTag('${level.tdeeMultiplier}×'),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),

              const SectionLabel('Training Experience'),
              const SizedBox(height: 8),
              ...ExperienceLevel.values.map((exp) {
                final selected = exp == _experienceLevel;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FitxCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    borderColor:
                        selected ? FitxColors.accent : FitxColors.border,
                    onTap: () => setState(() => _experienceLevel = exp),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              exp.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              exp.subtitle,
                              style: const TextStyle(
                                color: FitxColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        Icon(
                          selected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 18,
                          color: selected
                              ? FitxColors.accent
                              : FitxColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),

              SectionLabel('Training Days / Week: $_trainingDays'),
              Slider(
                value: _trainingDays.toDouble(),
                min: 2,
                max: 7,
                divisions: 5,
                label: '$_trainingDays days',
                onChanged: (v) => setState(() => _trainingDays = v.round()),
              ),
              const SizedBox(height: 12),

              const SectionLabel('Default Session Equipment'),
              const SizedBox(height: 8),
              Row(
                children: EquipmentContext.values.map((ctx) {
                  final selected = ctx == _equipmentContext;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: ctx == EquipmentContext.gym ? 8 : 0,
                      ),
                      child: FitxCard(
                        padding: const EdgeInsets.all(12),
                        borderColor:
                            selected ? FitxColors.accent : FitxColors.border,
                        onTap: () => setState(() => _equipmentContext = ctx),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ctx.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              ctx.subtitle,
                              style: const TextStyle(
                                color: FitxColors.textSecondary,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (_equipmentContext == EquipmentContext.home) ...[
                const SizedBox(height: 12),
                FitxCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Do you have access to a pull-up bar?',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      _hasPullUpBar
                          ? 'Includes pull-ups, chin-ups & hanging bar progressions'
                          : 'Uses inverted table rows, band rows & superman/floor options for Back',
                      style: const TextStyle(
                        color: FitxColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                    value: _hasPullUpBar,
                    onChanged: (v) => setState(() => _hasPullUpBar = v),
                  ),
                ),
              ],
              const SizedBox(height: 24),

              FilledButton(
                onPressed: _saving ? null : _submit,
                child: Text(
                  _saving
                      ? 'Saving...'
                      : (widget.isEditMode
                          ? 'Save & Recalculate'
                          : 'Continue to Goal Selection'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
