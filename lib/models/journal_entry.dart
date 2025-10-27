import 'package:hive/hive.dart';
part 'journal_entry.g.dart';

@HiveType(typeId: 1)
class JournalEntry extends HiveObject {
  @HiveField(0)
  String date;

  @HiveField(1)
  String text;

  @HiveField(2)
  String mood;

  @HiveField(3)
  String? imagepath;

  JournalEntry({
    this.imagepath,
    required this.date,
    required this.mood,
    required this.text,
  });
}
