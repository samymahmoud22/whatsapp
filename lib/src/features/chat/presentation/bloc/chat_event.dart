import 'package:equatable/equatable.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class LoadMessagesEvent extends ChatEvent {
  final String chatId;
  const LoadMessagesEvent(this.chatId);

  @override
  List<Object?> get props => [chatId];
}

class SendMessageEvent extends ChatEvent {
  final String message;
  const SendMessageEvent(this.message);

  @override
  List<Object?> get props => [message];
}

class TypingEvent extends ChatEvent {
  final String currentText;
  const TypingEvent(this.currentText);

  @override
  List<Object?> get props => [currentText];
}

// Recording events
class StartRecordingEvent extends ChatEvent {}

class StopRecordingEvent extends ChatEvent {}

class CancelRecordingEvent extends ChatEvent {}

class SendRecordingEvent extends ChatEvent {
  final String filePath;
  final String? durationText;
  final List<double>? waveform;

  const SendRecordingEvent(
    this.filePath, {
    this.durationText,
    this.waveform,
  });

  @override
  List<Object?> get props => [filePath, durationText, waveform];
}

class DeleteRecordingEvent extends ChatEvent {}

class DeleteMessageEvent extends ChatEvent {
  final int index;
  const DeleteMessageEvent(this.index);

  @override
  List<Object?> get props => [index];
}

class ToggleStarMessageEvent extends ChatEvent {
  final int index;
  const ToggleStarMessageEvent(this.index);

  @override
  List<Object?> get props => [index];
}

class TogglePinMessageEvent extends ChatEvent {
  final int index;
  const TogglePinMessageEvent(this.index);

  @override
  List<Object?> get props => [index];
}

class SetReplyingMessageEvent extends ChatEvent {
  final Map<String, dynamic> message;
  const SetReplyingMessageEvent(this.message);

  @override
  List<Object?> get props => [message];
}

class CancelReplyEvent extends ChatEvent {
  const CancelReplyEvent();
}

class ReactToMessageEvent extends ChatEvent {
  final int index;
  final String reaction;
  const ReactToMessageEvent({required this.index, required this.reaction});

  @override
  List<Object?> get props => [index, reaction];
}

class ClearChatEvent extends ChatEvent {
  const ClearChatEvent();
}

// Attachment / UI events
class OpenCameraEvent extends ChatEvent {}

class OpenGalleryEvent extends ChatEvent {}

class OpenDocumentEvent extends ChatEvent {}

class OpenLocationEvent extends ChatEvent {}

class OpenEmojiPickerEvent extends ChatEvent {}
