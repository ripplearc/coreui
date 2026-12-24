import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// A showcase screen for [CoreAlertNote]: the sample notice under its group
/// heading, as in the material look-up, and a short note.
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
          ],
        ),
      ),
    );
  }
}
