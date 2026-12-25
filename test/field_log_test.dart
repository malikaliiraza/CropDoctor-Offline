import 'package:cropdoctor_offline/app.dart';
import 'package:cropdoctor_offline/core/models.dart';
import 'package:cropdoctor_offline/data/repository.dart';
import 'package:cropdoctor_offline/features/field/field_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

FieldActivity activity({
  String id = '1',
  Crop crop = Crop.wheat,
  ActivityType type = ActivityType.watering,
  DateTime? date,
  double cost = 0,
  String note = '',
}) {
  return FieldActivity(
    id: id,
    crop: crop,
    type: type,
    date: date ?? DateTime(2026, 12, 20),
    costRs: cost,
    note: note,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FieldActivity model', () {
    test('json round trip keeps crop, type, date, cost and note', () {
      final original = activity(
        crop: Crop.mustard,
        type: ActivityType.fertilizer,
        date: DateTime(2026, 12, 18),
        cost: 12500,
        note: 'urea one bag',
      );
      final loaded = FieldActivity.fromJson(original.toJson());
      expect(loaded.crop, Crop.mustard);
      expect(loaded.type, ActivityType.fertilizer);
      expect(loaded.date, DateTime(2026, 12, 18));
      expect(loaded.costRs, 12500);
      expect(loaded.note, 'urea one bag');
    });

    test('unknown stored type loads as other work', () {
      final loaded = FieldActivity.fromJson({
        'id': 'x',
        'crop': 'wheat',
        'type': 'something-new',
        'date': '2026-12-01T00:00:00.000',
      });
      expect(loaded.type, ActivityType.other);
      expect(loaded.costRs, 0);
      expect(loaded.note, '');
    });
  });

  group('FieldSummary', () {
    test('totals cost overall and per crop, ignoring zero costs', () {
      final summary = FieldSummary.from([
        activity(id: '1', crop: Crop.wheat, cost: 2500),
        activity(
          id: '2',
          crop: Crop.wheat,
          type: ActivityType.fertilizer,
          cost: 12500,
        ),
        activity(id: '3', crop: Crop.cotton, type: ActivityType.spray),
      ], now: DateTime(2026, 12, 25));
      expect(summary.entryCount, 3);
      expect(summary.totalCostRs, 15000);
      expect(summary.costByCrop[Crop.wheat], 15000);
      expect(summary.costByCrop.containsKey(Crop.cotton), isFalse);
    });

    test('days since last watering uses the newest watering entry', () {
      final summary = FieldSummary.from([
        activity(id: '1', date: DateTime(2026, 12, 10)),
        activity(id: '2', date: DateTime(2026, 12, 20)),
        activity(
          id: '3',
          type: ActivityType.weeding,
          date: DateTime(2026, 12, 24),
        ),
      ], now: DateTime(2026, 12, 25));
      expect(summary.daysSinceLastWatering, 5);
    });

    test('no watering recorded gives null, future watering gives zero', () {
      final none = FieldSummary.from([
        activity(type: ActivityType.sowing),
      ], now: DateTime(2026, 12, 25));
      expect(none.daysSinceLastWatering, isNull);

      final future = FieldSummary.from([
        activity(date: DateTime(2026, 12, 28)),
      ], now: DateTime(2026, 12, 25));
      expect(future.daysSinceLastWatering, 0);
    });
  });

  group('field log storage', () {
    test('activities round trip through the repository', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = await AppRepository.open();
      expect(repo.loadFieldActivities(), isEmpty);
      await repo.saveFieldActivities([
        activity(id: 'a', cost: 2500, note: 'second watering'),
      ]);
      final loaded = repo.loadFieldActivities();
      expect(loaded.length, 1);
      expect(loaded.first.costRs, 2500);
      expect(loaded.first.note, 'second watering');
    });

    test('corrupt field log storage loads as empty', () async {
      SharedPreferences.setMockInitialValues({
        'field_activities_v1': 'not json',
      });
      final repo = await AppRepository.open();
      expect(repo.loadFieldActivities(), isEmpty);
    });
  });

  testWidgets('field log flow records work and shows the summary', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final repository = await AppRepository.open();
    tester.view.physicalSize = const Size(1100, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(CropDoctorApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('Field log'), findsOneWidget);
    await tester.tap(find.text('Field log'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No field work recorded yet'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Cost (Rs., optional)'),
      '2500',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Note (optional)'),
      'tube well run',
    );
    await tester.ensureVisible(find.text('Save to field log'));
    await tester.tap(find.text('Save to field log'));
    await tester.pumpAndSettle();

    expect(repository.loadFieldActivities().length, 1);
    expect(repository.loadFieldActivities().first.costRs, 2500);
    expect(find.textContaining('Total cost recorded: Rs. 2,500'), findsOneWidget);
    expect(find.textContaining('Last watering: today'), findsOneWidget);
    expect(find.textContaining('tube well run'), findsOneWidget);
  });

  testWidgets('invalid cost is refused and nothing is saved', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repository = await AppRepository.open();
    tester.view.physicalSize = const Size(1100, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(CropDoctorApp(repository: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Field log'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Cost (Rs., optional)'),
      '-500',
    );
    await tester.ensureVisible(find.text('Save to field log'));
    await tester.tap(find.text('Save to field log'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Cost must be a number'), findsOneWidget);
    expect(repository.loadFieldActivities(), isEmpty);
  });
}
