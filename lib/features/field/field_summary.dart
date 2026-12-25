import '../../core/models.dart';

/// Plain totals worked out from the farmer's own field log entries.
///
/// Everything here is arithmetic over what the user typed. Nothing is
/// estimated, recommended or fetched from anywhere.
class FieldSummary {
  const FieldSummary({
    required this.entryCount,
    required this.totalCostRs,
    required this.costByCrop,
    required this.daysSinceLastWatering,
  });

  final int entryCount;
  final double totalCostRs;

  /// Total recorded cost per crop, only for crops with a cost above zero.
  final Map<Crop, double> costByCrop;

  /// Whole days since the most recent watering entry, or null when no
  /// watering has been recorded. A watering dated in the future counts
  /// as today (0), never as a negative number.
  final int? daysSinceLastWatering;

  static FieldSummary from(List<FieldActivity> activities, {DateTime? now}) {
    final today = now ?? DateTime.now();
    var total = 0.0;
    final byCrop = <Crop, double>{};
    DateTime? lastWatering;
    for (final activity in activities) {
      if (activity.costRs > 0) {
        total += activity.costRs;
        byCrop[activity.crop] =
            (byCrop[activity.crop] ?? 0) + activity.costRs;
      }
      if (activity.type == ActivityType.watering &&
          (lastWatering == null || activity.date.isAfter(lastWatering))) {
        lastWatering = activity.date;
      }
    }
    int? days;
    if (lastWatering != null) {
      final start = DateTime(today.year, today.month, today.day);
      final watered = DateTime(
        lastWatering.year,
        lastWatering.month,
        lastWatering.day,
      );
      days = start.difference(watered).inDays;
      if (days < 0) days = 0;
    }
    return FieldSummary(
      entryCount: activities.length,
      totalCostRs: total,
      costByCrop: byCrop,
      daysSinceLastWatering: days,
    );
  }
}
