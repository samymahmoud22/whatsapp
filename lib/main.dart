import 'package:clone_whatsapp_round34/src/core/di/service_locator.dart';
import 'package:flutter/material.dart';
import 'app.dart';
import 'src/core/config/backend_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await BackendConfig.initialize();
    await ServiceLocator.init(demoMode: BackendConfig.demoMode);
  } catch (_) {
    runApp(const MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: SelectableText(
                'إعداد Firebase غير مكتمل أو تعذر الاتصال.\n'
                'راجع ملف FIREBASE_SETUP.md ثم أعد تشغيل التطبيق.\n\n'
                'Firebase setup is incomplete or initialization failed.\n'
                'Follow FIREBASE_SETUP.md and restart the app.\n\n'
                'Local demo: flutter run --dart-define=DEMO_MODE=true',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    ));
    return;
  }
  runApp(const MyApp());
}
