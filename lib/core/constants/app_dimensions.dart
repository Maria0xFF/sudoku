import 'package:flutter/material.dart';

class AppDimensions {
  AppDimensions._();

  // Maximum content width
  static const double maxContentWidth = 520;

  // Horizontal page padding
  static const double horizontalPadding = 24;

  // Responsive page padding
  static double pagePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (width < 360) return 16;
    if (width < 600) return 24;
    return 32;
  }

  // Available content width
  static double contentWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final padding = pagePadding(context) * 2;

    return (width - padding).clamp(0, maxContentWidth);
  }

  // Responsive scale
  static double scale(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (width < 280) return 0.85;
    if (width < 300) return 0.90;
    if (width < 320) return 0.95;

    return 1.0;
  }

  // Responsive font size
  static double fontSize(BuildContext context, double size) {
    return size * scale(context);
  }

  // Responsive element size
  static double elementSize(BuildContext context, double size) {
    return size * scale(context);
  }

  // Responsive spacing
  static double spacing(BuildContext context, double size) {
    return size * scale(context);
  }
}
