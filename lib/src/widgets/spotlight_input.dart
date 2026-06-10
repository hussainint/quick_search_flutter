import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// A callback invoked when the search query text changes.
typedef QueryChangedCallback = void Function(String query);

/// The autofocused search input field rendered at the top of the overlay.
///
/// Handles:
/// - Automatic focus when the overlay opens.
/// - Arrow-key (↑/↓) navigation via [onNavigate] (passes -1 for up, +1 for down).
/// - Escape key to close the overlay via [onEscape].
/// - Text changes forwarded to [onQueryChanged].
class SpotlightInput extends StatefulWidget {
  /// Creates a [SpotlightInput].
  const SpotlightInput({
    super.key,
    required this.onQueryChanged,
    required this.onNavigate,
    required this.onEscape,
    required this.onSubmit,
    this.hintText = 'Search…',
  });

  /// Called whenever the text field content changes.
  final QueryChangedCallback onQueryChanged;

  /// Called when the user presses ↑ (-1) or ↓ (+1).
  final void Function(int direction) onNavigate;

  /// Called when the user presses Escape.
  final VoidCallback onEscape;

  /// Called when the user presses Enter without arrow-key selection active.
  final VoidCallback onSubmit;

  /// Placeholder text shown inside the text field when empty.
  final String hintText;

  @override
  State<SpotlightInput> createState() => _SpotlightInputState();
}

class _SpotlightInputState extends State<SpotlightInput> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Clears the input field programmatically (called by parent on close).
  void clear() {
    _textController.clear();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowUp:
        widget.onNavigate(-1);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowDown:
        widget.onNavigate(1);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.escape:
        widget.onEscape();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.numpadEnter:
        widget.onSubmit();
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  Widget build(BuildContext context) {
    final spotlightTheme = Theme.of(context).extension<SpotlightTheme>();

    final decoration = spotlightTheme?.inputDecoration ??
        InputDecoration(
          hintText: widget.hintText,
          hintStyle: spotlightTheme?.inputHintStyle,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        );

    return Focus(
      onKeyEvent: _handleKeyEvent,
      child: TextField(
        controller: _textController,
        focusNode: _focusNode,
        autofocus: true,
        style: spotlightTheme?.inputTextStyle,
        decoration: decoration,
        onChanged: widget.onQueryChanged,
        textInputAction: TextInputAction.search,
      ),
    );
  }
}
