import 'package:clone_whatsapp_round34/src/core/enums/app_enums.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/bloc/calls_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class IncomingCallPage extends StatefulWidget {
  final String? callerName;
  final bool isVideo;

  const IncomingCallPage({
    super.key,
    this.callerName,
    this.isVideo = false,
  });

  @override
  State<IncomingCallPage> createState() => _IncomingCallPageState();
}

class _IncomingCallPageState extends State<IncomingCallPage>
    with SingleTickerProviderStateMixin {
  static const MethodChannel _audioChannel =
      MethodChannel('com.clone_whatsapp.audio');
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    try {
      _audioChannel.invokeMethod('startRingback');
    } catch (_) {}
  }

  void _stopRing() {
    try {
      _audioChannel.invokeMethod('stopRingback');
    } catch (_) {}
  }

  void _decline() {
    _stopRing();
    final name = widget.callerName ?? 'Ahmed Ali';
    try {
      context.read<CallsCubit>().logCall(
            callerName: name,
            callType: widget.isVideo ? CallType.video : CallType.audio,
            direction: CallDirection.missed,
          );
    } catch (_) {}
    if (mounted) Navigator.of(context).pop();
  }

  void _accept() {
    _stopRing();
    final name = widget.callerName ?? 'Ahmed Ali';
    try {
      context.read<CallsCubit>().logCall(
            callerName: name,
            callType: widget.isVideo ? CallType.video : CallType.audio,
            direction: CallDirection.incoming,
          );
    } catch (_) {}
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(
      widget.isVideo ? RoutesName.videoCalls : RoutesName.voiceCalls,
      arguments: name,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _stopRing();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.callerName ?? 'Ahmed Ali';

    return Scaffold(
      backgroundColor: const Color(0xFF0B141A),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 28.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock, color: Colors.white60, size: 14),
                SizedBox(width: 6.w),
                Text(
                  'End-to-end encrypted',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: Colors.white60,
                  ),
                ),
              ],
            ),
            SizedBox(height: 36.h),
            CircleAvatar(
              radius: 58.r,
              backgroundColor: const Color(0xFF202C33),
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 42.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              name,
              style: AppTextStyles.headlineLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              widget.isVideo
                  ? 'WhatsApp video call'
                  : 'WhatsApp voice call',
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
            ),
            const Spacer(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 48.w, vertical: 44.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 32.r,
                        backgroundColor: AppColors.error,
                        child: IconButton(
                          icon: const Icon(Icons.call_end,
                              color: Colors.white, size: 30),
                          onPressed: _decline,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      const Text(
                        'Decline',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (_, child) => Transform.translate(
                          offset: Offset(0, -6 * _pulseController.value),
                          child: child,
                        ),
                        child: CircleAvatar(
                          radius: 32.r,
                          backgroundColor: AppColors.primary,
                          child: IconButton(
                            icon: Icon(
                              widget.isVideo ? Icons.videocam : Icons.call,
                              color: Colors.white,
                              size: 30,
                            ),
                            onPressed: _accept,
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      const Text(
                        'Accept',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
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
