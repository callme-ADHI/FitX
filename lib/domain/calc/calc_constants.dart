import '../models/enums.dart';

/// Named constants and lookup tables for FitX's deterministic rules engine.
/// Every number corresponds directly to Section 6 & 7 & the research reference.
class CalcConstants {
  CalcConstants._();

  // Unit conversion factors
  static const double kgToLb = 2.20462262185;
  static const double cmToInches = 0.3937007874;
  static const double kcalPerKgBodyWeight = 7700.0;

  // Strength & 1RM
  /// Validation data shows Epley/Brzycki underestimate deadlift 1RM by 10-12%.
  static const double deadlift1RmCorrectionFactor = 1.10;

  // Weekly resistance volume (Schoenfeld meta-analyses: 10-20 hard sets/wk)
  static const double baseWeeklySetsMidpoint = 14.0;
  static const double minResearchWeeklySets = 10.0;
  static const double maxResearchWeeklySets = 20.0;
  static const double hardCapWeeklySets = 22.0; // Section 7 explicit hard cap
  static const int minWeeklyFrequencyPerMuscle = 2;

  /// Section 7 explicit experience multipliers:
  /// novice = 0.7 | intermediate = 1.0 | advanced = 1.3
  static const Map<ExperienceLevel, double> experienceVolumeMultipliers = {
    ExperienceLevel.novice: 0.7,
    ExperienceLevel.intermediate: 1.0,
    ExperienceLevel.advanced: 1.3,
  };

  /// Section 6 explicit body-type preset multiplier table.
  /// Final weekly targets are clamped <= 22 sets/week.
  static const Map<BodyTypePreset, Map<MuscleGroup, double>>
      bodyTypeVolumeMultipliers = {
    BodyTypePreset.vTaper: {
      MuscleGroup.shoulders: 1.3,
      MuscleGroup.back: 1.3,
      MuscleGroup.traps: 1.3,
      MuscleGroup.chest: 1.0,
      MuscleGroup.biceps: 1.0,
      MuscleGroup.triceps: 1.0,
      MuscleGroup.forearms: 1.0,
      MuscleGroup.abs: 1.0,
      MuscleGroup.glutes: 1.0,
      MuscleGroup.quads: 0.85,
      MuscleGroup.hamstrings: 0.85,
      MuscleGroup.calves: 0.85,
    },
    BodyTypePreset.lean: {
      MuscleGroup.shoulders: 1.0,
      MuscleGroup.back: 1.0,
      MuscleGroup.traps: 1.0,
      MuscleGroup.chest: 1.0,
      MuscleGroup.biceps: 1.0,
      MuscleGroup.triceps: 1.0,
      MuscleGroup.forearms: 1.0,
      MuscleGroup.abs: 1.1,
      MuscleGroup.glutes: 1.0,
      MuscleGroup.quads: 1.0,
      MuscleGroup.hamstrings: 1.0,
      MuscleGroup.calves: 1.0,
    },
    BodyTypePreset.bulk: {
      MuscleGroup.shoulders: 1.2,
      MuscleGroup.back: 1.2,
      MuscleGroup.traps: 1.2,
      MuscleGroup.chest: 1.2,
      MuscleGroup.biceps: 1.1,
      MuscleGroup.triceps: 1.1,
      MuscleGroup.forearms: 1.1,
      MuscleGroup.abs: 1.0,
      MuscleGroup.glutes: 1.1,
      MuscleGroup.quads: 1.2,
      MuscleGroup.hamstrings: 1.2,
      MuscleGroup.calves: 1.2,
    },
    BodyTypePreset.athletic: {
      MuscleGroup.shoulders: 1.0,
      MuscleGroup.back: 1.0,
      MuscleGroup.traps: 1.0,
      MuscleGroup.chest: 1.0,
      MuscleGroup.biceps: 0.9,
      MuscleGroup.triceps: 0.9,
      MuscleGroup.forearms: 0.9,
      MuscleGroup.abs: 1.3,
      MuscleGroup.glutes: 1.1,
      MuscleGroup.quads: 1.1,
      MuscleGroup.hamstrings: 1.1,
      MuscleGroup.calves: 1.1,
    },
    BodyTypePreset.hourglass: {
      MuscleGroup.shoulders: 0.9,
      MuscleGroup.back: 0.9,
      MuscleGroup.traps: 0.9,
      MuscleGroup.chest: 0.85,
      MuscleGroup.biceps: 0.85,
      MuscleGroup.triceps: 0.85,
      MuscleGroup.forearms: 0.85,
      MuscleGroup.abs: 1.1,
      MuscleGroup.glutes: 1.3,
      MuscleGroup.quads: 1.1,
      MuscleGroup.hamstrings: 1.1,
      MuscleGroup.calves: 1.1,
    },
  };

  // Secondary muscle credit fraction for compound lifts
  static const double secondaryMuscleSetCredit = 0.5;

  // Extra activity bonus credit constants (Section 7: floor(reps / 15..20))
  static const int repsPerBonusSet = 18;
  static const double durationMinutesPerBonusSet = 15.0;
  static const double distanceKmPerBonusSet = 2.0;

  // Adaptive scheduler & skip alert rules (Section 5)
  static const int defaultRecoveryHours = 48;
  static const int skipWarningThreshold7Days = 3;
  static const double skipEscalatedRateThreshold14Days = 0.50;
  static const int consistencyWindowDays = 30;

  // Fat loss, nutrition & recomp bounds (Section 7)
  static const double leanMaleBfThresholdPercent = 15.0;
  static const double leanFemaleBfThresholdPercent = 20.0;
  static const double conservativeLipolyticCapKcalPerLbFat = 23.5; // 22-25 range
  static const double minFatGramsPerKgFloor = 0.5; // Hormonal health minimum
  static const double recompMaleFitnessBfThreshold = 12.0;
  static const double recompFemaleFitnessBfThreshold = 24.0;
  static const double recompMinProteinGPerKg = 2.0;

  // Feedback loop (Section 8 & 9)
  static const double feedbackDeadbandRatio = 0.20;
  static const double feedbackCalorieStepLow = 125.0; // within 100-150 kcal/day
  static const double feedbackCalorieStepProtectMuscle = 150.0; // 100-150 kcal/day
  static const double maintainWeeklyDriftToleranceKg = 0.20;
  static const int plateauSessionStagnationThreshold = 2;
  static const int plateauWeekStagnationThreshold = 3;
  static const double overtrainingDropPercentThreshold = 0.10;

  // Bodyweight Progression Ladders (Section 3)
  static const int ladderConsecutiveSessionsRequired = 2;
  static const int ladderPushCoreSquatRepCeiling = 20;
  static const int ladderPullRepCeiling = 12;

  // Cardio & Conditioning guardrails (Section 7)
  static const double acwrSweetSpotMin = 0.80;
  static const double acwrSweetSpotMax = 1.30;
  static const double acwrDangerThreshold = 1.50;
  static const double singleSessionSpikeThresholdRatio = 0.10; // >10% longer/further
  static const int maintainCardioMinutesConvention = 150;
  static const double staminaResistanceMultiplierOverride = 0.7;
  static const double cutResistanceMultiplierCap = 1.0;
  static const double staminaPolarizedLowShare = 0.80;
  static const double staminaPolarizedHighShare = 0.20;
  static const int cardioPlateauSessionCount = 3;

  // Hybrid Goal & Concurrent Interference rules (Huiberts 2023, Wilson 2012, Sabag, Gao & Yu 2023)
  static const int hybridMaxCardioSessionsPerWeek = 3;
  static const int hybridMinSameSessionGapMinutes = 20;
  static const int hybridMinSeparateDayHours = 6;
  static const int hybridDeloadCadenceWeeks = 5; // 4-6 week tighter deload cadence
  static const int hybridBlockTotalWeeks = 12; // 3 phases x 4 weeks
  static const int hybridRecommendedTrainingDays = 5;

  // Flexibility / Mobility dose-response rules (Afonso et al. 2024/2025, Thomas et al. 2024)
  static const int flexibilityMinSecondsPerSession = 120; // 2 min
  static const int flexibilityMaxSecondsPerSession = 240; // 4 min
  static const int flexibilityDefaultSecondsPerSession = 180; // 3 min
  static const int flexibilityMinSessionsPerWeek = 2;
  static const int flexibilityMinChronicWeeks = 2;
  static const int flexibilityWeeklyCapSeconds = 600; // 10 min/wk/muscle HARD CAP

  // Static food-source guidance per DietType (Section 7 Step 4)
  static const Map<DietType, ({String protein, String carbs, String fats, String notes})>
      dietFoodGuidance = {
    DietType.balanced: (
      protein: 'Chicken breast, eggs, Greek yogurt, lentils, or whey',
      carbs: 'Rice, oats, potatoes, whole fruit, and vegetables',
      fats: 'Olive oil, mixed nuts, avocado, and egg yolks',
      notes: 'Default flexible mix across whole-food sources.',
    ),
    DietType.highProtein: (
      protein: 'Lean poultry, egg whites, fish, cottage cheese, and whey',
      carbs: 'Measured oats, rice, berries, and fibrous vegetables',
      fats: 'Measured nuts, olive oil, and fatty fish',
      notes: 'Prioritizes lean protein density per calorie.',
    ),
    DietType.lowCarb: (
      protein: 'Meat, fish, eggs, tofu/paneer, and unsweetened whey',
      carbs: 'Leafy greens, broccoli, zucchini, and berries',
      fats: 'Olive oil, avocado, nuts, seeds, and natural dairy fat',
      notes: 'Carbs lowered; fat remainder increased to hold calories steady.',
    ),
    DietType.vegetarian: (
      protein: 'Eggs, Greek yogurt, paneer, tofu, lentils, and whey isolate',
      carbs: 'Rice, oats, quinoa, fruit, and mixed vegetables',
      fats: 'Ghee/olive oil, almonds, walnuts, and chia/flax seeds',
      notes: 'Whole-food veg protein pairs well with whey when targets >1.8 g/kg.',
    ),
    DietType.vegan: (
      protein: 'Tofu, tempeh, seitan, lentils, edamame, and pea/soy isolate',
      carbs: 'Oats, rice, chickpeas, potatoes, fruit, and greens',
      fats: 'Walnuts, pumpkin seeds, tahini, avocado, and olive oil',
      notes: 'Use seitan/tempeh + plant protein isolate for >1.8 g/kg targets.',
    ),
    DietType.mediterranean: (
      protein: 'Fatty fish, white fish, poultry, chickpeas, and Greek yogurt',
      carbs: 'Whole grains, beans, seasonal fruit, and vegetables',
      fats: 'Extra-virgin olive oil, almonds, walnuts, and salmon',
      notes: 'Heart-healthy default for maintenance & recomposition.',
    ),
  };

  // Community strength standards (bodyweight multiples; non-scientific reference)
  static const Map<String, Map<Sex, List<double>>> communityStrengthMultiples = {
    'squat': {
      Sex.male: [0.75, 1.25, 1.75, 2.25, 2.75],
      Sex.female: [0.50, 0.75, 1.25, 1.75, 2.25],
    },
    'bench': {
      Sex.male: [0.50, 1.00, 1.25, 1.50, 2.00],
      Sex.female: [0.30, 0.50, 0.75, 1.10, 1.45],
    },
    'deadlift': {
      Sex.male: [1.00, 1.50, 2.00, 2.50, 3.25],
      Sex.female: [0.75, 1.00, 1.50, 2.00, 2.50],
    },
    'ohp': {
      Sex.male: [0.35, 0.55, 0.80, 1.05, 1.35],
      Sex.female: [0.20, 0.35, 0.50, 0.70, 0.95],
    },
    'row': {
      Sex.male: [0.50, 0.75, 1.00, 1.50, 1.75],
      Sex.female: [0.30, 0.45, 0.70, 0.95, 1.25],
    },
  };
}
