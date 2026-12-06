import 'package:flutter/foundation.dart';

import 'enums.dart';

@immutable
class UserProfile {
  const UserProfile({
    required this.id,
    this.name,
    required this.heightCm,
    required this.weightKg,
    required this.age,
    required this.sex,
    required this.activityLevel,
    required this.experienceLevel,
    required this.trainingDaysPerWeek,
    this.equipmentContext = EquipmentContext.gym,
    required this.unitPreference,
    required this.startDate,
    this.hasPullUpBar = true,
    this.notificationsEnabled = true,
    this.navStyle = NavStyle.standard,
    this.radialHapticsEnabled = true,
    this.radialSoundEnabled = true,
  });

  final String id;
  final String? name;
  final double heightCm;
  final double weightKg;
  final int age;
  final Sex sex;
  final ActivityLevel activityLevel;
  final ExperienceLevel experienceLevel;
  final int trainingDaysPerWeek;
  final EquipmentContext equipmentContext;
  final UnitPreference unitPreference;
  final DateTime startDate;
  final bool hasPullUpBar;
  final bool notificationsEnabled;
  final NavStyle navStyle;
  final bool radialHapticsEnabled;
  final bool radialSoundEnabled;

  UserProfile copyWith({
    String? id,
    String? name,
    bool clearName = false,
    double? heightCm,
    double? weightKg,
    int? age,
    Sex? sex,
    ActivityLevel? activityLevel,
    ExperienceLevel? experienceLevel,
    int? trainingDaysPerWeek,
    EquipmentContext? equipmentContext,
    UnitPreference? unitPreference,
    DateTime? startDate,
    bool? hasPullUpBar,
    bool? notificationsEnabled,
    NavStyle? navStyle,
    bool? radialHapticsEnabled,
    bool? radialSoundEnabled,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: clearName ? null : (name ?? this.name),
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      age: age ?? this.age,
      sex: sex ?? this.sex,
      activityLevel: activityLevel ?? this.activityLevel,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      trainingDaysPerWeek: trainingDaysPerWeek ?? this.trainingDaysPerWeek,
      equipmentContext: equipmentContext ?? this.equipmentContext,
      unitPreference: unitPreference ?? this.unitPreference,
      startDate: startDate ?? this.startDate,
      hasPullUpBar: hasPullUpBar ?? this.hasPullUpBar,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      navStyle: navStyle ?? this.navStyle,
      radialHapticsEnabled: radialHapticsEnabled ?? this.radialHapticsEnabled,
      radialSoundEnabled: radialSoundEnabled ?? this.radialSoundEnabled,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          id == other.id &&
          name == other.name &&
          heightCm == other.heightCm &&
          weightKg == other.weightKg &&
          age == other.age &&
          sex == other.sex &&
          activityLevel == other.activityLevel &&
          experienceLevel == other.experienceLevel &&
          trainingDaysPerWeek == other.trainingDaysPerWeek &&
          equipmentContext == other.equipmentContext &&
          unitPreference == other.unitPreference &&
          startDate == other.startDate &&
          hasPullUpBar == other.hasPullUpBar &&
          notificationsEnabled == other.notificationsEnabled &&
          navStyle == other.navStyle &&
          radialHapticsEnabled == other.radialHapticsEnabled &&
          radialSoundEnabled == other.radialSoundEnabled;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        heightCm,
        weightKg,
        age,
        sex,
        activityLevel,
        experienceLevel,
        trainingDaysPerWeek,
        equipmentContext,
        unitPreference,
        startDate,
        hasPullUpBar,
        notificationsEnabled,
        navStyle,
        radialHapticsEnabled,
        radialSoundEnabled,
      );
}

@immutable
class Goal {
  const Goal({
    required this.id,
    required this.userId,
    required this.goalType,
    required this.bodyTypePreset,
    this.targetWeightKg,
    this.targetBFPercent,
    required this.timelinePreference,
    this.dietType = DietType.balanced,
    required this.currentDailyCalories,
    required this.createdDate,
    this.lastFeedbackCheckDate,
  });

  final String id;
  final String userId;
  final GoalType goalType;
  final BodyTypePreset bodyTypePreset;
  final double? targetWeightKg;
  final double? targetBFPercent;
  final TimelinePreference timelinePreference;
  final DietType dietType;
  final double currentDailyCalories;
  final DateTime createdDate;
  final DateTime? lastFeedbackCheckDate;

  Goal copyWith({
    String? id,
    String? userId,
    GoalType? goalType,
    BodyTypePreset? bodyTypePreset,
    double? targetWeightKg,
    bool clearTargetWeight = false,
    double? targetBFPercent,
    bool clearTargetBF = false,
    TimelinePreference? timelinePreference,
    DietType? dietType,
    double? currentDailyCalories,
    DateTime? createdDate,
    DateTime? lastFeedbackCheckDate,
  }) {
    return Goal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      goalType: goalType ?? this.goalType,
      bodyTypePreset: bodyTypePreset ?? this.bodyTypePreset,
      targetWeightKg:
          clearTargetWeight ? null : (targetWeightKg ?? this.targetWeightKg),
      targetBFPercent:
          clearTargetBF ? null : (targetBFPercent ?? this.targetBFPercent),
      timelinePreference: timelinePreference ?? this.timelinePreference,
      dietType: dietType ?? this.dietType,
      currentDailyCalories: currentDailyCalories ?? this.currentDailyCalories,
      createdDate: createdDate ?? this.createdDate,
      lastFeedbackCheckDate:
          lastFeedbackCheckDate ?? this.lastFeedbackCheckDate,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Goal &&
          id == other.id &&
          userId == other.userId &&
          goalType == other.goalType &&
          bodyTypePreset == other.bodyTypePreset &&
          targetWeightKg == other.targetWeightKg &&
          targetBFPercent == other.targetBFPercent &&
          timelinePreference == other.timelinePreference &&
          dietType == other.dietType &&
          currentDailyCalories == other.currentDailyCalories &&
          createdDate == other.createdDate &&
          lastFeedbackCheckDate == other.lastFeedbackCheckDate;

  @override
  int get hashCode => Object.hash(
        id,
        userId,
        goalType,
        bodyTypePreset,
        targetWeightKg,
        targetBFPercent,
        timelinePreference,
        dietType,
        currentDailyCalories,
        createdDate,
        lastFeedbackCheckDate,
      );
}

@immutable
class MealMacroSplit {
  const MealMacroSplit({
    required this.mealName,
    required this.caloriesKcal,
    required this.proteinGrams,
    required this.carbGrams,
    required this.fatGrams,
  });

  final String mealName;
  final double caloriesKcal;
  final double proteinGrams;
  final double carbGrams;
  final double fatGrams;

  Map<String, dynamic> toJson() => {
        'mealName': mealName,
        'caloriesKcal': caloriesKcal,
        'proteinGrams': proteinGrams,
        'carbGrams': carbGrams,
        'fatGrams': fatGrams,
      };

  factory MealMacroSplit.fromJson(Map<String, dynamic> json) => MealMacroSplit(
        mealName: json['mealName'] as String,
        caloriesKcal: (json['caloriesKcal'] as num).toDouble(),
        proteinGrams: (json['proteinGrams'] as num).toDouble(),
        carbGrams: (json['carbGrams'] as num).toDouble(),
        fatGrams: (json['fatGrams'] as num).toDouble(),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealMacroSplit &&
          mealName == other.mealName &&
          caloriesKcal == other.caloriesKcal &&
          proteinGrams == other.proteinGrams &&
          carbGrams == other.carbGrams &&
          fatGrams == other.fatGrams;

  @override
  int get hashCode =>
      Object.hash(mealName, caloriesKcal, proteinGrams, carbGrams, fatGrams);
}

@immutable
class NutritionTarget {
  const NutritionTarget({
    required this.id,
    required this.userId,
    required this.date,
    required this.caloriesKcal,
    required this.proteinGrams,
    required this.carbGrams,
    required this.fatGrams,
    required this.dietType,
    required this.mealSplit,
  });

  final String id;
  final String userId;
  final DateTime date;
  final double caloriesKcal;
  final double proteinGrams;
  final double carbGrams;
  final double fatGrams;
  final DietType dietType;
  final List<MealMacroSplit> mealSplit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NutritionTarget &&
          id == other.id &&
          userId == other.userId &&
          date == other.date &&
          caloriesKcal == other.caloriesKcal &&
          proteinGrams == other.proteinGrams &&
          carbGrams == other.carbGrams &&
          fatGrams == other.fatGrams &&
          dietType == other.dietType &&
          listEquals(mealSplit, other.mealSplit);

  @override
  int get hashCode => Object.hash(
        id,
        userId,
        date,
        caloriesKcal,
        proteinGrams,
        carbGrams,
        fatGrams,
        dietType,
        Object.hashAll(mealSplit),
      );
}

@immutable
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.primaryMuscle,
    required this.secondaryMuscles,
    required this.equipmentNeeded,
    required this.difficulty,
    this.bodyweightProgressionTier,
    this.isDeadlift = false,
    this.isCompound = false,
  });

  final String id;
  final String name;
  final MuscleGroup primaryMuscle;
  final List<MuscleGroup> secondaryMuscles;
  final ExerciseEquipment equipmentNeeded;
  final ExerciseDifficulty difficulty;
  final int? bodyweightProgressionTier;
  final bool isDeadlift;
  final bool isCompound;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Exercise &&
          id == other.id &&
          name == other.name &&
          primaryMuscle == other.primaryMuscle &&
          listEquals(secondaryMuscles, other.secondaryMuscles) &&
          equipmentNeeded == other.equipmentNeeded &&
          difficulty == other.difficulty &&
          bodyweightProgressionTier == other.bodyweightProgressionTier &&
          isDeadlift == other.isDeadlift &&
          isCompound == other.isCompound;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        primaryMuscle,
        Object.hashAll(secondaryMuscles),
        equipmentNeeded,
        difficulty,
        bodyweightProgressionTier,
        isDeadlift,
        isCompound,
      );
}

@immutable
class WeeklyVolumeTarget {
  const WeeklyVolumeTarget({
    required this.muscleGroup,
    required this.baseTargetSets,
    required this.bodyTypeMultiplier,
    required this.experienceMultiplier,
    this.hardCapSets = 22.0,
  });

  final MuscleGroup muscleGroup;
  final double baseTargetSets;
  final double bodyTypeMultiplier;
  final double experienceMultiplier;
  final double hardCapSets;

  /// finalTarget = baseTarget * bodyTypeMultiplier * experienceMultiplier,
  /// strictly clamped <= 22 sets/week per Section 7.
  double get finalTarget {
    final raw = baseTargetSets * bodyTypeMultiplier * experienceMultiplier;
    return raw > hardCapSets ? hardCapSets : raw;
  }

  int get roundedFinalTarget => finalTarget.round();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeeklyVolumeTarget &&
          muscleGroup == other.muscleGroup &&
          baseTargetSets == other.baseTargetSets &&
          bodyTypeMultiplier == other.bodyTypeMultiplier &&
          experienceMultiplier == other.experienceMultiplier &&
          hardCapSets == other.hardCapSets;

  @override
  int get hashCode => Object.hash(
        muscleGroup,
        baseTargetSets,
        bodyTypeMultiplier,
        experienceMultiplier,
        hardCapSets,
      );
}

@immutable
class WorkoutPlan {
  const WorkoutPlan({
    required this.id,
    required this.userId,
    required this.createdDate,
  });

  final String id;
  final String userId;
  final DateTime createdDate;
}

@immutable
class LoggedSetData {
  const LoggedSetData({
    required this.reps,
    required this.weightKg,
    this.rpe,
  });

  final int reps;
  final double weightKg;
  final double? rpe;

  LoggedSetData copyWith({int? reps, double? weightKg, double? rpe}) {
    return LoggedSetData(
      reps: reps ?? this.reps,
      weightKg: weightKg ?? this.weightKg,
      rpe: rpe ?? this.rpe,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoggedSetData &&
          reps == other.reps &&
          weightKg == other.weightKg &&
          rpe == other.rpe;

  @override
  int get hashCode => Object.hash(reps, weightKg, rpe);
}

@immutable
class SessionExerciseLog {
  const SessionExerciseLog({
    required this.exerciseId,
    required this.sets,
  });

  final String exerciseId;
  final List<LoggedSetData> sets;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionExerciseLog &&
          exerciseId == other.exerciseId &&
          listEquals(sets, other.sets);

  @override
  int get hashCode => Object.hash(exerciseId, Object.hashAll(sets));
}

@immutable
class SessionLog {
  const SessionLog({
    required this.id,
    required this.date,
    required this.exercises,
    this.equipmentContext = EquipmentContext.gym,
    this.notes,
  });

  final String id;
  final DateTime date;
  final List<SessionExerciseLog> exercises;
  final EquipmentContext equipmentContext;
  final String? notes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionLog &&
          id == other.id &&
          date == other.date &&
          listEquals(exercises, other.exercises) &&
          equipmentContext == other.equipmentContext &&
          notes == other.notes;

  @override
  int get hashCode =>
      Object.hash(id, date, Object.hashAll(exercises), equipmentContext, notes);
}

@immutable
class ExtraActivityLog {
  const ExtraActivityLog({
    required this.id,
    required this.date,
    required this.activityType,
    required this.description,
    required this.muscleGroupTag,
    required this.quantity,
    required this.bonusSetCredit,
  });

  final String id;
  final DateTime date;
  final ExtraActivityType activityType;
  final String description;
  final MuscleGroup muscleGroupTag;
  final double quantity;
  final double bonusSetCredit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExtraActivityLog &&
          id == other.id &&
          date == other.date &&
          activityType == other.activityType &&
          description == other.description &&
          muscleGroupTag == other.muscleGroupTag &&
          quantity == other.quantity &&
          bonusSetCredit == other.bonusSetCredit;

  @override
  int get hashCode => Object.hash(
        id,
        date,
        activityType,
        description,
        muscleGroupTag,
        quantity,
        bonusSetCredit,
      );
}

@immutable
class MuscleLedger {
  const MuscleLedger({
    required this.muscleGroup,
    required this.weekStartDate,
    required this.completedSets,
    this.bonusSets = 0.0,
    required this.targetSets,
    this.carriedForwardSets = 0.0,
    this.lastTrainedDate,
  });

  final MuscleGroup muscleGroup;
  final DateTime weekStartDate;
  final double completedSets;
  final double bonusSets;
  final double targetSets;
  final double carriedForwardSets;
  final DateTime? lastTrainedDate;

  double get effectiveTargetSets => targetSets + carriedForwardSets;
  double get totalLoggedSets => completedSets + bonusSets;
  double get remainingSets =>
      (effectiveTargetSets - totalLoggedSets).clamp(0.0, double.infinity);
  double get rawDeficit => effectiveTargetSets - totalLoggedSets;
  double get completionPercent => effectiveTargetSets <= 0
      ? 1.0
      : (totalLoggedSets / effectiveTargetSets).clamp(0.0, 1.0);
  bool get isCaughtUp => totalLoggedSets >= effectiveTargetSets;

  MuscleLedger copyWith({
    MuscleGroup? muscleGroup,
    DateTime? weekStartDate,
    double? completedSets,
    double? bonusSets,
    double? targetSets,
    double? carriedForwardSets,
    DateTime? lastTrainedDate,
    bool clearLastTrained = false,
  }) {
    return MuscleLedger(
      muscleGroup: muscleGroup ?? this.muscleGroup,
      weekStartDate: weekStartDate ?? this.weekStartDate,
      completedSets: completedSets ?? this.completedSets,
      bonusSets: bonusSets ?? this.bonusSets,
      targetSets: targetSets ?? this.targetSets,
      carriedForwardSets: carriedForwardSets ?? this.carriedForwardSets,
      lastTrainedDate:
          clearLastTrained ? null : (lastTrainedDate ?? this.lastTrainedDate),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MuscleLedger &&
          muscleGroup == other.muscleGroup &&
          weekStartDate == other.weekStartDate &&
          completedSets == other.completedSets &&
          bonusSets == other.bonusSets &&
          targetSets == other.targetSets &&
          carriedForwardSets == other.carriedForwardSets &&
          lastTrainedDate == other.lastTrainedDate;

  @override
  int get hashCode => Object.hash(
        muscleGroup,
        weekStartDate,
        completedSets,
        bonusSets,
        targetSets,
        carriedForwardSets,
        lastTrainedDate,
      );
}

@immutable
class DailyMuscleStatus {
  const DailyMuscleStatus({
    required this.date,
    required this.muscleGroup,
    required this.status,
    required this.setsLogged,
    required this.setsScheduled,
  });

  final DateTime date;
  final MuscleGroup muscleGroup;
  final DailyMuscleStatusType status;
  final double setsLogged;
  final double setsScheduled;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyMuscleStatus &&
          date == other.date &&
          muscleGroup == other.muscleGroup &&
          status == other.status &&
          setsLogged == other.setsLogged &&
          setsScheduled == other.setsScheduled;

  @override
  int get hashCode =>
      Object.hash(date, muscleGroup, status, setsLogged, setsScheduled);
}

@immutable
class AdjustmentLogEntry {
  const AdjustmentLogEntry({
    required this.id,
    required this.date,
    required this.reason,
    required this.oldValue,
    required this.newValue,
    required this.affectedMetric,
  });

  final String id;
  final DateTime date;
  final String reason;
  final String oldValue;
  final String newValue;
  final AffectedMetric affectedMetric;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdjustmentLogEntry &&
          id == other.id &&
          date == other.date &&
          reason == other.reason &&
          oldValue == other.oldValue &&
          newValue == other.newValue &&
          affectedMetric == other.affectedMetric;

  @override
  int get hashCode =>
      Object.hash(id, date, reason, oldValue, newValue, affectedMetric);
}

@immutable
class PlanCheckpoint {
  const PlanCheckpoint({
    required this.weekNumber,
    required this.projectedWeightKg,
    this.projectedKeyLift,
    this.isMaintenanceBreak = false,
    this.isDeload = false,
    this.phaseLabel = 'Progress',
  });

  final int weekNumber;
  final double projectedWeightKg;
  final double? projectedKeyLift;
  final bool isMaintenanceBreak;
  final bool isDeload;
  final String phaseLabel;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlanCheckpoint &&
          weekNumber == other.weekNumber &&
          projectedWeightKg == other.projectedWeightKg &&
          projectedKeyLift == other.projectedKeyLift &&
          isMaintenanceBreak == other.isMaintenanceBreak &&
          isDeload == other.isDeload &&
          phaseLabel == other.phaseLabel;

  @override
  int get hashCode => Object.hash(
        weekNumber,
        projectedWeightKg,
        projectedKeyLift,
        isMaintenanceBreak,
        isDeload,
        phaseLabel,
      );
}

@immutable
class WeightEntry {
  const WeightEntry({
    required this.date,
    required this.weightKg,
  });

  final DateTime date;
  final double weightKg;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeightEntry && date == other.date && weightKg == other.weightKg;

  @override
  int get hashCode => Object.hash(date, weightKg);
}

@immutable
class MeasurementEntry {
  const MeasurementEntry({
    required this.date,
    this.neckCm,
    required this.waistCm,
    this.hipCm,
  });

  final DateTime date;
  final double? neckCm;
  final double waistCm;
  final double? hipCm;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MeasurementEntry &&
          date == other.date &&
          neckCm == other.neckCm &&
          waistCm == other.waistCm &&
          hipCm == other.hipCm;

  @override
  int get hashCode => Object.hash(date, neckCm, waistCm, hipCm);
}

@immutable
class PlateauAlert {
  const PlateauAlert({
    required this.id,
    required this.muscleGroupOrLift,
    required this.triggeredDate,
    required this.status,
    this.isOvertraining = false,
    this.notes,
  });

  final String id;
  final String muscleGroupOrLift;
  final DateTime triggeredDate;
  final PlateauAlertStatus status;
  final bool isOvertraining;
  final String? notes;

  PlateauAlert copyWith({
    String? id,
    String? muscleGroupOrLift,
    DateTime? triggeredDate,
    PlateauAlertStatus? status,
    bool? isOvertraining,
    String? notes,
  }) {
    return PlateauAlert(
      id: id ?? this.id,
      muscleGroupOrLift: muscleGroupOrLift ?? this.muscleGroupOrLift,
      triggeredDate: triggeredDate ?? this.triggeredDate,
      status: status ?? this.status,
      isOvertraining: isOvertraining ?? this.isOvertraining,
      notes: notes ?? this.notes,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlateauAlert &&
          id == other.id &&
          muscleGroupOrLift == other.muscleGroupOrLift &&
          triggeredDate == other.triggeredDate &&
          status == other.status &&
          isOvertraining == other.isOvertraining &&
          notes == other.notes;

  @override
  int get hashCode => Object.hash(
        id,
        muscleGroupOrLift,
        triggeredDate,
        status,
        isOvertraining,
        notes,
      );
}

@immutable
class SkipAlert {
  const SkipAlert({
    required this.id,
    required this.muscleGroup,
    required this.consecutiveMisses,
    required this.triggeredDate,
    required this.severity,
    this.missesLast7Days = 0,
    this.missRateLast14Days = 0.0,
  });

  final String id;
  final MuscleGroup muscleGroup;
  final int consecutiveMisses;
  final DateTime triggeredDate;
  final SkipAlertSeverity severity;
  final int missesLast7Days;
  final double missRateLast14Days;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SkipAlert &&
          id == other.id &&
          muscleGroup == other.muscleGroup &&
          consecutiveMisses == other.consecutiveMisses &&
          triggeredDate == other.triggeredDate &&
          severity == other.severity &&
          missesLast7Days == other.missesLast7Days &&
          missRateLast14Days == other.missRateLast14Days;

  @override
  int get hashCode => Object.hash(
        id,
        muscleGroup,
        consecutiveMisses,
        triggeredDate,
        severity,
        missesLast7Days,
        missRateLast14Days,
      );
}

@immutable
class MuscleRecoverySetting {
  const MuscleRecoverySetting({
    required this.muscleGroup,
    required this.recoveryHours,
  });

  final MuscleGroup muscleGroup;
  final int recoveryHours;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MuscleRecoverySetting &&
          muscleGroup == other.muscleGroup &&
          recoveryHours == other.recoveryHours;

  @override
  int get hashCode => Object.hash(muscleGroup, recoveryHours);
}

@immutable
class CardioSession {
  const CardioSession({
    required this.id,
    required this.date,
    required this.type,
    required this.durationMinutes,
    this.distanceKm,
    required this.intensityZone,
    required this.estimatedCaloriesBurned,
    this.notes,
  });

  final String id;
  final DateTime date;
  final CardioActivityType type;
  final double durationMinutes;
  final double? distanceKm;
  final CardioIntensityZone intensityZone;
  final double estimatedCaloriesBurned;
  final String? notes;

  /// Pace in min/km when distanceKm is tracked.
  double? get paceMinPerKm =>
      (distanceKm != null && distanceKm! > 0) ? durationMinutes / distanceKm! : null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CardioSession &&
          id == other.id &&
          date == other.date &&
          type == other.type &&
          durationMinutes == other.durationMinutes &&
          distanceKm == other.distanceKm &&
          intensityZone == other.intensityZone &&
          estimatedCaloriesBurned == other.estimatedCaloriesBurned &&
          notes == other.notes;

  @override
  int get hashCode => Object.hash(
        id,
        date,
        type,
        durationMinutes,
        distanceKm,
        intensityZone,
        estimatedCaloriesBurned,
        notes,
      );
}

@immutable
class FlexibilityTarget {
  const FlexibilityTarget({
    required this.muscleGroup,
    required this.targetSecondsPerSession,
    required this.minSessionsPerWeek,
    required this.maxWeeklySeconds,
    required this.preferredTechnique,
  });

  final MuscleGroup muscleGroup;
  final int targetSecondsPerSession; // 120-240 sec (2-4 min)
  final int minSessionsPerWeek; // >= 2x/wk
  final int maxWeeklySeconds; // 600 sec (~10 min/wk hard cap)
  final FlexibilityTechnique preferredTechnique;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlexibilityTarget &&
          muscleGroup == other.muscleGroup &&
          targetSecondsPerSession == other.targetSecondsPerSession &&
          minSessionsPerWeek == other.minSessionsPerWeek &&
          maxWeeklySeconds == other.maxWeeklySeconds &&
          preferredTechnique == other.preferredTechnique;

  @override
  int get hashCode => Object.hash(
        muscleGroup,
        targetSecondsPerSession,
        minSessionsPerWeek,
        maxWeeklySeconds,
        preferredTechnique,
      );
}

@immutable
class FlexibilityLog {
  const FlexibilityLog({
    required this.id,
    required this.date,
    required this.muscleGroup,
    required this.durationSeconds,
    required this.technique,
  });

  final String id;
  final DateTime date;
  final MuscleGroup muscleGroup;
  final int durationSeconds;
  final FlexibilityTechnique technique;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlexibilityLog &&
          id == other.id &&
          date == other.date &&
          muscleGroup == other.muscleGroup &&
          durationSeconds == other.durationSeconds &&
          technique == other.technique;

  @override
  int get hashCode =>
      Object.hash(id, date, muscleGroup, durationSeconds, technique);
}
