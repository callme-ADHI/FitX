import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/audio/radial_tick_player.dart';

/// Opt-in Nexus-style radial gesture navigation overlay.
/// Reused verbatim from Nexus's `radial_bubble_nav.dart` (150ms hold in bottom
/// 80px zone, 160° arc, drag-angle selection, haptics, arc animation),
/// populated with FitX's 6 top-level destinations and wired to FitX's providers.
class RadialNavOverlay extends ConsumerStatefulWidget {
  const RadialNavOverlay({
    super.key,
    this.onDestinationSelected,
  });

  final ValueChanged<int>? onDestinationSelected;

  @override
  ConsumerState<RadialNavOverlay> createState() => _RadialNavOverlayState();
}

class _RadialNavOverlayState extends ConsumerState<RadialNavOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _expandAnim;

  bool _active = false;
  Offset _centerPos = Offset.zero;
  int _selectedIndex = -1;

  // To track the initial touch and ensure it's a hold
  Offset? _initialTouchPos;
  bool _timerActive = false;

  final List<_NavTarget> _targets = [
    _NavTarget(icon: Icons.home_outlined, label: 'HOME'),
    _NavTarget(icon: Icons.layers_outlined, label: 'PLAN'),
    _NavTarget(icon: Icons.fitness_center_outlined, label: 'LOG'),
    _NavTarget(icon: Icons.show_chart_rounded, label: 'PROGRESS'),
    _NavTarget(icon: Icons.notifications_none_outlined, label: 'ALERTS'),
    _NavTarget(icon: Icons.person_outline, label: 'SETTINGS'),
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _expandAnim = CurvedAnimation(
      parent: _ctrl,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _timerActive = false;
    RadialTickPlayer.coolDown();
    _ctrl.dispose();
    super.dispose();
  }

  void _startTimer(Offset pos) {
    _initialTouchPos = pos;
    _timerActive = true;
    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      if (_timerActive && _initialTouchPos != null && !_active) {
        // Threshold met: Activate Nav
        final size = MediaQuery.of(context).size;
        setState(() {
          _active = true;
          ref.read(navActiveProvider.notifier).state = true;
          _centerPos = Offset(size.width / 2, size.height - 40);
          _selectedIndex = -1;
        });
        _ctrl.forward();
        final profile = ref.read(profileStreamProvider).valueOrNull;
        if (profile?.radialHapticsEnabled ?? true) {
          HapticFeedback.heavyImpact();
        }
        if (profile?.radialSoundEnabled ?? true) {
          RadialTickPlayer.warmUp();
        }
      }
    });
  }

  void _cancelTimer() {
    _timerActive = false;
    _initialTouchPos = null;
  }

  void _handleGlobalPointerDown(PointerDownEvent event) {
    final size = MediaQuery.of(context).size;
    // Only start timer if in the bottom trigger zone
    if (event.position.dy > size.height - 80) {
      _startTimer(event.position);
    }
  }

  void _handleGlobalPointerMove(PointerMoveEvent event) {
    if (!_active) {
      // If moving too much during the initial hold, cancel it
      if (_initialTouchPos != null) {
        if ((event.position - _initialTouchPos!).distance > 20) {
          _cancelTimer();
        }
      }
      return;
    }

    // Nav is active: Track selection
    final delta = event.position - _centerPos;
    final dist = delta.distance;

    if (dist < 50) {
      if (_selectedIndex != -1) setState(() => _selectedIndex = -1);
      return;
    }

    double angle = math.atan2(delta.dy, delta.dx) * 180 / math.pi;
    angle = (angle + 360) % 360;

    const arcWidth = 160.0;
    const startAngle = 270.0 - (arcWidth / 2);
    const endAngle = 270.0 + (arcWidth / 2);

    int newIndex = -1;
    if (angle >= startAngle && angle <= endAngle) {
      final relativePos = (angle - startAngle) / arcWidth;
      newIndex = (relativePos * _targets.length).floor();
      newIndex = newIndex.clamp(0, _targets.length - 1);
    }

    if (newIndex != _selectedIndex) {
      setState(() => _selectedIndex = newIndex);
      if (newIndex != -1) {
        final profile = ref.read(profileStreamProvider).valueOrNull;
        if (profile?.radialHapticsEnabled ?? true) {
          HapticFeedback.selectionClick();
        }
        if (profile?.radialSoundEnabled ?? true) {
          RadialTickPlayer.playTick();
        }
      }
    }
  }

  void _handleGlobalPointerUp(PointerUpEvent event) {
    _cancelTimer();

    if (!_active) return;

    if (ref.read(profileStreamProvider).valueOrNull?.radialSoundEnabled ??
        true) {
      RadialTickPlayer.coolDown();
    }
    if (_selectedIndex != -1) {
      final targetIndex = _selectedIndex;
      ref.read(pageIndexProvider.notifier).state = targetIndex;
      widget.onDestinationSelected?.call(targetIndex);
    }

    _ctrl.reverse().then((_) {
      if (mounted) {
        setState(() {
          _active = false;
          ref.read(navActiveProvider.notifier).state = false;
          _selectedIndex = -1;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final alertCount = ref.watch(activeAlertCountProvider);
    ref.watch(profileStreamProvider);

    return Positioned.fill(
      // The overlay is always there but only captures events when needed
      // behavior: HitTestBehavior.translucent allows underlying buttons to work
      child: Listener(
        onPointerDown: _handleGlobalPointerDown,
        onPointerMove: _handleGlobalPointerMove,
        onPointerUp: _handleGlobalPointerUp,
        behavior: HitTestBehavior.translucent,
        child: Stack(
          children: [
            if (_active) ...[
              // Dimmed backdrop
              FadeTransition(
                opacity: _ctrl,
                child: GestureDetector(
                  onVerticalDragUpdate: (_) {},
                  onHorizontalDragUpdate: (_) {},
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.75),
                  ),
                ),
              ),

              // Visual center hint
              Positioned(
                left: _centerPos.dx - 1,
                top: _centerPos.dy - 1,
                child: FadeTransition(
                  opacity: _ctrl,
                  child: Container(
                    width: 2,
                    height: 2,
                    decoration: const BoxDecoration(
                      color: Colors.white24,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),

              // Nav Items Arc
              AnimatedBuilder(
                animation: _expandAnim,
                builder: (context, child) {
                  return Stack(
                    children: List.generate(_targets.length, (i) {
                      const arcRad = 160.0 * (math.pi / 180);
                      const startRad = (270.0 - 80.0) * (math.pi / 180);
                      final angle =
                          startRad + (i + 0.5) * (arcRad / _targets.length);

                      // Smooth spring-like expansion
                      final radius = 170.0 * _expandAnim.value;
                      final dx = radius * math.cos(angle);
                      final dy = radius * math.sin(angle);

                      final isSelected = _selectedIndex == i;
                      final badgeCount = i == 4 ? alertCount : 0;

                      return Positioned(
                        left: _centerPos.dx + dx - 25,
                        top: _centerPos.dy + dy - 25,
                        child: _NavItem(
                          target: _targets[i],
                          isSelected: isSelected,
                          expandValue: _expandAnim.value,
                          badgeCount: badgeCount,
                        ),
                      );
                    }),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final _NavTarget target;
  final bool isSelected;
  final double expandValue;
  final int badgeCount;

  const _NavItem({
    required this.target,
    required this.isSelected,
    required this.expandValue,
    required this.badgeCount,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor =
        isSelected ? FitxColors.primary : FitxColors.textPrimary;

    return AnimatedScale(
      duration: const Duration(milliseconds: 200),
      scale: isSelected ? 1.25 : 1.0,
      curve: Curves.easeOutBack,
      child: Opacity(
        opacity: expandValue * (isSelected ? 1.0 : 0.65),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Badge.count(
              count: badgeCount,
              isLabelVisible: badgeCount > 0,
              backgroundColor: FitxColors.danger,
              textColor: FitxColors.background,
              child: Icon(
                target.icon,
                color: iconColor,
                size: 28,
              ),
            ),
            if (isSelected)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  target.label,
                  style: TextStyle(
                    color: iconColor,
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavTarget {
  final IconData icon;
  final String label;
  _NavTarget({required this.icon, required this.label});
}
