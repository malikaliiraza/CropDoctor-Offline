import 'dart:typed_data';

/// On-device leaf colour analysis.
///
/// This is deliberately honest technology: it counts pixel colours in a
/// photo (healthy green, yellowing, brown/dry, dark spots) with simple
/// RGB rules. There is no AI or ML model and it cannot name a disease.
/// The result is an indication that helps a farmer decide what to check
/// next, and the UI says so plainly.

/// Overall reading of a leaf photo, from its colour ratios.
enum LeafCategory {
  healthy,
  yellowingStress,
  brownSpotStress,
  darkSpotStress,
  unclear,
}

/// Colour ratios of one analysed photo. All ratios are fractions (0-1)
/// of the counted pixels and add up to 1.
class LeafAnalysis {
  const LeafAnalysis({
    required this.category,
    required this.score,
    required this.healthyGreen,
    required this.yellowing,
    required this.brownDry,
    required this.darkSpots,
    required this.other,
    required this.countedFraction,
  });

  final LeafCategory category;

  /// Leaf colour score, 0 (very stressed colours) to 100 (all healthy
  /// green). A colour score, not a diagnosis.
  final int score;

  final double healthyGreen;
  final double yellowing;
  final double brownDry;
  final double darkSpots;
  final double other;

  /// Fraction of the photo that was counted as leaf area. Near-white and
  /// transparent background pixels are ignored, so a leaf photographed on
  /// a white sheet has a counted fraction well below 1.
  final double countedFraction;
}

enum _Pixel { green, yellow, brown, dark, other, ignored }

_Pixel _classify(int r, int g, int b, int a) {
  if (a < 128) return _Pixel.ignored;
  final maxChannel = r > g ? (r > b ? r : b) : (g > b ? g : b);
  final minChannel = r < g ? (r < b ? r : b) : (g < b ? g : b);

  // Near-white background (sheet, sky glare, overexposure) is not leaf.
  if (minChannel > 225) return _Pixel.ignored;

  // Very dark and not clearly green: a dark spot / necrotic patch.
  if (maxChannel < 62 && g <= r + 15) return _Pixel.dark;

  // Yellowing (chlorosis): red and green both high, blue low. Checked
  // before green so yellow-green leaves are not counted as healthy.
  if (r > 128 && g > 118 && b < 115 && r > g - 42) return _Pixel.yellow;

  // Healthy green: green clearly dominant.
  if (g > r + 12 && g >= b && g > 62) return _Pixel.green;

  // Brown / dry: red > green > blue, mid brightness.
  if (r > g + 18 && g > b + 8 && r >= 58 && r <= 215) return _Pixel.brown;

  // Remaining dark pixels (shadowed spots, black patches).
  if (maxChannel < 92) return _Pixel.dark;

  return _Pixel.other;
}

/// Analyses raw RGBA pixels ([rgba] length must be width * height * 4).
LeafAnalysis analyzeLeafPixels(Uint8List rgba, int width, int height) {
  final total = width * height;
  var green = 0, yellow = 0, brown = 0, dark = 0, other = 0, ignored = 0;

  for (var i = 0; i < total; i++) {
    final offset = i * 4;
    if (offset + 3 >= rgba.length) break;
    switch (_classify(
      rgba[offset],
      rgba[offset + 1],
      rgba[offset + 2],
      rgba[offset + 3],
    )) {
      case _Pixel.green:
        green++;
      case _Pixel.yellow:
        yellow++;
      case _Pixel.brown:
        brown++;
      case _Pixel.dark:
        dark++;
      case _Pixel.other:
        other++;
      case _Pixel.ignored:
        ignored++;
    }
  }

  final counted = total - ignored;
  final countedFraction = total == 0 ? 0.0 : counted / total;
  if (counted == 0) {
    return const LeafAnalysis(
      category: LeafCategory.unclear,
      score: 0,
      healthyGreen: 0,
      yellowing: 0,
      brownDry: 0,
      darkSpots: 0,
      other: 0,
      countedFraction: 0,
    );
  }

  final greenR = green / counted;
  final yellowR = yellow / counted;
  final brownR = brown / counted;
  final darkR = dark / counted;
  final otherR = other / counted;

  // Colour score: stressed colours subtract from 100, brown and dark
  // counting most because they usually mean dead tissue.
  final rawScore =
      100 - (yellowR * 70 + brownR * 110 + darkR * 110 + otherR * 40);
  final score = rawScore.clamp(0, 100).round();

  final LeafCategory category;
  if (countedFraction < 0.12 || otherR > 0.60) {
    // Too little leaf in frame, or colours we cannot read as leaf.
    category = LeafCategory.unclear;
  } else if (greenR >= 0.62 && yellowR < 0.20 && brownR + darkR < 0.14) {
    category = LeafCategory.healthy;
  } else {
    // Name the dominant stress colour, if it is present enough to mean
    // anything; otherwise the photo is honestly unclear.
    var dominant = LeafCategory.unclear;
    var dominantRatio = 0.10;
    if (yellowR >= dominantRatio) {
      dominant = LeafCategory.yellowingStress;
      dominantRatio = yellowR;
    }
    if (brownR >= dominantRatio) {
      dominant = LeafCategory.brownSpotStress;
      dominantRatio = brownR;
    }
    if (darkR >= dominantRatio) {
      dominant = LeafCategory.darkSpotStress;
      dominantRatio = darkR;
    }
    category = dominant;
  }

  return LeafAnalysis(
    category: category,
    score: score,
    healthyGreen: greenR,
    yellowing: yellowR,
    brownDry: brownR,
    darkSpots: darkR,
    other: otherR,
    countedFraction: countedFraction,
  );
}
