import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../data/repository.dart';
import 'leaf_analyzer.dart';
import 'sample_leaves.dart';

/// Leaf colour check: pick a photo (decoded on-device to raw pixels) or
/// run one of the built-in sample leaves through the same analyzer.
class LeafCheckScreen extends StatefulWidget {
  const LeafCheckScreen({
    super.key,
    required this.strings,
    required this.repository,
  });

  final S strings;
  final AppRepository repository;

  @override
  State<LeafCheckScreen> createState() => _LeafCheckScreenState();
}

class _LeafCheckScreenState extends State<LeafCheckScreen> {
  LeafAnalysis? _analysis;
  Uint8List? _photoBytes;
  ui.Image? _sampleImage;
  bool _isSample = false;
  bool _busy = false;
  String? _error;

  S get s => widget.strings;

  Future<void> _pickPhoto() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final bytes = result.files.single.bytes;
      if (bytes == null) {
        setState(() => _error = s.photoError);
        return;
      }

      // Decode with Flutter's own codec (no extra dependency), scaled
      // down so colour counting stays fast on low-end phones.
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 256);
      final frame = await codec.getNextFrame();
      final byteData = await frame.image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (byteData == null) {
        setState(() => _error = s.photoError);
        return;
      }
      final analysis = analyzeLeafPixels(
        byteData.buffer.asUint8List(),
        frame.image.width,
        frame.image.height,
      );
      setState(() {
        _photoBytes = bytes;
        _sampleImage = null;
        _isSample = false;
        _analysis = analysis;
      });
      await _saveToHistory(analysis);
    } catch (_) {
      if (mounted) setState(() => _error = s.photoError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _runSample(SampleLeaf kind) async {
    final rgba = buildSampleLeaf(kind);
    final analysis = analyzeLeafPixels(rgba, sampleWidth, sampleHeight);
    setState(() {
      _photoBytes = null;
      _isSample = true;
      _error = null;
      _analysis = analysis;
    });
    await _saveToHistory(analysis);

    // Preview image for the synthetic buffer (result above is already
    // computed synchronously; this is only the picture).
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      rgba,
      sampleWidth,
      sampleHeight,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    final image = await completer.future;
    if (mounted) setState(() => _sampleImage = image);
  }

  Future<void> _saveToHistory(LeafAnalysis analysis) {
    return widget.repository.addHistory(
      HistoryRecord(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        date: DateTime.now(),
        type: CheckType.leaf,
        resultEn: const S(false).leafCategoryTitle(analysis.category),
        resultUr: const S(true).leafCategoryTitle(analysis.category),
        score: analysis.score,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final analysis = _analysis;
    return Scaffold(
      appBar: AppBar(title: Text(s.leafCheck)),
      body: MaxWidth(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      onPressed: _busy ? null : _pickPhoto,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(_busy ? s.analysing : s.pickPhoto),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.pickPhotoHint,
                      style: const TextStyle(
                        color: AppColors.mutedInk,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.trySample,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: () => _runSample(SampleLeaf.healthy),
                          child: Text(s.sampleHealthy),
                        ),
                        OutlinedButton(
                          onPressed: () => _runSample(SampleLeaf.yellowing),
                          child: Text(s.sampleYellowing),
                        ),
                        OutlinedButton(
                          onPressed: () => _runSample(SampleLeaf.brownSpotted),
                          child: Text(s.sampleBrown),
                        ),
                      ],
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (analysis != null) ...[
              const SizedBox(height: 16),
              _ResultCard(
                strings: s,
                analysis: analysis,
                isSample: _isSample,
                photoBytes: _photoBytes,
                sampleImage: _sampleImage,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.strings,
    required this.analysis,
    required this.isSample,
    required this.photoBytes,
    required this.sampleImage,
  });

  final S strings;
  final LeafAnalysis analysis;
  final bool isSample;
  final Uint8List? photoBytes;
  final ui.Image? sampleImage;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final scoreColor = analysis.score >= 75
        ? AppColors.leafGreen
        : analysis.score >= 45
        ? AppColors.warning
        : AppColors.danger;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  isSample ? Icons.science_outlined : Icons.photo_outlined,
                  color: AppColors.mutedInk,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  isSample ? s.sampleLabel : s.yourPhoto,
                  style: const TextStyle(
                    color: AppColors.mutedInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (photoBytes != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  photoBytes!,
                  height: 220,
                  fit: BoxFit.cover,
                ),
              )
            else if (sampleImage != null)
              Center(
                child: RawImage(
                  image: sampleImage,
                  width: 200,
                  height: 200,
                  fit: BoxFit.contain,
                ),
              ),
            const SizedBox(height: 16),
            Text(
              s.leafCategoryTitle(analysis.category),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '${analysis.score}',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    color: scoreColor,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${s.healthScore} (${s.outOf100})',
                  style: const TextStyle(color: AppColors.mutedInk),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: analysis.score / 100,
                minHeight: 10,
                backgroundColor: AppColors.softGreen,
                valueColor: AlwaysStoppedAnimation(scoreColor),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              s.colourBreakdown,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            _RatioBar(
              label: s.ratioGreen,
              ratio: analysis.healthyGreen,
              color: AppColors.leafGreen,
            ),
            _RatioBar(
              label: s.ratioYellow,
              ratio: analysis.yellowing,
              color: const Color(0xFFC9A227),
            ),
            _RatioBar(
              label: s.ratioBrown,
              ratio: analysis.brownDry,
              color: const Color(0xFF8D5A2B),
            ),
            _RatioBar(
              label: s.ratioDark,
              ratio: analysis.darkSpots,
              color: const Color(0xFF3E2723),
            ),
            _RatioBar(
              label: s.ratioOther,
              ratio: analysis.other,
              color: const Color(0xFF9E9E9E),
            ),
            const SizedBox(height: 14),
            Text(
              s.whatToDo,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              s.leafCategoryAdvice(analysis.category),
              style: const TextStyle(height: 1.45),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E0),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE3C98F)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: AppColors.warning,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.indicationOnly,
                      style: const TextStyle(height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatioBar extends StatelessWidget {
  const _RatioBar({
    required this.label,
    required this.ratio,
    required this.color,
  });

  final String label;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 118,
            child: Text(label, style: const TextStyle(fontSize: 13)),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: ratio.clamp(0, 1),
                minHeight: 9,
                backgroundColor: const Color(0xFFEEE7D6),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 44,
            child: Text(
              '${(ratio * 100).round()}%',
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
