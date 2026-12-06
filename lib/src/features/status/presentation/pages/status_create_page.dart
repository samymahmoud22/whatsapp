import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/status/presentation/bloc/status_cubit.dart';
import 'package:flutter/material.dart';
import '../bloc/status_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StatusCreatePage extends StatefulWidget {
  const StatusCreatePage({super.key});

  @override
  State<StatusCreatePage> createState() => _StatusCreatePageState();
}

class _StatusCreatePageState extends State<StatusCreatePage> {
  final TextEditingController _textController = TextEditingController();
  final List<Color> _palette = const [
    Color(0xFF00A884), // WhatsApp Green
    Color(0xFF7B1FA2), // Purple
    Color(0xFFE91E63), // Pink
    Color(0xFFD32F2F), // Red
    Color(0xFF1976D2), // Blue
    Color(0xFFF57C00), // Orange
    Color(0xFF455A64), // Blue Grey
  ];

  int _colorIndex = 0;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _cycleColor() {
    setState(() {
      _colorIndex = (_colorIndex + 1) % _palette.length;
    });
  }

  bool _saving = false;

  Future<void> _send() async {
    if (_saving) return;
    final text = _textController.text.trim();
    if (text.isNotEmpty) {
      setState(() => _saving = true);
      await context.read<StatusCubit>().addTextStatus(
            text,
            _palette[_colorIndex].toARGB32(),
          );
      if (!mounted) return;
      setState(() => _saving = false);
      final state = context.read<StatusCubit>().state;
      if (state.status == StatusLoadingStatus.failure) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.errorMessage ?? S.of(context).error_unknown)));
        return;
      }
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentColor = _palette[_colorIndex];

    return Scaffold(
      backgroundColor: currentColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Top Controls
            Positioned(
              top: 8.h,
              left: 12.w,
              right: 12.w,
              child: Row(
                children: [
                  IconButton(
                    icon:
                        const Icon(Icons.close, color: Colors.white, size: 28),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.color_lens_outlined,
                        color: Colors.white, size: 28),
                    onPressed: _cycleColor,
                  ),
                  IconButton(
                    icon:
                        const Icon(Icons.title, color: Colors.white, size: 28),
                    onPressed: _cycleColor,
                  ),
                ],
              ),
            ),

            // Center Text Input
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.w),
                child: TextField(
                  controller: _textController,
                  textAlign: TextAlign.center,
                  maxLines: null,
                  maxLength: 700,
                  autofocus: true,
                  style: AppTextStyles.headlineLarge.copyWith(
                    color: Colors.white,
                    fontSize: 28.sp,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    hintText: S.of(context).type_status_hint,
                    hintStyle: AppTextStyles.headlineLarge.copyWith(
                      color: Colors.white54,
                      fontSize: 28.sp,
                    ),
                    border: InputBorder.none,
                    filled: false,
                  ),
                ),
              ),
            ),

            // Bottom Send FAB
            Positioned(
              bottom: 24.h,
              right: 24.w,
              child: FloatingActionButton(
                heroTag: 'fab_status_create_send',
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                onPressed: _send,
                child: const Icon(Icons.send),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
