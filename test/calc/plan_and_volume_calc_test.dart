import 'package:flutter_test/flutter_test.dart';
import 'package:fitx/data/seed/exercise_catalog.dart';
import 'package:fitx/domain/calc/adaptive_scheduler.dart';
import 'package:fitx/domain/calc/calc_constants.dart';
import 'package:fitx/domain/calc/plan_calc.dart';
import 'package:fitx/domain/calc/volume_calc.dart';
import 'package:fitx/domain/models/entities.dart';
import 'package:fitx/domain/models/enums.dart';

void main() {
  final sampleProfile = UserProfile(
    id: 'u1',
    heightCm: 178,
    weightKg: 82,
    age: 28,
    sex: Sex.male,
    activityLevel: ActivityLevel.moderate,
    experienceLevel: ExperienceLevel.intermediate,
    trainingDaysPerWeek: 4,
    equipmentContext: EquipmentContext.gym,
    unitPreference: UnitPreference.metric,
    startDate: DateTime(2026, 3, 1),
  );

  group('VolumeCalc & BodyTypePresets', () {
    test('Weekly volume targets follow Section 6/7 table, experience multipliers, and 22-set hard cap', () {
      final vTaperAdv = VolumeCalc.computeWeeklyVolumeTargets(
        experienceLevel: ExperienceLevel.advanced,
        bodyTypePreset: BodyTypePreset.vTaper,
      );
      final shouldersAdv =
          vTaperAdv.firstWhere((t) => t.muscleGroup == MuscleGroup.shoulders);
      // 14 * 1.3 * 1.3 = 23.66 -> MUST clamp at 22.0 hard cap!
      expect(shouldersAdv.finalTarget, equals(22.0));

      final novice = VolumeCalc.computeWeeklyVolumeTargets(
        experienceLevel: ExperienceLevel.novice,
        bodyTypePreset: BodyTypePreset.lean,
      );
      final noviceChest =
          novice.firstWhere((t) => t.muscleGroup == MuscleGroup.chest);
      // novice = 0.7, lean chest = 1.0 -> 14 * 0.7 * 1.0 = 9.8
      expect(noviceChest.experienceMultiplier, equals(0.7));
      expect(noviceChest.finalTarget, closeTo(9.8, 0.01));

      final hourglass = VolumeCalc.computeWeeklyVolumeTargets(
        experienceLevel: ExperienceLevel.intermediate,
        bodyTypePreset: BodyTypePreset.hourglass,
      );
      final glutes =
          hourglass.firstWhere((t) => t.muscleGroup == MuscleGroup.glutes);
      final chest =
          hourglass.firstWhere((t) => t.muscleGroup == MuscleGroup.chest);
      expect(glutes.finalTarget, greaterThan(chest.finalTarget));
    });

    test('Bonus set credit uses named config constant and auto-tags muscle', () {
      final credit = VolumeCalc.computeBonusSetCredit(
        activityType: ExtraActivityType.repsOnly,
        quantity: 100,
      );
      expect(
        credit,
        equals((100 / CalcConstants.repsPerBonusSet).floorToDouble()),
      );
      expect(
        VolumeCalc.suggestMuscleGroupFromActivity('100 push-ups'),
        MuscleGroup.chest,
      );
      expect(
        VolumeCalc.suggestMuscleGroupFromActivity('50 pull ups'),
        MuscleGroup.back,
      );
    });

    test('Consistency score equals sessionsCompleted / sessionsScheduled over 30d window', () {
      final now = DateTime(2026, 3, 30);
      final statuses = [
        DailyMuscleStatus(
          date: DateTime(2026, 3, 10),
          muscleGroup: MuscleGroup.chest,
          status: DailyMuscleStatusType.trained,
          setsLogged: 6,
          setsScheduled: 6,
        ),
        DailyMuscleStatus(
          date: DateTime(2026, 3, 12),
          muscleGroup: MuscleGroup.quads,
          status: DailyMuscleStatusType.missed,
          setsLogged: 0,
          setsScheduled: 6,
        ),
        DailyMuscleStatus(
          date: DateTime(2026, 3, 15),
          muscleGroup: MuscleGroup.back,
          status: DailyMuscleStatusType.trained,
          setsLogged: 6,
          setsScheduled: 6,
        ),
        DailyMuscleStatus(
          date: DateTime(2026, 3, 20),
          muscleGroup: MuscleGroup.shoulders,
          status: DailyMuscleStatusType.trained,
          setsLogged: 6,
          setsScheduled: 6,
        ),
      ];
      expect(
        VolumeCalc.computeConsistencyScore(statuses, asOf: now),
        closeTo(0.75, 0.001),
      );
    });
  });

  group('PlanCalc & Nutrition', () {
    test('Fat loss applies lipolytic cap, diet breaks, and full macro meal splits', () {
      final leanCutGoal = Goal(
        id: 'g1',
        userId: 'u1',
        goalType: GoalType.cut,
        bodyTypePreset: BodyTypePreset.lean,
        targetWeightKg: 72.0,
        timelinePreference: TimelinePreference.sustainable,
        dietType: DietType.balanced,
        currentDailyCalories: 2200,
        createdDate: DateTime(2026, 3, 1),
      );

      final plan = PlanCalc.computePlan(
        profile: sampleProfile,
        goal: leanCutGoal,
        measuredBodyFatPercent: 12.0,
      );
      expect(plan.weeklyWeightChangeKg, lessThan(0));
      expect(plan.weeklyWeightChangeKg.abs(), lessThanOrEqualTo(0.45));
      expect(plan.dietBreaks, isNotEmpty);
      expect(plan.checkpoints.any((c) => c.isMaintenanceBreak), isTrue);

      // Macro energy conservation + 4-meal split totals match daily target
      final macroKcal =
          plan.proteinGrams * 4 + plan.carbGrams * 4 + plan.fatGrams * 9;
      expect(macroKcal, closeTo(plan.targetDailyCalories, 2.0));
      expect(plan.nutritionTarget.mealSplit.length, equals(4));
      final splitCalories = plan.nutritionTarget.mealSplit
          .fold<double>(0.0, (sum, m) => sum + m.caloriesKcal);
      expect(splitCalories, closeTo(plan.nutritionTarget.caloriesKcal, 2.0));
    });

    test('Fat floor (0.5 g/kg) reduces carbs instead of dropping fat below floor', () {
      final tightCutGoal = Goal(
        id: 'g_tight',
        userId: 'u1',
        goalType: GoalType.cut,
        bodyTypePreset: BodyTypePreset.lean,
        timelinePreference: TimelinePreference.aggressive,
        dietType: DietType.balanced,
        currentDailyCalories: 1650,
        createdDate: DateTime(2026, 3, 1),
      );

      // High-volume (5d/wk -> 6 g/kg desired carbs) + low calories (1650 kcal)
      final nut = PlanCalc.computeNutritionTarget(
        profile: sampleProfile.copyWith(trainingDaysPerWeek: 6),
        goal: tightCutGoal,
        totalCalories: 1650,
      );

      // Fat MUST stay >= 0.5 * 82 = 41g; carbs are reduced instead
      expect(nut.target.fatGrams, greaterThanOrEqualTo(82 * 0.5 - 0.1));
      expect(nut.target.carbGrams, lessThan(82 * 6.0));
    });

    test('DietType lowCarb shifts carbs down / fats up; vegan flags protein supplement', () {
      final lowCarbGoal = Goal(
        id: 'g_lc',
        userId: 'u1',
        goalType: GoalType.maintain,
        bodyTypePreset: BodyTypePreset.athletic,
        timelinePreference: TimelinePreference.sustainable,
        dietType: DietType.lowCarb,
        currentDailyCalories: 2600,
        createdDate: DateTime(2026, 3, 1),
      );
      final balancedGoal = lowCarbGoal.copyWith(dietType: DietType.balanced);
      final veganCutGoal = lowCarbGoal.copyWith(
        goalType: GoalType.cut,
        dietType: DietType.vegan,
      );

      final lowCarb = PlanCalc.computeNutritionTarget(
        profile: sampleProfile,
        goal: lowCarbGoal,
        totalCalories: 2600,
      );
      final balanced = PlanCalc.computeNutritionTarget(
        profile: sampleProfile,
        goal: balancedGoal,
        totalCalories: 2600,
      );
      final veganCut = PlanCalc.computeNutritionTarget(
        profile: sampleProfile,
        goal: veganCutGoal,
        totalCalories: 2100,
      );

      expect(lowCarb.target.carbGrams, lessThan(balanced.target.carbGrams));
      expect(lowCarb.target.fatGrams, greaterThan(balanced.target.fatGrams));
      expect(lowCarb.target.proteinGrams, closeTo(balanced.target.proteinGrams, 0.01));
      expect(veganCut.guidance.supplementFlag, isNotNull);
    });

    test('Muscle gain halves monthly rate for female users', () {
      final bulkGoal = Goal(
        id: 'g2',
        userId: 'u1',
        goalType: GoalType.bulk,
        bodyTypePreset: BodyTypePreset.bulk,
        targetWeightKg: 88,
        timelinePreference: TimelinePreference.sustainable,
        currentDailyCalories: 2800,
        createdDate: DateTime(2026, 3, 1),
      );
      final malePlan = PlanCalc.computePlan(
        profile: sampleProfile,
        goal: bulkGoal,
      );
      final femalePlan = PlanCalc.computePlan(
        profile: sampleProfile.copyWith(sex: Sex.female),
        goal: bulkGoal,
      );
      expect(
        femalePlan.weeklyWeightChangeKg,
        closeTo(malePlan.weeklyWeightChangeKg * 0.5, 0.001),
      );
    });

    test('Recomposition gate enforces male 12% and female 24% fitness thresholds', () {
      final female22Ineligible = PlanCalc.evaluateRecompEligibility(
        experienceLevel: ExperienceLevel.intermediate,
        sex: Sex.female,
        bodyFatPercent: 22.0,
        dailyProteinPerKg: 2.4,
      );
      expect(female22Ineligible.isEligible, isFalse);

      final female26Eligible = PlanCalc.evaluateRecompEligibility(
        experienceLevel: ExperienceLevel.intermediate,
        sex: Sex.female,
        bodyFatPercent: 26.0,
        dailyProteinPerKg: 2.4,
      );
      expect(female26Eligible.isEligible, isTrue);

      final male15Eligible = PlanCalc.evaluateRecompEligibility(
        experienceLevel: ExperienceLevel.intermediate,
        sex: Sex.male,
        bodyFatPercent: 15.0,
        dailyProteinPerKg: 2.0,
      );
      expect(male15Eligible.isEligible, isTrue);
    });

    test('buildSuggestedSessionExercises prescribes filtered exercises & progressed load', () {
      final now = DateTime(2026, 3, 10);
      final rec = NextSessionRecommendation(
        suggestedMuscles: [
          MuscleReadinessItem(
            ledger: MuscleLedger(
              muscleGroup: MuscleGroup.chest,
              weekStartDate: DateTime(2026, 3, 1),
              completedSets: 0,
              targetSets: 14,
            ),
            recoveryHoursRequired: 48,
            hoursSinceLastTrained: 72,
            isRecovered: true,
          ),
        ],
        volumeBehindMuscles: const [],
        recoveringMuscles: const [],
        recommendedSetsPerMuscle: const {MuscleGroup.chest: 6},
      );

      final lastSession = SessionLog(
        id: 's1',
        date: now.subtract(const Duration(days: 3)),
        exercises: const [
          SessionExerciseLog(
            exerciseId: 'chest_01',
            sets: [
              LoggedSetData(reps: 10, weightKg: 80.0),
              LoggedSetData(reps: 10, weightKg: 80.0),
            ],
          ),
        ],
      );

      final prescribed = PlanCalc.buildSuggestedSessionExercises(
        recommendation: rec,
        catalog: ExerciseCatalog.all,
        equipmentContext: EquipmentContext.gym,
        experienceLevel: ExperienceLevel.novice,
        sessionHistory: [lastSession],
      );

      expect(prescribed, isNotEmpty);
      expect(prescribed.first.exercise.id, equals('chest_01'));
      // Novice hit 10 reps -> progressed +1.25 kg
      expect(prescribed.first.targetWeightKg, closeTo(81.25, 0.01));
    });
  });
}
