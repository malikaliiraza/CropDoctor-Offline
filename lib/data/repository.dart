import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/models.dart';

/// Local-only storage for CropDoctor Offline.
///
/// Mandi entries, check history and the language choice live in
/// SharedPreferences on this device. Nothing is uploaded anywhere.
class AppRepository {
  AppRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _mandiKey = 'mandi_entries_v1';
  static const _historyKey = 'history_v1';
  static const _fieldKey = 'field_activities_v1';
  static const _urduKey = 'urdu_selected';

  static Future<AppRepository> open() async {
    return AppRepository(await SharedPreferences.getInstance());
  }

  // Language -------------------------------------------------------------
  bool get urduSelected => _prefs.getBool(_urduKey) ?? false;

  Future<void> setUrduSelected(bool value) => _prefs.setBool(_urduKey, value);

  // Mandi diary ----------------------------------------------------------
  List<MandiEntry> loadMandiEntries() {
    final raw = _prefs.getString(_mandiKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<Object?>;
      return [
        for (final item in decoded)
          MandiEntry.fromJson((item as Map).cast<String, Object?>()),
      ];
    } on FormatException {
      return [];
    }
  }

  Future<void> saveMandiEntries(List<MandiEntry> entries) {
    return _prefs.setString(
      _mandiKey,
      jsonEncode([for (final e in entries) e.toJson()]),
    );
  }

  // History --------------------------------------------------------------
  List<HistoryRecord> loadHistory() {
    final raw = _prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<Object?>;
      return [
        for (final item in decoded)
          HistoryRecord.fromJson((item as Map).cast<String, Object?>()),
      ];
    } on FormatException {
      return [];
    }
  }

  Future<void> saveHistory(List<HistoryRecord> records) {
    return _prefs.setString(
      _historyKey,
      jsonEncode([for (final r in records) r.toJson()]),
    );
  }

  /// Adds one record to the front of the history, keeping the newest 100.
  Future<void> addHistory(HistoryRecord record) async {
    final records = [record, ...loadHistory()];
    await saveHistory(records.take(100).toList());
  }

  Future<void> clearHistory() => _prefs.remove(_historyKey);

  // Field log ------------------------------------------------------------
  List<FieldActivity> loadFieldActivities() {
    final raw = _prefs.getString(_fieldKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<Object?>;
      return [
        for (final item in decoded)
          FieldActivity.fromJson((item as Map).cast<String, Object?>()),
      ];
    } on FormatException {
      return [];
    }
  }

  Future<void> saveFieldActivities(List<FieldActivity> activities) {
    return _prefs.setString(
      _fieldKey,
      jsonEncode([for (final a in activities) a.toJson()]),
    );
  }
}
