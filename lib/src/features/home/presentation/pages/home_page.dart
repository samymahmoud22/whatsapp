import '../../../../core/config/backend_config.dart';
import '../../../../core/widgets/unavailable_feature.dart';
import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/enums/app_enums.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/core/utils/debouncer.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/bloc/calls_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/pages/calls_page.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/entities/entities.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/bloc/home_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/bloc/home_state.dart';
import 'package:clone_whatsapp_round34/src/features/status/presentation/bloc/status_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/status/presentation/pages/status_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isSearching = false;
  ChatSummaryEntity? _selectedChat;
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer =
      Debouncer(delay: const Duration(milliseconds: 300));
  DateTime? _lastBackPressTime;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this, initialIndex: 1);
    _tabController.addListener(() {
      if (_selectedChat != null) {
        _selectedChat = null;
      }
      setState(() {});
    });

    context.read<HomeCubit>().fetchChats();
    context.read<StatusCubit>().fetchStatuses();
    context.read<CallsCubit>().fetchCalls();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debouncer.run(() {
      context.read<HomeCubit>().search(query);
    });
  }

  void _showStartCommunityDialog() {
    if (!BackendConfig.demoMode) {
      Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const UnavailableFeature()));
      return;
    }
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('New community'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Community name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(S.of(context).cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final name = ctrl.text.trim();
              if (name.isEmpty) return;
              Navigator.of(dialogCtx).pop();
              final created = await context.read<HomeCubit>().createGroup(
                groupName: '$name Announcements',
                memberNames: const ['You'],
              );
              if (!mounted || created == null) return;
              Navigator.of(context).pushNamed(
                RoutesName.chat,
                arguments: {
                  'chatId': created.id,
                  'contactName': created.name,
                  'contactAvatar': created.avatar,
                  'isOnline': true,
                  'isGroup': true,
                },
              );
            },
            child: Text(S.of(context).create_group),
          ),
        ],
      ),
    );
  }

  void _showNewCallBottomSheet() {
    final chatNames = context
        .read<HomeCubit>()
        .state
        .chats
        .where((c) => !c.isGroup && c.name.trim().isNotEmpty)
        .map((c) => c.name.trim());
    final contacts = <String>{
      ...chatNames,
      'Ahmed Ali',
      'Sarah Connor',
      'Mohamed Abouzaid',
      'Mariam Khaled',
      'Khaled Hassan',
      'Omar Tarek',
      'Nour Ibrahim',
      'Youssef Adel',
    }.toList();
    final customDialCtrl = TextEditingController();

    void startCall(BuildContext sheetCtx, String name, CallType type) {
      final clean = name.trim();
      if (clean.isEmpty) return;
      Navigator.of(sheetCtx).pop();
      context.read<CallsCubit>().logOutgoingCall(
            callerName: clean,
            callType: type,
          );
      Navigator.of(context).pushNamed(
        type == CallType.video ? RoutesName.videoCalls : RoutesName.voiceCalls,
        arguments: clean,
      );
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.72,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Text(
                      'Select contact to call',
                      style: AppTextStyles.titleMedium
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: customDialCtrl,
                            decoration: InputDecoration(
                              hintText: 'Enter name or phone number...',
                              prefixIcon: const Icon(Icons.dialpad),
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        IconButton(
                          icon:
                              const Icon(Icons.call, color: AppColors.primary),
                          tooltip: 'Voice Call',
                          onPressed: () => startCall(
                              sheetCtx, customDialCtrl.text, CallType.audio),
                        ),
                        IconButton(
                          icon: const Icon(Icons.videocam,
                              color: AppColors.primary),
                          tooltip: 'Video Call',
                          onPressed: () => startCall(
                              sheetCtx, customDialCtrl.text, CallType.video),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 6.h),
                  const Divider(height: 1),
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: contacts.length,
                      itemBuilder: (_, idx) {
                        final name = contacts[idx];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.15),
                            child: Text(
                              name[0],
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(name),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.call,
                                    color: AppColors.primary),
                                onPressed: () =>
                                    startCall(sheetCtx, name, CallType.audio),
                              ),
                              IconButton(
                                icon: const Icon(Icons.videocam,
                                    color: AppColors.primary),
                                onPressed: () =>
                                    startCall(sheetCtx, name, CallType.video),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  AppBar _buildContextualAppBar(
      BuildContext context, ChatSummaryEntity selected, bool isDark) {
    final homeCubit = context.read<HomeCubit>();
    return AppBar(
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.secondary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => setState(() => _selectedChat = null),
      ),
      title: Text(
        '1 selected',
        style: AppTextStyles.titleMedium.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(
            selected.isPinned ? Icons.push_pin_outlined : Icons.push_pin,
            color: Colors.white,
          ),
          onPressed: () async {
            await homeCubit.togglePinChat(selected.id);
            if (mounted) setState(() => _selectedChat = null);
          },
        ),
        IconButton(
          icon: Icon(
            selected.isMuted ? Icons.volume_up : Icons.volume_off,
            color: Colors.white,
          ),
          onPressed: () async {
            await homeCubit.toggleMuteChat(selected.id);
            if (mounted) setState(() => _selectedChat = null);
          },
        ),
        IconButton(
          icon: Icon(
            selected.isArchived ? Icons.unarchive : Icons.archive_outlined,
            color: Colors.white,
          ),
          onPressed: () async {
            await homeCubit.toggleArchiveChat(selected.id);
            if (mounted) setState(() => _selectedChat = null);
          },
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.white),
          onPressed: () {
            showDialog(
              context: context,
              builder: (dlgCtx) => AlertDialog(
                title: Text('Delete chat with "${selected.name}"?'),
                content: const Text(
                    'Messages in this chat will be removed from this device.'),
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
                    onPressed: () async {
                      Navigator.of(dlgCtx).pop();
                      await homeCubit.deleteChat(selected.id);
                      if (mounted) setState(() => _selectedChat = null);
                    },
                    child: Text(S.of(context).delete),
                  ),
                ],
              ),
            );
          },
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          onSelected: (val) async {
            if (val == 'toggle_unread') {
              await homeCubit.toggleUnreadChat(selected.id);
              if (mounted) setState(() => _selectedChat = null);
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'toggle_unread',
              child: Text(
                selected.unreadCount > 0 ? 'Mark as read' : 'Mark as unread',
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_selectedChat != null) {
          setState(() => _selectedChat = null);
          return;
        }
        if (_isSearching) {
          setState(() {
            _isSearching = false;
            _searchController.clear();
            context.read<HomeCubit>().search('');
          });
          return;
        }
        if (_tabController.index != 1) {
          _tabController.animateTo(1);
        } else {
          final now = DateTime.now();
          if (_lastBackPressTime == null ||
              now.difference(_lastBackPressTime!) >
                  const Duration(seconds: 2)) {
            _lastBackPressTime = now;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Press back again to exit WhatsApp"),
                duration: Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else {
            SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
        appBar: _selectedChat != null
            ? _buildContextualAppBar(context, _selectedChat!, isDark)
            : AppBar(
                backgroundColor:
                    isDark ? AppColors.surfaceDark : AppColors.secondary,
                title: _isSearching
                    ? TextField(
                        controller: _searchController,
                        autofocus: true,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: S.of(context).search_hint,
                          hintStyle: const TextStyle(color: Colors.white70),
                          border: InputBorder.none,
                        ),
                        onChanged: _onSearchChanged,
                      )
                    : Text(
                        S.of(context).app_name,
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.camera_alt_outlined),
                    onPressed: () {
                      Navigator.of(context).pushNamed(RoutesName.camera);
                    },
                  ),
                  IconButton(
                    icon: Icon(_isSearching ? Icons.close : Icons.search),
                    onPressed: () {
                      setState(() {
                        if (_isSearching) {
                          _searchController.clear();
                          context.read<HomeCubit>().search('');
                        }
                        _isSearching = !_isSearching;
                      });
                    },
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert),
                    onSelected: (value) {
                      switch (value) {
                        case 'new_group':
                          Navigator.of(context).pushNamed(RoutesName.newGroup);
                          break;
                        case 'new_broadcast':
                          Navigator.of(context).pushNamed(
                            RoutesName.newGroup,
                            arguments: true,
                          );
                          break;
                        case 'linked_devices':
                          Navigator.of(context)
                              .pushNamed(RoutesName.linkedDevices);
                          break;
                        case 'starred_messages':
                          Navigator.of(context)
                              .pushNamed(RoutesName.starredMessages);
                          break;
                        case 'settings':
                          Navigator.of(context).pushNamed(RoutesName.settings);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'new_group',
                        child: Text(S.of(context).menu_new_group),
                      ),
                      PopupMenuItem(
                        value: 'new_broadcast',
                        child: Text(S.of(context).menu_new_broadcast),
                      ),
                      PopupMenuItem(
                        value: 'linked_devices',
                        child: Text(S.of(context).menu_linked_devices),
                      ),
                      PopupMenuItem(
                        value: 'starred_messages',
                        child: Text(S.of(context).menu_starred_messages),
                      ),
                      PopupMenuItem(
                        value: 'settings',
                        child: Text(S.of(context).menu_settings),
                      ),
                    ],
                  ),
                ],
                bottom: TabBar(
                  controller: _tabController,
                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  tabs: [
                    const Tab(icon: Icon(Icons.groups, size: 24)),
                    Tab(text: S.of(context).tab_chats),
                    Tab(text: S.of(context).tab_status),
                    Tab(text: S.of(context).tab_calls),
                  ],
                ),
              ),
        body: TabBarView(
          controller: _tabController,
          children: [
            // Tab 0: Realistic WhatsApp Communities Tab
            _buildCommunitiesTab(context, isDark, textColor, subtextColor),

            // Tab 1: Chats List with Filter Chips & Archived Bar
            BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                if (state.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.status == HomeStatus.failure) {
                  return Center(
                      child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                  state.errorMessage ??
                                      S.of(context).error_unknown,
                                  textAlign: TextAlign.center),
                              IconButton(
                                  onPressed: () =>
                                      context.read<HomeCubit>().fetchChats(),
                                  icon: const Icon(Icons.refresh)),
                            ],
                          )));
                }
                final chats = state.filteredChats;

                return Column(
                  children: [
                    // WhatsApp Chat Filter Chips
                    if (!_isSearching)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(
                            horizontal: 14.w, vertical: 8.h),
                        child: Row(
                          children: [
                            _buildFilterChip(context, 'All', ChatFilter.all,
                                state.filter, isDark),
                            SizedBox(width: 8.w),
                            _buildFilterChip(
                              context,
                              state.totalUnreadChatsCount > 0
                                  ? 'Unread ${state.totalUnreadChatsCount}'
                                  : 'Unread',
                              ChatFilter.unread,
                              state.filter,
                              isDark,
                            ),
                            SizedBox(width: 8.w),
                            _buildFilterChip(context, 'Groups',
                                ChatFilter.groups, state.filter, isDark),
                            if (state.archivedCount > 0 ||
                                state.filter == ChatFilter.archived) ...[
                              SizedBox(width: 8.w),
                              _buildFilterChip(
                                context,
                                'Archived (${state.archivedCount})',
                                ChatFilter.archived,
                                state.filter,
                                isDark,
                              ),
                            ],
                          ],
                        ),
                      ),

                    Expanded(
                      child: chats.isEmpty
                          ? Center(
                              child: Text(
                                state.searchQuery.isNotEmpty
                                    ? S.of(context).no_results
                                    : S.of(context).no_chats,
                                style: AppTextStyles.bodyMedium
                                    .copyWith(color: subtextColor),
                              ),
                            )
                          : ListView.builder(
                              padding: EdgeInsets.symmetric(vertical: 2.h),
                              itemCount: chats.length +
                                  (state.filter == ChatFilter.all &&
                                          state.archivedCount > 0
                                      ? 1
                                      : 0),
                              itemBuilder: (context, index) {
                                final hasArchivedRow =
                                    state.filter == ChatFilter.all &&
                                        state.archivedCount > 0;
                                if (hasArchivedRow && index == 0) {
                                  return ListTile(
                                    leading: Padding(
                                      padding: EdgeInsets.only(left: 12.w),
                                      child: Icon(
                                        Icons.archive_outlined,
                                        color: AppColors.primary,
                                        size: 22.r,
                                      ),
                                    ),
                                    title: Text(
                                      'Archived',
                                      style: AppTextStyles.titleMedium.copyWith(
                                        color: textColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    trailing: Text(
                                      '${state.archivedCount}',
                                      style: AppTextStyles.labelSmall.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    onTap: () => context
                                        .read<HomeCubit>()
                                        .setFilter(ChatFilter.archived),
                                  );
                                }
                                final chat =
                                    chats[hasArchivedRow ? index - 1 : index];
                                return _buildChatTile(context, chat);
                              },
                            ),
                    ),
                  ],
                );
              },
            ),

            // Tab 2: Status
            const StatusPage(),

            // Tab 3: Calls
            const CallsPage(),
          ],
        ),
        floatingActionButton: _buildFloatingActionButton(),
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    String label,
    ChatFilter target,
    ChatFilter current,
    bool isDark,
  ) {
    final isSelected = current == target;
    return GestureDetector(
      onTap: () => context.read<HomeCubit>().setFilter(target),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: isDark ? 0.35 : 0.16)
              : (isDark ? AppColors.surfaceDark : Colors.grey.shade200),
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? (isDark ? AppColors.accent : AppColors.secondary)
                : (isDark ? Colors.white70 : Colors.grey.shade700),
            fontSize: 12.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildCommunitiesTab(
      BuildContext context, bool isDark, Color textColor, Color subtextColor) {
    return ListView(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      children: [
        ListTile(
          leading: Stack(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: const Icon(Icons.groups, color: Colors.white, size: 28),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: CircleAvatar(
                  radius: 10.r,
                  backgroundColor: AppColors.primary,
                  child: const Icon(Icons.add, size: 14, color: Colors.white),
                ),
              ),
            ],
          ),
          title: Text(
            'New community',
            style: AppTextStyles.titleMedium.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          onTap: _showStartCommunityDialog,
        ),
        Divider(
            height: 16.h,
            thickness: 6.h,
            color: isDark ? Colors.black26 : Colors.grey.shade100),
        ListTile(
          leading: Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: const Icon(Icons.flutter_dash, color: AppColors.primary),
          ),
          title: Text(
            'Flutter Egypt Community',
            style: AppTextStyles.titleMedium.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ListTile(
          leading: Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: const Icon(Icons.campaign, color: AppColors.primary),
          ),
          title: Text('Announcements',
              style: AppTextStyles.titleMedium.copyWith(color: textColor)),
          subtitle: Text(
            'Welcome to Flutter Round 34!',
            style: AppTextStyles.bodyMedium.copyWith(color: subtextColor),
          ),
          trailing: Text('Yesterday',
              style: AppTextStyles.labelSmall.copyWith(color: subtextColor)),
          onTap: () {
            Navigator.of(context).pushNamed(
              RoutesName.chat,
              arguments: {
                'chatId': '3',
                'contactName': 'Flutter Developers EG',
                'contactAvatar': '',
                'isOnline': true,
                'isGroup': true,
              },
            );
          },
        ),
        ListTile(
          leading: CircleAvatar(
            radius: 22.r,
            backgroundColor:
                isDark ? AppColors.surfaceDark : Colors.grey.shade200,
            child: Icon(Icons.groups, color: subtextColor),
          ),
          title: Text('Flutter Developers EG',
              style: AppTextStyles.titleMedium.copyWith(color: textColor)),
          subtitle: Text(
            'Omar: Flutter 3.44 is amazing!',
            style: AppTextStyles.bodyMedium.copyWith(color: subtextColor),
          ),
          trailing: Text('Yesterday',
              style: AppTextStyles.labelSmall.copyWith(color: subtextColor)),
          onTap: () {
            Navigator.of(context).pushNamed(
              RoutesName.chat,
              arguments: {
                'chatId': '3',
                'contactName': 'Flutter Developers EG',
                'contactAvatar': '',
                'isOnline': true,
                'isGroup': true,
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildChatTile(BuildContext context, ChatSummaryEntity chat) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final isSelected = _selectedChat?.id == chat.id;

    Widget subtitlePrefix =
        const Icon(Icons.done_all, size: 16, color: Color(0xFF53BDEB));
    if (chat.lastMessage.startsWith('🎤')) {
      subtitlePrefix =
          const Icon(Icons.mic, size: 16, color: AppColors.primary);
    } else if (chat.lastMessage.startsWith('📷') ||
        chat.lastMessage.startsWith('📸')) {
      subtitlePrefix = Icon(Icons.photo_camera, size: 15, color: subtextColor);
    } else if (chat.lastMessage.startsWith('📄')) {
      subtitlePrefix =
          Icon(Icons.insert_drive_file, size: 15, color: subtextColor);
    } else if (chat.lastMessage.startsWith('📍')) {
      subtitlePrefix = Icon(Icons.location_on, size: 15, color: subtextColor);
    }

    return Container(
      color: isSelected
          ? AppColors.primary.withValues(alpha: 0.14)
          : Colors.transparent,
      child: ListTile(
        leading: Stack(
          children: [
            CircleAvatar(
              radius: 26.r,
              backgroundColor:
                  isDark ? AppColors.surfaceDark : Colors.grey.shade300,
              child: Icon(
                chat.isGroup ? Icons.groups : Icons.person,
                size: 30.r,
                color: subtextColor,
              ),
            ),
            if (isSelected)
              Positioned(
                bottom: 0,
                right: 0,
                child: CircleAvatar(
                  radius: 10.r,
                  backgroundColor: AppColors.primary,
                  child: const Icon(Icons.check, size: 14, color: Colors.white),
                ),
              )
            else if (chat.isOnline && !chat.isGroup)
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 13.r,
                  height: 13.r,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? AppColors.backgroundDark : Colors.white,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
        title: Text(
          chat.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.titleMedium.copyWith(
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Row(
          children: [
            subtitlePrefix,
            SizedBox(width: 4.w),
            Expanded(
              child: Text(
                chat.lastMessage,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMedium.copyWith(color: subtextColor),
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              chat.time,
              style: AppTextStyles.labelSmall.copyWith(
                color: chat.unreadCount > 0 ? AppColors.accent : subtextColor,
                fontWeight:
                    chat.unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            SizedBox(height: 4.h),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (chat.isMuted) ...[
                  Icon(Icons.volume_off, size: 15.r, color: subtextColor),
                  SizedBox(width: 4.w),
                ],
                if (chat.isPinned) ...[
                  Icon(Icons.push_pin, size: 15.r, color: subtextColor),
                  if (chat.unreadCount > 0) SizedBox(width: 4.w),
                ],
                if (chat.unreadCount > 0)
                  CircleAvatar(
                    radius: 10.r,
                    backgroundColor: AppColors.accent,
                    child: Text(
                      '${chat.unreadCount}',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10.sp,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        onLongPress: () {
          setState(() {
            _selectedChat = isSelected ? null : chat;
          });
        },
        onTap: () {
          if (_selectedChat != null) {
            setState(() => _selectedChat = null);
            return;
          }
          context.read<HomeCubit>().markAsRead(chat.id);
          Navigator.of(context).pushNamed(
            RoutesName.chat,
            arguments: {
              'chatId': chat.id,
              'contactName': chat.name,
              'contactAvatar': chat.avatar,
              'isOnline': chat.isOnline,
              'isMuted': chat.isMuted,
              'isGroup': chat.isGroup,
            },
          );
        },
      ),
    );
  }

  Widget? _buildFloatingActionButton() {
    switch (_tabController.index) {
      case 1:
        return FloatingActionButton(
          heroTag: 'fab_home_chats',
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          onPressed: () {
            Navigator.of(context).pushNamed(RoutesName.selectContact);
          },
          child: const Icon(Icons.chat),
        );
      case 2:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FloatingActionButton.small(
              heroTag: 'fab_status_text',
              backgroundColor: Colors.grey.shade200,
              foregroundColor: Colors.black87,
              elevation: 2,
              onPressed: () {
                Navigator.of(context).pushNamed(RoutesName.statusCreate);
              },
              child: const Icon(Icons.edit, size: 20),
            ),
            SizedBox(height: 12.h),
            FloatingActionButton(
              heroTag: 'fab_status_camera',
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              onPressed: () {
                Navigator.of(context).pushNamed(RoutesName.camera);
              },
              child: const Icon(Icons.camera_alt),
            ),
          ],
        );
      case 3:
        return FloatingActionButton(
          heroTag: 'fab_home_calls',
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          onPressed: _showNewCallBottomSheet,
          child: const Icon(Icons.add_call),
        );
      default:
        return null;
    }
  }
}
