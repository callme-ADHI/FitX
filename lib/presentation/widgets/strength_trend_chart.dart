import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/calc/unit_converter.dart';
import '../../domain/models/enums.dart';

class StrengthTrendChart extends StatelessWidget {
  const StrengthTrendChart({
    super.key,
    required this.points,
    required this.unitPreference,
    this.height = 170,
  });

  final List<({DateTime date, double e1RmKg})> points;
  final UnitPreference unitPreference;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text(
            'Log sets for this lift to plot e1RM progression',
            style: TextStyle(color: FitxColors.textMuted, fontSize: 12.5),
          ),
        ),
      );
    }

    final vals = points.map((p) => p.e1RmKg).toList();
    final minVal = vals.reduce(math.min);
    final maxVal = vals.reduce(math.max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: CustomPaint(
            painter: _StrengthPainter(points, minVal, maxVal),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Start: ${UnitConverter.formatWeight(points.first.e1RmKg, unitPreference)}',
              style: const TextStyle(color: FitxColors.textMuted, fontSize: 11),
            ),
            Text(
              '${FitxFormatters.shortDate(points.first.date)} → ${FitxFormatters.shortDate(points.last.date)}',
              style: const TextStyle(color: FitxColors.textMuted, fontSize: 11),
            ),
            Text(
              'Latest: ${UnitConverter.formatWeight(points.last.e1RmKg, unitPreference)}',
              style: const TextStyle(color: FitxColors.textPrimary, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }
}

class _StrengthPainter extends CustomPainter {
  _StrengthPainter(this.points, this.minVal, this.maxVal);

  final List<({DateTime date, double e1RmKg})> points;
  final double minVal;
  final double maxVal;

  @override
  void paint(Canvas canvas, Size size) {
    final span = math.max(2.5, maxVal - minVal);
    final padMin = minVal - span * 0.15;
    final padSpan = span * 1.3;

    double yFor(double val) {
      final norm = (val - padMin) / padSpan;
      return size.height - 12 - norm * (size.height - 24);
    }

    final gridPaint = Paint()
      ..color = FitxColors.borderSubtle
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = 12 + (size.height - 24) * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (points.length == 1) {
      canvas.drawCircle(
        Offset(size.width / 2, yFor(points.first.e1RmKg)),
        4.5,
        Paint()..color = FitxColors.accentSlate,
      );
      return;
    }

    final path = Path();
    final dotPaint = Paint()..color = FitxColors.textPrimary;
    for (var i = 0; i < points.length; i++) {
      final x = (i / (points.length - 1)) * size.width;
      final y = yFor(points[i].e1RmKg);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      canvas.drawCircle(Offset(x, y), 3.0, dotPaint);
    }

    final linePaint = Paint()
      ..color = FitxColors.accentSlate
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _StrengthPainter oldDelegate) =>
      oldDelegate.points != points;
}
