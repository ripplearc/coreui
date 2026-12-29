import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// Shows [CoreUnitSwitch] in the title row of a [CoreDisplayArea], with units
/// that fit and units that do not, and a cost, which has no other unit.
class UnitSwitchShowcaseScreen extends StatefulWidget {
  const UnitSwitchShowcaseScreen({super.key});

  @override
  State<UnitSwitchShowcaseScreen> createState() =>
      _UnitSwitchShowcaseScreenState();
}

class _UnitSwitchShowcaseScreenState extends State<UnitSwitchShowcaseScreen> {
  static const List<CoreUnitOption> _volumeUnits = [
    CoreUnitOption(label: '80ft³', semanticsLabel: '80 cubic feet'),
    CoreUnitOption(label: '2.96yd³', semanticsLabel: '2.96 cubic yards'),
  ];

  static const List<CoreUnitOption> _areaUnits = [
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

  int _volumeIndex = 1;
  int _areaIndex = 0;

  Widget _answer({
    required String title,
    required String label,
    required String value,
    Widget? labelTrailing,
  }) {
    final typography = AppTypographyExtension.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: CoreSpacing.space6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(CoreSpacing.space4),
            child: Text(title, style: typography.titleMediumSemiBold),
          ),
          CoreDisplayArea(
            closeSemanticLabel: 'Close',
            historyPlaceholder: 'Here will show what you type',
            label: label,
            value: value,
            labelTrailing: labelTrailing,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    return Scaffold(
      backgroundColor: colors.pageBackground,
      appBar: AppBar(title: const Text('Unit Switch Showcase')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _answer(
              title: 'Units that fit',
              label: 'Volume',
              value: _volumeUnits[_volumeIndex].label,
              labelTrailing: CoreUnitSwitch(
                semanticsLabel: 'Show the answer in',
                units: _volumeUnits,
                selectedIndex: _volumeIndex,
                onChanged: (index) => setState(() => _volumeIndex = index),
              ),
            ),
            _answer(
              title: 'Units that do not fit',
              label: 'Calc',
              value: _areaUnits[_areaIndex].label,
              labelTrailing: CoreUnitSwitch(
                semanticsLabel: 'Show the answer in',
                units: _areaUnits,
                selectedIndex: _areaIndex,
                onChanged: (index) => setState(() => _areaIndex = index),
              ),
            ),
            _answer(
              title: 'A cost has no other unit',
              label: 'Cost',
              value: '\$444.00',
              labelTrailing: const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
