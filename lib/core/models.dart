/// Shared data models for CropDoctor Offline.
///
/// Everything is stored on the device only. There is no account and no
/// server; these models are serialised to JSON in SharedPreferences.
library;

/// Crops covered by the symptom checker and the mandi diary.
enum Crop {
  wheat('Wheat', 'گندم'),
  cotton('Cotton', 'کپاس'),
  rice('Rice', 'چاول'),
  maize('Maize', 'مکئی'),
  tomato('Tomato', 'ٹماٹر'),
  potato('Potato', 'آلو'),
  sugarcane('Sugarcane', 'گنا'),
  onion('Onion', 'پیاز'),
  mustard('Mustard', 'سرسوں'),
  gram('Gram', 'چنا'),
  other('Other', 'دیگر');

  const Crop(this.en, this.ur);

  final String en;
  final String ur;

  String label(bool urdu) => urdu ? ur : en;

  static Crop fromName(String? name) {
    for (final crop in Crop.values) {
      if (crop.name == name) return crop;
    }
    return Crop.other;
  }
}

/// Symptoms a farmer can tick in the symptom checker.
enum Symptom {
  yellowLeaves('Yellow leaves', 'پتے پیلے'),
  brownSpots('Brown spots', 'بھورے دھبے'),
  whitePowder('White powder on leaves', 'پتوں پر سفید سفوف'),
  wilting('Wilting / drooping', 'مرجھانا'),
  curledLeaves('Curled leaves', 'پتے مڑے ہوئے'),
  holesInsects('Holes or insects', 'سوراخ یا کیڑے'),
  stuntedGrowth('Stunted growth', 'نشوونما رکی ہوئی'),
  darkPatches('Black / dark patches', 'کالے دھبے');

  const Symptom(this.en, this.ur);

  final String en;
  final String ur;

  String label(bool urdu) => urdu ? ur : en;
}

/// One mandi price the user entered themselves.
///
/// Prices are never fetched from the internet and never invented by the
/// app; every entry here was typed in by the user (or loaded as a clearly
/// labelled sample).
class MandiEntry {
  const MandiEntry({
    required this.id,
    required this.crop,
    required this.market,
    required this.pricePerMaund,
    required this.date,
    this.isSample = false,
  });

  final String id;
  final Crop crop;

  /// Free-text market (mandi) name, e.g. "Sahiwal".
  final String market;

  /// Price in Pakistani rupees per 40 kg maund.
  final double pricePerMaund;

  final DateTime date;

  /// True only for the optional, clearly labelled sample entries.
  final bool isSample;

  Map<String, Object?> toJson() => {
    'id': id,
    'crop': crop.name,
    'market': market,
    'price': pricePerMaund,
    'date': date.toIso8601String(),
    'sample': isSample,
  };

  factory MandiEntry.fromJson(Map<String, Object?> json) {
    return MandiEntry(
      id: json['id'] as String? ?? '',
      crop: Crop.fromName(json['crop'] as String?),
      market: json['market'] as String? ?? '',
      pricePerMaund: (json['price'] as num?)?.toDouble() ?? 0,
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      isSample: json['sample'] as bool? ?? false,
    );
  }
}

/// What kind of check a [HistoryRecord] came from.
enum CheckType { leaf, symptom }

/// One saved leaf or symptom check, kept in the local history.
class HistoryRecord {
  const HistoryRecord({
    required this.id,
    required this.date,
    required this.type,
    required this.resultEn,
    required this.resultUr,
    this.crop,
    this.score,
    this.severity,
  });

  final String id;
  final DateTime date;
  final CheckType type;

  /// Result title snapshot in both languages, so history reads correctly
  /// whichever language is selected later.
  final String resultEn;
  final String resultUr;

  final Crop? crop;

  /// Leaf health score (0-100) for leaf checks.
  final int? score;

  /// Severity label (Low/Medium/High) for symptom checks.
  final String? severity;

  String result(bool urdu) => urdu ? resultUr : resultEn;

  Map<String, Object?> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'type': type.name,
    'resultEn': resultEn,
    'resultUr': resultUr,
    'crop': crop?.name,
    'score': score,
    'severity': severity,
  };

  factory HistoryRecord.fromJson(Map<String, Object?> json) {
    return HistoryRecord(
      id: json['id'] as String? ?? '',
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      type: json['type'] == 'symptom' ? CheckType.symptom : CheckType.leaf,
      resultEn: json['resultEn'] as String? ?? '',
      resultUr: json['resultUr'] as String? ?? '',
      crop: json['crop'] == null
          ? null
          : Crop.fromName(json['crop'] as String?),
      score: (json['score'] as num?)?.toInt(),
      severity: json['severity'] as String?,
    );
  }
}


/// Kinds of field work a farmer can record in the field log.
enum ActivityType {
  sowing('Sowing', 'بوائی'),
  watering('Watering', 'پانی لگانا'),
  fertilizer('Fertilizer', 'کھاد'),
  spray('Spray', 'اسپرے'),
  weeding('Weeding', 'جڑی بوٹی صاف کرنا'),
  harvest('Harvest', 'کٹائی'),
  other('Other work', 'دیگر کام');

  const ActivityType(this.en, this.ur);

  final String en;
  final String ur;

  String label(bool urdu) => urdu ? ur : en;

  static ActivityType fromName(String? name) {
    for (final type in ActivityType.values) {
      if (type.name == name) return type;
    }
    return ActivityType.other;
  }
}

/// One piece of field work the farmer recorded themselves, for example
/// watering wheat on a date, with what it cost.
///
/// The app records only what the user types. It does not recommend when
/// to water, feed or spray, and it never names a product or dose.
class FieldActivity {
  const FieldActivity({
    required this.id,
    required this.crop,
    required this.type,
    required this.date,
    this.costRs = 0,
    this.note = '',
  });

  final String id;
  final Crop crop;
  final ActivityType type;
  final DateTime date;

  /// What the work cost, in rupees. Zero when the user leaves it blank.
  final double costRs;

  /// Optional free-text note, exactly as typed.
  final String note;

  Map<String, Object?> toJson() => {
    'id': id,
    'crop': crop.name,
    'type': type.name,
    'date': date.toIso8601String(),
    'cost': costRs,
    'note': note,
  };

  factory FieldActivity.fromJson(Map<String, Object?> json) {
    return FieldActivity(
      id: json['id'] as String? ?? '',
      crop: Crop.fromName(json['crop'] as String?),
      type: ActivityType.fromName(json['type'] as String?),
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      costRs: (json['cost'] as num?)?.toDouble() ?? 0,
      note: json['note'] as String? ?? '',
    );
  }
}
