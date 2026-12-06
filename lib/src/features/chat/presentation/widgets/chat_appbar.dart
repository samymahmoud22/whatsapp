import 'package:clone_whatsapp_round34/src/core/enums/app_enums.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/bloc/calls_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String contactName;
  final String contactAvatar;
  final bool isOnline;
  final bool isMuted;
  final bool isGroup;
  final bool isSearching;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onCloseSearch;
  final VoidCallback? onHeaderTap;
  final ValueChanged<String>? onMenuSelected;

  const ChatAppBar({
    super.key,
    this.contactName = 'Ahmed Ali',
    this.contactAvatar = '',
    this.isOnline = true,
    this.isMuted = false,
    this.isGroup = false,
    this.isSearching = false,
    this.searchController,
    this.onSearchChanged,
    this.onCloseSearch,
    this.onHeaderTap,
    this.onMenuSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isSearching) {
      return AppBar(
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.secondary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: onCloseSearch,
        ),
        title: TextField(
          controller: searchController,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search messages...',
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
          ),
          onChanged: onSearchChanged,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: onCloseSearch,
          ),
        ],
      );
    }

    return AppBar(
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.secondary,
      elevation: 0,
      leadingWidth: 38.w,
      leading: IconButton(
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () {
          if (Navigator.canPop(context)) {
            Navigator.of(context).pop();
          } else {
            Navigator.of(context).pushReplacementNamed(RoutesName.home);
          }
        },
      ),
      titleSpacing: 4.w,
      title: InkWell(
        onTap: onHeaderTap,
        borderRadius: BorderRadius.circular(8.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18.r,
                backgroundColor: Colors.white24,
                child: Icon(
                  isGroup ? Icons.groups : Icons.person,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            contactName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15.sp,
                            ),
                          ),
                        ),
                        SizedBox(width: 3.w),
                        const Icon(Icons.check_circle,
                            size: 13, color: AppColors.accent),
                        if (isMuted) ...[
                          SizedBox(width: 4.w),
                          const Icon(Icons.volume_off,
                              size: 13, color: Colors.white70),
                        ],
                      ],
                    ),
                    Text(
                      isGroup
                          ? "Tap here for group info"
                          : (isOnline ? "Online" : "Last seen recently"),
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
            ],
          ),
        ),
      ),
      actions: [
        IconButton(
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          icon: const Icon(Icons.videocam, color: Colors.white, size: 22),
          onPressed: () {
            try {
              context.read<CallsCubit>().logOutgoingCall(
                    callerName: contactName,
                    callType: CallType.video,
                  );
            } catch (_) {}
            Navigator.of(context).pushNamed(
              RoutesName.videoCalls,
              arguments: contactName,
            );
          },
        ),
        IconButton(
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          icon: const Icon(Icons.call, color: Colors.white, size: 20),
          onPressed: () {
            try {
              context.read<CallsCubit>().logOutgoingCall(
                    callerName: contactName,
                    callType: CallType.audio,
                  );
            } catch (_) {}
            Navigator.of(context).pushNamed(
              RoutesName.voiceCalls,
              arguments: contactName,
            );
          },
        ),
        PopupMenuButton<String>(
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          icon: const Icon(Icons.more_vert, color: Colors.white, size: 22),
          onSelected: onMenuSelected,
          itemBuilder: (context) => [
            PopupMenuItem(
                value: 'view_contact',
                child: Text(isGroup ? "Group info" : "View contact")),
            const PopupMenuItem(
                value: 'media', child: Text("Media, links, and docs")),
            const PopupMenuItem(value: 'search', child: Text("Search")),
            PopupMenuItem(
                value: 'mute',
                child: Text(
                    isMuted ? "Unmute notifications" : "Mute notifications")),
            const PopupMenuItem(value: 'wallpaper', child: Text("Wallpaper")),
            const PopupMenuItem(
                value: 'clear_chat', child: Text("Clear chat")),
          ],
        ),
        SizedBox(width: 4.w),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
