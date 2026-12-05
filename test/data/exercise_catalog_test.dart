import 'package:flutter_test/flutter_test.dart';
import 'package:fitx/data/seed/exercise_catalog.dart';
import 'package:fitx/domain/models/enums.dart';

void main() {
  group('ExerciseCatalog integrity', () {
    test('Contains at least 20 curated exercises for every MuscleGroup', () {
      for (final group in MuscleGroup.values) {
        final count = ExerciseCatalog.all
            .where((e) => e.primaryMuscle == group)
            .length;
        expect(
          count,
          greaterThanOrEqualTo(20),
          reason: '${group.label} should have at least 20 exercises',
        );
      }
      expect(ExerciseCatalog.all.length, greaterThanOrEqualTo(240));
    });

    test('All exercise IDs and names are unique and properly tagged', () {
      final ids = <String>{};
      final names = <String>{};

      for (final ex in ExerciseCatalog.all) {
        expect(ids.add(ex.id), isTrue, reason: 'Duplicate id: ${ex.id}');
        expect(names.add(ex.name), isTrue, reason: 'Duplicate name: ${ex.name}');
        expect(
          ex.secondaryMuscles.contains(ex.primaryMuscle),
          isFalse,
          reason: '${ex.name} should not list primaryMuscle in secondaryMuscles',
        );
      }
    });

    test('Every MuscleGroup supports both gym and home/bodyweight contexts', () {
      for (final group in MuscleGroup.values) {
        final gymMatches = ExerciseCatalog.filter(
          targetMuscles: {group},
          equipmentContext: EquipmentContext.gym,
        ).where((e) => e.primaryMuscle == group);
        final homeMatches = ExerciseCatalog.filter(
          targetMuscles: {group},
          equipmentContext: EquipmentContext.home,
        ).where((e) => e.primaryMuscle == group);

        expect(gymMatches, isNotEmpty, reason: '${group.label} missing gym options');
        expect(homeMatches, isNotEmpty, reason: '${group.label} missing home options');
      }
    });
  });
}
