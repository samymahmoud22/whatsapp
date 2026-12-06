import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/pages/incoming_call_page.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/pages/video_call_page.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/pages/voice_call_page.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_state.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/widgets/chat_input_field.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/widgets/chat_massages_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'chat_bloc_test.dart';

void main() {
  const audioChannel = MethodChannel('com.clone_whatsapp.audio');
  const permChannel = MethodChannel('flutter.baseflow.com/permissions/methods');

  Widget wrapWithApp(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(411.4, 914.3),
      minTextAdapt: true,
      builder: (_, __) => MaterialApp(
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        locale: const Locale('en'),
        home: child,
      ),
    );
  }

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permChannel, (call) async {
      if (call.method == 'requestPermissions') {
        final perms = call.arguments as List<dynamic>? ?? [];
        return {for (final p in perms) p as int: 1}; // granted
      }
      if (call.method == 'checkPermissionStatus') {
        return 1; // granted
      }
      return null;
    });

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(audioChannel, (call) async {
      switch (call.method) {
        case 'startRecording':
          return '/tmp/voice_test.m4a';
        case 'getAmplitude':
          return 6500;
        case 'pauseRecording':
        case 'resumeRecording':
        case 'cancelRecording':
        case 'stopAudio':
        case 'startRingback':
        case 'stopRingback':
        case 'setSpeakerphone':
          return true;
        case 'stopRecording':
          return {
            'path': '/tmp/voice_test.m4a',
            'exists': true,
            'size': 2048,
          };
        case 'playAudioFile':
          return {'started': true, 'isRealFile': true, 'durationMs': 3000};
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(audioChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permChannel, null);
  });

  group('Chat & Calls Widget Verification', () {
    testWidgets(
      'Long-pressing message shows all options without bottom overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final chatBloc = ChatBloc(
          chatId: '1',
          homeRepository: MockHomeRepository(),
        );
        addTearDown(chatBloc.close);

        await tester.pumpWidget(
          wrapWithApp(
            BlocProvider.value(
              value: chatBloc,
              child: const Scaffold(
                body: ChatMessagesList(contactName: 'Ahmed Ali'),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.text('Hello!'), findsOneWidget);

        await tester.longPress(find.text('Hello!'));
        await tester.pumpAndSettle();

        expect(find.text('Reply'), findsOneWidget);
        expect(find.text('Copy'), findsOneWidget);
        expect(find.text('Star'), findsOneWidget);
        expect(find.text('Pin'), findsOneWidget);
        expect(find.text('Forward'), findsOneWidget);
        expect(find.text('Info'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ChatInputField records voice note, cancels cleanly, and sends real path',
      (tester) async {
        final chatBloc = ChatBloc(
          chatId: '1',
          homeRepository: MockHomeRepository(),
        );
        addTearDown(chatBloc.close);
        final controller = TextEditingController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          wrapWithApp(
            BlocProvider.value(
              value: chatBloc,
              child: Scaffold(
                body: Align(
                  alignment: Alignment.bottomCenter,
                  child: ChatInputField(controller: controller),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        // 1. Tap mic -> enters recording mode, then cancel
        expect(find.byIcon(Icons.mic), findsOneWidget);
        await tester.tap(find.byIcon(Icons.mic));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byIcon(Icons.delete_outline), findsOneWidget);
        expect(find.byIcon(Icons.send), findsOneWidget);

        await tester.tap(find.byIcon(Icons.delete_outline));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.byIcon(Icons.delete_outline), findsNothing);
        expect(find.byIcon(Icons.mic), findsOneWidget);

        // 2. Tap mic -> record for >500ms -> tap send -> saves audioPath
        await tester.tap(find.byIcon(Icons.mic));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        await tester.tap(find.byIcon(Icons.send));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        final state = chatBloc.state as ChatLoadedState;
        expect(state.messages.last['audioPath'], equals('/tmp/voice_test.m4a'));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'VoiceCallPage, VideoCallPage, and IncomingCallPage render cleanly',
      (tester) async {
        await tester.pumpWidget(
          wrapWithApp(const VoiceCallPage(callerName: 'Ahmed Ali')),
        );
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('Ahmed Ali'), findsOneWidget);
        expect(find.byIcon(Icons.call_end), findsOneWidget);

        await tester.pumpWidget(
          wrapWithApp(const VideoCallPage(callerName: 'Sarah Connor')),
        );
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('Sarah Connor'), findsOneWidget);
        expect(find.byIcon(Icons.flip_camera_ios), findsOneWidget);

        await tester.pumpWidget(
          wrapWithApp(
            const IncomingCallPage(callerName: 'Mariam Khaled', isVideo: true),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('Mariam Khaled'), findsOneWidget);
        expect(find.text('WhatsApp video call'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
