// lib/theme/theme.dart
import 'package:flutter/material.dart';

final ThemeData mindscribeTheme = ThemeData(
  fontFamily: 'Quicksand',
  brightness: Brightness.light,
  scaffoldBackgroundColor: Color(0xFFFFFCF2),
  primaryColor: Color(0xFFA8E6CF),
  hintColor: Color(0xFFD1C4E9),
  cardColor: Colors.white,
  canvasColor: Colors.white,
  textTheme: TextTheme(
    headlineLarge: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.bold,
      color: Color(0xFF3E3E3E),
    ),
    bodyMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.normal,
      color: Color(0xFF3E3E3E),
    ),
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: Color(0xFFA8E6CF),
    elevation: 0,
    titleTextStyle: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      color: Color(0xFF3E3E3E),
    ),
    iconTheme: IconThemeData(color: Color(0xFF3E3E3E)),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFD1C4E9),
      foregroundColor: Color(0xFF3E3E3E),
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      textStyle: TextStyle(fontWeight: FontWeight.w600),
    ),
  ),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: Color(0xFFFFF9D5),
    selectedItemColor: Colors.black87,
    unselectedItemColor: Colors.grey,
    selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: Color(0xFFD1C4E9)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: Color(0xFFA8E6CF), width: 2),
    ),
  ),
);
