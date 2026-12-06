import 'dart:async';
import 'package:camera/camera.dart';
import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/services/permission_service.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/bloc/calls_cubit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class VideoCallPage extends StatefulWidget {
  final String? callerName;

  const VideoCallPage({super.key, this.callerName});

  @override
  State<VideoCallPage> createState() => _VideoCallPageState();
}

class _VideoCallPageState extends State<VideoCallPage>
    with SingleTickerProviderStateMixin {
  static const MethodChannel _audioChannel =
      MethodChannel('com.clone_whatsapp.audio');

  int _seconds = 0;
  int _talkSeconds = 0;
  Timer? _timer;
  bool _isMuted = false;
  bool _isVideoOff = false;
  bool _isFrontCamera = true;
  bool _isInitializingCamera = false;

  List<CameraDescription> _cameras = const [];
  CameraController? _cameraController;
  late final AnimationController _pulseController;

  bool get _isConnected => _seconds >= 3;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _initCallAudioAndCamera();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _seconds++;
        if (_seconds == 3) {
          _stopRingback();
        }
        if (_seconds >= 3) {
          _talkSeconds++;
        }
      });
    });
  }

  Future<void> _initCallAudioAndCamera() async {
    try {
      await _audioChannel.invokeMethod('startRingback');
    } catch (_) {}

    if (kIsWeb) return;
    try {
      final perms = PermissionsService();
      await perms.requestCameraPermission();
      await perms.requestMicrophonePermission();

      final available = await availableCameras();
      if (!mounted || available.isEmpty) return;

      _cameras = available;
      final front = _cameras.where(
        (c) => c.lensDirection == CameraLensDirection.front,
      );
      final initialCam = front.isNotEmpty ? front.first : _cameras.first;
      _isFrontCamera = initialCam.lensDirection == CameraLensDirection.front;

      await _startCameraController(initialCam);
    } catch (_) {
      // Fallback cleanly to stylized local camera placeholder when hardware isn't present
    }
  }

  Future<void> _startCameraController(CameraDescription camera) async {
    if (_isInitializingCamera) return;
    _isInitializingCamera = true;
    try {
      final oldController = _cameraController;
      _cameraController = null;
      await oldController?.dispose();

      final controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
      });
    } catch (_) {
      // Safe fallback to card preview
    } finally {
      _isInitializingCamera = false;
    }
  }

  Future<void> _flipCamera() async {
    HapticFeedback.selectionClick();
    final nextFront = !_isFrontCamera;
    setState(() => _isFrontCamera = nextFront);

    if (_cameras.length < 2) return;
    final targetDirection =
        nextFront ? CameraLensDirection.front : CameraLensDirection.back;
    final matches =
        _cameras.where((c) => c.lensDirection == targetDirection).toList();
    if (matches.isNotEmpty) {
      await _startCameraController(matches.first);
    }
  }

  void _stopRingback() {
    try {
      _audioChannel.invokeMethod('stopRingback');
    } catch (_) {}
  }

  void _endCall() {
    _stopRingback();
    if (_isConnected) {
      try {
        context.read<CallsCubit>().updateLatestCallDuration(_formattedTalkTime);
      } catch (_) {}
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    _cameraController?.dispose();
    _stopRingback();
    super.dispose();
  }

  String get _formattedTalkTime {
    final m = (_talkSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_talkSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Widget _buildLocalVideoPreview() {
    if (_isVideoOff) {
      return const Center(
        child: Icon(Icons.videocam_off, color: Colors.white54),
      );
    }

    final controller = _cameraController;
    if (controller != null && controller.value.isInitialized) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: 100,
                height: 100 * controller.value.aspectRatio,
                child: CameraPreview(controller),
              ),
            ),
            Positioned(
              bottom: 6.h,
              left: 6.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  _isFrontCamera ? 'You • Front' : 'You • Rear',
                  style: const TextStyle(color: Colors.white, fontSize: 9),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        color: _isFrontCamera ? Colors.black54 : const Color(0xFF102A24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isFrontCamera ? Icons.camera_front : Icons.camera_rear,
                color: Colors.white54,
              ),
              SizedBox(height: 4.h),
              Text(
                _isFrontCamera ? 'Front' : 'Rear',
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.callerName ?? 'WhatsApp Contact';

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Remote Video Background / Avatar
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0D181E), Color(0xFF152932)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        return Container(
                          padding: EdgeInsets.all(10.r),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary.withValues(
                              alpha: _isConnected
                                  ? 0.08 + (_pulseController.value * 0.14)
                                  : 0.2,
                            ),
                          ),
                          child: child,
                        );
                      },
                      child: CircleAvatar(
                        radius: 60.r,
                        backgroundColor: const Color(0xFF202C33),
                        child: Icon(Icons.person,
                            size: 70.r, color: Colors.white54),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      !_isConnected ? S.of(context).calling : _formattedTalkTime,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: _isConnected ? AppColors.accent : Colors.white70,
                        fontWeight:
                            _isConnected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    if (_isMuted) ...[
                      SizedBox(height: 8.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 3.h),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: const Text(
                          'Microphone muted',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Floating Live Local Camera Preview
            Positioned(
              top: 70.h,
              right: 16.w,
              child: GestureDetector(
                onTap: _flipCamera,
                child: Container(
                  width: 108.w,
                  height: 152.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF202C33),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.white24, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: _buildLocalVideoPreview(),
                ),
              ),
            ),

            // Top Header
            Positioned(
              top: 12.h,
              left: 12.w,
              right: 12.w,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.keyboard_arrow_down,
                        color: Colors.white, size: 30),
                    onPressed: _endCall,
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(Icons.lock, color: Colors.white70, size: 14),
                      SizedBox(width: 4.w),
                      Text(
                        'End-to-end encrypted',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.person_add, color: Colors.white),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Invite link sent to add participant'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Bottom Floating Controls Bar
            Positioned(
              bottom: 24.h,
              left: 20.w,
              right: 20.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF202C33).withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(30.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Switch Camera
                    CircleAvatar(
                      radius: 24.r,
                      backgroundColor: Colors.white12,
                      child: IconButton(
                        icon: const Icon(Icons.flip_camera_ios,
                            color: Colors.white, size: 22),
                        onPressed: _flipCamera,
                      ),
                    ),

                    // Toggle Video
                    CircleAvatar(
                      radius: 24.r,
                      backgroundColor:
                          _isVideoOff ? Colors.white : Colors.white12,
                      child: IconButton(
                        icon: Icon(
                          _isVideoOff ? Icons.videocam_off : Icons.videocam,
                          color: _isVideoOff ? Colors.black : Colors.white,
                          size: 22,
                        ),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          setState(() => _isVideoOff = !_isVideoOff);
                        },
                      ),
                    ),

                    // Toggle Mute
                    CircleAvatar(
                      radius: 24.r,
                      backgroundColor: _isMuted ? Colors.white : Colors.white12,
                      child: IconButton(
                        icon: Icon(
                          _isMuted ? Icons.mic_off : Icons.mic,
                          color: _isMuted ? Colors.black : Colors.white,
                          size: 22,
                        ),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          setState(() => _isMuted = !_isMuted);
                        },
                      ),
                    ),

                    // End Call
                    CircleAvatar(
                      radius: 26.r,
                      backgroundColor: AppColors.error,
                      child: IconButton(
                        icon: const Icon(Icons.call_end,
                            color: Colors.white, size: 24),
                        onPressed: _endCall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
