import '../../../home/domain/repositories/message_mutations.dart';
import 'dart:async';
import 'package:clone_whatsapp_round34/src/core/error/failure.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/repositories/repositories.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/repositories/live_home_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class _MessagesChanged extends ChatEvent {
  final List<Map<String, dynamic>> messages;
  const _MessagesChanged(this.messages);
}

class _MessagesFailed extends ChatEvent {
  final String error;
  const _MessagesFailed(this.error);
}

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final String chatId;
  final HomeRepository homeRepository;
  StreamSubscription<List<Map<String, dynamic>>>? _subscription;
  int _messageSequence = 0;
  ChatLoadedState get _current => state as ChatLoadedState;

  ChatBloc({this.chatId = '1', required this.homeRepository})
      : super(ChatLoadedState(messages: const [], chatId: chatId)) {
    on<LoadMessagesEvent>(_onLoad);
    on<_MessagesChanged>((event, emit) {
      emit(_current.copyWith(messages: event.messages));
    });
    on<_MessagesFailed>(
        (event, emit) => emit(_current.copyWith(errorMessage: event.error)));
    on<SendMessageEvent>((event, emit) async {
      if (event.message.trim().isEmpty) return;
      await _send({'msg': event.message.trim()}, emit);
    }, transformer: (events, mapper) => events.asyncExpand(mapper));
    on<SendRecordingEvent>(
        (event, emit) => _send({
              'msg': '🎤 Voice message (${event.durationText ?? '0:03'})',
              'audioPath': event.filePath,
              if (event.waveform != null) 'waveform': event.waveform,
            }, emit),
        transformer: (events, mapper) => events.asyncExpand(mapper));
    on<TypingEvent>((event, emit) => emit(_current.copyWith(
        isTyping: event.currentText.isNotEmpty,
        currentText: event.currentText)));
    on<StartRecordingEvent>(
        (event, emit) => emit(_current.copyWith(isRecording: true)));
    on<StopRecordingEvent>(
        (event, emit) => emit(_current.copyWith(isRecording: false)));
    on<DeleteRecordingEvent>(
        (event, emit) => emit(_current.copyWith(isRecording: false)));
    on<CancelRecordingEvent>(
        (event, emit) => emit(_current.copyWith(isRecording: false)));
    on<SetReplyingMessageEvent>((event, emit) =>
        emit(_current.copyWith(replyingMessage: event.message)));
    on<CancelReplyEvent>(
        (event, emit) => emit(_current.copyWith(clearReplying: true)));
    on<DeleteMessageEvent>((event, emit) => _change(
        event.index,
        MessageMutation.delete,
        () => homeRepository.deleteMessage(chatId, event.index),
        (item) => null,
        emit));
    on<ToggleStarMessageEvent>((event, emit) => _change(
        event.index,
        MessageMutation.star,
        () => homeRepository.toggleStarMessage(chatId, event.index),
        (item) => {...item, 'isStarred': item['isStarred'] != true},
        emit));
    on<TogglePinMessageEvent>((event, emit) => _change(
        event.index,
        MessageMutation.pin,
        () => homeRepository.togglePinMessage(chatId, event.index),
        (item) => {...item, 'isPinned': item['isPinned'] != true},
        emit));
    on<ReactToMessageEvent>((event, emit) async {
      if (event.index < 0 || event.index >= _current.messages.length) return;
      final reaction =
          _current.messages[event.index]['reaction'] == event.reaction
              ? null
              : event.reaction;
      await _change(
          event.index,
          MessageMutation.react,
          () => homeRepository.reactToMessage(chatId, event.index, reaction),
          (item) => {...item, 'reaction': reaction},
          emit,
          reaction: reaction);
    });
    on<ClearChatEvent>((event, emit) async {
      final result = await homeRepository.clearMessages(chatId);
      if (emit.isDone) return;
      result.fold(
          (failure) => emit(_current.copyWith(errorMessage: failure.message)),
          (_) =>
              emit(_current.copyWith(messages: const [], clearReplying: true)));
    });
    add(LoadMessagesEvent(chatId));
  }

  Future<void> _onLoad(LoadMessagesEvent event, Emitter<ChatState> emit) async {
    // A bloc belongs to one conversation; never load one chat and send to another.
    if (event.chatId != chatId) return;
    await _subscription?.cancel();
    if (homeRepository is LiveHomeRepository) {
      _subscription =
          (homeRepository as LiveHomeRepository).watchMessages(chatId).listen(
        (messages) {
          if (!isClosed) add(_MessagesChanged(messages));
        },
        onError: (Object error) {
          if (!isClosed) add(_MessagesFailed(error.toString()));
        },
      );
    } else {
      final result = await homeRepository.getMessages(chatId);
      if (emit.isDone) return;
      result.fold(
          (failure) => emit(_current.copyWith(errorMessage: failure.message)),
          (messages) => emit(_current.copyWith(messages: messages)));
    }
  }

  Future<void> _send(Map<String, dynamic> body, Emitter<ChatState> emit) async {
    final before = _current;
    final now = DateTime.now();
    final message = <String, dynamic>{
      'id': '${now.microsecondsSinceEpoch}_${_messageSequence++}',
      ...body,
      'isMe': true,
      'time':
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      'createdAt': now.millisecondsSinceEpoch,
      'isStarred': false,
      'isPinned': false,
      'reaction': null,
      'replyTo': before.replyingMessage,
      'deliveryStatus': 'sent',
    };
    emit(_current.copyWith(errorMessage: null));
    final result = await homeRepository.addMessage(chatId, message);
    if (emit.isDone) return;
    result.fold(
        (failure) => emit(_current.copyWith(
              errorMessage: failure.message ?? 'Message could not be sent.',
              failedMessage:
                  body['audioPath'] == null ? body['msg'] as String : null,
              isRecording: false,
            )), (_) {
      final messages = _current.messages;
      emit(_current.copyWith(
        messages: messages.any((m) => m['id'] == message['id'])
            ? messages
            : [...messages, message],
        currentText: _current.currentText == before.currentText
            ? ''
            : _current.currentText,
        isTyping: _current.currentText != before.currentText &&
            _current.currentText.isNotEmpty,
        isRecording: false,
        clearReplying:
            identical(_current.replyingMessage, before.replyingMessage),
      ));
    });
  }

  Future<void> _change(
      int index,
      MessageMutation mutation,
      Future<Either<Failure, void>> Function() operation,
      Map<String, dynamic>? Function(Map<String, dynamic>) change,
      Emitter<ChatState> emit,
      {String? reaction}) async {
    if (index < 0 || index >= _current.messages.length) return;
    final original = _current.messages[index];
    final changed = change(original);
    final result = homeRepository is StableMessageRepository
        ? await (homeRepository as StableMessageRepository).mutateMessage(
            chatId, original['id'] as String, mutation,
            reaction: reaction)
        : await operation();
    if (emit.isDone) return;
    result.fold(
        (failure) => emit(_current.copyWith(errorMessage: failure.message)),
        (_) {
      final messages = List<Map<String, dynamic>>.from(_current.messages);
      final currentIndex =
          messages.indexWhere((m) => m['id'] == original['id']);
      if (currentIndex < 0) return;
      if (changed == null) {
        messages.removeAt(currentIndex);
      } else {
        messages[currentIndex] = {
          ...messages[currentIndex],
          for (final entry in changed.entries)
            if (entry.value != original[entry.key]) entry.key: entry.value,
        };
      }
      emit(_current.copyWith(messages: messages));
    });
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
