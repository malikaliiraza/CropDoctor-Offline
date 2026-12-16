import 'dart:typed_data';

/// Built-in sample leaves, generated in code as synthetic pixel buffers.
///
/// They run through exactly the same [analyzeLeafPixels] path as a real
/// photo, so a farmer with no photo (or a reviewer with no leaf) can see
/// the whole flow work. The UI labels them as samples made by the app;
/// they are not photographs and are never presented as real results.

enum SampleLeaf { healthy, yellowing, brownSpotted }

const sampleWidth = 160;
const sampleHeight = 160;

/// Deterministic pseudo-random generator so samples (and tests) are
/// identical on every run.
class _Lcg {
  _Lcg(this._state);
  int _state;

  /// Next value in [0, 1).
  double next() {
    _state = (_state * 1103515245 + 12345) & 0x7fffffff;
    return _state / 0x7fffffff;
  }

  int jitter(int amount) => ((next() - 0.5) * 2 * amount).round();
}

int _clamp255(int v) => v < 0 ? 0 : (v > 255 ? 255 : v);

/// Builds the RGBA buffer for one sample leaf on a near-white background.
Uint8List buildSampleLeaf(SampleLeaf kind) {
  final rng = _Lcg(switch (kind) {
    SampleLeaf.healthy => 101,
    SampleLeaf.yellowing => 202,
    SampleLeaf.brownSpotted => 303,
  });
  final rgba = Uint8List(sampleWidth * sampleHeight * 4);

  // Brown-spot centres for the spotted sample.
  final spots = <(double, double, double)>[
    for (var i = 0; i < 26; i++)
      (30 + rng.next() * 100, 25 + rng.next() * 110, 5 + rng.next() * 9),
  ];

  for (var y = 0; y < sampleHeight; y++) {
    for (var x = 0; x < sampleWidth; x++) {
      final offset = (y * sampleWidth + x) * 4;
      // Leaf shape: an ellipse, pointed at the top.
      final dx = (x - 80) / 52;
      final dy = (y - 82) / 72;
      final taper = 1 - (y < 82 ? (82 - y) / 260 : 0);
      final inside = (dx * dx) / (taper * taper) + dy * dy < 1;

      int r, g, b;
      if (!inside) {
        // Near-white background, ignored by the analyzer.
        r = 246;
        g = 246;
        b = 240;
      } else {
        // Base healthy green with natural variation and a lighter vein.
        final vein = (x - 80).abs() < 2;
        r = 46 + rng.jitter(14);
        g = 138 + rng.jitter(22);
        b = 52 + rng.jitter(14);
        if (vein) {
          // Pale vein, reads as "other" colour like a real leaf vein.
          r = 178 + rng.jitter(10);
          g = 192 + rng.jitter(10);
          b = 132 + rng.jitter(10);
        }

        switch (kind) {
          case SampleLeaf.healthy:
            // A little natural speckling so the sample is not perfect.
            if (!vein && rng.next() < 0.02) {
              r = 190 + rng.jitter(16);
              g = 172 + rng.jitter(14);
              b = 70 + rng.jitter(14);
            }
          case SampleLeaf.yellowing:
            // Chlorosis spreading from the edges and tip inward.
            final edge = dx * dx + dy * dy;
            final yellowChance = edge > 0.45
                ? 0.92
                : (edge > 0.2 ? 0.55 : 0.18);
            if (rng.next() < yellowChance) {
              r = 196 + rng.jitter(20);
              g = 176 + rng.jitter(18);
              b = 62 + rng.jitter(16);
            }
          case SampleLeaf.brownSpotted:
            for (final (sx, sy, radius) in spots) {
              final ddx = x - sx;
              final ddy = y - sy;
              if (ddx * ddx + ddy * ddy < radius * radius) {
                // Dark centre, brown ring.
                if (ddx * ddx + ddy * ddy < radius * radius * 0.3) {
                  r = 44 + rng.jitter(10);
                  g = 34 + rng.jitter(8);
                  b = 26 + rng.jitter(8);
                } else {
                  r = 150 + rng.jitter(18);
                  g = 92 + rng.jitter(14);
                  b = 42 + rng.jitter(12);
                }
                break;
              }
            }
        }
      }

      rgba[offset] = _clamp255(r);
      rgba[offset + 1] = _clamp255(g);
      rgba[offset + 2] = _clamp255(b);
      rgba[offset + 3] = 255;
    }
  }
  return rgba;
}
