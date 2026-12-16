import 'package:flutter/material.dart';

import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../data/repository.dart';
import '../symptom/symptom_engine.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.strings,
    required this.repository,
  });

  final S strings;
  final AppRepository repository;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<HistoryRecord> _records = [];

  S get s => widget.strings;

  @override
  void initState() {
    super.initState();
    _records = widget.repository.loadHistory();
  }

  Future<void> _clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(s.clearHistoryConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await widget.repository.clearHistory();
      if (mounted) setState(() => _records = []);
    }
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year} '
      '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';

  String _severityLabel(String? severity) {
    return switch (severity) {
      'low' => s.severityLabel(Severity.low),
      'medium' => s.severityLabel(Severity.medium),
      'high' => s.severityLabel(Severity.high),
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(s.history),
        actions: [
          if (_records.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: s.clearHistory,
              onPressed: _clear,
            ),
        ],
      ),
      body: MaxWidth(
        child: _records.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.history,
                          size: 40,
                          color: AppColors.mutedInk,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          s.historyEmpty,
                          textAlign: TextAlign.center,
                          style: const TextStyle(height: 1.45),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _records.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final record = _records[index];
                  final isLeaf = record.type == CheckType.leaf;
                  final detail = <String>[
                    isLeaf ? s.leafCheckShort : s.symptomCheckShort,
                    if (record.crop != null) record.crop!.label(s.urdu),
                    if (record.score != null) s.scoreLabel(record.score!),
                    if (record.severity != null)
                      '${s.severity}: ${_severityLabel(record.severity)}',
                    _formatDate(record.date),
                  ].join(' · ');

                  return Card(
                    child: ListTile(
                      leading: Icon(
                        isLeaf
                            ? Icons.photo_camera_outlined
                            : Icons.fact_check_outlined,
                        color: AppColors.deepGreen,
                      ),
                      title: Text(
                        record.result(s.urdu),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(detail),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
