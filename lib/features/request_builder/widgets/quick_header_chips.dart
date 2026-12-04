import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// Preset chips for quickly inserting common HTTP request headers.
class QuickHeaderChips extends StatelessWidget {
  const QuickHeaderChips({super.key, required this.onSelectPreset});

  final void Function(String key, String value) onSelectPreset;

  static const List<({String label, String key, String value})> _presets = [
    (
      label: 'Content-Type: JSON',
      key: 'Content-Type',
      value: 'application/json',
    ),
    (label: 'Accept: JSON', key: 'Accept', value: 'application/json'),
    (label: 'Authorization', key: 'Authorization', value: 'Bearer '),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.quickHeadersLabel, style: textTheme.labelMedium),
        const SizedBox(height: AppSizes.xs),
        Wrap(
          spacing: AppSizes.sm,
          runSpacing: AppSizes.xs,
          children: _presets
              .map(
                (preset) => ActionChip(
                  avatar: const Icon(EvaIcons.plus, size: AppSizes.iconSm),
                  label: Text(preset.label),
                  onPressed: () => onSelectPreset(preset.key, preset.value),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
