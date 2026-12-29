import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// The name of the group in the unit switch tests.
const String testUnitGroupLabel = 'Show the answer in';

/// `24 Feet × 10 Feet × 4 Inch =`: two units, which fit beside a title.
const List<CoreUnitOption> testVolumeUnits = [
  CoreUnitOption(label: '80ft³', semanticsLabel: '80 cubic feet'),
  CoreUnitOption(label: '2.96yd³', semanticsLabel: '2.96 cubic yards'),
];

/// `345 Feet × 400 Feet =`: four units, which do not fit beside a title.
const List<CoreUnitOption> testAreaUnits = [
  CoreUnitOption(label: '138,000ft²', semanticsLabel: '138,000 square feet'),
  CoreUnitOption(
    label: '15,333.33yd²',
    semanticsLabel: '15,333.33 square yards',
  ),
  CoreUnitOption(
    label: '19,872,000in²',
    semanticsLabel: '19,872,000 square inches',
  ),
  CoreUnitOption(label: '3.168acre', semanticsLabel: '3.168 acres'),
];

/// Finds the tap area of the unit at [index].
Finder unitAt(int index) => find.byKey(CoreUnitSwitch.unitTestKey(index));

/// Finds the ✓ in the unit at [index].
Finder checkAt(int index) =>
    find.descendant(of: unitAt(index), matching: find.byType(CoreIconWidget));
