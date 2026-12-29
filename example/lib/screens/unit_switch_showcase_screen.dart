import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// Shows [CoreUnitSwitch] with units that fit and units that do not.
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
    required String value,
    required Widget unitSwitch,
  }) {
    final typography = AppTypographyExtension.of(context);
    return Padding(
      padding: const EdgeInsets.all(CoreSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: typography.titleMediumSemiBold),
          const SizedBox(height: CoreSpacing.space4),
          unitSwitch,
          const SizedBox(height: CoreSpacing.space4),
          Text(value, style: typography.bodyMediumRegular),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _answer(
              title: 'Units that fit',
              value: _volumeUnits[_volumeIndex].label,
              unitSwitch: CoreUnitSwitch(
                semanticsLabel: 'Show the answer in',
                units: _volumeUnits,
                selectedIndex: _volumeIndex,
                onChanged: (index) => setState(() => _volumeIndex = index),
              ),
            ),
            _answer(
              title: 'Units that do not fit',
              value: _areaUnits[_areaIndex].label,
              unitSwitch: CoreUnitSwitch(
                semanticsLabel: 'Show the answer in',
                units: _areaUnits,
                selectedIndex: _areaIndex,
                onChanged: (index) => setState(() => _areaIndex = index),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
