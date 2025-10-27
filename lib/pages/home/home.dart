import 'package:flutter/material.dart';

import 'package:studynest/theme/gradient.dart';

class HomePage extends StatefulWidget {
  HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return GradientScaffoldGreen(
      body: Center(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Welcome to BrainPoint!',
                style: Theme.of(context).textTheme.headlineLarge!.copyWith(
                  fontFamily: 'Fredoka',
                  fontSize: 30, // Override only font
                ),
              ),
              Text(
                "Swipe to start->",
                style: Theme.of(context).textTheme.headlineLarge!.copyWith(
                  fontFamily: 'Fredoka',
                  fontSize: 30,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
