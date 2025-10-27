import 'package:hive/hive.dart';
part 'study_session.g.dart';

@HiveType(typeId: 0)
class StudySession extends HiveObject {
  @HiveField(0)
  String? subject;

  @HiveField(1)
  int durationInMinutes;

  @HiveField(2)
  DateTime startTime;

  StudySession({
    this.subject,
    required this.durationInMinutes,
    required this.startTime,
  });
}
