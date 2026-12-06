import 'package:clone_whatsapp_round34/src/core/utils/app_logger.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppLogger Tests', () {
    test('logs debug, info, warning and error without throwing', () {
      expect(() => AppLogger.debug('Debug test'), returnsNormally);
      expect(() => AppLogger.info('Info test'), returnsNormally);
      expect(() => AppLogger.warning('Warning test'), returnsNormally);
      expect(() => AppLogger.error('Error test'), returnsNormally);
    });
  });
}

