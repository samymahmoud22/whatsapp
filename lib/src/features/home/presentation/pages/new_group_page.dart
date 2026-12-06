import '../../../../core/widgets/unavailable_feature.dart';
import '../../../../core/config/backend_config.dart';
import 'start_conversation_page.dart';
import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/bloc/home_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NewGroupPage extends StatefulWidget {
  final bool isBroadcast;

  const NewGroupPage({super.key, this.isBroadcast = false});

  @override
  State<NewGroupPage> createState() => _NewGroupPageState();
}

class _NewGroupPageState extends State<NewGroupPage> {
  final List<Map<String, String>> _availableContacts = [
    {
      'id': '1',
      'name': 'Ahmed Ali',
      'about': 'Hey there! I am using WhatsApp.',
    },
    {
      'id': '2',
      'name': 'Sarah Connor',
      'about': 'Available',
    },
    {
      'id': '3',
      'name': 'Omar Tarek',
      'about': 'Flutter developer & Tech lover',
    },
    {
      'id': '4',
      'name': 'Mohamed Abouzaid',
      'about': 'Clean Architecture advocate',
    },
    {
      'id': '5',
      'name': 'Mariam Khaled',
      'about': 'At work',
    },
    {
      'id': '6',
      'name': 'Khaled Hassan',
      'about': 'In a meeting',
    },
    {
      'id': '7',
      'name': 'Nour Ibrahim',
      'about': 'Busy coding Flutter',
    },
  ];

  final Set<String> _selectedContactIds = {};
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleContact(String id) {
    setState(() {
      if (_selectedContactIds.contains(id)) {
        _selectedContactIds.remove(id);
      } else {
        _selectedContactIds.add(id);
      }
    });
  }

  void _openGroupDetailsDialog() {
    final groupNameController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
        final dialogBg = isDark ? AppColors.surfaceDark : Colors.white;
        final textColor =
            isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

        return AlertDialog(
          backgroundColor: dialogBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            widget.isBroadcast
                ? S.of(dialogContext).menu_new_broadcast
                : S.of(dialogContext).new_group_title,
            style: AppTextStyles.titleMedium.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Group Avatar Placeholder with Camera icon
              CircleAvatar(
                radius: 36.r,
                backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                child: Icon(
                  widget.isBroadcast ? Icons.campaign : Icons.camera_alt,
                  size: 32,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: 16.h),
              TextField(
                controller: groupNameController,
                autofocus: true,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: widget.isBroadcast
                      ? 'Broadcast list name...'
                      : S.of(dialogContext).type_group_subject,
                  hintStyle: TextStyle(
                    color: isDark ? Colors.white54 : Colors.grey,
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                "${_selectedContactIds.length} ${S.of(dialogContext).participants_selected}",
                style: AppTextStyles.labelSmall.copyWith(
                  color: isDark ? Colors.white60 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                S.of(dialogContext).cancel,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              onPressed: () async {
                final groupName = groupNameController.text.trim();
                if (groupName.isEmpty) return;

                Navigator.of(dialogContext).pop();

                final selectedNames = _availableContacts
                    .where((c) => _selectedContactIds.contains(c['id']))
                    .map((c) => c['name']!)
                    .toList();

                final newGroup = await context.read<HomeCubit>().createGroup(
                      groupName: groupName,
                      memberNames: selectedNames,
                      isBroadcast: widget.isBroadcast,
                    );

                if (mounted && newGroup != null) {
                  Navigator.of(context).pushReplacementNamed(
                    RoutesName.chat,
                    arguments: {
                      'chatId': newGroup.id,
                      'contactName': newGroup.name,
                      'contactAvatar': newGroup.avatar,
                      'isOnline': true,
                      'isGroup': !widget.isBroadcast,
                    },
                  );
                }
              },
              child: Text(S.of(dialogContext).create_group),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!BackendConfig.demoMode) {
      return widget.isBroadcast
          ? const UnavailableFeature()
          : const StartConversationPage(isGroup: true);
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final filteredContacts = _availableContacts.where((c) {
      if (_searchQuery.isEmpty) return true;
      return c['name']!.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    final selectedContacts = _availableContacts
        .where((c) => _selectedContactIds.contains(c['id']))
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.secondary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.isBroadcast
                  ? S.of(context).menu_new_broadcast
                  : S.of(context).new_group_title,
              style: AppTextStyles.titleMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              _selectedContactIds.isEmpty
                  ? S.of(context).add_participants
                  : "${_selectedContactIds.length} ${S.of(context).participants_selected}",
              style: AppTextStyles.labelSmall.copyWith(
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Selected contacts horizontal avatars list
          if (selectedContacts.isNotEmpty) ...[
            Container(
              height: 90.h,
              padding: EdgeInsets.symmetric(vertical: 8.h),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                  ),
                ),
              ),
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                scrollDirection: Axis.horizontal,
                itemCount: selectedContacts.length,
                separatorBuilder: (_, __) => SizedBox(width: 12.w),
                itemBuilder: (context, index) {
                  final contact = selectedContacts[index];
                  return Column(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 22.r,
                            backgroundColor: AppColors.primary,
                            child: Text(
                              contact['name']![0],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () => _toggleContact(contact['id']!),
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.grey,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(2),
                                child: const Icon(
                                  Icons.close,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      SizedBox(
                        width: 55.w,
                        child: Text(
                          contact['name']!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: subtextColor,
                            fontSize: 11.sp,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],

          // Search Box
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                hintText: S.of(context).search_hint,
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor:
                    isDark ? AppColors.surfaceDark : Colors.grey.shade100,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20.r),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (val) {
                setState(() => _searchQuery = val.trim());
              },
            ),
          ),

          // Contacts List
          Expanded(
            child: ListView.builder(
              itemCount: filteredContacts.length,
              itemBuilder: (context, index) {
                final contact = filteredContacts[index];
                final isSelected = _selectedContactIds.contains(contact['id']);

                return ListTile(
                  leading: Stack(
                    children: [
                      CircleAvatar(
                        radius: 24.r,
                        backgroundColor: isDark
                            ? AppColors.surfaceDark
                            : Colors.grey.shade300,
                        child: Text(
                          contact['name']![0],
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(2),
                            child: const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                  title: Text(
                    contact['name']!,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    contact['about']!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        AppTextStyles.bodyMedium.copyWith(color: subtextColor),
                  ),
                  trailing: Checkbox(
                    value: isSelected,
                    activeColor: AppColors.accent,
                    shape: const CircleBorder(),
                    onChanged: (_) => _toggleContact(contact['id']!),
                  ),
                  onTap: () => _toggleContact(contact['id']!),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _selectedContactIds.isNotEmpty
          ? FloatingActionButton(
              heroTag: 'fab_new_group',
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              onPressed: _openGroupDetailsDialog,
              child:
                  Icon(widget.isBroadcast ? Icons.check : Icons.arrow_forward),
            )
          : null,
    );
  }
}
