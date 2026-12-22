import 'package:cropdoctor_offline/core/models.dart';
import 'package:cropdoctor_offline/features/symptom/symptom_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('checkSymptoms', () {
    test('white powder reads powdery mildew, medium severity', () {
      final result = checkSymptoms(Crop.tomato, {Symptom.whitePowder});
      expect(result.issueEn, contains('Powdery mildew'));
      expect(result.severity, Severity.medium);
      expect(result.stepsEn, isNotEmpty);
      expect(result.stepsUr.length, result.stepsEn.length);
    });

    test('curled yellowing cotton reads cotton leaf curl, high', () {
      final result = checkSymptoms(Crop.cotton, {
        Symptom.curledLeaves,
        Symptom.yellowLeaves,
      });
      expect(result.issueEn, contains('Cotton leaf curl'));
      expect(result.severity, Severity.high);
    });

    test('same symptoms on wheat do not read cotton leaf curl', () {
      final result = checkSymptoms(Crop.wheat, {
        Symptom.curledLeaves,
        Symptom.yellowLeaves,
      });
      expect(result.issueEn, isNot(contains('Cotton')));
    });

    test('dark patches plus wilting on potato reads late blight, high', () {
      final result = checkSymptoms(Crop.potato, {
        Symptom.darkPatches,
        Symptom.wilting,
      });
      expect(result.issueEn, contains('Late blight'));
      expect(result.severity, Severity.high);
    });

    test('holes read insect feeding damage', () {
      final result = checkSymptoms(Crop.maize, {Symptom.holesInsects});
      expect(result.issueEn, contains('Insect'));
    });

    test('yellow leaves alone read nutrient shortage, low', () {
      final result = checkSymptoms(Crop.wheat, {Symptom.yellowLeaves});
      expect(result.issueEn, contains('Nutrient'));
      expect(result.severity, Severity.low);
    });

    test('brown spots on wheat read rust / leaf spot', () {
      final result = checkSymptoms(Crop.wheat, {Symptom.brownSpots});
      expect(result.issueEn, contains('rust'));
    });

    test('brown spots plus yellow on tomato read leaf spot disease', () {
      final result = checkSymptoms(Crop.tomato, {
        Symptom.brownSpots,
        Symptom.yellowLeaves,
      });
      expect(result.issueEn, contains('Leaf spot'));
    });

    test('wilting plus yellow reads root or water stress', () {
      final result = checkSymptoms(Crop.rice, {
        Symptom.wilting,
        Symptom.yellowLeaves,
      });
      expect(result.issueEn, contains('Root or water'));
    });

    test('yellowing wilting sugarcane reads red rot check, high', () {
      final result = checkSymptoms(Crop.sugarcane, {
        Symptom.yellowLeaves,
        Symptom.wilting,
      });
      expect(result.issueEn, contains('red rot'));
      expect(result.severity, Severity.high);
      expect(result.stepsUr.length, result.stepsEn.length);
    });

    test('holes plus stunting on sugarcane read borer damage', () {
      final result = checkSymptoms(Crop.sugarcane, {
        Symptom.holesInsects,
        Symptom.stuntedGrowth,
      });
      expect(result.issueEn, contains('borer'));
      expect(result.severity, Severity.medium);
    });

    test('dark patches plus stunting on sugarcane read smut check', () {
      final result = checkSymptoms(Crop.sugarcane, {
        Symptom.darkPatches,
        Symptom.stuntedGrowth,
      });
      expect(result.issueEn, contains('smut'));
      expect(result.severity, Severity.high);
    });

    test('brown spots plus yellow on onion read purple blotch', () {
      final result = checkSymptoms(Crop.onion, {
        Symptom.brownSpots,
        Symptom.yellowLeaves,
      });
      expect(result.issueEn, contains('purple blotch'));
      expect(result.stepsUr.length, result.stepsEn.length);
    });

    test('wilting yellowing onion reads basal rot check, high', () {
      final result = checkSymptoms(Crop.onion, {
        Symptom.wilting,
        Symptom.yellowLeaves,
      });
      expect(result.issueEn, contains('basal rot'));
      expect(result.severity, Severity.high);
    });

    test('curled stunted onion reads thrips, not a virus', () {
      final result = checkSymptoms(Crop.onion, {
        Symptom.curledLeaves,
        Symptom.stuntedGrowth,
      });
      expect(result.issueEn, contains('thrips'));
      expect(result.severity, Severity.medium);
    });

    test('sugarcane and onion labels round trip by name', () {
      expect(Crop.fromName('sugarcane'), Crop.sugarcane);
      expect(Crop.fromName('onion'), Crop.onion);
      expect(Crop.sugarcane.label(true), 'گنا');
      expect(Crop.onion.label(true), 'پیاز');
      expect(Crop.sugarcane.label(false), 'Sugarcane');
      expect(Crop.onion.label(false), 'Onion');
    });

    test('brown spots plus yellow on mustard read Alternaria blight', () {
      final result = checkSymptoms(Crop.mustard, {
        Symptom.brownSpots,
        Symptom.yellowLeaves,
      });
      expect(result.issueEn, contains('Alternaria'));
      expect(result.severity, Severity.medium);
      expect(result.stepsUr.length, result.stepsEn.length);
    });

    test('white powder on mustard reads white rust, not mildew', () {
      final result = checkSymptoms(Crop.mustard, {Symptom.whitePowder});
      expect(result.issueEn, contains('white rust'));
      expect(result.severity, Severity.medium);
    });

    test('holes plus curled leaves on mustard read aphid feeding', () {
      final result = checkSymptoms(Crop.mustard, {
        Symptom.holesInsects,
        Symptom.curledLeaves,
      });
      expect(result.issueEn, contains('aphid'));
      expect(result.severity, Severity.medium);
    });

    test('wilting yellowing gram reads wilt check, high', () {
      final result = checkSymptoms(Crop.gram, {
        Symptom.wilting,
        Symptom.yellowLeaves,
      });
      expect(result.issueEn, contains('Gram wilt'));
      expect(result.severity, Severity.high);
      expect(result.stepsUr.length, result.stepsEn.length);
    });

    test('brown spots plus dark patches on gram read Ascochyta', () {
      final result = checkSymptoms(Crop.gram, {
        Symptom.brownSpots,
        Symptom.darkPatches,
      });
      expect(result.issueEn, contains('Ascochyta'));
      expect(result.severity, Severity.high);
    });

    test('holes on gram read pod borer, not generic insect damage', () {
      final result = checkSymptoms(Crop.gram, {Symptom.holesInsects});
      expect(result.issueEn, contains('pod borer'));
      expect(result.severity, Severity.medium);
    });

    test('mustard and gram labels round trip by name', () {
      expect(Crop.fromName('mustard'), Crop.mustard);
      expect(Crop.fromName('gram'), Crop.gram);
      expect(Crop.mustard.label(true), 'سرسوں');
      expect(Crop.gram.label(true), 'چنا');
      expect(Crop.mustard.label(false), 'Mustard');
      expect(Crop.gram.label(false), 'Gram');
    });

    test('unmatched combination falls back honestly', () {
      final result = checkSymptoms(Crop.maize, {Symptom.curledLeaves});
      expect(result.issueEn, contains('General crop stress'));
      expect(result.stepsEn.join(' '), contains('agriculture office'));
    });

    test('many symptoms escalate severity', () {
      final result = checkSymptoms(Crop.wheat, {
        Symptom.yellowLeaves,
        Symptom.stuntedGrowth,
        Symptom.wilting,
        Symptom.curledLeaves,
      });
      // Base match is a low/medium rule; four symptoms must not stay low.
      expect(result.severity, isNot(Severity.low));
    });

    test('every result has Urdu issue and steps', () {
      for (final crop in Crop.values) {
        for (final symptom in Symptom.values) {
          final result = checkSymptoms(crop, {symptom});
          expect(result.issueUr, isNotEmpty);
          expect(result.stepsUr, isNotEmpty);
        }
      }
    });

    test('no rule prescribes a chemical brand or dose', () {
      final banned = ['ml per', 'gram per', 'spray with ', 'dosage'];
      for (final crop in Crop.values) {
        final result = checkSymptoms(crop, Symptom.values.toSet());
        final text = result.stepsEn.join(' ').toLowerCase();
        for (final phrase in banned) {
          expect(text, isNot(contains(phrase)), reason: '$crop: $phrase');
        }
      }
    });
  });
}
