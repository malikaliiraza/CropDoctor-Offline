import '../../core/models.dart';

/// Trend estimate for the mandi diary.
///
/// The estimate is a simple linear regression over the prices the user
/// entered themselves, projected 7 days past the latest entry. It is not
/// a market forecast and the app never fetches or invents prices.

enum TrendDirection { rising, falling, flat }

class PriceTrend {
  const PriceTrend({
    required this.latest,
    required this.changeVsPrevious,
    required this.estimateIn7Days,
    required this.direction,
    required this.entryCount,
  });

  /// Most recent entered price (Rs. per 40 kg maund).
  final double latest;

  /// Latest minus the previous entry's price; null with a single entry.
  final double? changeVsPrevious;

  /// Regression estimate 7 days after the latest entry. Null until the
  /// user has at least 3 entries for the crop — the UI then honestly
  /// asks for more entries instead of guessing.
  final double? estimateIn7Days;

  final TrendDirection direction;
  final int entryCount;
}

/// Computes the trend for one crop's [entries] (any order).
/// Returns null when there are no entries.
PriceTrend? computeTrend(List<MandiEntry> entries) {
  if (entries.isEmpty) return null;
  final sorted = [...entries]..sort((a, b) => a.date.compareTo(b.date));
  final latest = sorted.last.pricePerMaund;
  final change = sorted.length >= 2
      ? latest - sorted[sorted.length - 2].pricePerMaund
      : null;

  double? estimate;
  var direction = TrendDirection.flat;

  if (sorted.length >= 3) {
    final firstDay = sorted.first.date;
    final xs = [
      for (final e in sorted) e.date.difference(firstDay).inHours / 24.0,
    ];
    final ys = [for (final e in sorted) e.pricePerMaund];
    final n = xs.length;
    final meanX = xs.reduce((a, b) => a + b) / n;
    final meanY = ys.reduce((a, b) => a + b) / n;

    var numerator = 0.0;
    var denominator = 0.0;
    for (var i = 0; i < n; i++) {
      numerator += (xs[i] - meanX) * (ys[i] - meanY);
      denominator += (xs[i] - meanX) * (xs[i] - meanX);
    }

    if (denominator == 0) {
      // All entries on the same day: no time trend to project.
      estimate = latest;
    } else {
      final slopePerDay = numerator / denominator;
      final intercept = meanY - slopePerDay * meanX;
      final projected = intercept + slopePerDay * (xs.last + 7);
      estimate = projected < 0 ? 0 : projected;

      // Direction only counts if the weekly move is meaningful (>2% of
      // the latest price), so tiny wiggles read as flat.
      final weeklyMove = slopePerDay * 7;
      if (latest > 0 && weeklyMove > latest * 0.02) {
        direction = TrendDirection.rising;
      } else if (latest > 0 && weeklyMove < -latest * 0.02) {
        direction = TrendDirection.falling;
      }
    }
  } else if (change != null && change != 0) {
    direction = change > 0 ? TrendDirection.rising : TrendDirection.falling;
  }

  return PriceTrend(
    latest: latest,
    changeVsPrevious: change,
    estimateIn7Days: estimate,
    direction: direction,
    entryCount: sorted.length,
  );
}
