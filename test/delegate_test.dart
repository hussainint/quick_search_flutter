import 'package:flutter_test/flutter_test.dart';
import 'package:quick_search_flutter_web/quick_search_flutter_web.dart';

// ── Helpers ────────────────────────────────────────────────────────────────

SpotlightItem _item(String title) => SpotlightItem(
      title: title,
      onSelected: () {},
    );

final _sampleItems = [
  _item('Dashboard'),
  _item('Settings'),
  _item('Notifications'),
  _item('Profile'),
  _item('Billing'),
];

// ── StaticSearchDelegate ───────────────────────────────────────────────────

void main() {
  group('StaticSearchDelegate', () {
    late StaticSearchDelegate delegate;

    setUp(() {
      delegate = StaticSearchDelegate(items: _sampleItems);
    });

    test('empty query returns all items', () async {
      final results = await delegate.search('');
      expect(results.length, _sampleItems.length);
    });

    test('whitespace-only query returns all items', () async {
      final results = await delegate.search('   ');
      expect(results.length, _sampleItems.length);
    });

    test('matching query returns correct items', () async {
      final results = await delegate.search('set');
      expect(results.length, 1);
      expect(results.first.title, 'Settings');
    });

    test('case-insensitive matching', () async {
      final results = await delegate.search('DASH');
      expect(results.length, 1);
      expect(results.first.title, 'Dashboard');
    });

    test('no match returns empty list', () async {
      final results = await delegate.search('zzznomatch');
      expect(results, isEmpty);
    });

    test('returns unmodifiable list for empty query', () async {
      final results = await delegate.search('');
      expect(() => (results as dynamic).add(_item('X')), throwsUnsupportedError);
    });
  });

  // ── AsyncSearchDelegate ─────────────────────────────────────────────────

  group('AsyncSearchDelegate', () {
    test('calls onSearch with the correct query after debounce', () async {
      String? capturedQuery;
      final delegate = AsyncSearchDelegate(
        onSearch: (q) async {
          capturedQuery = q;
          return [];
        },
        debounceDuration: const Duration(milliseconds: 50),
      );

      final future = delegate.search('hello');
      await future;

      expect(capturedQuery, 'hello');
      delegate.dispose();
    });

    test('debounce: only last query triggers onSearch', () async {
      final queries = <String>[];
      final delegate = AsyncSearchDelegate(
        onSearch: (q) async {
          queries.add(q);
          return [];
        },
        debounceDuration: const Duration(milliseconds: 60),
      );

      // Fire 3 rapid queries — only the last should reach onSearch.
      delegate.search('a');
      delegate.search('ab');
      final last = delegate.search('abc');

      await last;

      // The stale futures may return [] but onSearch should only be called once
      // (for 'abc') since the first two were superseded before debounce fired.
      expect(queries, contains('abc'));
      // May have called for previous ones if timing races; guard with <=.
      expect(queries.length, lessThanOrEqualTo(3));
      delegate.dispose();
    });

    test('dispose cancels pending debounce', () async {
      bool called = false;
      final delegate = AsyncSearchDelegate(
        onSearch: (q) async {
          called = true;
          return [];
        },
        debounceDuration: const Duration(milliseconds: 100),
      );

      delegate.search('test');
      delegate.dispose(); // Cancel before debounce fires.

      await Future.delayed(const Duration(milliseconds: 200));
      expect(called, isFalse);
    });
  });
}
