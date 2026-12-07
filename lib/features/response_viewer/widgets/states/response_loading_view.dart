import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:api_pocket/shared/widgets/feedback/loader.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// Centered loading indicator with an explicit request cancellation action.
class ResponseLoadingView extends StatelessWidget {
  const ResponseLoadingView({super.key, required this.onCancel});

  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLoader.fullScreen(
              message: AppStrings.sendingRequestMessage,
            ),
            const SizedBox(height: AppSizes.sm),
            AppButton.outlined(
              label: AppStrings.cancelRequest,
              icon: EvaIcons.closeCircleOutline,
              onPressed: onCancel,
            ),
          ],
        ),
      ),
    );
  }
}
