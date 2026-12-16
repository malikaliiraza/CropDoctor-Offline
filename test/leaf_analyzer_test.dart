import 'dart:typed_data';

import 'package:cropdoctor_offline/features/leaf/leaf_analyzer.dart';
import 'package:cropdoctor_offline/features/leaf/sample_leaves.dart';
import 'package:flutter_test/flutter_test.dart';

/// Builds a solid-colour RGBA buffer, optionally mixing two colours.
Uint8List buffer(
  int width,
  int height,
  (int, int, int) main, {
  (int, int, int)? second,
  double secondFraction = 0,
}) {
  final rgba = Uint8List(width * height * 4);
  final secondCount = (width * height * secondFraction).round();
  for (var i = 0; i < width * height; i++) {
    final colour = i < secondCount && second != null ? second : main;
    rgba[i * 4] = colour.$1;
    rgba[i * 4 + 1] = colour.$2;
    rgba[i * 4 + 2] = colour.$3;
    rgba[i * 4 + 3] = 255;
  }
  return rgba;
}

const green = (46, 140, 52);
const yellow = (198, 178, 62);
const brown = (150, 92, 42);
const dark = (36, 28, 24);
const white = (250, 250, 248);

void main() {
  group('analyzeLeafPixels', () {
    test('mostly green leaf reads healthy with a high score', () {
      final result = analyzeLeafPixels(buffer(40, 40, green), 40, 40);
      expect(result.category, LeafCategory.healthy);
      expect(result.score, greaterThanOrEqualTo(90));
      expect(result.healthyGreen, closeTo(1, 0.01));
    });

    test('mostly yellow leaf reads yellowing stress', () {
      final result = analyzeLeafPixels(
        buffer(40, 40, yellow, second: green, secondFraction: 0.3),
        40,
        40,
      );
      expect(result.category, LeafCategory.yellowingStress);
      expect(result.yellowing, greaterThan(0.6));
      expect(result.score, lessThan(70));
    });

    test('brown areas read brown-spot stress', () {
      final result = analyzeLeafPixels(
        buffer(40, 40, green, second: brown, secondFraction: 0.35),
        40,
        40,
      );
      expect(result.category, LeafCategory.brownSpotStress);
      expect(result.brownDry, closeTo(0.35, 0.02));
    });

    test('dark patches read dark-spot stress', () {
      final result = analyzeLeafPixels(
        buffer(40, 40, green, second: dark, secondFraction: 0.3),
        40,
        40,
      );
      expect(result.category, LeafCategory.darkSpotStress);
      expect(result.darkSpots, closeTo(0.3, 0.02));
    });

    test('all-white photo is unclear, not healthy', () {
      final result = analyzeLeafPixels(buffer(40, 40, white), 40, 40);
      expect(result.category, LeafCategory.unclear);
      expect(result.countedFraction, 0);
    });

    test('tiny leaf on white background is unclear', () {
      final result = analyzeLeafPixels(
        buffer(40, 40, white, second: green, secondFraction: 0.05),
        40,
        40,
      );
      expect(result.category, LeafCategory.unclear);
    });

    test('white background is ignored in the ratios', () {
      final result = analyzeLeafPixels(
        buffer(40, 40, white, second: green, secondFraction: 0.5),
        40,
        40,
      );
      expect(result.category, LeafCategory.healthy);
      expect(result.healthyGreen, closeTo(1, 0.01));
      expect(result.countedFraction, closeTo(0.5, 0.01));
    });

    test('ratios add up to one', () {
      final result = analyzeLeafPixels(
        buffer(40, 40, green, second: yellow, secondFraction: 0.4),
        40,
        40,
      );
      final sum =
          result.healthyGreen +
          result.yellowing +
          result.brownDry +
          result.darkSpots +
          result.other;
      expect(sum, closeTo(1, 0.001));
    });

    test('score drops as stressed colours grow', () {
      final mild = analyzeLeafPixels(
        buffer(40, 40, green, second: brown, secondFraction: 0.15),
        40,
        40,
      );
      final severe = analyzeLeafPixels(
        buffer(40, 40, green, second: brown, secondFraction: 0.6),
        40,
        40,
      );
      expect(severe.score, lessThan(mild.score));
    });

    test('empty buffer is unclear with score zero', () {
      final result = analyzeLeafPixels(Uint8List(0), 0, 0);
      expect(result.category, LeafCategory.unclear);
      expect(result.score, 0);
    });
  });

  group('built-in sample leaves', () {
    test('healthy sample reads healthy', () {
      final result = analyzeLeafPixels(
        buildSampleLeaf(SampleLeaf.healthy),
        sampleWidth,
        sampleHeight,
      );
      expect(result.category, LeafCategory.healthy);
      expect(result.score, greaterThanOrEqualTo(80));
    });

    test('yellowing sample reads yellowing stress', () {
      final result = analyzeLeafPixels(
        buildSampleLeaf(SampleLeaf.yellowing),
        sampleWidth,
        sampleHeight,
      );
      expect(result.category, LeafCategory.yellowingStress);
    });

    test('brown-spotted sample reads brown or dark spot stress', () {
      final result = analyzeLeafPixels(
        buildSampleLeaf(SampleLeaf.brownSpotted),
        sampleWidth,
        sampleHeight,
      );
      expect(
        result.category,
        anyOf(LeafCategory.brownSpotStress, LeafCategory.darkSpotStress),
      );
      expect(result.brownDry + result.darkSpots, greaterThan(0.1));
    });

    test('samples are deterministic', () {
      expect(
        buildSampleLeaf(SampleLeaf.yellowing),
        buildSampleLeaf(SampleLeaf.yellowing),
      );
    });
  });
}
