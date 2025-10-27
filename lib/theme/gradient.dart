import 'package:flutter/material.dart';

class GradientScaffoldGreen extends StatelessWidget {
  Widget? floatingActionButton;
  final PreferredSizeWidget? appBar;
  final Widget body;

  GradientScaffoldGreen({super.key, this.appBar, required this.body});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      floatingActionButton: floatingActionButton,
      extendBodyBehindAppBar: true,
      appBar: appBar,
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 119, 170, 246), // light sky blue
              Color(0xFFFFF9D5), // periwinkle base
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: body,
      ),
    );
  }
}
