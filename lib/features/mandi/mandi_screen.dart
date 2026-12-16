import 'package:flutter/material.dart';

import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../data/repository.dart';
import 'price_predictor.dart';

/// Mandi price diary: prices the user saw and typed in themselves.
/// The trend estimate is computed only from those entries.
class MandiScreen extends StatefulWidget {
  const MandiScreen({
    super.key,
    required this.strings,
    required this.repository,
  });

  final S strings;
  final AppRepository repository;

  @override
  State<MandiScreen> createState() => _MandiScreenState();
}

class _MandiScreenState extends State<MandiScreen> {
  final _marketController = TextEditingController();
  final _priceController = TextEditingController();
  Crop _crop = Crop.wheat;
  DateTime _date = DateTime.now();
  List<MandiEntry> _entries = [];
  String? _error;

  S get s => widget.strings;

  @override
  void initState() {
    super.initState();
    _entries = widget.repository.loadMandiEntries();
  }

  @override
  void dispose() {
    _marketController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _persist() => widget.repository.saveMandiEntries(_entries);

  Future<void> _addEntry() async {
    final market = _marketController.text.trim();
    final price = double.tryParse(_priceController.text.trim());
    if (market.isEmpty || price == null || price <= 0) {
      setState(() => _error = s.fillAllFields);
      return;
    }
    setState(() {
      _error = null;
      _entries = [
        MandiEntry(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          crop: _crop,
          market: market,
          pricePerMaund: price,
          date: _date,
        ),
        ..._entries,
      ];
      _priceController.clear();
    });
    await _persist();
  }

  Future<void> _deleteEntry(MandiEntry entry) async {
    setState(() => _entries = _entries.where((e) => e.id != entry.id).toList());
    await _persist();
  }

  /// Optional, clearly labelled sample entries so the trend can be tried
  /// before real prices are entered. They are marked "Sample" everywhere
  /// and can be deleted like any entry.
  Future<void> _loadSamples() async {
    final now = DateTime.now();
    MandiEntry sample(int daysAgo, double price) => MandiEntry(
      id: 'sample-${now.microsecondsSinceEpoch}-$daysAgo',
      crop: Crop.wheat,
      market: s.urdu ? 'نمونہ منڈی' : 'Sample mandi',
      pricePerMaund: price,
      date: now.subtract(Duration(days: daysAgo)),
      isSample: true,
    );
    setState(() {
      _entries = [
        sample(21, 3400),
        sample(14, 3450),
        sample(7, 3520),
        sample(0, 3600),
        ..._entries,
      ];
    });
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

  String _formatPrice(double price) {
    final rounded = price.round();
    final digits = rounded.abs().toString();
    final buffer = StringBuffer(rounded < 0 ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final sorted = [..._entries]..sort((a, b) => b.date.compareTo(a.date));
    final cropsWithEntries = <Crop>{
      for (final entry in _entries) entry.crop,
    }.toList()..sort((a, b) => a.index.compareTo(b.index));

    return Scaffold(
      appBar: AppBar(title: Text(s.mandiDiary)),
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
                      s.addEntry,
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
                    TextField(
                      controller: _marketController,
                      decoration: InputDecoration(
                        labelText: s.marketName,
                        hintText: s.marketHint,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: s.pricePerMaund,
                        hintText: '3600',
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text('${s.date}: ${_formatDate(_date)}'),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _error!,
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    ],
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _addEntry,
                      icon: const Icon(Icons.add),
                      label: Text(s.add),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_entries.isEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.storefront_outlined,
                        size: 40,
                        color: AppColors.mutedInk,
                      ),
                      const SizedBox(height: 10),
                      Text(s.mandiEmpty, style: const TextStyle(height: 1.45)),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: _loadSamples,
                        icon: const Icon(Icons.science_outlined),
                        label: Text(s.loadSamples),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              Text(
                s.trendTitle,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              for (final crop in cropsWithEntries) ...[
                _TrendCard(
                  strings: s,
                  crop: crop,
                  trend: computeTrend(
                    _entries.where((e) => e.crop == crop).toList(),
                  )!,
                  formatPrice: _formatPrice,
                ),
                const SizedBox(height: 10),
              ],
              Text(
                s.estimateNote,
                style: const TextStyle(
                  color: AppColors.mutedInk,
                  height: 1.4,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                s.yourEntries,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              for (final entry in sorted) ...[
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.grass,
                      color: AppColors.deepGreen,
                    ),
                    title: Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${entry.crop.label(s.urdu)} — ${entry.market}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (entry.isSample) ...[
                          const SizedBox(width: 8),
                          Chip(
                            label: Text(s.sampleChip),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ],
                      ],
                    ),
                    subtitle: Text(
                      '${_formatDate(entry.date)} · '
                      '${s.rs} ${_formatPrice(entry.pricePerMaund)} '
                      '${s.perMaund}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: s.delete,
                      onPressed: () => _deleteEntry(entry),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({
    required this.strings,
    required this.crop,
    required this.trend,
    required this.formatPrice,
  });

  final S strings;
  final Crop crop;
  final PriceTrend trend;
  final String Function(double) formatPrice;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final (icon, color) = switch (trend.direction) {
      TrendDirection.rising => (Icons.trending_up, AppColors.leafGreen),
      TrendDirection.falling => (Icons.trending_down, AppColors.danger),
      TrendDirection.flat => (Icons.trending_flat, AppColors.mutedInk),
    };
    final change = trend.changeVsPrevious;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  crop.label(s.urdu),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  '${s.latestPrice}: ${s.rs} ${formatPrice(trend.latest)}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            if (change != null) ...[
              const SizedBox(height: 6),
              Text(
                '${change >= 0 ? '+' : '-'}${s.rs} '
                '${formatPrice(change.abs())} ${s.changeVsPrevious}',
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 8),
            if (trend.estimateIn7Days != null)
              Text(
                s.estimateIn7Days(formatPrice(trend.estimateIn7Days!)),
                style: const TextStyle(height: 1.4),
              )
            else
              Text(
                s.needMoreEntries,
                style: const TextStyle(color: AppColors.mutedInk, height: 1.4),
              ),
          ],
        ),
      ),
    );
  }
}
