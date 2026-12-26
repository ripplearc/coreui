import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// A showcase screen for [CoreAlertNote]: the sample notice under its group
/// heading, as in the material look-up, a short note, and the info notes of
/// the Preview's Quantities level.
class AlertNoteShowcaseScreen extends StatelessWidget {
  const AlertNoteShowcaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typography = theme.coreTypography;

    return Scaffold(
      appBar: AppBar(
        title: Text('Alert Note', style: typography.bodyLargeSemiBold),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CoreSpacing.space5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'FROM SAMPLE COST FILE',
              style: typography.bodySmallSemiBold.copyWith(
                color: theme.coreColors.textBody,
              ),
            ),
            const SizedBox(height: CoreSpacing.space1),
            const CoreAlertNote(
              message: 'Not your own rates. Anything you pick is tagged '
                  'Sample rate until you save it as your default.',
            ),
            const SizedBox(height: CoreSpacing.space6),
            Text('A short note', style: typography.bodyLargeSemiBold),
            const SizedBox(height: CoreSpacing.space2),
            const CoreAlertNote(message: 'One short line.'),
            const SizedBox(height: CoreSpacing.space6),
            Text('Info note', style: typography.bodyLargeSemiBold),
            const SizedBox(height: CoreSpacing.space2),
            // The Quantities level of the Preview puts the note 12 dp above
            // Continue to send (CUJ 7 Sub-flow E screen 2, frame cuj8-f6b).
            const CoreAlertNote(
              message: 'Judy gets no prices or markup here. Your 15% markup '
                  'is still saved.',
              variant: CoreAlertNoteVariant.info,
            ),
            const SizedBox(height: CoreSpacing.space3),
            CoreButton(label: 'Continue to send', onPressed: () {}),
            const SizedBox(height: CoreSpacing.space6),
            Text(
              'Info note with other markups',
              style: typography.bodyLargeSemiBold,
            ),
            const SizedBox(height: CoreSpacing.space2),
            const CoreAlertNote(
              message: r'Judy gets no prices or markup here. Your $500.00 '
                  'markup is still saved.',
              variant: CoreAlertNoteVariant.info,
            ),
            const SizedBox(height: CoreSpacing.space2),
            const CoreAlertNote(
              message: 'Judy gets no prices or markup here. Your markup for '
                  'each category is still saved.',
              variant: CoreAlertNoteVariant.info,
            ),
            const SizedBox(height: CoreSpacing.space2),
            const CoreAlertNote(
              message: 'Judy gets no prices here.',
              variant: CoreAlertNoteVariant.info,
            ),
          ],
        ),
      ),
    );
  }
}
