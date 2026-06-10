import '../model/spotlight_item.dart';

/// Abstract base class for all search delegates.
///
/// Implement this class to provide a custom data source. Two concrete
/// implementations are provided out of the box:
/// - [StaticSearchDelegate] — filters a fixed [List<SpotlightItem>] synchronously.
/// - [AsyncSearchDelegate] — calls an async callback with built-in debouncing.
///
/// Note: named [SpotlightSearchDelegate] (not `SearchDelegate`) to avoid collision
/// with [flutter/material.SearchDelegate].
abstract class SpotlightSearchDelegate {
  /// Called every time the user's query changes.
  ///
  /// Returns a [Future] resolving to the list of matching [SpotlightItem]s.
  /// Implementations may return immediately (synchronous delegates simply wrap
  /// in [Future.value]) or perform network I/O.
  Future<List<SpotlightItem>> search(String query);

  /// Called when the overlay closes so implementations can release resources
  /// such as timers or open HTTP connections.
  void dispose() {}
}
