import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../ripplearc_coreui.dart';

/// Describes whether a size entry operation is adding a new entry or editing
/// an existing one.
enum SizeOperationIntent {
  /// The user is creating a new size entry.
  add,

  /// The user is modifying an existing size entry.
  edit,
}

/// What [CoreValueEditorSheet.show] returns when the user commits: one
/// value per field, and whether it adds a row or edits one.
class SizeEntryResult {
  /// Creates a result; [index] is the `initialIndex` passed to
  /// [CoreValueEditorSheet.show], unchanged.
  const SizeEntryResult({
    required this.values,
    required this.intent,
    this.index,
    this.name,
  });

  /// The list of string values entered for each size dimension.
  final List<String> values;

  /// What the user typed into the name field, as typed, or `null` on a sheet
  /// built without [CoreValueEditorSheet.nameLabel].
  final String? name;

  /// The operation intent indicating whether this is an addition or an edit.
  final SizeOperationIntent intent;

  /// The index of the size entry being edited, if applicable.
  final int? index;
}

/// The result of a single-value edit, handed to
/// [CoreValueEditorSheet.showSingleValue]'s caller when the user commits.
class CoreValueEditorResult {
  /// Creates a result with the entered [value] and the picked [unit].
  const CoreValueEditorResult({
    required this.value,
    this.unit,
    this.name,
  });

  /// The text the user entered.
  final String value;

  /// What the user typed into the name field, as typed, or `null` on a sheet
  /// built without [CoreValueEditorSheet.nameLabel].
  final String? name;

  /// The unit the user selected, or `null` if they selected none.
  ///
  /// Usually one of the sheet's `unitOptions`. It can also be a label from the
  /// keyboard's own unit column ('Inch', 'CM'), which renders in every sheet
  /// and cannot be suppressed — so this is not guaranteed to appear in
  /// `unitOptions`, and is non-null even for a sheet built without a unit row.
  /// Match on it rather than indexing into `unitOptions`.
  final String? unit;
}

/// Why a commit the sheet handed to the app was not taken, shown above the
/// fields while the sheet stays open with every value as typed, or shown by
/// the app itself when [showInline] is false.
///
/// The app returns it from [CoreValueEditorSheet.onSubmit] or
/// [CoreValueEditorSheet.onSubmitValue] when its store refused the value —
/// "Size not added" / "This size was not added. Try again." — and `null` when
/// the commit went through. Both texts are the app's, already localised.
class CoreValueEditorError {
  /// Creates the message the sheet shows for a refused commit. [message]
  /// must not be empty or only whitespace. Not `const`: the assert trims.
  CoreValueEditorError({
    required this.message,
    this.title,
    this.showInline = true,
  }) : assert(
          message.trim().isNotEmpty,
          'CoreValueEditorError: message is required.',
        );

  /// The line that says what to do — "This size was not added. Try again."
  final String message;

  /// The short lead above [message] — "Size not added" — or `null` for a
  /// message on its own. An empty or whitespace-only string counts as null.
  final String? title;

  /// Whether the sheet draws the error above its fields. When false the
  /// sheet stays open just the same, with every value as typed and the commit
  /// key ready, and draws and announces nothing. The app then shows [title]
  /// and [message] itself, such as in a [Toast.error] above the sheet, and
  /// announces them itself too: a [Toast.error] is not a live region, so a
  /// screen reader says nothing when it appears.
  final bool showInline;
}

/// What the app answers a size-row commit with: `null` to let the sheet close,
/// or the [CoreValueEditorError] to show while it stays open.
typedef CoreSizeEntrySubmit = Future<CoreValueEditorError?> Function(
  SizeEntryResult result,
);

/// What the app answers a single-value commit with: `null` to let the sheet
/// close, or the [CoreValueEditorError] to show while it stays open.
typedef CoreValueEditorSubmit = Future<CoreValueEditorError?> Function(
  CoreValueEditorResult result,
);

/// Renamed to [CoreValueEditorSheet].
@Deprecated(
  'Renamed to CoreValueEditorSheet; this alias is removed in the next release.',
)
typedef SizeEntryBottomSheet = CoreValueEditorSheet;

/// A bottom sheet that edits one or more numeric values with a [CoreKeyboard].
///
/// The sheet has two modes, and both drive the same fields, the same keyboard
/// and the same commit path — only the number of fields and the header differ.
///
/// * The default constructor edits a whole size row: one [CoreTextField] per
///   entry in [titles], laid out two to a line, committing a [SizeEntryResult].
/// * [CoreValueEditorSheet.singleValue] edits one labelled value — a sheet
///   size, rate, waste or density behind a dependent-key pill — committing a
///   [CoreValueEditorResult] through the future returned by
///   [showSingleValue]. [onSaved] is an additional notification on the way
///   past, for a sheet embedded outside a modal route.
///
/// [validator] refuses one field at a time, [rowValidator] the row for what
/// its fields say together.
///
/// A commit can wait for the app's answer through [onSubmit] or
/// [onSubmitValue] before the sheet closes.
///
/// [nameLabel] adds a text field for a name, typed with the system keyboard,
/// above the number fields.
///
/// The equals key never names itself: [resultLabel] is required and reaches
/// [CoreKeyboard.customResultLabel] unchanged, so "Add" and "Update" are the
/// caller's words and can be localized.
///
/// [unitOptions] renders the unit row above the keyboard. Leave it null and no
/// row is built, which is what the rate variant of the design asks for — pass
/// null rather than an empty list, which a debug assert rejects unless
/// [unitGroupLabel] comes with it.
///
/// The keyboard's own unit column cannot be hidden, so single-value mode makes
/// it follow the same rule as the row: it records the unit instead of typing
/// it into the value. It reports its own labels ('Inch', 'CM'), which are not
/// drawn from [unitOptions] — see [CoreValueEditorResult.unit].
///
/// ```dart
/// final result = await CoreValueEditorSheet.showSingleValue(
///   context: context,
///   title: l10n.rateTitle,
///   label: l10n.rateFieldLabel,
///   initialValue: '12.3',
///   resultLabel: l10n.update,
///   validator: (value) =>
///       (double.tryParse(value) ?? 0) > 0 ? null : l10n.rateMustBePositive,
/// );
/// ```
class CoreValueEditorSheet extends StatefulWidget {
  static const String _unitLabelRequired =
      'CoreValueEditorSheet: a sheet with unitOptions must supply '
      'unitGroupLabel — otherwise the unit row names itself in English. '
      'Pass null rather than an empty list for no unit row.';
  static const String _nameLabelEmpty =
      'CoreValueEditorSheet: nameLabel names the name field and must not be '
      'empty; pass null for a sheet with no name field.';

  static const String _nameLabelRequired =
      'CoreValueEditorSheet: initialName and nameValidator belong to the name '
      'field, which only nameLabel builds — without it they would be read by '
      'nothing.';

  /// Creates the multi-column size editor.
  const CoreValueEditorSheet({
    super.key,
    this.initialData,
    this.initialIndex,
    required this.titles,
    required this.addSizeTitle,
    required this.editSizeTitle,
    required this.resultLabel,
    this.unitOptions,
    this.unit,
    this.unitGroupLabel,
    this.parenSemanticLabel,
    this.keyboardSemantics = CoreKeyboardSemantics.english,
    this.keyboardLabels = CoreKeyboardLabels.english,
    this.validator,
    this.rowValidator,
    this.onSubmit,
    this.nameLabel,
    this.initialName,
    this.nameValidator,
  })  : assert(
          unitOptions == null || unitGroupLabel != null,
          _unitLabelRequired,
        ),
        assert(
          nameLabel != null || (initialName == null && nameValidator == null),
          _nameLabelRequired,
        ),
        assert(nameLabel != '', _nameLabelEmpty),
        assert(
          unit == null,
          'CoreValueEditorSheet: unit is single-value only. Multi-column mode '
          'has no unit field to report it through — SizeEntryResult carries '
          'no unit, and a unit key types its label into the value instead — '
          'so a unit passed here would be read by nothing. Use '
          'CoreValueEditorSheet.singleValue to commit a unit of its own.',
        ),
        title = null,
        initialValue = null,
        onSaved = null,
        onSubmitValue = null,
        isSingleValue = false;

  /// Creates the single-value editor: one field, one label, one optional unit.
  CoreValueEditorSheet.singleValue({
    super.key,
    required this.title,
    required String label,
    required this.resultLabel,
    this.initialValue,
    this.unitOptions,
    this.unit,
    this.unitGroupLabel,
    this.parenSemanticLabel,
    this.keyboardSemantics = CoreKeyboardSemantics.english,
    this.keyboardLabels = CoreKeyboardLabels.english,
    this.validator,
    this.onSaved,
    this.onSubmitValue,
    this.nameLabel,
    this.initialName,
    this.nameValidator,
  })  : assert(
          unitOptions == null || unitGroupLabel != null,
          _unitLabelRequired,
        ),
        assert(
          nameLabel != null || (initialName == null && nameValidator == null),
          _nameLabelRequired,
        ),
        assert(nameLabel != '', _nameLabelEmpty),
        assert(
          title != null,
          'CoreValueEditorSheet.singleValue: title is the sheet\'s only '
          'header — a null one renders the sheet with no title at all.',
        ),
        titles = <String>[label],
        initialData = null,
        initialIndex = null,
        addSizeTitle = '',
        editSizeTitle = '',
        onSubmit = null,
        rowValidator = null,
        isSingleValue = true;

  /// The initial size data to populate the form with if editing an existing
  /// row.
  final CoreSizeCardData? initialData;

  /// The index of the size data being edited, if applicable.
  final int? initialIndex;

  /// The titles for each input field column.
  ///
  /// In single-value mode this holds the one field label.
  final List<String> titles;

  /// The title text displayed when adding a new size.
  final String addSizeTitle;

  /// The title text displayed when editing an existing size.
  final String editSizeTitle;

  /// The header shown in single-value mode, where there is no add/edit pair.
  final String? title;

  /// The text the single field starts with.
  final String? initialValue;

  /// Labels for the unit row above the keyboard. Null or empty renders no row.
  final List<String>? unitOptions;

  /// Single-value mode only: seeds the unit reported back when the user
  /// commits without touching the unit row — the unit the edited value already
  /// carried. Ignored unless it appears in [unitOptions].
  ///
  /// The key strip has no selected state, so this is not rendered as a
  /// highlighted key; it only decides what a commit reports. Multi-column mode
  /// spells its unit inside the value instead, and [SizeEntryResult] carries
  /// no unit of its own.
  final String? unit;

  /// Names the unit row in the keyboard's group header.
  ///
  /// Required whenever [unitOptions] is set, asserted in both constructors:
  /// this package ships no user-facing English, so the label is the app's to
  /// supply and translate. The group's identity does not depend on it — only
  /// the text the user reads does.
  final String? unitGroupLabel;

  /// The label of the keyboard's equals key, such as "Add" or "Update".
  final String resultLabel;

  /// Screen-reader label of the keyboard's `( )` key, which the editor keeps
  /// disabled, in place of the one [keyboardSemantics] builds for it.
  final String? parenSemanticLabel;

  /// The screen-reader strings of the keyboard the sheet embeds, passed to
  /// [CoreKeyboard.semantics]. Defaults to [CoreKeyboardSemantics.english];
  /// an app passes its own localised set.
  final CoreKeyboardSemantics keyboardSemantics;

  /// The visible words of the keyboard the sheet embeds that are not a key's
  /// face, passed to [CoreKeyboard.labels]. Defaults to
  /// [CoreKeyboardLabels.english]; an app passes its own localised set.
  final CoreKeyboardLabels keyboardLabels;

  /// Rejects a value when it returns a message, which is shown beneath the
  /// offending field and keeps the sheet open. Focus then moves to the first
  /// field with a message, the name field first. A validator that throws
  /// keeps the sheet open with no new message, asks [onSubmit] nothing, and
  /// its error goes to [FlutterError.reportError].
  ///
  /// Runs against every field in multi-column mode.
  final String? Function(String value)? validator;

  /// Multi-column mode: rejects the row for what its fields say together, such
  /// as a size already in the list, when it returns a message for the values of
  /// all fields, in order.
  ///
  /// It gets the same texts [validator] and the commit do. It is asked when the
  /// user leaves a number field for another field, and on the commit, both only
  /// while no field shows a [validator] or [nameValidator] message. The message
  /// shows beneath the field the user left, or the one last typed in on a
  /// commit, in the form of a [validator] message. It takes the place of the
  /// [onSubmit] error, so the two never show together.
  ///
  /// A commit with the message showing keeps the sheet open, asks [onSubmit]
  /// nothing and moves focus to that field. The next change of the text in any
  /// number field clears it: a key of the sheet, a paste or a physical
  /// keyboard. Moving the cursor or selecting text does not.
  ///
  /// On leaving a field the values may not be finished, so it should return
  /// `null` for values it cannot read. One that throws shows no message, keeps
  /// the sheet open on a commit, and its error goes to
  /// [FlutterError.reportError]. An empty message counts as none.
  final String? Function(List<String> values)? rowValidator;

  /// Called with the committed value and unit in single-value mode, just
  /// before the sheet pops, and so only once [onSubmitValue], when set, has
  /// answered `null`.
  ///
  /// The commit itself comes back through the future from [showSingleValue];
  /// this is the way to hear about it when the sheet was built directly rather
  /// than opened by that helper. It carries no name: a sheet with [nameLabel]
  /// reads the name from that future or from [onSubmitValue].
  final void Function(String value, String? unit)? onSaved;

  /// Multi-column mode: asked whether to take the [SizeEntryResult] once the
  /// validator passed, before the sheet closes. While it runs the commit key
  /// is disabled and the fields hold: a second tap, and any key typed
  /// meanwhile, does nothing, so the result is what the fields show. `null`
  /// closes the sheet with that result, also when a dialog or a page covers
  /// it by then: that one stays open. A [CoreValueEditorError] keeps the
  /// sheet open with every field and the unit as typed, and the commit key
  /// answers again at once. The sheet shows the error above the fields, unless
  /// [CoreValueEditorError.showInline] is false, until the text of a field or
  /// the unit changes, also by a paste or a physical keyboard, or until the
  /// next commit. A callback or future that throws keeps the sheet open the
  /// same way, with no message, and its error goes to
  /// [FlutterError.reportError]. A sheet dismissed while the app answers takes
  /// no answer, though an error the future throws later is still reported.
  /// Without it the sheet closes on the commit as before.
  final CoreSizeEntrySubmit? onSubmit;

  /// Single-value mode: the same question for the [CoreValueEditorResult],
  /// answered the same way as [onSubmit]. [onSaved] is called only once the
  /// answer is `null`.
  final CoreValueEditorSubmit? onSubmitValue;

  /// The label of a text field for a name above the number fields, such as
  /// the material of "+ Add material" (UX Design Doc walkthrough 20.4),
  /// rendered with a trailing `*` like the number fields. Null builds no name
  /// field; it must not be empty. The committed text comes back as
  /// [SizeEntryResult.name] or [CoreValueEditorResult.name], as typed;
  /// [onSaved] does not carry it.
  ///
  /// The field is typed with the system keyboard. While it has focus the
  /// calculator keyboard, and with it the commit key, gives way to the system
  /// one; the system keyboard's "next" action, or a tap on a number field,
  /// brings it back, and Add or Update is pressed from there. The first
  /// number field still takes focus when the sheet opens. While [onSubmit]
  /// or [onSubmitValue] answers, the name field keeps its look but takes no
  /// tap and no focus, so the calculator keyboard stays.
  final String? nameLabel;

  /// The text the name field starts with; the stored name when editing.
  final String? initialName;

  /// Refuses the name on the commit when it returns a message, shown beneath
  /// the name field; the first keystroke clears it. The app's words — "Type a
  /// name.", "“concrete” is already in the list." — this package ships none.
  /// A validator that throws keeps the sheet open with no new message, and
  /// its error goes to [FlutterError.reportError], as with [validator].
  final String? Function(String name)? nameValidator;

  /// Opens the sheet as a modal bottom sheet and returns what the user
  /// submitted, or null if they dismissed it.
  ///
  /// This is the entry point callers should use. Constructing the widget
  /// directly is supported — [didUpdateWidget] keeps it safe across rebuilds —
  /// but note that committing always pops the enclosing route, so a sheet
  /// embedded in a page body pops that page. Give it a route of its own.
  ///
  /// Pass [initialData] to edit an existing row — the sheet then titles itself
  /// [editSizeTitle] and pre-fills each field from the row's values. Leave it
  /// null to add, which titles the sheet [addSizeTitle] and starts empty.
  /// [initialIndex] is carried through untouched, so the caller can tell which
  /// row came back. [onSubmit] lets the caller answer the commit before the
  /// sheet closes; see [CoreValueEditorSheet.onSubmit].
  static Future<SizeEntryResult?> show({
    required BuildContext context,
    CoreSizeCardData? initialData,
    int? initialIndex,
    required List<String> titles,
    required String addSizeTitle,
    required String editSizeTitle,
    required String resultLabel,
    List<String>? unitOptions,
    String? unitGroupLabel,
    String? parenSemanticLabel,
    CoreKeyboardSemantics keyboardSemantics = CoreKeyboardSemantics.english,
    CoreKeyboardLabels keyboardLabels = CoreKeyboardLabels.english,
    String? Function(String value)? validator,
    String? Function(List<String> values)? rowValidator,
    CoreSizeEntrySubmit? onSubmit,
    String? nameLabel,
    String? initialName,
    String? Function(String name)? nameValidator,
  }) {
    return showModalBottomSheet<SizeEntryResult>(
      context: context,
      isScrollControlled: true,
      builder: (context) => CoreValueEditorSheet(
        initialData: initialData,
        initialIndex: initialIndex,
        titles: titles,
        addSizeTitle: addSizeTitle,
        editSizeTitle: editSizeTitle,
        resultLabel: resultLabel,
        unitOptions: unitOptions,
        unitGroupLabel: unitGroupLabel,
        parenSemanticLabel: parenSemanticLabel,
        keyboardSemantics: keyboardSemantics,
        keyboardLabels: keyboardLabels,
        validator: validator,
        rowValidator: rowValidator,
        onSubmit: onSubmit,
        nameLabel: nameLabel,
        initialName: initialName,
        nameValidator: nameValidator,
      ),
    );
  }

  /// Opens the single-value editor and resolves with what the user committed,
  /// or null if they dismissed the sheet. [onSubmit] is the sheet's
  /// [onSubmitValue]: the future resolves only once it answered `null`.
  static Future<CoreValueEditorResult?> showSingleValue({
    required BuildContext context,
    required String title,
    required String label,
    required String resultLabel,
    String? initialValue,
    List<String>? unitOptions,
    String? unit,
    String? unitGroupLabel,
    String? parenSemanticLabel,
    CoreKeyboardSemantics keyboardSemantics = CoreKeyboardSemantics.english,
    CoreKeyboardLabels keyboardLabels = CoreKeyboardLabels.english,
    String? Function(String value)? validator,
    void Function(String value, String? unit)? onSaved,
    CoreValueEditorSubmit? onSubmit,
    String? nameLabel,
    String? initialName,
    String? Function(String name)? nameValidator,
  }) {
    return showModalBottomSheet<CoreValueEditorResult>(
      context: context,
      isScrollControlled: true,
      builder: (context) => CoreValueEditorSheet.singleValue(
        title: title,
        label: label,
        resultLabel: resultLabel,
        initialValue: initialValue,
        unitOptions: unitOptions,
        unit: unit,
        unitGroupLabel: unitGroupLabel,
        parenSemanticLabel: parenSemanticLabel,
        keyboardSemantics: keyboardSemantics,
        keyboardLabels: keyboardLabels,
        validator: validator,
        onSaved: onSaved,
        onSubmitValue: onSubmit,
        nameLabel: nameLabel,
        initialName: initialName,
        nameValidator: nameValidator,
      ),
    );
  }

  /// The [Key] of the error block a refused commit shows above the fields:
  /// `value_editor_submit_error`, for Patrol and widget tests.
  static const Key submitErrorKey = Key('value_editor_submit_error');

  /// The [Key] of the name field [nameLabel] builds: `value_editor_name_field`,
  /// for Patrol and widget tests.
  static const Key nameFieldKey = Key('value_editor_name_field');

  /// Whether this sheet edits a single labelled value rather than a size row.
  ///
  /// Set by the constructor rather than derived from [title]: a caller passing
  /// a null localized title must not silently fall back to the multi-column
  /// mode, whose result type would not match the route's.
  final bool isSingleValue;

  @override
  State<CoreValueEditorSheet> createState() => _CoreValueEditorSheetState();
}

class _CoreValueEditorSheetState extends State<CoreValueEditorSheet> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;
  late List<String?> _errors;
  int _activeIndex = 0;
  String? _rowError;
  int _rowErrorIndex = 0;
  late GroupNameType _unitGroupName;
  late List<FunctionGroup> _unitGroups;
  String? _selectedUnit;
  CoreValueEditorError? _submitError;
  bool _isSubmitting = false;
  TextEditingController? _nameController;
  FocusNode? _nameFocusNode;
  String? _nameError;
  bool _nameHasFocus = false;
  List<String> get _unitOptions => widget.unitOptions ?? const [];

  @override
  void initState() {
    super.initState();
    // Taken as given, not filtered through unitOptions: the keyboard's own
    // unit column commits labels that are never in that list, so gating on it
    // discarded the seed for exactly the sheet the seed exists for — a rate
    // sheet has no unit row at all, so every seed was dropped and the unit
    // vanished on the second save of a round-trip.
    _selectedUnit = widget.unit;
    _errors = List.filled(widget.titles.length, null);
    _controllers = List.generate(
      widget.titles.length,
      _createNumberController,
    );
    _focusNodes = List.generate(widget.titles.length, _createFocusNode);
    if (widget.nameLabel != null) _buildNameField();
    _rebuildUnitGroups();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // The sheet can be gone before this runs — a route popped in the same
      // frame, or a parent rebuild that drops it. dispose() has disposed the
      // nodes by then, and requesting focus on a disposed one throws.
      if (!mounted) return;
      if (_focusNodes.isNotEmpty) {
        _focusNodes.first.requestFocus();
      }
    });
  }

  String _initialTextAt(int index) {
    if (widget.isSingleValue) return widget.initialValue ?? '';
    final data = widget.initialData;
    return data != null && index < data.values.length ? data.values[index] : '';
  }

  TextEditingController _createNumberController(int index) => _createController(
        text: _initialTextAt(index),
        onTextChanged: () => _clearNumberErrors(index),
      );

  TextEditingController _createController({
    required String text,
    required VoidCallback onTextChanged,
  }) {
    final controller = TextEditingController(text: text);
    var textBeforeThisChange = text;
    controller.addListener(() {
      if (controller.text == textBeforeThisChange) return;
      textBeforeThisChange = controller.text;
      onTextChanged();
    });
    return controller;
  }

  void _buildNameField() {
    final controller = _createController(
      text: widget.initialName ?? '',
      onTextChanged: _clearNameError,
    );
    final node = FocusNode();
    node.addListener(() {
      setState(() {
        _nameHasFocus = node.hasFocus;
      });
      if (node.hasFocus) _checkRowOnLeaving(_activeIndex);
    });
    _nameController = controller;
    _nameFocusNode = node;
  }

  void _dropNameFieldAfterThisFrame() {
    final controller = _nameController;
    final node = _nameFocusNode;
    _nameController = null;
    _nameFocusNode = null;
    _nameError = null;
    _nameHasFocus = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller?.dispose();
      node?.dispose();
    });
  }

  void _clearNameError() {
    setState(() {
      _nameError = null;
      _submitError = null;
    });
  }

  FocusNode _createFocusNode(int index) {
    final node = FocusNode();
    node.addListener(() {
      if (node.hasFocus) {
        final previousIndex = _activeIndex;
        setState(() {
          _activeIndex = index;
        });
        if (previousIndex != index) _checkRowOnLeaving(previousIndex);
      }
    });
    return node;
  }

  List<String> get _values =>
      [for (final controller in _controllers) controller.text];

  String? _rowMessage() {
    final message = widget.rowValidator?.call(_values);
    return message == null || message.isEmpty ? null : message;
  }

  bool get _showsFieldMessage =>
      _rowError != null ||
      _nameError != null ||
      _errors.any((error) => error != null);

  void _checkRowOnLeaving(int index) {
    if (_isSubmitting || _showsFieldMessage) return;
    final String? error;
    try {
      error = _rowMessage();
    } catch (exception, stack) {
      _reportAppError(exception, stack, 'while CoreValueEditorSheet validated');
      return;
    }
    if (error == null) return;
    setState(() {
      _submitError = null;
      _rowError = error;
      _rowErrorIndex = index;
    });
  }

  // The field lists are sized from titles, so a rebuild that changes their
  // length has to resize them too — indexing them off a stale length throws.
  // Only the tail moves, so the index each focus listener closed over stays
  // correct for the fields that survive.
  @override
  void didUpdateWidget(CoreValueEditorSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    final unitOptionsChanged =
        !listEquals(widget.unitOptions, oldWidget.unitOptions);
    if (unitOptionsChanged ||
        widget.unitGroupLabel != oldWidget.unitGroupLabel) {
      _rebuildUnitGroups();
    }

    if ((widget.nameLabel == null) != (oldWidget.nameLabel == null)) {
      if (widget.nameLabel == null) {
        _dropNameFieldAfterThisFrame();
      } else {
        _buildNameField();
      }
    }

    if (widget.unit != oldWidget.unit) {
      // A new seed replaces whatever the old one left behind.
      _selectedUnit = widget.unit;
    } else if (unitOptionsChanged) {
      // A unit the row no longer offers must not still be committed — a unit
      // system toggled from ['m','cm'] to ['ft','in'] would otherwise report
      // 'cm'. Only what the old row offered is dropped: a selection made on
      // the keyboard's own unit column was never in this list and is still
      // the user's answer.
      final selected = _selectedUnit;
      if (selected != null &&
          (oldWidget.unitOptions?.contains(selected) ?? false) &&
          !_unitOptions.contains(selected)) {
        _selectedUnit = null;
      }
    }

    final length = widget.titles.length;
    if (length == oldWidget.titles.length) return;

    for (var i = length; i < _controllers.length; i++) {
      _controllers[i].dispose();
      _focusNodes[i].dispose();
    }
    if (length < _controllers.length) {
      _controllers.removeRange(length, _controllers.length);
      _focusNodes.removeRange(length, _focusNodes.length);
    } else {
      for (var i = _controllers.length; i < length; i++) {
        // Seeded exactly as initState does. Bare controllers here render the
        // new fields blank even when initialData carries their values, and
        // _submit then writes '' over data the row already had.
        _controllers.add(_createNumberController(i));
        _focusNodes.add(_createFocusNode(i));
      }
    }
    // List.filled is fixed-length, so it is replaced rather than resized.
    _errors = List.filled(length, null);
    _rowError = null;
    _activeIndex = _activeIndex.clamp(0, length == 0 ? 0 : length - 1);
  }

  @override
  void dispose() {
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    _nameController?.dispose();
    _nameFocusNode?.dispose();
    super.dispose();
  }

  void _clearNumberErrors(int index) {
    if (_submitError == null && _rowError == null && _errors[index] == null) {
      return;
    }
    setState(() {
      _submitError = null;
      _rowError = null;
      _errors[index] = null;
    });
  }

  void _insertText(String input) {
    if (_isSubmitting) return;
    if (_activeIndex >= 0 && _activeIndex < _controllers.length) {
      final controller = _controllers[_activeIndex];
      final text = controller.text;
      final selection = controller.selection;

      if (selection.isValid) {
        final newText =
            text.replaceRange(selection.start, selection.end, input);
        controller.value = TextEditingValue(
          text: newText,
          selection:
              TextSelection.collapsed(offset: selection.start + input.length),
        );
      } else {
        controller.text = text + input;
        controller.selection =
            TextSelection.collapsed(offset: controller.text.length);
      }
    }
  }

  void _onDigitPressed(DigitType digit) {
    _insertText(digit.label);
  }

  void _onControlAction(ControlAction action) {
    if (_isSubmitting) return;
    if (_activeIndex >= 0 && _activeIndex < _controllers.length) {
      final controller = _controllers[_activeIndex];
      final text = controller.text;
      final selection = controller.selection;

      if (action == ControlAction.delete) {
        if (selection.isValid && !selection.isCollapsed) {
          final newText = text.replaceRange(selection.start, selection.end, '');
          controller.value = TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: selection.start),
          );
        } else if (text.isNotEmpty &&
            selection.isValid &&
            selection.start > 0) {
          final newText =
              text.replaceRange(selection.start - 1, selection.start, '');
          controller.value = TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: selection.start - 1),
          );
        } else if (text.isNotEmpty && !selection.isValid) {
          controller.text = text.substring(0, text.length - 1);
        }
      } else if (action == ControlAction.clearAll) {
        controller.text = '';
      }
    }
  }

  bool _validateAndShowErrors() {
    final validator = widget.validator;
    final nameController = _nameController;
    final String? nameError;
    final List<String?> errors;
    final String? rowError;
    try {
      nameError = nameController == null
          ? null
          : widget.nameValidator?.call(nameController.text);
      errors = [
        for (final controller in _controllers)
          validator == null ? null : validator(controller.text),
      ];
      final isRefused =
          nameError != null || errors.any((error) => error != null);
      rowError = isRefused ? null : _rowMessage();
    } catch (exception, stack) {
      _reportAppError(exception, stack, 'while CoreValueEditorSheet validated');
      return false;
    }
    setState(() {
      _submitError = null;
      _nameError = nameError;
      _errors = errors;
      // A message that already shows stays under its field, also when the user
      // presses the commit key from another one.
      if (_rowError == null) _rowErrorIndex = _activeIndex;
      _rowError = rowError;
    });
    if (nameError != null) {
      _nameFocusNode?.requestFocus();
      return false;
    }
    final firstError = rowError != null
        ? _rowErrorIndex
        : errors.indexWhere((error) => error != null);
    if (firstError == -1) return true;
    _focusNodes[firstError].requestFocus();
    return false;
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_validateAndShowErrors()) return;

    if (widget.isSingleValue) {
      final value = _controllers.first.text;
      final result = CoreValueEditorResult(
        value: value,
        unit: _selectedUnit,
        name: _nameController?.text,
      );
      if (!await _appTakes(widget.onSubmitValue, result) || !mounted) return;
      widget.onSaved?.call(result.value, result.unit);
      _close(result);
      return;
    }

    final result = SizeEntryResult(
      values: _values,
      intent: widget.initialData == null
          ? SizeOperationIntent.add
          : SizeOperationIntent.edit,
      index: widget.initialIndex,
      name: _nameController?.text,
    );
    if (!await _appTakes(widget.onSubmit, result) || !mounted) return;
    _close(result);
  }

  void _close(Object result) {
    // The app may have opened a dialog over the sheet while it answered: the
    // sheet closes under it, and the dialog stays.
    final route = ModalRoute.of(context);
    if (route == null || route.isCurrent) {
      return Navigator.of(context).pop(result);
    }
    Navigator.of(context).removeRoute(route, result);
  }

  Future<bool> _appTakes<T>(
    Future<CoreValueEditorError?> Function(T result)? onSubmit,
    T result,
  ) async {
    if (onSubmit == null) return true;
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });
    CoreValueEditorError? error;
    var threw = false;
    try {
      error = await onSubmit(result);
    } catch (exception, stack) {
      threw = true;
      _reportAppError(
        exception,
        stack,
        "while CoreValueEditorSheet waited for the app's answer",
      );
    }
    if (!mounted) return false;
    setState(() {
      _isSubmitting = false;
      _submitError = error;
    });
    // A dismissed sheet is still mounted while it slides away, and takes no
    // answer: no onSaved and no close.
    final isDismissed = !(ModalRoute.of(context)?.isActive ?? true);
    return !threw && error == null && !isDismissed;
  }

  void _reportAppError(Object exception, StackTrace stack, String during) {
    FlutterError.reportError(FlutterErrorDetails(
      exception: exception,
      stack: stack,
      library: 'ripplearc_coreui',
      context: ErrorDescription(during),
    ));
  }

  Widget _buildTextField(int index) {
    final error =
        _errors[index] ?? (index == _rowErrorIndex ? _rowError : null);
    return CoreTextField(
      label: '${widget.titles[index]}*',
      controller: _controllers[index],
      focusNode: _focusNodes[index],
      keyboardType: TextInputType.none,
      errorTextList: error == null ? null : [error],
    );
  }

  Widget _buildNameTextField() {
    final error = _nameError;
    return Padding(
      padding: const EdgeInsets.only(bottom: CoreSpacing.space4),
      child: ExcludeFocus(
        excluding: _isSubmitting,
        child: IgnorePointer(
          ignoring: _isSubmitting,
          child: CoreTextField(
            key: CoreValueEditorSheet.nameFieldKey,
            label: '${widget.nameLabel}*',
            controller: _nameController,
            focusNode: _nameFocusNode,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            errorTextList: error == null ? null : [error],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTextFieldRows() {
    if (widget.isSingleValue) {
      return [_buildTextField(0)];
    }

    final rows = <Widget>[];
    for (int i = 0; i < widget.titles.length; i += 2) {
      final hasSecond = i + 1 < widget.titles.length;
      rows.add(
        Padding(
          padding: EdgeInsets.only(
            bottom: i + 2 < widget.titles.length ? CoreSpacing.space4 : 0,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: hasSecond ? CoreSpacing.space2 : 0,
                  ),
                  child: _buildTextField(i),
                ),
              ),
              if (hasSecond)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: CoreSpacing.space2),
                    child: _buildTextField(i + 1),
                  ),
                )
              else
                const Spacer(),
            ],
          ),
        ),
      );
    }
    return rows;
  }

  void _rebuildUnitGroups() {
    // Kept between builds: CoreKeyboard compares allGroups by identity.
    _unitGroupName = GroupNameType(
      id: 'Unit',
      label: widget.unitGroupLabel ?? '',
    );
    final unitOptions = _unitOptions;
    _unitGroups = unitOptions.isEmpty
        ? const []
        : [
            FunctionGroup(
              name: _unitGroupName,
              keys: [
                for (final unit in unitOptions)
                  KeyType(
                    groupName: _unitGroupName.id,
                    id: unit,
                    label: unit,
                    action: () {},
                  ),
              ],
            ),
          ];
  }

  void _onUnitKeyTapped(KeyType key) {
    if (widget.isSingleValue) {
      // Kept out of the text, or a round-trip reads '12.3cm' as '12.3cmcm'.
      _selectUnit(key.id);
      return;
    }
    _insertText(key.label);
  }

  void _onUnitSelected(UnitType unit) {
    if (!widget.isSingleValue) {
      _insertText(unit.label);
      return;
    }
    // ÷ composes compound units ('ft/in'), which only multi-column mode has.
    if (unit == UnitType.divideSymbol) return;
    _selectUnit(unit.label);
  }

  void _selectUnit(String unit) {
    if (_isSubmitting) return;
    setState(() {
      _selectedUnit = unit;
      _submitError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    final title = widget.title ??
        (widget.initialData != null
            ? widget.editSizeTitle
            : widget.addSizeTitle);
    final submitError = _submitError;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: colors.pageBackground,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(CoreSpacing.space8),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CoreDragHandle(),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  CoreSpacing.space4,
                  0,
                  CoreSpacing.space4,
                  CoreSpacing.space4,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: typography.bodyLargeSemiBold
                          .copyWith(color: colors.textHeadline),
                    ),
                    const SizedBox(height: CoreSpacing.space4),
                    Flexible(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.35,
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              if (submitError != null && submitError.showInline)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: CoreSpacing.space4,
                                  ),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: CoreInlineErrorRow(
                                      key: CoreValueEditorSheet.submitErrorKey,
                                      title: submitError.title,
                                      message: submitError.message,
                                    ),
                                  ),
                                ),
                              if (widget.nameLabel != null)
                                _buildNameTextField(),
                              ..._buildTextFieldRows(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!_nameHasFocus)
              CoreKeyboard(
                currentGroup: _unitGroupName,
                allGroups: _unitGroups,
                onDigitPressed: _onDigitPressed,
                onUnitSelected: _onUnitSelected,
                onOperatorPressed: (op) => _insertText(op.symbol),
                onControlAction: _onControlAction,
                onResultTapped: _submit,
                onGroupSelected: (_) {},
                onKeyTapped: _onUnitKeyTapped,
                onUnitSystemChanged: (_) {},
                customResultLabel: widget.resultLabel,
                semantics: widget.keyboardSemantics,
                labels: widget.keyboardLabels,
                parenEnabled: false,
                resultEnabled: !_isSubmitting,
                parenSemanticLabel: widget.parenSemanticLabel,
              ),
          ],
        ),
      ),
    );
  }
}
