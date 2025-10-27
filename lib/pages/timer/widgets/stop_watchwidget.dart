import 'dart:async';

import 'package:flutter/material.dart';
import 'package:studynest/pages/timer/widgets/stopwatch_running.dart';

class StopWatchwidget extends StatefulWidget {
  StopWatchwidget({super.key});

  @override
  State<StopWatchwidget> createState() => _StopWatchwidgetState();
}

class _StopWatchwidgetState extends State<StopWatchwidget> {
  Timer? _timer;
  DateTime? _startTime;
  Duration _elapsed = Duration.zero;
  String subject = '';
  TextEditingController _sub = TextEditingController();

  void startStopwatch() {
    _startTime = DateTime.now();
    _timer = Timer.periodic(Duration(seconds: 1), (_) {
      final now = DateTime.now();
      _elapsed = now.difference(_startTime!);
      setState(() {}); // To refresh UI
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: Column(
        children: [
          SizedBox(height: 30),
          Text(
            '🌟Stopwatch Mode🌟',
            style: TextStyle(
              //color: Colors.white,
              foreground: Paint()
                ..shader = LinearGradient(
                  colors: [
                    const Color.fromARGB(255, 255, 0, 221),
                    const Color.fromARGB(255, 105, 0, 252),
                  ],
                ).createShader(Rect.fromLTWH(100, 0, 200, 70)),
            ),
          ),
          SizedBox(height: 20),
          Text(
            '00:00:00',
            style: TextStyle(fontSize: 40, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return StopwatchRunning(time: 10, subject: subject);
                  },
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: Text('Start', style: TextStyle(fontSize: 18)),
          ),
          SizedBox(height: 40),
          Center(child: Text('What are you studying? ✨📝')),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
            child: TextField(
              controller: _sub,

              decoration: InputDecoration(
                hintText: "e.g. 📐 Math, 🔬 Science, 🎨 Arts",
                hintStyle: TextStyle(fontSize: 12, color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  subject = _sub.text;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
