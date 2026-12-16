import 'package:cropdoctor_offline/core/models.dart';
import 'package:cropdoctor_offline/features/mandi/price_predictor.dart';
import 'package:flutter_test/flutter_test.dart';

MandiEntry entry(int daysAgo, double price, {Crop crop = Crop.wheat}) {
  return MandiEntry(
    id: '$daysAgo-$price',
    crop: crop,
    market: 'Sahiwal',
    pricePerMaund: price,
    date: DateTime(2026, 12, 16).subtract(Duration(days: daysAgo)),
  );
}

void main() {
  group('computeTrend', () {
    test('no entries returns null', () {
      expect(computeTrend([]), isNull);
    });

    test('single entry: latest only, no estimate, no change', () {
      final trend = computeTrend([entry(0, 3600)])!;
      expect(trend.latest, 3600);
      expect(trend.changeVsPrevious, isNull);
      expect(trend.estimateIn7Days, isNull);
    });

    test('two entries: change shown, estimate still withheld', () {
      final trend = computeTrend([entry(7, 3400), entry(0, 3550)])!;
      expect(trend.changeVsPrevious, 150);
      expect(trend.estimateIn7Days, isNull);
      expect(trend.direction, TrendDirection.rising);
    });

    test('rising prices project a higher estimate', () {
      final trend = computeTrend([
        entry(21, 3200),
        entry(14, 3350),
        entry(7, 3500),
        entry(0, 3650),
      ])!;
      expect(trend.direction, TrendDirection.rising);
      expect(trend.estimateIn7Days, greaterThan(3650));
      // Perfectly linear data: +150/week, so estimate is 3800.
      expect(trend.estimateIn7Days, closeTo(3800, 1));
    });

    test('falling prices project a lower estimate', () {
      final trend = computeTrend([
        entry(21, 4000),
        entry(14, 3900),
        entry(7, 3800),
        entry(0, 3700),
      ])!;
      expect(trend.direction, TrendDirection.falling);
      expect(trend.estimateIn7Days, closeTo(3600, 1));
      expect(trend.changeVsPrevious, -100);
    });

    test('flat prices read flat with estimate near latest', () {
      final trend = computeTrend([
        entry(21, 3500),
        entry(14, 3510),
        entry(7, 3495),
        entry(0, 3505),
      ])!;
      expect(trend.direction, TrendDirection.flat);
      expect(trend.estimateIn7Days, closeTo(3505, 60));
    });

    test('entries are sorted by date regardless of input order', () {
      final trend = computeTrend([
        entry(0, 3650),
        entry(21, 3200),
        entry(7, 3500),
        entry(14, 3350),
      ])!;
      expect(trend.latest, 3650);
      expect(trend.changeVsPrevious, 150);
    });

    test('same-day entries do not crash and estimate equals latest', () {
      final trend = computeTrend([
        entry(0, 3400),
        entry(0, 3450),
        entry(0, 3500),
      ])!;
      expect(trend.estimateIn7Days, 3500);
      expect(trend.direction, TrendDirection.flat);
    });

    test('estimate never goes below zero', () {
      final trend = computeTrend([
        entry(21, 900),
        entry(14, 600),
        entry(7, 300),
        entry(0, 100),
      ])!;
      expect(trend.estimateIn7Days, greaterThanOrEqualTo(0));
    });
  });
}
