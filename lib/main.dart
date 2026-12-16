import 'package:flutter/material.dart';

import 'app.dart';
import 'data/repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await AppRepository.open();
  runApp(CropDoctorApp(repository: repository));
}
