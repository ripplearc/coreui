import 'package:example/screens/alert_note_showcase_screen.dart';
import 'package:example/screens/app_bar_showcase_screen.dart';
import 'package:example/screens/bottom_navigation_showcase_screen.dart';
import 'package:example/screens/button_showcase_screen.dart';
import 'package:example/screens/calculator_chip_showcase_screen.dart';
import 'package:example/screens/check_row_item_showcase_screen.dart';
import 'package:example/screens/chip_showcase_screen.dart';
import 'package:example/screens/choice_chip_showcase_screen.dart';
import 'package:example/screens/date_filter_chip_showcase_screen.dart';
import 'package:example/screens/date_picker_showcase_screen.dart';
import 'package:example/screens/date_range_sheet_showcase_screen.dart';
import 'package:example/screens/details_row_showcase_screen.dart';
import 'package:example/screens/display_area_showcase_screen.dart';
import 'package:example/screens/divider_showcase_screen.dart';
import 'package:example/screens/document_row_showcase_screen.dart';
import 'package:example/screens/estimate_summary_card_showcase_screen.dart';
import 'package:example/screens/estimate_total_bar_showcase_screen.dart';
import 'package:example/screens/geometry_area_showcase_screen.dart';
import 'package:example/screens/inline_error_row_showcase_screen.dart';
import 'package:example/screens/keyboard_showcase_screen.dart';
import 'package:example/screens/list_row_showcase_screen.dart';
import 'package:example/screens/loading_indicator_showcase_screen.dart';
import 'package:example/screens/multi_select_sheet_showcase_screen.dart';
import 'package:example/screens/number_keypad_showcase_screen.dart';
import 'package:example/screens/option_row_showcase_screen.dart';
import 'package:example/screens/preferences_sheet_showcase_screen.dart';
import 'package:example/screens/progress_bar_showcase_screen.dart';
import 'package:example/screens/quick_sheet_showcase_screen.dart';
import 'package:example/screens/search/search_row_item_screen.dart';
import 'package:example/screens/search_box_showcase_screen.dart';
import 'package:example/screens/select_button_showcase_screen.dart';
import 'package:example/screens/sheet_header_showcase_screen.dart';
import 'package:example/screens/single_selector_showcase_screen.dart';
import 'package:example/screens/status_badge_showcase_screen.dart';
import 'package:example/screens/success_modal_showcase_screen.dart';
import 'package:example/screens/suggestion_area_showcase_screen.dart';
import 'package:example/screens/switch_showcase_screen.dart';
import 'package:example/screens/tabs_showcase_screen.dart';
import 'package:example/screens/text_field_showcase_screen.dart';
import 'package:example/screens/text_link_showcase_screen.dart';
import 'package:example/screens/toast_showcase_screen.dart';
import 'package:example/screens/tooltip_showcase_screen.dart';
import 'package:example/screens/underline_text_field_showcase_screen.dart';
import 'package:example/screens/unit_switch_showcase_screen.dart';
import 'package:example/screens/value_editor_sheet_showcase_screen.dart';
import 'package:example/screens/writing_dots_showcase_screen.dart';
import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

class ComponentsScreen extends StatelessWidget {
  const ComponentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('UI Components', style: textTheme.titleLarge),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Component Showcases',
                style: textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: CoreSpacing.space8),
              _buildShowcaseButton(
                context,
                'Text Field Components',
                const TextFieldScreen(),
              ),
              _buildShowcaseButton(
                context,
                'Single Select Field Components',
                const SingleItemSelectorShowcaseScreen(),
              ),
              _buildShowcaseButton(
                context,
                'Button Components',
                const ButtonShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Calculator Chip Components',
                const CalculatorChipShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Chip Components',
                const ChipShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Choice Chip Component',
                const ChoiceChipShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Display Area Component',
                const DisplayAreaShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Toast Components',
                const ToastShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Tooltip Components',
                const TooltipShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Switch Components',
                const SwitchShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Success Modal Components',
                const SuccessModalShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Geometry Area Component',
                const GeometryAreaShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Value Editor Sheet Component',
                const ValueEditorSheetShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Suggestion Area Component',
                const SuggestionAreaShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'App Bar Components',
                const AppBarShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Bottom Navigation Components',
                const BottomNavigationShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Keyboard Components',
                const KeyboardShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Number Keypad Component',
                const NumberKeypadShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Loading Indicator Components',
                const LoadingIndicatorShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Progress Bar Component',
                const ProgressBarShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Writing Dots Components',
                const WritingDotsShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Preferences Sheet Component',
                const PreferencesSheetShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Core Quick Sheet Component',
                const QuickSheetShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Select button Components',
                const SelectButtonShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Tabs Components',
                TabsShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Search Box Components',
                const SearchBoxShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Search Row Item Component',
                const SearchRowItemShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Check Row Item Component',
                const CheckRowItemShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'List Row Component',
                const ListRowShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Option Row Component',
                const OptionRowShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Alert Note Component',
                const AlertNoteShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Date Picker Component',
                const DatePickerShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Date Filter Chip Component',
                const DateFilterChipShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Date Range Sheet Component',
                const DateRangeSheetShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Multi Select Sheet Component',
                const MultiSelectSheetShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Divider Component',
                const DividerShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Document Row Component',
                const DocumentRowShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Estimate Summary Card Component',
                const EstimateSummaryCardShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Estimate Total Bar Component',
                const EstimateTotalBarShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Details Row Component',
                const DetailsRowShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Underline Text Field Component',
                const UnderlineTextFieldShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Status Badge Component',
                const StatusBadgeShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Sheet Header Component',
                const SheetHeaderShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Inline Error Row Component',
                const InlineErrorRowShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Text Link Component',
                const TextLinkShowcaseScreen(),
              ),
              const SizedBox(height: CoreSpacing.space4),
              _buildShowcaseButton(
                context,
                'Unit Switch Component',
                const UnitSwitchShowcaseScreen(),
              ),
              // Add more component showcases here as they become available
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShowcaseButton(
      BuildContext context, String label, Widget screen) {
    return ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => screen),
        );
      },
      child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}
