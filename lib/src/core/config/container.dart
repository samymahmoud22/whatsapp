import 'package:clone_whatsapp_round34/src/core/di/service_locator.dart';

class GetItInit {
  static Future<void> setup() async {
    await ServiceLocator.init();
  }
}