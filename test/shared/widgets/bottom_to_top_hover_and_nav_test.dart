import 'dart:ui';

import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/router/app_router.dart';
import 'package:api_pocket/core/theme/app_theme.dart';
import 'package:api_pocket/shared/widgets/common/bottom_to_top_hover_card.dart';
import 'package:api_pocket/shared/widgets/navigation/app_bottom_navigation.dart';
import 'package:api_pocket/shared/widgets/navigation/app_bottom_navigation_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('BottomToTopHoverEffect', () {
    testWidgets(
      'animates bottom-to-top fill on long press while preserving tap',
      (tester) async {
        var tapped = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 240,
                  height: 80,
                  child: BottomToTopHoverEffect(
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: InkWell(
                        onTap: () => tapped = true,
                        child: const Center(child: Text('Interactive Card')),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        expect(find.byType(FractionallySizedBox), findsNothing);

        // Quick tap works without triggering hover fill.
        await tester.tap(find.text('Interactive Card'));
        await tester.pumpAndSettle();
        expect(tapped, isTrue);

        // Holding down past long-press timeout activates bottom-to-top sweep.
        final gesture = await tester.startGesture(
          tester.getCenter(find.text('Interactive Card')),
        );
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 120));

        expect(find.byType(FractionallySizedBox), findsOneWidget);
        final sweepBox = tester.widget<FractionallySizedBox>(
          find.byType(FractionallySizedBox),
        );
        expect(sweepBox.heightFactor, greaterThan(0));

        await gesture.up();
        await tester.pumpAndSettle();
        expect(find.byType(FractionallySizedBox), findsNothing);
      },
    );

    testWidgets('animates bottom-to-top fill on mouse pointer hover', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 240,
                height: 80,
                child: BottomToTopHoverEffect(
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: Center(child: Text('Hover Card')),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(tester.getCenter(find.text('Hover Card')));
      await tester.pumpAndSettle();
      expect(find.byType(FractionallySizedBox), findsOneWidget);

      await mouse.moveTo(const Offset(1000, 1000));
      await tester.pumpAndSettle();
      expect(find.byType(FractionallySizedBox), findsNothing);
    });
  });

  group('AppBottomNavigation', () {
    testWidgets(
      'renders centered curved liquid-glass destinations in light and dark themes at 320dp',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        for (final theme in [AppTheme.light, AppTheme.dark]) {
          var selected = -1;

          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                extendBody: true,
                body: const Center(child: Text('Body Content')),
                bottomNavigationBar: AppBottomNavigation(
                  selectedIndex: 2,
                  onDestinationSelected: (index) => selected = index,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            find.byKey(const ValueKey('app_bottom_navigation_glass')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('app_bottom_nav_liquid_indicator')),
            findsOneWidget,
          );
          expect(find.byType(BackdropFilter), findsOneWidget);
          expect(find.text(AppStrings.navHome), findsOneWidget);
          expect(find.text(AppStrings.navHistory), findsOneWidget);
          expect(find.text(AppStrings.navSettings), findsOneWidget);

          await tester.tap(find.text(AppStrings.navHistory));
          await tester.pumpAndSettle();
          expect(selected, 1);

          await tester.tap(find.text(AppStrings.navHome));
          await tester.pumpAndSettle();
          expect(selected, 0);
        }
      },
    );

    testWidgets(
      'supports horizontal swipe right and left to switch tabs (Home -> History -> Settings -> History -> Home)',
      (tester) async {
        var currentIndex = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: StatefulBuilder(
              builder: (context, setState) {
                return Scaffold(
                  extendBody: true,
                  body: Center(child: Text('Tab $currentIndex')),
                  bottomNavigationBar: AppBottomNavigation(
                    selectedIndex: currentIndex,
                    onDestinationSelected: (index) {
                      setState(() => currentIndex = index);
                    },
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final navFinder = find.byKey(
          const ValueKey('app_bottom_navigation_glass'),
        );

        // Swipe right: Home (0) -> History (1)
        await tester.fling(navFinder, const Offset(120, 0), 600);
        await tester.pumpAndSettle();
        expect(currentIndex, 1);

        // Swipe right: History (1) -> Settings (2)
        await tester.fling(navFinder, const Offset(120, 0), 600);
        await tester.pumpAndSettle();
        expect(currentIndex, 2);

        // Swipe left: Settings (2) -> History (1)
        await tester.fling(navFinder, const Offset(-120, 0), 600);
        await tester.pumpAndSettle();
        expect(currentIndex, 1);

        // Swipe left: History (1) -> Home (0)
        await tester.fling(navFinder, const Offset(-120, 0), 600);
        await tester.pumpAndSettle();
        expect(currentIndex, 0);
      },
    );
  });

  group('AppBottomNavigationShell', () {
    testWidgets(
      'swiping the screen horizontally switches pages and updates bottom navigation in light and dark themes',
      (tester) async {
        for (final theme in [AppTheme.light, AppTheme.dark]) {
          var selectedIndex = 0;

          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: StatefulBuilder(
                builder: (context, setState) {
                  return AppBottomNavigationShell(
                    selectedIndex: selectedIndex,
                    onDestinationChanged: (index) {
                      setState(() => selectedIndex = index);
                    },
                    pages: const [
                      Scaffold(body: Center(child: Text('Screen Home'))),
                      Scaffold(body: Center(child: Text('Screen History'))),
                      Scaffold(body: Center(child: Text('Screen Settings'))),
                    ],
                  );
                },
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Screen Home'), findsOneWidget);
          expect(selectedIndex, 0);

          final pageViewFinder = find.byKey(
            const ValueKey('app_bottom_navigation_page_view'),
          );

          // Swipe screen right-to-left: Home (0) -> History (1)
          await tester.fling(pageViewFinder, const Offset(-300, 0), 800);
          await tester.pumpAndSettle();
          expect(selectedIndex, 1);
          expect(find.text('Screen History'), findsOneWidget);

          // Swipe screen right-to-left: History (1) -> Settings (2)
          await tester.fling(pageViewFinder, const Offset(-300, 0), 800);
          await tester.pumpAndSettle();
          expect(selectedIndex, 2);
          expect(find.text('Screen Settings'), findsOneWidget);

          // Swipe screen left-to-right: Settings (2) -> History (1)
          await tester.fling(pageViewFinder, const Offset(300, 0), 800);
          await tester.pumpAndSettle();
          expect(selectedIndex, 1);
          expect(find.text('Screen History'), findsOneWidget);

          // Tap Home in bottom navigation: History (1) -> Home (0)
          await tester.tap(find.text(AppStrings.navHome));
          await tester.pumpAndSettle();
          expect(selectedIndex, 0);
          expect(find.text('Screen Home'), findsOneWidget);

          // Tap Settings directly: Home (0) -> Settings (2)
          await tester.tap(find.text(AppStrings.navSettings));
          await tester.pumpAndSettle();
          expect(selectedIndex, 2);
          expect(find.text('Screen Settings'), findsOneWidget);
        }
      },
    );

    testWidgets('syncs screen swipes and taps with GoRouter ShellRoute', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: AppRoutes.home,
        routes: [
          ShellRoute(
            builder: (context, state, child) {
              final selectedIndex = switch (state.uri.path) {
                AppRoutes.history => 1,
                AppRoutes.settings => 2,
                _ => 0,
              };
              return AppBottomNavigationShell(
                selectedIndex: selectedIndex,
                routerChild: child,
                onDestinationChanged: (index) {
                  AppBottomNavigation.navigateToTab(
                    context,
                    index,
                    currentIndex: selectedIndex,
                  );
                },
                pages: const [
                  Scaffold(body: Center(child: Text('Route Home'))),
                  Scaffold(body: Center(child: Text('Route History'))),
                  Scaffold(body: Center(child: Text('Route Settings'))),
                ],
              );
            },
            routes: [
              GoRoute(
                path: AppRoutes.home,
                pageBuilder: (_, _) =>
                    const NoTransitionPage(child: SizedBox.shrink()),
              ),
              GoRoute(
                path: AppRoutes.history,
                pageBuilder: (_, _) =>
                    const NoTransitionPage(child: SizedBox.shrink()),
              ),
              GoRoute(
                path: AppRoutes.settings,
                pageBuilder: (_, _) =>
                    const NoTransitionPage(child: SizedBox.shrink()),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      );
      await tester.pumpAndSettle();

      expect(find.text('Route Home'), findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);

      final pageViewFinder = find.byKey(
        const ValueKey('app_bottom_navigation_page_view'),
      );

      await tester.fling(pageViewFinder, const Offset(-300, 0), 800);
      await tester.pumpAndSettle();
      expect(find.text('Route History'), findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.history);

      await tester.fling(pageViewFinder, const Offset(-300, 0), 800);
      await tester.pumpAndSettle();
      expect(find.text('Route Settings'), findsOneWidget);
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.settings,
      );

      await tester.tap(find.text(AppStrings.navHome));
      await tester.pumpAndSettle();
      expect(find.text('Route Home'), findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
    });
  });
}
