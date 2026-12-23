import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

class ChoiceChipShowcaseScreen extends StatefulWidget {
  const ChoiceChipShowcaseScreen({super.key});

  @override
  State<ChoiceChipShowcaseScreen> createState() =>
      _ChoiceChipShowcaseScreenState();
}

class _ChoiceChipShowcaseScreenState extends State<ChoiceChipShowcaseScreen> {
  static const _presets = ['0%', '10%', '15%', '20%', r'$ amount', 'Other %'];
  static const _categories = [
    ('Materials', '20%'),
    ('Labor', r'$200'),
    ('Equipment', '10%'),
  ];

  String _selected = '0%';

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    return Scaffold(
      backgroundColor: colors.pageBackground,
      appBar: AppBar(
        title: const Text('Choice Chip Showcase'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CoreSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Presets', style: typography.titleMediumSemiBold),
            const SizedBox(height: CoreSpacing.space2),
            _buildGrid(
              runSpacing: CoreSpacing.space1,
              chips: [
                for (final preset in _presets)
                  CoreChoiceChip(
                    label: preset,
                    selected: _selected == preset,
                    onTap: () => setState(() => _selected = preset),
                  ),
              ],
            ),
            const SizedBox(height: CoreSpacing.space6),
            Text('Categories', style: typography.titleMediumSemiBold),
            const SizedBox(height: CoreSpacing.space2),
            _buildGrid(
              runSpacing: CoreSpacing.space2,
              chips: [
                for (final (name, rate) in _categories)
                  CoreChoiceChip(
                    label: name,
                    detail: rate,
                    selected: true,
                    onTap: () {},
                  ),
              ],
            ),
            const SizedBox(height: CoreSpacing.space6),
            Text('Disabled', style: typography.titleMediumSemiBold),
            const SizedBox(height: CoreSpacing.space2),
            _buildGrid(
              runSpacing: CoreSpacing.space1,
              chips: const [
                CoreChoiceChip(label: '18%', selected: true, onTap: null),
                CoreChoiceChip(label: '20%', selected: false, onTap: null),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid({
    required double runSpacing,
    required List<Widget> chips,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = (constraints.maxWidth - 2 * CoreSpacing.space2) / 3;
        return Wrap(
          spacing: CoreSpacing.space2,
          runSpacing: runSpacing,
          children: [
            for (final chip in chips) SizedBox(width: cell, child: chip),
          ],
        );
      },
    );
  }
}
