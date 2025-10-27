import 'dart:async';

import 'package:flutter/material.dart';

import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lottie/lottie.dart';

import 'package:studynest/theme/gradientblue.dart';
import 'package:hive/hive.dart';
import 'package:studynest/models/study_session.dart';

class StopwatchRunning extends StatefulWidget {
  int time;
  String? subject;

  StopwatchRunning({super.key, required this.time, this.subject});

  @override
  State<StopwatchRunning> createState() => _TimerRunningState();
}

class _TimerRunningState extends State<StopwatchRunning>
    with TickerProviderStateMixin {
  late Duration _elapsed;
  late Timer _timer;
  late DateTime _startTime;
  late AnimationController _lottieController;
  AudioPlayer _player = AudioPlayer();

  bool _isPaused = false;
  Duration _pausedDuration = Duration.zero;

  @override
  void initState() {
    _elapsed = Duration.zero;
    super.initState();
    _lottieController = AnimationController(vsync: this);
    _player = AudioPlayer();
    _setupAudio();
    _startTime = DateTime.now();
    Future.delayed(Duration.zero, () {
      _startTimer();
    });
  }

  void _pauseTimer() {
    _lottieController.stop();
    _timer?.cancel();
    _pausedDuration = DateTime.now().difference(_startTime) - _elapsed;
    setState(() {
      _isPaused = true;
    });
  }

  void _resumeTimer() {
    _startTime = DateTime.now().subtract(_elapsed);
    _lottieController.repeat(); // or .forward() if one-shot
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        _elapsed = DateTime.now().difference(_startTime);
      });
    });

    setState(() {
      _isPaused = false;
    });
  }

  Future<void> _setupAudio() async {
    await _player.setAsset('assets/audio/lamp.mp3');
    await _player.setLoopMode(LoopMode.one);
  }

  void _toggleMusic() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
    setState(() {}); // Triggers icon update
  }

  Future<void> _startTimer() async {
    if (_isPaused) return;
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        _elapsed = DateTime.now().difference(_startTime);
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formattedTime() {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(_elapsed.inHours);
    final minutes = twoDigits(_elapsed.inMinutes.remainder(60));
    final seconds = twoDigits(_elapsed.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: GradientScaffoldBlue(
        appBar: AppBar(
          actions: [
            IconButton(
              icon: Icon(!_player.playing ? Icons.music_off : Icons.music_note),
              onPressed: _toggleMusic,
            ),
          ],
          title: Center(
            child: widget.subject == null || widget.subject == ''
                ? Text('   Studying       ')
                : Text('         ${widget.subject}          '),
          ),
          backgroundColor: Colors.transparent,
          leading: IconButton(
            onPressed: () {
              if (_player.playing) {
                _player.stop();
              }
              Navigator.of(context).pop();
            },
            icon: Icon(Icons.arrow_back_ios_new_outlined),
          ),
        ),
        body: Center(
          child: Column(
            children: [
              SizedBox(height: 2 * kToolbarHeight),
              Text(
                "start:${DateFormat('MMM d, y – HH:mm').format(_startTime)}",
              ),
              Spacer(flex: 8),
              Text(
                _formattedTime(),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                  color: Colors.black87,
                ),
              ),
              Lottie.asset(
                'assets/animations/Booktimer.json',
                controller: _lottieController,
                onLoaded: (composition) {
                  _lottieController
                    ..duration = composition.duration
                    ..repeat(); // or .forward() if you only want it once
                },
              ),
              ElevatedButton(
                onPressed: _isPaused ? _resumeTimer : _pauseTimer,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                child: Text(_isPaused ? 'Resume' : 'Pause'),
              ),
              Spacer(flex: 10),
              ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: MaterialStatePropertyAll(
                    const Color.fromARGB(255, 245, 148, 148),
                  ),
                ),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: Text('Are you sure?'),
                        actions: [
                          TextButton(
                            onPressed: () async {
                              if (_player.playing) {
                                _player.stop();
                              }
                              final box = await Hive.openBox<StudySession>(
                                'study_sessions',
                              );
                              await box.add(
                                StudySession(
                                  subject:
                                      widget.subject == null ||
                                          widget.subject == ''
                                      ? 'Untitled'
                                      : widget.subject,
                                  durationInMinutes: _elapsed.inMinutes,
                                  startTime: _startTime,
                                ),
                              );
                              Navigator.of(context).pop();
                              Navigator.of(context).pop(); // Closes the dialog
                              // Handle "Yes" action here
                            },
                            child: Text(
                              'Yes',
                              style: TextStyle(
                                color: const Color.fromARGB(255, 139, 38, 31),
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(
                                context,
                              ).pop(); // Just close the dialog
                            },
                            child: Text(
                              'No',
                              style: TextStyle(
                                color: const Color.fromARGB(255, 64, 114, 90),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
                child: Text('End session'),
              ),
              Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}
