import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/shared/widgets/common/app_text_field.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// Search bar filtering history entries by URL, HTTP method, name, or status.
class HistorySearchField extends StatelessWidget {
  const HistorySearchField({
    super.key,
    required this.query,
    required this.onChanged,
  });

  final String query;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      value: query,
      hint: AppStrings.searchHistoryHint,
      prefixIcon: EvaIcons.searchOutline,
      showClearButton: true,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
    );
  }
}
