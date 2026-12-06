import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camera/camera.dart';
import 'package:clone_whatsapp_round34/src/core/services/permission_service.dart';
import 'package:clone_whatsapp_round34/src/features/chat/domain/repositories/camera_repository.dart';
import 'camera_event.dart';
import 'camera_state.dart';

class CameraBloc extends Bloc<CameraEvent, CameraState> {
  final CameraRepository cameraRepository;
  final PermissionsService permissionsService;

  CameraBloc({
    required this.cameraRepository,
    required this.permissionsService,
  }) : super(const CameraState()) {
    on<InitCamerasEvent>(_onInit);
    on<SwitchCameraEvent>(_onSwitch);
    on<ToggleFlashEvent>(_onToggleFlash);
    on<TakePhotoEvent>(_onTakePhoto);
    on<StartVideoEvent>(_onStartVideo);
    on<StopVideoEvent>(_onStopVideo);
  }

  Future<void> _onInit(
      InitCamerasEvent event, Emitter<CameraState> emit) async {
    try {
      final granted = await permissionsService.requestAll();
      if (!granted) return;

      final cameras = await cameraRepository.getAvailableCameras();
      if (cameras.isEmpty) return;

      final controller = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: true,
      );
      await cameraRepository.initialize(controller);

      emit(state.copyWith(
        cameras: cameras,
        activeCamera: cameras.first,
        controller: controller,
      ));
    } catch (_) {
      // Graceful fallback if camera hardware is not available
    }
  }

  Future<void> _onSwitch(
      SwitchCameraEvent event, Emitter<CameraState> emit) async {
    final current = state.activeCamera;
    if (current == null || state.cameras.isEmpty) return;
    final others = state.cameras.where((c) => c.name != current.name).toList();
    if (others.isEmpty) return;

    try {
      final newCam = others.first;
      await state.controller?.dispose();
      final controller = CameraController(
        newCam,
        ResolutionPreset.high,
        enableAudio: true,
      );
      await cameraRepository.initialize(controller);

      emit(state.copyWith(
        activeCamera: newCam,
        controller: controller,
      ));
    } catch (_) {}
  }

  Future<void> _onToggleFlash(
      ToggleFlashEvent event, Emitter<CameraState> emit) async {
    final controller = state.controller;
    if (controller == null || !controller.value.isInitialized) return;

    final current = controller.value.flashMode;
    final next = current == FlashMode.off ? FlashMode.always : FlashMode.off;
    try {
      await controller.setFlashMode(next);
      emit(state.copyWith(flashMode: next));
    } catch (_) {}
  }

  Future<void> _onTakePhoto(
      TakePhotoEvent event, Emitter<CameraState> emit) async {
    final controller = state.controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      final file = await cameraRepository.takePhoto(controller);
      emit(state.copyWith(lastCapturedFilePath: file.path));
    } catch (_) {}
  }

  Future<void> _onStartVideo(
      StartVideoEvent event, Emitter<CameraState> emit) async {
    final controller = state.controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      await cameraRepository.startVideoRecording(controller);
      emit(state.copyWith(isRecording: true));
    } catch (_) {}
  }

  Future<void> _onStopVideo(
      StopVideoEvent event, Emitter<CameraState> emit) async {
    final controller = state.controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      final file = await cameraRepository.stopVideoRecording(controller);
      emit(state.copyWith(
        isRecording: false,
        lastCapturedFilePath: file.path,
      ));
    } catch (_) {}
  }

  @override
  Future<void> close() async {
    await state.controller?.dispose();
    return super.close();
  }
}
