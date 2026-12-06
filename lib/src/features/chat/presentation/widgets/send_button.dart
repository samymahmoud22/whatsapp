import 'dart:async';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/chat_bloc.dart';
import '../bloc/chat_event.dart';
import '../bloc/chat_state.dart';

class SendButton extends StatefulWidget {
  final TextEditingController controller;
  const SendButton({super.key, required this.controller});

  @override
  State<SendButton> createState() => _SendButtonState();
}

class _SendButtonState extends State<SendButton> {
  bool _isLocallyRecording = false;
  String? _lastRecordedFakePath;

  void _startLocalRecording() {
    setState(() => _isLocallyRecording = true);
    context.read<ChatBloc>().add(StartRecordingEvent());
  }

  void _stopLocalRecording() {
    setState(() => _isLocallyRecording = false);
    context.read<ChatBloc>().add(StopRecordingEvent());
    _lastRecordedFakePath =
        '/tmp/voice_${DateTime.now().millisecondsSinceEpoch}.aac';
  }

  void _cancelLocalRecording() {
    setState(() => _isLocallyRecording = false);
    _lastRecordedFakePath = null;
    context.read<ChatBloc>().add(CancelRecordingEvent());
  }

  Future<void> _showAfterRecordOptions() async {
    if (_lastRecordedFakePath == null || !mounted) return;

    final chatBloc = context.read<ChatBloc>();
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.send, color: AppColors.primary),
                title: const Text('Send audio message'),
                onTap: () => Navigator.of(bottomSheetContext).pop('send'),
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: AppColors.error),
                title: const Text('Delete audio message'),
                onTap: () => Navigator.of(bottomSheetContext).pop('delete'),
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: const Text('Cancel'),
                onTap: () => Navigator.of(bottomSheetContext).pop('close'),
              ),
            ],
          ),
        );
      },
    );

    if (action == 'send' && _lastRecordedFakePath != null) {
      chatBloc.add(SendRecordingEvent(_lastRecordedFakePath!));
      _lastRecordedFakePath = null;
    } else if (action == 'delete') {
      chatBloc.add(DeleteRecordingEvent());
      _lastRecordedFakePath = null;
    }
  }

  void _sendText() {
    final text = widget.controller.text.trim();
    if (text.isEmpty) return;
    context.read<ChatBloc>().add(SendMessageEvent(text));
    widget.controller.clear();
    context.read<ChatBloc>().add(const TypingEvent(""));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        bool isTyping = false;
        bool isRecording = false;
        if (state is ChatLoadedState) {
          isTyping = state.currentText.isNotEmpty;
          isRecording = state.isRecording;
        }

        final showAsRecording = isRecording || _isLocallyRecording;

        return GestureDetector(
          onTap: () async {
            if (isTyping) {
              _sendText();
            } else {
              _startLocalRecording();
              await Future.delayed(const Duration(seconds: 2));
              if (mounted && _isLocallyRecording) {
                _stopLocalRecording();
                await _showAfterRecordOptions();
              }
            }
          },
          onLongPress: _startLocalRecording,
          onLongPressUp: () async {
            if (_isLocallyRecording) {
              _stopLocalRecording();
              await _showAfterRecordOptions();
            }
          },
          onVerticalDragEnd: (details) {
            if (details.primaryVelocity != null &&
                details.primaryVelocity! < 0) {
              if (_isLocallyRecording) {
                _cancelLocalRecording();
              }
            }
          },
          child: CircleAvatar(
            radius: 24,
            backgroundColor:
                showAsRecording ? AppColors.error : AppColors.primary,
            child: Icon(
              isTyping ? Icons.send : (showAsRecording ? Icons.stop : Icons.mic),
              color: Colors.white,
              size: 22,
            ),
          ),
        );
      },
    );
  }
}
