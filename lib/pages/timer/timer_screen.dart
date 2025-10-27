import 'dart:async';

import 'package:flutter/material.dart';

import 'package:lottie/lottie.dart';

import 'package:studynest/pages/timer/widgets/focus_timerwidget.dart';
import 'package:studynest/pages/timer/widgets/stop_watchwidget.dart';
import 'package:studynest/theme/gradient.dart';

class TimerScreen extends StatefulWidget {
  TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  int selectedDuration = 0;

  String? subject;
  bool isRunning = false;
  bool isFocusMode = true; // default to Focus Timer
  DateTime? stopwatchStartTime;
  Timer? stopwatchTimer;
  Duration stopwatchDuration = Duration.zero;
  bool showCustomInput = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: GradientScaffoldGreen(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Center(
            child: Text(
              isFocusMode ? '🎯 Timer' : '🎯 Stopwatch',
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
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 1.3 * kToolbarHeight),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    alignment: Alignment.center,
                    child: ToggleButtons(
                      isSelected: [isFocusMode, !isFocusMode],
                      onPressed: (index) {
                        setState(() {
                          isFocusMode = index == 0;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      selectedColor: Colors.white,
                      color: Colors.black87,
                      fillColor: Color.fromARGB(
                        255,
                        45,
                        123,
                        241,
                      ), // soft sky blue
                      borderColor: Colors.grey.shade300,
                      selectedBorderColor: Color(0xFF77AAF6),
                      splashColor: Color.fromARGB(176, 0, 204, 255),
                      constraints: BoxConstraints(minHeight: 25, minWidth: 68),
                      textStyle: TextStyle(
                        fontFamily: 'Quicksand',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      children: const [
                        Text('Timer', style: TextStyle(fontSize: 12)),
                        Text('Stopwatch', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  Center(
                    child: Text(
                      '    Let\'s study together! 📖✨',
                      style: TextStyle(fontSize: 10),
                    ),
                  ),
                  SizedBox(height: 23),
                  Stack(
                    children: [
                      Offstage(
                        offstage: !isFocusMode,
                        child: FocusTimerwidget(),
                      ),
                      Offstage(offstage: isFocusMode, child: StopWatchwidget()),
                    ],
                  ),

                  SizedBox(height: 50),
                  // Pushes next content to bottom if space available
                  // 🎞️ Character Animation
                  SizedBox(
                    height: 100, // or use MediaQuery for dynamic sizing
                    child: Lottie.asset('assets/animations/book.json'),
                  ),

                  // 📝 Quote
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '"Small steps every day lead to big results!"',
                      style: TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Fredoka',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  //Spacer(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
