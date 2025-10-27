// views/page_root/page_root.dart

import 'package:flutter/material.dart';

import 'package:studynest/pages/home/home.dart';
import 'package:studynest/pages/study/study_screen.dart';
import 'package:studynest/pages/timer/timer_screen.dart';
import 'package:studynest/pages/journal/journal_screen.dart';

class PageRoot extends StatefulWidget {
  const PageRoot({super.key});

  @override
  State<PageRoot> createState() => _PageRootState();
}

class _PageRootState extends State<PageRoot> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  void navigateTo(int index) {
    _controller.jumpToPage(index);
    setState(() {
      _currentPage = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (index) => setState(() => _currentPage = index),
              children: [
                HomePage(), TimerScreen(),
                StudyScreen(),

                JournalScreen(initialDate: DateTime.now()),
                //StatsScreen(),
              ],
            ),
          ),
          Theme(
            data: Theme.of(context).copyWith(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
            ),
            child: BottomNavigationBar(
              elevation: 0,
              type: BottomNavigationBarType.fixed,
              onTap: (value) {
                _controller.animateToPage(
                  value,
                  duration: Duration(milliseconds: 100),
                  curve: Curves.bounceIn,
                );
              },
              currentIndex: _currentPage,
              items: [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
                BottomNavigationBarItem(
                  icon: Icon(Icons.timer),
                  label: 'Timer',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.menu_book),
                  label: 'Study logs',
                ),

                BottomNavigationBarItem(
                  icon: Icon(Icons.edit_note),
                  label: 'Journal',
                ), // TODO: Replace icon with cute SVG
                // TODO: Add animated bunny when timer ends
              ],
            ),
          ),
        ],
      ),
    );
  }
}
