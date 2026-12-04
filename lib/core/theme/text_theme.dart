import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography builders using the Sen font and monospace helpers for code/JSON.
abstract final class AppTextTheme {
  /// Applies [GoogleFonts.sen] across all Material [TextTheme] slots.
  ///
  /// Builds directly onto `package:flutter/material.dart`'s [TextTheme]
  /// because `google_fonts: ^9.0.0` targets `material_ui`'s `TextTheme`.
  static TextTheme sen(TextTheme base) {
    return base.copyWith(
      displayLarge: GoogleFonts.sen(textStyle: base.displayLarge),
      displayMedium: GoogleFonts.sen(textStyle: base.displayMedium),
      displaySmall: GoogleFonts.sen(textStyle: base.displaySmall),
      headlineLarge: GoogleFonts.sen(textStyle: base.headlineLarge),
      headlineMedium: GoogleFonts.sen(textStyle: base.headlineMedium),
      headlineSmall: GoogleFonts.sen(textStyle: base.headlineSmall),
      titleLarge: GoogleFonts.sen(textStyle: base.titleLarge),
      titleMedium: GoogleFonts.sen(textStyle: base.titleMedium),
      titleSmall: GoogleFonts.sen(textStyle: base.titleSmall),
      bodyLarge: GoogleFonts.sen(textStyle: base.bodyLarge),
      bodyMedium: GoogleFonts.sen(textStyle: base.bodyMedium),
      bodySmall: GoogleFonts.sen(textStyle: base.bodySmall),
      labelLarge: GoogleFonts.sen(textStyle: base.labelLarge),
      labelMedium: GoogleFonts.sen(textStyle: base.labelMedium),
      labelSmall: GoogleFonts.sen(textStyle: base.labelSmall),
    );
  }

  /// Returns a monospace [TextStyle] suitable for JSON and header values.
  static TextStyle monospace(TextStyle? base) {
    return (base ?? const TextStyle()).copyWith(
      fontFamily: 'monospace',
      fontFamilyFallback: const ['Consolas', 'Courier New', 'monospace'],
    );
  }
}
