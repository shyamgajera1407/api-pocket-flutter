import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:flutter/material.dart';

/// Reusable loading indicator with compact inline and full-screen variants.
class AppLoader extends StatelessWidget {
  const AppLoader.small({super.key, this.color, this.message})
    : _isFullScreen = false;

  const AppLoader.fullScreen({super.key, this.color, this.message})
    : _isFullScreen = true;

  final bool _isFullScreen;
  final Color? color;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final indicatorColor = color ?? Theme.of(context).colorScheme.primary;

    if (!_isFullScreen) {
      return SizedBox(
        width: AppSizes.loaderSm,
        height: AppSizes.loaderSm,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(indicatorColor),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: AppSizes.loaderMd,
              height: AppSizes.loaderMd,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(indicatorColor),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: AppSizes.md),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
