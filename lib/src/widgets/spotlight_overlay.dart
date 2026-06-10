import 'package:flutter/material.dart';

import '../model/spotlight_item.dart';
import '../theme.dart';
import 'spotlight_input.dart';
import 'spotlight_results.dart';

/// The animated card that slides/fades into view over a modal barrier.
///
/// Manages:
/// - An animated entry/exit using [ScaleTransition] + [FadeTransition].
/// - A tap-outside-to-dismiss barrier.
/// - The [SpotlightInput] and [SpotlightResults] layout.
class SpotlightOverlay extends StatefulWidget {
  /// Creates a [SpotlightOverlay].
  const SpotlightOverlay({
    super.key,
    required this.onClose,
    required this.onQueryChanged,
    required this.items,
    required this.isLoading,
    required this.query,
    this.itemBuilder,
  });

  /// Called when the user dismisses the overlay (Escape or barrier tap).
  final VoidCallback onClose;

  /// Forwarded to [SpotlightInput.onQueryChanged].
  final QueryChangedCallback onQueryChanged;

  /// The current list of search results.
  final List<SpotlightItem> items;

  /// Whether an async search is in flight.
  final bool isLoading;

  /// The active query string.
  final String query;

  /// Optional custom item builder.
  final SpotlightItemBuilder? itemBuilder;

  @override
  State<SpotlightOverlay> createState() => _SpotlightOverlayState();
}

class _SpotlightOverlayState extends State<SpotlightOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  int _selectedIndex = -1;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ).drive(Tween<double>(begin: 0.92, end: 1.0));

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );

    _animController.forward();
  }


  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _dismissWithAnimation() async {
    await _animController.reverse();
    widget.onClose();
  }

  void _onNavigate(int direction) {
    if (widget.items.isEmpty) return;
    setState(() {
      _selectedIndex =
          (_selectedIndex + direction).clamp(0, widget.items.length - 1);
    });
  }

  void _onSubmit() {
    if (_selectedIndex >= 0 && _selectedIndex < widget.items.length) {
      widget.items[_selectedIndex].onSelected();
      _dismissWithAnimation();
    }
  }

  void _onItemTap(SpotlightItem item) {
    item.onSelected();
    _dismissWithAnimation();
  }

  @override
  void didUpdateWidget(SpotlightOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset selection when results change.
    if (oldWidget.items != widget.items) {
      setState(() => _selectedIndex = -1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final spotlightTheme = Theme.of(context).extension<SpotlightTheme>();
    final colorScheme = Theme.of(context).colorScheme;

    final overlayColor =
        spotlightTheme?.overlayColor ?? Colors.black.withValues(alpha: 0.54);
    final surfaceColor = spotlightTheme?.surfaceColor ?? colorScheme.surface;
    final elevation = spotlightTheme?.surfaceElevation ?? 12.0;
    final borderRadius =
        spotlightTheme?.borderRadius ?? BorderRadius.circular(12);
    final dividerColor = spotlightTheme?.dividerColor ?? Colors.white12;

    // Card width: fraction of screen width, clamped between 320 and 720 px.
    final screenWidth = MediaQuery.of(context).size.width;
    final widthFraction = spotlightTheme?.width ?? 0.45;
    final cardWidth = (screenWidth * widthFraction).clamp(320.0, 720.0);

    return Stack(
      children: [
        // ── Modal barrier ──────────────────────────────────────────────
        FadeTransition(
          opacity: _fadeAnimation,
          child: GestureDetector(
            onTap: _dismissWithAnimation,
            child: Container(color: overlayColor),
          ),
        ),

        // ── Search card ───────────────────────────────────────────────
        Center(
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Material(
                elevation: elevation,
                borderRadius: borderRadius,
                color: surfaceColor,
                child: ClipRRect(
                  borderRadius: borderRadius,
                  child: SizedBox(
                    width: cardWidth,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SpotlightInput(
                          onQueryChanged: (q) {
                            setState(() => _selectedIndex = -1);
                            widget.onQueryChanged(q);
                          },
                          onNavigate: _onNavigate,
                          onEscape: _dismissWithAnimation,
                          onSubmit: _onSubmit,
                        ),
                        Divider(height: 1, color: dividerColor),
                        SpotlightResults(
                          items: widget.items,
                          isLoading: widget.isLoading,
                          query: widget.query,
                          selectedIndex: _selectedIndex,
                          onItemTap: _onItemTap,
                          itemBuilder: widget.itemBuilder,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
