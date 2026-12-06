import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/enums/app_enums.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/bloc/calls_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/bloc/home_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ContactInfoPage extends StatefulWidget {
  final Map<String, dynamic>? arguments;

  const ContactInfoPage({super.key, this.arguments});

  @override
  State<ContactInfoPage> createState() => _ContactInfoPageState();
}

class _ContactInfoPageState extends State<ContactInfoPage> {
  late bool _isMuted;
  bool _isBlocked = false;
  String _disappearingTimer = 'Off';

  @override
  void initState() {
    super.initState();
    _isMuted = widget.arguments?['isMuted'] as bool? ?? false;
  }

  void _showEncryptionDialog() {
    final name = widget.arguments?['contactName'] as String? ?? 'Contact';
    showDialog(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lock, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Security code'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.qr_code_2, size: 120, color: AppColors.primary),
            SizedBox(height: 12.h),
            const Text(
              '48291  05934  82710  49582\n19283  74650  91827  36455\n64738  29104  58392  01928',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'monospace', fontSize: 13),
            ),
            SizedBox(height: 12.h),
            Text(
              'Messages and calls with $name are end-to-end encrypted.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.sp, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dlgCtx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showDisappearingDialog() {
    final options = ['24 hours', '7 days', '90 days', 'Off'];
    showDialog(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: const Text('Disappearing messages'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options
              .map(
                (opt) => ListTile(
                  title: Text(opt),
                  trailing: Icon(
                    _disappearingTimer == opt
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: AppColors.primary,
                  ),
                  onTap: () {
                    setState(() => _disappearingTimer = opt);
                    Navigator.of(dlgCtx).pop();
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatId = widget.arguments?['chatId'] as String? ?? '1';
    final name = widget.arguments?['contactName'] as String? ?? 'Ahmed Ali';
    final isOnline = widget.arguments?['isOnline'] as bool? ?? true;
    final isGroup = widget.arguments?['isGroup'] as bool? ?? false;
    final mediaMessages =
        (widget.arguments?['mediaCount'] as int?) ?? 4;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final dividerBg = isDark ? Colors.black26 : Colors.grey.shade100;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.secondary,
        title: Text(isGroup ? 'Group info' : 'Contact info'),
      ),
      body: ListView(
        children: [
          Container(
            color: cardBg,
            padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 16.w),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 56.r,
                  backgroundColor:
                      isDark ? AppColors.backgroundDark : Colors.grey.shade300,
                  child: Icon(
                    isGroup ? Icons.groups : Icons.person,
                    size: 64.r,
                    color: subtextColor,
                  ),
                ),
                SizedBox(height: 14.h),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  isGroup
                      ? 'Group • 18 participants'
                      : '+20 100 123 4567 • ${isOnline ? "Online" : "Last seen today"}',
                  style: AppTextStyles.bodyMedium.copyWith(color: subtextColor),
                ),
                SizedBox(height: 20.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildQuickAction(
                      icon: Icons.call,
                      label: 'Audio',
                      onTap: () {
                        context.read<CallsCubit>().logOutgoingCall(
                              callerName: name,
                              callType: CallType.audio,
                            );
                        Navigator.of(context).pushNamed(
                          RoutesName.voiceCalls,
                          arguments: name,
                        );
                      },
                    ),
                    _buildQuickAction(
                      icon: Icons.videocam,
                      label: 'Video',
                      onTap: () {
                        context.read<CallsCubit>().logOutgoingCall(
                              callerName: name,
                              callType: CallType.video,
                            );
                        Navigator.of(context).pushNamed(
                          RoutesName.videoCalls,
                          arguments: name,
                        );
                      },
                    ),
                    _buildQuickAction(
                      icon: Icons.search,
                      label: 'Search',
                      onTap: () => Navigator.of(context).pop('search'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(height: 8.h, color: dividerBg),
          Container(
            color: cardBg,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isGroup
                      ? 'Official Flutter Developers community & architecture discussions.'
                      : 'Hey there! I am using WhatsApp.',
                  style: AppTextStyles.bodyLarge.copyWith(color: textColor),
                ),
                SizedBox(height: 4.h),
                Text(
                  'October 14, 2026',
                  style: AppTextStyles.labelSmall.copyWith(color: subtextColor),
                ),
              ],
            ),
          ),
          Container(height: 8.h, color: dividerBg),
          Container(
            color: cardBg,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.photo_library_outlined, color: subtextColor),
                  title: Text('Media, links, and docs',
                      style: AppTextStyles.titleMedium.copyWith(color: textColor)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$mediaMessages',
                          style: TextStyle(color: subtextColor)),
                      Icon(Icons.chevron_right, color: subtextColor),
                    ],
                  ),
                  onTap: () => Navigator.of(context).pop('media'),
                ),
                ListTile(
                  leading: Icon(Icons.star_outline, color: subtextColor),
                  title: Text(S.of(context).menu_starred_messages,
                      style: AppTextStyles.titleMedium.copyWith(color: textColor)),
                  trailing: Icon(Icons.chevron_right, color: subtextColor),
                  onTap: () =>
                      Navigator.of(context).pushNamed(RoutesName.starredMessages),
                ),
              ],
            ),
          ),
          Container(height: 8.h, color: dividerBg),
          Container(
            color: cardBg,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(Icons.notifications_none, color: subtextColor),
                  title: Text('Mute notifications',
                      style: AppTextStyles.titleMedium.copyWith(color: textColor)),
                  value: _isMuted,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) async {
                    setState(() => _isMuted = v);
                    await context.read<HomeCubit>().toggleMuteChat(chatId);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.av_timer, color: subtextColor),
                  title: Text('Disappearing messages',
                      style: AppTextStyles.titleMedium.copyWith(color: textColor)),
                  subtitle: Text(_disappearingTimer,
                      style: AppTextStyles.labelSmall
                          .copyWith(color: subtextColor)),
                  onTap: _showDisappearingDialog,
                ),
                ListTile(
                  leading: Icon(Icons.lock_outline, color: subtextColor),
                  title: Text('Encryption',
                      style: AppTextStyles.titleMedium.copyWith(color: textColor)),
                  subtitle: Text(
                    'Messages and calls are end-to-end encrypted. Tap to verify.',
                    style:
                        AppTextStyles.labelSmall.copyWith(color: subtextColor),
                  ),
                  onTap: _showEncryptionDialog,
                ),
              ],
            ),
          ),
          Container(height: 8.h, color: dividerBg),
          Container(
            color: cardBg,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.block, color: AppColors.error),
                  title: Text(
                    _isBlocked ? 'Unblock $name' : 'Block $name',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    setState(() => _isBlocked = !_isBlocked);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.thumb_down_alt_outlined,
                      color: AppColors.error),
                  title: Text(
                    'Report $name',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (dlgCtx) => AlertDialog(
                        title: Text('Report $name?'),
                        content: const Text(
                            'The last 5 messages from this contact will be forwarded to WhatsApp.'),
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
                            onPressed: () => Navigator.of(dlgCtx).pop(),
                            child: const Text('Report'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        width: 88.w,
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withValues(alpha: 0.25)),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            SizedBox(height: 4.h),
            Text(
              label,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
