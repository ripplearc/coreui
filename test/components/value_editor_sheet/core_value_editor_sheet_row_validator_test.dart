import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  String? Function(String value)? validator,
  String? Function(List<String> values)? rowValidator,
  CoreSizeEntrySubmit? onSubmit,
  void Function(SizeEntryResult)? onResult,
  String? nameLabel,
  String? Function(String value)? nameValidator,
}) {
  return MaterialApp(
    theme: CoreTheme.light(),
    home: Scaffold(
      body: Builder(
        builder: (context) => CoreButton(
          label: 'Show',
          onPressed: () async {
            final result = await CoreValueEditorSheet.show(
              context: context,
              titles: const ['Rail', 'O.C.'],
              addSizeTitle: 'Add size',
              editSizeTitle: 'Edit size',
              resultLabel: 'Add',
              validator: validator,
              rowValidator: rowValidator,
              onSubmit: onSubmit,
              nameLabel: nameLabel,
              nameValidator: nameValidator,
            );
            if (result != null) onResult?.call(result);
          },
        ),
      ),
    ),
  );
}

String? _positiveValidator(String value) {
  final parsed = double.tryParse(value);
  if (parsed == null) return 'Enter a number';
  return parsed > 0 ? null : 'Must be positive';
}

Future<void> _open(WidgetTester tester, Widget app) async {
  await tester.pumpWidget(app);
  await tester.tap(find.text('Show'));
  await tester.pumpAndSettle();
}

void main() {
  group('CoreValueEditorSheet row validation', () {
    const listed = '4 x 8 is already in the list.';
    String? refuseFourByEight(List<String> values) =>
        values.join(' x ') == '4 x 8' ? listed : null;

    Finder field(String label) => find.byWidgetPredicate(
          (widget) => widget is CoreTextField && widget.label == '$label*',
        );

    List<String>? errorsOf(WidgetTester tester, String label) =>
        tester.widget<CoreTextField>(field(label)).errorTextList;

    bool hasFocus(WidgetTester tester, String label) =>
        tester.widget<CoreTextField>(field(label)).focusNode!.hasFocus;

    Future<void> type(WidgetTester tester, String label, String digit) async {
      await tester.tap(field(label));
      await tester.pumpAndSettle();
      final key = DigitType.values.singleWhere((type) => type.label == digit);
      await tester.tap(find.byKey(key.testKey));
      await tester.pumpAndSettle();
    }

    testWidgets('leaving a field shows the message beneath it', (tester) async {
      _setTestViewport(tester);
      await _open(tester, _buildShowTrigger(rowValidator: refuseFourByEight));

      await type(tester, 'Rail', '4');
      await type(tester, 'O.C.', '8');
      expect(find.text(listed), findsNothing);
      await tester.tap(field('Rail'));
      await tester.pumpAndSettle();

      expect(errorsOf(tester, 'O.C.'), [listed]);
      expect(find.text(listed), findsOneWidget);
      expect(hasFocus(tester, 'Rail'), isTrue);
    });

    testWidgets(
        'a commit shows the message beneath the field last typed in, asks '
        'onSubmit nothing and keeps the sheet', (tester) async {
      _setTestViewport(tester);
      final asked = <List<String>>[];
      await _open(
        tester,
        _buildShowTrigger(
          rowValidator: refuseFourByEight,
          onSubmit: (result) async {
            asked.add(result.values);
            return null;
          },
        ),
      );
      await type(tester, 'Rail', '4');
      await type(tester, 'O.C.', '8');

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(errorsOf(tester, 'O.C.'), [listed]);
      expect(find.text(listed), findsOneWidget);
      expect(hasFocus(tester, 'O.C.'), isTrue);
      expect(asked, isEmpty);
      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
    });

    testWidgets(
        'a commit with the message showing puts focus back on its field',
        (tester) async {
      _setTestViewport(tester);
      await _open(tester, _buildShowTrigger(rowValidator: refuseFourByEight));
      await type(tester, 'Rail', '4');
      await type(tester, 'O.C.', '8');
      await tester.tap(field('Rail'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(errorsOf(tester, 'O.C.'), [listed]);
      expect(find.text(listed), findsOneWidget);
      expect(hasFocus(tester, 'O.C.'), isTrue);
    });

    testWidgets(
        'an edit of the other field clears the message, and the corrected row '
        'commits', (tester) async {
      _setTestViewport(tester);
      SizeEntryResult? committed;
      final checked = <List<String>>[];
      await _open(
        tester,
        _buildShowTrigger(
          rowValidator: (values) {
            checked.add(values);
            return refuseFourByEight(values);
          },
          onResult: (result) => committed = result,
        ),
      );
      await type(tester, 'Rail', '4');
      await type(tester, 'O.C.', '8');
      await type(tester, 'Rail', '5');
      expect(find.text(listed), findsNothing);
      checked.clear();

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(committed!.values, ['45', '8']);
      expect(checked, [
        ['45', '8'],
      ]);
    });

    testWidgets('a commit hands over no value the validator refuses',
        (tester) async {
      _setTestViewport(tester);
      final checked = <List<String>>[];
      await _open(
        tester,
        _buildShowTrigger(
          validator: _positiveValidator,
          rowValidator: (values) {
            checked.add(values);
            return listed;
          },
        ),
      );

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(checked, isEmpty);
      expect(errorsOf(tester, 'Rail'), ['Enter a number']);
      expect(find.text(listed), findsNothing);
    });

    testWidgets('leaving for the name field shows the message', (tester) async {
      _setTestViewport(tester);
      await _open(
        tester,
        _buildShowTrigger(
          nameLabel: 'Name',
          rowValidator: refuseFourByEight,
        ),
      );
      await type(tester, 'Rail', '4');
      await type(tester, 'O.C.', '8');

      await tester.tap(find.byKey(CoreValueEditorSheet.nameFieldKey));
      await tester.pumpAndSettle();

      expect(errorsOf(tester, 'O.C.'), [listed]);
    });

    testWidgets('no field is left and no row is asked while the app answers',
        (tester) async {
      _setTestViewport(tester);
      final answer = Completer<CoreValueEditorError?>();
      final checked = <List<String>>[];
      await _open(
        tester,
        _buildShowTrigger(
          rowValidator: (values) {
            checked.add(values);
            return null;
          },
          onSubmit: (_) => answer.future,
        ),
      );
      await type(tester, 'Rail', '4');
      await type(tester, 'O.C.', '8');
      await tester.tap(find.text('Add'));
      await tester.pump();
      checked.clear();

      await tester.tap(field('Rail'), warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(checked, isEmpty);
      expect(hasFocus(tester, 'Rail'), isFalse);

      answer.complete(null);
      await tester.pumpAndSettle();
      expect(checked, isEmpty);
    });

    testWidgets('an empty message counts as none', (tester) async {
      _setTestViewport(tester);
      SizeEntryResult? committed;
      await _open(
        tester,
        _buildShowTrigger(
          rowValidator: (_) => '',
          onResult: (result) => committed = result,
        ),
      );
      await type(tester, 'Rail', '4');
      await type(tester, 'O.C.', '8');
      expect(errorsOf(tester, 'Rail'), isNull);

      await tester.tap(find.byKey(CoreResultButton.testKey));
      await tester.pumpAndSettle();

      expect(committed!.values, ['4', '8']);
      expect(find.byType(CoreValueEditorSheet), findsNothing);
    });

    testWidgets('reads the same texts the commit reports', (tester) async {
      _setTestViewport(tester);
      final read = <List<String>>[];
      SizeEntryResult? committed;
      await _open(
        tester,
        _buildShowTrigger(
          rowValidator: (values) {
            read.add(values);
            return null;
          },
          onResult: (result) => committed = result,
        ),
      );
      Future<void> pressFeet() async {
        await tester.tap(find.descendant(
          of: find.byType(CoreKeyboard),
          matching: find.text('Feet'),
        ));
        await tester.pumpAndSettle();
      }

      await type(tester, 'Rail', '4');
      await pressFeet();
      await type(tester, 'O.C.', '8');
      await pressFeet();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(committed!.values, ['4Feet', '8Feet']);
      expect(read, [
        ['4Feet', ''],
        ['4Feet', '8Feet'],
      ]);
    });

    testWidgets('a sheet rebuilt with fewer fields shows no old message',
        (tester) async {
      _setTestViewport(tester);
      Widget sheet(List<String> titles) => MaterialApp(
            theme: CoreTheme.light(),
            home: Scaffold(
              body: CoreValueEditorSheet(
                titles: titles,
                addSizeTitle: 'Add size',
                editSizeTitle: 'Edit size',
                resultLabel: 'Add',
                rowValidator: (_) => listed,
              ),
            ),
          );
      await tester.pumpWidget(sheet(const ['Rail', 'O.C.', 'Depth']));
      await tester.tap(field('O.C.'));
      await tester.pumpAndSettle();
      expect(errorsOf(tester, 'Rail'), [listed]);

      await tester.pumpWidget(sheet(const ['Rail', 'O.C.']));
      await tester.pumpAndSettle();

      expect(find.text(listed), findsNothing);
    });

    testWidgets('a throw is reported and keeps the sheet open', (tester) async {
      _setTestViewport(tester);
      await _open(
        tester,
        _buildShowTrigger(rowValidator: (_) => throw StateError('unreadable')),
      );

      await tester.tap(field('O.C.'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isStateError);

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isStateError);
      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
    });

    group('one message at a time, gone on the next change of a number', () {
      final appRefusal = CoreValueEditorError(message: 'Not added. Try again.');
      final appMessage = find.byKey(CoreValueEditorSheet.submitErrorKey);

      TextEditingController controllerOf(WidgetTester tester, String label) =>
          tester.widget<CoreTextField>(field(label)).controller!;

      Future<void> commit(WidgetTester tester) async {
        await tester.tap(find.byKey(CoreResultButton.testKey));
        await tester.pumpAndSettle();
      }

      Future<void> openRefusedRow(WidgetTester tester) async {
        _setTestViewport(tester);
        await _open(tester, _buildShowTrigger(rowValidator: refuseFourByEight));
        await type(tester, 'Rail', '4');
        await type(tester, 'O.C.', '8');
        await commit(tester);
        expect(errorsOf(tester, 'O.C.'), [listed]);
      }

      Future<void> openRefusedByApp(
        WidgetTester tester, {
        String? Function(List<String> values)? rowValidator,
      }) async {
        _setTestViewport(tester);
        await _open(
          tester,
          _buildShowTrigger(
            rowValidator: rowValidator,
            onSubmit: (_) async => appRefusal,
          ),
        );
        await type(tester, 'Rail', '4');
        await type(tester, 'O.C.', '8');
        await commit(tester);
        expect(appMessage, findsOneWidget);
      }

      Future<void> paste(WidgetTester tester, String text) async {
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async => switch (call.method) {
            'Clipboard.getData' => {'text': text},
            'Clipboard.hasStrings' => {'value': true},
            _ => null,
          },
        );
        addTearDown(() => messenger.setMockMethodCallHandler(
              SystemChannels.platform,
              null,
            ));
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();
      }

      Future<void> pressBackspace(WidgetTester tester) async {
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.pumpAndSettle();
      }

      Future<void> typeOnPhysicalKeyboard(
        WidgetTester tester,
        String newText,
      ) async {
        tester.testTextInput.updateEditingValue(TextEditingValue(
          text: newText,
          selection: TextSelection.collapsed(offset: newText.length),
        ));
        await tester.pumpAndSettle();
      }

      testWidgets('a paste clears the row message', (tester) async {
        await openRefusedRow(tester);

        await paste(tester, '5');

        expect(controllerOf(tester, 'O.C.').text, '85');
        expect(find.text(listed), findsNothing);
      });

      testWidgets('a paste into the other field clears the row message',
          (tester) async {
        await openRefusedRow(tester);
        await tester.tap(field('Rail'));
        await tester.pumpAndSettle();
        expect(find.text(listed), findsOneWidget);

        await paste(tester, '5');

        expect(controllerOf(tester, 'Rail').text, '45');
        expect(find.text(listed), findsNothing);
      });

      testWidgets('a digit of a physical keyboard clears the row message',
          (tester) async {
        await openRefusedRow(tester);

        await typeOnPhysicalKeyboard(tester, '85');

        expect(controllerOf(tester, 'O.C.').text, '85');
        expect(find.text(listed), findsNothing);
      });

      testWidgets('Backspace of a physical keyboard clears the row message',
          (tester) async {
        await openRefusedRow(tester);

        await pressBackspace(tester);

        expect(controllerOf(tester, 'O.C.').text, '');
        expect(find.text(listed), findsNothing);
      });

      testWidgets('a paste clears the app\'s message', (tester) async {
        await openRefusedByApp(tester);

        await paste(tester, '5');

        expect(controllerOf(tester, 'O.C.').text, '85');
        expect(appMessage, findsNothing);
      });

      testWidgets('a physical keyboard clears the app\'s message',
          (tester) async {
        await openRefusedByApp(tester);

        await pressBackspace(tester);

        expect(controllerOf(tester, 'O.C.').text, '');
        expect(appMessage, findsNothing);
      });

      testWidgets('a paste clears the message of its own field only',
          (tester) async {
        _setTestViewport(tester);
        await _open(tester, _buildShowTrigger(validator: _positiveValidator));
        await commit(tester);
        expect(errorsOf(tester, 'Rail'), ['Enter a number']);

        await paste(tester, '5');

        expect(errorsOf(tester, 'Rail'), isNull);
        expect(errorsOf(tester, 'O.C.'), ['Enter a number']);
      });

      testWidgets(
          'after the app refused, a pasted row that rowValidator refuses '
          'shows the row message alone', (tester) async {
        await openRefusedByApp(
          tester,
          rowValidator: (values) =>
              values.join(' x ') == '4 x 85' ? listed : null,
        );
        await paste(tester, '5');

        await commit(tester);

        expect(errorsOf(tester, 'O.C.'), [listed]);
        expect(appMessage, findsNothing);
      });

      testWidgets(
          'a second commit of the same values that rowValidator now refuses '
          'shows the row message alone', (tester) async {
        var isListed = false;
        await openRefusedByApp(
          tester,
          rowValidator: (_) => isListed ? listed : null,
        );
        isListed = true;

        await commit(tester);

        expect(errorsOf(tester, 'O.C.'), [listed]);
        expect(appMessage, findsNothing);
      });

      testWidgets(
          'leaving a field with a row message puts it in the place of the '
          'app\'s message', (tester) async {
        var isListed = false;
        await openRefusedByApp(
          tester,
          rowValidator: (_) => isListed ? listed : null,
        );
        isListed = true;

        await tester.tap(field('Rail'));
        await tester.pumpAndSettle();

        expect(errorsOf(tester, 'O.C.'), [listed]);
        expect(appMessage, findsNothing);
      });

      testWidgets('a refused name shows without the row message',
          (tester) async {
        _setTestViewport(tester);
        await _open(
          tester,
          _buildShowTrigger(
            nameLabel: 'Name',
            nameValidator: (name) => name.isEmpty ? 'Type a name.' : null,
            rowValidator: refuseFourByEight,
          ),
        );
        await type(tester, 'Rail', '4');
        await type(tester, 'O.C.', '8');
        await commit(tester);
        expect(find.text('Type a name.'), findsOneWidget);
        expect(find.text(listed), findsNothing);

        await tester.tap(field('O.C.'));
        await tester.pumpAndSettle();
        await tester.tap(field('Rail'));
        await tester.pumpAndSettle();

        expect(find.text('Type a name.'), findsOneWidget);
        expect(find.text(listed), findsNothing);
      });

      testWidgets('leaving a refused field shows no row message beside its own',
          (tester) async {
        _setTestViewport(tester);
        await _open(
          tester,
          _buildShowTrigger(
            validator: _positiveValidator,
            rowValidator: (_) => listed,
          ),
        );
        await commit(tester);
        await type(tester, 'O.C.', '8');

        await tester.tap(field('Rail'));
        await tester.pumpAndSettle();

        expect(errorsOf(tester, 'Rail'), ['Enter a number']);
        expect(find.text(listed), findsNothing);
      });

      testWidgets('moving the cursor and selecting text keep the row message',
          (tester) async {
        await openRefusedRow(tester);
        final controller = controllerOf(tester, 'O.C.');

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
        expect(controller.selection, const TextSelection.collapsed(offset: 0));
        expect(find.text(listed), findsOneWidget);

        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();
        expect(controller.selection,
            const TextSelection(baseOffset: 0, extentOffset: 1));
        expect(find.text(listed), findsOneWidget);
      });

      testWidgets('a paste of the text that is already there keeps the message',
          (tester) async {
        await openRefusedRow(tester);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

        await paste(tester, '8');

        expect(controllerOf(tester, 'O.C.').text, '8');
        expect(find.text(listed), findsOneWidget);
      });

      testWidgets(
          '⌫ at the start of a field changes nothing and keeps the '
          'message', (tester) async {
        await openRefusedRow(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(ControlAction.delete.testKey));
        await tester.pumpAndSettle();

        expect(controllerOf(tester, 'O.C.').text, '8');
        expect(find.text(listed), findsOneWidget);
      });

      for (final (name, press, text) in [
        ('a digit', find.byKey(DigitType.five.testKey), '85'),
        (
          'a unit',
          find.descendant(
            of: find.byType(CoreKeyboard),
            matching: find.text('Feet'),
          ),
          '8Feet'
        ),
        ('⌫', find.byKey(ControlAction.delete.testKey), ''),
        ('C', find.byKey(ControlAction.clearAll.testKey), ''),
      ]) {
        testWidgets('$name of the sheet clears the row message',
            (tester) async {
          await openRefusedRow(tester);

          await tester.tap(press);
          await tester.pumpAndSettle();

          expect(controllerOf(tester, 'O.C.').text, text);
          expect(find.text(listed), findsNothing);
        });
      }

      testWidgets(
          'new units and the first value of a new field keep the app\'s '
          'message, and a paste into the new field clears it', (tester) async {
        _setTestViewport(tester);
        Widget sheet(List<String> titles, List<String> units) => MaterialApp(
              theme: CoreTheme.light(),
              home: Scaffold(
                body: CoreValueEditorSheet(
                  titles: titles,
                  addSizeTitle: 'Add size',
                  editSizeTitle: 'Edit size',
                  resultLabel: 'Update',
                  initialData:
                      const CoreSizeCardData(id: '1', values: ['4', '8', '2']),
                  unitOptions: units,
                  unitGroupLabel: 'Unit',
                  onSubmit: (_) async => appRefusal,
                ),
              ),
            );
        await tester.pumpWidget(sheet(const ['Rail', 'O.C.'], const ['m']));
        await tester.pumpAndSettle();
        await commit(tester);
        expect(appMessage, findsOneWidget);

        await tester.pumpWidget(
          sheet(const ['Rail', 'O.C.', 'Depth'], const ['ft']),
        );
        await tester.pumpAndSettle();
        expect(controllerOf(tester, 'Depth').text, '2');
        expect(appMessage, findsOneWidget);

        await tester.tap(field('Depth'));
        await tester.pumpAndSettle();
        await paste(tester, '5');
        expect(controllerOf(tester, 'Depth').text, contains('5'));
        expect(appMessage, findsNothing);
      });
    });
  });
}
