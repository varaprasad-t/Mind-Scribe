import 'package:flutter/material.dart';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:studynest/models/journal_entry.dart';
import 'package:studynest/models/study_session.dart';

import 'package:studynest/pages/page_root.dart';
import 'package:studynest/theme/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(StudySessionAdapter());
  Hive.registerAdapter(JournalEntryAdapter());
  print("JournalEntryAdapter registered: ${Hive.isAdapterRegistered(1)}");

  try {
    await Hive.openBox<StudySession>('study_sessions');
    await Hive.openBox<JournalEntry>('journal_entry');
  } catch (e) {
    print('Hive Error: $e');
  }
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: mindscribeTheme,
      debugShowCheckedModeBanner: false,
      home: PageRoot(),
    );
  }
}
