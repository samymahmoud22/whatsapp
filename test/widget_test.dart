import 'package:clone_whatsapp_round34/app.dart';
import 'package:clone_whatsapp_round34/src/core/di/service_locator.dart';
import 'package:clone_whatsapp_round34/src/features/welcome/presentation/pages/welcome_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    if (!sl.isRegistered<SharedPreferences>()) {
      await ServiceLocator.init(demoMode: true);
    }
  });

  testWidgets('MyApp boots and shows WelcomePage by default when not logged in',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(WelcomePage), findsOneWidget);
  });
}
