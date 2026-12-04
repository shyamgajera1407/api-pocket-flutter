import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// Logical sections displayed on the Settings screen.
enum SettingsSection {
  appearance,
  apiAuthentication,
  appPreferences,
  appGuide,
  about;

  /// Human-readable section title for UI headers.
  String get title {
    return switch (this) {
      SettingsSection.appearance => AppStrings.appearanceSectionTitle,
      SettingsSection.apiAuthentication => AppStrings.apiAuthSectionTitle,
      SettingsSection.appPreferences => AppStrings.appPreferencesSectionTitle,
      SettingsSection.appGuide => AppStrings.appGuideSectionTitle,
      SettingsSection.about => AppStrings.aboutSectionTitle,
    };
  }

  /// Semantic Eva Icon associated with each settings section.
  IconData get icon {
    return switch (this) {
      SettingsSection.appearance => EvaIcons.colorPaletteOutline,
      SettingsSection.apiAuthentication => EvaIcons.shieldOutline,
      SettingsSection.appPreferences => EvaIcons.settings2Outline,
      SettingsSection.appGuide => EvaIcons.layersOutline,
      SettingsSection.about => EvaIcons.infoOutline,
    };
  }
}
