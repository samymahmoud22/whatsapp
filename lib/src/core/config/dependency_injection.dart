import 'package:clone_whatsapp_round34/src/core/di/service_locator.dart';
import 'package:get_it/get_it.dart';

final GetIt getIt = sl;

class DependencyInjection {
  static Future<void> init() async {
    await ServiceLocator.init();
  }
}
