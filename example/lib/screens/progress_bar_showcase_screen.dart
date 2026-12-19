import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// CoreProgressBar on its own, standing still with less motion, right to
/// left, and in its real place: under a sheet search box, above the rows
/// kept from the last search, while "Searching" is on.
class ProgressBarShowcaseScreen extends StatefulWidget {
  const ProgressBarShowcaseScreen({super.key});

  @override
  State<ProgressBarShowcaseScreen> createState() =>
      _ProgressBarShowcaseScreenState();
}

class _ProgressBarShowcaseScreenState extends State<ProgressBarShowcaseScreen> {
  bool _searching = true;

  Widget _section(BuildContext context, String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: CoreSpacing.space8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: CoreSpacing.space2),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Core Progress Bar Showcase')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CoreSpacing.space5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _section(
              context,
              'Running',
              const CoreProgressBar(semanticLabel: 'Loading'),
            ),
            _section(
              context,
              'Less motion (the segment stands still)',
              MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: const CoreProgressBar(semanticLabel: 'Loading'),
              ),
            ),
            _section(
              context,
              'Right to left',
              const Directionality(
                textDirection: TextDirection.rtl,
                child: CoreProgressBar(semanticLabel: 'Loading'),
              ),
            ),
            _section(
              context,
              'Over the rows kept from the last search',
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('Searching')),
                      CoreSwitch(
                        type: CoreSwitchType.normal,
                        value: _searching,
                        onChanged: (v) => setState(() => _searching = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: CoreSpacing.space2),
                  const CoreSearchBox(
                    type: CoreSearchBoxType.sheet,
                    hintText: 'Search materials',
                  ),
                  const SizedBox(height: CoreSpacing.space2),
                  // Keeps the rows still when the bar comes and goes.
                  SizedBox(
                    height: CoreSpacing.space1,
                    child: _searching
                        ? const CoreProgressBar(semanticLabel: 'Searching')
                        : null,
                  ),
                  const CoreListRow(
                    title: 'Concrete 25 MPa',
                    value: r'$145.00',
                    unit: 'm³',
                  ),
                  const CoreListRow(
                    title: 'Concrete 32 MPa',
                    value: r'$162.00',
                    unit: 'm³',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
