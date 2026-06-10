import 'package:flutter/material.dart';

import '../controller.dart';
import '../delegates/search_delegate.dart';
import '../model/spotlight_item.dart';
import 'spotlight_overlay.dart';
import 'spotlight_results.dart';

/// The top-level widget that wires together [SpotlightController],
/// [SpotlightSearchDelegate], and the [SpotlightOverlay].
///
/// Place this widget **once** near the root of your widget tree, wrapping your
/// main content. It uses the Flutter [Overlay] system so the search card
/// floats above all other content.
///
/// ```dart
/// SpotlightSearch(
///   controller: _spotlightController,
///   delegate: StaticSearchDelegate(items: _myItems),
///   child: MyApp(),
/// )
/// ```
///
/// ### Keyboard shortcut
/// This widget does **not** register cmd+k itself. Wire it up like this:
/// ```dart
/// HardwareKeyboard.instance.addHandler((event) {
///   if (event is KeyDownEvent &&
///       event.logicalKey == LogicalKeyboardKey.keyK &&
///       HardwareKeyboard.instance.isMetaPressed) {
///     controller.toggle();
///     return true;
///   }
///   return false;
/// });
/// ```
class SpotlightSearch extends StatefulWidget {
  /// Creates a [SpotlightSearch].
  const SpotlightSearch({
    super.key,
    required this.controller,
    required this.delegate,
    required this.child,
    this.itemBuilder,
  });

  /// Controls when the overlay is shown or hidden.
  final SpotlightController controller;

  /// Provides search results for a given query string.
  final SpotlightSearchDelegate delegate;

  /// The widget subtree displayed behind the overlay.
  final Widget child;

  /// Optional custom builder for each result tile.
  ///
  /// Receives the [BuildContext], the [SpotlightItem], whether this tile is
  /// keyboard-selected, and the current query string for highlight rendering.
  final SpotlightItemBuilder? itemBuilder;

  @override
  State<SpotlightSearch> createState() => _SpotlightSearchState();
}

class _SpotlightSearchState extends State<SpotlightSearch> {
  OverlayEntry? _overlayEntry;
  List<SpotlightItem> _results = [];
  bool _isLoading = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(SpotlightSearch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _removeOverlay();
    super.dispose();
  }

  void _onControllerChanged() {
    if (widget.controller.isOpen) {
      _showOverlay();
    } else {
      _removeOverlay();
    }
  }

  void _showOverlay() {
    if (_overlayEntry != null) return;
    // Reset state before showing.
    _results = [];
    _isLoading = false;
    _query = '';

    _overlayEntry = OverlayEntry(builder: _buildOverlay);
    Overlay.of(context).insert(_overlayEntry!);
    // Trigger initial empty-query search to populate the list.
    _runSearch('');
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    widget.delegate.dispose();
  }

  Widget _buildOverlay(BuildContext context) {
    return SpotlightOverlay(
      onClose: widget.controller.close,
      onQueryChanged: _onQueryChanged,
      items: _results,
      isLoading: _isLoading,
      query: _query,
      itemBuilder: widget.itemBuilder,
    );
  }

  void _onQueryChanged(String query) {
    _query = query;
    _runSearch(query);
  }

  Future<void> _runSearch(String query) async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    _overlayEntry?.markNeedsBuild();

    try {
      final results = await widget.delegate.search(query);
      if (!mounted) return;
      _results = results;
      _isLoading = false;
      _overlayEntry?.markNeedsBuild();
    } catch (_) {
      if (!mounted) return;
      _results = [];
      _isLoading = false;
      _overlayEntry?.markNeedsBuild();
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
