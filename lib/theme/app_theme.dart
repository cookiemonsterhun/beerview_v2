import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    fontFamily: 'Dynapuff', // must match exactly
    colorScheme: const ColorScheme.light(
      primary: Color(0xFFF0F0F5),
      secondary: Color(0xFFF7E416),
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(fontSize: 16),
    ),
  );
}
