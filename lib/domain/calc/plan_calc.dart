import 'dart:math' as math;

import '../models/entities.dart';
import '../models/enums.dart';
import 'adaptive_scheduler.dart';
import 'body_metrics_calc.dart';
import 'bodyweight_ladder.dart';
import 'calc_constants.dart';
import 'cardio_calc.dart';
import 'strength_calc.dart';
import 'volume_calc.dart';

class RecompEligibilityResult {
  const RecompEligibilityResult({
    required this.isEligible,
    required this.reason,
  });

  final bool isEligible;
  final String reason;
}

class DietBreakWindow {
  const DietBreakWindow({
    required this.startWeek,
    required this.durationWeeks,
  });

  final int startWeek;
  final int durationWeeks;
}

class NutritionFoodGuidance {
  const NutritionFoodGuidance({
    required this.proteinExamples,
    required this.carbExamples,
    required this.fatExamples,
    required this.dietNote,
    this.supplementFlag,
  });

  final String proteinExamples;
  final String carbExamples;
  final String fatExamples;
  final String dietNote;
  final String? supplementFlag;
}

class PlannedSessionExercise {
  const PlannedSessionExercise({
    required this.exercise,
    required this.targetSets,
    required this.targetRepsLabel,
    required this.targetWeightKg,
    required this.progressionReason,
    this.ladderStatus,
  });

  final Exercise exercise;
  final int targetSets;
  final String targetRepsLabel;
  final double? targetWeightKg;
  final String progressionReason;
  final BodyweightLadderStatus? ladderStatus;
}

class ComputedPlan {
  const ComputedPlan({
    required this.bmrResult,
    required this.tdee,
    required this.effectiveActivityMultiplier,
    required this.targetDailyCalories,
    required this.dailyCalorieDelta,
    required this.weeklyWeightChangeKg,
    required this.nutritionTarget,
    required this.proteinPerKg,
    required this.foodGuidance,
    required this.recompEligibility,
    required this.projectedWeeks,
    required this.resolvedTargetWeightKg,
    required this.dietBreaks,
    required this.checkpoints,
    required this.weeklyVolumeTargets,
    required this.conditioningProfile,
    required this.explanationLines,
  });

  final BmrResult bmrResult;
  final double tdee;
  final double effectiveActivityMultiplier;
  final double targetDailyCalories;
  final double dailyCalorieDelta;
  final double weeklyWeightChangeKg;
  final NutritionTarget nutritionTarget;
  final double proteinPerKg;
  final NutritionFoodGuidance foodGuidance;
  final RecompEligibilityResult recompEligibility;
  final int projectedWeeks;
  final double resolvedTargetWeightKg;
  final List<DietBreakWindow> dietBreaks;
  final List<PlanCheckpoint> checkpoints;
  final List<WeeklyVolumeTarget> weeklyVolumeTargets;
  final GoalConditioningProfile conditioningProfile;
  final List<String> explanationLines;

  double get proteinGrams => nutritionTarget.proteinGrams;
  double get carbGrams => nutritionTarget.carbGrams;
  double get fatGrams => nutritionTarget.fatGrams;
}

/// Shared deterministic planner used by Onboarding, Goal Selection,
/// Workout Plan, Settings recalculation, and the What-If Simulator.
class PlanCalc {
  PlanCalc._();

  /// Section 7 recomposition eligibility gate.
  /// fitnessThreshold(male) = 12%, fitnessThreshold(female) = 24%.
  static RecompEligibilityResult evaluateRecompEligibility({
    required ExperienceLevel experienceLevel,
    required Sex sex,
    required double? bodyFatPercent,
    required double dailyProteinPerKg,
  }) {
    if (experienceLevel == ExperienceLevel.novice) {
      return const RecompEligibilityResult(
        isEligible: true,
        reason:
            'Eligible: novice training age supports simultaneous fat loss and lean tissue gain.',
      );
    }

    final threshold = sex == Sex.male
        ? CalcConstants.recompMaleFitnessBfThreshold
        : CalcConstants.recompFemaleFitnessBfThreshold;

    if (bodyFatPercent == null) {
      return RecompEligibilityResult(
        isEligible: false,
        reason:
            'Log tape measurements so BF% can be verified against >${threshold.toStringAsFixed(0)}% threshold (plus ≥2.0 g/kg protein).',
      );
    }

    if (bodyFatPercent > threshold &&
        dailyProteinPerKg >= CalcConstants.recompMinProteinGPerKg) {
      return RecompEligibilityResult(
        isEligible: true,
        reason:
            'Eligible: BF% (${bodyFatPercent.toStringAsFixed(1)}%) exceeds ${threshold.toStringAsFixed(0)}% fitness threshold with ${dailyProteinPerKg.toStringAsFixed(1)} g/kg protein.',
      );
    }

    return RecompEligibilityResult(
      isEligible: false,
      reason:
          'Not eligible for aggressive recomp: requires novice status OR BF% > ${threshold.toStringAsFixed(0)}% with protein ≥ 2.0 g/kg/day.',
    );
  }

  /// Step 1: Protein target (g/kg/day) fixed first by goal & diet type.
  static double targetProteinPerKg({
    required GoalType goalType,
    required TimelinePreference timelinePreference,
    DietType dietType = DietType.balanced,
  }) {
    var base = switch (goalType) {
      GoalType.recomp => 2.4,
      GoalType.cut =>
        timelinePreference == TimelinePreference.aggressive ? 2.4 : 2.0,
      GoalType.bulk => 2.0, // inside 1.6-2.2 g/kg/day hypertrophy range
      GoalType.hybrid => 2.0, // 1.6-2.2 g/kg concurrent recovery + hypertrophy
      GoalType.maintain => 1.6, // inside 1.2-1.7 g/kg/day general active range
      GoalType.stamina => 1.5, // inside 1.2-1.7 g/kg/day general active range
    };
    if (dietType == DietType.highProtein && base < 2.0) {
      base = 2.0;
    }
    return base;
  }

  /// Step 2: Carb target (g/kg/day) by training volume & diet type.
  static double targetCarbPerKg({
    required GoalType goalType,
    required TimelinePreference timelinePreference,
    required int trainingDaysPerWeek,
    required DietType dietType,
  }) {
    if (dietType == DietType.lowCarb) {
      return 1.25; // Low-carb shifts remainder to healthy fats
    }
    if (trainingDaysPerWeek >= 5 || goalType == GoalType.stamina) {
      return 6.0; // 6-10 g/kg/day high-volume range
    }
    if (goalType == GoalType.hybrid) {
      return 4.5; // Fuels concurrent resistance + endurance within moderate-high load
    }
    if (goalType == GoalType.cut &&
        timelinePreference == TimelinePreference.aggressive) {
      return 2.5; // 2-3 g/kg/day cutting hard
    }
    if (trainingDaysPerWeek >= 3) {
      return 4.0; // 3-5 g/kg/day moderate volume
    }
    return 2.5; // 2-3 g/kg/day low volume
  }

  /// Computes full NutritionTarget (calories + P/C/F grams + 4-meal split)
  /// enforcing the 0.5 g/kg fat floor (reducing carbs instead of fat if hit).
  static ({
    NutritionTarget target,
    double proteinPerKg,
    NutritionFoodGuidance guidance,
  }) computeNutritionTarget({
    required UserProfile profile,
    required Goal goal,
    required double totalCalories,
    int? overrideTrainingDaysPerWeek,
    DateTime? date,
  }) {
    final effectiveDays =
        (overrideTrainingDaysPerWeek ?? profile.trainingDaysPerWeek).clamp(1, 7);
    final proteinPerKg = targetProteinPerKg(
      goalType: goal.goalType,
      timelinePreference: goal.timelinePreference,
      dietType: goal.dietType,
    );
    final desiredCarbPerKg = targetCarbPerKg(
      goalType: goal.goalType,
      timelinePreference: goal.timelinePreference,
      trainingDaysPerWeek: effectiveDays,
      dietType: goal.dietType,
    );

    final proteinGrams = profile.weightKg * proteinPerKg;
    final proteinKcal = proteinGrams * 4.0;

    final desiredCarbGrams = profile.weightKg * desiredCarbPerKg;
    final desiredCarbKcal = desiredCarbGrams * 4.0;

    // Step 3: Fat = flexible remainder with 0.5 g/kg floor.
    // If remainder < floor, reduce carbs instead of fat.
    final fatFloorGrams =
        profile.weightKg * CalcConstants.minFatGramsPerKgFloor;
    final fatFloorKcal = fatFloorGrams * 9.0;

    final remainingAfterProtein = math.max(0.0, totalCalories - proteinKcal);
    double carbKcal;
    double fatKcal;

    if (remainingAfterProtein - desiredCarbKcal >= fatFloorKcal) {
      carbKcal = desiredCarbKcal;
      fatKcal = remainingAfterProtein - carbKcal;
    } else {
      fatKcal = math.min(fatFloorKcal, remainingAfterProtein);
      carbKcal = math.max(0.0, remainingAfterProtein - fatKcal);
    }

    final carbGrams = carbKcal / 4.0;
    final fatGrams = fatKcal / 9.0;

    // Deterministic 4-meal split summing exactly to daily totals
    const splits = [
      (name: 'Breakfast', p: 0.25, c: 0.25, f: 0.25),
      (name: 'Lunch', p: 0.30, c: 0.35, f: 0.30),
      (name: 'Dinner', p: 0.30, c: 0.30, f: 0.30),
      (name: 'Snack', p: 0.15, c: 0.10, f: 0.15),
    ];

    final mealSplit = splits.map((s) {
      final p = proteinGrams * s.p;
      final c = carbGrams * s.c;
      final f = fatGrams * s.f;
      return MealMacroSplit(
        mealName: s.name,
        caloriesKcal: p * 4.0 + c * 4.0 + f * 9.0,
        proteinGrams: p,
        carbGrams: c,
        fatGrams: f,
      );
    }).toList();

    final baseGuidance = CalcConstants.dietFoodGuidance[goal.dietType]!;
    String? supplementFlag;
    if ((goal.dietType == DietType.vegetarian ||
            goal.dietType == DietType.vegan) &&
        proteinPerKg >= 1.8) {
      supplementFlag =
          'Hitting ${proteinGrams.round()}g/day (${proteinPerKg.toStringAsFixed(1)} g/kg) on whole-food ${goal.dietType.label.toLowerCase()} meals alone is tough — consider adding 1–2 scoops of ${goal.dietType == DietType.vegan ? 'plant protein' : 'whey/plant protein'} powder.';
    }

    final now = date ?? DateTime.now();
    final target = NutritionTarget(
      id: 'nut_${goal.userId}_${now.year}-${now.month}-${now.day}',
      userId: goal.userId,
      date: now,
      caloriesKcal: totalCalories,
      proteinGrams: proteinGrams,
      carbGrams: carbGrams,
      fatGrams: fatGrams,
      dietType: goal.dietType,
      mealSplit: mealSplit,
    );

    return (
      target: target,
      proteinPerKg: proteinPerKg,
      guidance: NutritionFoodGuidance(
        proteinExamples: _formatPortionExample(
          grams: proteinGrams,
          macroLabel: 'protein',
          dietType: goal.dietType,
        ),
        carbExamples: '${carbGrams.round()}g carbs ≈ ${baseGuidance.carbs}',
        fatExamples: '${fatGrams.round()}g fat ≈ ${baseGuidance.fats}',
        dietNote: baseGuidance.notes,
        supplementFlag: supplementFlag,
      ),
    );
  }

  static String _formatPortionExample({
    required double grams,
    required String macroLabel,
    required DietType dietType,
  }) {
    final g = grams.round();
    return switch (dietType) {
      DietType.vegan =>
        '${g}g $macroLabel ≈ ${(g / 30).clamp(1, 5).round()} servings tofu/tempeh/seitan + lentils + ${(g >= 140 ? '2' : '1')} scoop plant isolate',
      DietType.vegetarian =>
        '${g}g $macroLabel ≈ 200g paneer/tofu + 3 eggs + Greek yogurt + ${(g >= 140 ? '2' : '1')} scoop whey',
      DietType.mediterranean =>
        '${g}g $macroLabel ≈ fish/poultry + chickpeas + Greek yogurt',
      DietType.lowCarb =>
        '${g}g $macroLabel ≈ meat/fish + 4 eggs + whey (low-carb focus)',
      DietType.highProtein =>
        '${g}g $macroLabel ≈ 2 lean poultry/fish portions + egg whites + 1–2 scoops whey',
      DietType.balanced =>
        '${g}g $macroLabel ≈ 2 chicken breasts / lean portions + 3–4 eggs + 1 scoop whey',
    };
  }

  /// Computes target weight from target BF% if user specified targetBFPercent
  /// and we know currentBFPercent: LBM = W*(1-BF), TargetW = LBM/(1-TargetBF).
  static double resolveTargetWeightKg({
    required UserProfile profile,
    required Goal goal,
    required double? currentBodyFatPercent,
  }) {
    if (goal.targetWeightKg != null && goal.targetWeightKg! > 0) {
      return goal.targetWeightKg!;
    }
    if (goal.targetBFPercent != null &&
        currentBodyFatPercent != null &&
        goal.targetBFPercent! > 3.0 &&
        goal.targetBFPercent! < 60.0) {
      final lbm = BodyMetricsCalc.calculateLeanBodyMassKg(
        weightKg: profile.weightKg,
        bodyFatPercent: currentBodyFatPercent,
      );
      return lbm / (1.0 - goal.targetBFPercent! / 100.0);
    }

    return switch (goal.goalType) {
      GoalType.cut => (profile.weightKg * 0.92).clamp(35.0, profile.weightKg),
      GoalType.bulk => profile.weightKg * 1.06,
      GoalType.recomp ||
      GoalType.maintain ||
      GoalType.stamina ||
      GoalType.hybrid =>
        profile.weightKg,
    };
  }

  /// Computes complete deterministic plan (energy, macros, mealSplit, volume,
  /// timeline, and checkpoints). Supports What-If overrides using the exact same rules.
  static ComputedPlan computePlan({
    required UserProfile profile,
    required Goal goal,
    double? measuredBodyFatPercent,
    int? overrideTrainingDaysPerWeek,
    double? overrideDailyCalories,
    double? currentKeyLiftKg,
  }) {
    final effectiveDays =
        (overrideTrainingDaysPerWeek ?? profile.trainingDaysPerWeek).clamp(1, 7);
    final explanations = <String>[];

    // 1. BMR (Mifflin-St Jeor default, Katch-McArdle ONLY if tape BF% exists)
    final bmrResult = BodyMetricsCalc.calculateBmr(
      weightKg: profile.weightKg,
      heightCm: profile.heightCm,
      age: profile.age,
      sex: profile.sex,
      measuredBodyFatPercent: measuredBodyFatPercent,
    );
    explanations.add(bmrResult.reason);

    // 2. TDEE (+35 kcal/day delta per training day offset in What-If)
    final baseTdee = BodyMetricsCalc.calculateTdee(
      bmr: bmrResult.bmr,
      activityLevel: profile.activityLevel,
    );
    final trainingDayDelta = effectiveDays - profile.trainingDaysPerWeek;
    final tdee = (baseTdee + trainingDayDelta * 35.0).clamp(1000.0, 6500.0);
    final effectiveMultiplier = tdee / bmrResult.bmr;
    explanations.add(
      'TDEE: ${bmrResult.bmr.round()} × ${profile.activityLevel.tdeeMultiplier}'
      '${trainingDayDelta != 0 ? ' (${trainingDayDelta > 0 ? '+' : ''}${trainingDayDelta * 35} kcal/day for $effectiveDays training days/wk)' : ''}'
      ' = ${tdee.round()} kcal/day.',
    );

    // 3. Recomposition Eligibility
    final previewProteinPerKg = targetProteinPerKg(
      goalType: goal.goalType,
      timelinePreference: goal.timelinePreference,
      dietType: goal.dietType,
    );
    final recompEligibility = evaluateRecompEligibility(
      experienceLevel: profile.experienceLevel,
      sex: profile.sex,
      bodyFatPercent: measuredBodyFatPercent,
      dailyProteinPerKg: previewProteinPerKg,
    );

    // 4. Calorie Target & Weekly Rate
    final resolvedTargetWeight = resolveTargetWeightKg(
      profile: profile,
      goal: goal,
      currentBodyFatPercent: measuredBodyFatPercent,
    );

    double computedCalories = tdee;
    final dietBreaks = <DietBreakWindow>[];
    double weeklyWeightChangeKg = 0.0;

    if (overrideDailyCalories != null) {
      computedCalories = overrideDailyCalories;
      final dailyDelta = computedCalories - tdee;
      weeklyWeightChangeKg =
          (dailyDelta * 7.0) / CalcConstants.kcalPerKgBodyWeight;
      explanations.add(
        'Simulated intake: ${computedCalories.round()} kcal/day (${dailyDelta >= 0 ? '+' : ''}${dailyDelta.round()} kcal/day vs TDEE → ${weeklyWeightChangeKg >= 0 ? '+' : ''}${weeklyWeightChangeKg.toStringAsFixed(2)} kg/wk).',
      );
    } else {
      switch (goal.goalType) {
        case GoalType.cut:
          final isLean = measuredBodyFatPercent != null &&
              ((profile.sex == Sex.male &&
                      measuredBodyFatPercent <
                          CalcConstants.leanMaleBfThresholdPercent) ||
                  (profile.sex == Sex.female &&
                      measuredBodyFatPercent <
                          CalcConstants.leanFemaleBfThresholdPercent));

          double weeklyLossPercent;
          if (isLean) {
            weeklyLossPercent = 0.005;
          } else {
            weeklyLossPercent =
                goal.timelinePreference == TimelinePreference.aggressive
                    ? 0.0095
                    : 0.0065;
          }
          if (goal.bodyTypePreset == BodyTypePreset.lean && !isLean) {
            weeklyLossPercent = math.min(weeklyLossPercent, 0.0075);
          }

          final weeklyLossKg = weeklyLossPercent * profile.weightKg;
          final targetRateDeficit =
              (weeklyLossKg * CalcConstants.kcalPerKgBodyWeight) / 7.0;

          double actualDeficit = targetRateDeficit;
          if (measuredBodyFatPercent != null) {
            final fatMassKg =
                profile.weightKg * (measuredBodyFatPercent / 100.0);
            final fatMassLb = fatMassKg * CalcConstants.kgToLb;
            final lipolyticCap =
                fatMassLb * CalcConstants.conservativeLipolyticCapKcalPerLbFat;
            if (lipolyticCap < actualDeficit) {
              actualDeficit = lipolyticCap;
              explanations.add(
                'Deficit capped by fat-mass lipolytic limit (${lipolyticCap.round()} kcal/day at ${fatMassLb.toStringAsFixed(1)} lb fat mass).',
              );
            }
          } else {
            explanations.add(
              'Rate set to ${(weeklyLossPercent * 100).toStringAsFixed(2)}%/wk (log tape measurements to apply fat-mass lipolytic cap).',
            );
          }

          computedCalories = math.max(1200.0, tdee - actualDeficit);
          final appliedDeficit = tdee - computedCalories;
          weeklyWeightChangeKg =
              -(appliedDeficit * 7.0) / CalcConstants.kcalPerKgBodyWeight;
          explanations.add(
            'Cut deficit: -${appliedDeficit.round()} kcal/day → ${computedCalories.round()} kcal/day (${weeklyWeightChangeKg.toStringAsFixed(2)} kg/wk).',
          );
          break;

        case GoalType.bulk:
          double monthlyRate = switch (profile.experienceLevel) {
            ExperienceLevel.novice =>
              goal.timelinePreference == TimelinePreference.aggressive
                  ? 0.015
                  : 0.010,
            ExperienceLevel.intermediate =>
              goal.timelinePreference == TimelinePreference.aggressive
                  ? 0.009
                  : 0.006,
            ExperienceLevel.advanced =>
              goal.timelinePreference == TimelinePreference.aggressive
                  ? 0.0025
                  : 0.002,
          };
          if (profile.sex == Sex.female) {
            monthlyRate *= 0.5;
          }

          double surplus = switch (profile.experienceLevel) {
            ExperienceLevel.novice =>
              goal.timelinePreference == TimelinePreference.aggressive
                  ? 450.0
                  : 300.0,
            ExperienceLevel.intermediate =>
              goal.timelinePreference == TimelinePreference.aggressive
                  ? 375.0
                  : 275.0,
            ExperienceLevel.advanced =>
              goal.timelinePreference == TimelinePreference.aggressive
                  ? 300.0
                  : 250.0,
          };
          if (goal.bodyTypePreset == BodyTypePreset.bulk) {
            surplus = math.min(500.0, surplus + 50.0);
          }

          computedCalories = tdee + surplus;
          weeklyWeightChangeKg = (profile.weightKg * monthlyRate) / 4.33;
          explanations.add(
            'Bulk surplus: +${surplus.round()} kcal/day → ${computedCalories.round()} kcal/day (natural rate ${(monthlyRate * 100).toStringAsFixed(2)}%/month).',
          );
          break;

        case GoalType.recomp:
          final recompDeficit = recompEligibility.isEligible
              ? (goal.timelinePreference == TimelinePreference.aggressive
                  ? 300.0
                  : 150.0)
              : 100.0;
          computedCalories = math.max(1200.0, tdee - recompDeficit);
          weeklyWeightChangeKg =
              -((tdee - computedCalories) * 7.0) / CalcConstants.kcalPerKgBodyWeight;
          explanations.add(
            'Recomp calories: ${computedCalories.round()} kcal/day (${recompEligibility.reason}).',
          );
          break;

        case GoalType.maintain:
        case GoalType.stamina:
          computedCalories = tdee;
          weeklyWeightChangeKg = 0.0;
          explanations.add(
            '${goal.goalType.label}: set to maintenance (${computedCalories.round()} kcal/day).',
          );
          break;

        case GoalType.hybrid:
          computedCalories = tdee;
          weeklyWeightChangeKg = 0.0;
          explanations.add(
            'Hybrid fueling set to maintenance (${computedCalories.round()} kcal/day) to support simultaneous hypertrophy, V-shape volume & endurance adaptation (customize in Goal/Settings if targeting fat loss or surplus).',
          );
          break;
      }
    }

    // 5. Timeline, Diet Breaks, Proactive Deloads & PlanCheckpoints
    final checkpoints = <PlanCheckpoint>[];
    int projectedWeeks;
    final isHybrid = goal.goalType == GoalType.hybrid;

    final weightDiff = resolvedTargetWeight - profile.weightKg;
    if (weeklyWeightChangeKg.abs() > 0.02 &&
        ((weeklyWeightChangeKg < 0 && weightDiff < -0.1) ||
            (weeklyWeightChangeKg > 0 && weightDiff > 0.1))) {
      final rawActiveWeeks = (weightDiff.abs() / weeklyWeightChangeKg.abs())
          .ceil()
          .clamp(1, 104);

      final isDeficit = weeklyWeightChangeKg < 0;
      final breakInterval =
          goal.timelinePreference == TimelinePreference.aggressive ? 8 : 6;
      final breakDuration = rawActiveWeeks > 16 ? 2 : 1;

      var weekCursor = 0;
      var activeWeeksCompleted = 0;
      var projectedW = profile.weightKg;
      var projectedLift = currentKeyLiftKg;

      checkpoints.add(
        PlanCheckpoint(
          weekNumber: 0,
          projectedWeightKg: projectedW,
          projectedKeyLift: projectedLift,
          phaseLabel: 'Start',
        ),
      );

      while (activeWeeksCompleted < rawActiveWeeks && weekCursor < 110) {
        weekCursor++;
        activeWeeksCompleted++;
        projectedW += weeklyWeightChangeKg;
        if (isDeficit && projectedW < resolvedTargetWeight) {
          projectedW = resolvedTargetWeight;
        } else if (!isDeficit && projectedW > resolvedTargetWeight) {
          projectedW = resolvedTargetWeight;
        }
        if (projectedLift != null) {
          projectedLift = _projectNextWeekLift(
            currentKg: projectedLift,
            experienceLevel: profile.experienceLevel,
            isDeficit: isDeficit,
            trainingDaysPerWeek: effectiveDays,
          );
        }

        final isHybridDeload = isHybrid &&
            weekCursor % CalcConstants.hybridDeloadCadenceWeeks == 0;
        checkpoints.add(
          PlanCheckpoint(
            weekNumber: weekCursor,
            projectedWeightKg: projectedW,
            projectedKeyLift: projectedLift,
            isDeload: isHybridDeload,
            phaseLabel: _checkpointPhaseLabel(
              weekNumber: weekCursor,
              goalType: goal.goalType,
              isDeficit: isDeficit,
              isDeload: isHybridDeload,
            ),
          ),
        );

        if (isDeficit &&
            activeWeeksCompleted < rawActiveWeeks &&
            activeWeeksCompleted % breakInterval == 0) {
          dietBreaks.add(
            DietBreakWindow(
              startWeek: weekCursor + 1,
              durationWeeks: breakDuration,
            ),
          );
          for (var b = 0; b < breakDuration; b++) {
            weekCursor++;
            checkpoints.add(
              PlanCheckpoint(
                weekNumber: weekCursor,
                projectedWeightKg: projectedW,
                projectedKeyLift: projectedLift,
                isMaintenanceBreak: true,
                phaseLabel: 'Maintenance Break',
              ),
            );
          }
        }
      }
      projectedWeeks = weekCursor;
    } else {
      projectedWeeks = CalcConstants.hybridBlockTotalWeeks;
      var projectedW = profile.weightKg;
      var projectedLift = currentKeyLiftKg;
      for (var w = 0; w <= projectedWeeks; w++) {
        if (w > 0) {
          projectedW += weeklyWeightChangeKg;
          if (projectedLift != null) {
            projectedLift = _projectNextWeekLift(
              currentKg: projectedLift,
              experienceLevel: profile.experienceLevel,
              isDeficit: weeklyWeightChangeKg < 0,
              trainingDaysPerWeek: effectiveDays,
            );
          }
        }
        final isHybridDeload =
            isHybrid && w > 0 && w % CalcConstants.hybridDeloadCadenceWeeks == 0;
        checkpoints.add(
          PlanCheckpoint(
            weekNumber: w,
            projectedWeightKg: projectedW,
            projectedKeyLift: projectedLift,
            isDeload: isHybridDeload,
            phaseLabel: w == 0
                ? 'Start'
                : _checkpointPhaseLabel(
                    weekNumber: w,
                    goalType: goal.goalType,
                    isDeficit: weeklyWeightChangeKg < 0,
                    isDeload: isHybridDeload,
                  ),
          ),
        );
      }
    }

    if (isHybrid) {
      explanations.add(
        'Hybrid 12-week phased block (3×4 wk: Base / Intensify / Peak) with tighter proactive deloads every ${CalcConstants.hybridDeloadCadenceWeeks} weeks (4–6 wk consensus) and 5d/2d rest rhythm.',
      );
      explanations.add(
        'Flexibility module required: 2–4 min passive static stretching/muscle post-workout (≥2×/wk, hard cap 10 min/wk/muscle).',
      );
    }

    if (dietBreaks.isNotEmpty) {
      explanations.add(
        'Inserted ${dietBreaks.length} maintenance break(s) every ${goal.timelinePreference == TimelinePreference.aggressive ? 8 : 6} weeks (adherence & metabolic safeguard).',
      );
    }

    // 6. Full Nutrition Target (calories + P/C/F grams + mealSplit + food guidance)
    final nutRes = computeNutritionTarget(
      profile: profile,
      goal: goal,
      totalCalories: computedCalories,
      overrideTrainingDaysPerWeek: effectiveDays,
    );

    explanations.add(
      'Nutrition (${goal.dietType.label}): ${computedCalories.round()} kcal → '
      '${nutRes.target.proteinGrams.round()}g P (${nutRes.proteinPerKg.toStringAsFixed(1)} g/kg) / '
      '${nutRes.target.carbGrams.round()}g C / '
      '${nutRes.target.fatGrams.round()}g F (≥0.5 g/kg hormonal floor).',
    );

    // 7. Weekly Volume Targets + Conditioning Profile (Section 6 & 7)
    final weeklyVolumeTargets = VolumeCalc.computeWeeklyVolumeTargets(
      experienceLevel: profile.experienceLevel,
      bodyTypePreset: goal.bodyTypePreset,
      goalType: goal.goalType,
    );
    final conditioningProfile =
        CardioCalc.conditioningProfileForGoal(goal.goalType);
    explanations.add(
      'Conditioning (${conditioningProfile.cardioPriority.label} priority · ${conditioningProfile.frequencyRangeLabel}): ${conditioningProfile.guidanceNote}',
    );

    return ComputedPlan(
      bmrResult: bmrResult,
      tdee: tdee,
      effectiveActivityMultiplier: effectiveMultiplier,
      targetDailyCalories: computedCalories,
      dailyCalorieDelta: computedCalories - tdee,
      weeklyWeightChangeKg: weeklyWeightChangeKg,
      nutritionTarget: nutRes.target,
      proteinPerKg: nutRes.proteinPerKg,
      foodGuidance: nutRes.guidance,
      recompEligibility: recompEligibility,
      projectedWeeks: projectedWeeks,
      resolvedTargetWeightKg: resolvedTargetWeight,
      dietBreaks: dietBreaks,
      checkpoints: checkpoints,
      weeklyVolumeTargets: weeklyVolumeTargets,
      conditioningProfile: conditioningProfile,
      explanationLines: explanations,
    );
  }

  /// Builds concrete exercise prescriptions (exercises, sets x reps, progressed
  /// target weight & Bodyweight Ladder tier upgrades) for the next session.
  static List<PlannedSessionExercise> buildSuggestedSessionExercises({
    required NextSessionRecommendation recommendation,
    required List<Exercise> catalog,
    required EquipmentContext equipmentContext,
    required ExperienceLevel experienceLevel,
    required List<SessionLog> sessionHistory,
    bool hasPullUpBar = true,
  }) {
    final planned = <PlannedSessionExercise>[];
    final pickedIds = <String>{};
    final ascSessions = [...sessionHistory]
      ..sort((a, b) => a.date.compareTo(b.date));

    for (final item in recommendation.suggestedMuscles) {
      final group = item.ledger.muscleGroup;
      final totalSets =
          recommendation.recommendedSetsPerMuscle[group] ?? 3;

      // Filter primary matches matching equipment context & pull-up bar access
      final candidates = catalog
          .where(
            (e) =>
                e.primaryMuscle == group &&
                e.equipmentNeeded.matchesContext(
                  equipmentContext,
                  hasPullUpBar: hasPullUpBar,
                ) &&
                !pickedIds.contains(e.id),
          )
          .toList()
        ..sort((a, b) {
          // Prefer previously logged exercises, then compounds, then name
          final aLogged = _lastLoggedExercise(a.id, ascSessions) != null ? 0 : 1;
          final bLogged = _lastLoggedExercise(b.id, ascSessions) != null ? 0 : 1;
          if (aLogged != bLogged) return aLogged.compareTo(bLogged);
          final aComp = a.isCompound ? 0 : 1;
          final bComp = b.isCompound ? 0 : 1;
          if (aComp != bComp) return aComp.compareTo(bComp);
          return a.name.compareTo(b.name);
        });

      if (candidates.isEmpty) continue;
      final desiredCount = totalSets >= 5 && candidates.length >= 2 ? 2 : 1;

      for (var i = 0; i < desiredCount; i++) {
        var ex = candidates[i];
        var ladderStatus = BodyweightLadderCalc.evaluateProgression(
          exercise: ex,
          sessionHistory: ascSessions,
          equipmentContext: equipmentContext,
          hasPullUpBar: hasPullUpBar,
        );
        if (ladderStatus != null &&
            ladderStatus.readyToAdvance &&
            ladderStatus.nextExercise != null &&
            !pickedIds.contains(ladderStatus.nextExercise!.id)) {
          ex = ladderStatus.nextExercise!;
          ladderStatus = BodyweightLadderCalc.evaluateProgression(
            exercise: ex,
            sessionHistory: ascSessions,
            equipmentContext: equipmentContext,
            hasPullUpBar: hasPullUpBar,
          );
        }

        pickedIds.add(ex.id);
        final setsForEx = desiredCount == 1
            ? totalSets
            : (i == 0 ? (totalSets / 2).ceil() : (totalSets / 2).floor());

        final lastEntry = _lastLoggedExercise(ex.id, ascSessions);
        double? targetWeightKg;
        String repsLabel = ex.isCompound ? '6–10' : '10–14';
        String progReason;

        if (ex.equipmentNeeded == ExerciseEquipment.bodyweightOnly ||
            ex.equipmentNeeded == ExerciseEquipment.bodyweightPlusBar) {
          repsLabel = ladderStatus != null
              ? '10–${ladderStatus.repCeiling}'
              : '10–15';
          progReason = ladderStatus?.reason ??
              'Bodyweight rep progression — aim near technical failure.';
        } else if (lastEntry != null && lastEntry.sets.isNotEmpty) {
          final lastTopWeight = lastEntry.sets
              .map((s) => s.weightKg)
              .reduce(math.max);
          final lastTopReps = lastEntry.sets.first.reps;
          final e1Rms = _e1RmsForExercise(ex, ascSessions);
          final overload = StrengthCalc.evaluateProgressiveOverload(
            experienceLevel: experienceLevel,
            primaryMuscle: ex.primaryMuscle,
            recentSessionBestE1Rms: e1Rms,
            hitTargetRepsAndSetsLastSession: lastTopReps >= 8,
          );

          if (overload.suggestAddLoad) {
            final stepKg = ex.primaryMuscle.isLowerBody ? 2.5 : 1.25;
            targetWeightKg = lastTopWeight + stepKg;
            repsLabel = ex.isCompound ? '8' : '10';
            progReason = overload.headline;
          } else {
            targetWeightKg = lastTopWeight;
            final nextRep = (lastTopReps + 1).clamp(8, 12);
            repsLabel = '$nextRep (was $lastTopReps)';
            progReason = overload.headline;
          }
        } else {
          progReason = 'Baseline calibration — pick a load leaving 1–2 RIR';
        }

        planned.add(
          PlannedSessionExercise(
            exercise: ex,
            targetSets: setsForEx.clamp(2, 6),
            targetRepsLabel: repsLabel,
            targetWeightKg: targetWeightKg,
            progressionReason: progReason,
            ladderStatus: ladderStatus,
          ),
        );
      }
    }

    return planned;
  }

  static SessionExerciseLog? _lastLoggedExercise(
    String exerciseId,
    List<SessionLog> ascSessions,
  ) {
    for (var i = ascSessions.length - 1; i >= 0; i--) {
      for (final e in ascSessions[i].exercises) {
        if (e.exerciseId == exerciseId && e.sets.isNotEmpty) {
          return e;
        }
      }
    }
    return null;
  }

  static List<double> _e1RmsForExercise(
    Exercise ex,
    List<SessionLog> ascSessions,
  ) {
    final list = <double>[];
    for (final s in ascSessions) {
      for (final e in s.exercises) {
        if (e.exerciseId == ex.id && e.sets.isNotEmpty) {
          list.add(
            StrengthCalc.bestSession1RmKg(
              sets: e.sets,
              isDeadlift: ex.isDeadlift,
            ),
          );
        }
      }
    }
    return list;
  }

  static double _projectNextWeekLift({
    required double currentKg,
    required ExperienceLevel experienceLevel,
    required bool isDeficit,
    required int trainingDaysPerWeek,
  }) {
    final frequencyFactor = (trainingDaysPerWeek / 4.0).clamp(0.5, 1.25);
    final baseWeeklyRate = switch (experienceLevel) {
      ExperienceLevel.novice => 0.02,
      ExperienceLevel.intermediate => 0.0075,
      ExperienceLevel.advanced => 0.003,
    };
    final deficitScale = isDeficit ? 0.35 : 1.0;
    return currentKg * (1.0 + baseWeeklyRate * frequencyFactor * deficitScale);
  }

  static String _checkpointPhaseLabel({
    required int weekNumber,
    required GoalType goalType,
    required bool isDeficit,
    required bool isDeload,
  }) {
    if (goalType == GoalType.hybrid) {
      final phaseIndex = ((weekNumber - 1) ~/ 4) % 3;
      final phaseName = switch (phaseIndex) {
        0 => 'Phase 1 · Base',
        1 => 'Phase 2 · Intensify',
        _ => 'Phase 3 · Peak',
      };
      return isDeload ? '$phaseName (Deload)' : phaseName;
    }
    if (isDeload) return 'Active Deload';
    return isDeficit ? 'Fat Loss' : goalType.label;
  }
}
