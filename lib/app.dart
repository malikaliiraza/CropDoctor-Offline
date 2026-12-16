import 'package:flutter/material.dart';

import 'core/localization.dart';
import 'core/theme.dart';
import 'data/repository.dart';
import 'features/home/home_screen.dart';

/// Root widget. Owns the language choice (persisted) and applies
/// right-to-left layout for Urdu across every route.
class CropDoctorApp extends StatefulWidget {
  const CropDoctorApp({super.key, required this.repository});

  final AppRepository repository;

  @override
  State<CropDoctorApp> createState() => _CropDoctorAppState();
}

class _CropDoctorAppState extends State<CropDoctorApp> {
  late bool _urdu = widget.repository.urduSelected;

  Future<void> _setLanguage(bool urdu) async {
    setState(() => _urdu = urdu);
    await widget.repository.setUrduSelected(urdu);
  }

  @override
  Widget build(BuildContext context) {
    final strings = S(_urdu);
    return MaterialApp(
      title: 'CropDoctor Offline',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      builder: (context, child) {
        return Directionality(
          textDirection: _urdu ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: HomeScreen(
        strings: strings,
        repository: widget.repository,
        onLanguageChanged: _setLanguage,
      ),
    );
  }
}
