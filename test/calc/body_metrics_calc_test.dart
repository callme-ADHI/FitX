import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:fitx/domain/calc/body_metrics_calc.dart';
import 'package:fitx/domain/calc/unit_converter.dart';
import 'package:fitx/domain/models/entities.dart';
import 'package:fitx/domain/models/enums.dart';

void main() {
  group('BodyMetricsCalc', () {
    test('Mifflin-St Jeor computes exact male and female BMR', () {
      // Male: 10*80 + 6.25*180 - 5*30 + 5 = 800 + 1125 - 150 + 5 = 1780
      final maleBmr = BodyMetricsCalc.calculateMifflinStJeorBmr(
        weightKg: 80,
        heightCm: 180,
        age: 30,
        sex: Sex.male,
      );
      expect(maleBmr, closeTo(1780.0, 0.01));

      // Female: 10*60 + 6.25*165 - 5*28 - 161 = 600 + 1031.25 - 140 - 161 = 1330.25
      final femaleBmr = BodyMetricsCalc.calculateMifflinStJeorBmr(
        weightKg: 60,
        heightCm: 165,
        age: 28,
        sex: Sex.female,
      );
      expect(femaleBmr, closeTo(1330.25, 0.01));
    });

    test('Switches to Katch-McArdle ONLY when tape-derived BF% is provided', () {
      final defaultBmr = BodyMetricsCalc.calculateBmr(
        weightKg: 80,
        heightCm: 180,
        age: 30,
        sex: Sex.male,
        measuredBodyFatPercent: null,
      );
      expect(defaultBmr.method, BmrMethod.mifflinStJeor);
      expect(defaultBmr.bmr, closeTo(1780.0, 0.01));

      // With 15% BF: LBM = 68 kg; Katch-McArdle = 370 + 21.6 * 68 = 1838.8
      final tapeBmr = BodyMetricsCalc.calculateBmr(
        weightKg: 80,
        heightCm: 180,
        age: 30,
        sex: Sex.male,
        measuredBodyFatPercent: 15.0,
      );
      expect(tapeBmr.method, BmrMethod.katchMcArdle);
      expect(tapeBmr.bmr, closeTo(1838.8, 0.01));
    });

    test('TDEE multipliers match Section 7 exact constants', () {
      const bmr = 1600.0;
      expect(
        BodyMetricsCalc.calculateTdee(
          bmr: bmr,
          activityLevel: ActivityLevel.sedentary,
        ),
        closeTo(1920.0, 0.01),
      );
      expect(
        BodyMetricsCalc.calculateTdee(
          bmr: bmr,
          activityLevel: ActivityLevel.light,
        ),
        closeTo(2200.0, 0.01),
      );
      expect(
        BodyMetricsCalc.calculateTdee(
          bmr: bmr,
          activityLevel: ActivityLevel.moderate,
        ),
        closeTo(2480.0, 0.01),
      );
      expect(
        BodyMetricsCalc.calculateTdee(
          bmr: bmr,
          activityLevel: ActivityLevel.very,
        ),
        closeTo(2760.0, 0.01),
      );
      expect(
        BodyMetricsCalc.calculateTdee(
          bmr: bmr,
          activityLevel: ActivityLevel.extra,
        ),
        closeTo(3040.0, 0.01),
      );
    });

    test('US Navy body fat % matches exact formula for male and female', () {
      double log10(num x) => math.log(x) / math.ln10;

      final maleExpected = 495.0 /
              (1.0324 -
                  0.19077 * log10(85.0 - 38.0) +
                  0.15456 * log10(178.0)) -
          450.0;
      final maleActual = BodyMetricsCalc.estimateBodyFatUsNavy(
        sex: Sex.male,
        heightCm: 178.0,
        waistCm: 85.0,
        neckCm: 38.0,
      );
      expect(maleActual, closeTo(maleExpected, 0.01));

      final femaleExpected = 495.0 /
              (1.29579 -
                  0.35004 * log10(72.0 + 96.0 - 32.0) +
                  0.22100 * log10(165.0)) -
          450.0;
      final femaleActual = BodyMetricsCalc.estimateBodyFatUsNavy(
        sex: Sex.female,
        heightCm: 165.0,
        waistCm: 72.0,
        neckCm: 32.0,
        hipCm: 96.0,
      );
      expect(femaleActual, closeTo(femaleExpected, 0.01));
    });

    test('Falls back to Relative Fat Mass (RFM) when neck is omitted', () {
      final res = BodyMetricsCalc.estimateBodyFatFromMeasurement(
        sex: Sex.male,
        heightCm: 180.0,
        measurement: MeasurementEntry(
          date: DateTime(2026, 1, 1),
          neckCm: null,
          waistCm: 80.0,
        ),
      );
      expect(res, isNotNull);
      expect(res!.method, BodyFatMethod.relativeFatMass);
      // 64 - 20 * (180 / 80) = 64 - 45 = 19%
      expect(res.bodyFatPercent, closeTo(19.0, 0.01));

      final femaleRfm = BodyMetricsCalc.estimateBodyFatRfm(
        sex: Sex.female,
        heightCm: 165.0,
        waistCm: 75.0,
      );
      // 76 - 20 * (165 / 75) = 76 - 44 = 32%
      expect(femaleRfm, closeTo(32.0, 0.01));
    });

    test('Unit conversions round-trip accurately', () {
      const kg = 82.5;
      final lb = UnitConverter.kgToLb(kg);
      expect(UnitConverter.lbToKg(lb), closeTo(kg, 0.001));

      const cm = 176.0;
      final inches = UnitConverter.cmToInches(cm);
      expect(UnitConverter.inchesToCm(inches), closeTo(cm, 0.001));
    });
  });
}
