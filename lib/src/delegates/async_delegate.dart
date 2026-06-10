import 'dart:async';

import '../model/spotlight_item.dart';
import 'search_delegate.dart';

/// Signature for the async search callback used by [AsyncSearchDelegate].
typedef AsyncSearchCallback = Future<List<SpotlightItem>> Function(String query);

/// A [SearchDelegate] that calls an async [onSearch] callback and debounces
/// rapid keystrokes to avoid hammering the data source.
///
/// The previous pending [Future] is discarded (via a "last-write-wins" guard)
/// whenever a new query arrives before the debounce fires. This is a
/// lightweight alternative to CancelableOperation that avoids external deps.
///
/// ```dart
/// final delegate = AsyncSearchDelegate(
///   onSearch: (query) async {
///     final results = await api.search(query);
///     return results.map((r) => SpotlightItem(
///       title: r.name,
///       onSelected: () => launchUrl(r.url),
///     )).toList();
///   },
///   debounceDuration: Duration(milliseconds: 300),
/// );
/// ```
class AsyncSearchDelegate extends SpotlightSearchDelegate {
  /// Creates an [AsyncSearchDelegate].
  ///
  /// [onSearch] is the async callback that performs the actual search.
  /// [debounceDuration] controls how long to wait after the last keystroke
  /// before calling [onSearch]. Defaults to 300 ms.
  AsyncSearchDelegate({
    required this.onSearch,
    this.debounceDuration = const Duration(milliseconds: 300),
  });

  /// The async callback that receives the query and returns matching items.
  final AsyncSearchCallback onSearch;

  /// How long to wait after the last query change before invoking [onSearch].
  final Duration debounceDuration;

  Timer? _debounce;

  /// Tracks the query string of the most recently initiated search so that
  /// stale results from older queries are discarded.
  String? _lastQuery;

  /// Debounces the query and calls [onSearch], discarding stale results.
  ///
  /// Returns a [Future] that resolves to the search results or an empty list
  /// if this call was superseded by a newer query.
  @override
  Future<List<SpotlightItem>> search(String query) {
    _debounce?.cancel();
    _lastQuery = query;

    final completer = Completer<List<SpotlightItem>>();

    _debounce = Timer(debounceDuration, () async {
      // Guard: if a newer query has been set, silently complete with [].
      if (_lastQuery != query) {
        if (!completer.isCompleted) completer.complete([]);
        return;
      }
      try {
        final results = await onSearch(query);
        if (!completer.isCompleted) {
          // Double-check: another query may have arrived while awaiting.
          if (_lastQuery == query) {
            completer.complete(results);
          } else {
            completer.complete([]);
          }
        }
      } catch (e, st) {
        if (!completer.isCompleted) completer.completeError(e, st);
      }
    });

    return completer.future;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _debounce = null;
  }
}
