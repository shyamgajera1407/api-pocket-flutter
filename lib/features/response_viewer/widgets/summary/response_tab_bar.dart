import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:flutter/material.dart';

import '../../viewmodel/response_viewer_state.dart';

/// Tab bar switching between Body, Headers, Cookies, and Info views.
class ResponseTabBar extends StatelessWidget {
  const ResponseTabBar({
    super.key,
    required this.controller,
    required this.headerCount,
    required this.cookieCount,
    required this.onTabSelected,
  });

  final TabController controller;
  final int headerCount;
  final int cookieCount;
  final ValueChanged<ResponseTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final headersLabel = headerCount > 0
        ? '${AppStrings.responseHeadersTab} ($headerCount)'
        : AppStrings.responseHeadersTab;
    final cookiesLabel = cookieCount > 0
        ? '${AppStrings.responseCookiesTab} ($cookieCount)'
        : AppStrings.responseCookiesTab;

    return TabBar(
      controller: controller,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      onTap: (index) => onTabSelected(ResponseTab.values[index]),
      tabs: [
        const Tab(text: AppStrings.responseBodyTab),
        Tab(text: headersLabel),
        Tab(text: cookiesLabel),
        const Tab(text: AppStrings.responseInfoTab),
      ],
    );
  }
}
