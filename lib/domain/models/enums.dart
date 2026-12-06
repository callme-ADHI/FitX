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
  bodyweightOnly('Bodyweight Only'),
  bodyweightPlusBar('Pull-Up Bar'),
  gym('Gym'),
  home('Home / Bands / DBs'),
  either('Gym / Home');

  const ExerciseEquipment(this.label);
  final String label;

  static ExerciseEquipment fromStorage(String raw) {
    return switch (raw) {
      'bodyweight' || 'bodyweightOnly' || 'bodyweight_only' =>
        ExerciseEquipment.bodyweightOnly,
      'bodyweightPlusBar' || 'bodyweight_plus_bar' =>
        ExerciseEquipment.bodyweightPlusBar,
      'home' => ExerciseEquipment.home,
      'either' => ExerciseEquipment.either,
      _ => ExerciseEquipment.gym,
    };
  }

  bool matchesContext(
    EquipmentContext context, {
    bool hasPullUpBar = true,
  }) {
    return switch (context) {
      EquipmentContext.gym => true,
      EquipmentContext.home => switch (this) {
          ExerciseEquipment.bodyweightOnly => true,
          ExerciseEquipment.bodyweightPlusBar => hasPullUpBar,
          ExerciseEquipment.home => true,
          ExerciseEquipment.either => true,
          ExerciseEquipment.gym => false,
        },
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
  stamina('Stamina & Conditioning', 'Work capacity, endurance & muscular tone'),
  hybrid(
    'Hybrid (Muscle + Stamina + Flex)',
    'Build muscle/V-shape, stamina & flexibility together — slower per-dimension than single-focus',
  );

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

enum BodyweightLadderGroup {
  push('Push Ladder', 20),
  pull('Pull Ladder', 12),
  squat('Squat Ladder', 20),
  core('Core Ladder', 20);

  const BodyweightLadderGroup(this.label, this.repCeiling);
  final String label;
  final int repCeiling;
}

enum CardioIntensityZone {
  low('Low · Zone 2'),
  moderate('Moderate'),
  high('High · Intervals');

  const CardioIntensityZone(this.label);
  final String label;
}

enum CardioActivityType {
  walk('Walking (Brisk)', 3.5, CardioIntensityZone.low),
  jog('Jogging', 7.0, CardioIntensityZone.moderate),
  run('Running (8–10 km/h)', 9.8, CardioIntensityZone.high),
  fastRun('Running (>10 km/h)', 11.5, CardioIntensityZone.high),
  cycling('Cycling (Moderate)', 7.5, CardioIntensityZone.moderate, isLowInterference: true),
  rowing('Rowing', 7.0, CardioIntensityZone.moderate, isLowInterference: true),
  swimming('Swimming', 8.0, CardioIntensityZone.moderate, isLowInterference: true),
  jumpRope('Jump Rope', 11.0, CardioIntensityZone.high),
  bodyweightHIIT('Bodyweight HIIT Circuit', 8.0, CardioIntensityZone.high),
  stairClimb('Stair Climbing', 8.0, CardioIntensityZone.moderate);

  const CardioActivityType(
    this.label,
    this.met,
    this.defaultZone, {
    this.isLowInterference = false,
  });
  final String label;
  final double met;
  final CardioIntensityZone defaultZone;
  final bool isLowInterference;
}

enum FlexibilityTechnique {
  staticPassive(
    'Static Passive (Preferred)',
    'Uses gravity, floor, doorframe, or strap — larger chronic ROM gains',
  ),
  staticActive(
    'Static Active',
    'Hold end-range using opposing muscles',
  ),
  pnf(
    'PNF',
    'Contract-relax passive stretching for high ROM gains',
  ),
  dynamic(
    'Dynamic',
    'Controlled movement warmup (lower chronic ROM gain than static/PNF)',
  );

  const FlexibilityTechnique(this.label, this.description);
  final String label;
  final String description;
}

enum GoalPriorityLevel {
  highest('Highest'),
  high('High'),
  moderate('Moderate'),
  low('Low');

  const GoalPriorityLevel(this.label);
  final String label;
}
