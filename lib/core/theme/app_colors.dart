import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:flutter/material.dart';

/// Semantic color palette for light/dark themes and HTTP method chips.
abstract final class AppColors {
  static const Color primarySeed = Color(0xFF4F46E5);

  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);

  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);

  // HTTP method badge colors (light mode)
  static const Color methodGetLight = Color(0xFF16A34A);
  static const Color methodPostLight = Color(0xFFD97706);
  static const Color methodPutLight = Color(0xFF2563EB);
  static const Color methodDeleteLight = Color(0xFFDC2626);

  // HTTP method badge colors (dark mode)
  static const Color methodGetDark = Color(0xFF4ADE80);
  static const Color methodPostDark = Color(0xFFFBBF24);
  static const Color methodPutDark = Color(0xFF60A5FA);
  static const Color methodDeleteDark = Color(0xFFF87171);

  // HTTP status badge colors (light mode)
  static const Color status2xxLight = Color(0xFF16A34A);
  static const Color status3xxLight = Color(0xFF2563EB);
  static const Color status4xxLight = Color(0xFFD97706);
  static const Color status5xxLight = Color(0xFFDC2626);
  static const Color statusNeutralLight = Color(0xFF64748B);

  // HTTP status badge colors (dark mode)
  static const Color status2xxDark = Color(0xFF4ADE80);
  static const Color status3xxDark = Color(0xFF60A5FA);
  static const Color status4xxDark = Color(0xFFFBBF24);
  static const Color status5xxDark = Color(0xFFF87171);
  static const Color statusNeutralDark = Color(0xFF94A3B8);

  /// Returns the semantic accent color for [method] adapted to [brightness].
  static Color methodColor(HttpMethodType method, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (method) {
      HttpMethodType.get => isDark ? methodGetDark : methodGetLight,
      HttpMethodType.post => isDark ? methodPostDark : methodPostLight,
      HttpMethodType.put => isDark ? methodPutDark : methodPutLight,
      HttpMethodType.delete => isDark ? methodDeleteDark : methodDeleteLight,
    };
  }

  /// Returns the semantic accent color for an HTTP [statusCode] adapted to [brightness].
  static Color statusColor(int statusCode, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    if (statusCode >= 200 && statusCode < 300) {
      return isDark ? status2xxDark : status2xxLight;
    }
    if (statusCode >= 300 && statusCode < 400) {
      return isDark ? status3xxDark : status3xxLight;
    }
    if (statusCode >= 400 && statusCode < 500) {
      return isDark ? status4xxDark : status4xxLight;
    }
    if (statusCode >= 500 && statusCode < 600) {
      return isDark ? status5xxDark : status5xxLight;
    }
    return isDark ? statusNeutralDark : statusNeutralLight;
  }
}
