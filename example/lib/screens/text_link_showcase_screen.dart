import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// A showcase screen for [CoreTextLink]: a Rate row like the Verify screen's,
/// where "Save as my default" turns grey while the save runs, and a disabled
/// link.
class TextLinkShowcaseScreen extends StatefulWidget {
  const TextLinkShowcaseScreen({super.key});

  @override
  State<TextLinkShowcaseScreen> createState() => _TextLinkShowcaseScreenState();
}

class _TextLinkShowcaseScreenState extends State<TextLinkShowcaseScreen> {
  int _saves = 0;
  bool _isSaving = false;
  Timer? _saveTimer;

  void _save() {
    setState(() => _isSaving = true);
    _saveTimer = Timer(const Duration(seconds: 2), () {
      setState(() {
        _isSaving = false;
        _saves++;
      });
    });
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    super.dispose();
  }

  Widget _rateRow(Widget link) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            r'$52.00 /gal',
            style: theme.coreTypography.bodyLargeRegular.copyWith(
              color: theme.coreColors.textHeadline,
            ),
          ),
        ),
        Flexible(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            heightFactor: 1,
            child: link,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final typography = Theme.of(context).coreTypography;

    return Scaffold(
      appBar: AppBar(
        title: Text('Text Link', style: typography.bodyLargeSemiBold),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CoreSpacing.space5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isSaving ? 'Saving…' : 'Saved $_saves times',
              style: typography.bodyLargeSemiBold,
            ),
            const SizedBox(height: CoreSpacing.space2),
            _rateRow(
              CoreTextLink(
                label: 'Save as my default',
                onPressed: _isSaving ? null : _save,
              ),
            ),
            const SizedBox(height: CoreSpacing.space6),
            Text('Disabled', style: typography.bodyLargeSemiBold),
            const SizedBox(height: CoreSpacing.space2),
            _rateRow(
              const CoreTextLink(label: 'Save as my default', onPressed: null),
            ),
          ],
        ),
      ),
    );
  }
}
