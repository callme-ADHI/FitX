// Domain enumerations for FitX.
// Every enum value aligns with the FitX build specification.

enum Sex {
  male('Male'),
  female('Female');

  const Sex(this.label);
  final String label;
}

enum ActivityLevel {
  sedentary('Sedentary', 'Desk work, minimal daily movement', 1.20),
  light('Lightly Active', 'Light walking or 1–2 casual days', 1.375),
  moderate('Moderately Active', 'Regular movement or 3–4 active days', 1.55),
  very('Very Active', 'Physical job or intense training most days', 1.725),
  extra('Extra Active', 'Heavy physical labor plus daily training', 1.90);

  const ActivityLevel(this.label, this.description, this.tdeeMultiplier);
  final String label;
  final String description;
  final double tdeeMultiplier;
}

enum ExperienceLevel {
  novice('Novice', '0–1 year consistent lifting'),
  intermediate('Intermediate', '1–3 years consistent lifting'),
  advanced('Advanced', '3+ years consistent lifting');

  const ExperienceLevel(this.label, this.subtitle);
  final String label;
  final String subtitle;
}

enum EquipmentContext {
  gym('Gym', 'Barbells, cables, machines & dumbbells'),
  home('Home', 'Bodyweight, dumbbells & minimal setup');

  const EquipmentContext(this.label, this.subtitle);
  final String label;
  final String subtitle;
}

enum ExerciseEquipment {
  gym('Gym'),
  home('Home'),
  bodyweight('Bodyweight'),
  either('Gym / Home');

  const ExerciseEquipment(this.label);
  final String label;

  bool matchesContext(EquipmentContext context) {
    return switch (context) {
      EquipmentContext.gym => true,
      EquipmentContext.home =>
        this == ExerciseEquipment.home ||
            this == ExerciseEquipment.bodyweight ||
            this == ExerciseEquipment.either,
    };
  }
}

enum ExerciseDifficulty {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  const ExerciseDifficulty(this.label);
  final String label;
}

enum UnitPreference {
  metric('Metric (kg / cm)'),
  imperial('Imperial (lb / in)');

  const UnitPreference(this.label);
  final String label;
}

enum NavStyle {
  standard('Standard', '6-tab bottom bar (default)'),
  radial('Radial (Nexus-style)', 'Long-press & drag from bottom edge');

  const NavStyle(this.label, this.description);
  final String label;
  final String description;
}

enum GoalType {
  cut('Fat Loss (Cut)', 'Reduce body fat while preserving lean mass'),
  bulk('Muscle Gain (Bulk)', 'Gradual caloric surplus for lean tissue gain'),
  recomp('Recomposition', 'Lose fat and build muscle simultaneously'),
  maintain('Maintain', 'Hold weight & strength at maintenance'),
  stamina('Stamina & Conditioning', 'Work capacity, endurance & muscular tone');

  const GoalType(this.label, this.subtitle);
  final String label;
  final String subtitle;
}

enum BodyTypePreset {
  vTaper('V-Taper', 'Shoulder & lat emphasis, maintain / slight surplus'),
  lean('Lean / Toned', 'Balanced volume with slight core focus & deficit'),
  bulk('Mass / Bulk', 'High systemic volume across major groups & surplus'),
  athletic('Athletic / Functional', 'Core & posterior emphasis at maintenance'),
  hourglass('Hourglass / Glute Focus', 'Glute & lower emphasis, slight deficit');

  const BodyTypePreset(this.label, this.description);
  final String label;
  final String description;
}

enum TimelinePreference {
  aggressive('Aggressive', 'Upper safe rate bound; tighter adherence required'),
  sustainable('Sustainable', 'Moderate pace for longevity and retention');

  const TimelinePreference(this.label, this.description);
  final String label;
  final String description;
}

enum DietType {
  balanced('Balanced', 'Mixed whole-food protein, carbs & fats'),
  highProtein('High-Protein', 'Extra protein focus with moderate carbs & fats'),
  lowCarb('Low-Carb', 'Non-starchy veg carbs; higher healthy fats'),
  vegetarian('Vegetarian', 'Eggs, dairy, paneer, tofu, legumes & whey'),
  vegan('Vegan', 'Legumes, tofu, tempeh, seitan & plant protein'),
  mediterranean('Mediterranean', 'Fish, legumes, whole grains, olive oil & nuts');

  const DietType(this.label, this.description);
  final String label;
  final String description;
}

enum MuscleGroup {
  chest('Chest', 'Upper'),
  back('Back', 'Upper'),
  shoulders('Shoulders', 'Upper'),
  biceps('Biceps', 'Arms'),
  triceps('Triceps', 'Arms'),
  quads('Quads', 'Lower'),
  hamstrings('Hamstrings', 'Lower'),
  glutes('Glutes', 'Lower'),
  calves('Calves', 'Lower'),
  abs('Abs', 'Core'),
  forearms('Forearms', 'Arms'),
  traps('Traps', 'Upper');

  const MuscleGroup(this.label, this.region);
  final String label;
  final String region;

  bool get isLowerBody =>
      this == MuscleGroup.quads ||
      this == MuscleGroup.hamstrings ||
      this == MuscleGroup.glutes ||
      this == MuscleGroup.calves;
}

enum ExtraActivityType {
  repsOnly('Reps-Only'),
  duration('Duration (min)'),
  distance('Distance (km)');

  const ExtraActivityType(this.label);
  final String label;
}

enum DailyMuscleStatusType {
  trained('Trained'),
  missed('Missed'),
  partial('Partial');

  const DailyMuscleStatusType(this.label);
  final String label;
}

enum PlateauAlertStatus {
  pendingConfirmation('Pending Confirmation'),
  confirmed('Confirmed'),
  dismissed('Dismissed');

  const PlateauAlertStatus(this.label);
  final String label;
}

enum SkipAlertSeverity {
  warning('Warning'),
  escalated('Escalated');

  const SkipAlertSeverity(this.label);
  final String label;
}

enum AffectedMetric {
  calories('Calories'),
  volume('Volume'),
  deload('Deload'),
  target('Target');

  const AffectedMetric(this.label);
  final String label;
}

enum OneRmFormula {
  epley('Epley'),
  brzycki('Brzycki');

  const OneRmFormula(this.label);
  final String label;
}
