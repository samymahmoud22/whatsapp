import 'package:equatable/equatable.dart';

abstract class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object?> get props => [];
}

class ChatLoadedState extends ChatState {
  final List<Map<String, dynamic>> messages;
  final bool isTyping;
  final String currentText;
  final bool isRecording;
  final String? recordingPath;
  final Map<String, dynamic>? replyingMessage;
  final String? chatId;
  final String? errorMessage;
  final String? failedMessage;

  const ChatLoadedState({
    required this.messages,
    this.isTyping = false,
    this.currentText = "",
    this.isRecording = false,
    this.recordingPath,
    this.replyingMessage,
    this.chatId,
    this.errorMessage,
    this.failedMessage,
  });

  ChatLoadedState copyWith({
    List<Map<String, dynamic>>? messages,
    bool? isTyping,
    String? currentText,
    bool? isRecording,
    String? recordingPath,
    Map<String, dynamic>? replyingMessage,
    bool clearReplying = false,
    String? chatId,
    String? errorMessage,
    String? failedMessage,
  }) {
    return ChatLoadedState(
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
      currentText: currentText ?? this.currentText,
      isRecording: isRecording ?? this.isRecording,
      recordingPath: recordingPath ?? this.recordingPath,
      replyingMessage:
          clearReplying ? null : (replyingMessage ?? this.replyingMessage),
      chatId: chatId ?? this.chatId,
      errorMessage: errorMessage,
      failedMessage: failedMessage,
    );
  }

  @override
  List<Object?> get props => [
        messages,
        isTyping,
        currentText,
        isRecording,
        recordingPath,
        replyingMessage,
        chatId,
        errorMessage,
        failedMessage,
      ];
}
