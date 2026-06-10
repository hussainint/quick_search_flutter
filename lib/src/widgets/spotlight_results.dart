import 'package:flutter/material.dart';

import '../model/spotlight_item.dart';
import '../theme.dart';
import 'highlight_text.dart';

/// Signature for a custom item builder used by [SpotlightResults].
typedef SpotlightItemBuilder = Widget Function(
  BuildContext context,
  SpotlightItem item,
  bool isSelected,
  String query,
);

/// Displays the list of search results below the input field.
///
/// Shows a [CircularProgressIndicator] while loading, the [SpotlightTheme.emptyStateWidget]
/// (or a default "No results" message) when [items] is empty, and otherwise a
/// scrollable [ListView] of result tiles.
///
/// If [itemBuilder] is provided it replaces the default tile renderer entirely.
class SpotlightResults extends StatefulWidget {
  /// Creates a [SpotlightResults] widget.
  const SpotlightResults({
    super.key,
    required this.items,
    required this.isLoading,
    required this.query,
    required this.selectedIndex,
    required this.onItemTap,
    this.itemBuilder,
  });

  /// The current list of matching items to display.
  final List<SpotlightItem> items;

  /// Whether an async search is in flight.
  final bool isLoading;

  /// The active search query string (used for highlight rendering).
  final String query;

  /// Index of the keyboard-selected item, or -1 when none is selected.
  final int selectedIndex;

  /// Called when the user taps a result tile.
  final void Function(SpotlightItem item) onItemTap;

  /// Optional custom builder for individual result tiles.
  final SpotlightItemBuilder? itemBuilder;

  @override
  State<SpotlightResults> createState() => _SpotlightResultsState();
}

class _SpotlightResultsState extends State<SpotlightResults> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(SpotlightResults oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Auto-scroll to keep selected item visible.
    if (widget.selectedIndex != oldWidget.selectedIndex &&
        widget.selectedIndex >= 0) {
      _scrollToSelected();
    }
  }

  void _scrollToSelected() {
    const itemHeight = 56.0;
    final offset = widget.selectedIndex * itemHeight;
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        offset.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spotlightTheme = Theme.of(context).extension<SpotlightTheme>();
    final maxHeight = spotlightTheme?.maxHeight ?? 360.0;

    if (widget.isLoading) {
      return SizedBox(
        height: 80,
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: spotlightTheme?.loadingIndicatorColor,
          ),
        ),
      );
    }

    if (widget.items.isEmpty && widget.query.isNotEmpty) {
      return SizedBox(
        height: 80,
        child: spotlightTheme?.emptyStateWidget ??
            Center(
              child: Text(
                'No results for "${widget.query}"',
                style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                ),
              ),
            ),
      );
    }

    if (widget.items.isEmpty) {
      return const SizedBox.shrink();
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: ListView.builder(
        controller: _scrollController,
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemCount: widget.items.length,
        itemBuilder: (context, index) {
          final item = widget.items[index];
          final isSelected = index == widget.selectedIndex;

          if (widget.itemBuilder != null) {
            return GestureDetector(
              onTap: () => widget.onItemTap(item),
              child:
                  widget.itemBuilder!(context, item, isSelected, widget.query),
            );
          }

          return _DefaultResultTile(
            item: item,
            isSelected: isSelected,
            query: widget.query,
            onTap: () => widget.onItemTap(item),
          );
        },
      ),
    );
  }
}

/// The default result tile used when no custom [SpotlightItemBuilder] is provided.
class _DefaultResultTile extends StatefulWidget {
  const _DefaultResultTile({
    required this.item,
    required this.isSelected,
    required this.query,
    required this.onTap,
  });

  final SpotlightItem item;
  final bool isSelected;
  final String query;
  final VoidCallback onTap;

  @override
  State<_DefaultResultTile> createState() => _DefaultResultTileState();
}

class _DefaultResultTileState extends State<_DefaultResultTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final spotlightTheme = Theme.of(context).extension<SpotlightTheme>();
    final colorScheme = Theme.of(context).colorScheme;

    Color? bgColor;
    if (widget.isSelected) {
      bgColor =
          spotlightTheme?.selectedItemColor ?? colorScheme.primaryContainer;
    } else if (_hovered) {
      bgColor = spotlightTheme?.itemHoverColor ?? Colors.white10;
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          color: bgColor ?? Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              if (widget.item.leading != null) ...[
                widget.item.leading!,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HighlightText(
                      text: widget.item.title,
                      query: widget.query,
                      baseStyle: spotlightTheme?.titleStyle,
                    ),
                    if (widget.item.subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          widget.item.subtitle!,
                          style: spotlightTheme?.subtitleStyle ??
                              TextStyle(
                                fontSize: 12,
                                color: colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
