import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../showcase_keyboard_semantics.dart';

/// Demonstrates both modes of [CoreValueEditorSheet]: the multi-column size
/// editor the geometry area opens, and the single-value editor a dependent-key
/// pill opens on the calculator page.
class ValueEditorSheetShowcaseScreen extends StatefulWidget {
  const ValueEditorSheetShowcaseScreen({super.key});

  @override
  State<ValueEditorSheetShowcaseScreen> createState() =>
      _ValueEditorSheetShowcaseScreenState();
}

class _ValueEditorSheetShowcaseScreenState
    extends State<ValueEditorSheetShowcaseScreen> {
  static const _unitOptions = ['m', 'cm', 'mm'];

  static const _unitGroupLabel = 'Unit';

  static const _materials = {'concrete', 'gravel', 'sand'};

  String _lastResult = 'Nothing committed yet.';

  void _report(String description) {
    setState(() {
      _lastResult = description;
    });
  }

  Future<void> _openSizeSheet() async {
    final result = await CoreValueEditorSheet.show(
      context: context,
      titles: const ['Length', 'Width'],
      addSizeTitle: 'Add size',
      editSizeTitle: 'Edit size',
      resultLabel: 'Update',
      unitOptions: _unitOptions,
      unitGroupLabel: _unitGroupLabel,
      initialData: const CoreSizeCardData(
        id: '1',
        values: ['47.24in', '94.49in'],
      ),
      initialIndex: 0,
      rowValidator: (values) => values.join(' x ') == '48Inch x 108Inch'
          ? '48Inch x 108Inch is already in the list.'
          : null,
      onSubmit: _storeRefusesAZeroSideAfterASecond,
      keyboardSemantics: showcaseKeyboardSemantics,
      keyboardLabels: showcaseKeyboardLabels,
    );
    if (result == null) return;
    _report('Size committed: ${result.values.join(' x ')}');
  }

  Future<void> _openSizeSheetWithTheAppsOwnAlert() async {
    final result = await showModalBottomSheet<SizeEntryResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorsExtension.of(context).transparent,
      elevation: 0,
      builder: (_) => _RefusalToastAboveSheet(
        sheetBuilder: (onSubmit) => CoreValueEditorSheet(
          titles: const ['Length', 'Width'],
          addSizeTitle: 'Add size',
          editSizeTitle: 'Edit size',
          resultLabel: 'Add',
          unitOptions: _unitOptions,
          unitGroupLabel: _unitGroupLabel,
          onSubmit: onSubmit,
          keyboardSemantics: showcaseKeyboardSemantics,
          keyboardLabels: showcaseKeyboardLabels,
        ),
      ),
    );
    if (result == null) return;
    _report('Size committed: ${result.values.join(' x ')}');
  }

  Future<void> _openRateSheet() async {
    final result = await CoreValueEditorSheet.showSingleValue(
      context: context,
      title: 'Rate (\$ per ft²)',
      label: 'Rate',
      resultLabel: 'Update',
      initialValue: '12.3',
      // A rate carries its own unit in the title, so it needs no unit row.
      validator: (value) => (double.tryParse(value) ?? 0) > 0
          ? null
          : 'Enter a rate greater than zero',
      keyboardSemantics: showcaseKeyboardSemantics,
      keyboardLabels: showcaseKeyboardLabels,
    );
    if (result == null) return;
    _report('Rate committed: ${result.value}');
  }

  Future<CoreValueEditorError?> _storeRefusesAZeroSideAfterASecond(
    SizeEntryResult result,
  ) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!result.values.any((value) => value.trim() == '0')) return null;
    return CoreValueEditorError(
      title: 'Size not added',
      message: 'This size was not added. Try again.',
    );
  }

  Future<CoreValueEditorError?> _storeRefusesZeroAfterASecond(
    CoreValueEditorResult result,
  ) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (result.value.trim() != '0') return null;
    return CoreValueEditorError(
      title: 'Size not added',
      message: 'This size was not added. Try again.',
    );
  }

  Future<void> _openSheetSizeSheet() async {
    final result = await CoreValueEditorSheet.showSingleValue(
      context: context,
      title: 'Sheet size',
      label: 'Size',
      resultLabel: 'Add',
      unitOptions: _unitOptions,
      unitGroupLabel: _unitGroupLabel,
      unit: 'cm',
      validator: (value) => value.trim().isEmpty ? 'Enter a size' : null,
      onSubmit: _storeRefusesZeroAfterASecond,
      keyboardSemantics: showcaseKeyboardSemantics,
      keyboardLabels: showcaseKeyboardLabels,
    );
    if (result == null) return;
    _report('Sheet size committed: ${result.value} (unit: ${result.unit})');
  }

  Future<void> _openMaterialSheet() async {
    final result = await CoreValueEditorSheet.show(
      context: context,
      titles: const ['Density'],
      addSizeTitle: 'Add material',
      editSizeTitle: 'Edit material',
      resultLabel: 'Add',
      nameLabel: 'Name',
      nameValidator: (name) {
        final typed = name.trim().toLowerCase();
        if (typed.isEmpty) return 'Type a name.';
        if (_materials.contains(typed)) {
          return '“$typed” is already in the list.';
        }
        return null;
      },
      validator: (value) => (double.tryParse(value) ?? 0) > 0
          ? null
          : 'Density must be more than zero.',
      keyboardSemantics: showcaseKeyboardSemantics,
      keyboardLabels: showcaseKeyboardLabels,
    );
    if (result == null) return;
    _report('Material committed: ${result.name} at ${result.values.first}');
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Value Editor Sheet')),
      body: Padding(
        padding: const EdgeInsets.all(CoreSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CoreButton(
              label: 'Multi-column size sheet (a side of 0 is refused)',
              onPressed: _openSizeSheet,
            ),
            const SizedBox(height: CoreSpacing.space4),
            CoreButton(
              label: 'Size sheet — the app shows the refusal of a 0 itself',
              onPressed: _openSizeSheetWithTheAppsOwnAlert,
            ),
            const SizedBox(height: CoreSpacing.space4),
            CoreButton(
              label: 'Single value — rate, no unit row',
              onPressed: _openRateSheet,
            ),
            const SizedBox(height: CoreSpacing.space4),
            CoreButton(
              label: 'Single value — sheet size, with unit row (0 is refused)',
              onPressed: _openSheetSizeSheet,
            ),
            const SizedBox(height: CoreSpacing.space4),
            CoreButton(
              label: 'Add material — a name field and a density',
              onPressed: _openMaterialSheet,
            ),
            const SizedBox(height: CoreSpacing.space8),
            Text(
              _lastResult,
              style: typography.bodyMediumRegular
                  .copyWith(color: colors.textHeadline),
            ),
          ],
        ),
      ),
    );
  }
}

class _RefusalToastAboveSheet extends StatefulWidget {
  const _RefusalToastAboveSheet({required this.sheetBuilder});

  final Widget Function(CoreSizeEntrySubmit onSubmit) sheetBuilder;

  @override
  State<_RefusalToastAboveSheet> createState() =>
      _RefusalToastAboveSheetState();
}

class _RefusalToastAboveSheetState extends State<_RefusalToastAboveSheet> {
  static const _title = 'Size not added';

  static const _message = 'This size was not added. Try again.';

  static const _toastDuration = Duration(seconds: 3);

  Timer? _hideTimer;
  bool _showsToast = false;

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _showToast() {
    _hideTimer?.cancel();
    _hideTimer = Timer(_toastDuration, _hideToast);
    setState(() {
      _showsToast = true;
    });
  }

  void _hideToast() {
    _hideTimer?.cancel();
    setState(() {
      _showsToast = false;
    });
  }

  Future<CoreValueEditorError?> _refuseAZeroSide(SizeEntryResult result) async {
    if (!result.values.any((value) => value.trim() == '0')) return null;
    _showToast();
    SemanticsService.sendAnnouncement(
      View.of(context),
      '$_title. $_message',
      Directionality.of(context),
    );
    return CoreValueEditorError(
      title: _title,
      message: _message,
      showInline: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_showsToast)
          Padding(
            padding: const EdgeInsets.all(CoreSpacing.space3),
            child: Toast.error(
              title: _title,
              description: _message,
              closeLabel: 'Close',
              onClose: _hideToast,
            ),
          ),
        Flexible(child: widget.sheetBuilder(_refuseAZeroSide)),
      ],
    );
  }
}
