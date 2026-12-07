import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

import '../../viewmodel/response_viewer_state.dart';

/// Action bar for switching Pretty/Raw body display modes and copying content.
class ResponseActionBar extends StatelessWidget {
  const ResponseActionBar({
    super.key,
    required this.copyLabel,
    required this.onCopy,
    this.leadingText,
    this.bodyViewMode,
    this.onBodyViewModeChanged,
  });

  final String copyLabel;
  final VoidCallback onCopy;
  final String? leadingText;
  final BodyViewMode? bodyViewMode;
  final ValueChanged<BodyViewMode>? onBodyViewModeChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showToggle = bodyViewMode != null && onBodyViewModeChanged != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.lg,
        AppSizes.md,
        AppSizes.lg,
        AppSizes.sm,
      ),
      child: Wrap(
        spacing: AppSizes.sm,
        runSpacing: AppSizes.sm,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (showToggle)
            SegmentedButton<BodyViewMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment<BodyViewMode>(
                  value: BodyViewMode.pretty,
                  label: Text(AppStrings.prettyMode),
                ),
                ButtonSegment<BodyViewMode>(
                  value: BodyViewMode.raw,
                  label: Text(AppStrings.rawMode),
                ),
              ],
              selected: {bodyViewMode!},
              onSelectionChanged: (selection) {
                if (selection.isNotEmpty) {
                  onBodyViewModeChanged!(selection.first);
                }
              },
            )
          else if (leadingText != null)
            Text(
              leadingText!,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          AppButton.outlined(
            label: copyLabel,
            icon: EvaIcons.copyOutline,
            onPressed: onCopy,
          ),
        ],
      ),
    );
  }
}
