import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:studynest/pages/timer/widgets/timer_running.dart';

class FocusTimerwidget extends StatefulWidget {
  FocusTimerwidget({super.key});

  @override
  State<FocusTimerwidget> createState() => _FocusTimerwidgetState();
}

class _FocusTimerwidgetState extends State<FocusTimerwidget> {
  TextEditingController _sub = TextEditingController();

  bool showCustomInput = false;
  int selectedDuration = 0;
  String subject = '';
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '🌟Choose Your Focus Mode🌟',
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
        Wrap(
          spacing: 10,
          children: [
            GestureDetector(
              onTap: () {
                setState(() {
                  showCustomInput = false;
                  selectedDuration = 25;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: selectedDuration == 25
                      ? Color(0xFFE6E6FA)
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: Text('🍅\nPomodoro\n25min', textAlign: TextAlign.center),
              ),
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  showCustomInput = false;
                  selectedDuration = 50;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                decoration: BoxDecoration(
                  color: selectedDuration == 50
                      ? Color(0xFFE6E6FA)
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: Text('📚\nLong\n50min', textAlign: TextAlign.center),
              ),
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  showCustomInput = true;
                  selectedDuration = -1;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 28, vertical: 23),
                decoration: BoxDecoration(
                  color: selectedDuration == -1
                      ? Color(0xFFE6E6FA)
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: Text('⚙️\nCustom', textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
        SizedBox(height: 20),
        if (showCustomInput)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
            child: TextField(
              enableInteractiveSelection: false,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Enter custom duration (in minutes)⏰',
                labelStyle: TextStyle(fontSize: 12, color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onChanged: (value) {
                final minutes = int.tryParse(value);
                if (minutes != null && minutes > 0) {
                  setState(() {
                    selectedDuration = minutes;
                  });
                } else {
                  setState(() {
                    selectedDuration = 0;
                  });
                }
              },
            ),
          ),

        SizedBox(height: 20),
        selectedDuration > 0
            ? Column(
                children: [
                  Text(
                    '⏳ Duration: $selectedDuration mins\n.    ready to start 🚀',
                  ),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return TimerRunning(
                              time: selectedDuration,
                              subject: subject,
                            );
                          },
                        ),
                      );
                      // Navigate to timer screen or start timer
                    },
                    child: Text('Start studying'),
                  ),
                ],
              )
            : Text(
                'Select a valid duration to continue ',
                style: TextStyle(
                  color: const Color.fromARGB(255, 223, 94, 85),
                  fontWeight: FontWeight.w400,
                ),
              ),
        SizedBox(height: 20),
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
    );
  }
}
