import 'package:flutter/foundation.dart';

import 'core_display_area.dart';
import 'display_area_stage.dart';

/// The words of the screen-reader actions that do what a swipe on
/// [CoreDisplayArea] does, through [CoreDisplayArea.stageActions].
///
/// Each action has the name a screen reader lists it by and the message it
/// reads, politely, once the action moved the display: the name of the new
/// stage. All six are the consumer's strings, as localisation is the
/// caller's responsibility. An action with an empty name is left out, and an
/// empty message is not read.
@immutable
class CoreDisplayStageActions {
  /// Creates the words of the three actions.
  const CoreDisplayStageActions({
    required this.showWholeTapeLabel,
    required this.showEarlierSessionLabel,
    required this.openHistoryLabel,
    required this.wholeTapeAnnouncement,
    required this.earlierSessionAnnouncement,
    required this.historyAnnouncement,
  });

  /// Names the action that shows every chip of the tape, e.g. "Show whole
  /// tape": [DisplayAreaStage.expandedCurrent] for a tape over two rows, and
  /// [DisplayAreaStage.collapsed] for a shorter one, which is whole there.
  final String showWholeTapeLabel;

  /// Names the action that peeks at the last session, e.g. "Show earlier
  /// session": [DisplayAreaStage.expandedPrevious].
  final String showEarlierSessionLabel;

  /// Names the action that opens the full list, e.g. "Open history":
  /// [DisplayAreaStage.fullScreen].
  final String openHistoryLabel;

  /// Read after [showWholeTapeLabel]'s action.
  final String wholeTapeAnnouncement;

  /// Read after [showEarlierSessionLabel]'s action.
  final String earlierSessionAnnouncement;

  /// Read after [openHistoryLabel]'s action.
  final String historyAnnouncement;
}
