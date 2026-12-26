import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// A showcase screen for [CoreEstimateTotalBar]: the estimate bar with no
/// markup, with the cost and markup note, with one Preview button beside the
/// total, and the total at the end of the document preview.
class EstimateTotalBarShowcaseScreen extends StatelessWidget {
  const EstimateTotalBarShowcaseScreen({super.key});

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

    Widget buttons() => Row(
          spacing: CoreSpacing.space3,
          children: [
            Expanded(
              child: CoreButton(
                label: 'Add cost',
                variant: CoreButtonVariant.secondary,
                onPressed: () {},
              ),
            ),
            Expanded(child: CoreButton(label: 'Preview', onPressed: () {})),
          ],
        );

    return Scaffold(
      backgroundColor: theme.coreColors.pageBackground,
      appBar: AppBar(
        title: Text('Estimate Total Bar', style: typography.bodyLargeSemiBold),
      ),
      body: SingleChildScrollView(
        // The bars sit in the page here, not at the bottom of the screen, so
        // the page takes the bottom inset and the bars get none.
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading('No markup'),
              CoreEstimateTotalBar(
                label: 'Total',
                amount: r'$3,658.62',
                actions: buttons(),
              ),
              heading('With a markup'),
              CoreEstimateTotalBar(
                label: 'Total',
                amount: r'$4,209.58',
                note: r'Cost $3,658.62 · Markup $550.96',
                actions: buttons(),
              ),
              heading('Empty estimate'),
              CoreEstimateTotalBar(
                label: 'Total',
                amount: r'$0.00',
                trailing: const CoreButton(
                  label: 'Preview',
                  fullWidth: false,
                  onPressed: null,
                ),
              ),
              heading('Document preview'),
              const CoreEstimateTotalBar.documentPreview(
                label: 'Total',
                amount: r'$4,209.58',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
