import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fitx/app/providers.dart';
import 'package:fitx/app/router.dart';
import 'package:fitx/app/theme.dart';
import 'package:fitx/core/audio/radial_tick_player.dart';
import 'package:fitx/data/repositories/fitx_repository.dart';
import 'package:fitx/domain/models/entities.dart';
import 'package:fitx/domain/models/enums.dart';
import 'package:fitx/presentation/screens/alerts_screen.dart';
import 'package:fitx/presentation/screens/dashboard_screen.dart';
import 'package:fitx/presentation/screens/onboarding_body_screen.dart';
import 'package:fitx/presentation/screens/onboarding_goal_screen.dart';
import 'package:fitx/presentation/screens/progress_tracker_screen.dart';
import 'package:fitx/presentation/screens/settings_screen.dart';
import 'package:fitx/presentation/screens/workout_plan_screen.dart';
import 'package:fitx/presentation/screens/workout_session_screen.dart';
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

    await tester.scrollUntilVisible(
      find.text('Home'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Do you have access to a pull-up bar?'), findsNothing);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(find.text('Do you have access to a pull-up bar?'), findsOneWidget);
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
          cardioSessionsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          flexibilityLogsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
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

  testWidgets(
      'RadialNavOverlay emits tick sound and haptic click across icon changes and respects Settings toggles',
      (WidgetTester tester) async {
    final platformCalls = <MethodCall>[];
    final tickCalls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      platformCalls.add(call);
      return null;
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(RadialTickPlayer.channel, (call) async {
      tickCalls.add(call);
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(RadialTickPlayer.channel, null);
    });

    final start = DateTime(2026, 3, 1);
    final enabledProfile = UserProfile(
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
      radialHapticsEnabled: true,
      radialSoundEnabled: true,
    );

    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('radial_enabled'),
        overrides: [
          profileStreamProvider
              .overrideWith((ref) => Stream.value(enabledProfile)),
          skipAlertsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          plateauAlertsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const Scaffold(
            body: Stack(
              children: [
                Center(child: Text('Body')),
                RadialNavOverlay(),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    platformCalls.clear();
    tickCalls.clear();

    final g1 = await tester.startGesture(const Offset(400, 580));
    await tester.pump(const Duration(milliseconds: 170));
    await tester.pump(const Duration(milliseconds: 50));

    // Initial hold triggers heavyImpact vibration and pre-warms audio stream (no tick yet).
    expect(
      platformCalls.where((c) => c.method == 'HapticFeedback.vibrate').length,
      equals(1),
    );
    expect(tickCalls.where((c) => c.method == 'warmUp').length, equals(1));
    expect(tickCalls.where((c) => c.method == 'playTick'), isEmpty);

    // Move to PLAN (~230 deg) then straight UP (~270 deg -> PROGRESS)
    await g1.moveTo(const Offset(304, 445));
    await tester.pump(const Duration(milliseconds: 40));
    await g1.moveTo(const Offset(400, 400));
    await tester.pump(const Duration(milliseconds: 40));
    await g1.up();
    await tester.pumpAndSettle();

    expect(
      tickCalls.where((c) => c.method == 'playTick').length,
      equals(2),
    );
    expect(
      platformCalls
          .where(
            (c) =>
                c.method == 'HapticFeedback.vibrate' &&
                c.arguments == 'HapticFeedbackType.selectionClick',
          )
          .length,
      equals(2),
    );

    // Now test with both radial vibration & tick sound disabled.
    final disabledProfile = enabledProfile.copyWith(
      radialHapticsEnabled: false,
      radialSoundEnabled: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('radial_disabled'),
        overrides: [
          profileStreamProvider
              .overrideWith((ref) => Stream.value(disabledProfile)),
          skipAlertsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          plateauAlertsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const Scaffold(
            body: Stack(
              children: [
                Center(child: Text('Body')),
                RadialNavOverlay(),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    platformCalls.clear();
    tickCalls.clear();

    final g2 = await tester.startGesture(const Offset(400, 580));
    await tester.pump(const Duration(milliseconds: 170));
    await g2.moveTo(const Offset(304, 445));
    await tester.pump(const Duration(milliseconds: 40));
    await g2.up();
    await tester.pumpAndSettle();

    expect(platformCalls, isEmpty);
    expect(tickCalls, isEmpty);
  });

  testWidgets(
      'DashboardScreen renders hero adaptive session card, telemetry rings, macro bar & alerts',
      (WidgetTester tester) async {
    final start = DateTime(2026, 3, 1);
    final profile = UserProfile(
      id: 'u1',
      name: 'Alex',
      heightCm: 178,
      weightKg: 79.4,
      age: 27,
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
      dietType: DietType.highProtein,
      currentDailyCalories: 2300,
      createdDate: start,
    );
    final ledgers = [
      MuscleLedger(
        muscleGroup: MuscleGroup.shoulders,
        weekStartDate: start,
        completedSets: 8,
        targetSets: 16,
      ),
      MuscleLedger(
        muscleGroup: MuscleGroup.chest,
        weekStartDate: start,
        completedSets: 8,
        targetSets: 16,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileStreamProvider.overrideWith((ref) => Stream.value(profile)),
          goalStreamProvider.overrideWith((ref) => Stream.value(goal)),
          ledgersStreamProvider.overrideWith((ref) => Stream.value(ledgers)),
          recoverySettingsStreamProvider.overrideWith(
            (ref) => Stream.value({for (final m in MuscleGroup.values) m: 48}),
          ),
          skipAlertsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          plateauAlertsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          dailyStatusesStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          weightEntriesStreamProvider.overrideWith(
            (ref) => Stream.value([
              WeightEntry(date: start, weightKg: 81.0),
              WeightEntry(
                date: start.add(const Duration(days: 7)),
                weightKg: 79.4,
              ),
            ]),
          ),
          measurementsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          exercisesStreamProvider.overrideWith((ref) => Stream.value(const [])),
          sessionsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          cardioSessionsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          flexibilityLogsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          extraActivitiesStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          checkpointsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const DashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('FitX · Alex'), findsOneWidget);
    expect(find.text('WEEKLY DRIVE'), findsOneWidget);
    expect(find.text('CONSISTENCY'), findsOneWidget);
    expect(find.text("TODAY'S SESSION"), findsOneWidget);
    expect(find.text('Start Workout'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('7-DAY WEIGHT TRAJECTORY'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('DAILY FUEL'), findsWidgets);
    expect(find.text('Protein'), findsOneWidget);
    expect(find.text('Carbs'), findsOneWidget);
    expect(find.text('Fats'), findsOneWidget);
    expect(find.text('7-DAY WEIGHT TRAJECTORY'), findsOneWidget);
  });

  testWidgets(
      'ProgressTrackerScreen renders segmented tabs, biometric morph & route map/adjustment tabs',
      (WidgetTester tester) async {
    final start = DateTime(2026, 3, 1);
    final profile = UserProfile(
      id: 'u1',
      heightCm: 175,
      weightKg: 76.0,
      age: 29,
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
      goalType: GoalType.recomp,
      bodyTypePreset: BodyTypePreset.athletic,
      timelinePreference: TimelinePreference.sustainable,
      currentDailyCalories: 2450,
      createdDate: start,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileStreamProvider.overrideWith((ref) => Stream.value(profile)),
          goalStreamProvider.overrideWith((ref) => Stream.value(goal)),
          weightEntriesStreamProvider.overrideWith(
            (ref) => Stream.value([WeightEntry(date: start, weightKg: 77.2)]),
          ),
          measurementsStreamProvider.overrideWith(
            (ref) => Stream.value([
              MeasurementEntry(date: start, waistCm: 82, neckCm: 38),
            ]),
          ),
          sessionsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          cardioSessionsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          checkpointsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          adjustmentsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const ProgressTrackerScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Metrics'), findsOneWidget);
    expect(find.text('Route Map'), findsOneWidget);
    expect(find.text('Adjustments'), findsOneWidget);
    expect(find.textContaining('Deterministic vector'), findsOneWidget);

    await tester.tap(find.text('Route Map'));
    await tester.pumpAndSettle();
    expect(find.text('TRANSFORMATION ROUTE'), findsOneWidget);

    await tester.tap(find.text('Adjustments'));
    await tester.pumpAndSettle();
    expect(find.text('FEEDBACK-LOOP CONTROLLER'), findsOneWidget);
  });

  testWidgets('SettingsScreen exposes radial vibration and tick sound switches',
      (WidgetTester tester) async {
    final start = DateTime(2026, 3, 1);
    final profile = UserProfile(
      id: 'u1',
      heightCm: 175,
      weightKg: 76.0,
      age: 29,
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
      goalType: GoalType.maintain,
      bodyTypePreset: BodyTypePreset.athletic,
      timelinePreference: TimelinePreference.sustainable,
      currentDailyCalories: 2450,
      createdDate: start,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(_FakeFitxRepository()),
          profileStreamProvider.overrideWith((ref) => Stream.value(profile)),
          goalStreamProvider.overrideWith((ref) => Stream.value(goal)),
          measurementsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          recoverySettingsStreamProvider
              .overrideWith((ref) => Stream.value(const {})),
        ],
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Daily Calorie Intake'), findsOneWidget);
    expect(find.text('Radial Vibration (Haptics)'), findsOneWidget);
    expect(find.text('Radial Tick Sound'), findsOneWidget);

    // Open Daily Calorie Intake editor from Settings & verify live weeks preview
    await tester.tap(find.text('Daily Calorie Intake'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Weeks needed:'), findsOneWidget);
    await tester.tap(find.text('-100'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Weeks needed:'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Pull-Up Bar Available (Home)'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Pull-Up Bar Available (Home)'), findsOneWidget);
  });

  testWidgets(
      'Home shortcut -> non-Home tab -> Radial Nav HOME icon returns to Home',
      (WidgetTester tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(RadialTickPlayer.channel, (_) async => null);
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(RadialTickPlayer.channel, null);
    });

    await tester.pumpWidget(_buildRouterHarness());
    await tester.pumpAndSettle();

    expect(find.text('FitX · Alex'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    expect(container.read(pageIndexProvider), equals(0));

    // Tap Home's "Start Workout" shortcut -> jumps to /log without touching Radial Nav.
    await tester.scrollUntilVisible(
      find.text('Start Workout'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Start Workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Workout'));
    await tester.pumpAndSettle();

    expect(find.text('Workout Logger'), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
    expect(container.read(pageIndexProvider), equals(2));

    // Hold bottom trigger zone, drag to HOME (arc index 0 -> left-most slot), release.
    final gesture = await tester.startGesture(const Offset(400, 580));
    await tester.pump(const Duration(milliseconds: 170));
    await gesture.moveTo(const Offset(244, 493));
    await tester.pump(const Duration(milliseconds: 40));
    expect(find.text('HOME'), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Start Workout'), findsOneWidget);
    expect(find.text('Workout Logger'), findsNothing);
    expect(container.read(pageIndexProvider), equals(0));

    // Scroll back to header and test Alerts bell shortcut on Home -> /alerts -> Radial HOME icon.
    await tester.scrollUntilVisible(
      find.text('FitX · Alex'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open Alerts'));
    await tester.pumpAndSettle();

    expect(find.text('No active plateau, overtraining, or skip alerts right now.'),
        findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
    expect(container.read(pageIndexProvider), equals(4));

    final gesture2 = await tester.startGesture(const Offset(400, 580));
    await tester.pump(const Duration(milliseconds: 170));
    await gesture2.moveTo(const Offset(244, 493));
    await tester.pump(const Duration(milliseconds: 40));
    await gesture2.up();
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('FitX · Alex'), findsOneWidget);
    expect(container.read(pageIndexProvider), equals(0));
  });

  testWidgets(
      'Home shortcut -> non-Home tab -> system Back returns to Home and preserves nested branch back',
      (WidgetTester tester) async {
    await tester.pumpWidget(_buildRouterHarness());
    await tester.pumpAndSettle();

    expect(find.text('FitX · Alex'), findsOneWidget);

    // Shortcut Home -> Progress (/progress)
    await tester.tap(find.text('CONSISTENCY'));
    await tester.pumpAndSettle();
    expect(find.text('Progress'), findsOneWidget);

    // System Back on /progress returns to Home instead of exiting app.
    final handledFromProgress = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(handledFromProgress, isTrue);
    expect(find.text('FitX · Alex'), findsOneWidget);

    // Shortcut Home -> Plan (/plan) -> nested What-If Simulator (/plan/simulator)
    await tester.tap(find.text('DAILY FUEL').first);
    await tester.pumpAndSettle();
    expect(find.text('Workout & Nutrition Plan'), findsOneWidget);

    await tester.tap(find.text('What-If'));
    await tester.pumpAndSettle();
    expect(find.text('What-If Simulator'), findsOneWidget);

    // First Back pops nested simulator -> /plan; second Back returns to Home.
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Workout & Nutrition Plan'), findsOneWidget);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('FitX · Alex'), findsOneWidget);
  });

  testWidgets(
      'Home Extra shortcut opens Quick-Log over root and Back returns directly to Home',
      (WidgetTester tester) async {
    await tester.pumpWidget(_buildRouterHarness());
    await tester.pumpAndSettle();

    expect(find.text('FitX · Alex'), findsOneWidget);

    await tester.tap(find.byTooltip('Extra Activity Quick-Log'));
    await tester.pumpAndSettle();

    expect(find.text('Extra Activity Quick-Log'), findsOneWidget);

    // Tapping AppBar Back pops directly back to Home, not /log.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('FitX · Alex'), findsOneWidget);
    expect(find.text('Workout Logger'), findsNothing);
  });

  testWidgets(
      'DashboardScreen Chrono Dial shows active Overtraining and Skip alert cards',
      (WidgetTester tester) async {
    final start = DateTime(2026, 3, 1);
    final profile = UserProfile(
      id: 'u1',
      name: 'Alex',
      heightCm: 178,
      weightKg: 79.4,
      age: 27,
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
      goalType: GoalType.bulk,
      bodyTypePreset: BodyTypePreset.vTaper,
      timelinePreference: TimelinePreference.sustainable,
      currentDailyCalories: 2800,
      createdDate: start,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(_FakeFitxRepository()),
          profileStreamProvider.overrideWith((ref) => Stream.value(profile)),
          goalStreamProvider.overrideWith((ref) => Stream.value(goal)),
          ledgersStreamProvider.overrideWith((ref) => Stream.value(const [])),
          recoverySettingsStreamProvider
              .overrideWith((ref) => Stream.value(const {})),
          skipAlertsStreamProvider.overrideWith(
            (ref) => Stream.value([
              SkipAlert(
                id: 's1',
                muscleGroup: MuscleGroup.calves,
                consecutiveMisses: 3,
                triggeredDate: start,
                severity: SkipAlertSeverity.warning,
                missesLast7Days: 3,
              ),
            ]),
          ),
          plateauAlertsStreamProvider.overrideWith(
            (ref) => Stream.value([
              PlateauAlert(
                id: 'o1',
                muscleGroupOrLift: 'Bench Press',
                triggeredDate: start,
                status: PlateauAlertStatus.pendingConfirmation,
                isOvertraining: true,
                notes: 'Output dropped 12% with soreness.',
              ),
            ]),
          ),
          dailyStatusesStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          weightEntriesStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          measurementsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          exercisesStreamProvider.overrideWith((ref) => Stream.value(const [])),
          sessionsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          cardioSessionsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          flexibilityLogsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          extraActivitiesStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          checkpointsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const DashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Overtraining · Bench Press'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Overtraining · Bench Press'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Skip Pattern · Calves'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Skip Pattern · Calves'), findsOneWidget);
  });

  testWidgets(
      'OnboardingGoalScreen lets user customize calorie intake and updates weeks needed live',
      (WidgetTester tester) async {
    final start = DateTime(2026, 3, 1);
    final profile = UserProfile(
      id: 'u1',
      heightCm: 178,
      weightKg: 82.0,
      age: 28,
      sex: Sex.male,
      activityLevel: ActivityLevel.moderate,
      experienceLevel: ExperienceLevel.intermediate,
      trainingDaysPerWeek: 4,
      equipmentContext: EquipmentContext.gym,
      unitPreference: UnitPreference.metric,
      startDate: start,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(_FakeFitxRepository()),
          profileStreamProvider.overrideWith((ref) => Stream.value(profile)),
          goalStreamProvider.overrideWith((ref) => Stream.value(null)),
          measurementsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const OnboardingGoalScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Initialize FitX Plan'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('DAILY CALORIE INTAKE'), findsOneWidget);
    expect(find.text('Weeks Needed'), findsOneWidget);
    expect(find.text('Engine Default'), findsOneWidget);

    // Lower calories by 300 kcal (-100 x3) -> custom preference & shorter cut timeline
    await tester.tap(find.text('-100'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('-100'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('-100'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Reset Auto'), findsOneWidget);
  });

  testWidgets(
      'WorkoutSessionScreen Cardio mode estimates MET calories and flags >10% spike without blocking',
      (WidgetTester tester) async {
    final now = DateTime.now();
    final profile = UserProfile(
      id: 'u1',
      heightCm: 175,
      weightKg: 70.0,
      age: 26,
      sex: Sex.male,
      activityLevel: ActivityLevel.moderate,
      experienceLevel: ExperienceLevel.intermediate,
      trainingDaysPerWeek: 4,
      equipmentContext: EquipmentContext.home,
      unitPreference: UnitPreference.metric,
      startDate: now.subtract(const Duration(days: 14)),
    );
    final goal = Goal(
      id: 'g1',
      userId: 'u1',
      goalType: GoalType.stamina,
      bodyTypePreset: BodyTypePreset.athletic,
      timelinePreference: TimelinePreference.sustainable,
      currentDailyCalories: 2400,
      createdDate: now.subtract(const Duration(days: 14)),
    );
    final prevCardio = [
      CardioSession(
        id: 'c1',
        date: now.subtract(const Duration(days: 3)),
        type: CardioActivityType.walk,
        durationMinutes: 25,
        intensityZone: CardioIntensityZone.low,
        estimatedCaloriesBurned: 102,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(_FakeFitxRepository()),
          profileStreamProvider.overrideWith((ref) => Stream.value(profile)),
          goalStreamProvider.overrideWith((ref) => Stream.value(goal)),
          ledgersStreamProvider.overrideWith((ref) => Stream.value(const [])),
          recoverySettingsStreamProvider
              .overrideWith((ref) => Stream.value(const {})),
          sessionsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          cardioSessionsStreamProvider
              .overrideWith((ref) => Stream.value(prevCardio)),
          exercisesStreamProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const WorkoutSessionScreen(initialMode: 'cardio'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Complete & Save Cardio'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Default 35 min walk exceeds >10% over 30d max of 25 min -> spike flag shown!
    expect(find.textContaining('Single-session spike guardrail'), findsOneWidget);
    // Walk MET 3.5 * 70 kg * (35/60) = 142.9 -> ~143 kcal
    expect(find.textContaining('kcal'), findsWidgets);
    // Save button remains enabled (flags, never blocks!)
    final btn = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Complete & Save Cardio'),
    );
    expect(btn.onPressed, isNotNull);
  });

  testWidgets(
      'OnboardingGoalScreen handles goal, timeline, and focused target updates without build-time errors',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final start = DateTime(2026, 3, 1);
    final profile = UserProfile(
      id: 'u1',
      heightCm: 178,
      weightKg: 82.0,
      age: 28,
      sex: Sex.male,
      activityLevel: ActivityLevel.moderate,
      experienceLevel: ExperienceLevel.intermediate,
      trainingDaysPerWeek: 4,
      equipmentContext: EquipmentContext.gym,
      unitPreference: UnitPreference.metric,
      startDate: start,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(_FakeFitxRepository()),
          profileStreamProvider.overrideWith((ref) => Stream.value(profile)),
          goalStreamProvider.overrideWith((ref) => Stream.value(null)),
          measurementsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const OnboardingGoalScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('DAILY CALORIE INTAKE'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Focus the Daily Intake TextField, then switch Timeline & Goal while auto mode active
    final intakeField = find.widgetWithText(TextField, 'Daily Intake (kcal)');
    await tester.ensureVisible(intakeField);
    await tester.pumpAndSettle();
    await tester.tap(intakeField);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Aggressive'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aggressive'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Muscle Gain (Bulk)'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Muscle Gain (Bulk)'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Engine Default'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Engine Default'), findsOneWidget);
  });

  testWidgets(
      'SettingsScreen calorie dialog disposes TextEditingController cleanly inside GoRouter without _dependents.isEmpty crash',
      (WidgetTester tester) async {
    final fakeRepo = _FakeFitxRepository();
    await tester.pumpWidget(
      _buildRouterHarness(
        navStyle: NavStyle.standard,
        repoOverride: fakeRepo,
      ),
    );
    await tester.pumpAndSettle();

    // Verify Plan renders with zero RenderFlex overflow too
    await tester.tap(find.text('Plan').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();

    // Save flow with focused text input
    await tester.tap(find.text('Daily Calorie Intake'));
    await tester.pumpAndSettle();
    final dialogField = find.widgetWithText(TextField, 'Intake (kcal/day)');
    await tester.tap(dialogField);
    await tester.enterText(dialogField, '2150');
    await tester.pump();
    await tester.tap(find.text('Save Calories'));
    await tester.pumpAndSettle();
    expect(fakeRepo.lastCustomCalories, equals(2150.0));

    // Reset Auto flow
    await tester.tap(find.text('Daily Calorie Intake'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset Auto'));
    await tester.pumpAndSettle();
    expect(fakeRepo.resetCaloriesCalled, isTrue);

    // Cancel flow
    await tester.tap(find.text('Daily Calorie Intake'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  });

  testWidgets(
      'WorkoutPlanScreen toggles Weekly Plan and Monthly Plan (4 Wks) cleanly',
      (WidgetTester tester) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 2));
    final profile = UserProfile(
      id: 'u1',
      name: 'Alex',
      heightCm: 178,
      weightKg: 79.4,
      age: 27,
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
      dietType: DietType.highProtein,
      currentDailyCalories: 2300,
      createdDate: start,
    );
    final ledgers = [
      MuscleLedger(
        muscleGroup: MuscleGroup.shoulders,
        weekStartDate: start,
        completedSets: 4,
        targetSets: 16,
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
          repositoryProvider.overrideWithValue(_FakeFitxRepository()),
          profileStreamProvider.overrideWith((ref) => Stream.value(profile)),
          goalStreamProvider.overrideWith((ref) => Stream.value(goal)),
          ledgersStreamProvider.overrideWith((ref) => Stream.value(ledgers)),
          recoverySettingsStreamProvider.overrideWith(
            (ref) => Stream.value({for (final m in MuscleGroup.values) m: 48}),
          ),
          skipAlertsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          plateauAlertsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          sessionsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          cardioSessionsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          flexibilityLogsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          extraActivitiesStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          checkpointsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          measurementsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          exercisesStreamProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const WorkoutPlanScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Weekly Plan'), findsOneWidget);
    expect(find.text('Monthly Plan (4 Wks)'), findsOneWidget);
    expect(find.text('Rolling 7-Day Window'), findsOneWidget);

    await tester.tap(find.text('Monthly Plan (4 Wks)'));
    await tester.pumpAndSettle();

    expect(find.textContaining('4-Week Plan'), findsOneWidget);
    expect(find.text('4-Wk Volume'), findsOneWidget);
    expect(find.textContaining('120 sets'), findsOneWidget);
    expect(find.text('4-WEEK CONDITIONING & CARDIO TARGET'), findsOneWidget);
    expect(find.text('NEXT 4 WEEKLY CHECKPOINTS'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.textContaining('64 sets / 4 wks'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('64 sets / 4 wks'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Weekly Plan'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weekly Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Rolling 7-Day Window'), findsOneWidget);
  });

  testWidgets(
      'OnboardingGoalScreen shows honest Hybrid framing and rules when Hybrid Goal selected',
      (WidgetTester tester) async {
    final start = DateTime(2026, 3, 1);
    final profile = UserProfile(
      id: 'u1',
      heightCm: 178,
      weightKg: 78,
      age: 28,
      sex: Sex.male,
      activityLevel: ActivityLevel.moderate,
      experienceLevel: ExperienceLevel.intermediate,
      trainingDaysPerWeek: 4,
      equipmentContext: EquipmentContext.gym,
      unitPreference: UnitPreference.metric,
      startDate: start,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(_FakeFitxRepository()),
          profileStreamProvider.overrideWith((ref) => Stream.value(profile)),
          goalStreamProvider.overrideWith((ref) => Stream.value(null)),
          measurementsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const OnboardingGoalScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text(GoalType.hybrid.label),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(GoalType.hybrid.label));
    await tester.pumpAndSettle();

    expect(find.text('Hybrid Framing · Broad Capability'), findsOneWidget);
    expect(find.textContaining('≤3 cardio sessions/wk'), findsOneWidget);
    expect(find.textContaining('4–6 wks'), findsOneWidget);
  });

  testWidgets(
      'WorkoutSessionScreen surfaces post-workout Flexibility stretch sheet with bodyweight ROM gap and logs stretches',
      (WidgetTester tester) async {
    final now = DateTime.now();
    final fakeRepo = _FakeFitxRepository();
    final profile = UserProfile(
      id: 'u1',
      heightCm: 175,
      weightKg: 72,
      age: 26,
      sex: Sex.male,
      activityLevel: ActivityLevel.moderate,
      experienceLevel: ExperienceLevel.intermediate,
      trainingDaysPerWeek: 5,
      equipmentContext: EquipmentContext.home,
      unitPreference: UnitPreference.metric,
      startDate: now.subtract(const Duration(days: 7)),
    );
    final goal = Goal(
      id: 'g1',
      userId: 'u1',
      goalType: GoalType.hybrid,
      bodyTypePreset: BodyTypePreset.vTaper,
      timelinePreference: TimelinePreference.sustainable,
      currentDailyCalories: 2600,
      createdDate: now.subtract(const Duration(days: 7)),
    );
    final ledgers = [
      MuscleLedger(
        muscleGroup: MuscleGroup.chest,
        weekStartDate: now,
        completedSets: 0,
        targetSets: 14,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(fakeRepo),
          profileStreamProvider.overrideWith((ref) => Stream.value(profile)),
          goalStreamProvider.overrideWith((ref) => Stream.value(goal)),
          ledgersStreamProvider.overrideWith((ref) => Stream.value(ledgers)),
          recoverySettingsStreamProvider.overrideWith(
            (ref) => Stream.value({for (final m in MuscleGroup.values) m: 48}),
          ),
          sessionsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          cardioSessionsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          flexibilityLogsStreamProvider
              .overrideWith((ref) => Stream.value(const [])),
          exercisesStreamProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(
          theme: FitxTheme.dark(),
          home: const WorkoutSessionScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Bodyweight-only ROM gap'), findsOneWidget);
    await tester.tap(find.text('Stretch'));
    await tester.pumpAndSettle();

    expect(find.text('Stretch trained muscles? 2–4 min each'), findsOneWidget);
    expect(find.text('Required'), findsOneWidget);
    expect(find.textContaining('Bodyweight-only training lacks external load'),
        findsOneWidget);

    await tester.tap(find.text('Mark Done').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Stretches (1)'));
    await tester.pumpAndSettle();

    expect(fakeRepo.loggedFlexibilityCount, equals(1));
  });
}

class _FakeFitxRepository extends Fake implements FitxRepository {
  double? lastCustomCalories;
  bool resetCaloriesCalled = false;
  int loggedFlexibilityCount = 0;

  @override
  Future<void> runMaintenanceChecks({
    DateTime? nowOverride,
    bool forceWeeklyFeedbackCheck = false,
  }) async {}

  @override
  Future<void> updateCustomDailyCalories(double? calories) async {
    if (calories == null) {
      resetCaloriesCalled = true;
    } else {
      lastCustomCalories = calories;
    }
  }

  @override
  Future<void> logFlexibilityEntries(
    List<
            ({
              MuscleGroup muscleGroup,
              int durationSeconds,
              FlexibilityTechnique technique,
            })>
        entries, {
    DateTime? date,
  }) async {
    loggedFlexibilityCount += entries.length;
  }
}

Widget _buildRouterHarness({
  NavStyle navStyle = NavStyle.radial,
  _FakeFitxRepository? repoOverride,
}) {
  final start = DateTime(2026, 3, 1);
  final profile = UserProfile(
    id: 'u1',
    name: 'Alex',
    heightCm: 178,
    weightKg: 79.4,
    age: 27,
    sex: Sex.male,
    activityLevel: ActivityLevel.moderate,
    experienceLevel: ExperienceLevel.intermediate,
    trainingDaysPerWeek: 4,
    equipmentContext: EquipmentContext.gym,
    unitPreference: UnitPreference.metric,
    startDate: start,
    navStyle: navStyle,
  );
  final goal = Goal(
    id: 'g1',
    userId: 'u1',
    goalType: GoalType.cut,
    bodyTypePreset: BodyTypePreset.vTaper,
    timelinePreference: TimelinePreference.sustainable,
    dietType: DietType.highProtein,
    currentDailyCalories: 2300,
    createdDate: start,
  );
  final ledgers = [
    MuscleLedger(
      muscleGroup: MuscleGroup.shoulders,
      weekStartDate: start,
      completedSets: 8,
      targetSets: 16,
    ),
    MuscleLedger(
      muscleGroup: MuscleGroup.chest,
      weekStartDate: start,
      completedSets: 8,
      targetSets: 16,
    ),
  ];

  return ProviderScope(
    overrides: [
      repositoryProvider.overrideWithValue(repoOverride ?? _FakeFitxRepository()),
      profileStreamProvider.overrideWith((ref) => Stream.value(profile)),
      goalStreamProvider.overrideWith((ref) => Stream.value(goal)),
      ledgersStreamProvider.overrideWith((ref) => Stream.value(ledgers)),
      recoverySettingsStreamProvider.overrideWith(
        (ref) => Stream.value({for (final m in MuscleGroup.values) m: 48}),
      ),
      skipAlertsStreamProvider.overrideWith((ref) => Stream.value(const [])),
      plateauAlertsStreamProvider
          .overrideWith((ref) => Stream.value(const [])),
      dailyStatusesStreamProvider.overrideWith((ref) => Stream.value(const [])),
      weightEntriesStreamProvider.overrideWith(
        (ref) => Stream.value([WeightEntry(date: start, weightKg: 79.4)]),
      ),
      measurementsStreamProvider.overrideWith((ref) => Stream.value(const [])),
      exercisesStreamProvider.overrideWith((ref) => Stream.value(const [])),
      sessionsStreamProvider.overrideWith((ref) => Stream.value(const [])),
      cardioSessionsStreamProvider
          .overrideWith((ref) => Stream.value(const [])),
      flexibilityLogsStreamProvider
          .overrideWith((ref) => Stream.value(const [])),
      extraActivitiesStreamProvider
          .overrideWith((ref) => Stream.value(const [])),
      checkpointsStreamProvider.overrideWith((ref) => Stream.value(const [])),
      adjustmentsStreamProvider.overrideWith((ref) => Stream.value(const [])),
      nutritionTargetStreamProvider.overrideWith((ref) => Stream.value(null)),
    ],
    child: Consumer(
      builder: (context, ref, _) {
        return MaterialApp.router(
          theme: FitxTheme.dark(),
          routerConfig: ref.watch(goRouterProvider),
        );
      },
    ),
  );
}
