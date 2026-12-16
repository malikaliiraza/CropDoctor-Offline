import 'package:flutter/material.dart';

import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../data/repository.dart';
import 'symptom_engine.dart';

class SymptomScreen extends StatefulWidget {
  const SymptomScreen({
    super.key,
    required this.strings,
    required this.repository,
  });

  final S strings;
  final AppRepository repository;

  @override
  State<SymptomScreen> createState() => _SymptomScreenState();
}

class _SymptomScreenState extends State<SymptomScreen> {
  Crop _crop = Crop.wheat;
  final Set<Symptom> _selected = {};
  SymptomResult? _result;
  String? _error;

  S get s => widget.strings;

  Future<void> _check() async {
    if (_selected.isEmpty) {
      setState(() {
        _error = s.pickAtLeastOne;
        _result = null;
      });
      return;
    }
    final result = checkSymptoms(_crop, _selected);
    setState(() {
      _error = null;
      _result = result;
    });
    await widget.repository.addHistory(
      HistoryRecord(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        date: DateTime.now(),
        type: CheckType.symptom,
        resultEn: result.issueEn,
        resultUr: result.issueUr,
        crop: _crop,
        severity: result.severity.name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return Scaffold(
      appBar: AppBar(title: Text(s.symptomCheck)),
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
                    Text(
                      s.chooseCrop,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final crop in Crop.values)
                          if (crop != Crop.other)
                            ChoiceChip(
                              label: Text(crop.label(s.urdu)),
                              selected: _crop == crop,
                              onSelected: (_) => setState(() => _crop = crop),
                            ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      s.tickSymptoms,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final symptom in Symptom.values)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(symptom.label(s.urdu)),
                        value: _selected.contains(symptom),
                        onChanged: (checked) {
                          setState(() {
                            if (checked ?? false) {
                              _selected.add(symptom);
                            } else {
                              _selected.remove(symptom);
                            }
                          });
                        },
                      ),
                    if (_error != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _error!,
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    ],
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _check,
                      icon: const Icon(Icons.search),
                      label: Text(s.checkSymptoms),
                    ),
                  ],
                ),
              ),
            ),
            if (result != null) ...[
              const SizedBox(height: 16),
              _ResultCard(strings: s, crop: _crop, result: result),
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
    required this.crop,
    required this.result,
  });

  final S strings;
  final Crop crop;
  final SymptomResult result;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final severityColor = switch (result.severity) {
      Severity.low => AppColors.leafGreen,
      Severity.medium => AppColors.warning,
      Severity.high => AppColors.danger,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.likelyIssue,
              style: const TextStyle(
                color: AppColors.mutedInk,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              result.issue(s.urdu),
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Chip(
                  avatar: const Icon(Icons.grass, size: 18),
                  label: Text(crop.label(s.urdu)),
                ),
                const SizedBox(width: 8),
                Chip(
                  backgroundColor: severityColor.withValues(alpha: 0.12),
                  side: BorderSide(color: severityColor),
                  label: Text(
                    '${s.severity}: ${s.severityLabel(result.severity)}',
                    style: TextStyle(
                      color: severityColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              s.doNow,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            for (final (index, step) in result.steps(s.urdu).indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: AppColors.softGreen,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepGreen,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(step, style: const TextStyle(height: 1.45)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 6),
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
                    Icons.warning_amber_outlined,
                    color: AppColors.warning,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.chemicalCaution,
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
