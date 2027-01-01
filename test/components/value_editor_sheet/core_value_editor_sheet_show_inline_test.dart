import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

void _setTestViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Widget _buildShowTrigger({
  CoreSizeCardData? initialData,
  CoreSizeEntrySubmit? onSubmit,
  void Function(SizeEntryResult)? onResult,
}) {
  return MaterialApp(
    theme: CoreTheme.light(),
    home: Scaffold(
      body: Builder(
        builder: (context) {
          return ElevatedButton(
            onPressed: () {
              CoreValueEditorSheet.show(
                context: context,
                titles: const ['Rail', 'O.C.'],
                addSizeTitle: 'Add size',
                editSizeTitle: 'Edit size',
                initialData: initialData,
                resultLabel: 'Add',
                onSubmit: onSubmit,
              ).then((result) {
                if (result != null) onResult?.call(result);
              });
            },
            child: const Text('Show'),
          );
        },
      ),
    ),
  );
}

Widget _buildSingleValueTrigger({
  String? initialValue,
  void Function(String value, String? unit)? onSaved,
  CoreValueEditorSubmit? onSubmit,
}) {
  return MaterialApp(
    theme: CoreTheme.light(),
    home: Scaffold(
      body: Builder(
        builder: (context) {
          return ElevatedButton(
            onPressed: () {
              CoreValueEditorSheet.showSingleValue(
                context: context,
                title: 'Rate (\$ per ft²)',
                label: 'Rate',
                resultLabel: 'Update',
                initialValue: initialValue,
                onSaved: onSaved,
                onSubmit: onSubmit,
              );
            },
            child: const Text('Show'),
          );
        },
      ),
    ),
  );
}

Future<void> _open(WidgetTester tester, Widget app) async {
  await tester.pumpWidget(app);
  await tester.tap(find.text('Show'));
  await tester.pumpAndSettle();
}

void main() {
  group('CoreValueEditorSheet submit callback', () {
    testWidgets(
        'an error with showInline false keeps the sheet open with every field '
        'as typed and draws and announces nothing, and Add asks again',
        (tester) async {
      _setTestViewport(tester);
      var asked = 0;
      SizeEntryResult? committed;
      await _open(
        tester,
        _buildShowTrigger(
          initialData: const CoreSizeCardData(id: '1', values: ['48', '96']),
          onSubmit: (_) async => asked++ == 0
              ? CoreValueEditorError(
                  title: 'Size not added',
                  message: 'This size was not added. Try again.',
                  showInline: false,
                )
              : null,
          onResult: (result) => committed = result,
        ),
      );

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(asked, 1);
      expect(committed, isNull);
      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
      expect(
        tester
            .widgetList<CoreTextField>(find.byType(CoreTextField))
            .map((field) => field.controller!.text),
        ['48', '96'],
      );
      expect(find.byKey(CoreValueEditorSheet.submitErrorKey), findsNothing);
      expect(find.textContaining('not added'), findsNothing);
      expect(
        find.semantics.byLabel(RegExp('not added')).evaluate(),
        isEmpty,
      );

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(asked, 2);
      expect(committed!.values, ['48', '96']);
      expect(find.byType(CoreValueEditorSheet), findsNothing);
    });

    testWidgets(
        'an inline error after a silent one is drawn, and a silent one after '
        'it clears it', (tester) async {
      _setTestViewport(tester);
      final answers = [
        CoreValueEditorError(message: 'Rate not saved.', showInline: false),
        CoreValueEditorError(message: 'Rate not saved.'),
        CoreValueEditorError(message: 'Rate not saved.', showInline: false),
      ];
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          onSubmit: (_) async => answers.removeAt(0),
        ),
      );

      for (final drawn in [findsNothing, findsOneWidget, findsNothing]) {
        await tester.tap(find.text('Update'));
        await tester.pumpAndSettle();
        expect(find.text('Rate not saved.'), drawn);
        expect(find.byType(CoreValueEditorSheet), findsOneWidget);
      }
    });
    testWidgets(
        'an answer that comes while the dismissed sheet still slides away is '
        'not taken: onSaved is not called and nothing under it closes',
        (tester) async {
      _setTestViewport(tester);
      final answer = Completer<CoreValueEditorError?>();
      var saved = 0;
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          onSubmit: (_) => answer.future,
          onSaved: (_, __) => saved++,
        ),
      );

      await tester.tap(find.byKey(CoreResultButton.testKey));
      await tester.pump();
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pump();
      expect(find.byType(CoreValueEditorSheet), findsOneWidget);

      answer.complete(null);
      await tester.pumpAndSettle();

      expect(find.byType(CoreValueEditorSheet), findsNothing);
      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(saved, 0);
      expect(tester.takeException(), isNull);
    });

    for (final (mode, build) in [
      (
        'multi-column',
        (Completer<CoreValueEditorError?> answer, VoidCallback onTaken) =>
            _buildShowTrigger(
              onSubmit: (_) => answer.future,
              onResult: (_) => onTaken(),
            ),
      ),
      (
        'single-value',
        (Completer<CoreValueEditorError?> answer, VoidCallback onTaken) =>
            _buildSingleValueTrigger(
              initialValue: '12.3',
              onSubmit: (_) => answer.future,
              onSaved: (_, __) => onTaken(),
            ),
      ),
    ]) {
      testWidgets(
          'an answer that comes while a dialog covers the sheet closes the '
          'sheet under it and keeps the dialog ($mode)', (tester) async {
        _setTestViewport(tester);
        final answer = Completer<CoreValueEditorError?>();
        var taken = 0;
        await _open(tester, build(answer, () => taken++));

        await tester.tap(find.byKey(CoreResultButton.testKey));
        await tester.pump();
        unawaited(showDialog<void>(
          context: tester.element(find.byType(CoreValueEditorSheet)),
          builder: (_) => const Text('over the sheet'),
        ));
        await tester.pumpAndSettle();
        expect(find.text('over the sheet'), findsOneWidget);

        answer.complete(null);
        await tester.pumpAndSettle();

        expect(find.byType(CoreValueEditorSheet), findsNothing);
        expect(find.text('over the sheet'), findsOneWidget);
        expect(taken, 1);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets(
      'a sheet the app puts in an overlay, outside any route, stays open on '
      'a silent refusal and closes the page around it with the result once '
      'the app takes it',
      (tester) async {
        _setTestViewport(tester);
        var asked = 0;
        SizeEntryResult? committed;
        await tester.pumpWidget(
          MaterialApp(
            theme: CoreTheme.light(),
            home: const Scaffold(body: Text('home')),
          ),
        );
        final navigator = tester.state<NavigatorState>(find.byType(Navigator));
        unawaited(
          navigator
              .push<SizeEntryResult>(
                MaterialPageRoute(
                  builder: (_) => const Scaffold(body: Text('page')),
                ),
              )
              .then((result) => committed = result),
        );
        await tester.pumpAndSettle();
        final entry = OverlayEntry(
          builder: (_) => Material(
            child: CoreValueEditorSheet(
              titles: const ['Length', 'Width'],
              addSizeTitle: 'Add size',
              editSizeTitle: 'Edit size',
              resultLabel: 'Add',
              initialData: const CoreSizeCardData(
                id: '1',
                values: ['48', '96'],
              ),
              onSubmit: (_) async => asked++ == 0
                  ? CoreValueEditorError(
                      message: 'This size was not added. Try again.',
                      showInline: false,
                    )
                  : null,
            ),
          ),
        );
        addTearDown(entry.dispose);
        addTearDown(entry.remove);
        navigator.overlay!.insert(entry);
        await tester.pumpAndSettle();
        expect(
          ModalRoute.of(tester.element(find.byType(CoreValueEditorSheet))),
          isNull,
        );

        await tester.tap(find.byKey(CoreResultButton.testKey));
        await tester.pumpAndSettle();
        expect(asked, 1);
        expect(committed, isNull);
        expect(find.text('page', skipOffstage: false), findsOneWidget);

        await tester.tap(find.byKey(CoreResultButton.testKey));
        await tester.pumpAndSettle();
        expect(asked, 2);
        expect(committed!.values, ['48', '96']);
        expect(find.text('page', skipOffstage: false), findsNothing);
        expect(find.text('home', skipOffstage: false), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
