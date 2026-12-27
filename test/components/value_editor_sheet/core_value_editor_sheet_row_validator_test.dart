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
  });
}
