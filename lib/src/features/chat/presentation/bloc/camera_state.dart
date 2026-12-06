import 'package:camera/camera.dart';
import 'package:equatable/equatable.dart';

class CameraState extends Equatable {
  final List<CameraDescription> cameras;
  final CameraDescription? activeCamera;
  final CameraController? controller;
  final bool isRecording;
  final bool isAudioRecording;
  final FlashMode flashMode;
  final String? lastCapturedFilePath;

  const CameraState({
    this.cameras = const [],
    this.activeCamera,
    this.controller,
    this.isRecording = false,
    this.isAudioRecording = false,
    this.flashMode = FlashMode.off,
    this.lastCapturedFilePath,
  });

  CameraState copyWith({
    List<CameraDescription>? cameras,
    CameraDescription? activeCamera,
    CameraController? controller,
    bool? isRecording,
    bool? isAudioRecording,
    FlashMode? flashMode,
    String? lastCapturedFilePath,
  }) {
    return CameraState(
      cameras: cameras ?? this.cameras,
      activeCamera: activeCamera ?? this.activeCamera,
      controller: controller ?? this.controller,
      isRecording: isRecording ?? this.isRecording,
      isAudioRecording: isAudioRecording ?? this.isAudioRecording,
      flashMode: flashMode ?? this.flashMode,
      lastCapturedFilePath: lastCapturedFilePath ?? this.lastCapturedFilePath,
    );
  }

  @override
  List<Object?> get props => [
        cameras,
        activeCamera,
        controller,
        isRecording,
        isAudioRecording,
        flashMode,
        lastCapturedFilePath,
      ];
}
