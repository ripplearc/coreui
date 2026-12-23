import 'dart:async';
import 'dart:ui' as ui;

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
  CoreSizeCardData? initialData,
  int? initialIndex,
  String resultLabel = 'Add',
  List<String>? unitOptions,
  String? unitGroupLabel,
  String? parenSemanticLabel,
  String? Function(String value)? validator,
  CoreSizeEntrySubmit? onSubmit,
  void Function(SizeEntryResult)? onResult,
  VoidCallback? onDismissed,
  List<String> titles = const ['Rail', 'O.C.'],
  String? nameLabel,
  String? initialName,
  String? Function(String name)? nameValidator,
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
                titles: titles,
                addSizeTitle: 'Add size',
                editSizeTitle: 'Edit size',
                initialData: initialData,
                initialIndex: initialIndex,
                resultLabel: resultLabel,
                unitOptions: unitOptions,
                unitGroupLabel: unitGroupLabel,
                parenSemanticLabel: parenSemanticLabel,
                validator: validator,
                onSubmit: onSubmit,
                nameLabel: nameLabel,
                initialName: initialName,
                nameValidator: nameValidator,
              ).then((result) {
                if (result == null) {
                  onDismissed?.call();
                } else {
                  onResult?.call(result);
                }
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
  String title = 'Rate (\$ per ft²)',
  String label = 'Rate',
  String resultLabel = 'Update',
  String? initialValue,
  List<String>? unitOptions,
  String? unit,
  String? unitGroupLabel,
  String? parenSemanticLabel,
  String? Function(String value)? validator,
  void Function(String value, String? unit)? onSaved,
  CoreValueEditorSubmit? onSubmit,
  void Function(CoreValueEditorResult?)? onResult,
  String? nameLabel,
  String? initialName,
  String? Function(String name)? nameValidator,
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
                title: title,
                label: label,
                resultLabel: resultLabel,
                initialValue: initialValue,
                unitOptions: unitOptions,
                unit: unit,
                unitGroupLabel: unitGroupLabel,
                parenSemanticLabel: parenSemanticLabel,
                validator: validator,
                onSaved: onSaved,
                onSubmit: onSubmit,
                nameLabel: nameLabel,
                initialName: initialName,
                nameValidator: nameValidator,
              ).then((result) => onResult?.call(result));
            },
            child: const Text('Show'),
          );
        },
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
  group('CoreValueEditorSheet multi-column', () {
    testWidgets('renders Add mode with correct title and field labels',
        (tester) async {
      _setTestViewport(tester);
      await _open(tester, _buildShowTrigger());

      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
      expect(find.text('Add size'), findsOneWidget);
      expect(find.text('Rail*'), findsOneWidget);
      expect(find.text('O.C.*'), findsOneWidget);
    });

    testWidgets('renders Edit mode with correct title and pre-filled values',
        (tester) async {
      _setTestViewport(tester);
      await _open(
        tester,
        _buildShowTrigger(
          initialData: const CoreSizeCardData(id: '1', values: ['5', '8ft']),
          initialIndex: 0,
          resultLabel: 'Update',
        ),
      );

      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
      expect(find.text('Edit size'), findsOneWidget);
      expect(find.text('5'), findsWidgets);
      expect(find.text('8ft'), findsWidgets);
    });

    testWidgets('renders the caller-supplied unit row', (tester) async {
      _setTestViewport(tester);
      await _open(
        tester,
        _buildShowTrigger(
          unitOptions: const ['m', 'cm', 'mm'],
          unitGroupLabel: 'Unit',
        ),
      );

      expect(find.byType(FunctionKeyTile), findsNWidgets(3));
      expect(find.text('m'), findsOneWidget);
      expect(find.text('cm'), findsOneWidget);
      expect(find.text('mm'), findsOneWidget);
    });

    testWidgets('parenSemanticLabel names the bracket key in the size editor',
        (tester) async {
      _setTestViewport(tester);
      await _open(
        tester,
        _buildShowTrigger(parenSemanticLabel: 'Touche parenthèse'),
      );

      final semantics =
          tester.getSemantics(find.byKey(ControlAction.paren.testKey));
      expect(semantics.label, contains('Touche parenthèse'));
    });

    testWidgets(
        'a failing validator keeps the sheet open and shows the message',
        (tester) async {
      _setTestViewport(tester);
      await _open(
        tester,
        _buildShowTrigger(
          validator: (value) => value.isEmpty ? 'Required' : null,
        ),
      );

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
      expect(find.text('Required'), findsWidgets);
    });
  });

  group('CoreValueEditorSheet single value', () {
    testWidgets('renders one field under the caller-supplied title',
        (tester) async {
      _setTestViewport(tester);
      await _open(tester, _buildSingleValueTrigger(initialValue: '12.3'));

      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
      expect(find.text('Rate (\$ per ft²)'), findsOneWidget);
      expect(find.text('Rate*'), findsOneWidget);
      expect(find.byType(CoreTextField), findsOneWidget);
      expect(find.text('12.3'), findsWidgets);
    });

    testWidgets(
        'draws the shared drag handle 8 dp under the sheet top, '
        'with the title 20 dp down', (tester) async {
      _setTestViewport(tester);
      await _open(tester, _buildSingleValueTrigger());

      final sheetTop = tester.getTopLeft(find.byType(CoreValueEditorSheet)).dy;
      final barRects =
          find.byKey(CoreDragHandle.barKey).evaluate().map((element) {
        final box = element.renderObject as RenderBox;
        return box.localToGlobal(Offset.zero) & box.size;
      });
      final topBars = barRects.where(
        (rect) => rect.top - sheetTop == CoreDragHandle.verticalPadding,
      );

      expect(topBars.map((rect) => rect.size), [const Size(32, 4)]);
      expect(
        tester.getTopLeft(find.text('Rate (\$ per ft²)')).dy - sheetTop,
        CoreDragHandle.height,
      );
    });

    testWidgets('renders no unit row when the caller supplies none',
        (tester) async {
      _setTestViewport(tester);
      await _open(tester, _buildSingleValueTrigger());

      expect(find.byType(FunctionKeyTile), findsNothing);
    });

    testWidgets('digits reach the single field', (tester) async {
      _setTestViewport(tester);
      await _open(tester, _buildSingleValueTrigger());

      await tester.tap(find.text('4'));
      await tester.tap(find.text('2'));
      await tester.pumpAndSettle();

      expect(find.text('42'), findsWidgets);
    });

    testWidgets('the bracket key is disabled in the editor', (tester) async {
      _setTestViewport(tester);
      await tester.pumpWidget(_buildSingleValueTrigger(initialValue: '12'));
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ControlAction.paren.testKey));
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          '12');
      final semantics =
          tester.getSemantics(find.byKey(ControlAction.paren.testKey));
      expect(semantics.flagsCollection.isEnabled, ui.Tristate.isFalse);
    });

    testWidgets('parenSemanticLabel names the disabled bracket key',
        (tester) async {
      _setTestViewport(tester);
      await _open(
        tester,
        _buildSingleValueTrigger(parenSemanticLabel: 'Touche parenthèse'),
      );

      final semantics =
          tester.getSemantics(find.byKey(ControlAction.paren.testKey));
      expect(semantics.label, contains('Touche parenthèse'));
      expect(semantics.flagsCollection.isEnabled, ui.Tristate.isFalse);
    });

    testWidgets('clear-all empties the single field', (tester) async {
      _setTestViewport(tester);
      await _open(tester, _buildSingleValueTrigger(initialValue: '99'));

      await tester.tap(find.bySemanticsLabel('Clear all button'));
      await tester.pumpAndSettle();

      expect(find.text('99'), findsNothing);
    });

    testWidgets('onSaved reports the value and the selected unit',
        (tester) async {
      _setTestViewport(tester);
      String? savedValue;
      String? savedUnit;

      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          unitOptions: const ['m', 'cm', 'mm'],
          unitGroupLabel: 'Unit',
          onSaved: (value, unit) {
            savedValue = value;
            savedUnit = unit;
          },
        ),
      );

      await tester.tap(find.text('cm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      // The unit is its own field, so it must not also be spelled into the
      // value — a round-trip through initialValue would compound it.
      expect(savedValue, '12.3');
      expect(savedUnit, 'cm');
    });

    testWidgets('commits the same value shape whether or not a unit is tapped',
        (tester) async {
      _setTestViewport(tester);
      final commits = <(String, String?)>[];

      Widget trigger() => _buildSingleValueTrigger(
            initialValue: '12.3',
            unitOptions: const ['m', 'cm', 'mm'],
            unitGroupLabel: 'Unit',
            unit: 'cm',
            onSaved: (value, unit) => commits.add((value, unit)),
          );

      await _open(tester, trigger());
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      await _open(tester, trigger());
      await tester.tap(find.text('mm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(commits, [('12.3', 'cm'), ('12.3', 'mm')]);
    });

    testWidgets('onSaved reports a null unit when there is no unit row',
        (tester) async {
      _setTestViewport(tester);
      String? savedUnit = 'untouched';

      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          onSaved: (value, unit) => savedUnit = unit,
        ),
      );

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(savedUnit, isNull);
    });

    testWidgets('a failing validator blocks the commit', (tester) async {
      _setTestViewport(tester);
      var saved = false;

      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '0',
          validator: _positiveValidator,
          onSaved: (_, __) => saved = true,
        ),
      );

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(saved, isFalse);
      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
      expect(find.text('Must be positive'), findsWidgets);
    });
  });

  group('CoreValueEditorSheet rebuilds', () {
    Widget sheet(
      List<String> titles, {
      CoreSizeCardData? initialData,
      List<String>? unitOptions,
      String? unitGroupLabel,
    }) =>
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreValueEditorSheet(
              titles: titles,
              addSizeTitle: 'Add size',
              editSizeTitle: 'Edit size',
              resultLabel: 'Add',
              initialData: initialData,
              unitOptions: unitOptions,
              unitGroupLabel: unitGroupLabel,
            ),
          ),
        );

    // The widget is public now, so it can be held in a tree and rebuilt with a
    // different column count rather than only ever built by showModalBottomSheet.
    testWidgets('survives being rebuilt with more titles', (tester) async {
      _setTestViewport(tester);
      await tester.pumpWidget(sheet(const ['A', 'B']));
      expect(find.byType(CoreTextField), findsNWidgets(2));

      await tester.pumpWidget(sheet(const ['A', 'B', 'C', 'D']));
      await tester.pumpAndSettle();

      expect(find.byType(CoreTextField), findsNWidgets(4));
      expect(find.text('D*'), findsOneWidget);
    });

    testWidgets('survives being rebuilt with fewer titles', (tester) async {
      _setTestViewport(tester);
      await tester.pumpWidget(sheet(const ['A', 'B', 'C', 'D']));
      await tester.pumpWidget(sheet(const ['A']));
      await tester.pumpAndSettle();

      expect(find.byType(CoreTextField), findsOneWidget);
      expect(find.text('D*'), findsNothing);
    });

    testWidgets('growing fills the new fields from initialData',
        (tester) async {
      _setTestViewport(tester);
      // Two digits so the finders cannot also match a keypad key.
      const row = CoreSizeCardData(id: 'r', values: ['11', '22', '33', '44']);

      await tester.pumpWidget(sheet(const ['A', 'B'], initialData: row));
      await tester.pumpWidget(
        sheet(const ['A', 'B', 'C', 'D'], initialData: row),
      );
      await tester.pumpAndSettle();

      // initState seeds every controller from initialData; the grow path has
      // to agree. Bare controllers here render C and D empty and _submit then
      // writes '' over the values the row already carried.
      expect(find.text('33'), findsOneWidget);
      expect(find.text('44'), findsOneWidget);
    });

    testWidgets('the unit groups keep their identity across rebuilds',
        (tester) async {
      _setTestViewport(tester);
      await tester.pumpWidget(sheet(
        const ['A'],
        unitOptions: const ['m', 'cm'],
        unitGroupLabel: 'Unit',
      ));

      List<FunctionGroup> groups() =>
          tester.widget<CoreKeyboard>(find.byType(CoreKeyboard)).allGroups;
      final first = groups();

      await tester.tap(find.text('4'));
      await tester.pumpAndSettle();

      // CoreKeyboard tests allGroups with identical(), so a list rebuilt per
      // frame reports a change on every keystroke and posts a refresh of its
      // open function sheet for nothing.
      expect(identical(groups(), first), isTrue);
    });

    testWidgets('changing the unit options does rebuild the groups',
        (tester) async {
      _setTestViewport(tester);
      await tester.pumpWidget(sheet(
        const ['A'],
        unitOptions: const ['m', 'cm'],
        unitGroupLabel: 'Unit',
      ));
      List<FunctionGroup> groups() =>
          tester.widget<CoreKeyboard>(find.byType(CoreKeyboard)).allGroups;
      final first = groups();

      await tester.pumpWidget(sheet(
        const ['A'],
        unitOptions: const ['ft', 'in'],
        unitGroupLabel: 'Unit',
      ));
      await tester.pumpAndSettle();

      // Caching must not outlive what it was built from.
      expect(identical(groups(), first), isFalse);
      expect(find.text('ft'), findsOneWidget);
      expect(find.text('cm'), findsNothing);
    });
  });

  group('CoreValueEditorSheet unit row per mode', () {
    // Multi-column deliberately diverges from single-value: SizeEntryResult
    // carries no unit, so the unit is spelled into the value as `47.24in` is.
    testWidgets('multi-column types the unit into the active field',
        (tester) async {
      _setTestViewport(tester);
      SizeEntryResult? result;
      await _open(
        tester,
        _buildShowTrigger(
          unitOptions: const ['m', 'cm', 'mm'],
          unitGroupLabel: 'Unit',
          onResult: (r) => result = r,
        ),
      );

      await tester.tap(find.text('4'));
      await tester.tap(find.text('cm'));
      await tester.pumpAndSettle();
      expect(find.text('4cm'), findsWidgets);

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.values.first, '4cm');
    });

    // CoreKeyboard's own unit column cannot be hidden, so it has to obey the
    // same rule as the function strip. Typing its label in would commit
    // '12.3Inch', which compounds on the next round-trip through initialValue
    // — the exact corruption single-value mode exists to prevent.
    testWidgets('single-value records the keyboard unit column, not types it',
        (tester) async {
      _setTestViewport(tester);
      String? savedValue;
      String? savedUnit;
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          onSaved: (value, unit) {
            savedValue = value;
            savedUnit = unit;
          },
        ),
      );

      await tester.tap(find.text('Inch'));
      await tester.pumpAndSettle();

      expect(find.text('12.3Inch'), findsNothing);

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(savedValue, '12.3');
      expect(savedUnit, 'Inch');
    });

    testWidgets('single-value ignores the unit column divide key',
        (tester) async {
      _setTestViewport(tester);
      String? savedValue;
      String? savedUnit;
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          onSaved: (value, unit) {
            savedValue = value;
            savedUnit = unit;
          },
        ),
      );

      // '/' composes compound units inside the text ('ft/in'), which is a
      // multi-column idea. Reporting it as the unit would be nonsense.
      // It renders as an icon, so it is found by its semantics label.
      await tester.tap(find.bySemanticsLabel('/ unit button'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(savedValue, '12.3');
      expect(savedUnit, isNull);
    });
  });

  group('CoreValueEditorSheet unit selection across rebuilds', () {
    // Embedded rather than pushed: a routed sheet keeps the widget the route
    // was generated with, so pumping a new tree would never reach
    // didUpdateWidget — which is the whole subject here. onSaved fires before
    // _submit pops, so the committed unit is captured either way.
    late String? savedUnit;

    Widget sheet({List<String>? unitOptions, String? unit}) {
      savedUnit = null;
      return MaterialApp(
        theme: CoreTheme.light(),
        home: Scaffold(
          body: CoreValueEditorSheet.singleValue(
            title: 'Rate',
            label: 'Rate',
            resultLabel: 'Update',
            initialValue: '12.3',
            unitOptions: unitOptions,
            unit: unit,
            unitGroupLabel: 'Unit',
            onSaved: (_, u) => savedUnit = u,
          ),
        ),
      );
    }

    Future<String?> commit(WidgetTester tester) async {
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      return savedUnit;
    }

    testWidgets('a unit the row no longer offers is dropped', (tester) async {
      _setTestViewport(tester);
      await tester.pumpWidget(sheet(unitOptions: const ['m', 'cm']));
      await tester.tap(find.text('cm'));
      await tester.pumpAndSettle();

      // A unit-system toggle. Committing 'cm' from a row that now offers only
      // feet and inches would report a unit the sheet no longer shows.
      await tester.pumpWidget(sheet(unitOptions: const ['ft', 'in']));
      await tester.pumpAndSettle();

      expect(await commit(tester), isNull);
    });

    testWidgets('a keyboard-column unit survives a row change', (tester) async {
      _setTestViewport(tester);
      await tester.pumpWidget(sheet(unitOptions: const ['m', 'cm']));
      await tester.tap(find.text('Inch'));
      await tester.pumpAndSettle();

      // It was never one of the row's options, so the row changing underneath
      // it says nothing about whether it is still the user's answer.
      await tester.pumpWidget(sheet(unitOptions: const ['ft', 'in']));
      await tester.pumpAndSettle();

      expect(await commit(tester), 'Inch');
    });

    testWidgets('a seed survives a sheet with no unit row', (tester) async {
      _setTestViewport(tester);
      // The rate variant has no unit row at all, yet the keyboard's own unit
      // column can still commit one. Gating the seed on unitOptions dropped it
      // every time here, so reopening a saved rate and committing again
      // silently returned unit: null.
      await tester.pumpWidget(sheet(unit: 'Inch'));
      await tester.pumpAndSettle();

      expect(await commit(tester), 'Inch');
    });

    testWidgets('a new seed replaces the old selection', (tester) async {
      _setTestViewport(tester);
      await tester.pumpWidget(
        sheet(unitOptions: const ['m', 'cm'], unit: 'cm'),
      );
      await tester.pumpWidget(sheet(unitOptions: const ['m', 'cm'], unit: 'm'));
      await tester.pumpAndSettle();

      expect(await commit(tester), 'm');
    });
  });

  group('SizeEntryBottomSheet deprecated alias', () {
    // Removed in the next release; until then it must still resolve and build.
    testWidgets('still builds the promoted widget', (tester) async {
      _setTestViewport(tester);
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            // ignore: deprecated_member_use_from_same_package
            body: SizeEntryBottomSheet(
              titles: ['Rail'],
              addSizeTitle: 'Add size',
              editSizeTitle: 'Edit size',
              resultLabel: 'Add',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
      expect(find.text('Rail*'), findsOneWidget);
    });
  });

  group('CoreValueEditorSheet validation', () {
    testWidgets('multi-column clears only the edited field\'s message',
        (tester) async {
      _setTestViewport(tester);
      await _open(tester, _buildShowTrigger(validator: _positiveValidator));

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a number'), findsNWidgets(2));

      await tester.tap(find.text('5'));
      await tester.pumpAndSettle();

      // Only the edited field clears; the untouched one keeps its message.
      expect(find.text('Enter a number'), findsOneWidget);
    });

    testWidgets('editing a rejected field clears its message', (tester) async {
      _setTestViewport(tester);
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '0',
          validator: _positiveValidator,
        ),
      );

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      expect(find.text('Must be positive'), findsWidgets);

      await tester.tap(find.text('5'));
      await tester.pumpAndSettle();

      expect(find.text('Must be positive'), findsNothing);
    });
  });

  group('CoreValueEditorSheet submit callback', () {
    final refusal = CoreValueEditorError(
      title: 'Size not added',
      message: 'This size was not added. Try again.',
    );

    testWidgets('a null answer closes the sheet with the result',
        (tester) async {
      _setTestViewport(tester);
      SizeEntryResult? asked;
      SizeEntryResult? committed;
      await _open(
        tester,
        _buildShowTrigger(
          initialData: const CoreSizeCardData(id: '1', values: ['48', '96']),
          initialIndex: 2,
          onSubmit: (result) async {
            asked = result;
            return null;
          },
          onResult: (result) => committed = result,
        ),
      );

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(asked, isNotNull);
      expect(asked!.values, ['48', '96']);
      expect(committed, isNotNull);
      expect(committed!.values, ['48', '96']);
      expect(committed!.index, 2);
      expect(committed!.intent, SizeOperationIntent.edit);
      expect(find.byType(CoreValueEditorSheet), findsNothing);
    });

    testWidgets(
        'an error keeps the sheet open with every field as typed and shows '
        'the title and message above the fields', (tester) async {
      _setTestViewport(tester);
      var committed = false;
      await _open(
        tester,
        _buildShowTrigger(
          onSubmit: (_) async => refusal,
          onResult: (_) => committed = true,
        ),
      );
      await tester.tap(find.text('4'));
      await tester.tap(find.text('8'));
      await tester.tap(find.byType(CoreTextField).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('9'));
      await tester.tap(find.text('6'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(committed, isFalse);
      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
      final fields = tester
          .widgetList<CoreTextField>(find.byType(CoreTextField))
          .map((field) => field.controller!.text)
          .toList();
      expect(fields, ['48', '96']);
      final error = find.byKey(CoreValueEditorSheet.submitErrorKey);
      expect(error, findsOneWidget);
      expect(
        find.descendant(of: error, matching: find.text('Size not added')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: error,
          matching: find.text('This size was not added. Try again.'),
        ),
        findsOneWidget,
      );
      final errorBox = tester.getRect(error);
      final fieldBox = tester.getRect(find.byType(CoreTextField).first);
      expect(errorBox.bottom, lessThanOrEqualTo(fieldBox.top));
      final semantics = find.semantics
          .byLabel('Size not added\nThis size was not added. Try again.')
          .evaluate()
          .single
          .getSemanticsData();
      expect(semantics.flagsCollection.isLiveRegion, isTrue);
    });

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

    testWidgets('a refusal keeps the picked unit, and the next answer takes it',
        (tester) async {
      _setTestViewport(tester);
      var asked = 0;
      CoreValueEditorResult? committed;
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          unitOptions: const ['m', 'cm', 'mm'],
          unitGroupLabel: 'Unit',
          unit: 'cm',
          onSubmit: (_) async => asked++ == 0 ? refusal : null,
          onResult: (result) => committed = result,
        ),
      );
      await tester.tap(find.text('mm'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      expect(find.byKey(CoreValueEditorSheet.submitErrorKey), findsOneWidget);

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(committed!.value, '12.3');
      expect(committed!.unit, 'mm');
    });

    for (final (name, emptyTitle) in [('an empty', ''), ('a blank', '   ')]) {
      testWidgets('$name title shows the message alone', (tester) async {
        _setTestViewport(tester);
        await _open(
          tester,
          _buildSingleValueTrigger(
            initialValue: '12.3',
            onSubmit: (_) async => CoreValueEditorError(
              title: emptyTitle,
              message: 'Rate not saved.',
            ),
          ),
        );

        await tester.tap(find.text('Update'));
        await tester.pumpAndSettle();

        final error = find.byKey(CoreValueEditorSheet.submitErrorKey);
        expect(
          find.descendant(of: error, matching: find.byType(Text)),
          findsOneWidget,
        );
      });
    }

    test('an empty message is refused', () {
      expect(
        () => CoreValueEditorError(message: ''),
        throwsAssertionError,
      );
    });

    test('a message of only whitespace is refused', () {
      expect(
        () => CoreValueEditorError(title: 'Size not added', message: ' \n '),
        throwsAssertionError,
      );
    });

    testWidgets(
        'an answer that throws is reported and keeps the sheet open with '
        'the commit key answering', (tester) async {
      _setTestViewport(tester);
      var asked = 0;
      CoreValueEditorResult? committed;
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          onSubmit: (_) async {
            if (asked++ == 0) throw StateError('store offline');
            return null;
          },
          onResult: (result) => committed = result,
        ),
      );

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isA<StateError>());
      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
      expect(find.byKey(CoreValueEditorSheet.submitErrorKey), findsNothing);
      expect(find.text('12.3'), findsOneWidget);
      final key = tester.getSemantics(find.byKey(CoreResultButton.testKey));
      expect(key.flagsCollection.isEnabled, isNot(ui.Tristate.isFalse));

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(asked, 2);
      expect(committed!.value, '12.3');
    });

    testWidgets(
        'a digit, a unit, ⌫ and C typed while the app answers are ignored, '
        'so the field, the unit and the next commit are what it was asked '
        'about', (tester) async {
      _setTestViewport(tester);
      final answers = [
        Completer<CoreValueEditorError?>(),
        Completer<CoreValueEditorError?>(),
      ];
      final asked = <(String, String?)>[];
      CoreValueEditorResult? committed;
      final saves = <(String, String?)>[];
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '48',
          unitOptions: const ['m', 'cm', 'mm'],
          unitGroupLabel: 'Unit',
          unit: 'cm',
          onSaved: (value, unit) => saves.add((value, unit)),
          onSubmit: (result) {
            asked.add((result.value, result.unit));
            return answers[asked.length - 1].future;
          },
          onResult: (result) => committed = result,
        ),
      );

      await tester.tap(find.text('Update'));
      await tester.pump();
      await tester.tap(find.text('5'));
      await tester.tap(find.text('mm'));
      await tester.tap(find.byKey(ControlAction.delete.testKey));
      await tester.tap(find.byKey(ControlAction.clearAll.testKey));
      await tester.pump();
      expect(find.text('48'), findsOneWidget);

      answers.first.complete(refusal);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update'));
      await tester.pump();
      answers.last.complete(null);
      await tester.pumpAndSettle();

      expect(asked, [('48', 'cm'), ('48', 'cm')]);
      expect(committed!.value, '48');
      expect(committed!.unit, 'cm');
      expect(saves, [('48', 'cm')]);
    });

    testWidgets('two taps in the same frame ask the app once', (tester) async {
      _setTestViewport(tester);
      final answer = Completer<CoreValueEditorError?>();
      var asked = 0;
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          onSubmit: (_) {
            asked++;
            return answer.future;
          },
        ),
      );

      await tester.tap(find.byKey(CoreResultButton.testKey));
      await tester.tap(find.byKey(CoreResultButton.testKey));
      await tester.pump();

      expect(asked, 1);
      answer.complete(null);
      await tester.pumpAndSettle();
    });

    testWidgets('a unit key clears the error too', (tester) async {
      _setTestViewport(tester);
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          unitOptions: const ['m', 'cm', 'mm'],
          unitGroupLabel: 'Unit',
          unit: 'cm',
          onSubmit: (_) async => refusal,
        ),
      );
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      expect(find.byKey(CoreValueEditorSheet.submitErrorKey), findsOneWidget);

      await tester.tap(find.text('mm'));
      await tester.pumpAndSettle();

      expect(find.byKey(CoreValueEditorSheet.submitErrorKey), findsNothing);
    });

    testWidgets(
        'at 200% text on a small phone the error does not overflow the sheet '
        'and its title can be scrolled into view', (tester) async {
      tester.view.physicalSize = const Size(640, 1136);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 568),
            textScaler: TextScaler.linear(2.0),
          ),
          child: _buildShowTrigger(onSubmit: (_) async => refusal),
        ),
      );
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(CoreResultButton.testKey));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('This size was not added. Try again.'), findsOneWidget);
      await tester.ensureVisible(find.text('Size not added'));
      await tester.pumpAndSettle();
      expect(find.text('Size not added').hitTestable(), findsOneWidget);
    });

    testWidgets(
        'at 200% text a long title wraps inside the sheet with no overflow, '
        'the icon on its first line', (tester) async {
      tester.view.physicalSize = const Size(640, 1136);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      const longTitle = 'This size was not added to the list';
      const textScaler = TextScaler.linear(2.0);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 568),
            textScaler: textScaler,
          ),
          child: _buildShowTrigger(
            onSubmit: (_) async => CoreValueEditorError(
              title: longTitle,
              message: 'Try again.',
            ),
          ),
        ),
      );
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(CoreResultButton.testKey));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(longTitle));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final style = CoreTheme.light().coreTypography.bodyMediumSemiBold;
      final lineHeight = textScaler.scale(style.fontSize! * style.height!);
      final title = tester.getRect(find.text(longTitle));
      expect(title.height, greaterThanOrEqualTo(2 * lineHeight));
      final icon = find.descendant(
        of: find.byKey(CoreValueEditorSheet.submitErrorKey),
        matching: find.byType(CoreIconWidget),
      );
      expect(
        tester.getCenter(icon).dy,
        moreOrLessEquals(title.top + lineHeight / 2),
      );
      expect(find.text(longTitle).hitTestable(), findsOneWidget);
    });

    testWidgets('a message with no title shows the message alone',
        (tester) async {
      _setTestViewport(tester);
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          onSubmit: (_) async =>
              CoreValueEditorError(message: 'Rate not saved.'),
        ),
      );

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      final error = find.byKey(CoreValueEditorSheet.submitErrorKey);
      expect(
        find.descendant(of: error, matching: find.byType(Text)),
        findsOneWidget,
      );
      expect(find.text('Rate not saved.'), findsOneWidget);
      expect(find.text('12.3'), findsOneWidget);
    });

    testWidgets(
        'while the app answers, the commit key is disabled and a '
        'second tap asks nothing', (tester) async {
      _setTestViewport(tester);
      final answer = Completer<CoreValueEditorError?>();
      var asked = 0;
      CoreValueEditorResult? committed;
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          onSubmit: (_) {
            asked++;
            return answer.future;
          },
          onResult: (result) => committed = result,
        ),
      );

      await tester.tap(find.text('Update'));
      await tester.pump();
      expect(asked, 1);
      final key = tester.getSemantics(find.byKey(CoreResultButton.testKey));
      expect(key.flagsCollection.isEnabled, ui.Tristate.isFalse);

      await tester.tap(find.byKey(CoreResultButton.testKey));
      await tester.pump();
      expect(asked, 1);
      expect(find.byType(CoreValueEditorSheet), findsOneWidget);

      answer.complete(null);
      await tester.pumpAndSettle();

      expect(committed, isNotNull);
      expect(committed!.value, '12.3');
      expect(find.byType(CoreValueEditorSheet), findsNothing);
    });

    testWidgets(
        'after an error the commit key answers again, and the next '
        'answer closes the sheet', (tester) async {
      _setTestViewport(tester);
      var asked = 0;
      SizeEntryResult? committed;
      await _open(
        tester,
        _buildShowTrigger(
          onSubmit: (_) async => asked++ == 0 ? refusal : null,
          onResult: (result) => committed = result,
        ),
      );

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.byKey(CoreValueEditorSheet.submitErrorKey), findsOneWidget);
      final key = tester.getSemantics(find.byKey(CoreResultButton.testKey));
      expect(key.flagsCollection.isEnabled, isNot(ui.Tristate.isFalse));

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(asked, 2);
      expect(committed, isNotNull);
      expect(find.byType(CoreValueEditorSheet), findsNothing);
    });

    testWidgets('the next key clears the error', (tester) async {
      _setTestViewport(tester);
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          onSubmit: (_) async => refusal,
        ),
      );
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      expect(find.byKey(CoreValueEditorSheet.submitErrorKey), findsOneWidget);

      await tester.tap(find.text('5'));
      await tester.pumpAndSettle();

      expect(find.byKey(CoreValueEditorSheet.submitErrorKey), findsNothing);
      expect(find.text('12.35'), findsOneWidget);
    });

    testWidgets('⌫, and then C, clear the error too', (tester) async {
      _setTestViewport(tester);
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          onSubmit: (_) async => refusal,
        ),
      );
      final error = find.byKey(CoreValueEditorSheet.submitErrorKey);
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      expect(error, findsOneWidget);

      await tester.tap(find.byKey(ControlAction.delete.testKey));
      await tester.pumpAndSettle();
      expect(error, findsNothing);
      expect(find.text('12.'), findsOneWidget);

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      expect(error, findsOneWidget);

      await tester.tap(find.byKey(ControlAction.clearAll.testKey));
      await tester.pumpAndSettle();
      expect(error, findsNothing);
      expect(find.text('12.'), findsNothing);
    });

    testWidgets(
        'a second commit after a refusal hides the error while the app '
        'answers', (tester) async {
      _setTestViewport(tester);
      final answers = [
        Completer<CoreValueEditorError?>(),
        Completer<CoreValueEditorError?>(),
      ];
      var asked = 0;
      SizeEntryResult? committed;
      await _open(
        tester,
        _buildShowTrigger(
          onSubmit: (_) => answers[asked++].future,
          onResult: (result) => committed = result,
        ),
      );
      final error = find.byKey(CoreValueEditorSheet.submitErrorKey);
      await tester.tap(find.text('Add'));
      await tester.pump();
      answers.first.complete(refusal);
      await tester.pumpAndSettle();
      expect(error, findsOneWidget);

      await tester.tap(find.text('Add'));
      await tester.pump();

      expect(asked, 2);
      expect(error, findsNothing);
      answers.last.complete(null);
      await tester.pumpAndSettle();
      expect(committed, isNotNull);
    });

    testWidgets(
        'a callback that throws before it returns a future is reported and '
        'keeps the sheet open with the commit key answering', (tester) async {
      _setTestViewport(tester);
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          onSubmit: (_) => throw StateError('store offline'),
        ),
      );

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isA<StateError>());
      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
      expect(find.byKey(CoreValueEditorSheet.submitErrorKey), findsNothing);
      expect(find.text('12.3'), findsOneWidget);
      final key = tester.getSemantics(find.byKey(CoreResultButton.testKey));
      expect(key.flagsCollection.isEnabled, isNot(ui.Tristate.isFalse));
    });

    testWidgets('a failing validator asks the app nothing', (tester) async {
      _setTestViewport(tester);
      var asked = 0;
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '0',
          validator: _positiveValidator,
          onSubmit: (_) async {
            asked++;
            return null;
          },
        ),
      );

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(asked, 0);
      expect(find.text('Must be positive'), findsWidgets);
      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
    });

    testWidgets('onSaved waits for the answer and is not called on an error',
        (tester) async {
      _setTestViewport(tester);
      final saves = <String>[];
      var asked = 0;
      await _open(
        tester,
        _buildSingleValueTrigger(
          initialValue: '12.3',
          onSaved: (value, _) => saves.add(value),
          onSubmit: (_) async => asked++ == 0 ? refusal : null,
        ),
      );

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      expect(saves, isEmpty);

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      expect(saves, ['12.3']);
    });

    testWidgets('a sheet dismissed while the app answers takes no answer',
        (tester) async {
      _setTestViewport(tester);
      final answer = Completer<CoreValueEditorError?>();
      var dismissed = 0;
      var committed = 0;
      await _open(
        tester,
        _buildShowTrigger(
          onSubmit: (_) => answer.future,
          onResult: (_) => committed++,
          onDismissed: () => dismissed++,
        ),
      );

      await tester.tap(find.text('Add'));
      await tester.pump();
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(find.byType(CoreValueEditorSheet), findsNothing);
      expect(dismissed, 1);

      answer.complete(null);
      await tester.pumpAndSettle();

      expect(committed, 0);
      expect(dismissed, 1);
      expect(tester.takeException(), isNull);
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

    testWidgets(
        'an error the app throws after the sheet was dismissed is still '
        'reported', (tester) async {
      _setTestViewport(tester);
      final answer = Completer<CoreValueEditorError?>();
      var dismissed = 0;
      var committed = 0;
      await _open(
        tester,
        _buildShowTrigger(
          onSubmit: (_) => answer.future,
          onResult: (_) => committed++,
          onDismissed: () => dismissed++,
        ),
      );

      await tester.tap(find.text('Add'));
      await tester.pump();
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      answer.completeError(StateError('store offline'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isA<StateError>());
      expect(committed, 0);
      expect(dismissed, 1);
    });
  });

  group('CoreValueEditorSheet name field', () {
    const nameField = CoreValueEditorSheet.nameFieldKey;
    String? requireName(String name) =>
        name.trim().isEmpty ? 'Type a name.' : null;

    Future<void> openDensitySheet(
      WidgetTester tester, {
      CoreSizeCardData? initialData,
      String? initialName,
      String? Function(String name)? nameValidator,
      String? Function(String value)? validator,
      CoreSizeEntrySubmit? onSubmit,
      void Function(SizeEntryResult)? onResult,
    }) async {
      _setTestViewport(tester);
      await _open(
        tester,
        _buildShowTrigger(
          titles: const ['Density'],
          initialData: initialData,
          nameLabel: 'Name',
          initialName: initialName,
          nameValidator: nameValidator,
          validator: validator,
          onSubmit: onSubmit,
          onResult: onResult,
        ),
      );
    }

    testWidgets('leads the number fields and reports the name as typed',
        (tester) async {
      SizeEntryResult? committed;
      await openDensitySheet(tester, onResult: (result) => committed = result);

      expect(find.text('Name*'), findsOneWidget);
      expect(find.text('Density*'), findsOneWidget);
      final nameTop = tester.getTopLeft(find.byKey(nameField)).dy;
      final densityTop = tester.getTopLeft(find.text('Density*')).dy;
      expect(nameTop, lessThan(densityTop));

      await tester.enterText(find.byKey(nameField), ' Topsoil ');
      await tester.tap(find.widgetWithText(CoreTextField, 'Density*'));
      await tester.pumpAndSettle();
      for (final digit in ['2', '0', '0', '0']) {
        await tester.tap(find.text(digit));
      }
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(committed, isNotNull);
      expect(committed!.name, ' Topsoil ');
      expect(committed!.values, ['2000']);
      expect(find.byType(CoreValueEditorSheet), findsNothing);
    });

    testWidgets('starts with the stored name when editing', (tester) async {
      SizeEntryResult? committed;
      await openDensitySheet(
        tester,
        initialData: const CoreSizeCardData(id: 'gravel', values: ['2835']),
        initialName: 'gravel',
        onResult: (result) => committed = result,
      );

      expect(find.text('gravel'), findsOneWidget);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(committed!.name, 'gravel');
      expect(committed!.values, ['2835']);
      expect(committed!.intent, SizeOperationIntent.edit);
    });

    testWidgets(
        'a name of spaces reaches the name validator as typed, and a long '
        'name stays on one line without overflow', (tester) async {
      final seen = <String>[];
      await openDensitySheet(
        tester,
        nameValidator: (name) {
          seen.add(name);
          return requireName(name);
        },
      );
      await tester.enterText(find.byKey(nameField), '   ');
      await tester.tap(find.widgetWithText(CoreTextField, 'Density*'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(seen, ['   ']);
      expect(find.text('Type a name.'), findsOneWidget);

      final longName = 'crushed limestone base course ' * 4;
      await tester.enterText(find.byKey(nameField), longName);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final nameBox = tester.getSize(find.byKey(nameField));
      final densityBox =
          tester.getSize(find.widgetWithText(CoreTextField, 'Density*'));
      expect(nameBox.height, densityBox.height);
    });

    testWidgets(
        'while the app answers the name field keeps its look, and a tap on '
        'it takes no focus and leaves the calculator keyboard', (tester) async {
      final answer = Completer<CoreValueEditorError?>();
      await openDensitySheet(tester, onSubmit: (_) => answer.future);
      await tester.enterText(find.byKey(nameField), 'topsoil');
      await tester.tap(find.widgetWithText(CoreTextField, 'Density*'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('3'));

      await tester.tap(find.text('Add'));
      await tester.pump();
      final waiting = tester.widget<CoreTextField>(find.byKey(nameField));
      expect(waiting.readOnly, isFalse);
      expect(waiting.enabled, isTrue);

      await tester.tap(find.byKey(nameField), warnIfMissed: false);
      await tester.pump();
      expect(waiting.focusNode!.hasFocus, isFalse);
      expect(find.byType(CoreKeyboard), findsOneWidget);
      expect(find.text('topsoil'), findsOneWidget);

      answer.complete(CoreValueEditorError(message: 'Not added.'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(nameField));
      await tester.pumpAndSettle();
      expect(waiting.focusNode!.hasFocus, isTrue);
      expect(find.byType(CoreKeyboard), findsNothing);
    });

    testWidgets(
        'a name label added or removed on a mounted sheet builds or drops '
        'the field, and the calculator keyboard comes back', (tester) async {
      _setTestViewport(tester);
      Widget sheet(String? nameLabel) => MaterialApp(
            theme: CoreTheme.light(),
            home: Scaffold(
              body: CoreValueEditorSheet(
                titles: const ['Density'],
                addSizeTitle: 'Add material',
                editSizeTitle: 'Edit material',
                resultLabel: 'Add',
                nameLabel: nameLabel,
              ),
            ),
          );
      await tester.pumpWidget(sheet('Name'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(nameField));
      await tester.pumpAndSettle();
      expect(find.byType(CoreKeyboard), findsNothing);

      await tester.pumpWidget(sheet(null));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(nameField), findsNothing);
      expect(find.byType(CoreKeyboard), findsOneWidget);

      await tester.pumpWidget(sheet('Name'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<CoreTextField>(find.byKey(nameField)).controller!.text,
        isEmpty,
      );
    });

    testWidgets(
        'at 200% text on a small phone a refused name leaves the density '
        'field in view with the calculator keyboard, and the message scrolls '
        'into view', (tester) async {
      tester.view.physicalSize = const Size(640, 1136);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 568),
            textScaler: TextScaler.linear(2.0),
          ),
          child: _buildShowTrigger(
            titles: const ['Density'],
            nameLabel: 'Name',
            nameValidator: requireName,
          ),
        ),
      );
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(CoreResultButton.testKey));
      await tester.pumpAndSettle();
      final density = find.widgetWithText(CoreTextField, 'Density*');
      await tester.ensureVisible(density);
      await tester.pumpAndSettle();
      await tester.tap(density);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(CoreKeyboard), findsOneWidget);
      Rect fieldsArea() => tester.getRect(
            find
                .descendant(
                  of: find.byType(CoreValueEditorSheet),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
      final screen = Offset.zero &
          (tester.view.physicalSize / tester.view.devicePixelRatio);
      expect(screen.intersect(fieldsArea()), fieldsArea());
      final densityRect = tester.getRect(density);
      expect(fieldsArea().intersect(densityRect), densityRect);

      final message = find.text('Type a name.');
      await tester.ensureVisible(message);
      await tester.pumpAndSettle();
      final messageRect = tester.getRect(message);
      expect(fieldsArea().intersect(messageRect), messageRect);
      expect(find.byType(CoreKeyboard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'a sheet without a name label has no name field and reports '
        'no name', (tester) async {
      SizeEntryResult? committed;
      _setTestViewport(tester);
      await _open(tester, _buildShowTrigger(onResult: (r) => committed = r));

      expect(find.byKey(nameField), findsNothing);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(committed!.name, isNull);
    });

    testWidgets('single-value mode reports the name too', (tester) async {
      CoreValueEditorResult? committed;
      _setTestViewport(tester);
      await _open(
        tester,
        _buildSingleValueTrigger(
          title: 'Density',
          label: 'Density',
          resultLabel: 'Add',
          initialValue: '2000',
          nameLabel: 'Name',
          onResult: (result) => committed = result,
        ),
      );

      await tester.enterText(find.byKey(nameField), 'topsoil');
      await tester.tap(find.widgetWithText(CoreTextField, 'Density*'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(committed!.name, 'topsoil');
      expect(committed!.value, '2000');
    });

    testWidgets(
        'a refused name shows its message under the name field, keeps the '
        'sheet open, takes focus, and the first keystroke clears it',
        (tester) async {
      SizeEntryResult? committed;
      await openDensitySheet(
        tester,
        nameValidator: requireName,
        onResult: (result) => committed = result,
      );
      await tester.tap(find.widgetWithText(CoreTextField, 'Density*'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(committed, isNull);
      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
      expect(find.text('Type a name.'), findsOneWidget);
      final nameBox = tester.widget<CoreTextField>(find.byKey(nameField));
      expect(nameBox.focusNode!.hasFocus, isTrue);

      await tester.enterText(find.byKey(nameField), 't');
      await tester.pumpAndSettle();

      expect(find.text('Type a name.'), findsNothing);
    });

    testWidgets(
        'a name error shows with a number error, and focus goes to the '
        'name', (tester) async {
      await openDensitySheet(
        tester,
        nameValidator: requireName,
        validator: _positiveValidator,
      );
      await tester.tap(find.widgetWithText(CoreTextField, 'Density*'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Type a name.'), findsOneWidget);
      expect(find.text('Enter a number'), findsOneWidget);
      final nameBox = tester.widget<CoreTextField>(find.byKey(nameField));
      expect(nameBox.focusNode!.hasFocus, isTrue);
    });

    testWidgets(
        'a refused number takes focus to the first field with an '
        'error', (tester) async {
      _setTestViewport(tester);
      await _open(
        tester,
        _buildShowTrigger(
          initialData: const CoreSizeCardData(id: '1', values: ['5', '0']),
          validator: _positiveValidator,
        ),
      );

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Must be positive'), findsOneWidget);
      final fields =
          tester.widgetList<CoreTextField>(find.byType(CoreTextField)).toList();
      expect(fields[0].focusNode!.hasFocus, isFalse);
      expect(fields[1].focusNode!.hasFocus, isTrue);
    });

    testWidgets(
        'the calculator keyboard gives way while the name field has '
        'focus and comes back on a number field', (tester) async {
      await openDensitySheet(tester);

      await tester.tap(find.byKey(nameField));
      await tester.pumpAndSettle();
      expect(find.byType(CoreKeyboard), findsNothing);

      await tester.tap(find.widgetWithText(CoreTextField, 'Density*'));
      await tester.pumpAndSettle();
      expect(find.byType(CoreKeyboard), findsOneWidget);
    });

    testWidgets(
        'the system keyboard\'s next action moves focus to the first '
        'number field', (tester) async {
      await openDensitySheet(tester);

      await tester.tap(find.byKey(nameField));
      await tester.pumpAndSettle();
      expect(
        tester.testTextInput.setClientArgs!['inputAction'],
        'TextInputAction.next',
      );
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();

      final fields =
          tester.widgetList<CoreTextField>(find.byType(CoreTextField)).toList();
      expect(fields[1].focusNode!.hasFocus, isTrue);
      expect(find.byType(CoreKeyboard), findsOneWidget);
      await tester.tap(find.text('7'));
      expect(fields[1].controller!.text, '7');
    });

    testWidgets(
        'an app refusal keeps the name as typed and a name keystroke '
        'clears it', (tester) async {
      SizeEntryResult? asked;
      await openDensitySheet(
        tester,
        onSubmit: (result) async {
          asked = result;
          return CoreValueEditorError(
            title: 'Material not added',
            message: 'This material was not added. Try again.',
          );
        },
      );
      await tester.enterText(find.byKey(nameField), 'topsoil');
      await tester.tap(find.widgetWithText(CoreTextField, 'Density*'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('3'));
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(asked!.name, 'topsoil');
      expect(find.byKey(CoreValueEditorSheet.submitErrorKey), findsOneWidget);
      expect(find.text('topsoil'), findsOneWidget);
      expect(
        find.descendant(
          of: find.widgetWithText(CoreTextField, 'Density*'),
          matching: find.text('3'),
        ),
        findsOneWidget,
      );

      await tester.enterText(find.byKey(nameField), 'topsoil 2');
      await tester.pumpAndSettle();

      expect(find.byKey(CoreValueEditorSheet.submitErrorKey), findsNothing);
    });

    testWidgets(
        'single-value mode starts with the stored name and refuses a name '
        'already in the list', (tester) async {
      var closed = 0;
      _setTestViewport(tester);
      await _open(
        tester,
        _buildSingleValueTrigger(
          title: 'Edit material',
          label: 'Density',
          resultLabel: 'Update',
          initialValue: '4050',
          nameLabel: 'Name',
          initialName: 'concrete',
          nameValidator: (name) =>
              name == 'concrete' ? '"concrete" is already in the list.' : null,
          onResult: (_) => closed++,
        ),
      );

      expect(
        find.descendant(
            of: find.byKey(nameField), matching: find.text('concrete')),
        findsOneWidget,
      );
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(find.text('"concrete" is already in the list.'), findsOneWidget);
      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
      expect(closed, 0);
    });

    testWidgets(
        'a name already in the list is refused, and ⌫ in the name field '
        'clears the message', (tester) async {
      SizeEntryResult? committed;
      await openDensitySheet(
        tester,
        nameValidator: (name) =>
            name == 'concrete' ? '"concrete" is already in the list.' : null,
        onResult: (result) => committed = result,
      );
      await tester.enterText(find.byKey(nameField), 'concrete');
      await tester.tap(find.widgetWithText(CoreTextField, 'Density*'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('4'));
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(committed, isNull);
      expect(find.byType(CoreValueEditorSheet), findsOneWidget);
      expect(find.text('"concrete" is already in the list.'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pumpAndSettle();

      final name = tester.widget<CoreTextField>(find.byKey(nameField));
      expect(name.controller!.text, 'concret');
      expect(find.text('"concrete" is already in the list.'), findsNothing);
    });

    for (final throwing in ['nameValidator', 'validator']) {
      testWidgets(
          'a $throwing that throws is reported, asks the app nothing and '
          'keeps the sheet open with no message', (tester) async {
        var asked = 0;
        var closed = 0;
        String? fail(String _) => throw StateError('$throwing broke');
        await openDensitySheet(
          tester,
          nameValidator: throwing == 'nameValidator' ? fail : null,
          validator: throwing == 'validator' ? fail : null,
          onSubmit: (_) async {
            asked++;
            return null;
          },
          onResult: (_) => closed++,
        );
        await tester.enterText(find.byKey(nameField), 'topsoil');
        await tester.tap(find.widgetWithText(CoreTextField, 'Density*'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('4'));

        final reported = <FlutterErrorDetails>[];
        final previousOnError = FlutterError.onError;
        FlutterError.onError = reported.add;
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
        FlutterError.onError = previousOnError;

        expect(reported, hasLength(1));
        expect(reported.single.exception, isA<StateError>());
        expect(reported.single.library, 'ripplearc_coreui');
        expect(asked, 0);
        expect(closed, 0);
        expect(find.byType(CoreValueEditorSheet), findsOneWidget);
        expect(find.byType(CoreKeyboard), findsOneWidget);
        expect(find.byKey(CoreValueEditorSheet.submitErrorKey), findsNothing);
        final fields = tester.widgetList<CoreTextField>(
          find.byType(CoreTextField),
        );
        expect(
            fields.map((field) => field.errorTextList), everyElement(isNull));
      });
    }

    test('an empty name label is refused', () {
      expect(
        () => CoreValueEditorSheet(
          titles: const ['Density'],
          addSizeTitle: 'Add material',
          editSizeTitle: 'Edit material',
          resultLabel: 'Add',
          nameLabel: ''.trim(),
        ),
        throwsAssertionError,
      );
      expect(
        () => CoreValueEditorSheet.singleValue(
          title: 'Density',
          label: 'Density',
          resultLabel: 'Add',
          nameLabel: ''.trim(),
        ),
        throwsAssertionError,
      );
    });

    test('a name seed or validator without a name label is refused', () {
      expect(
        () => CoreValueEditorSheet(
          titles: const ['Density'],
          addSizeTitle: 'Add material',
          editSizeTitle: 'Edit material',
          resultLabel: 'Add',
          initialName: 'topsoil',
        ),
        throwsAssertionError,
      );
      expect(
        () => CoreValueEditorSheet.singleValue(
          title: 'Density',
          label: 'Density',
          resultLabel: 'Add',
          nameValidator: requireName,
        ),
        throwsAssertionError,
      );
    });
  });

  group('CoreValueEditorSheet result label', () {
    testWidgets('multi-column mode wears the caller-supplied label',
        (tester) async {
      _setTestViewport(tester);
      await _open(tester, _buildShowTrigger(resultLabel: 'Commit'));

      expect(find.text('Commit'), findsOneWidget);
      expect(find.text('Add'), findsNothing);
      expect(find.text('Update'), findsNothing);
    });

    testWidgets('single-value mode wears the caller-supplied label',
        (tester) async {
      _setTestViewport(tester);
      await _open(tester, _buildSingleValueTrigger(resultLabel: 'Apply'));

      expect(find.text('Apply'), findsOneWidget);
      expect(find.text('Add'), findsNothing);
      expect(find.text('Update'), findsNothing);
    });
  });

  group('CoreValueEditorSheet asserts', () {
    test('multi-column mode rejects a unit', () {
      // Nothing in multi-column mode reads it: SizeEntryResult has no unit
      // field, and a unit key types its label into the value instead. Without
      // the assert the sheet seeds a selection, reports none, and the caller
      // gets no signal that the argument did nothing.
      expect(
        () => CoreValueEditorSheet(
          titles: const ['Length', 'Width'],
          addSizeTitle: 'Add size',
          editSizeTitle: 'Edit size',
          resultLabel: 'Update',
          unitOptions: const ['m', 'cm'],
          unitGroupLabel: 'Unit',
          unit: 'cm',
        ),
        throwsAssertionError,
      );
    });

    test('multi-column mode is fine without one', () {
      expect(
        () => const CoreValueEditorSheet(
          titles: ['Length', 'Width'],
          addSizeTitle: 'Add size',
          editSizeTitle: 'Edit size',
          resultLabel: 'Update',
          unitOptions: ['m', 'cm'],
          unitGroupLabel: 'Unit',
        ),
        returnsNormally,
      );
    });

    test('single-value mode takes the unit the assert refuses', () {
      expect(
        () => CoreValueEditorSheet.singleValue(
          title: 'Rate',
          label: 'Rate',
          resultLabel: 'Update',
          unitOptions: const ['m', 'cm'],
          unitGroupLabel: 'Unit',
          unit: 'cm',
        ),
        returnsNormally,
      );
    });
  });
}
