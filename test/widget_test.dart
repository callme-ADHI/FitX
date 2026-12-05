import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fitx/app/providers.dart';
import 'package:fitx/app/theme.dart';
import 'package:fitx/domain/models/entities.dart';
import 'package:fitx/domain/models/enums.dart';
import 'package:fitx/presentation/screens/alerts_screen.dart';
import 'package:fitx/presentation/screens/onboarding_body_screen.dart';
import 'package:fitx/presentation/screens/workout_plan_screen.dart';
import 'package:fitx/presentation/widgets/body_silhouette_painter.dart';
import 'package:fitx/presentation/widgets/fitx_bottom_nav_bar.dart';
import 'package:fitx/presentation/widgets/radial_bubble_nav.dart';

void main() {
  testWidgets('OnboardingBodyScreen renders and toggles metric/imperial units',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileStreamProvider.overrideWith((ref) => Stream.value(null)),
        ],
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const OnboardingBodyScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Body Baseline'), findsOneWidget);
    expect(find.text('Height (cm)'), findsOneWidget);
    expect(find.text('Weight (kg)'), findsOneWidget);

    await tester.tap(find.text('Imperial (lb / in)'));
    await tester.pump();

    expect(find.text('Height (in)'), findsOneWidget);
    expect(find.text('Weight (lb)'), findsOneWidget);
  });

  testWidgets('BodySilhouetteMorph renders deterministic vector state',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FitxTheme.dark(),
        home: const Scaffold(
          body: BodySilhouetteMorph(
            sex: Sex.male,
            preset: BodyTypePreset.vTaper,
            currentWeightKg: 76,
            startingWeightKg: 82,
            currentBfPercent: 13.5,
            ffmi: 21.8,
          ),
        ),
      ),
    );

    expect(find.textContaining('Deterministic vector'), findsOneWidget);
  });

  testWidgets('FitxBottomNavBar renders 6 destinations and alert badge count',
      (WidgetTester tester) async {
    int? tappedIndex;
    await tester.pumpWidget(
      MaterialApp(
        theme: FitxTheme.dark(),
        home: Scaffold(
          body: const Center(child: Text('Body')),
          bottomNavigationBar: FitxBottomNavBar(
            currentIndex: 0,
            activeAlertCount: 3,
            onTap: (index) => tappedIndex = index,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Plan'), findsOneWidget);
    expect(find.text('Log'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Alerts'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.text('Alerts'));
    await tester.pump();
    expect(tappedIndex, equals(4));
  });

  testWidgets(
      'RadialNavOverlay activates on bottom hold, selects by drag angle, and updates pageIndexProvider',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        profileStreamProvider.overrideWith((ref) => Stream.value(null)),
        skipAlertsStreamProvider.overrideWith((ref) => Stream.value(const [])),
        plateauAlertsStreamProvider
            .overrideWith((ref) => Stream.value(const [])),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const Scaffold(
            body: Stack(
              children: [
                Center(child: Text('Workspace')),
                RadialNavOverlay(),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('PLAN'), findsNothing);
    expect(container.read(pageIndexProvider), equals(0));

    // Press inside bottom 80px trigger zone (default test viewport is 800x600).
    final gesture = await tester.startGesture(const Offset(400, 580));
    await tester.pump(const Duration(milliseconds: 170));
    await tester.pump(const Duration(milliseconds: 200));

    expect(container.read(navActiveProvider), isTrue);
    expect(find.byIcon(Icons.layers_outlined), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.text('PLAN'), findsNothing);

    // Drag up-left (~230 deg from center (400, 560)) to highlight index 1 (PLAN).
    await gesture.moveTo(const Offset(304, 445));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('PLAN'), findsOneWidget);

    await gesture.up();
    await tester.pumpAndSettle();

    expect(container.read(pageIndexProvider), equals(1));
    expect(container.read(navActiveProvider), isFalse);
  });

  testWidgets(
      'WorkoutPlanScreen shows full macro breakdown, meal split & suggested exercises',
      (WidgetTester tester) async {
    final start = DateTime(2026, 3, 1);
    final profile = UserProfile(
      id: 'u1',
      heightCm: 178,
      weightKg: 80,
      age: 28,
      sex: Sex.male,
      activityLevel: ActivityLevel.moderate,
      experienceLevel: ExperienceLevel.intermediate,
      trainingDaysPerWeek: 4,
      equipmentContext: EquipmentContext.gym,
      unitPreference: UnitPreference.metric,
      startDate: start,
    );
    final goal = Goal(
      id: 'g1',
      userId: 'u1',
      goalType: GoalType.cut,
      bodyTypePreset: BodyTypePreset.vTaper,
      timelinePreference: TimelinePreference.sustainable,
      dietType: DietType.vegetarian,
      currentDailyCalories: 2200,
      createdDate: start,
    );
    final ledgers = [
      MuscleLedger(
        muscleGroup: MuscleGroup.shoulders,
        weekStartDate: start,
        completedSets: 4,
        targetSets: 18,
      ),
      MuscleLedger(
        muscleGroup: MuscleGroup.chest,
        weekStartDate: start,
        completedSets: 6,
        targetSets: 14,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileStreamProvider.overrideWith((ref) => Stream.value(profile)),
          goalStreamProvider.overrideWith((ref) => Stream.value(goal)),
          nutritionTargetStreamProvider
              .overrideWith((ref) => Stream.value(null)),
          ledgersStreamProvider.overrideWith((ref) => Stream.value(ledgers)),
          recoverySettingsStreamProvider.overrideWith(
            (ref) => Stream.value({for (final m in MuscleGroup.values) m: 48}),
          ),
          skipAlertsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          plateauAlertsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          sessionsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          extraActivitiesStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          exercisesStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const WorkoutPlanScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('NEXT SUGGESTED SESSION'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Daily Meal Split'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text("THIS WEEK'S NUTRITION TARGET"), findsOneWidget);
    expect(find.text('Daily Meal Split'), findsOneWidget);
    expect(find.text('Breakfast'), findsOneWidget);
    expect(find.textContaining('g protein /'), findsOneWidget);
  });

  testWidgets('AlertsScreen displays pending plateau and skip alerts',
      (WidgetTester tester) async {
    final now = DateTime(2026, 3, 15);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileStreamProvider.overrideWith((ref) => Stream.value(null)),
          ledgersStreamProvider.overrideWith((ref) => Stream.value(const [])),
          recoverySettingsStreamProvider
              .overrideWith((ref) => Stream.value(const {})),
          plateauAlertsStreamProvider.overrideWith(
            (ref) => Stream.value([
              PlateauAlert(
                id: 'p1',
                muscleGroupOrLift: 'Bench Press',
                triggeredDate: now,
                status: PlateauAlertStatus.pendingConfirmation,
                isOvertraining: false,
                notes: 'No progress over 3 consecutive sessions.',
              ),
            ]),
          ),
          skipAlertsStreamProvider.overrideWith(
            (ref) => Stream.value([
              SkipAlert(
                id: 's1',
                muscleGroup: MuscleGroup.quads,
                consecutiveMisses: 2,
                triggeredDate: now,
                severity: SkipAlertSeverity.warning,
                missesLast7Days: 2,
                missRateLast14Days: 0.4,
              ),
            ]),
          ),
        ],
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const AlertsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PLATEAU & OVERTRAINING FLAGS'), findsOneWidget);
    expect(find.text('Plateau · Bench Press'), findsOneWidget);
    expect(find.text('BEHAVIORAL SKIP ALERTS'), findsOneWidget);
    expect(find.text('Avoidance · Quads'), findsOneWidget);
    expect(find.text('ROLLING VOLUME BALANCE (NON-SKIP)'), findsOneWidget);
  });

  test('FitxTheme uses Red primary and Amber secondary palette', () {
    final theme = FitxTheme.dark();
    expect(theme.colorScheme.primary, equals(const Color(0xFFB33030)));
    expect(theme.colorScheme.onPrimary, equals(FitxColors.textPrimary));
    expect(theme.colorScheme.secondary, equals(const Color(0xFFB8860B)));
    expect(theme.colorScheme.onSecondary, equals(FitxColors.background));
    expect(theme.colorScheme.error, equals(const Color(0xFFB8860B)));
    expect(FitxColors.primaryVariant, equals(const Color(0xFF8B1E1E)));
    expect(FitxColors.secondaryVariant, equals(const Color(0xFF8C6508)));
  });
}
