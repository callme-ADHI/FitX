import '../../domain/models/entities.dart';
import '../../domain/models/enums.dart';
import 'exercises_arms_core.dart';
import 'exercises_lower.dart';
import 'exercises_upper.dart';

/// Full manually curated exercise library (240 exercises; 20 per MuscleGroup).
class ExerciseCatalog {
  ExerciseCatalog._();

  static final List<Exercise> all = List<Exercise>.unmodifiable([
    ...upperBodyExercises,
    ...armsAndCoreExercises,
    ...lowerBodyExercises,
  ]);

  static final Map<String, Exercise> byId = {
    for (final e in all) e.id: e,
  };

  static Exercise? findById(String id) => byId[id];

  static List<Exercise> filter({
    required Set<MuscleGroup> targetMuscles,
    required EquipmentContext equipmentContext,
    bool hasPullUpBar = true,
    String query = '',
  }) {
    final normalized = query.trim().toLowerCase();
    return all.where((e) {
      if (!e.equipmentNeeded.matchesContext(
        equipmentContext,
        hasPullUpBar: hasPullUpBar,
      )) {
        return false;
      }
      final muscleMatch = targetMuscles.isEmpty ||
          targetMuscles.contains(e.primaryMuscle) ||
          e.secondaryMuscles.any(targetMuscles.contains);
      if (!muscleMatch) return false;
      if (normalized.isNotEmpty &&
          !e.name.toLowerCase().contains(normalized) &&
          !e.primaryMuscle.label.toLowerCase().contains(normalized)) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) {
        // Put primary muscle matches ahead of secondary-only matches
        final aPrim = targetMuscles.contains(a.primaryMuscle) ? 0 : 1;
        final bPrim = targetMuscles.contains(b.primaryMuscle) ? 0 : 1;
        if (aPrim != bPrim) return aPrim.compareTo(bPrim);
        return a.name.compareTo(b.name);
      });
  }

  /// Key compound lift keys mapped to community strength-standard categories.
  static String? communityStandardKeyForExercise(Exercise exercise) {
    final name = exercise.name.toLowerCase();
    if (exercise.isDeadlift || name.contains('deadlift')) return 'deadlift';
    if (name.contains('squat') &&
        !name.contains('split') &&
        !name.contains('sissy')) {
      return 'squat';
    }
    if (name.contains('bench press')) return 'bench';
    if (name.contains('overhead press') || name.contains('shoulder press')) {
      return 'ohp';
    }
    if (name.contains('barbell') && name.contains('row')) return 'row';
    return null;
  }
}
