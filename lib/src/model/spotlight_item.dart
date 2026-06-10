import 'package:flutter/widgets.dart';

/// Represents a single item that appears in the search results list.
///
/// Provide at minimum a [title] and an [onSelected] callback.
///
/// ```dart
/// SpotlightItem(
///   title: 'Settings',
///   subtitle: 'App preferences',
///   leading: Icon(Icons.settings),
///   onSelected: () => Navigator.pushNamed(context, '/settings'),
/// )
/// ```
class SpotlightItem {
  /// Creates a [SpotlightItem].
  const SpotlightItem({
    required this.title,
    required this.onSelected,
    this.subtitle,
    this.leading,
  });

  /// The primary label displayed in the result tile and used for matching.
  final String title;

  /// An optional secondary description displayed beneath [title].
  final String? subtitle;

  /// An optional widget (e.g. an [Icon] or avatar) displayed to the left of
  /// the title.
  final Widget? leading;

  /// Called when the user selects this item via tap or the Enter key.
  final VoidCallback onSelected;

  @override
  String toString() => 'SpotlightItem(title: $title)';
}
