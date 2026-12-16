import 'package:cropdoctor_offline/core/models.dart';
import 'package:cropdoctor_offline/data/repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppRepository> freshRepo([Map<String, Object> values = const {}]) {
    SharedPreferences.setMockInitialValues(values);
    return AppRepository.open();
  }

  group('AppRepository', () {
    test('starts empty with English selected', () async {
      final repo = await freshRepo();
      expect(repo.loadMandiEntries(), isEmpty);
      expect(repo.loadHistory(), isEmpty);
      expect(repo.urduSelected, isFalse);
    });

    test('language choice persists', () async {
      final repo = await freshRepo();
      await repo.setUrduSelected(true);
      expect(repo.urduSelected, isTrue);
      final reopened = await AppRepository.open();
      expect(reopened.urduSelected, isTrue);
    });

    test('mandi entries round-trip through storage', () async {
      final repo = await freshRepo();
      final entries = [
        MandiEntry(
          id: '1',
          crop: Crop.wheat,
          market: 'Sahiwal',
          pricePerMaund: 3600,
          date: DateTime(2026, 12, 16),
        ),
        MandiEntry(
          id: '2',
          crop: Crop.cotton,
          market: 'Multan',
          pricePerMaund: 8500.5,
          date: DateTime(2026, 12, 10),
          isSample: true,
        ),
      ];
      await repo.saveMandiEntries(entries);
      final loaded = repo.loadMandiEntries();
      expect(loaded.length, 2);
      expect(loaded.first.crop, Crop.wheat);
      expect(loaded.first.pricePerMaund, 3600);
      expect(loaded.last.isSample, isTrue);
      expect(loaded.last.date, DateTime(2026, 12, 10));
    });

    test('history records are added newest-first and can be cleared', () async {
      final repo = await freshRepo();
      await repo.addHistory(
        HistoryRecord(
          id: 'a',
          date: DateTime(2026, 12, 15),
          type: CheckType.leaf,
          resultEn: 'Looks healthy',
          resultUr: 'صحت مند لگتا ہے',
          score: 92,
        ),
      );
      await repo.addHistory(
        HistoryRecord(
          id: 'b',
          date: DateTime(2026, 12, 16),
          type: CheckType.symptom,
          resultEn: 'Powdery mildew (likely)',
          resultUr: 'سفوفی پھپھوندی (ممکنہ)',
          crop: Crop.tomato,
          severity: 'medium',
        ),
      );
      final loaded = repo.loadHistory();
      expect(loaded.length, 2);
      expect(loaded.first.id, 'b');
      expect(loaded.first.crop, Crop.tomato);
      expect(loaded.last.score, 92);

      await repo.clearHistory();
      expect(repo.loadHistory(), isEmpty);
    });

    test('corrupt stored data loads as empty instead of crashing', () async {
      final repo = await freshRepo({
        'mandi_entries_v1': 'not json',
        'history_v1': '{broken',
      });
      expect(repo.loadMandiEntries(), isEmpty);
      expect(repo.loadHistory(), isEmpty);
    });
  });
}
