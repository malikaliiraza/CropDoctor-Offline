import 'package:flutter/material.dart';

import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../data/repository.dart';
import 'field_summary.dart';

/// Field log: the farmer records field work they actually did, with the
/// date and what it cost. The summary is plain totals over those
/// entries. The app gives no watering, feeding or spray advice here.
class FieldLogScreen extends StatefulWidget {
  const FieldLogScreen({
    super.key,
    required this.strings,
    required this.repository,
  });

  final S strings;
  final AppRepository repository;

  @override
  State<FieldLogScreen> createState() => _FieldLogScreenState();
}

class _FieldLogScreenState extends State<FieldLogScreen> {
  final _costController = TextEditingController();
  final _noteController = TextEditingController();
  Crop _crop = Crop.wheat;
  ActivityType _type = ActivityType.watering;
  DateTime _date = DateTime.now();
  List<FieldActivity> _activities = [];
  String? _error;

  S get s => widget.strings;

  @override
  void initState() {
    super.initState();
    _activities = widget.repository.loadFieldActivities();
  }

  @override
  void dispose() {
    _costController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _persist() =>
      widget.repository.saveFieldActivities(_activities);

  Future<void> _addActivity() async {
    final costText = _costController.text.trim();
    final cost = costText.isEmpty ? 0.0 : double.tryParse(costText);
    if (cost == null || cost < 0) {
      setState(() => _error = s.costInvalid);
      return;
    }
    setState(() {
      _error = null;
      _activities = [
        FieldActivity(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          crop: _crop,
          type: _type,
          date: _date,
          costRs: cost,
          note: _noteController.text.trim(),
        ),
        ..._activities,
      ];
      _costController.clear();
      _noteController.clear();
    });
    await _persist();
  }

  Future<void> _deleteActivity(FieldActivity activity) async {
    setState(
      () =>
          _activities = _activities.where((a) => a.id != activity.id).toList(),
    );
    await _persist();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  String _formatAmount(double amount) {
    final rounded = amount.round();
    final digits = rounded.abs().toString();
    final buffer = StringBuffer(rounded < 0 ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  IconData _iconFor(ActivityType type) => switch (type) {
    ActivityType.sowing => Icons.grass_outlined,
    ActivityType.watering => Icons.water_drop_outlined,
    ActivityType.fertilizer => Icons.shopping_bag_outlined,
    ActivityType.spray => Icons.cleaning_services_outlined,
    ActivityType.weeding => Icons.content_cut_outlined,
    ActivityType.harvest => Icons.agriculture_outlined,
    ActivityType.other => Icons.handyman_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final sorted = [..._activities]..sort((a, b) => b.date.compareTo(a.date));
    final summary = FieldSummary.from(_activities);
    final cropsWithCost = summary.costByCrop.keys.toList()
      ..sort((a, b) => a.index.compareTo(b.index));

    return Scaffold(
      appBar: AppBar(title: Text(s.fieldLog)),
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
                      s.addActivity,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<Crop>(
                      initialValue: _crop,
                      decoration: InputDecoration(labelText: s.crop),
                      items: [
                        for (final crop in Crop.values)
                          DropdownMenuItem(
                            value: crop,
                            child: Text(crop.label(s.urdu)),
                          ),
                      ],
                      onChanged: (crop) {
                        if (crop != null) setState(() => _crop = crop);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<ActivityType>(
                      initialValue: _type,
                      decoration: InputDecoration(labelText: s.activityType),
                      items: [
                        for (final type in ActivityType.values)
                          DropdownMenuItem(
                            value: type,
                            child: Text(type.label(s.urdu)),
                          ),
                      ],
                      onChanged: (type) {
                        if (type != null) setState(() => _type = type);
                      },
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text('${s.date}: ${_formatDate(_date)}'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _costController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: s.costOptional,
                        hintText: '2500',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _noteController,
                      decoration: InputDecoration(
                        labelText: s.noteOptional,
                        hintText: s.noteHint,
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _error!,
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    ],
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: _addActivity,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(s.addActivityButton),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_activities.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    s.fieldEmpty,
                    style: const TextStyle(height: 1.45),
                  ),
                ),
              )
            else ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.fieldSummary,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.totalCostLabel(_formatAmount(summary.totalCostRs)),
                      ),
                      const SizedBox(height: 4),
                      Text(s.entriesCountLabel(summary.entryCount)),
                      const SizedBox(height: 4),
                      Text(
                        summary.daysSinceLastWatering == null
                            ? s.noWateringYet
                            : s.lastWateringLabel(
                                summary.daysSinceLastWatering!,
                              ),
                      ),
                      for (final crop in cropsWithCost) ...[
                        const SizedBox(height: 4),
                        Text(
                          s.costForCropLabel(
                            crop.label(s.urdu),
                            _formatAmount(summary.costByCrop[crop]!),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (final activity in sorted) ...[
                Card(
                  child: ListTile(
                    leading: Icon(
                      _iconFor(activity.type),
                      color: AppColors.deepGreen,
                    ),
                    title: Text(
                      '${activity.type.label(s.urdu)} · '
                      '${activity.crop.label(s.urdu)}',
                    ),
                    subtitle: Text(
                      [
                        _formatDate(activity.date),
                        if (activity.costRs > 0)
                          '${s.rs} ${_formatAmount(activity.costRs)}',
                        if (activity.note.isNotEmpty) activity.note,
                      ].join(' · '),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: s.delete,
                      onPressed: () => _deleteActivity(activity),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
            const SizedBox(height: 8),
            Text(
              s.fieldLogNote,
              style: const TextStyle(color: AppColors.mutedInk, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}
