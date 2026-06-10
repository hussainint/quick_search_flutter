import 'package:flutter_test/flutter_test.dart';
import 'package:quick_search_flutter_web/quick_search_flutter_web.dart';

void main() {
  group('SpotlightController', () {
    late SpotlightController controller;

    setUp(() {
      controller = SpotlightController();
    });

    tearDown(() {
      controller.dispose();
    });

    test('initial state is closed', () {
      expect(controller.isOpen, isFalse);
    });

    test('open() sets isOpen to true', () {
      controller.open();
      expect(controller.isOpen, isTrue);
    });

    test('close() sets isOpen to false', () {
      controller.open();
      controller.close();
      expect(controller.isOpen, isFalse);
    });

    test('toggle() opens when closed', () {
      controller.toggle();
      expect(controller.isOpen, isTrue);
    });

    test('toggle() closes when open', () {
      controller.open();
      controller.toggle();
      expect(controller.isOpen, isFalse);
    });

    test('calling open() twice does not double-notify', () {
      int notifyCount = 0;
      controller.addListener(() => notifyCount++);

      controller.open();
      controller.open(); // should be a no-op

      expect(notifyCount, 1);
    });

    test('calling close() twice does not double-notify', () {
      int notifyCount = 0;
      controller.open();
      controller.addListener(() => notifyCount++);

      controller.close();
      controller.close(); // should be a no-op

      expect(notifyCount, 1);
    });

    test('notifies listeners on open', () {
      bool notified = false;
      controller.addListener(() => notified = true);
      controller.open();
      expect(notified, isTrue);
    });

    test('notifies listeners on close', () {
      controller.open();
      bool notified = false;
      controller.addListener(() => notified = true);
      controller.close();
      expect(notified, isTrue);
    });
  });
}
