import 'dart:io';
import 'package:camera/camera.dart';
import 'package:clone_whatsapp_round34/src/core/di/service_locator.dart';
import 'package:clone_whatsapp_round34/src/core/services/permission_service.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/chat/domain/repositories/camera_repository.dart';
import 'package:clone_whatsapp_round34/src/features/chat/domain/repositories/camera_repository_impl.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/camera_bloc.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/camera_event.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/camera_state.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/repositories/repositories.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/bloc/home_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/status/presentation/bloc/status_cubit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  late final CameraBloc bloc;
  final TextEditingController _captionController = TextEditingController();
  final FocusNode _captionFocusNode = FocusNode();
  String? _previewMediaPath;
  bool _postToStatus = true;
  String? _selectedChatId;
  String? _selectedChatName;
  int _rotationQuarterTurns = 0;

  @override
  void initState() {
    super.initState();
    final CameraRepository repo = CameraRepositoryImpl();
    final perms = PermissionsService();
    bloc = CameraBloc(cameraRepository: repo, permissionsService: perms);
    bloc.add(InitCamerasEvent());
  }

  @override
  void dispose() {
    _captionController.dispose();
    _captionFocusNode.dispose();
    bloc.close();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null && mounted) {
        setState(() => _previewMediaPath = picked.path);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _previewMediaPath =
              'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&q=80';
        });
      }
    }
  }

  Future<void> _captureOrSimulate(CameraState state) async {
    if (state.controller != null && state.controller!.value.isInitialized) {
      bloc.add(TakePhotoEvent());
      return;
    }
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.camera);
      if (picked != null && mounted) {
        setState(() => _previewMediaPath = picked.path);
        return;
      }
    } catch (_) {}
    if (mounted) {
      setState(() {
        _previewMediaPath =
            'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&q=80';
      });
    }
  }

  void _showRecipientPicker(BuildContext context) {
    final chats = context.read<HomeCubit>().state.chats;
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Text(
                'Send to...',
                style: AppTextStyles.titleMedium
                    .copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.primary,
                child: Icon(Icons.donut_large, color: Colors.white),
              ),
              title: const Text('My Status'),
              trailing: _postToStatus && _selectedChatId == null
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () {
                setState(() {
                  _postToStatus = true;
                  _selectedChatId = null;
                  _selectedChatName = null;
                });
                Navigator.of(sheetCtx).pop();
              },
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: chats.length,
                itemBuilder: (_, idx) {
                  final chat = chats[idx];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          AppColors.primary.withValues(alpha: 0.15),
                      child: Text(
                        chat.name.isNotEmpty ? chat.name[0] : '?',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(chat.name),
                    trailing: _selectedChatId == chat.id
                        ? const Icon(Icons.check, color: AppColors.primary)
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedChatId = chat.id;
                        _selectedChatName = chat.name;
                        _postToStatus = false;
                      });
                      Navigator.of(sheetCtx).pop();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendMedia() async {
    final path = _previewMediaPath;
    if (path == null) return;
    final caption = _captionController.text.trim();

    if (_postToStatus || _selectedChatId == null) {
      await context.read<StatusCubit>().addMediaStatus(path, caption);
    }

    if (_selectedChatId != null) {
      final now = DateTime.now();
      final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
      final min = now.minute.toString().padLeft(2, '0');
      final ampm = now.hour >= 12 ? 'PM' : 'AM';
      final msgText = '📷 Image: $path';
      await sl<HomeRepository>().addMessage(_selectedChatId!, {
        'id': now.millisecondsSinceEpoch.toString(),
        'msg': msgText,
        'isMe': true,
        'time': '$hour:$min $ampm',
        'isStarred': false,
        'isPinned': false,
        'reaction': null,
      });
      if (caption.isNotEmpty) {
        await sl<HomeRepository>().addMessage(_selectedChatId!, {
          'id': '${now.millisecondsSinceEpoch + 1}',
          'msg': caption,
          'isMe': true,
          'time': '$hour:$min $ampm',
          'isStarred': false,
          'isPinned': false,
          'reaction': null,
        });
      }
      if (mounted) {
        await context.read<HomeCubit>().fetchChats();
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _selectedChatName != null
                ? 'Sent photo to $_selectedChatName'
                : 'Added to My Status',
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  Widget _buildMediaPreview(String path) {
    Widget img = const SizedBox.shrink();
    bool isLocal = false;
    try {
      if (!kIsWeb && File(path).existsSync()) {
        img = Image.file(
          File(path),
          fit: BoxFit.contain,
          width: double.infinity,
          height: double.infinity,
        );
        isLocal = true;
      }
    } catch (_) {}

    if (!isLocal) {
      img = Image.network(
        path.startsWith('http')
            ? path
            : 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&q=80',
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(Icons.photo, color: Colors.white54, size: 96),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: InteractiveViewer(
                child: RotatedBox(
                  quarterTurns: _rotationQuarterTurns,
                  child: img,
                ),
              ),
            ),
            Positioned(
              top: 8.h,
              left: 8.w,
              right: 8.w,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 28),
                    onPressed: () {
                      setState(() {
                        _previewMediaPath = null;
                        _rotationQuarterTurns = 0;
                        _captionController.clear();
                      });
                    },
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.crop_rotate, color: Colors.white),
                    tooltip: 'Rotate',
                    onPressed: () {
                      setState(() {
                        _rotationQuarterTurns = (_rotationQuarterTurns + 1) % 4;
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.emoji_emotions_outlined,
                        color: Colors.white),
                    tooltip: 'Add emoji to caption',
                    onPressed: () {
                      _captionController.text =
                          '${_captionController.text} ✨'.trimLeft();
                      _captionFocusNode.requestFocus();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.title, color: Colors.white),
                    tooltip: 'Add caption',
                    onPressed: () => _captionFocusNode.requestFocus(),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 12.h,
              left: 12.w,
              right: 12.w,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _captionController,
                    focusNode: _captionFocusNode,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.black54,
                      hintText: 'Add a caption...',
                      hintStyle: const TextStyle(color: Colors.white60),
                      prefixIcon: const Icon(Icons.add_photo_alternate,
                          color: Colors.white70),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => _showRecipientPicker(context),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 14.w, vertical: 8.h),
                          decoration: BoxDecoration(
                            color: Colors.white12,
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _selectedChatName != null
                                    ? Icons.person
                                    : Icons.donut_large,
                                color: AppColors.primary,
                                size: 18,
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                _selectedChatName ?? 'My Status',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              const Icon(Icons.arrow_drop_down,
                                  color: Colors.white70),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      FloatingActionButton(
                        heroTag: 'fab_camera_send_media',
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        onPressed: _sendMedia,
                        child: const Icon(Icons.send),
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

  @override
  Widget build(BuildContext context) {
    if (_previewMediaPath != null) {
      return _buildMediaPreview(_previewMediaPath!);
    }

    return BlocProvider.value(
      value: bloc,
      child: BlocListener<CameraBloc, CameraState>(
        listenWhen: (prev, curr) =>
            curr.lastCapturedFilePath != null &&
            curr.lastCapturedFilePath != prev.lastCapturedFilePath,
        listener: (context, state) {
          setState(() => _previewMediaPath = state.lastCapturedFilePath);
        },
        child: Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            actions: [
              BlocBuilder<CameraBloc, CameraState>(
                builder: (context, state) {
                  return IconButton(
                    icon: Icon(
                      state.flashMode == FlashMode.always
                          ? Icons.flash_on
                          : Icons.flash_off,
                      color: Colors.white,
                    ),
                    onPressed: () => bloc.add(ToggleFlashEvent()),
                  );
                },
              ),
            ],
          ),
          body: BlocBuilder<CameraBloc, CameraState>(
            builder: (context, state) {
              final isInit = state.controller != null &&
                  state.controller!.value.isInitialized;

              return Stack(
                fit: StackFit.expand,
                children: [
                  if (isInit)
                    Center(child: CameraPreview(state.controller!))
                  else
                    Container(
                      color: Colors.black87,
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.camera_alt_outlined,
                              size: 80, color: Colors.white54),
                          SizedBox(height: 16),
                          Text(
                            "Tap shutter to capture or choose from gallery",
                            style: TextStyle(color: Colors.white70, fontSize: 15),
                          ),
                        ],
                      ),
                    ),

                  // Bottom Controls
                  Positioned(
                    bottom: 30,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Gallery shortcut
                        IconButton(
                          icon: const Icon(Icons.photo_library,
                              color: Colors.white, size: 30),
                          onPressed: _pickFromGallery,
                        ),

                        // Shutter button
                        GestureDetector(
                          onTap: () => _captureOrSimulate(state),
                          onLongPressStart: (_) => bloc.add(StartVideoEvent()),
                          onLongPressEnd: (_) => bloc.add(StopVideoEvent()),
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: state.isRecording
                                    ? AppColors.error
                                    : Colors.white,
                                width: 4,
                              ),
                              color: state.isRecording
                                  ? AppColors.error
                                  : Colors.transparent,
                            ),
                            child: Container(
                              margin: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),

                        // Switch Camera
                        IconButton(
                          icon: const Icon(Icons.flip_camera_ios,
                              color: Colors.white, size: 30),
                          onPressed: () => bloc.add(SwitchCameraEvent()),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
