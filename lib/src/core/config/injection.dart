import 'package:clone_whatsapp_round34/src/core/di/service_locator.dart';

class DependencyInjection {
  static Future<void> init() async {
    await ServiceLocator.init();
  }
}
