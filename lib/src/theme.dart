import 'package:flutter/material.dart';

/// A [ThemeExtension] that controls every visual aspect of the search overlay.
///
/// All fields are nullable — the overlay falls back to sensible defaults from
/// the ambient [Theme] whenever a field is null.
///
/// Register it in your app theme:
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     extensions: [
///       SpotlightTheme(
///         overlayColor: Colors.black87,
///         surfaceColor: Color(0xFF1E1E2E),
///         inputTextStyle: TextStyle(color: Colors.white, fontSize: 18),
///       ),
///     ],
///   ),
/// );
/// ```
@immutable
class SpotlightTheme extends ThemeExtension<SpotlightTheme> {
  /// Creates a [SpotlightTheme].
  const SpotlightTheme({
    this.overlayColor,
    this.surfaceColor,
    this.surfaceElevation,
    this.borderRadius,
    this.inputTextStyle,
    this.inputHintStyle,
    this.inputDecoration,
    this.dividerColor,
    this.itemHoverColor,
    this.selectedItemColor,
    this.titleStyle,
    this.subtitleStyle,
    this.highlightStyle,
    this.loadingIndicatorColor,
    this.emptyStateWidget,
    this.maxHeight,
    this.width,
    this.animationDuration,
  });

  /// Background color of the modal barrier behind the overlay card.
  ///
  /// Defaults to [Colors.black54].
  final Color? overlayColor;

  /// Background color of the search card itself.
  ///
  /// Defaults to the ambient [ColorScheme.surface].
  final Color? surfaceColor;

  /// Material elevation of the search card.
  ///
  /// Defaults to `12`.
  final double? surfaceElevation;

  /// Border radius of the search card.
  ///
  /// Defaults to `BorderRadius.circular(12)`.
  final BorderRadius? borderRadius;

  /// [TextStyle] applied to the user's search query text.
  final TextStyle? inputTextStyle;

  /// [TextStyle] applied to the placeholder hint inside the search field.
  final TextStyle? inputHintStyle;

  /// Full [InputDecoration] for the search [TextField].
  ///
  /// When provided, all other input style fields are ignored.
  final InputDecoration? inputDecoration;

  /// Color of the horizontal divider between the input and the results list.
  ///
  /// Defaults to [Colors.white12].
  final Color? dividerColor;

  /// Background color of a result tile on hover (desktop/web).
  ///
  /// Defaults to [Colors.white10].
  final Color? itemHoverColor;

  /// Background color of the keyboard-selected result tile.
  ///
  /// Defaults to the ambient [ColorScheme.primaryContainer].
  final Color? selectedItemColor;

  /// [TextStyle] for the primary title of each result tile.
  final TextStyle? titleStyle;

  /// [TextStyle] for the optional subtitle of each result tile.
  final TextStyle? subtitleStyle;

  /// [TextStyle] applied to the highlighted (matched) portion of the title.
  ///
  /// Defaults to `TextStyle(fontWeight: FontWeight.bold)`.
  final TextStyle? highlightStyle;

  /// Color of the [CircularProgressIndicator] shown during async loading.
  final Color? loadingIndicatorColor;

  /// Widget to display when the results list is empty.
  ///
  /// Defaults to a centered "No results" text.
  final Widget? emptyStateWidget;

  /// Maximum height of the results list section in logical pixels.
  ///
  /// Defaults to `360`.
  final double? maxHeight;

  /// Width of the search card as a fraction of the screen width (0.0 – 1.0),
  /// clamped to a [minWidth] of 320 px and [maxWidth] of 720 px.
  ///
  /// Defaults to `0.45`.
  final double? width;

  /// Duration of the entry/exit [ScaleTransition] + [FadeTransition].
  ///
  /// Defaults to `Duration(milliseconds: 150)`.
  final Duration? animationDuration;

  @override
  SpotlightTheme copyWith({
    Color? overlayColor,
    Color? surfaceColor,
    double? surfaceElevation,
    BorderRadius? borderRadius,
    TextStyle? inputTextStyle,
    TextStyle? inputHintStyle,
    InputDecoration? inputDecoration,
    Color? dividerColor,
    Color? itemHoverColor,
    Color? selectedItemColor,
    TextStyle? titleStyle,
    TextStyle? subtitleStyle,
    TextStyle? highlightStyle,
    Color? loadingIndicatorColor,
    Widget? emptyStateWidget,
    double? maxHeight,
    double? width,
    Duration? animationDuration,
  }) {
    return SpotlightTheme(
      overlayColor: overlayColor ?? this.overlayColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      surfaceElevation: surfaceElevation ?? this.surfaceElevation,
      borderRadius: borderRadius ?? this.borderRadius,
      inputTextStyle: inputTextStyle ?? this.inputTextStyle,
      inputHintStyle: inputHintStyle ?? this.inputHintStyle,
      inputDecoration: inputDecoration ?? this.inputDecoration,
      dividerColor: dividerColor ?? this.dividerColor,
      itemHoverColor: itemHoverColor ?? this.itemHoverColor,
      selectedItemColor: selectedItemColor ?? this.selectedItemColor,
      titleStyle: titleStyle ?? this.titleStyle,
      subtitleStyle: subtitleStyle ?? this.subtitleStyle,
      highlightStyle: highlightStyle ?? this.highlightStyle,
      loadingIndicatorColor:
          loadingIndicatorColor ?? this.loadingIndicatorColor,
      emptyStateWidget: emptyStateWidget ?? this.emptyStateWidget,
      maxHeight: maxHeight ?? this.maxHeight,
      width: width ?? this.width,
      animationDuration: animationDuration ?? this.animationDuration,
    );
  }

  @override
  SpotlightTheme lerp(SpotlightTheme? other, double t) {
    if (other is! SpotlightTheme) return this;
    return SpotlightTheme(
      overlayColor: Color.lerp(overlayColor, other.overlayColor, t),
      surfaceColor: Color.lerp(surfaceColor, other.surfaceColor, t),
      surfaceElevation:
          _lerpDouble(surfaceElevation, other.surfaceElevation, t),
      borderRadius: BorderRadius.lerp(borderRadius, other.borderRadius, t),
      inputTextStyle:
          TextStyle.lerp(inputTextStyle, other.inputTextStyle, t),
      inputHintStyle:
          TextStyle.lerp(inputHintStyle, other.inputHintStyle, t),
      inputDecoration: t < 0.5 ? inputDecoration : other.inputDecoration,
      dividerColor: Color.lerp(dividerColor, other.dividerColor, t),
      itemHoverColor: Color.lerp(itemHoverColor, other.itemHoverColor, t),
      selectedItemColor:
          Color.lerp(selectedItemColor, other.selectedItemColor, t),
      titleStyle: TextStyle.lerp(titleStyle, other.titleStyle, t),
      subtitleStyle: TextStyle.lerp(subtitleStyle, other.subtitleStyle, t),
      highlightStyle:
          TextStyle.lerp(highlightStyle, other.highlightStyle, t),
      loadingIndicatorColor:
          Color.lerp(loadingIndicatorColor, other.loadingIndicatorColor, t),
      emptyStateWidget: t < 0.5 ? emptyStateWidget : other.emptyStateWidget,
      maxHeight: _lerpDouble(maxHeight, other.maxHeight, t),
      width: _lerpDouble(width, other.width, t),
      animationDuration: t < 0.5 ? animationDuration : other.animationDuration,
    );
  }

  static double? _lerpDouble(double? a, double? b, double t) {
    if (a == null && b == null) return null;
    return (a ?? 0) + ((b ?? 0) - (a ?? 0)) * t;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpotlightTheme &&
          runtimeType == other.runtimeType &&
          overlayColor == other.overlayColor &&
          surfaceColor == other.surfaceColor &&
          surfaceElevation == other.surfaceElevation &&
          borderRadius == other.borderRadius &&
          inputTextStyle == other.inputTextStyle &&
          inputHintStyle == other.inputHintStyle &&
          inputDecoration == other.inputDecoration &&
          dividerColor == other.dividerColor &&
          itemHoverColor == other.itemHoverColor &&
          selectedItemColor == other.selectedItemColor &&
          titleStyle == other.titleStyle &&
          subtitleStyle == other.subtitleStyle &&
          highlightStyle == other.highlightStyle &&
          loadingIndicatorColor == other.loadingIndicatorColor &&
          maxHeight == other.maxHeight &&
          width == other.width &&
          animationDuration == other.animationDuration;

  @override
  int get hashCode => Object.hashAll([
        overlayColor,
        surfaceColor,
        surfaceElevation,
        borderRadius,
        inputTextStyle,
        inputHintStyle,
        inputDecoration,
        dividerColor,
        itemHoverColor,
        selectedItemColor,
        titleStyle,
        subtitleStyle,
        highlightStyle,
        loadingIndicatorColor,
        maxHeight,
        width,
        animationDuration,
      ]);
}
