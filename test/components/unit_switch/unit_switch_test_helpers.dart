import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// The name of the group in the unit switch tests.
const String testUnitGroupLabel = 'Show the answer in';

/// `24 Feet × 10 Feet × 4 Inch =`: two units, which fit beside a title.
const List<CoreUnitOption> testVolumeUnits = [
  CoreUnitOption(label: '80ft³', semanticsLabel: '80 cubic feet'),
  CoreUnitOption(label: '2.96yd³', semanticsLabel: '2.96 cubic yards'),
];

/// `1234 Feet × 567 Feet =`: four units, which do not fit beside a title.
const List<CoreUnitOption> testAreaUnits = [
  CoreUnitOption(label: '699,678ft²', semanticsLabel: '699,678 square feet'),
  CoreUnitOption(label: '77,742yd²', semanticsLabel: '77,742 square yards'),
  CoreUnitOption(
    label: '100,753,632in²',
    semanticsLabel: '100,753,632 square inches',
  ),
  CoreUnitOption(label: '16.0624acre', semanticsLabel: '16.0624 acres'),
];

/// Finds the tap area of the unit at [index].
Finder unitAt(int index) => find.byKey(CoreUnitSwitch.unitTestKey(index));

/// Finds the ✓ in the unit at [index].
Finder checkAt(int index) =>
    find.descendant(of: unitAt(index), matching: find.byType(CoreIconWidget));
