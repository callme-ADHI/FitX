import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/models/enums.dart';
import '../presentation/screens/alerts_screen.dart';
import '../presentation/screens/dashboard_screen.dart';
import '../presentation/screens/extra_activity_screen.dart';
import '../presentation/screens/onboarding_body_screen.dart';
import '../presentation/screens/onboarding_goal_screen.dart';
import '../presentation/screens/progress_tracker_screen.dart';
import '../presentation/screens/settings_screen.dart';
import '../presentation/screens/what_if_simulator_screen.dart';
import '../presentation/screens/workout_plan_screen.dart';
import '../presentation/screens/workout_session_screen.dart';
import '../presentation/widgets/fitx_bottom_nav_bar.dart';
import '../presentation/widgets/radial_bubble_nav.dart';
import 'providers.dart';
import 'theme.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _homeBranchKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final _planBranchKey = GlobalKey<NavigatorState>(debugLabel: 'plan');
final _logBranchKey = GlobalKey<NavigatorState>(debugLabel: 'log');
final _progressBranchKey = GlobalKey<NavigatorState>(debugLabel: 'progress');
final _alertsBranchKey = GlobalKey<NavigatorState>(debugLabel: 'alerts');
final _settingsBranchKey = GlobalKey<NavigatorState>(debugLabel: 'settings');

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(profileStreamProvider, (_, __) => notifyListeners());
    ref.listen(goalStreamProvider, (_, __) => notifyListeners());
  }
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/dashboard',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final profileAsync = ref.read(profileStreamProvider);
      final goalAsync = ref.read(goalStreamProvider);

      if (profileAsync.isLoading || goalAsync.isLoading) {
        return null;
      }

      final profile = profileAsync.valueOrNull;
      final goal = goalAsync.valueOrNull;
      final location = state.matchedLocation;
      final isEditOnboarding = state.uri.queryParameters['edit'] == 'true';

      if (profile == null) {
        return location == '/onboarding/body' ? null : '/onboarding/body';
      }
      if (goal == null) {
        return location == '/onboarding/goal' ? null : '/onboarding/goal';
      }
      if (!isEditOnboarding && location.startsWith('/onboarding')) {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding/body',
        builder: (context, state) => OnboardingBodyScreen(
          isEditMode: state.uri.queryParameters['edit'] == 'true',
        ),
      ),
      GoRoute(
        path: '/onboarding/goal',
        builder: (context, state) => OnboardingGoalScreen(
          isEditMode: state.uri.queryParameters['edit'] == 'true',
        ),
      ),
      GoRoute(
        path: '/extra',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ExtraActivityScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _FitxShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          // 0: Home (Dashboard)
          StatefulShellBranch(
            navigatorKey: _homeBranchKey,
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          // 1: Plan (Workout Plan + nested What-If Simulator)
          StatefulShellBranch(
            navigatorKey: _planBranchKey,
            routes: [
              GoRoute(
                path: '/plan',
                builder: (context, state) => const WorkoutPlanScreen(),
                routes: [
                  GoRoute(
                    path: 'simulator',
                    builder: (context, state) => const WhatIfSimulatorScreen(),
                  ),
                ],
              ),
            ],
          ),
          // 2: Log (Workout Session Logger + nested Extra Activity Quick-Log)
          StatefulShellBranch(
            navigatorKey: _logBranchKey,
            routes: [
              GoRoute(
                path: '/log',
                builder: (context, state) => WorkoutSessionScreen(
                  initialMode: state.uri.queryParameters['mode'],
                  manualPick: state.uri.queryParameters['pick'] == 'true',
                ),
                routes: [
                  GoRoute(
                    path: 'extra',
                    builder: (context, state) => const ExtraActivityScreen(),
                  ),
                ],
              ),
            ],
          ),
          // 3: Progress (Metrics + Transformation Map + Adjustment Log tabs)
          StatefulShellBranch(
            navigatorKey: _progressBranchKey,
            routes: [
              GoRoute(
                path: '/progress',
                builder: (context, state) => ProgressTrackerScreen(
                  initialTabIndex:
                      int.tryParse(state.uri.queryParameters['tab'] ?? '0') ?? 0,
                ),
              ),
            ],
          ),
          // 4: Alerts (Dedicated Plateau / Skip / Overtraining / Imbalance tab)
          StatefulShellBranch(
            navigatorKey: _alertsBranchKey,
            routes: [
              GoRoute(
                path: '/alerts',
                builder: (context, state) => const AlertsScreen(),
              ),
            ],
          ),
          // 5: Settings / Profile
          StatefulShellBranch(
            navigatorKey: _settingsBranchKey,
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _FitxShellScaffold extends ConsumerStatefulWidget {
  const _FitxShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<_FitxShellScaffold> createState() => _FitxShellScaffoldState();
}

class _FitxShellScaffoldState extends ConsumerState<_FitxShellScaffold> {
  bool _maintenanceTriggered = false;

  @override
  void initState() {
    super.initState();
    _schedulePageIndexSync();
  }

  @override
  void didUpdateWidget(covariant _FitxShellScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.navigationShell.currentIndex !=
        widget.navigationShell.currentIndex) {
      _schedulePageIndexSync();
    }
  }

  void _schedulePageIndexSync() {
    final shellIndex = widget.navigationShell.currentIndex;
    if (ref.read(pageIndexProvider) == shellIndex) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final latestIndex = widget.navigationShell.currentIndex;
      if (ref.read(pageIndexProvider) != latestIndex) {
        ref.read(pageIndexProvider.notifier).state = latestIndex;
      }
    });
  }

  void _goToBranch(int index) {
    final safeIdx = index.clamp(0, 5);
    widget.navigationShell.goBranch(
      safeIdx,
      initialLocation: safeIdx == widget.navigationShell.currentIndex,
    );
  }

  void _selectBranch(int index) {
    final safeIdx = index.clamp(0, 5);
    _goToBranch(safeIdx);
    if (ref.read(pageIndexProvider) != safeIdx) {
      ref.read(pageIndexProvider.notifier).state = safeIdx;
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileStreamProvider);
    final goalAsync = ref.watch(goalStreamProvider);
    final alertCount = ref.watch(activeAlertCountProvider);

    // Sync radial overlay pageIndexProvider changes -> GoRouter shell branch
    ref.listen<int>(pageIndexProvider, (previous, next) {
      if (next != widget.navigationShell.currentIndex) {
        _goToBranch(next);
      }
    });

    if (profileAsync.isLoading || goalAsync.isLoading) {
      return const Scaffold(
        backgroundColor: FitxColors.background,
        body: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: FitxColors.primary,
            ),
          ),
        ),
      );
    }

    if (!_maintenanceTriggered &&
        profileAsync.valueOrNull != null &&
        goalAsync.valueOrNull != null) {
      _maintenanceTriggered = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(repositoryProvider).runMaintenanceChecks();
      });
    }

    final navStyle =
        profileAsync.valueOrNull?.navStyle ?? NavStyle.standard;
    final isRadial = navStyle == NavStyle.radial;
    final currentIndex = widget.navigationShell.currentIndex;

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && widget.navigationShell.currentIndex != 0) {
          _selectBranch(0);
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: widget.navigationShell),
            if (isRadial) ...[
              Positioned(
                left: 0,
                right: 0,
                bottom: MediaQuery.of(context).padding.bottom + 8,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: FitxColors.surface.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: FitxColors.border),
                      ),
                      child: const Text(
                        'HOLD & DRAG BOTTOM TO NAVIGATE',
                        style: TextStyle(
                          color: FitxColors.textMuted,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              RadialNavOverlay(onDestinationSelected: _selectBranch),
            ],
          ],
        ),
        bottomNavigationBar: isRadial
            ? null
            : FitxBottomNavBar(
                currentIndex: currentIndex,
                activeAlertCount: alertCount,
                onTap: _selectBranch,
              ),
      ),
    );
  }
}
