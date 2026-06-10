import 'package:flutter/foundation.dart';

/// Controls the open/close state of the [SpotlightSearch] overlay.
///
/// Attach a single [SpotlightController] to a [SpotlightSearch] widget and
/// call [open], [close], or [toggle] from anywhere in your widget tree —
/// typically from a [HardwareKeyboard] handler or a toolbar button.
///
/// ```dart
/// final controller = SpotlightController();
///
/// @override
/// void initState() {
///   super.initState();
///   HardwareKeyboard.instance.addHandler(_onKey);
/// }
///
/// bool _onKey(KeyEvent event) {
///   if (event is KeyDownEvent &&
///       event.logicalKey == LogicalKeyboardKey.keyK &&
///       HardwareKeyboard.instance.isMetaPressed) {
///     controller.toggle();
///     return true;
///   }
///   return false;
/// }
/// ```
class SpotlightController extends ChangeNotifier {
  bool _isOpen = false;

  /// Whether the search overlay is currently visible.
  bool get isOpen => _isOpen;

  /// Opens the search overlay.
  ///
  /// Calling this when already open has no effect.
  void open() {
    if (_isOpen) return;
    _isOpen = true;
    notifyListeners();
  }

  /// Closes the search overlay and clears the query.
  ///
  /// Calling this when already closed has no effect.
  void close() {
    if (!_isOpen) return;
    _isOpen = false;
    notifyListeners();
  }

  /// Toggles the search overlay between open and closed.
  void toggle() {
    _isOpen ? close() : open();
  }
}
