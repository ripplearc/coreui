import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// A showcase screen for [CoreDocumentRow]: the price list of the Detailed
/// and Summary levels, a Quantities heading with no amount, a long name and a
/// long amount.
class DocumentRowShowcaseScreen extends StatelessWidget {
  const DocumentRowShowcaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typography = theme.coreTypography;

    Widget heading(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(
            CoreSpacing.space5,
            CoreSpacing.space6,
            CoreSpacing.space5,
            CoreSpacing.space2,
          ),
          child: Text(text, style: typography.bodyLargeSemiBold),
        );

    return Scaffold(
      backgroundColor: theme.coreColors.pageBackground,
      appBar: AppBar(
        title: Text('Document Row', style: typography.bodyLargeSemiBold),
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading('Detailed'),
              const CoreDocumentRow.category(
                label: 'Materials',
                amount: r'$1,436.62',
              ),
              const CoreDocumentRow.line(
                label: 'Flooring — floor area',
                amount: r'$1,026.68',
                detail: '410.67 ft²',
              ),
              const CoreDocumentRow.line(
                label: 'Drywall sheets ½"',
                amount: r'$211.34',
                detail: '13.25 sheets',
              ),
              const CoreDocumentRow.category(
                label: 'Labor',
                amount: r'$1,557.00',
              ),
              const CoreDocumentRow.line(
                label: 'Hang & finish — labor',
                amount: r'$832.00',
                detail: r'16 h at $52.00/h',
              ),
              const CoreDocumentRow.subtotal(
                label: 'Subtotal',
                amount: r'$3,658.62',
              ),
              const CoreDocumentRow.markup(
                label: 'Markup 15%',
                amount: r'$550.96',
              ),
              heading('Summary, per-category markup'),
              const CoreDocumentRow.summary(
                label: 'Materials',
                amount: r'$1,436.62',
              ),
              const CoreDocumentRow.summary(
                label: 'Labor',
                amount: r'$1,557.00',
              ),
              const CoreDocumentRow.subtotal(
                label: 'Subtotal',
                amount: r'$3,658.62',
              ),
              const CoreDocumentRow.markup(
                label: 'Markup · Per category',
                amount: r'$553.80',
                rates: [
                  'Materials 20%',
                  r'Labor +$199.98',
                  'Equipment 10%',
                ],
              ),
              heading('Quantities heading'),
              const CoreDocumentRow.category(label: 'Equipment'),
              heading('Long name and long amount'),
              const CoreDocumentRow.line(
                label: 'Closet shelving, solid maple, two shelves and one '
                    'long hanging rail — install',
                amount: r'$725.00',
                detail: r'10 h at $72.50/h',
              ),
              const CoreDocumentRow.line(
                label: 'Mini excavator — 1.5 ton',
                amount: r'$1,234,567,890.12',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
