import 'dart:async';
import 'dart:ui' as ui;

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
  int? initialIndex,
  String resultLabel = 'Add',
  List<String>? unitOptions,
  String? unitGroupLabel,
  String? parenSemanticLabel,
  String? Function(String value)? validator,
  CoreSizeEntrySubmit? onSubmit,
  void Function(SizeEntryResult)? onResult,
  VoidCallback? onDismissed,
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
                initialIndex: initialIndex,
                resultLabel: resultLabel,
                unitOptions: unitOptions,
                unitGroupLabel: unitGroupLabel,
                parenSemanticLabel: parenSemanticLabel,
                validator: validator,
                onSubmit: onSubmit,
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
