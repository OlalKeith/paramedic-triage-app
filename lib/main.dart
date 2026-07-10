import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/triage_record.dart';
import 'repositories/triage_repository.dart';
import 'providers/triage_providers.dart';
import 'screens/triage_form_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(TriageRecordAdapter());

  final repository = TriageRepository();
  await repository.init();

  runApp(
    ProviderScope(
      overrides: [
        // Real, initialized instance replaces the placeholder in providers.dart
        triageRepositoryProvider.overrideWithValue(repository),
      ],
      child: const TriageApp(),
    ),
  );
}

class TriageApp extends StatelessWidget {
  const TriageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Paramedic Triage Intake',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1565C0),
        useMaterial3: true,
      ),
      home: const TriageFormScreen(),
    );
  }
}
