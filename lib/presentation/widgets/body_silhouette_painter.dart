import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../domain/models/enums.dart';

/// Deterministic anatomical state descriptor interpolated between fixed keyframes.
class _SilhouetteShape {
  const _SilhouetteShape({
    required this.shoulderHalf,
    required this.chestHalf,
    required this.waistHalf,
    required this.hipHalf,
    required this.thighHalf,
    required this.calfHalf,
    required this.armWidth,
  });

  final double shoulderHalf;
  final double chestHalf;
  final double waistHalf;
  final double hipHalf;
  final double thighHalf;
  final double calfHalf;
  final double armWidth;

  static _SilhouetteShape lerp(
    _SilhouetteShape a,
    _SilhouetteShape b,
    double t,
  ) {
    final clamped = t.clamp(0.0, 1.0);
    return _SilhouetteShape(
      shoulderHalf: lerpDouble(a.shoulderHalf, b.shoulderHalf, clamped)!,
      chestHalf: lerpDouble(a.chestHalf, b.chestHalf, clamped)!,
      waistHalf: lerpDouble(a.waistHalf, b.waistHalf, clamped)!,
      hipHalf: lerpDouble(a.hipHalf, b.hipHalf, clamped)!,
      thighHalf: lerpDouble(a.thighHalf, b.thighHalf, clamped)!,
      calfHalf: lerpDouble(a.calfHalf, b.calfHalf, clamped)!,
      armWidth: lerpDouble(a.armWidth, b.armWidth, clamped)!,
    );
  }
}

/// 2D deterministic vector body silhouette morph widget (Section 6).
/// Interpolates across 6 fixed silhouette states based on logged weight,
/// tape-estimated BF%, and FFMI vs starting stats — zero generative AI.
class BodySilhouetteMorph extends StatelessWidget {
  const BodySilhouetteMorph({
    super.key,
    required this.sex,
    required this.preset,
    required this.currentWeightKg,
    required this.startingWeightKg,
    this.currentBfPercent,
    this.ffmi,
    this.morphProgressOverride,
  });

  final Sex sex;
  final BodyTypePreset preset;
  final double currentWeightKg;
  final double startingWeightKg;
  final double? currentBfPercent;
  final double? ffmi;
  final double? morphProgressOverride;

  /// Computes deterministic index (0.0 .. 5.0) across the 6 fixed states:
  /// 0: Higher-BF / Untrained
  /// 1: Average Baseline
  /// 2: Lean / Defined
  /// 3: Athletic Balanced
  /// 4: Muscular / V-Taper
  /// 5: Peak Preset Physique (Muscular / Hourglass)
  double computeStatePosition() {
    if (morphProgressOverride != null) {
      return morphProgressOverride!.clamp(0.0, 5.0);
    }

    double base = 1.5;
    if (currentBfPercent != null) {
      final bf = currentBfPercent!;
      if (sex == Sex.male) {
        if (bf >= 26) {
          base = 0.3;
        } else if (bf >= 20) {
          base = 1.2;
        } else if (bf >= 15) {
          base = 2.4;
        } else if (bf >= 11) {
          base = 3.5;
        } else {
          base = 4.2;
        }
      } else {
        if (bf >= 34) {
          base = 0.3;
        } else if (bf >= 27) {
          base = 1.2;
        } else if (bf >= 22) {
          base = 2.5;
        } else if (bf >= 17) {
          base = 3.6;
        } else {
          base = 4.2;
        }
      }
    } else if (startingWeightKg > 0) {
      final relDelta = (startingWeightKg - currentWeightKg) / startingWeightKg;
      base = (1.5 + relDelta * 12.0).clamp(0.4, 3.5);
    }

    if (ffmi != null) {
      final bonus = sex == Sex.male
          ? ((ffmi! - 18.0) * 0.28).clamp(0.0, 1.3)
          : ((ffmi! - 15.5) * 0.28).clamp(0.0, 1.3);
      base = (base + bonus).clamp(0.0, 5.0);
    }
    return base;
  }

  @override
  Widget build(BuildContext context) {
    final pos = computeStatePosition();
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: FitxColors.borderSubtle),
            gradient: RadialGradient(
              colors: [
                FitxColors.primary.withValues(alpha: 0.09),
                const Color(0xFF101010),
              ],
              radius: 0.9,
            ),
          ),
          child: SizedBox(
            height: 204,
            width: 158,
            child: CustomPaint(
              painter: _BodySilhouettePainter(
                sex: sex,
                preset: preset,
                statePosition: pos,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Stage ${(pos + 1).toStringAsFixed(1)} / 6.0 · Deterministic vector',
          style: const TextStyle(
            color: FitxColors.textMuted,
            fontSize: 10.5,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

class _BodySilhouettePainter extends CustomPainter {
  _BodySilhouettePainter({
    required this.sex,
    required this.preset,
    required this.statePosition,
  });

  final Sex sex;
  final BodyTypePreset preset;
  final double statePosition;

  static const _maleStates = <_SilhouetteShape>[
    // 0: Higher central adiposity
    _SilhouetteShape(shoulderHalf: 33, chestHalf: 29, waistHalf: 30, hipHalf: 29, thighHalf: 15, calfHalf: 9.5, armWidth: 9.5),
    // 1: Average baseline
    _SilhouetteShape(shoulderHalf: 34, chestHalf: 27, waistHalf: 24, hipHalf: 25, thighHalf: 14, calfHalf: 9.0, armWidth: 9.5),
    // 2: Lean / toned
    _SilhouetteShape(shoulderHalf: 35, chestHalf: 27, waistHalf: 20, hipHalf: 23, thighHalf: 13.5, calfHalf: 9.0, armWidth: 10.0),
    // 3: Athletic
    _SilhouetteShape(shoulderHalf: 38, chestHalf: 30, waistHalf: 20.5, hipHalf: 24, thighHalf: 15, calfHalf: 10.0, armWidth: 11.5),
    // 4: Muscular V-Taper
    _SilhouetteShape(shoulderHalf: 42, chestHalf: 33, waistHalf: 20, hipHalf: 24.5, thighHalf: 16.5, calfHalf: 10.8, armWidth: 13.0),
    // 5: Peak Muscular / Bulk
    _SilhouetteShape(shoulderHalf: 44, chestHalf: 35, waistHalf: 21.5, hipHalf: 26, thighHalf: 18.0, calfHalf: 11.5, armWidth: 14.2),
  ];

  static const _femaleStates = <_SilhouetteShape>[
    // 0: Higher BF baseline
    _SilhouetteShape(shoulderHalf: 29, chestHalf: 26, waistHalf: 26, hipHalf: 33, thighHalf: 16, calfHalf: 9.5, armWidth: 8.5),
    // 1: Average baseline
    _SilhouetteShape(shoulderHalf: 29.5, chestHalf: 25, waistHalf: 21, hipHalf: 30, thighHalf: 14.5, calfHalf: 9.0, armWidth: 8.2),
    // 2: Lean / toned
    _SilhouetteShape(shoulderHalf: 30, chestHalf: 24.5, waistHalf: 17.5, hipHalf: 28, thighHalf: 13.8, calfHalf: 8.8, armWidth: 8.4),
    // 3: Athletic
    _SilhouetteShape(shoulderHalf: 32, chestHalf: 26, waistHalf: 18.0, hipHalf: 30, thighHalf: 15.2, calfHalf: 9.6, armWidth: 9.2),
    // 4: Glute-focus / Hourglass
    _SilhouetteShape(shoulderHalf: 33, chestHalf: 26.5, waistHalf: 17.2, hipHalf: 33.5, thighHalf: 16.8, calfHalf: 10.0, armWidth: 9.5),
    // 5: Peak Athletic Muscular
    _SilhouetteShape(shoulderHalf: 34.5, chestHalf: 27.5, waistHalf: 17.5, hipHalf: 34.5, thighHalf: 17.5, calfHalf: 10.5, armWidth: 10.2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final states = sex == Sex.male ? _maleStates : _femaleStates;
    final idx = statePosition.floor().clamp(0, states.length - 2);
    final t = statePosition - idx;
    var shape = _SilhouetteShape.lerp(states[idx], states[idx + 1], t);

    // Subtle deterministic preset emphasis
    if (preset == BodyTypePreset.vTaper) {
      shape = _SilhouetteShape(
        shoulderHalf: shape.shoulderHalf + 2.5,
        chestHalf: shape.chestHalf + 1.5,
        waistHalf: shape.waistHalf - 0.8,
        hipHalf: shape.hipHalf,
        thighHalf: shape.thighHalf,
        calfHalf: shape.calfHalf,
        armWidth: shape.armWidth + 0.6,
      );
    } else if (preset == BodyTypePreset.hourglass) {
      shape = _SilhouetteShape(
        shoulderHalf: shape.shoulderHalf,
        chestHalf: shape.chestHalf,
        waistHalf: shape.waistHalf - 1.0,
        hipHalf: shape.hipHalf + 2.5,
        thighHalf: shape.thighHalf + 1.0,
        calfHalf: shape.calfHalf,
        armWidth: shape.armWidth,
      );
    }

    final cx = size.width / 2;
    final scaleY = size.height / 200.0;
    final rimColor = Color.lerp(
      FitxColors.textSecondary,
      FitxColors.primary,
      (statePosition / 5.0).clamp(0.25, 0.95),
    )!;

    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF282222),
          FitxColors.surfaceElevated,
          Color(0xFF141414),
        ],
      ).createShader(Offset.zero & size);
    final strokePaint = Paint()
      ..color = rimColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65;

    // Subtle biometric calibration lines & center axis
    final guidePaint = Paint()
      ..color = FitxColors.borderSubtle
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(cx, 6), Offset(cx, size.height - 6), guidePaint);
    canvas.drawLine(
      Offset(12, 48 * scaleY),
      Offset(size.width - 12, 48 * scaleY),
      guidePaint,
    );
    canvas.drawLine(
      Offset(12, 88 * scaleY),
      Offset(size.width - 12, 88 * scaleY),
      guidePaint,
    );
    canvas.drawLine(
      Offset(12, 110 * scaleY),
      Offset(size.width - 12, 110 * scaleY),
      guidePaint,
    );

    // Head
    canvas.drawCircle(Offset(cx, 20 * scaleY), 12.5, fillPaint);
    canvas.drawCircle(Offset(cx, 20 * scaleY), 12.5, strokePaint);

    // Torso + legs unified silhouette path
    final body = Path()
      // Neck left -> shoulder left
      ..moveTo(cx - 7, 33 * scaleY)
      ..lineTo(cx - 9, 41 * scaleY)
      ..quadraticBezierTo(
        cx - shape.shoulderHalf * 0.7,
        42 * scaleY,
        cx - shape.shoulderHalf,
        50 * scaleY,
      )
      // Chest -> waist -> hip left
      ..quadraticBezierTo(
        cx - shape.chestHalf,
        68 * scaleY,
        cx - shape.waistHalf,
        88 * scaleY,
      )
      ..quadraticBezierTo(
        cx - shape.hipHalf,
        102 * scaleY,
        cx - shape.hipHalf * 0.96,
        112 * scaleY,
      )
      // Left outer leg down to ankle
      ..quadraticBezierTo(
        cx - (6 + shape.thighHalf * 1.45),
        134 * scaleY,
        cx - (7 + shape.calfHalf * 1.25),
        164 * scaleY,
      )
      ..lineTo(cx - (6 + shape.calfHalf * 0.65), 188 * scaleY)
      ..lineTo(cx - 5, 188 * scaleY)
      // Left inner leg up to crotch
      ..lineTo(cx - 3.5, 160 * scaleY)
      ..quadraticBezierTo(cx - 2.5, 134 * scaleY, cx, 116 * scaleY)
      // Right inner leg down to ankle
      ..quadraticBezierTo(cx + 2.5, 134 * scaleY, cx + 3.5, 160 * scaleY)
      ..lineTo(cx + 5, 188 * scaleY)
      ..lineTo(cx + (6 + shape.calfHalf * 0.65), 188 * scaleY)
      // Right outer leg up
      ..lineTo(cx + (7 + shape.calfHalf * 1.25), 164 * scaleY)
      ..quadraticBezierTo(
        cx + (6 + shape.thighHalf * 1.45),
        134 * scaleY,
        cx + shape.hipHalf * 0.96,
        112 * scaleY,
      )
      // Hip -> waist -> chest -> shoulder right
      ..quadraticBezierTo(
        cx + shape.hipHalf,
        102 * scaleY,
        cx + shape.waistHalf,
        88 * scaleY,
      )
      ..quadraticBezierTo(
        cx + shape.chestHalf,
        68 * scaleY,
        cx + shape.shoulderHalf,
        50 * scaleY,
      )
      ..quadraticBezierTo(
        cx + shape.shoulderHalf * 0.7,
        42 * scaleY,
        cx + 9,
        41 * scaleY,
      )
      ..lineTo(cx + 7, 33 * scaleY)
      ..close();

    // Left & Right Arms
    final leftArm = Path()
      ..moveTo(cx - shape.shoulderHalf + 1, 50 * scaleY)
      ..quadraticBezierTo(
        cx - shape.shoulderHalf - shape.armWidth,
        74 * scaleY,
        cx - shape.shoulderHalf - shape.armWidth * 0.55,
        105 * scaleY,
      )
      ..lineTo(cx - shape.shoulderHalf + 2.5, 105 * scaleY)
      ..lineTo(cx - shape.chestHalf + 1, 70 * scaleY)
      ..close();

    final rightArm = Path()
      ..moveTo(cx + shape.shoulderHalf - 1, 50 * scaleY)
      ..quadraticBezierTo(
        cx + shape.shoulderHalf + shape.armWidth,
        74 * scaleY,
        cx + shape.shoulderHalf + shape.armWidth * 0.55,
        105 * scaleY,
      )
      ..lineTo(cx + shape.shoulderHalf - 2.5, 105 * scaleY)
      ..lineTo(cx + shape.chestHalf - 1, 70 * scaleY)
      ..close();

    canvas.drawPath(leftArm, fillPaint);
    canvas.drawPath(leftArm, strokePaint);
    canvas.drawPath(rightArm, fillPaint);
    canvas.drawPath(rightArm, strokePaint);
    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _BodySilhouettePainter oldDelegate) =>
      oldDelegate.sex != sex ||
      oldDelegate.preset != preset ||
      oldDelegate.statePosition != statePosition;
}
