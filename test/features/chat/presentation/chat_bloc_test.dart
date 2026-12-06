import 'package:clone_whatsapp_round34/src/core/error/failure.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_event.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_state.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/entities/entities.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/repositories/repositories.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

class MockHomeRepository implements HomeRepository {
  final Map<String, List<Map<String, dynamic>>> _messages = {
    '1': [
      {
        'id': '1',
        'msg': 'Hello!',
        'isMe': false,
        'time': '10:00 AM',
        'isStarred': false,
        'isPinned': false,
        'reaction': null,
        'replyTo': null,
      }
    ]
  };

  @override
  Future<Either<Failure, List<ChatSummaryEntity>>> getChats() async => const Right([]);
  @override
  Future<Either<Failure, List<ChatSummaryEntity>>> searchChats(String query) async => const Right([]);
  @override
  Future<Either<Failure, void>> pinChat(String chatId) async => const Right(null);
  @override
  Future<Either<Failure, void>> muteChat(String chatId) async => const Right(null);
  @override
  Future<Either<Failure, void>> archiveChat(String chatId) async => const Right(null);
  @override
  Future<Either<Failure, void>> toggleUnreadChat(String chatId) async => const Right(null);
  @override
  Future<Either<Failure, void>> deleteChat(String chatId) async => const Right(null);
  @override
  Future<Either<Failure, void>> markAsRead(String chatId) async => const Right(null);
  @override
  Future<Either<Failure, void>> updateLastMessage(String chatId, String message, String time) async => const Right(null);
  @override
  Future<Either<Failure, ChatSummaryEntity>> addChat(ChatSummaryEntity chat) async => Right(chat);
  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getMessages(String chatId) async =>
      Right(List.from(_messages[chatId] ?? []));
  @override
  Future<Either<Failure, void>> addMessage(String chatId, Map<String, dynamic> message) async {
    _messages.putIfAbsent(chatId, () => []).add(message);
    return const Right(null);
  }
  @override
  Future<Either<Failure, void>> deleteMessage(String chatId, int index) async {
    _messages[chatId]?.removeAt(index);
    return const Right(null);
  }
  @override
  Future<Either<Failure, void>> clearMessages(String chatId) async {
    _messages[chatId] = [];
    return const Right(null);
  }
  @override
  Future<Either<Failure, void>> toggleStarMessage(String chatId, int index) async => const Right(null);
  @override
  Future<Either<Failure, void>> togglePinMessage(String chatId, int index) async => const Right(null);
  @override
  Future<Either<Failure, void>> reactToMessage(String chatId, int index, String? reaction) async => const Right(null);
  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getStarredMessages() async => const Right([]);
}

void main() {
  late ChatBloc chatBloc;

  setUp(() {
    chatBloc = ChatBloc(chatId: '1', homeRepository: MockHomeRepository());
  });

  tearDown(() {
    chatBloc.close();
  });

  group('ChatBloc Tests', () {
    test('initial state contains loaded state', () async {
      await Future.delayed(const Duration(milliseconds: 20));
      expect(chatBloc.state, isA<ChatLoadedState>());
      final loaded = chatBloc.state as ChatLoadedState;
      expect(loaded.messages.isNotEmpty, isTrue);
      expect(loaded.isTyping, isFalse);
    });

    test('SendMessageEvent appends message to state and resets typing', () async {
      await Future.delayed(const Duration(milliseconds: 20));
      final initialCount =
          (chatBloc.state as ChatLoadedState).messages.length;

      chatBloc.add(const SendMessageEvent('Hello from test!'));
      await Future.delayed(const Duration(milliseconds: 30));

      final state = chatBloc.state as ChatLoadedState;
      expect(state.messages.length, equals(initialCount + 1));
      expect(state.messages.last['msg'], equals('Hello from test!'));
      expect(state.isTyping, isFalse);
    });

    test('TypingEvent updates isTyping state', () async {
      chatBloc.add(const TypingEvent('Typing something...'));
      await Future.delayed(const Duration(milliseconds: 20));

      var state = chatBloc.state as ChatLoadedState;
      expect(state.isTyping, isTrue);
      expect(state.currentText, equals('Typing something...'));

      chatBloc.add(const TypingEvent(''));
      await Future.delayed(const Duration(milliseconds: 20));

      state = chatBloc.state as ChatLoadedState;
      expect(state.isTyping, isFalse);
    });

    test('DeleteMessageEvent removes message at index', () async {
      await Future.delayed(const Duration(milliseconds: 20));
      final initialCount =
          (chatBloc.state as ChatLoadedState).messages.length;

      chatBloc.add(const DeleteMessageEvent(0));
      await Future.delayed(const Duration(milliseconds: 20));

      final state = chatBloc.state as ChatLoadedState;
      expect(state.messages.length, equals(initialCount - 1));
    });

    test('ToggleStarMessageEvent toggles isStarred field', () async {
      await Future.delayed(const Duration(milliseconds: 20));
      chatBloc.add(const ToggleStarMessageEvent(0));
      await Future.delayed(const Duration(milliseconds: 20));

      final state = chatBloc.state as ChatLoadedState;
      expect(state.messages[0]['isStarred'], isTrue);
    });

    test('SetReplyingMessageEvent sets replyingMessage in state', () async {
      await Future.delayed(const Duration(milliseconds: 20));
      final msg = {'msg': 'Replying test', 'isMe': false};
      chatBloc.add(SetReplyingMessageEvent(msg));
      await Future.delayed(const Duration(milliseconds: 20));

      final state = chatBloc.state as ChatLoadedState;
      expect(state.replyingMessage, equals(msg));
    });

    test('ReactToMessageEvent adds emoji reaction', () async {
      await Future.delayed(const Duration(milliseconds: 20));
      chatBloc.add(const ReactToMessageEvent(index: 0, reaction: '❤️'));
      await Future.delayed(const Duration(milliseconds: 20));

      final state = chatBloc.state as ChatLoadedState;
      expect(state.messages[0]['reaction'], equals('❤️'));
    });

    test('SendRecordingEvent stores audioPath, durationText and waveform',
        () async {
      await Future.delayed(const Duration(milliseconds: 20));
      chatBloc.add(const SendRecordingEvent(
        '/data/user/0/app/files/voice_notes/voice_123.m4a',
        durationText: '0:07',
        waveform: [10.0, 18.0, 24.0],
      ));
      await Future.delayed(const Duration(milliseconds: 20));

      final state = chatBloc.state as ChatLoadedState;
      final last = state.messages.last;
      expect(last['msg'], equals('🎤 Voice message (0:07)'));
      expect(
        last['audioPath'],
        equals('/data/user/0/app/files/voice_notes/voice_123.m4a'),
      );
      expect(last['waveform'], equals([10.0, 18.0, 24.0]));
    });
  });
}
