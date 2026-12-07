import 'package:api_pocket/core/theme/app_theme.dart';
import 'package:api_pocket/shared/widgets/feedback/app_top_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppTopMessage', () {
    testWidgets(
      'displays floating banner near top of screen rather than bottom',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: Center(
                child: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () {
                      AppTopMessage.show(
                        context,
                        message: 'Request history cleared.',
                      );
                    },
                    child: const Text('Trigger Message'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Trigger Message'));
        await tester.pumpAndSettle();

        final bannerFinder = find.byKey(const ValueKey('app_top_message'));
        expect(bannerFinder, findsOneWidget);
        expect(find.text('Request history cleared.'), findsOneWidget);

        final bannerRect = tester.getRect(bannerFinder);
        final screenHeight =
            tester.view.physicalSize.height / tester.view.devicePixelRatio;
        expect(bannerRect.top, lessThan(screenHeight * 0.25));
      },
    );
  });
}
