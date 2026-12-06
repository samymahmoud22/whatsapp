import 'dart:async';
import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/services/permission_service.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/bloc/calls_cubit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class VoiceCallPage extends StatefulWidget {
  final String? callerName;

  const VoiceCallPage({super.key, this.callerName});

  @override
  State<VoiceCallPage> createState() => _VoiceCallPageState();
}

class _VoiceCallPageState extends State<VoiceCallPage>
    with SingleTickerProviderStateMixin {
  static const MethodChannel _audioChannel =
      MethodChannel('com.clone_whatsapp.audio');

  int _seconds = 0;
  int _talkSeconds = 0;
  Timer? _timer;
  bool _isMuted = false;
  bool _isSpeaker = false;
  bool _isSwitchingToVideo = false;
  late final AnimationController _pulseController;

  bool get _isConnected => _seconds >= 3;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _initCallAudio();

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

  Future<void> _initCallAudio() async {
    if (!kIsWeb) {
      try {
        await PermissionsService().requestMicrophonePermission();
      } catch (_) {}
    }
    try {
      await _audioChannel.invokeMethod('startRingback');
    } catch (_) {}
  }

  void _stopRingback() {
    try {
      _audioChannel.invokeMethod('stopRingback');
    } catch (_) {}
  }

  Future<void> _toggleSpeaker() async {
    HapticFeedback.selectionClick();
    final next = !_isSpeaker;
    setState(() => _isSpeaker = next);
    try {
      await _audioChannel.invokeMethod('setSpeakerphone', {'enabled': next});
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
    if (!_isSwitchingToVideo) {
      _stopRingback();
      try {
        _audioChannel.invokeMethod('setSpeakerphone', {'enabled': false});
      } catch (_) {}
    }
    super.dispose();
  }

  String get _formattedTalkTime {
    final m = (_talkSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_talkSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.callerName ?? 'WhatsApp Contact';

    return Scaffold(
      backgroundColor: const Color(0xFF101D24),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 16.h),
            // Header
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.keyboard_arrow_down,
                      color: Colors.white, size: 30),
                  onPressed: _endCall,
                ),
                const Spacer(),
                Row(
                  mainAxisSize: MainAxisSize.min,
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
                        content: Text('Invite link copied to add participant'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  },
                ),
              ],
            ),

            SizedBox(height: 36.h),

            // Caller Info
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.headlineLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              !_isConnected ? S.of(context).ringing : _formattedTalkTime,
              style: AppTextStyles.bodyMedium.copyWith(
                color: _isConnected ? AppColors.accent : Colors.white70,
                fontWeight: _isConnected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            if (_isMuted) ...[
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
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

            const Spacer(),

            // Avatar with subtle pulse animation
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                final scale = 1.0 + (_pulseController.value * 0.08);
                return Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(
                      alpha: _isConnected
                          ? 0.08 + (_pulseController.value * 0.12)
                          : 0.18,
                    ),
                  ),
                  child: Transform.scale(
                    scale: _isConnected ? 1.0 : scale,
                    child: child,
                  ),
                );
              },
              child: CircleAvatar(
                radius: 70.r,
                backgroundColor: const Color(0xFF202C33),
                child: Icon(Icons.person, size: 80.r, color: Colors.white54),
              ),
            ),

            const Spacer(),

            // Bottom Call Controls
            Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
              decoration: const BoxDecoration(
                color: Color(0xFF202C33),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Speaker
                  CircleAvatar(
                    radius: 26.r,
                    backgroundColor: _isSpeaker ? Colors.white : Colors.white12,
                    child: IconButton(
                      icon: Icon(
                        _isSpeaker ? Icons.volume_up : Icons.volume_down,
                        color: _isSpeaker ? Colors.black : Colors.white,
                      ),
                      onPressed: _toggleSpeaker,
                    ),
                  ),

                  // Video switch
                  CircleAvatar(
                    radius: 26.r,
                    backgroundColor: Colors.white12,
                    child: IconButton(
                      icon: const Icon(Icons.videocam, color: Colors.white),
                      onPressed: () {
                        _isSwitchingToVideo = true;
                        _stopRingback();
                        Navigator.of(context).pushReplacementNamed(
                          RoutesName.videoCalls,
                          arguments: name,
                        );
                      },
                    ),
                  ),

                  // Mute
                  CircleAvatar(
                    radius: 26.r,
                    backgroundColor: _isMuted ? Colors.white : Colors.white12,
                    child: IconButton(
                      icon: Icon(
                        _isMuted ? Icons.mic_off : Icons.mic,
                        color: _isMuted ? Colors.black : Colors.white,
                      ),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        setState(() => _isMuted = !_isMuted);
                      },
                    ),
                  ),

                  // End Call Button
                  CircleAvatar(
                    radius: 28.r,
                    backgroundColor: AppColors.error,
                    child: IconButton(
                      icon: const Icon(Icons.call_end, color: Colors.white),
                      onPressed: _endCall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
