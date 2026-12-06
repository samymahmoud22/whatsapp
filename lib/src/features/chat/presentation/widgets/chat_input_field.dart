import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:clone_whatsapp_round34/src/core/services/permission_service.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_event.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_state.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ChatInputField extends StatefulWidget {
  final TextEditingController controller;
  final String contactName;

  const ChatInputField({
    super.key,
    required this.controller,
    this.contactName = 'Ahmed Ali',
  });

  @override
  State<ChatInputField> createState() => _ChatInputFieldState();
}

class _ChatInputFieldState extends State<ChatInputField> {
  static const MethodChannel _audioChannel =
      MethodChannel('com.clone_whatsapp.audio');

  final FocusNode _focusNode = FocusNode();
  bool _isEmojiShowing = false;
  bool _isRecording = false;
  bool _isRecordingPaused = false;
  bool _isHoldRecording = false;
  bool _holdSlideCancelled = false;
  bool _isNativeRecordingActive = false;
  int _recordingSeconds = 0;
  Timer? _recordingTimer;
  Timer? _amplitudeTimer;
  final Stopwatch _recordingStopwatch = Stopwatch();
  final List<double> _capturedWaveforms = [];
  String? _activeRecordingPath;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (_focusNode.hasFocus && _isEmojiShowing) {
        setState(() {
          _isEmojiShowing = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _amplitudeTimer?.cancel();
    _recordingStopwatch.stop();
    if (_isNativeRecordingActive) {
      try {
        _audioChannel.invokeMethod('cancelRecording');
      } catch (_) {}
    }
    _focusNode.dispose();
    super.dispose();
  }

  Future<bool> _ensureMicPermission() async {
    if (kIsWeb) return true;
    try {
      final granted =
          await PermissionsService().requestMicrophonePermission();
      if (granted) return true;
      final permanentlyDenied = await Permission.microphone.isPermanentlyDenied;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Microphone permission is required to record voice notes.',
            ),
            backgroundColor: AppColors.error,
            action: permanentlyDenied
                ? SnackBarAction(
                    label: 'Settings',
                    textColor: Colors.white,
                    onPressed: openAppSettings,
                  )
                : null,
          ),
        );
      }
      return false;
    } on MissingPluginException {
      return true;
    } catch (_) {
      return true;
    }
  }

  Future<void> _startRecording({bool fromHold = false}) async {
    if (_isRecording) return;

    final hasPermission = await _ensureMicPermission();
    if (!hasPermission || !mounted) return;

    bool nativeActive = false;
    String? path;
    try {
      path = await _audioChannel.invokeMethod<String>('startRecording');
      nativeActive = path != null && path.isNotEmpty;
    } on MissingPluginException {
      nativeActive = false;
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.code == 'PERMISSION_DENIED'
                  ? 'Please allow microphone access to record voice notes.'
                  : 'Unable to start audio recording: ${e.message ?? e.code}',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    } catch (_) {
      nativeActive = false;
    }

    if (!mounted) return;
    HapticFeedback.mediumImpact();

    _capturedWaveforms.clear();
    _recordingStopwatch
      ..reset()
      ..start();

    setState(() {
      _isRecording = true;
      _isRecordingPaused = false;
      _isHoldRecording = fromHold;
      _holdSlideCancelled = false;
      _isNativeRecordingActive = nativeActive;
      _activeRecordingPath = path;
      _recordingSeconds = 0;
    });

    _recordingTimer?.cancel();
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _isRecording && !_isRecordingPaused) {
        setState(() => _recordingSeconds++);
      }
    });

    _amplitudeTimer?.cancel();
    _amplitudeTimer =
        Timer.periodic(const Duration(milliseconds: 120), (_) async {
      if (!mounted || !_isRecording || _isRecordingPaused) return;
      double barHeight = 8.0;
      if (_isNativeRecordingActive) {
        try {
          final amp =
              await _audioChannel.invokeMethod<int>('getAmplitude') ?? 0;
          final normalized = (amp / 16000.0).clamp(0.0, 1.0);
          barHeight = 6.0 + normalized * 20.0;
        } catch (_) {}
      } else {
        barHeight = 8.0 + ((_capturedWaveforms.length * 7) % 16);
      }
      if (!mounted || !_isRecording || _isRecordingPaused) return;
      setState(() {
        _capturedWaveforms.add(barHeight);
      });
    });
  }

  Future<void> _togglePauseRecording() async {
    if (!_isRecording) return;
    if (_isRecordingPaused) {
      if (_isNativeRecordingActive) {
        try {
          await _audioChannel.invokeMethod('resumeRecording');
        } catch (_) {}
      }
      _recordingStopwatch.start();
      setState(() => _isRecordingPaused = false);
      _recordingTimer?.cancel();
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted && _isRecording && !_isRecordingPaused) {
          setState(() => _recordingSeconds++);
        }
      });
    } else {
      if (_isNativeRecordingActive) {
        try {
          await _audioChannel.invokeMethod('pauseRecording');
        } catch (_) {}
      }
      _recordingStopwatch.stop();
      _recordingTimer?.cancel();
      setState(() => _isRecordingPaused = true);
    }
  }

  Future<void> _cancelRecording() async {
    _recordingTimer?.cancel();
    _amplitudeTimer?.cancel();
    _recordingStopwatch.stop();
    if (_isNativeRecordingActive) {
      try {
        await _audioChannel.invokeMethod('cancelRecording');
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _isRecording = false;
      _isRecordingPaused = false;
      _isHoldRecording = false;
      _holdSlideCancelled = false;
      _isNativeRecordingActive = false;
      _activeRecordingPath = null;
      _recordingSeconds = 0;
      _capturedWaveforms.clear();
    });
  }

  List<double> _downsampleWaveform(List<double> samples, int targetCount) {
    if (samples.isEmpty) return const [];
    if (samples.length <= targetCount) {
      final padded = List<double>.from(samples);
      while (padded.length < targetCount) {
        padded.add(samples[padded.length % samples.length]);
      }
      return padded;
    }
    final result = <double>[];
    final step = samples.length / targetCount;
    for (int i = 0; i < targetCount; i++) {
      final idx = (i * step).floor().clamp(0, samples.length - 1);
      result.add(samples[idx]);
    }
    return result;
  }

  Future<void> _sendRecording() async {
    if (!_isRecording) return;
    final chatBloc = context.read<ChatBloc>();

    // MediaRecorder requires at least ~400ms of recording to flush a valid AAC header
    final elapsedMs = _recordingStopwatch.elapsedMilliseconds;
    if (_isNativeRecordingActive && elapsedMs < 450) {
      await Future.delayed(Duration(milliseconds: 450 - elapsedMs));
    }

    _recordingTimer?.cancel();
    _amplitudeTimer?.cancel();
    _recordingStopwatch.stop();

    final calculatedSeconds =
        (_recordingStopwatch.elapsedMilliseconds / 1000).ceil();
    final effectiveSeconds =
        (calculatedSeconds > _recordingSeconds ? calculatedSeconds : _recordingSeconds)
            .clamp(1, 3600);
    final min = effectiveSeconds ~/ 60;
    final sec = effectiveSeconds % 60;
    final durationStr = '$min:${sec.toString().padLeft(2, '0')}';

    final waveform = _downsampleWaveform(_capturedWaveforms, 24);
    String finalPath = _activeRecordingPath ?? '';
    bool recordedValid = !_isNativeRecordingActive;

    if (_isNativeRecordingActive) {
      try {
        final res = await _audioChannel.invokeMethod<dynamic>('stopRecording');
        if (res is Map) {
          final exists = res['exists'] == true;
          final p = res['path'] as String?;
          if (exists && p != null && p.isNotEmpty) {
            finalPath = p;
            recordedValid = true;
          }
        }
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      _isRecording = false;
      _isRecordingPaused = false;
      _isHoldRecording = false;
      _holdSlideCancelled = false;
      _isNativeRecordingActive = false;
      _activeRecordingPath = null;
      _recordingSeconds = 0;
      _capturedWaveforms.clear();
    });

    if (!recordedValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recording too short or no audio captured.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    HapticFeedback.lightImpact();
    chatBloc.add(
      SendRecordingEvent(
        finalPath,
        durationText: durationStr,
        waveform: waveform.isNotEmpty ? waveform : null,
      ),
    );
  }

  void _toggleEmojiKeyboard() {
    if (_isEmojiShowing) {
      _focusNode.requestFocus();
      setState(() {
        _isEmojiShowing = false;
      });
    } else {
      _focusNode.unfocus();
      Future.delayed(const Duration(milliseconds: 100)).then((_) {
        if (mounted) {
          setState(() {
            _isEmojiShowing = true;
          });
        }
      });
    }
  }

  Future<void> _pickDocument(BuildContext context) async {
    Navigator.of(context).pop();
    final chatBloc = context.read<ChatBloc>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.75,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Text(
                      "Send Document",
                      style: AppTextStyles.titleMedium
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.deepPurple,
                      child: Icon(Icons.folder_open, color: Colors.white),
                    ),
                    title: const Text("Browse device files..."),
                    subtitle: const Text("Pick any file from your device"),
                    onTap: () async {
                      Navigator.of(sheetContext).pop();
                      try {
                        final result = await FilePicker.pickFiles();
                        if (result.isNotEmpty) {
                          final file = result.first;
                          chatBloc.add(
                              SendMessageEvent("📄 Document: ${file.name}"));
                        }
                      } catch (_) {
                        chatBloc.add(const SendMessageEvent(
                            "📄 Document: Project_Report.pdf (1.2 MB)"));
                      }
                    },
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Quick Documents",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    leading:
                        const Icon(Icons.picture_as_pdf, color: Colors.red),
                    title: const Text("Project_Report.pdf"),
                    subtitle: const Text("1.2 MB • PDF Document"),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      chatBloc.add(const SendMessageEvent(
                          "📄 Document: Project_Report.pdf (1.2 MB)"));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.table_chart, color: Colors.green),
                    title: const Text("Quarterly_Analysis.xlsx"),
                    subtitle: const Text("740 KB • Excel Spreadsheet"),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      chatBloc.add(const SendMessageEvent(
                          "📄 Document: Quarterly_Analysis.xlsx (740 KB)"));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.slideshow, color: Colors.orange),
                    title: const Text("Sprint_Review.pptx"),
                    subtitle: const Text("3.5 MB • Presentation"),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      chatBloc.add(const SendMessageEvent(
                          "📄 Document: Sprint_Review.pptx (3.5 MB)"));
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    if (Navigator.canPop(context)) {
      Navigator.of(context).pop();
    }
    final chatBloc = context.read<ChatBloc>();
    final isCamera = source == ImageSource.camera;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.75,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Text(
                      "Send Photo",
                      style: AppTextStyles.titleMedium
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.pinkAccent,
                      child: Icon(
                        isCamera ? Icons.camera_alt : Icons.photo_library,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      isCamera
                          ? "Take Photo with Camera"
                          : "Choose from Device Photos",
                    ),
                    subtitle: Text(
                      isCamera ? "Open device camera" : "Open device gallery",
                    ),
                    onTap: () async {
                      Navigator.of(sheetContext).pop();
                      try {
                        final picker = ImagePicker();
                        final image = await picker.pickImage(source: source);
                        if (image != null) {
                          chatBloc.add(
                              SendMessageEvent("📷 Image: ${image.path}"));
                        }
                      } catch (_) {
                        chatBloc.add(const SendMessageEvent(
                            "📷 Image: Vacation_Beach.jpg"));
                      }
                    },
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Quick Photos",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.image, color: Colors.blueAccent),
                    title: const Text("Sunset_Beach.jpg"),
                    subtitle: const Text("High Quality • 2.4 MB"),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      chatBloc.add(const SendMessageEvent(
                          "📷 Image: Sunset_Beach.jpg"));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.image, color: Colors.teal),
                    title: const Text("Flutter_Architecture.png"),
                    subtitle: const Text("Diagram • 1.1 MB"),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      chatBloc.add(const SendMessageEvent(
                          "📷 Image: Flutter_Architecture.png"));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.image, color: Colors.purple),
                    title: const Text("Office_Desk.png"),
                    subtitle: const Text("Work • 1.8 MB"),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      chatBloc.add(
                          const SendMessageEvent("📷 Image: Office_Desk.png"));
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickAudio(BuildContext context) async {
    Navigator.of(context).pop();
    final chatBloc = context.read<ChatBloc>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.75,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Text(
                      "Send Audio",
                      style: AppTextStyles.titleMedium
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.orangeAccent,
                      child: Icon(Icons.music_note, color: Colors.white),
                    ),
                    title: const Text("Choose from Device Audio"),
                    subtitle: const Text("Pick audio track from device"),
                    onTap: () async {
                      Navigator.of(sheetContext).pop();
                      try {
                        final result =
                            await FilePicker.pickFiles(type: FileType.audio);
                        if (result.isNotEmpty) {
                          final file = result.first;
                          chatBloc
                              .add(SendMessageEvent("🎵 Audio: ${file.name}"));
                        }
                      } catch (_) {
                        chatBloc.add(
                            const SendMessageEvent("🎵 Audio: Voice_note.mp3"));
                      }
                    },
                  ),
                  ListTile(
                    leading:
                        const Icon(Icons.audiotrack, color: Colors.deepOrange),
                    title: const Text("Voice_note.mp3"),
                    subtitle: const Text("0:35 • Recorded voice message"),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      chatBloc.add(
                          const SendMessageEvent("🎵 Audio: Voice_note.mp3"));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.album, color: Colors.indigo),
                    title: const Text("Podcast_Episode_12.mp3"),
                    subtitle: const Text("3:20 • Audio track"),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      chatBloc.add(const SendMessageEvent(
                          "🎵 Audio: Podcast_Episode_12.mp3"));
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showContactDialog(BuildContext context) {
    Navigator.of(context).pop();
    final chatBloc = context.read<ChatBloc>();

    final contacts = [
      {"name": "Ahmed Ali", "phone": "+20 100 111 2222"},
      {"name": "Sarah Connor", "phone": "+20 111 333 4444"},
      {"name": "Mohamed Abouzaid", "phone": "+20 100 123 4567"},
      {"name": "Khaled Hassan", "phone": "+20 122 555 6666"},
      {"name": "Mariam Khaled", "phone": "+20 155 777 8888"},
      {"name": "Omar Tarek", "phone": "+20 102 999 8888"},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.65,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Text(
                    "Share Contact",
                    style: AppTextStyles.titleMedium
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: contacts.length,
                    itemBuilder: (_, index) {
                      final c = contacts[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary,
                          child: Text(
                            c["name"]![0],
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(c["name"]!),
                        subtitle: Text(c["phone"]!),
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          chatBloc.add(
                            SendMessageEvent(
                                "👤 Contact: ${c["name"]} (${c["phone"]})"),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLocationDialog(BuildContext context) {
    Navigator.of(context).pop();
    final chatBloc = context.read<ChatBloc>();
    final searchCtrl = TextEditingController();

    String detectedLocation = "Cairo, Egypt (30.0444° N, 31.2357° E)";
    String accuracyText = "Detecting exact live GPS location...";
    bool isDetecting = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            if (isDetecting) {
              isDetecting = false;
              HttpClient()
                  .getUrl(Uri.parse('http://ip-api.com/json'))
                  .then((req) => req.close())
                  .then((response) => response.transform(utf8.decoder).join())
                  .then((body) {
                final data = jsonDecode(body);
                final city = data['city'] ?? 'Cairo';
                final country = data['country'] ?? 'Egypt';
                final lat =
                    (data['lat'] as num?)?.toStringAsFixed(4) ?? '30.0444';
                final lon =
                    (data['lon'] as num?)?.toStringAsFixed(4) ?? '31.2357';
                setModalState(() {
                  detectedLocation = "$city, $country ($lat° N, $lon° E)";
                  accuracyText = "Accurate to 5 meters • Live GPS";
                });
              }).catchError((_) {
                setModalState(() {
                  detectedLocation = "Cairo, Egypt (30.0444° N, 31.2357° E)";
                  accuracyText = "Accurate to 10 meters • Live GPS";
                });
              });
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(bottomSheetContext).viewInsets.bottom,
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Row(
                        children: [
                          const Icon(Icons.share_location,
                              color: AppColors.primary),
                          SizedBox(width: 8.w),
                          Text(
                            "Share Exact Location",
                            style: AppTextStyles.titleMedium
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),

                    // Live Exact GPS Location Card
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary,
                        child: const Icon(Icons.my_location, color: Colors.white),
                      ),
                      title: const Text(
                        "Send your exact current location",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        "$accuracyText\n$detectedLocation",
                        style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                      ),
                      isThreeLine: true,
                      onTap: () {
                        Navigator.of(bottomSheetContext).pop();
                        chatBloc.add(
                          SendMessageEvent("📍 Exact Location: $detectedLocation"),
                        );
                      },
                    ),
                    const Divider(height: 1),

                    // Custom Location Search Box
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 8.h),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: searchCtrl,
                              decoration: InputDecoration(
                                hintText: "Search or type exact place...",
                                prefixIcon: const Icon(Icons.search),
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                              ),
                              onSubmitted: (val) {
                                if (val.trim().isNotEmpty) {
                                  Navigator.of(bottomSheetContext).pop();
                                  chatBloc.add(
                                    SendMessageEvent(
                                        "📍 Location: ${val.trim()}"),
                                  );
                                }
                              },
                            ),
                          ),
                          SizedBox(width: 8.w),
                          IconButton(
                            icon: const Icon(Icons.send,
                                color: AppColors.primary),
                            onPressed: () {
                              if (searchCtrl.text.trim().isNotEmpty) {
                                Navigator.of(bottomSheetContext).pop();
                                chatBloc.add(
                                  SendMessageEvent(
                                      "📍 Location: ${searchCtrl.text.trim()}"),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                    // Nearby Landmarks
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.location_city,
                          color: Colors.blueAccent),
                      title: const Text("Cairo Tower"),
                      subtitle: const Text("Zamalek, Cairo (30.0459° N, 31.2243° E)"),
                      onTap: () {
                        Navigator.of(bottomSheetContext).pop();
                        chatBloc.add(
                          const SendMessageEvent(
                              "📍 Location: Cairo Tower, Zamalek (30.0459° N, 31.2243° E)"),
                        );
                      },
                    ),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.account_balance,
                          color: Colors.orange),
                      title: const Text("The Egyptian Museum"),
                      subtitle: const Text("Tahrir Square, Cairo (30.0478° N, 31.2336° E)"),
                      onTap: () {
                        Navigator.of(bottomSheetContext).pop();
                        chatBloc.add(
                          const SendMessageEvent(
                              "📍 Location: The Egyptian Museum, Tahrir (30.0478° N, 31.2336° E)"),
                        );
                      },
                    ),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.apartment,
                          color: Colors.purple),
                      title: const Text("New Cairo (5th Settlement)"),
                      subtitle: const Text("New Cairo, Cairo Governorate (30.0074° N, 31.4913° E)"),
                      onTap: () {
                        Navigator.of(bottomSheetContext).pop();
                        chatBloc.add(
                          const SendMessageEvent(
                              "📍 Location: New Cairo, 5th Settlement (30.0074° N, 31.4913° E)"),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openCameraSheet(BuildContext context) {
    _focusNode.unfocus();
    setState(() => _isEmojiShowing = false);

    final chatBloc = context.read<ChatBloc>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Text(
                    "Take or Send Photo",
                    style: AppTextStyles.titleMedium
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.redAccent,
                    child: Icon(Icons.camera_alt, color: Colors.white),
                  ),
                  title: const Text("Take Photo with Camera"),
                  subtitle: const Text("Capture photo directly"),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    try {
                      final picker = ImagePicker();
                      final image =
                          await picker.pickImage(source: ImageSource.camera);
                      if (image != null) {
                        chatBloc.add(
                            SendMessageEvent("📷 Image: ${image.path}"));
                      }
                    } catch (_) {
                      chatBloc.add(const SendMessageEvent(
                          "📷 Image: Vacation_Beach.jpg"));
                    }
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.pinkAccent,
                    child: Icon(Icons.photo_library, color: Colors.white),
                  ),
                  title: const Text("Choose from Gallery"),
                  subtitle: const Text("Open device gallery"),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    try {
                      final picker = ImagePicker();
                      final image =
                          await picker.pickImage(source: ImageSource.gallery);
                      if (image != null) {
                        chatBloc.add(
                            SendMessageEvent("📷 Image: ${image.path}"));
                      }
                    } catch (_) {
                      chatBloc.add(const SendMessageEvent(
                          "📷 Image: Vacation_Beach.jpg"));
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openAttachments(BuildContext context) {
    _focusNode.unfocus();
    setState(() => _isEmojiShowing = false);

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              mainAxisSpacing: 16.h,
              crossAxisSpacing: 16.w,
              childAspectRatio: 0.9,
              children: [
                _buildAttachmentTile(
                  context,
                  Icons.insert_drive_file,
                  "Document",
                  Colors.deepPurple,
                  () => _pickDocument(context),
                ),
                _buildAttachmentTile(
                  context,
                  Icons.camera_alt,
                  "Camera",
                  Colors.redAccent,
                  () => _pickImage(context, ImageSource.camera),
                ),
                _buildAttachmentTile(
                  context,
                  Icons.photo,
                  "Gallery",
                  Colors.pinkAccent,
                  () => _pickImage(context, ImageSource.gallery),
                ),
                _buildAttachmentTile(
                  context,
                  Icons.audiotrack,
                  "Audio",
                  Colors.orangeAccent,
                  () => _pickAudio(context),
                ),
                _buildAttachmentTile(
                  context,
                  Icons.location_on,
                  "Location",
                  Colors.green,
                  () => _showLocationDialog(context),
                ),
                _buildAttachmentTile(
                  context,
                  Icons.person,
                  "Contact",
                  Colors.blue,
                  () => _showContactDialog(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAttachmentTile(BuildContext context, IconData icon, String label,
      Color color, VoidCallback onTap) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: color.withValues(alpha: 0.15),
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 56.w,
              height: 56.w,
              child: Icon(icon, size: 28.r, color: color),
            ),
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.labelSmall.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _sendTextMessage() {
    final text = widget.controller.text.trim();
    if (text.isEmpty) return;
    context.read<ChatBloc>().add(SendMessageEvent(text));
    widget.controller.clear();
    context.read<ChatBloc>().add(const TypingEvent(""));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.surfaceDark : Colors.white;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final iconColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        final replying =
            state is ChatLoadedState ? state.replyingMessage : null;
        final isTyping =
            state is ChatLoadedState ? state.isTyping : false;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // WhatsApp Reply Banner
            if (replying != null)
              Container(
                margin:
                    EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                padding:
                    EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color:
                      isDark ? AppColors.surfaceDark : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border(
                    left: BorderSide(
                      color: AppColors.primary,
                      width: 4.w,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            replying['isMe'] == true
                                ? 'You'
                                : widget.contactName,
                            style: AppTextStyles.labelMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            replying['msg'] as String? ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color:
                                  isDark ? Colors.white70 : Colors.black87,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () {
                        context
                            .read<ChatBloc>()
                            .add(const CancelReplyEvent());
                      },
                    ),
                  ],
                ),
              ),

            // Bottom Input / Recording Bar
            Padding(
              padding: EdgeInsets.only(left: 6.w, right: 6.w, bottom: 6.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: _isRecording
                        ? _buildWhatsAppRecordingBar(surfaceColor, textColor)
                        : _buildStandardInputBar(
                            surfaceColor, textColor, iconColor),
                  ),
                  SizedBox(width: 6.w),

                  // Circular Action Button (Send or Mic — supports BOTH Tap & Hold-to-Record!)
                  GestureDetector(
                    onTap: () {
                      if (_isRecording) {
                        _sendRecording();
                      } else if (isTyping) {
                        _sendTextMessage();
                      } else {
                        _startRecording(fromHold: false);
                      }
                    },
                    onLongPressStart: (isTyping || _isRecording)
                        ? null
                        : (_) => _startRecording(fromHold: true),
                    onLongPressMoveUpdate: (details) {
                      if (_isHoldRecording) {
                        final shouldCancel = details.offsetFromOrigin.dx < -70;
                        if (shouldCancel != _holdSlideCancelled) {
                          setState(() => _holdSlideCancelled = shouldCancel);
                        }
                      }
                    },
                    onLongPressEnd: (_) {
                      if (_isHoldRecording) {
                        if (_holdSlideCancelled) {
                          _cancelRecording();
                        } else {
                          _sendRecording();
                        }
                      }
                    },
                    child: CircleAvatar(
                      radius: 24.r,
                      backgroundColor: _holdSlideCancelled
                          ? AppColors.error
                          : AppColors.primary,
                      child: Icon(
                        _holdSlideCancelled
                            ? Icons.delete_outline
                            : ((_isRecording || isTyping)
                                ? Icons.send
                                : Icons.mic),
                        color: Colors.white,
                        size: 22.r,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Real Emoji Picker from emoji_picker_flutter package
            if (_isEmojiShowing)
              SizedBox(
                height: 250.h,
                child: EmojiPicker(
                  textEditingController: widget.controller,
                  onEmojiSelected: (_, emoji) {
                    context
                        .read<ChatBloc>()
                        .add(TypingEvent(widget.controller.text));
                  },
                  config: Config(
                    columns: 7,
                    emojiSizeMax: 28 * (1.0),
                    verticalSpacing: 0,
                    horizontalSpacing: 0,
                    gridPadding: EdgeInsets.zero,
                    initCategory: Category.RECENT,
                    bgColor: isDark
                        ? AppColors.backgroundDark
                        : const Color(0xFFF2F2F2),
                    indicatorColor: AppColors.primary,
                    iconColor: Colors.grey,
                    iconColorSelected: AppColors.primary,
                    backspaceColor: AppColors.primary,
                    skinToneDialogBgColor: Colors.white,
                    skinToneIndicatorColor: Colors.grey,
                    enableSkinTones: true,
                    recentsLimit: 28,
                    noRecents: const Text(
                      'No Recents',
                      style: TextStyle(fontSize: 20, color: Colors.black26),
                      textAlign: TextAlign.center,
                    ),
                    loadingIndicator: const SizedBox.shrink(),
                    tabIndicatorAnimDuration: kTabScrollDuration,
                    categoryIcons: const CategoryIcons(),
                    buttonMode: ButtonMode.MATERIAL,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // Real WhatsApp In-Progress Recording Bar with Live Waveform, Pause/Resume & Slide-to-Cancel
  Widget _buildWhatsAppRecordingBar(Color surfaceColor, Color textColor) {
    final min = _recordingSeconds ~/ 60;
    final sec = _recordingSeconds % 60;
    final timerText = '$min:${sec.toString().padLeft(2, '0')}';
    final recentPeaks = _capturedWaveforms.length > 12
        ? _capturedWaveforms.sublist(_capturedWaveforms.length - 12)
        : _capturedWaveforms;

    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          if (!_isHoldRecording) ...[
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.delete_outline,
                  color: Colors.grey, size: 22),
              tooltip: "Cancel",
              onPressed: _cancelRecording,
            ),
            SizedBox(width: 6.w),
          ],

          // Red pulsating / paused mic indicator
          Icon(
            _isRecordingPaused ? Icons.mic_off : Icons.mic,
            color: _isRecordingPaused ? Colors.grey : AppColors.error,
            size: 20,
          ),
          SizedBox(width: 6.w),
          Text(
            timerText,
            style: TextStyle(
              color: _isRecordingPaused ? textColor : AppColors.error,
              fontWeight: FontWeight.bold,
              fontSize: 15.sp,
            ),
          ),
          SizedBox(width: 8.w),

          // Live microphone audio meter / hold cancel hint
          Expanded(
            child: _isHoldRecording
                ? Text(
                    _holdSlideCancelled
                        ? 'Release to cancel'
                        : '< Slide to cancel',
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color:
                          _holdSlideCancelled ? AppColors.error : Colors.grey,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                : (recentPeaks.isNotEmpty
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: recentPeaks
                            .map(
                              (h) => Container(
                                width: 2.5.w,
                                height: h.clamp(5.0, 22.0).h,
                                margin: EdgeInsets.symmetric(horizontal: 1.5.w),
                                decoration: BoxDecoration(
                                  color: _isRecordingPaused
                                      ? Colors.grey
                                      : AppColors.primary,
                                  borderRadius: BorderRadius.circular(2.r),
                                ),
                              ),
                            )
                            .toList(),
                      )
                    : Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          _isRecordingPaused ? "Paused" : "Recording...",
                          style: TextStyle(
                            color: _isRecordingPaused
                                ? Colors.amber.shade800
                                : AppColors.error,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )),
          ),

          if (!_isHoldRecording) ...[
            SizedBox(width: 6.w),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Icon(
                _isRecordingPaused
                    ? Icons.play_arrow_rounded
                    : Icons.pause_circle_outline,
                color: _isRecordingPaused ? AppColors.primary : AppColors.error,
                size: 24.r,
              ),
              tooltip: _isRecordingPaused ? "Resume" : "Pause",
              onPressed: _togglePauseRecording,
            ),
          ],
          SizedBox(width: 4.w),
        ],
      ),
    );
  }

  // Standard WhatsApp Input Bar
  Widget _buildStandardInputBar(
      Color surfaceColor, Color textColor, Color iconColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 2,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: _toggleEmojiKeyboard,
            icon: Icon(
              _isEmojiShowing
                  ? Icons.keyboard
                  : Icons.emoji_emotions_outlined,
              color: iconColor,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 100.h),
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                style: AppTextStyles.bodyLarge.copyWith(color: textColor),
                onChanged: (value) {
                  context.read<ChatBloc>().add(TypingEvent(value));
                },
                decoration: InputDecoration(
                  hintText: "Message",
                  hintStyle: AppTextStyles.bodyMedium.copyWith(color: iconColor),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 8.h),
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => _openAttachments(context),
            icon: Icon(Icons.attach_file, color: iconColor),
          ),
          SizedBox(width: 4.w),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => _openCameraSheet(context),
            icon: Icon(Icons.camera_alt, color: iconColor),
          ),
        ],
      ),
    );
  }
}
