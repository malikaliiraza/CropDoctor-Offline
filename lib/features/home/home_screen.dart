import 'package:flutter/material.dart';

import '../../core/localization.dart';
import '../../core/theme.dart';
import '../../data/repository.dart';
import '../field/field_log_screen.dart';
import '../history/history_screen.dart';
import '../leaf/leaf_check_screen.dart';
import '../mandi/mandi_screen.dart';
import '../symptom/symptom_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.strings,
    required this.repository,
    required this.onLanguageChanged,
  });

  final S strings;
  final AppRepository repository;
  final ValueChanged<bool> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.eco, color: Colors.white),
            const SizedBox(width: 10),
            Text(s.appName),
          ],
        ),
      ),
      body: MaxWidth(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Language toggle.
            Row(
              children: [
                Text(
                  s.language,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedInk,
                  ),
                ),
                const Spacer(),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('English')),
                    ButtonSegment(value: true, label: Text('اردو')),
                  ],
                  selected: {s.urdu},
                  onSelectionChanged: (selection) =>
                      onLanguageChanged(selection.first),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Hero card.
            Card(
              color: AppColors.deepGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.agriculture,
                      color: Color(0xFFF2C94C),
                      size: 40,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.tagline,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.honestNote,
                      style: const TextStyle(
                        color: Color(0xFFD7E8D4),
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            _FeatureCard(
              icon: Icons.photo_camera_outlined,
              title: s.leafCheck,
              subtitle: s.leafCheckSub,
              onTap: () => _open(
                context,
                LeafCheckScreen(strings: s, repository: repository),
              ),
            ),
            const SizedBox(height: 12),
            _FeatureCard(
              icon: Icons.fact_check_outlined,
              title: s.symptomCheck,
              subtitle: s.symptomCheckSub,
              onTap: () => _open(
                context,
                SymptomScreen(strings: s, repository: repository),
              ),
            ),
            const SizedBox(height: 12),
            _FeatureCard(
              icon: Icons.storefront_outlined,
              title: s.mandiDiary,
              subtitle: s.mandiDiarySub,
              onTap: () => _open(
                context,
                MandiScreen(strings: s, repository: repository),
              ),
            ),
            const SizedBox(height: 12),
            _FeatureCard(
              icon: Icons.edit_note_outlined,
              title: s.fieldLog,
              subtitle: s.fieldLogSub,
              onTap: () => _open(
                context,
                FieldLogScreen(strings: s, repository: repository),
              ),
            ),
            const SizedBox(height: 12),
            _FeatureCard(
              icon: Icons.history,
              title: s.history,
              subtitle: s.historySub,
              onTap: () => _open(
                context,
                HistoryScreen(strings: s, repository: repository),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                s.versionLabel,
                style: const TextStyle(color: AppColors.mutedInk),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.deepGreen, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.mutedInk,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.mutedInk),
            ],
          ),
        ),
      ),
    );
  }
}
