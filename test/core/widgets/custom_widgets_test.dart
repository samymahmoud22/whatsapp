import 'package:clone_whatsapp_round34/src/core/widgets/custom_elevated_button.dart';
import 'package:clone_whatsapp_round34/src/core/widgets/custom_text_field.dart';
import 'package:clone_whatsapp_round34/src/core/widgets/logo_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget createTestWidget(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (context, _) => MaterialApp(
        home: Scaffold(body: child),
      ),
    );
  }

  group('Custom Widgets Tests', () {
    testWidgets('CustomElevatedButton renders text and triggers callback',
        (tester) async {
      bool tapped = false;

      await tester.pumpWidget(createTestWidget(
        CustomElevatedButton(
          text: 'Agree and Continue',
          onPressed: () => tapped = true,
        ),
      ));

      expect(find.text('Agree and Continue'), findsOneWidget);
      await tester.tap(find.text('Agree and Continue'));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('CustomElevatedButton shows progress indicator when isLoading',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        CustomElevatedButton(
          text: 'Submit',
          isLoading: true,
          onPressed: () {},
        ),
      ));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Submit'), findsNothing);
    });

    testWidgets('CustomTextField renders hint and enters text',
        (tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(createTestWidget(
        CustomTextField(
          controller: controller,
          hintText: 'Enter phone number',
        ),
      ));

      expect(find.text('Enter phone number'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '01001234567');
      expect(controller.text, equals('01001234567'));
    });

    testWidgets('LogoHeader renders title and subtitle', (tester) async {
      await tester.pumpWidget(createTestWidget(
        const LogoHeader(
          title: 'Welcome to WhatsApp',
          subtitle: 'Read our terms and conditions',
        ),
      ));

      expect(find.text('Welcome to WhatsApp'), findsOneWidget);
      expect(find.text('Read our terms and conditions'), findsOneWidget);
    });
  });
}

