import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// Used to show a toast message to the user.
/// It provides a static interface to easily display a toast message conveniently.
/// It has the following methods:
/// [showError] shows an error toast.
/// [showSuccess] shows a success toast.
/// [showWarning] shows a warning toast.
/// [showAcknowledgement] shows the dark toast that reports a finished task.
/// [showReceipt] shows the receipt toast with its own action.
/// [showCustomToast] shows a custom toast.
/// example:
/// ```dart
/// CoreToast.showError(context, 'An Error Occured');
/// ```
class CoreToast {
  // The entry for the toast.
  static OverlayEntry? _entry;
  // The timer for the toast.
  static Timer? _timer;
  // Set to true to disable timers (useful for testing)
  static bool _disableTimers = false;

  /// Shows an error toast.
  ///
  /// [actionLabel] with [onAction] adds a text button such as `View`; taking
  /// it fires [onAction] once and closes the toast. The toast leaves after
  /// 3 s, except one with [actionLabel] while a screen reader is on: that one
  /// stays until it is closed or the action is taken.
  static void showError(
    BuildContext context,
    String message,
    String closeLabel, {
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _assertActionTravelsWithItsLabel(actionLabel, onAction);
    _showWithDismiss(
      context,
      (dismiss) => Toast.error(
        description: message,
        closeLabel: closeLabel,
        title: title,
        onClose: dismiss,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
      duration: _alertDuration(context, actionLabel),
    );
  }

  /// Shows a success toast.
  ///
  /// [actionLabel] with [onAction] adds a text button such as `View`; taking
  /// it fires [onAction] once and closes the toast. The toast leaves after
  /// 3 s, except one with [actionLabel] while a screen reader is on: that one
  /// stays until it is closed or the action is taken.
  static void showSuccess(
    BuildContext context,
    String message,
    String closeLabel, {
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _assertActionTravelsWithItsLabel(actionLabel, onAction);
    _showWithDismiss(
      context,
      (dismiss) => Toast.success(
        description: message,
        closeLabel: closeLabel,
        title: title,
        onClose: dismiss,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
      duration: _alertDuration(context, actionLabel),
    );
  }

  /// Shows a warning toast.
  ///
  /// [actionLabel] with [onAction] adds a text button such as `View`; taking
  /// it fires [onAction] once and closes the toast. The toast leaves after
  /// 3 s, except one with [actionLabel] while a screen reader is on: that one
  /// stays until it is closed or the action is taken.
  static void showWarning(
    BuildContext context,
    String message,
    String closeLabel, {
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _assertActionTravelsWithItsLabel(actionLabel, onAction);
    _showWithDismiss(
      context,
      (dismiss) => Toast.warning(
        description: message,
        closeLabel: closeLabel,
        title: title,
        onClose: dismiss,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
      duration: _alertDuration(context, actionLabel),
    );
  }

  /// Shows the dark acknowledgement toast that reports a finished task.
  ///
  /// It has no close button, so [duration] — 4 s by default — is the only way
  /// it leaves on its own; another toast or [cleanup] removes it sooner.
  static void showAcknowledgement(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 4),
  }) {
    showCustomToast(
      context,
      (_) => Toast.acknowledgement(description: message),
      duration: duration,
    );
  }

  /// Shows the receipt toast that confirms something was banked and offers
  /// the action that takes it back.
  ///
  /// The toast owns its own dismissal, so [duration] is handed to the widget
  /// rather than to the overlay: a second timer here could only disagree with
  /// it. Answering the toast dismisses it through the same path the timer
  /// takes, so it is removed exactly once either way.
  ///
  /// A `null` [duration] — or an active screen reader, or [disableTimers] —
  /// leaves the receipt up with no timer of its own. [disableTimers] does not
  /// change how the receipt looks: a receipt asked for with a [duration]
  /// keeps its two-line message, as it has outside a test. The caller holds no
  /// handle to it, so three things remove it after that: the user takes the
  /// action, another toast replaces it, or [cleanup] runs.
  ///
  /// [context] must be mounted and must sit under an [Overlay]; otherwise
  /// this throws a [FlutterError] before anything changes, so a toast that is
  /// already on screen is not disturbed.
  static void showReceipt(
    BuildContext context,
    String message,
    String actionLabel,
    VoidCallback onAction, {
    String? highlight,
    String? secondaryLabel,
    VoidCallback? onSecondary,
    Duration? duration = const Duration(seconds: 5),
  }) {
    final widgetDuration = _disableTimers ? null : duration;
    _showWithDismiss(
      context,
      (dismiss) => Toast.receipt(
        description: message,
        highlight: highlight,
        actionLabel: actionLabel,
        onAction: onAction,
        secondaryLabel: secondaryLabel,
        onSecondary: onSecondary,
        onClose: dismiss,
        duration: widgetDuration,
        wrapsWholeMessage: _disableTimers ? duration == null : null,
      ),
      duration: null,
    );
  }

  /// Shows a custom toast.
  /// Accepts a [context], a [toastBuilder], and an optional [duration] as parameters.
  /// A `null` [duration] leaves the entry on screen: the toast itself owns the
  /// dismissal, as [Toast.receipt] does, and a second timer here could only
  /// disagree with it.
  static void showCustomToast(
    BuildContext context,
    Widget Function(BuildContext context) toastBuilder, {
    Duration? duration = const Duration(seconds: 3),
  }) {
    // hides keyboard if visible
    FocusScope.of(context).unfocus();
    final overlay = Overlay.of(context);
    _removeEntryOnce(_entry);
    // cancels previous timer
    if (_timer != null) {
      _timer?.cancel();
    }
    final ownEntry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: 100,
        width: MediaQuery.of(context).size.width,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Material(child: toastBuilder(context)),
        ),
      ),
    );
    _entry = ownEntry;
    overlay.insert(ownEntry);

    // Only create timer if timers are not disabled
    if (!_disableTimers && duration != null) {
      _timer = Timer(duration, () => _removeEntryOnce(ownEntry));
    }
  }

  /// Cleans up any active toast and timer.
  /// This method should be called when the app is being disposed.
  static void cleanup() {
    _timer?.cancel();
    _removeEntryOnce(_entry);
  }

  static void _showWithDismiss(
    BuildContext context,
    Widget Function(VoidCallback dismiss) build, {
    Duration? duration = const Duration(seconds: 3),
  }) {
    showCustomToast(
      context,
      (overlayContext) {
        final ownEntry = _entry;
        return build(() => _removeEntryOnce(ownEntry));
      },
      duration: duration,
    );
  }

  static void _assertActionTravelsWithItsLabel(
    String? actionLabel,
    VoidCallback? onAction,
  ) {
    assert(
      (actionLabel == null) == (onAction == null),
      'actionLabel and onAction travel together: an action with no label '
      'is invisible to a screen reader, and a label with no action is a '
      'dead control.',
    );
  }

  static Duration? _alertDuration(BuildContext context, String? actionLabel) {
    // With a screen reader on, the user moves one item at a time and may
    // reach the action after 3 s, so the alert waits to be closed, as the
    // receipt does.
    final screenReaderOn =
        MediaQuery.maybeAccessibleNavigationOf(context) ?? false;
    return actionLabel != null && screenReaderOn
        ? null
        : const Duration(seconds: 3);
  }

  static void _removeEntryOnce(OverlayEntry? entry) {
    if (entry == null || !identical(entry, _entry)) return;
    _entry = null;
    entry.remove();
    entry.dispose();
  }

  /// Disables timers for testing purposes.
  /// Call this in test setup to avoid timer issues.
  static void disableTimers() {
    _disableTimers = true;
  }

  /// Enables timers (default behavior).
  /// Call this in test teardown to restore normal behavior.
  static void enableTimers() {
    _disableTimers = false;
  }
}
