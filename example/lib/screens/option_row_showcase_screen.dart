import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

class OptionRowShowcaseScreen extends StatefulWidget {
  const OptionRowShowcaseScreen({super.key});

  @override
  State<OptionRowShowcaseScreen> createState() =>
      _OptionRowShowcaseScreenState();
}

class _OptionRowShowcaseScreenState extends State<OptionRowShowcaseScreen> {
  String _pickedUnit = 'gal';

  static const _units = [
    ('gal', 'Gallon'),
    ('qt', 'Quart'),
    ('L', 'Litre'),
    ('Each', null),
  ];

  @override
  Widget build(BuildContext context) {
    final typography = Theme.of(context).coreTypography;

    return Scaffold(
      appBar: AppBar(
        title: Text('Option Row', style: typography.bodyLargeSemiBold),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: CoreSpacing.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CoreSpacing.space5,
              ),
              child: Text('Pick one unit', style: typography.bodyLargeSemiBold),
            ),
            const SizedBox(height: CoreSpacing.space2),
            for (final (symbol, name) in _units)
              CoreOptionRow(
                label: symbol,
                description: name,
                selected: symbol == _pickedUnit,
                onSelected: () => setState(() => _pickedUnit = symbol),
              ),
            const SizedBox(height: CoreSpacing.space4),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CoreSpacing.space5,
              ),
              child: Text('Disabled', style: typography.bodyLargeSemiBold),
            ),
            const SizedBox(height: CoreSpacing.space2),
            CoreOptionRow(
              label: 'ft³',
              description: 'Cubic foot',
              selected: false,
              enabled: false,
              onSelected: () {},
            ),
          ],
        ),
      ),
    );
  }
}
