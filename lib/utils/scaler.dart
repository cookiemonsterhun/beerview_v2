// lib/utils/scaler.dart
import 'package:flutter/widgets.dart';

class Scale {
  static double wScale = 1.0;
  static double hScale = 1.0;

  /// Call this once (after MediaQuery is available) to initialize scaling.
  /// baseWidth and baseHeight are your design reference (e.g. 1080, 2400).
  static void init(BuildContext context, double baseWidth, double baseHeight) {
    final size = MediaQuery.of(context).size;
    wScale = size.width / baseWidth;
    hScale = size.height / baseHeight;

    // Debug print so you can confirm the numbers in the console
    // Remove this print when you stop debugging.
    debugPrint('SCALE INIT → device=${size.width.toStringAsFixed(1)}x${size.height.toStringAsFixed(1)}, '
        'wScale=${wScale.toStringAsFixed(3)}, hScale=${hScale.toStringAsFixed(3)}');
  }

  // width scaling (use for widths, radii, spreads)
  static double w(double value) => value * wScale;

  // height scaling (use for vertical gaps, paddings if you prefer)
  static double h(double value) => value * hScale;

  // text scaling — using width scale keeps text proportional to width
  static double sp(double value) => value * wScale;
}

