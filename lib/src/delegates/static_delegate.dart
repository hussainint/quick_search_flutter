import '../model/spotlight_item.dart';
import 'search_delegate.dart';

/// A [SearchDelegate] that filters a fixed list of [SpotlightItem]s
/// synchronously using case-insensitive substring matching on [SpotlightItem.title].
///
/// This is the simplest delegate — ideal for small, already-loaded datasets.
///
/// ```dart
/// final delegate = StaticSearchDelegate(items: [
///   SpotlightItem(title: 'Home', onSelected: () {}),
///   SpotlightItem(title: 'Settings', onSelected: () {}),
/// ]);
/// ```
class StaticSearchDelegate extends SpotlightSearchDelegate {
  /// Creates a [StaticSearchDelegate] with the given [items].
  StaticSearchDelegate({required this.items});

  /// The full list of items to filter.
  final List<SpotlightItem> items;

  /// Filters [items] synchronously, returning only those whose [SpotlightItem.title]
  /// contains [query] (case-insensitive). Returns all items when [query] is empty.
  @override
  Future<List<SpotlightItem>> search(String query) {
    if (query.trim().isEmpty) {
      return Future.value(List.unmodifiable(items));
    }
    final lower = query.toLowerCase();
    final results = items
        .where((item) => item.title.toLowerCase().contains(lower))
        .toList(growable: false);
    return Future.value(results);
  }
}
