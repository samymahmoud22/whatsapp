import 'dart:async';
import 'dart:io';
import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/di/service_locator.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/repositories/repositories.dart';
import 'package:clone_whatsapp_round34/src/features/status/domain/entities/entities.dart';
import 'package:clone_whatsapp_round34/src/features/status/domain/repositories/repositories.dart';
import 'package:clone_whatsapp_round34/src/features/status/presentation/bloc/status_cubit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StatusViewPage extends StatefulWidget {
  final UserStatusEntity? status;
  final List<UserStatusEntity>? allStatuses;
  final int initialIndex;

  const StatusViewPage({
    super.key,
    this.status,
    this.allStatuses,
    this.initialIndex = 0,
  });

  @override
  State<StatusViewPage> createState() => _StatusViewPageState();
}

class _StatusViewPageState extends State<StatusViewPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  int _currentStoryIndex = 0;
  int _currentUserIndex = 0;
  List<UserStatusEntity> _users = [];
  bool _isPaused = false;
  final TextEditingController _replyController = TextEditingController();

  UserStatusEntity get _currentUser {
    if (_users.isNotEmpty &&
        _currentUserIndex >= 0 &&
        _currentUserIndex < _users.length) {
      return _users[_currentUserIndex];
    }
    return widget.status ??
        const UserStatusEntity(
          id: '1',
          userName: 'User',
          userAvatar: '',
          lastUpdated: 'Just now',
          stories: [
            StatusStoryItemEntity(
              id: '1',
              text: 'Hello from WhatsApp Status!',
              timestamp: 'Just now',
              colorValue: 0xFF00A884,
            )
          ],
        );
  }

  @override
  void initState() {
    super.initState();
    _initUsersList();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );

    _animController.addStatusListener((animStatus) {
      if (animStatus == AnimationStatus.completed) {
        _nextStory();
      }
    });

    _animController.forward();
  }

  void _initUsersList() {
    if (widget.allStatuses != null && widget.allStatuses!.isNotEmpty) {
      _users = List.from(widget.allStatuses!);
      _currentUserIndex = widget.initialIndex.clamp(0, _users.length - 1);
    } else if (widget.status != null) {
      _users = [widget.status!];
      _currentUserIndex = 0;
    } else {
      _users = [
        const UserStatusEntity(
          id: '1',
          userName: 'User',
          userAvatar: '',
          lastUpdated: 'Just now',
          stories: [
            StatusStoryItemEntity(
              id: '1',
              text: 'Hello from WhatsApp Status!',
              timestamp: 'Just now',
              colorValue: 0xFF00A884,
            )
          ],
        )
      ];
      _currentUserIndex = 0;
    }

    if (_users.length <= 1) {
      _fetchOtherStatuses();
    }
  }

  Future<void> _fetchOtherStatuses() async {
    try {
      final res = await sl<StatusRepository>().getStatuses();
      res.fold((_) {}, (list) {
        if (!mounted) return;
        final validList = list.where((u) => u.stories.isNotEmpty).toList();
        if (validList.isNotEmpty) {
          setState(() {
            final currentId = _currentUser.id;
            _users = validList;
            final foundIdx = _users.indexWhere((u) => u.id == currentId);
            _currentUserIndex = foundIdx >= 0 ? foundIdx : 0;
          });
        }
      });
    } catch (_) {}
  }

  void _nextStory() {
    _resume();
    final stories = _currentUser.stories;
    if (_currentStoryIndex < stories.length - 1) {
      setState(() {
        _currentStoryIndex++;
      });
      _animController.reset();
      _animController.forward();
    } else {
      _nextUser();
    }
  }

  void _nextUser() {
    _resume();
    if (_currentUserIndex < _users.length - 1) {
      setState(() {
        _currentUserIndex++;
        _currentStoryIndex = 0;
      });
      sl<StatusRepository>().markAsViewed(_currentUser.id);
      _animController.reset();
      _animController.forward();
    } else {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }
    }
  }

  void _prevStory() {
    _resume();
    if (_currentStoryIndex > 0) {
      setState(() {
        _currentStoryIndex--;
      });
      _animController.reset();
      _animController.forward();
    } else {
      _prevUser();
    }
  }

  void _prevUser() {
    _resume();
    if (_currentUserIndex > 0) {
      setState(() {
        _currentUserIndex--;
        final prevStories = _currentUser.stories;
        _currentStoryIndex =
            prevStories.isNotEmpty ? prevStories.length - 1 : 0;
      });
      _animController.reset();
      _animController.forward();
    } else {
      _animController.reset();
      _animController.forward();
    }
  }

  void _pause() {
    if (!_isPaused) {
      _animController.stop();
      setState(() => _isPaused = true);
    }
  }

  void _resume() {
    if (_isPaused) {
      _animController.forward();
      setState(() => _isPaused = false);
    }
  }

  Future<void> _sendStatusReply(String replyText) async {
    final text = replyText.trim();
    if (text.isEmpty) return;
    _pause();

    HapticFeedback.lightImpact();

    final currentStory = _currentUser.stories.isNotEmpty
        ? _currentUser.stories[_currentStoryIndex]
        : null;

    final homeRepo = sl<HomeRepository>();
    final chatsResult = await homeRepo.getChats();
    String targetChatId = '1';

    chatsResult.fold((_) {}, (chats) {
      for (final c in chats) {
        if (c.name.toLowerCase().contains(_currentUser.userName.toLowerCase()) ||
            _currentUser.userName.toLowerCase().contains(c.name.toLowerCase())) {
          targetChatId = c.id;
          return;
        }
      }
      if (chats.isNotEmpty) {
        targetChatId = chats.first.id;
      }
    });

    final now = DateTime.now();
    final hour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final period = now.hour >= 12 ? 'PM' : 'AM';
    final minute = now.minute.toString().padLeft(2, '0');
    final timeStr = '$hour:$minute $period';

    final replyMsg = {
      "id": now.millisecondsSinceEpoch.toString(),
      "msg": text,
      "isMe": true,
      "time": timeStr,
      "isStarred": false,
      "isPinned": false,
      "reaction": null,
      "replyTo": {
        "isStatus": true,
        "statusText": currentStory?.text ?? "Status update",
        "statusColor": currentStory?.colorValue ?? 0xFF00A884,
        "statusUser": _currentUser.userName,
      },
    };

    await homeRepo.addMessage(targetChatId, replyMsg);
    _replyController.clear();

    if (mounted) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _resume();
      });
    }
  }

  void _showViewersSheet(BuildContext context, StatusStoryItemEntity story) {
    _pause();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              decoration: const BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.visibility_outlined, color: Colors.white),
                  SizedBox(width: 8.w),
                  Text(
                    'Viewed by ${story.viewedBy.length}',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.white),
                    tooltip: 'Delete status',
                    onPressed: () async {
                      Navigator.of(sheetCtx).pop();
                      await _deleteCurrentStory(story.id);
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            if (story.viewedBy.isEmpty)
              Padding(
                padding: EdgeInsets.all(24.h),
                child: Text(
                  'No views yet',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: story.viewedBy.length,
                  itemBuilder: (_, idx) {
                    final entry = story.viewedBy[idx];
                    final parts = entry.split('•');
                    final name = parts.first.trim();
                    final timeAgo =
                        parts.length > 1 ? parts[1].trim() : 'Recently';
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.15),
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'U',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        name,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: Text(
                        timeAgo,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12.sp,
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    ).whenComplete(() {
      if (mounted) _resume();
    });
  }

  Future<void> _deleteCurrentStory(String storyId) async {
    _pause();
    try {
      await context.read<StatusCubit>().deleteMyStory(storyId);
      if (!mounted) return;
      final remaining = List<StatusStoryItemEntity>.from(_currentUser.stories)
        ..removeWhere((s) => s.id == storyId);
      if (remaining.isEmpty) {
        if (Navigator.canPop(context)) {
          Navigator.of(context).pop();
        }
        return;
      }
      setState(() {
        _users[_currentUserIndex] = UserStatusEntity(
          id: _currentUser.id,
          userName: _currentUser.userName,
          userAvatar: _currentUser.userAvatar,
          isMyStatus: _currentUser.isMyStatus,
          stories: remaining,
          lastUpdated: remaining.last.timestamp,
          isViewed: _currentUser.isViewed,
        );
        if (_currentStoryIndex >= remaining.length) {
          _currentStoryIndex = remaining.length - 1;
        }
      });
      _animController.reset();
      _animController.forward();
      _isPaused = false;
    } catch (_) {
      if (mounted) _resume();
    }
  }

  Widget _buildStoryContent(StatusStoryItemEntity? currentStory) {
    if (currentStory == null) return const SizedBox.shrink();
    if (currentStory.mediaUrl.isNotEmpty) {
      final path = currentStory.mediaUrl;
      Widget image = const SizedBox.shrink();
      bool isLocal = false;
      try {
        if (!kIsWeb && File(path).existsSync()) {
          image = Image.file(
            File(path),
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
          );
          isLocal = true;
        }
      } catch (_) {}

      if (!isLocal) {
        if (path.startsWith('assets/')) {
          image = Image.asset(
            path,
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.photo,
              color: Colors.white54,
              size: 80,
            ),
          );
        } else {
          final url = path.startsWith('http')
              ? path
              : 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&q=80';
          image = Image.network(
            url,
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.photo,
              color: Colors.white54,
              size: 80,
            ),
          );
        }
      }

      return Stack(
        fit: StackFit.expand,
        children: [
          Center(child: image),
          if (currentStory.text.isNotEmpty)
            Positioned(
              bottom: 110.h,
              left: 0,
              right: 0,
              child: Container(
                color: Colors.black54,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                child: Text(
                  currentStory.text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Text(
          currentStory.text,
          textAlign: TextAlign.center,
          style: AppTextStyles.headlineLarge.copyWith(
            color: Colors.white,
            fontSize: 25.sp,
            fontWeight: FontWeight.bold,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stories = _currentUser.stories;
    final safeIdx = stories.isNotEmpty
        ? _currentStoryIndex.clamp(0, stories.length - 1)
        : 0;
    final currentStory = stories.isNotEmpty ? stories[safeIdx] : null;

    final bgColor = currentStory != null
        ? Color(currentStory.colorValue)
        : AppColors.primary;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: (details) {
            final vx = details.primaryVelocity ?? 0;
            if (vx < -200) {
              _nextUser();
            } else if (vx > 200) {
              _prevUser();
            }
          },
          onVerticalDragEnd: (details) {
            final vy = details.primaryVelocity ?? 0;
            if (vy > 250) {
              if (Navigator.canPop(context)) {
                Navigator.of(context).pop();
              }
            } else if (vy < -250 &&
                _currentUser.isMyStatus &&
                currentStory != null) {
              _showViewersSheet(context, currentStory);
            }
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Instant Tap Flip Zones (Left 40% = Previous, Right 60% = Next)
              Positioned.fill(
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _prevStory,
                        onLongPressStart: (_) => _pause(),
                        onLongPressEnd: (_) => _resume(),
                      ),
                    ),
                    Expanded(
                      flex: 6,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _nextStory,
                        onLongPressStart: (_) => _pause(),
                        onLongPressEnd: (_) => _resume(),
                      ),
                    ),
                  ],
                ),
              ),

              // Story Content in Center (IgnorePointer so taps fall through)
              IgnorePointer(
                child: _buildStoryContent(currentStory),
              ),

              // Top Bars: Segmented Progress Bars & User Info
              Positioned(
                top: 8.h,
                left: 12.w,
                right: 12.w,
                child: Column(
                  children: [
                    Row(
                      children: List.generate(stories.length, (index) {
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.w),
                            child: AnimatedBuilder(
                              animation: _animController,
                              builder: (context, _) {
                                double value = 0.0;
                                if (index < safeIdx) {
                                  value = 1.0;
                                } else if (index == safeIdx) {
                                  value = _animController.value;
                                }
                                return LinearProgressIndicator(
                                  value: value,
                                  backgroundColor: Colors.white30,
                                  valueColor: const AlwaysStoppedAnimation(
                                      Colors.white),
                                  minHeight: 3.h,
                                );
                              },
                            ),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 12.h),

                    // User Header
                    Row(
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () {
                            if (Navigator.canPop(context)) {
                              Navigator.of(context).pop();
                            }
                          },
                        ),
                        SizedBox(width: 8.w),
                        CircleAvatar(
                          radius: 18.r,
                          backgroundColor: Colors.white24,
                          child: const Icon(Icons.person, color: Colors.white),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _currentUser.userName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16.sp,
                                ),
                              ),
                              Text(
                                currentStory?.timestamp ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: Colors.white70,
                                  fontSize: 11.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, color: Colors.white),
                          onOpened: _pause,
                          onCanceled: _resume,
                          onSelected: (val) async {
                            _resume();
                            if (val == 'delete' && currentStory != null) {
                              await _deleteCurrentStory(currentStory.id);
                            } else if (val == 'viewers' &&
                                currentStory != null) {
                              _showViewersSheet(context, currentStory);
                            } else if (val == 'mute') {
                              if (mounted && Navigator.canPop(context)) {
                                Navigator.of(context).pop();
                              }
                            }
                          },
                          itemBuilder: (_) => [
                            if (_currentUser.isMyStatus) ...[
                              const PopupMenuItem(
                                value: 'viewers',
                                child: Text('Viewed by'),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text(
                                  'Delete',
                                  style: TextStyle(color: AppColors.error),
                                ),
                              ),
                            ] else
                              const PopupMenuItem(
                                value: 'mute',
                                child: Text('Mute status updates'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Bottom Viewers Eye Bar (My Status) OR Reply & Emoji Bar
              if (_currentUser.isMyStatus && currentStory != null)
                Positioned(
                  bottom: 16.h,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: InkWell(
                      onTap: () => _showViewersSheet(context, currentStory),
                      borderRadius: BorderRadius.circular(24.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 18.w, vertical: 8.h),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(24.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.keyboard_arrow_up,
                                color: Colors.white),
                            SizedBox(width: 6.w),
                            const Icon(Icons.visibility_outlined,
                                color: Colors.white, size: 18),
                            SizedBox(width: 6.w),
                            Text(
                              '${currentStory.viewedBy.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              else
                Positioned(
                  bottom: 12.h,
                  left: 12.w,
                  right: 12.w,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Floating Quick Reaction Emojis
                      Container(
                        margin: EdgeInsets.only(bottom: 8.h),
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(24.r),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            '❤️',
                            '😂',
                            '😮',
                            '😢',
                            '🙏',
                            '👏',
                            '🎉',
                            '🔥'
                          ].map((emoji) {
                            return GestureDetector(
                              onTap: () => _sendStatusReply(emoji),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 4.w, vertical: 2.h),
                                child: Text(
                                  emoji,
                                  style: TextStyle(fontSize: 22.sp),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      // Reply Input Field & Send Button
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _replyController,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w500,
                              ),
                              cursorColor: AppColors.primary,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.black.withValues(alpha: 0.6),
                                hintText: S.of(context).reply,
                                hintStyle:
                                    const TextStyle(color: Colors.white60),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24.r),
                                  borderSide: const BorderSide(
                                      color: Colors.white30, width: 1),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24.r),
                                  borderSide: const BorderSide(
                                      color: Colors.white30, width: 1),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24.r),
                                  borderSide: const BorderSide(
                                      color: AppColors.primary, width: 1.5),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16.w, vertical: 10.h),
                              ),
                              onTap: _pause,
                              onSubmitted: (val) {
                                _sendStatusReply(val);
                              },
                            ),
                          ),
                          SizedBox(width: 8.w),
                          CircleAvatar(
                            radius: 22.r,
                            backgroundColor: AppColors.primary,
                            child: IconButton(
                              icon: const Icon(Icons.send,
                                  color: Colors.white, size: 20),
                              onPressed: () {
                                _sendStatusReply(_replyController.text);
                              },
                            ),
                          ),
                        ],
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
}
