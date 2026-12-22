import 'package:cropdoctor_offline/app.dart';
import 'package:cropdoctor_offline/data/repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppRepository> pumpApp(
  WidgetTester tester, {
  Map<String, Object> values = const {},
}) async {
  SharedPreferences.setMockInitialValues(values);
  final repository = await AppRepository.open();
  tester.view.physicalSize = const Size(1100, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(CropDoctorApp(repository: repository));
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets('home loads with all four features and the honest note', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('CropDoctor Offline'), findsWidgets);
    expect(find.text('Leaf colour check'), findsOneWidget);
    expect(find.text('Symptom checker'), findsOneWidget);
    expect(find.text('Mandi price diary'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.textContaining('does not use AI'), findsOneWidget);
  });

  testWidgets('language toggle switches the UI to Urdu', (tester) async {
    final repository = await pumpApp(tester);
    await tester.tap(find.text('اردو'));
    await tester.pumpAndSettle();
    expect(find.text('پتے کے رنگ کی جانچ'), findsOneWidget);
    expect(repository.urduSelected, isTrue);
  });

  testWidgets('sample leaf check shows a result and saves history', (
    tester,
  ) async {
    final repository = await pumpApp(tester);
    await tester.tap(find.text('Leaf colour check'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sample: healthy'));
    await tester.pumpAndSettle();

    expect(find.text('Looks healthy'), findsOneWidget);
    expect(find.textContaining('indication from colours only'), findsOneWidget);
    expect(find.textContaining('Sample leaf'), findsOneWidget);
    expect(repository.loadHistory().length, 1);
    expect(repository.loadHistory().first.score, isNotNull);
  });

  testWidgets('yellowing sample shows yellowing stress', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Leaf colour check'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sample: yellowing'));
    await tester.pumpAndSettle();
    expect(find.text('Yellowing stress'), findsOneWidget);
  });

  testWidgets('symptom flow returns a likely issue with steps', (tester) async {
    final repository = await pumpApp(tester);
    await tester.tap(find.text('Symptom checker'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('White powder on leaves'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Check symptoms'));
    await tester.tap(find.text('Check symptoms'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Powdery mildew'), findsOneWidget);
    expect(find.textContaining('Chemical caution'), findsOneWidget);
    expect(repository.loadHistory().length, 1);
  });

  testWidgets('sugarcane and onion are offered and sugarcane flow works', (
    tester,
  ) async {
    final repository = await pumpApp(tester);
    await tester.tap(find.text('Symptom checker'));
    await tester.pumpAndSettle();

    expect(find.text('Sugarcane'), findsOneWidget);
    expect(find.text('Onion'), findsOneWidget);

    await tester.tap(find.text('Sugarcane'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Yellow leaves'));
    await tester.tap(find.text('Yellow leaves'));
    await tester.ensureVisible(find.text('Wilting / drooping'));
    await tester.tap(find.text('Wilting / drooping'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Check symptoms'));
    await tester.tap(find.text('Check symptoms'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.textContaining('Sugarcane red rot'),
      200,
    );
    expect(find.textContaining('Sugarcane red rot'), findsOneWidget);
    expect(repository.loadHistory().first.crop?.name, 'sugarcane');
    expect(repository.loadHistory().first.resultEn, contains('red rot'));
  });

  testWidgets('mustard and gram are offered and gram flow works', (
    tester,
  ) async {
    final repository = await pumpApp(tester);
    await tester.tap(find.text('Symptom checker'));
    await tester.pumpAndSettle();

    expect(find.text('Mustard'), findsOneWidget);
    expect(find.text('Gram'), findsOneWidget);

    await tester.tap(find.text('Gram'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Yellow leaves'));
    await tester.tap(find.text('Yellow leaves'));
    await tester.ensureVisible(find.text('Wilting / drooping'));
    await tester.tap(find.text('Wilting / drooping'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Check symptoms'));
    await tester.tap(find.text('Check symptoms'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.textContaining('Gram wilt'), 200);
    expect(find.textContaining('Gram wilt'), findsOneWidget);
    expect(repository.loadHistory().first.crop?.name, 'gram');
    expect(repository.loadHistory().first.resultEn, contains('Gram wilt'));
  });

  testWidgets('symptom check with nothing ticked asks for a symptom', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Symptom checker'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Check symptoms'));
    await tester.tap(find.text('Check symptoms'));
    await tester.pumpAndSettle();
    expect(find.text('Tick at least one symptom first.'), findsOneWidget);
  });

  testWidgets('mandi diary starts empty and accepts a real entry', (
    tester,
  ) async {
    final repository = await pumpApp(tester);
    await tester.tap(find.text('Mandi price diary'));
    await tester.pumpAndSettle();

    expect(find.textContaining('No prices yet'), findsOneWidget);
    expect(find.textContaining('never invents'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Market (mandi) name'),
      'Sahiwal',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Price (Rs. per 40 kg maund)'),
      '3600',
    );
    await tester.ensureVisible(find.text('Add entry'));
    await tester.tap(find.text('Add entry'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Sahiwal'), findsWidgets);
    expect(find.textContaining('3,600'), findsWidgets);
    expect(find.textContaining('Add at least 3 entries'), findsOneWidget);
    expect(repository.loadMandiEntries().length, 1);
  });

  testWidgets('sample mandi entries are labelled and show an estimate', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Mandi price diary'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Load sample entries (for trying)'));
    await tester.tap(find.text('Load sample entries (for trying)'));
    await tester.pumpAndSettle();

    expect(find.text('Sample'), findsWidgets);
    expect(find.textContaining('Estimate in 7 days'), findsOneWidget);
  });

  testWidgets('history starts empty', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No checks saved yet'), findsOneWidget);
  });
}
