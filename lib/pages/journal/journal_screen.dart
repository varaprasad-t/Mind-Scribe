import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:studynest/models/journal_entry.dart';
import 'package:studynest/pages/journal/widgets/journal_entry.dart';

import 'package:studynest/theme/gradient.dart';
import 'package:characters/characters.dart';

Map<String, String> moodToEmoji = {
  "Happy": "😊",
  "Excited": "🥳",
  "Grateful": "🤗",
  "Calm": "😌",
  "Focused": "🤓",
  "Meh": "😐",
  "Sleepy": "😴",
  "Sad": "😢",
  "Angry": "😡",
  "Tired": "😫",
  "Confused": "😕",
  "Anxious": "😅",
  "Stressed": "🤯",
  "Overwhelmed": "😭",
  "Done With Life": "🫠",
};

class JournalScreen extends StatefulWidget {
  final DateTime initialDate;
  final JournalEntry? existing;

  JournalScreen({Key? key, required this.initialDate, this.existing})
    : super(key: key);

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  DateTime? selectedDate;
  int currentDateIndex = 0;
  List<String> allDates = [];

  List<JournalEntry> getEntriesForCurrentDate(Box<JournalEntry> box) {
    String targetDate;
    if (selectedDate != null) {
      targetDate = DateFormat('yyyy-MM-dd').format(selectedDate!);
    } else if (allDates.isNotEmpty &&
        currentDateIndex >= 0 &&
        currentDateIndex < allDates.length) {
      targetDate = allDates[currentDateIndex];
    } else {
      return [];
    }

    return box.values
        .where((entry) => entry.date.startsWith(targetDate))
        .toList();
  }

  @override
  void initState() {
    super.initState();

    DateTime today = DateTime.now();
    DateTime earliest = today.subtract(Duration(days: 10000));
    DateTime current = DateTime(earliest.year, earliest.month, earliest.day);

    while (!current.isAfter(today)) {
      allDates.add(DateFormat('yyyy-MM-dd').format(current));
      current = current.add(Duration(days: 1));
    }

    final formattedInitDate = DateFormat(
      'yyyy-MM-dd',
    ).format(widget.initialDate);
    currentDateIndex = allDates.indexOf(formattedInitDate);
    selectedDate = widget.initialDate;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffoldGreen(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Center(
          child: Text(
            '📒Journal',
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
      ),
      body: SafeArea(
        child: Center(
          child: Stack(
            children: [
              ValueListenableBuilder(
                valueListenable: Hive.box<JournalEntry>(
                  'journal_entry',
                ).listenable(),
                builder: (context, Box<JournalEntry> box, _) {
                  if (allDates.isEmpty && box.isNotEmpty) {
                    final uniqueDates =
                        box.values.map((entry) => entry.date).toSet().toList()
                          ..sort();
                    allDates = uniqueDates;
                    if (selectedDate != null) {
                      final formatted = DateFormat(
                        'yyyy-MM-dd',
                      ).format(selectedDate!);
                      currentDateIndex = allDates.indexOf(formatted);
                    } else {
                      currentDateIndex = allDates.length - 1;
                    }
                  }
                  final entries = getEntriesForCurrentDate(box);
                  // Only allow one entry per day
                  return Column(
                    children: [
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
                                      (allDates.isNotEmpty &&
                                              currentDateIndex >= 0
                                          ? DateTime.parse(
                                              allDates[currentDateIndex],
                                            )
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
                                    currentDateIndex = allDates.indexOf(
                                      selected,
                                    );
                                  });
                                }
                              },
                              child: Text(
                                selectedDate != null
                                    ? DateFormat(
                                        'MMM d, y',
                                      ).format(selectedDate!)
                                    : (allDates.isNotEmpty &&
                                          currentDateIndex >= 0 &&
                                          currentDateIndex < allDates.length)
                                    ? DateFormat('MMM d, y').format(
                                        DateTime.parse(
                                          allDates[currentDateIndex],
                                        ),
                                      )
                                    : DateFormat(
                                        'MMM d, y',
                                      ).format(DateTime.now()),
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
                                  foreground: Paint()
                                    ..shader =
                                        LinearGradient(
                                          colors: [
                                            Color.fromARGB(255, 37, 92, 114),
                                            Color(0xFF3B82F6),
                                          ],
                                        ).createShader(
                                          Rect.fromLTWH(100, 0, 200, 70),
                                        ),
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
                      if (entries.isNotEmpty)
                        // Enhanced UI: Fade-in animation, heading, mood tagline, and premium card styling
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 0,
                              vertical: 10,
                            ),
                            child: Builder(
                              builder: (context) {
                                final entry = entries[0];
                                return Center(
                                  child: SingleChildScrollView(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      child: AnimatedOpacity(
                                        opacity: 1.0,
                                        duration: Duration(milliseconds: 400),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            // --- Section Heading ---
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 10.0,
                                                  ),
                                              child: Text(
                                                "✨ Your Entry This Day ✨",
                                                style: TextStyle(
                                                  fontSize: 26,
                                                  fontWeight: FontWeight.bold,
                                                  fontFamily: 'Fredoka',
                                                  foreground: Paint()
                                                    ..shader =
                                                        LinearGradient(
                                                          colors: [
                                                            Color(0xFF3B82F6),
                                                            Color(0xFF9333EA),
                                                          ],
                                                        ).createShader(
                                                          Rect.fromLTWH(
                                                            0,
                                                            0,
                                                            300,
                                                            70,
                                                          ),
                                                        ),
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                            SizedBox(height: 8),
                                            // --- Date Card (Modern, subtle) ---
                                            Card(
                                              elevation: 6,
                                              shadowColor: Colors.blueGrey
                                                  .withOpacity(0.18),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(18),
                                              ),
                                              color: Color(0xFFE3F2FD),
                                              margin: EdgeInsets.only(
                                                bottom: 16,
                                              ),
                                              child: ListTile(
                                                leading: Icon(
                                                  Icons.calendar_today_rounded,
                                                  color: Color(0xFF1565C0),
                                                ),
                                                title: Text(
                                                  DateFormat(
                                                    'EEEE, MMMM d, y',
                                                  ).format(
                                                    DateTime.parse(entry.date),
                                                  ),
                                                  style: TextStyle(
                                                    fontFamily: 'Fredoka',
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 18,
                                                    color: Color(0xFF1565C0),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            // --- Mood Tagline Card (NEW) ---
                                            Card(
                                              elevation: 4,
                                              shadowColor: Colors.orange
                                                  .withOpacity(0.14),
                                              color: Colors.orange.shade50,
                                              margin: EdgeInsets.only(
                                                bottom: 16,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 18.0,
                                                      horizontal: 24,
                                                    ),
                                                child: Center(
                                                  child: Text(
                                                    "${moodToEmoji[entry.mood] ?? '❓'} You’re feeling ${entry.mood ?? 'Unknown'} today",
                                                    style: TextStyle(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontFamily: 'Fredoka',
                                                      color: Colors.deepOrange,
                                                    ),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            // --- Image Card (if exists, w/ header) ---
                                            if (entry.imagepath != null &&
                                                entry.imagepath!.isNotEmpty)
                                              Card(
                                                elevation: 8,
                                                shadowColor: Colors.deepPurple
                                                    .withOpacity(0.20),
                                                color: Color(0xFFF3E5F5),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                margin: EdgeInsets.only(
                                                  bottom: 16,
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .stretch,
                                                  children: [
                                                    Padding(
                                                      padding: EdgeInsets.only(
                                                        left: 18,
                                                        top: 14,
                                                        bottom: 2,
                                                      ),
                                                      child: Text(
                                                        "📷 Memory Snap",
                                                        style: TextStyle(
                                                          fontFamily: 'Fredoka',
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize: 17,
                                                          color: Colors
                                                              .purple[700],
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(height: 6),
                                                    ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                      child: AspectRatio(
                                                        aspectRatio: 16 / 9,
                                                        child: Image.file(
                                                          File(
                                                            entry.imagepath!,
                                                          ),
                                                          fit: BoxFit.cover,
                                                          width:
                                                              double.infinity,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            // --- Mood Card (centered, soft orange) ---

                                            // --- Thoughts Card (elegant, dashed border) ---
                                            Card(
                                              color: Color(0xFFE8F5E9),
                                              elevation: 7,
                                              shadowColor: Colors.green
                                                  .withOpacity(0.16),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(18),
                                              ),
                                              margin: EdgeInsets.only(
                                                bottom: 20,
                                              ),
                                              child: Stack(
                                                children: [
                                                  // Dashed border painter
                                                  Positioned.fill(
                                                    child: IgnorePointer(
                                                      child: CustomPaint(
                                                        painter:
                                                            _DashedBorderPainter(
                                                              color: Colors
                                                                  .green[300]!,
                                                              radius: 18,
                                                              dashWidth: 8,
                                                              dashSpace: 5,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          26,
                                                        ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          "💭 Thoughts",
                                                          style: TextStyle(
                                                            fontSize: 20,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontFamily:
                                                                'Fredoka',
                                                            color: Colors
                                                                .green[800],
                                                          ),
                                                        ),
                                                        SizedBox(height: 18),
                                                        Text(
                                                          "“${entry.text}”",
                                                          style: TextStyle(
                                                            fontSize: 18,
                                                            fontFamily:
                                                                'Fredoka',
                                                            fontStyle: FontStyle
                                                                .italic,
                                                            height: 1.8,
                                                            color: Colors.black
                                                                .withOpacity(
                                                                  0.85,
                                                                ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            // --- Edit Button (floating, gradient) ---
                                            Center(
                                              child: Container(
                                                height: 50,
                                                width: 180,
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(30),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.deepPurple
                                                          .withOpacity(0.3),
                                                      blurRadius: 10,
                                                      offset: Offset(0, 4),
                                                    ),
                                                  ],
                                                  gradient: LinearGradient(
                                                    colors: [
                                                      Color(0xFF7F00FF),
                                                      Color(0xFFE100FF),
                                                    ],
                                                  ),
                                                ),
                                                child: Material(
                                                  color: Colors.transparent,
                                                  borderRadius:
                                                      BorderRadius.circular(30),
                                                  child: InkWell(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          30,
                                                        ),
                                                    onTap: () async {
                                                      final result =
                                                          await Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (_) =>
                                                                  JournalEdit(
                                                                    initialDate:
                                                                        DateTime.parse(
                                                                          entry
                                                                              .date,
                                                                        ),
                                                                    existing:
                                                                        entry,
                                                                  ),
                                                            ),
                                                          );
                                                      if (result == true) {
                                                        final box =
                                                            Hive.box<
                                                              JournalEntry
                                                            >('journal_entry');
                                                        final freshEntry = box
                                                            .values
                                                            .firstWhere(
                                                              (e) =>
                                                                  e.key ==
                                                                  entry.key,
                                                              orElse: () =>
                                                                  entry,
                                                            );
                                                        setState(() {
                                                          // force update
                                                          selectedDate =
                                                              DateTime.parse(
                                                                freshEntry.date,
                                                              );
                                                        });
                                                      }
                                                    },
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Icon(
                                                          Icons.edit,
                                                          color: Colors.white,
                                                          size: 22,
                                                        ),
                                                        SizedBox(width: 8),
                                                        Text(
                                                          'Edit Entry ✏️',
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontFamily:
                                                                'Fredoka',
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 16,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        )
                      else
                        Expanded(
                          child: Center(
                            child: Container(
                              margin: EdgeInsets.symmetric(horizontal: 26),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFFe3f0ff),
                                    Color(0xFFfdfcff),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 10,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 36,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.self_improvement,
                                    size: 60,
                                    color: Color(0xFF3B82F6),
                                  ),
                                  SizedBox(height: 20),
                                  Text(
                                    "No Journal Entry Yet",
                                    style: TextStyle(
                                      fontSize: 23,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Fredoka',
                                      color: Color(0xFF3B82F6),
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    "Reflect on your day and add a memory, mood, and thoughts.",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: Colors.blueGrey[700],
                                      fontFamily: 'Fredoka',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (entries.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                final DateTime targetDate =
                                    selectedDate ??
                                    DateTime.parse(allDates[currentDateIndex]);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) {
                                      return JournalEdit(
                                        initialDate: targetDate,
                                      );
                                    },
                                  ),
                                );
                              },
                              style:
                                  ElevatedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(vertical: 5),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 0,
                                    textStyle: TextStyle(
                                      fontFamily: 'Fredoka',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                    backgroundColor: null,
                                  ).copyWith(
                                    backgroundColor:
                                        MaterialStateProperty.resolveWith<
                                          Color?
                                        >((Set<MaterialState> states) {
                                          return null;
                                        }),
                                    // Add a soft blue/purple gradient
                                    surfaceTintColor: MaterialStateProperty.all(
                                      Colors.transparent,
                                    ),
                                  ),
                              child: Ink(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF3B82F6),
                                      Color(0xFF8B5CF6),
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Container(
                                  alignment: Alignment.center,
                                  constraints: BoxConstraints(minHeight: 48),
                                  child: Text(
                                    "+ Add Entry",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontFamily: 'Fredoka',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom dashed border painter for the thoughts card
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double dashWidth;
  final double dashSpace;
  _DashedBorderPainter({
    required this.color,
    this.radius = 14,
    this.dashWidth = 7,
    this.dashSpace = 4,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );
    _drawDashedRRect(canvas, rrect, paint, dashWidth, dashSpace);
  }

  void _drawDashedRRect(
    Canvas canvas,
    RRect rrect,
    Paint paint,
    double dashWidth,
    double dashSpace,
  ) {
    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics().toList();
    for (final metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final len = (distance + dashWidth < metric.length)
            ? dashWidth
            : metric.length - distance;
        canvas.drawPath(metric.extractPath(distance, distance + len), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => false;
}
