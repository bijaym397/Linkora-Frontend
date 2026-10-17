import 'package:flutter/material.dart';

class AppColors {
  // Splash Dark Theme Palette
  static const Color background = Color(0xFF050B18);
  static const Color backgroundSecondary = Color(0xFF091226);
  static const Color surfaceDark = Color(0xFF0E1A33);
  static const Color cardDark = Color(0xFF132247);
  static const Color cardBorder = Color(0x3300F2FE);
  static const Color cardBorderActive = Color(0x9900F2FE);

  // Primary Splash Neon / Cyan / Blue Accents
  static const Color primaryCyan = Color(0xFF00F2FE);
  static const Color primaryLightBlue = Color(0xFF38BDF8);
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color accentNeon = Color(0xFF00E5FF);

  // Landing Category Accent Colors
  static const Color buySellPurple = Color(0xFF7C3AED);
  static const Color buySellPurpleLight = Color(0xFF8B5CF6);

  static const Color findJobBlue = Color(0xFF2563EB);
  static const Color findJobBlueLight = Color(0xFF3B82F6);

  static const Color hireWorkerTeal = Color(0xFF059669);
  static const Color hireWorkerTealLight = Color(0xFF10B981);

  static const Color smartSearchCyan = Color(0xFF0284C7);
  static const Color smartSearchCyanLight = Color(0xFF06B6D4);

  // Text Palette
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  // Common Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryCyan, primaryLightBlue, primaryBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGlowGradient = LinearGradient(
    colors: [Color(0x3300F2FE), Color(0x112563EB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const RadialGradient backgroundRadial = RadialGradient(
    center: Alignment(0.0, -0.25),
    radius: 1.35,
    colors: [
      Color(0xFF0E1A38),
      Color(0xFF060C1B),
      Color(0xFF02040B),
    ],
  );
}
