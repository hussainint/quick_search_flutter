import 'package:flutter/material.dart';

import '../theme.dart';

/// Renders a single line of text with the portion matching [query] visually
/// highlighted using [SpotlightTheme.highlightStyle] (or bold by default).
///
/// Matching is case-insensitive. When [query] is empty or not found in [text],
/// the full [text] is rendered with [baseStyle].
///
/// ```dart
/// HighlightText(
///   text: 'App Settings',
///   query: 'set',
///   baseStyle: TextStyle(color: Colors.white),
/// )
/// ```
class HighlightText extends StatelessWidget {
  /// Creates a [HighlightText] widget.
  const HighlightText({
    super.key,
    required this.text,
    required this.query,
    this.baseStyle,
  });

  /// The full text to display.
  final String text;

  /// The substring to highlight (case-insensitive).
  final String query;

  /// [TextStyle] applied to non-highlighted portions of [text].
  final TextStyle? baseStyle;

  @override
  Widget build(BuildContext context) {
    final spotlightTheme = Theme.of(context).extension<SpotlightTheme>();
    final highlightStyle = spotlightTheme?.highlightStyle ??
        const TextStyle(fontWeight: FontWeight.bold);

    if (query.isEmpty) {
      return Text(text, style: baseStyle);
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final matchIndex = lowerText.indexOf(lowerQuery);

    if (matchIndex == -1) {
      return Text(text, style: baseStyle);
    }

    final before = text.substring(0, matchIndex);
    final match = text.substring(matchIndex, matchIndex + query.length);
    final after = text.substring(matchIndex + query.length);

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          if (before.isNotEmpty) TextSpan(text: before),
          TextSpan(
            text: match,
            style: (baseStyle ?? const TextStyle()).merge(highlightStyle),
          ),
          if (after.isNotEmpty) TextSpan(text: after),
        ],
      ),
    );
  }
}
