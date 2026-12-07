import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

import '../../model/settings_section.dart';
import '../common/settings_section_header.dart';
import '../common/settings_tile.dart';

/// Settings section linking to the step-by-step Setup & Usage Guide.
class AppGuideSection extends StatelessWidget {
  const AppGuideSection({super.key, required this.onOpenGuide});

  final VoidCallback onOpenGuide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSectionHeader(
          icon: SettingsSection.appGuide.icon,
          title: SettingsSection.appGuide.title,
          trailingBadge: AppStrings.appGuideBannerBadge,
        ),
        const SizedBox(height: AppSizes.md),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: SettingsTile(
            key: const ValueKey('settings_app_guide_tile'),
            icon: EvaIcons.layersOutline,
            title: AppStrings.appGuideTileTitle,
            subtitle: AppStrings.appGuideTileSubtitle,
            showChevron: true,
            onTap: onOpenGuide,
          ),
        ),
      ],
    );
  }
}
