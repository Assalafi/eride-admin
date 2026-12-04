import 'package:flutter/material.dart';

/// Central colour palette for the eRide Driver app.
///
/// Every screen must source colours from here so the brand stays consistent.
class AppColors {
  AppColors._();

  static const Color navy = Color(0xFF11183B);
  static const Color navyDark = Color(0xFF0C1232);
  static const Color navyMid = Color(0xFF087B58);
  static const Color teal = Color(0xFF078C62);
  static const Color mint = Color(0xFFE5F7EF);
  static const Color pageBackground = Color(0xFFF8FAFB);
  static const Color ink = Color(0xFF182039);
  static const Color muted = Color(0xFF5F6B80);
  static const Color success = Color(0xFF0B9A51);
  static const Color warning = Color(0xFFE39A22);
  static const Color danger = Color(0xFFE5484D);
  static const Color stroke = Color(0xFFE2E7EF);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF078C62), Color(0xFF006B4A), Color(0xFF005943)],
  );
}
