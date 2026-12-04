import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/theme/app_theme.dart';
import 'package:api_pocket/data/models/request/header_model.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/features/request_builder/widgets/body_editor.dart';
import 'package:api_pocket/features/request_builder/widgets/headers_editor.dart';
import 'package:api_pocket/features/request_builder/widgets/url_input_bar.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrapWidget(
    Widget child, {
    double width = 400,
    ThemeMode themeMode = ThemeMode.light,
  }) {
    return MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: Scaffold(
        body: SizedBox(width: width, child: child),
      ),
    );
  }

  group('UrlInputBar', () {
    testWidgets(
      'renders modern stacked composer at 320dp in light and dark mode and triggers callbacks',
      (tester) async {
        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          String? typedUrl;
          var sendTapped = false;
          HttpMethodType? selectedMethod;

          await tester.pumpWidget(
            wrapWidget(
              UrlInputBar(
                method: HttpMethodType.get,
                url: '',
                urlError: null,
                enabledHeaderCount: 2,
                attachAuthToken: true,
                onMethodChanged: (m) => selectedMethod = m,
                onUrlChanged: (val) => typedUrl = val,
                onSend: () => sendTapped = true,
              ),
              width: 320,
              themeMode: mode,
            ),
          );

          expect(find.text('GET'), findsOneWidget);
          expect(find.text('POST'), findsOneWidget);
          expect(find.text('PUT'), findsOneWidget);
          expect(find.text('DELETE'), findsOneWidget);
          expect(find.text(AppStrings.sendRequest), findsOneWidget);

          await tester.enterText(
            find.byType(TextField),
            'https://api.example.com',
          );
          expect(typedUrl, 'https://api.example.com');

          await tester.tap(find.byIcon(EvaIcons.paperPlaneOutline));
          expect(sendTapped, isTrue);

          await tester.tap(find.text('POST'));
          await tester.pump();
          expect(selectedMethod, HttpMethodType.post);
        }
      },
    );
  });

  group('HeadersEditor', () {
    testWidgets('supports adding, editing, and deleting header rows', (
      tester,
    ) async {
      var addCalled = false;
      String? editedKey;
      String? removedId;

      await tester.pumpWidget(
        wrapWidget(
          SizedBox(
            height: 500,
            child: HeadersEditor(
              headers: const [
                HeaderModel(id: 'h1', key: 'Accept', value: 'application/json'),
              ],
              headerErrors: const {},
              onAddHeader: () => addCalled = true,
              onAddQuickHeader: (_, _) {},
              onToggleHeader: (_) {},
              onUpdateHeader: ({required id, key, value}) {
                if (key != null) editedKey = key;
              },
              onRemoveHeader: (id) => removedId = id,
            ),
          ),
        ),
      );

      await tester.enterText(find.widgetWithText(TextField, 'Accept'), 'X-Api');
      expect(editedKey, 'X-Api');

      await tester.tap(find.byIcon(EvaIcons.trash2Outline));
      expect(removedId, 'h1');

      await tester.tap(find.text(AppStrings.addHeader));
      expect(addCalled, isTrue);
    });
  });

  group('BodyEditor', () {
    testWidgets(
      'triggers Format callback when body is editable and non-empty',
      (tester) async {
        var formatTapped = false;

        await tester.pumpWidget(
          wrapWidget(
            SizedBox(
              height: 500,
              child: BodyEditor(
                isBodyEditable: true,
                body: '{"a":1}',
                bodyError: null,
                onBodyChanged: (_) {},
                onFormat: () => formatTapped = true,
                onClear: () {},
              ),
            ),
          ),
        );

        await tester.tap(find.text(AppStrings.formatJson));
        expect(formatTapped, isTrue);
      },
    );

    testWidgets('shows disabled message when body is not editable', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(
          SizedBox(
            height: 300,
            child: BodyEditor(
              isBodyEditable: false,
              body: '',
              bodyError: null,
              onBodyChanged: (_) {},
              onFormat: () {},
              onClear: () {},
            ),
          ),
        ),
      );

      expect(find.text(AppStrings.bodyDisabledTitle), findsOneWidget);
      expect(find.text(AppStrings.formatJson), findsNothing);
    });
  });
}
