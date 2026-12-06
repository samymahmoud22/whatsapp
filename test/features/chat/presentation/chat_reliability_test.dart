import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:dartz/dartz.dart';
import 'package:clone_whatsapp_round34/src/core/error/failure.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_event.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_state.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/repositories/live_home_repository.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/entities/entities.dart';
import 'chat_bloc_test.dart' show MockHomeRepository;

class FailingRepository extends MockHomeRepository {
  @override
  Future<Either<Failure, void>> addMessage(
          String chatId, Map<String, dynamic> message) async =>
      Left(ServerFailure('offline'));
  @override
  Future<Either<Failure, void>> deleteMessage(String chatId, int index) async =>
      Left(ServerFailure('denied'));
}

class StreamingRepository extends MockHomeRepository
    implements LiveHomeRepository {
  final messages = StreamController<List<Map<String, dynamic>>>();
  @override
  Stream<List<ChatSummaryEntity>> watchChats() => const Stream.empty();
  @override
  Stream<List<Map<String, dynamic>>> watchMessages(String chatId) =>
      messages.stream;
}

void main() {
  test(
      'failed send preserves the text for retry and never appends a successful message',
      () async {
    final bloc = ChatBloc(homeRepository: FailingRepository());
    await bloc.stream
        .firstWhere((s) => (s as ChatLoadedState).messages.isNotEmpty);
    final failed = bloc.stream
        .firstWhere((s) => (s as ChatLoadedState).errorMessage != null);
    bloc.add(const SendMessageEvent('Keep this draft'));
    final state = await failed as ChatLoadedState;
    expect(state.failedMessage, 'Keep this draft');
    expect(state.messages.length, 1);
    await bloc.close();
  });
  test('failed deletion retains the message', () async {
    final bloc = ChatBloc(homeRepository: FailingRepository());
    await bloc.stream
        .firstWhere((s) => (s as ChatLoadedState).messages.isNotEmpty);
    final failed = bloc.stream
        .firstWhere((s) => (s as ChatLoadedState).errorMessage != null);
    bloc.add(const DeleteMessageEvent(0));
    expect((await failed as ChatLoadedState).messages.length, 1);
    await bloc.close();
  });
  test(
      'incoming snapshots preserve a draft and closing cancels the subscription',
      () async {
    final repository = StreamingRepository();
    final bloc = ChatBloc(homeRepository: repository);
    final typed = bloc.stream
        .firstWhere((s) => (s as ChatLoadedState).currentText == 'draft');
    bloc.add(const TypingEvent('draft'));
    await typed;
    final received = bloc.stream
        .firstWhere((s) => (s as ChatLoadedState).messages.isNotEmpty);
    repository.messages.add([
      {'id': 'remote', 'msg': 'Hello', 'isMe': false}
    ]);
    expect((await received as ChatLoadedState).currentText, 'draft');
    await bloc.close();
    expect(repository.messages.hasListener, isFalse);
    await repository.messages.close();
  });
}
