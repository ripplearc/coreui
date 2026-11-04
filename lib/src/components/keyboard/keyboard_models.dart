import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// Defines the types of digits and symbols available on the keyboard.
/// - [zero] through [nine]: Numeric digits 0-9
/// - [decimal]: Decimal point symbol (.)
enum DigitType {
  /// Numeric digit 0
  zero,

  /// Numeric digit 1
  one,

  /// Numeric digit 2
  two,

  /// Numeric digit 3
  three,

  /// Numeric digit 4
  four,

  /// Numeric digit 5
  five,

  /// Numeric digit 6
  six,

  /// Numeric digit 7
  seven,

  /// Numeric digit 8
  eight,

  /// Numeric digit 9
  nine,

  /// Decimal point symbol (.)
  decimal,
}

/// Extension providing label strings for [DigitType] enum values.
extension DigitTypeX on DigitType {
  /// Returns the string label representation of the digit type.
  String get label {
    switch (this) {
      case DigitType.zero:
        return '0';
      case DigitType.one:
        return '1';
      case DigitType.two:
        return '2';
      case DigitType.three:
        return '3';
      case DigitType.four:
        return '4';
      case DigitType.five:
        return '5';
      case DigitType.six:
        return '6';
      case DigitType.seven:
        return '7';
      case DigitType.eight:
        return '8';
      case DigitType.nine:
        return '9';
      case DigitType.decimal:
        return '.';
    }
  }

  /// The [Key] the digit's rendered button carries, for Patrol and widget
  /// tests: `ValueKey('calc_key_seven')`.
  Key get testKey => ValueKey('calc_key_$name');
}

/// Defines the types of mathematical operators available on the keyboard.
/// - [add]: Addition operator (+)
/// - [subtract]: Subtraction operator (−)
/// - [multiply]: Multiplication operator (×)
/// - [divide]: Division operator (÷)
/// - [percent]: Percentage operator (%)
enum OperatorType {
  /// Addition operator (+)
  add,

  /// Subtraction operator (−)
  subtract,

  /// Multiplication operator (×)
  multiply,

  /// Division operator (÷)
  divide,

  /// Percentage operator (%)
  percent,
}

/// Extension providing symbol strings for [OperatorType] enum values.
extension OperatorTypeX on OperatorType {
  /// Returns the string symbol representation of the operator type.
  String get symbol {
    switch (this) {
      case OperatorType.add:
        return '+';
      case OperatorType.subtract:
        return '−';
      case OperatorType.multiply:
        return '×';
      case OperatorType.divide:
        return '÷';
      case OperatorType.percent:
        return '%';
    }
  }

  /// Returns the icon representation of the operator type.
  CoreIconData get icon {
    switch (this) {
      case OperatorType.add:
        return CoreIcons.addOperator;
      case OperatorType.subtract:
        return CoreIcons.subtractOperator;
      case OperatorType.multiply:
        return CoreIcons.multiplyOperator;
      case OperatorType.divide:
        return CoreIcons.divide;
      case OperatorType.percent:
        return CoreIcons.percentOperator;
    }
  }

  /// The [Key] the operator's rendered button carries, for Patrol and
  /// widget tests: `ValueKey('calc_key_add')`.
  Key get testKey => ValueKey('calc_key_$name');
}

/// Defines the types of measurement units available on the keyboard.
/// - [yards]: Yards unit
/// - [feet]: Feet unit
/// - [inch]: Inch unit
/// - [meter]: Meter unit
/// - [centimeter]: Centimeter unit
/// - [millimeter]: Millimeter unit
/// - [divideSymbol]: Division symbol (/) for compound units
enum UnitType {
  /// Yards unit
  yards,

  /// Feet unit
  feet,

  /// Inch unit
  inch,

  /// Meter unit
  meter,

  /// Centimeter unit
  centimeter,

  /// Millimeter unit
  millimeter,

  /// Division symbol (/) for compound units
  divideSymbol,
}

/// Extension providing label strings for [UnitType] enum values.
extension UnitTypeX on UnitType {
  /// Returns the string label representation of the unit type.
  String get label {
    switch (this) {
      case UnitType.yards:
        return 'Yards';
      case UnitType.feet:
        return 'Feet';
      case UnitType.inch:
        return 'Inch';
      case UnitType.meter:
        return 'M';
      case UnitType.centimeter:
        return 'CM';
      case UnitType.millimeter:
        return 'MM';
      case UnitType.divideSymbol:
        return '/';
    }
  }

  /// The [Key] the unit's rendered button carries, for Patrol and widget
  /// tests: `ValueKey('calc_key_feet')`.
  Key get testKey => ValueKey('calc_key_$name');
}

/// Defines control actions available on the keyboard.
/// - [delete]: Backspace/delete action
/// - [clearAll]: Clear all input action
/// - [paren]: The bracket key; one press opens a bracket, the next closes it
enum ControlAction {
  /// Backspace/delete action
  delete,

  /// Clear all input action
  clearAll,

  /// The ⋮ control that sat bottom-left on [CoreKeyboard] before 0.28.0.
  @Deprecated(
    'CoreKeyboard renders the bracket key (ControlAction.paren) bottom-left '
    'since 0.28.0 and never sends moreOptions; removal is tracked by CA-1197.',
  )
  moreOptions,

  /// The `( )` bracket key. Its face never changes: the first press opens a
  /// bracket and the next press closes it, and the open bracket on the tape
  /// tells the user which of the two the next press will do.
  paren,
}

/// Extension providing labels for [ControlAction] enum values.
extension ControlActionX on ControlAction {
  /// Returns the icon representation of the control action, or `null` for
  /// [ControlAction.paren], whose face is the text [label].
  CoreIconData? get icon {
    switch (this) {
      case ControlAction.delete:
        return CoreIcons.backSpace;
      case ControlAction.clearAll:
        return CoreIcons.cChar;
      case ControlAction.moreOptions:
        return CoreIcons.moreVert;
      case ControlAction.paren:
        return null;
    }
  }

  /// The text face of the control, or `null` for the controls that draw an
  /// [icon]. `( )` for [ControlAction.paren].
  String? get label => this == ControlAction.paren ? '( )' : null;

  /// The [Key] the control's rendered button carries, for Patrol and
  /// widget tests: `ValueKey('calc_key_clearAll')`.
  Key get testKey => ValueKey('calc_key_$name');
}

/// Defines the types of function groups available on the keyboard.
///
/// - [id]: Stable, locale-independent identifier for the group. Equality and
///   hashing are based on this alone, so a group stays the same group when the
///   app switches locale and re-renders [label].
/// - [label]: The display text for the group tab. Localize this in the app
///   layer; never match on it.
///
/// [id] must be non-empty and unique among sibling groups. Equality and
/// hashing depend on nothing else, so two groups sharing an [id] collapse
/// into one equality bucket and one [Map] key — a `firstWhere` over them
/// returns whichever comes first, and the second group becomes unreachable.
/// The empty string is the likely form of that mistake (a call site missed
/// during migration), so the constructor asserts against it.
@immutable
class GroupNameType {
  /// Stable, locale-independent identifier for the group.
  ///
  /// Must be non-empty and unique among sibling groups — see the class doc.
  final String id;

  /// Display text shown on the group tab.
  final String label;

  // `id != ''` rather than `id.isNotEmpty`: every call site is a const
  // expression, and `isNotEmpty` is not const-evaluable, so the getter form
  // fails to compile at each one.
  /// Creates a group; [id] must not be empty.
  const GroupNameType({required this.id, required this.label})
      : assert(id != '', 'GroupNameType.id must be non-empty');

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GroupNameType &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Defines the types of results that can be displayed on the keyboard.
class ResultType {
  /// Name of the result, such as "Area". The result key shows it in
  /// capitals.
  final String label;

  /// Creates a result type named [label].
  const ResultType({required this.label});
}

/// Defines the unit system types available on the keyboard.
/// - [imperial]: Imperial unit system
/// - [metric]: Metric unit system
enum UnitSystem {
  /// Imperial unit system
  imperial,

  /// Metric unit system
  metric,
}

/// Extension providing label strings for [UnitSystem] enum values.
extension UnitSystemX on UnitSystem {
  /// The English name of the unit system, "Imperial" or "Metric". Nothing in
  /// coreui draws it since 0.105.0: the switch faces come from
  /// `CoreKeyboardLabels.imperial` and `CoreKeyboardLabels.metric`, and an app
  /// names a system through its own localisation.
  @Deprecated('English only. Read CoreKeyboardLabels.imperial / metric, or '
      'name the system through the app\'s localisation')
  String get label {
    switch (this) {
      case UnitSystem.imperial:
        return 'Imperial';
      case UnitSystem.metric:
        return 'Metric';
    }
  }
}

/// Represents a key on the keyboard with its properties.
///
/// [id] is a stable, locale-independent identifier for the key. Callbacks such
/// as `onKeyTapped` hand over the whole [KeyType]; consumers should read [id]
/// for domain logic and [label] only for display, so a localized keyboard does
/// not change what the domain matches on.
/// [groupName] is the [GroupNameType.id] of the group the key belongs to.
/// [label] is the text displayed on the key.
/// [icon] is an optional icon to display instead of or alongside the label.
/// [action] is the callback function executed when the key is pressed.
/// [semanticLabel] is what a screen reader announces for the key: the full
/// name behind an abbreviated face. Null or an empty string announces
/// [label].
@immutable
class KeyType {
  /// Stable, locale-independent identifier for the key.
  final String id;

  /// The [GroupNameType.id] of the group this key belongs to.
  final String groupName;

  /// Text label displayed on the key. Display only — match on [id] instead.
  final String label;

  /// Optional icon to display on the key.
  final IconData? icon;

  /// Callback function executed when the key is pressed.
  final VoidCallback? action;

  /// What a screen reader announces for the key — the full name behind an
  /// abbreviated face, `Footing` for the face `Footng`. Null or an empty
  /// string announces [label]. Localise it in the app layer with [label].
  final String? semanticLabel;

  /// The [Key] the rendered tile carries, for Patrol and widget tests.
  /// `null` resolves to `calc_key_<id>` — see [resolvedTestKey].
  final Key? testKey;

  /// The key the tile is built with: [testKey], or `ValueKey('calc_key_$id')`
  /// (`calc_key_Length`). The strip tile and the "View all" sheet's tile
  /// for the same key share it, so a finder that runs while the sheet is
  /// open scopes itself to the sheet or to the keyboard.
  Key get resolvedTestKey => testKey ?? ValueKey('calc_key_$id');

  /// Creates a [KeyType] instance.
  const KeyType({
    required this.id,
    required this.groupName,
    required this.label,
    this.icon,
    this.action,
    this.semanticLabel,
    this.testKey,
  });
}

/// Represents a group of function keys on the keyboard.
///
/// [name] identifies the type of function group.
/// [keys] is the list of keys belonging to this function group.
/// [unitSystem] is an optional unit system associated with this group.
@immutable
class FunctionGroup {
  /// The type of function group.
  final GroupNameType name;

  /// List of keys belonging to this function group.
  final List<KeyType> keys;

  /// Optional unit system associated with this function group.
  final UnitSystem? unitSystem;

  /// Creates a [FunctionGroup] instance.
  const FunctionGroup({
    required this.name,
    required this.keys,
    this.unitSystem,
  });
}
