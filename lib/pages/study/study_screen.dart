import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
// your model
import 'package:intl/intl.dart';
import 'package:studynest/models/study_session.dart';
import 'package:studynest/theme/gradient.dart';
// for date formatting

class StudyScreen extends StatefulWidget {
  StudyScreen({super.key});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  List<StudySession> sessions = [];
  List<StudySession> allSessions = [];
  List<String> allDates = [];
  final box = Hive.box<StudySession>('study_sessions');
  Map<String, List<StudySession>> groupedLogs = {};
  List<String> sortedDates = [];
  int currentDateIndex = 0;
  DateTime? selectedDate;
  Widget _buildAddButton() {
    final String todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final bool isTodaySelected = selectedDate != null
        ? DateFormat('yyyy-MM-dd').format(selectedDate!) == todayKey
        : (allDates.isNotEmpty &&
              currentDateIndex >= 0 &&
              currentDateIndex < allDates.length &&
              allDates[currentDateIndex] == todayKey);

    return FloatingActionButton(
      backgroundColor: isTodaySelected ? Colors.blueAccent : Colors.grey,
      child: Icon(Icons.add),
      onPressed: isTodaySelected ? () => _showSessionDialog() : null,
    );
  }

  Future<void> _showSessionDialog({StudySession? existingSession}) async {
    final subjectController = TextEditingController(
      text: existingSession?.subject ?? '',
    );
    final durationController = TextEditingController(
      text: existingSession?.durationInMinutes.toString() ?? '',
    );
    DateTime timePicked = existingSession != null
        ? existingSession.startTime
        : (selectedDate != null
              ? DateTime(
                  selectedDate!.year,
                  selectedDate!.month,
                  selectedDate!.day,
                  TimeOfDay.now().hour,
                  TimeOfDay.now().minute,
                )
              : DateTime.now());

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existingSession == null ? 'Add Session' : 'Edit Session'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: SizedBox(
                width: MediaQuery.of(context).size.width,
                child: TextField(
                  controller: subjectController,
                  decoration: InputDecoration(labelText: 'Subject'),
                ),
              ),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width,
              child: TextField(
                controller: durationController,
                decoration: InputDecoration(labelText: 'Duration (minutes)'),
                keyboardType: TextInputType.number,
              ),
            ),
            SizedBox(height: 12),
            GestureDetector(
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(timePicked),
                );
                if (time != null) {
                  timePicked = DateTime(
                    timePicked.year,
                    timePicked.month,
                    timePicked.day,
                    time.hour,
                    time.minute,
                  );
                }
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 12),
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Icon(Icons.access_time),
                    SizedBox(width: 8),
                    Text(
                      'Time: ${DateFormat('hh:mm a').format(timePicked)}',
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              String subject = subjectController.text.trim();
              final duration =
                  int.tryParse(durationController.text.trim()) ?? 0;

              if (subject.isNotEmpty && duration > 0) {
                if (existingSession != null) {
                  existingSession.subject = subject;
                  existingSession.durationInMinutes = duration;
                  existingSession.startTime = timePicked; // update time too
                  await existingSession.save();
                } else {
                  final newSession = StudySession(
                    subject: subject,
                    startTime: timePicked, // Use picked date + time
                    durationInMinutes: duration,
                  );
                  await box.add(newSession);
                }

                Navigator.pop(context, true);
              }
            },
            child: Text('Save'),
          ),
        ],
      ),
    );

    if (result == true) {
      final allSessions = box.values.toList().cast<StudySession>();
      groupedLogs.clear();
      for (var session in allSessions) {
        String date = DateFormat('yyyy-MM-dd').format(session.startTime);
        groupedLogs.putIfAbsent(date, () => []).add(session);
      }
      // Populate allDates with the full date range even if there are no logs for some days
      allDates = [];
      DateTime today = DateTime.now();
      DateTime firstLogDate = allSessions.isNotEmpty
          ? allSessions
                .map((s) => s.startTime)
                .reduce((a, b) => a.isBefore(b) ? a : b)
          : today;
      // Allow going back up to 300 days even if logs are sparse
      DateTime earliest = today.subtract(
        Duration(days: 10000),
      ); // allow navigating back ~10 months
      DateTime current = DateTime(earliest.year, earliest.month, earliest.day);
      while (!current.isAfter(today)) {
        allDates.add(DateFormat('yyyy-MM-dd').format(current));
        current = current.add(Duration(days: 1));
      }
      setState(() {
        sessions = allSessions;
        currentDateIndex = allDates.indexOf(
          DateFormat('yyyy-MM-dd').format(timePicked),
        );
      });
    }
  }

  @override
  void initState() {
    DateTime today = DateTime.now();
    DateTime earliest;

    if (box.isNotEmpty) {
      final all = box.values.toList().cast<StudySession>();
      DateTime firstLogDate = all
          .map((s) => s.startTime)
          .reduce((a, b) => a.isBefore(b) ? a : b);
      // Allow going back up to 300 days even if logs are sparse
      earliest = firstLogDate.isBefore(today.subtract(Duration(days: 10000)))
          ? firstLogDate
          : today.subtract(Duration(days: 10000));
    } else {
      // fallback: show past 7 days
      earliest = today.subtract(Duration(days: 6));
    }

    DateTime current = DateTime(earliest.year, earliest.month, earliest.day);
    while (!current.isAfter(today)) {
      allDates.add(DateFormat('yyyy-MM-dd').format(current));
      current = current.add(Duration(days: 1));
    }
    super.initState();
    Future.delayed(Duration.zero, () async {
      final sessionsFromBox = box.values.toList().cast<StudySession>();
      groupedLogs.clear();

      for (var session in sessionsFromBox) {
        String date = DateFormat('yyyy-MM-dd').format(session.startTime);
        groupedLogs.putIfAbsent(date, () => []).add(session);
      }

      allSessions = sessionsFromBox;

      // ✅ Get earliest date from logs or default to today
      DateTime today = DateTime.now();
      DateTime earliest = DateTime.now().subtract(Duration(days: 10000));

      // ✅ Generate allDates including dates with no logs
      allDates = [];
      DateTime current = DateTime(earliest.year, earliest.month, earliest.day);
      while (!current.isAfter(today)) {
        allDates.add(DateFormat('yyyy-MM-dd').format(current));
        current = current.add(Duration(days: 1));
      }

      setState(() {
        sessions = sessionsFromBox;
        currentDateIndex = allDates.length - 1;
      });
    });
  }

  String _formattedTotalDuration() {
    String? key;
    if (selectedDate != null) {
      key = DateFormat('yyyy-MM-dd').format(selectedDate!);
    } else if (allDates.isNotEmpty &&
        currentDateIndex >= 0 &&
        currentDateIndex < allDates.length) {
      key = allDates[currentDateIndex];
    } else {
      key = null;
    }
    if (key == null || !groupedLogs.containsKey(key)) return '0h 0m';
    final totalMinutes = groupedLogs[key]!.fold<int>(
      0,
      (sum, s) => sum + s.durationInMinutes,
    );
    final duration = Duration(minutes: totalMinutes);
    return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffoldGreen(
      appBar: AppBar(
        title: Center(
          child: Text(
            '📚Logs',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.w600,
              fontSize: 25,
              foreground: Paint()
                ..shader = LinearGradient(
                  colors: [
                    Color.fromARGB(255, 37, 92, 114), // Deep blue-gray
                    Color(0xFF3B82F6), // Soft sky blue
                  ],
                ).createShader(Rect.fromLTWH(100, 0, 200, 70)),
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // SizedBox(height: kToolbarHeight),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(24),
                        splashColor: Colors.blue.withOpacity(0.2),
                        onTap: () {
                          if (currentDateIndex > 0) {
                            setState(() {
                              selectedDate = null;
                              currentDateIndex--;
                            });
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Icon(
                            Icons.arrow_left,
                            color: currentDateIndex > 0
                                ? Colors.black
                                : Colors.grey,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      GestureDetector(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate:
                                selectedDate ??
                                (allDates.isNotEmpty && currentDateIndex >= 0
                                    ? DateTime.parse(allDates[currentDateIndex])
                                    : DateTime.now()),
                            firstDate: DateTime(2023),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            final selected = DateFormat(
                              'yyyy-MM-dd',
                            ).format(picked);
                            setState(() {
                              selectedDate = picked;
                              currentDateIndex = allDates.indexOf(selected);
                            });
                          }
                        },
                        child: Text(
                          selectedDate != null
                              ? DateFormat('MMM d, y').format(selectedDate!)
                              : (allDates.isNotEmpty &&
                                    currentDateIndex >= 0 &&
                                    currentDateIndex < allDates.length)
                              ? DateFormat('MMM d, y').format(
                                  DateTime.parse(allDates[currentDateIndex]),
                                )
                              : DateFormat('MMM d, y').format(DateTime.now()),
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            foreground: Paint()
                              ..shader = LinearGradient(
                                colors: [
                                  Color.fromARGB(255, 37, 92, 114),
                                  Color(0xFF3B82F6),
                                ],
                              ).createShader(Rect.fromLTWH(100, 0, 200, 70)),
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(24),
                        splashColor: Colors.black.withOpacity(0.2),
                        onTap: () {
                          if (currentDateIndex < allDates.length - 1) {
                            setState(() {
                              selectedDate = null;
                              currentDateIndex++;
                            });
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Icon(
                            Icons.arrow_right,
                            color: currentDateIndex < allDates.length - 1
                                ? Colors.black
                                : Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: (() {
                    String? key;
                    if (selectedDate != null) {
                      key = DateFormat('yyyy-MM-dd').format(selectedDate!);
                    } else if (allDates.isNotEmpty &&
                        currentDateIndex >= 0 &&
                        currentDateIndex < allDates.length) {
                      key = allDates[currentDateIndex];
                    } else {
                      key = null;
                    }
                    if (key == null) {
                      return Center(child: Text('No date selected'));
                    } else {
                      final logs = groupedLogs[key] ?? [];
                      if (logs.isEmpty) {
                        return Center(child: Text('No logs for this day'));
                      } else {
                        return ListView(
                          padding: EdgeInsets.only(bottom: 16),
                          children: [
                            ...logs.map((session) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12.0,
                                  vertical: 4,
                                ),
                                child: Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 6,
                                  shadowColor: Colors.blueAccent.withOpacity(
                                    0.5,
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color.fromARGB(
                                            255,
                                            119,
                                            170,
                                            246,
                                          ), // light cyan
                                          Color(0xFFFFF9D5), // light blue
                                        ],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                      horizontal: 16,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.book_rounded,
                                              color: const Color.fromARGB(
                                                255,
                                                4,
                                                52,
                                                135,
                                              ),
                                            ),
                                            SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                '${session.subject}',
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                            ),
                                            PopupMenuButton<String>(
                                              onSelected: (value) async {
                                                if (value == 'edit') {
                                                  _showSessionDialog(
                                                    existingSession: session,
                                                  );
                                                } else if (value == 'delete') {
                                                  final confirm = await showDialog<bool>(
                                                    context: context,
                                                    builder: (_) => AlertDialog(
                                                      title: Text(
                                                        "Delete this session?",
                                                      ),
                                                      content: Text(
                                                        "Are you sure you want to delete this log?",
                                                      ),
                                                      actions: [
                                                        TextButton(
                                                          onPressed: () =>
                                                              Navigator.pop(
                                                                context,
                                                                false,
                                                              ),
                                                          child: Text("Cancel"),
                                                        ),
                                                        TextButton(
                                                          onPressed: () =>
                                                              Navigator.pop(
                                                                context,
                                                                true,
                                                              ),
                                                          child: Text("Delete"),
                                                        ),
                                                      ],
                                                    ),
                                                  );

                                                  if (confirm == true) {
                                                    await session.delete();
                                                    setState(() {
                                                      sessions.remove(session);
                                                      final dateKey =
                                                          DateFormat(
                                                            'yyyy-MM-dd',
                                                          ).format(
                                                            session.startTime,
                                                          );
                                                      groupedLogs[dateKey]
                                                          ?.remove(session);
                                                      if (groupedLogs[dateKey]
                                                              ?.isEmpty ??
                                                          false) {
                                                        groupedLogs.remove(
                                                          dateKey,
                                                        );
                                                        // Ensure deleted date remains in allDates
                                                        if (!groupedLogs
                                                                .containsKey(
                                                                  dateKey,
                                                                ) &&
                                                            !allDates.contains(
                                                              dateKey,
                                                            )) {
                                                          allDates.add(dateKey);
                                                          allDates.sort(
                                                            (a, b) =>
                                                                b.compareTo(a),
                                                          );
                                                        }
                                                      }
                                                    });
                                                  }
                                                }
                                              },
                                              itemBuilder: (context) => [
                                                PopupMenuItem(
                                                  value: 'edit',
                                                  child: Text('Edit'),
                                                ),
                                                PopupMenuItem(
                                                  value: 'delete',
                                                  child: Text('Delete'),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.timer,
                                              size: 18,
                                              color: Colors.black,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              '${session.durationInMinutes} minutes',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.grey[700],
                                              ),
                                            ),
                                            SizedBox(width: 16),
                                            Icon(
                                              Icons.access_time,
                                              size: 18,
                                              color: Colors.black,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              'Started: ${DateFormat('hh:mm a').format(session.startTime)}',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.grey[700],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ],
                        );
                      }
                    }
                  })(),
                ),
                if ((selectedDate != null || allDates.isNotEmpty))
                  Padding(
                    padding: const EdgeInsets.only(left: 16.0, bottom: 8),
                    child: Text(
                      'Total time studied: ${_formattedTotalDuration()}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: MaterialStatePropertyAll(
                      const Color.fromARGB(255, 245, 148, 148),
                    ),
                  ),
                  onPressed: () async {
                    String? dateToClear;
                    if (selectedDate != null) {
                      dateToClear = DateFormat(
                        'yyyy-MM-dd',
                      ).format(selectedDate!);
                    } else if (allDates.isNotEmpty &&
                        currentDateIndex >= 0 &&
                        currentDateIndex < allDates.length) {
                      dateToClear = allDates[currentDateIndex];
                    } else {
                      dateToClear = null;
                    }
                    if (dateToClear == null ||
                        !groupedLogs.containsKey(dateToClear))
                      return;
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text("Clear logs for this day?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: Text("Yes"),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      final sessionsToRemove = groupedLogs[dateToClear] ?? [];

                      for (var session in sessionsToRemove) {
                        session.delete(); // removes from Hive
                      }

                      setState(() {
                        sessions.removeWhere(
                          (s) =>
                              DateFormat('yyyy-MM-dd').format(s.startTime) ==
                              dateToClear,
                        );
                        groupedLogs.remove(dateToClear);

                        // Keep the cleared date in allDates so navigation still works
                        if (!allDates.contains(dateToClear)) {
                          allDates.add('${dateToClear}');
                          allDates.sort((a, b) => a.compareTo(b));
                        }

                        if (selectedDate != null &&
                            DateFormat('yyyy-MM-dd').format(selectedDate!) ==
                                dateToClear) {
                          selectedDate = null;
                        }

                        if (currentDateIndex >= allDates.length) {
                          currentDateIndex = allDates.length - 1;
                        }
                        if (currentDateIndex < 0) {
                          currentDateIndex = 0;
                        }
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("🗑️ Logs for $dateToClear cleared"),
                          duration: Duration(milliseconds: 600),
                          backgroundColor: const Color.fromARGB(
                            255,
                            245,
                            100,
                            100,
                          ),
                        ),
                      );
                    }
                  },
                  child: Text(
                    'Clear logs',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ],
            ),
            // FAB positioned at bottom right
            Positioned(
              bottom: 16,
              right: 16,
              child: FloatingActionButton(
                backgroundColor: Color.fromARGB(255, 165, 198, 248),
                child: Icon(Icons.add),
                onPressed: () => _showSessionDialog(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
