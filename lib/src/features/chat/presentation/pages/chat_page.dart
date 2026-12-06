import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/di/service_locator.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/services/session_manager.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_event.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_state.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/widgets/chat_appbar.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/widgets/chat_input_field.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/widgets/chat_massages_list.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/widgets/voice_recorde.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/repositories/repositories.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/bloc/home_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChatPage extends StatefulWidget {
  final Map<String, dynamic>? arguments;

  const ChatPage({super.key, this.arguments});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';
  late bool _isMuted;
  int? _customWallpaperColor;

  String get _chatId => widget.arguments?['chatId'] as String? ?? '1';
  String get _contactName =>
      widget.arguments?['contactName'] as String? ?? 'Ahmed Ali';
  String get _contactAvatar =>
      widget.arguments?['contactAvatar'] as String? ?? '';
  bool get _isOnline => widget.arguments?['isOnline'] as bool? ?? true;
  bool get _isGroup => widget.arguments?['isGroup'] as bool? ?? false;

  @override
  void initState() {
    super.initState();
    _isMuted = widget.arguments?['isMuted'] as bool? ?? false;
    if (sl.isRegistered<SessionManager>()) {
      final saved = sl<SessionManager>().getStringSetting('wallpaper_$_chatId');
      if (saved.isNotEmpty) {
        _customWallpaperColor = int.tryParse(saved);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openContactInfo(BuildContext blocContext) async {
    final state = blocContext.read<ChatBloc>().state;
    final mediaCount = state is ChatLoadedState
        ? state.messages
            .where((m) =>
                (m['msg'] as String? ?? '').startsWith('📷') ||
                (m['msg'] as String? ?? '').startsWith('📄'))
            .length
        : 0;

    final result = await Navigator.of(context).pushNamed(
      RoutesName.contactInfo,
      arguments: {
        'chatId': _chatId,
        'contactName': _contactName,
        'contactAvatar': _contactAvatar,
        'isOnline': _isOnline,
        'isMuted': _isMuted,
        'isGroup': _isGroup,
        'mediaCount': mediaCount,
      },
    );

    if (!mounted || !blocContext.mounted) return;
    final chats = context.read<HomeCubit>().state.chats;
    for (final c in chats) {
      if (c.id == _chatId && c.isMuted != _isMuted) {
        setState(() => _isMuted = c.isMuted);
      }
    }

    if (result == 'search') {
      setState(() => _isSearching = true);
    } else if (result == 'media') {
      _showMediaLinksDocsSheet(blocContext);
    }
  }

  void _showMediaLinksDocsSheet(BuildContext blocContext) {
    final state = blocContext.read<ChatBloc>().state;
    final messages =
        state is ChatLoadedState ? state.messages : <Map<String, dynamic>>[];

    final mediaItems = messages.where((m) {
      final t = m['msg'] as String? ?? '';
      return t.startsWith('📷') || t.startsWith('📸');
    }).toList();
    final docItems = messages
        .where((m) => (m['msg'] as String? ?? '').startsWith('📄'))
        .toList();
    final linkItems = messages.where((m) {
      final t = m['msg'] as String? ?? '';
      return t.contains('http://') ||
          t.contains('https://') ||
          t.contains('.com');
    }).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => DefaultTabController(
        length: 3,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.55,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(14.w),
                child: Text(
                  'Media, links, and docs',
                  style: AppTextStyles.titleMedium
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const TabBar(
                labelColor: AppColors.primary,
                indicatorColor: AppColors.primary,
                tabs: [
                  Tab(text: 'MEDIA'),
                  Tab(text: 'DOCS'),
                  Tab(text: 'LINKS'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    mediaItems.isEmpty
                        ? const Center(
                            child: Text('No shared media in this chat'))
                        : ListView.builder(
                            itemCount: mediaItems.length,
                            itemBuilder: (_, idx) => ListTile(
                              leading: const Icon(Icons.photo,
                                  color: AppColors.primary),
                              title: Text(
                                (mediaItems[idx]['msg'] as String)
                                    .replaceFirst('📷 Image: ', '')
                                    .replaceFirst('📸 Photo: ', ''),
                              ),
                              subtitle: Text(
                                  mediaItems[idx]['time'] as String? ?? ''),
                            ),
                          ),
                    docItems.isEmpty
                        ? const Center(child: Text('No documents in this chat'))
                        : ListView.builder(
                            itemCount: docItems.length,
                            itemBuilder: (_, idx) => ListTile(
                              leading: const Icon(Icons.insert_drive_file,
                                  color: Colors.redAccent),
                              title: Text(
                                (docItems[idx]['msg'] as String)
                                    .replaceFirst('📄 Document: ', ''),
                              ),
                              subtitle:
                                  Text(docItems[idx]['time'] as String? ?? ''),
                            ),
                          ),
                    linkItems.isEmpty
                        ? const Center(child: Text('No links shared yet'))
                        : ListView.builder(
                            itemCount: linkItems.length,
                            itemBuilder: (_, idx) => ListTile(
                              leading: const Icon(Icons.link,
                                  color: Colors.blueAccent),
                              title: Text(linkItems[idx]['msg'] as String),
                              subtitle:
                                  Text(linkItems[idx]['time'] as String? ?? ''),
                            ),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMuteDialog() {
    if (_isMuted) {
      context.read<HomeCubit>().toggleMuteChat(_chatId);
      setState(() => _isMuted = false);
      return;
    }
    String selected = '8 hours';
    showDialog(
      context: context,
      builder: (dlgCtx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: const Text('Mute notifications'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: ['8 hours', '1 week', 'Always']
                .map(
                  (opt) => ListTile(
                    title: Text(opt),
                    trailing: Icon(
                      selected == opt
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: AppColors.primary,
                    ),
                    onTap: () => setDlgState(() => selected = opt),
                  ),
                )
                .toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dlgCtx).pop(),
              child: Text(S.of(context).cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(dlgCtx).pop();
                context.read<HomeCubit>().toggleMuteChat(_chatId);
                setState(() => _isMuted = true);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
  }

  void _showWallpaperSheet() {
    final wallpapers = <Map<String, dynamic>>[
      {'name': 'Default', 'color': null},
      {'name': 'Classic Cream', 'color': 0xFFEFEAE2},
      {'name': 'Soft Mint', 'color': 0xFFD9F2EA},
      {'name': 'Ocean Slate', 'color': 0xFFD7E8F7},
      {'name': 'Rose Tint', 'color': 0xFFFCE4EC},
      {'name': 'Midnight Slate', 'color': 0xFF0B141A},
    ];

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Chat Wallpaper',
                style: AppTextStyles.titleMedium
                    .copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 14.h),
              Wrap(
                spacing: 12.w,
                runSpacing: 12.h,
                children: wallpapers.map((wp) {
                  final colorInt = wp['color'] as int?;
                  final isSelected = _customWallpaperColor == colorInt;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _customWallpaperColor = colorInt);
                      if (sl.isRegistered<SessionManager>()) {
                        sl<SessionManager>().setStringSetting(
                          'wallpaper_$_chatId',
                          colorInt?.toString() ?? '',
                        );
                      }
                      Navigator.of(sheetCtx).pop();
                    },
                    child: Column(
                      children: [
                        Container(
                          width: 72.w,
                          height: 72.w,
                          decoration: BoxDecoration(
                            color: colorInt != null
                                ? Color(colorInt)
                                : AppColors.chatBackgroundLight,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : Colors.grey.shade400,
                              width: isSelected ? 3 : 1,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(Icons.check_circle,
                                  color: AppColors.primary)
                              : null,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          wp['name'] as String,
                          style: TextStyle(fontSize: 11.sp),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmClearChat(BuildContext blocContext) {
    showDialog(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: const Text('Clear this chat?'),
        content: const Text('Messages will be removed from this conversation.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dlgCtx).pop(),
            child: Text(S.of(context).cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(dlgCtx).pop();
              blocContext.read<ChatBloc>().add(const ClearChatEvent());
            },
            child: const Text('Clear chat'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = _customWallpaperColor != null
        ? Color(_customWallpaperColor!)
        : (isDark
            ? AppColors.chatBackgroundDark
            : AppColors.chatBackgroundLight);

    return BlocProvider(
      create: (_) => ChatBloc(
        chatId: _chatId,
        homeRepository: sl<HomeRepository>(),
      ),
      child: Builder(
        builder: (blocContext) => PopScope(
          onPopInvokedWithResult: (_, __) {
            context.read<HomeCubit>().fetchChats();
          },
          child: Scaffold(
            backgroundColor: scaffoldBg,
            appBar: ChatAppBar(
              contactName: _contactName,
              contactAvatar: _contactAvatar,
              isOnline: _isOnline,
              isMuted: _isMuted,
              isGroup: _isGroup,
              isSearching: _isSearching,
              searchController: _searchController,
              onSearchChanged: (val) =>
                  setState(() => _searchQuery = val.trim()),
              onCloseSearch: () {
                setState(() {
                  _isSearching = false;
                  _searchController.clear();
                  _searchQuery = '';
                });
              },
              onHeaderTap: () => _openContactInfo(blocContext),
              onMenuSelected: (action) {
                switch (action) {
                  case 'view_contact':
                    _openContactInfo(blocContext);
                    break;
                  case 'media':
                    _showMediaLinksDocsSheet(blocContext);
                    break;
                  case 'search':
                    setState(() => _isSearching = true);
                    break;
                  case 'mute':
                    _showMuteDialog();
                    break;
                  case 'wallpaper':
                    _showWallpaperSheet();
                    break;
                  case 'clear_chat':
                    _confirmClearChat(blocContext);
                    break;
                }
              },
            ),
            body: Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: isDark ? 0.06 : 0.08,
                    child: Image.asset(
                      "assets/images/doodle_bg.png",
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                ),
                BlocConsumer<ChatBloc, ChatState>(
                  listener: (context, state) {
                    if (state is ChatLoadedState &&
                        state.errorMessage != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(state.errorMessage!)));
                      if (_controller.text.isEmpty &&
                          state.failedMessage != null) {
                        _controller.text = state.failedMessage!;
                      }
                    }
                  },
                  builder: (context, state) {
                    return Column(
                      children: [
                        Expanded(
                          child: ChatMessagesList(
                            contactName: _contactName,
                            searchQuery: _searchQuery,
                          ),
                        ),
                        ChatInputField(
                          controller: _controller,
                          contactName: _contactName,
                        ),
                      ],
                    );
                  },
                ),
                BlocBuilder<ChatBloc, ChatState>(
                  builder: (context, state) {
                    final isRecording =
                        state is ChatLoadedState ? state.isRecording : false;
                    if (!isRecording) return const SizedBox.shrink();
                    return const VoiceRecordOverlay();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
