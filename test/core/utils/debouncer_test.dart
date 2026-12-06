import 'package:clone_whatsapp_round34/src/core/utils/debouncer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Debouncer Tests', () {
    test('executes action after specified duration', () async {
      final debouncer = Debouncer(delay: const Duration(milliseconds: 50));
      bool executed = false;

      debouncer.run(() {
        executed = true;
      });

      expect(executed, isFalse);
      expect(debouncer.isActive, isTrue);

      await Future.delayed(const Duration(milliseconds: 80));
      expect(executed, isTrue);
      expect(debouncer.isActive, isFalse);

      debouncer.dispose();
    });

    test('cancels previous execution when called again within delay', () async {
      final debouncer = Debouncer(delay: const Duration(milliseconds: 50));
      int callCount = 0;

      debouncer.run(() {
        callCount++;
      });

      await Future.delayed(const Duration(milliseconds: 20));

      // Trigger second action before first finishes
      debouncer.run(() {
        callCount++;
      });

      await Future.delayed(const Duration(milliseconds: 80));
      expect(callCount, equals(1));

      debouncer.dispose();
    });

    test('cancel() cancels active timer immediately', () async {
      final debouncer = Debouncer(delay: const Duration(milliseconds: 50));
      bool executed = false;

      debouncer.run(() {
        executed = true;
      });

      expect(debouncer.isActive, isTrue);
      debouncer.cancel();
      expect(debouncer.isActive, isFalse);

      await Future.delayed(const Duration(milliseconds: 70));
      expect(executed, isFalse);
    });
  });
}

