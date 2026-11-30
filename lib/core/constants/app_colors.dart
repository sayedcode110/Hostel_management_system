import 'package:flutter/material.dart';

/// Central colour palette (deep emerald + teal + gold accent).
/// Change colours here and every screen updates automatically.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF0D9488); // Teal
  static const Color primaryDark = Color(0xFF064E3B); // Deep emerald
  static const Color primaryLight = Color(0xFFE0F5F0); // Tinted tiles / pills
  static const Color secondary = Color(0xFF047857); // Emerald
  static const Color accent = Color(0xFF0EA5A4);
  static const Color gold = Color(0xFFFACC15); // Accent on dark surfaces
  static const Color amber = Color(0xFFF59E0B); // Accent on light surfaces

  // Surfaces
  static const Color background = Color(0xFFF6FAF9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE1ECEA);
  static const Color fieldFill = Color(0xFFEEF3F8);
  static const Color zebra = Color(0xFFF0FAF7);

  // Text
  static const Color textPrimary = Color(0xFF0B1B2B);
  static const Color textSecondary = Color(0xFF64748B);

  // Status
  static const Color success = Color(0xFF059669);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF0284C7);

  // Sidebar & Misc (Added to fix missing color errors)
  static const Color sidebar = Color(0xFFFFFFFF);
  static const Color sidebarSelected = Color(0xFFE0F5F0);
  static const Color muted = Color(0xFFF1F5F9);

  // Gradients
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF053B2F), Color(0xFF065F46), Color(0xFF0D9488)],
  );

  static const LinearGradient sidebarGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF053B2F), Color(0xFF065F46), Color(0xFF0B8A78)],
  );

  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF0D9488), Color(0xFF047857)],
  );

  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x120B1B2B), blurRadius: 20, offset: Offset(0, 8)),
  ];
}

/// Small reusable decorations so cards look identical everywhere.
class AppDecor {
  AppDecor._();

  static BoxDecoration card({double radius = 20}) => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.border),
    boxShadow: AppColors.softShadow,
  );

  static BoxDecoration hero({double radius = 24}) => BoxDecoration(
    gradient: AppColors.heroGradient,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: const [
      BoxShadow(
        color: Color(0x33064E3B),
        blurRadius: 24,
        offset: Offset(0, 10),
      ),
    ],
  );

  /// Gradient green button decoration (Sign in / Logout style).
  static BoxDecoration greenButton({double radius = 14}) => BoxDecoration(
    gradient: AppColors.buttonGradient,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: const [
      BoxShadow(color: Color(0x400D9488), blurRadius: 14, offset: Offset(0, 6)),
    ],
  );

  /// Soft decorative circles drawn on top of gradient banners.
  static Widget heroDecor() => Positioned.fill(
    child: IgnorePointer(
      child: Stack(
        children: [
          Positioned(right: 120, top: -150, child: _circle(300, 0.06)),
          Positioned(right: 260, bottom: -90, child: _circle(180, 0.05)),
        ],
      ),
    ),
  );

  static Widget _circle(double size, double opacity) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: opacity),
    ),
  );
}
