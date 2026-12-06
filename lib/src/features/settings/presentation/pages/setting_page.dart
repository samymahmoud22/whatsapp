import 'dart:io';
import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/di/service_locator.dart';
import 'package:clone_whatsapp_round34/src/core/localization/language_cubit.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/services/session_manager.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/core/theme/theme_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/profile/presentation/bloc/profile_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  ImageProvider? _resolveAvatar(String path) {
    if (path.isEmpty) return null;
    if (path.startsWith('http')) return NetworkImage(path);
    if (path.startsWith('assets/')) return AssetImage(path);
    try {
      if (!kIsWeb && File(path).existsSync()) {
        return FileImage(File(path));
      }
    } catch (_) {}
    return null;
  }

  void _showQrCodeDialog(BuildContext context, String name, String phone) {
    showDialog(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 28.r,
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              child: const Icon(Icons.person,
                  color: AppColors.primary, size: 32),
            ),
            SizedBox(height: 8.h),
            Text(
              name,
              style: AppTextStyles.titleMedium
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              'WhatsApp contact',
              style:
                  AppTextStyles.labelSmall.copyWith(color: Colors.grey.shade600),
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Icon(Icons.qr_code_2,
                  size: 160, color: Colors.black87),
            ),
            SizedBox(height: 12.h),
            Text(
              'Your QR code is private. Share it to let others add you on WhatsApp ($phone).',
              textAlign: TextAlign.center,
              style: AppTextStyles.labelSmall.copyWith(color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(
                ClipboardData(text: 'https://wa.me/${phone.replaceAll(RegExp(r"[^0-9]"), "")}'),
              );
              Navigator.of(dlgCtx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Contact link copied'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
            child: const Text('Share link'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dlgCtx).pop(),
            child: Text(S.of(context).cancel),
          ),
        ],
      ),
    );
  }

  void _showAccountSheet(BuildContext context) {
    final session = sl<SessionManager>();
    bool securityNotif = session.getBoolSetting('security_notifications');
    bool twoStep = session.getBoolSetting('two_step', defaultValue: false);

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (_, setModalState) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Text(
                  S.of(context).settings_account,
                  style: AppTextStyles.titleLarge
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.security, color: AppColors.primary),
                title: const Text('Security notifications'),
                subtitle: const Text(
                    'Show security notifications when codes change'),
                activeThumbColor: AppColors.primary,
                value: securityNotif,
                onChanged: (val) async {
                  await session.setBoolSetting('security_notifications', val);
                  setModalState(() => securityNotif = val);
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.pin, color: AppColors.primary),
                title: const Text('Two-step verification'),
                subtitle: const Text('Add a PIN for extra security'),
                activeThumbColor: AppColors.primary,
                value: twoStep,
                onChanged: (val) async {
                  await session.setBoolSetting('two_step', val);
                  setModalState(() => twoStep = val);
                },
              ),
              ListTile(
                leading: const Icon(Icons.phonelink_setup,
                    color: AppColors.primary),
                title: const Text('Change number'),
                subtitle: Text('Current: ${session.userPhone}'),
                onTap: () => Navigator.of(sheetCtx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPrivacySheet(BuildContext context) {
    final session = sl<SessionManager>();
    bool readReceipts = session.getBoolSetting('read_receipts');
    bool lastSeenOnline = session.getBoolSetting('last_seen_everyone');
    bool appLock = session.isFingerprintEnabled;

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (_, setModalState) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Text(
                  S.of(context).settings_privacy,
                  style: AppTextStyles.titleLarge
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary:
                    const Icon(Icons.visibility, color: AppColors.primary),
                title: const Text('Last seen and online'),
                subtitle: Text(lastSeenOnline ? 'Everyone' : 'Nobody'),
                activeThumbColor: AppColors.primary,
                value: lastSeenOnline,
                onChanged: (val) async {
                  await session.setBoolSetting('last_seen_everyone', val);
                  setModalState(() => lastSeenOnline = val);
                },
              ),
              SwitchListTile(
                secondary:
                    const Icon(Icons.done_all, color: AppColors.primary),
                title: const Text('Read receipts'),
                subtitle: const Text('Show blue ticks when you read messages'),
                activeThumbColor: AppColors.primary,
                value: readReceipts,
                onChanged: (val) async {
                  await session.setBoolSetting('read_receipts', val);
                  setModalState(() => readReceipts = val);
                },
              ),
              SwitchListTile(
                secondary:
                    const Icon(Icons.fingerprint, color: AppColors.primary),
                title: const Text('Fingerprint / App lock'),
                subtitle: const Text('Unlock with fingerprint when opening'),
                activeThumbColor: AppColors.primary,
                value: appLock,
                onChanged: (val) async {
                  await session.setFingerprintEnabled(val);
                  setModalState(() => appLock = val);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotificationsSheet(BuildContext context) {
    final session = sl<SessionManager>();
    bool convTones = session.getBoolSetting('conversation_tones');
    bool highPriority = session.getBoolSetting('high_priority_notifs');

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (_, setModalState) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Text(
                  S.of(context).settings_notifications,
                  style: AppTextStyles.titleLarge
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary:
                    const Icon(Icons.music_note, color: AppColors.primary),
                title: const Text('Conversation tones'),
                subtitle: const Text(
                    'Play sounds for incoming and outgoing messages'),
                activeThumbColor: AppColors.primary,
                value: convTones,
                onChanged: (val) async {
                  await session.setBoolSetting('conversation_tones', val);
                  setModalState(() => convTones = val);
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.notifications_active,
                    color: AppColors.primary),
                title: const Text('Use high priority notifications'),
                subtitle: const Text(
                    'Show previews of notifications at the top of the screen'),
                activeThumbColor: AppColors.primary,
                value: highPriority,
                onChanged: (val) async {
                  await session.setBoolSetting('high_priority_notifs', val);
                  setModalState(() => highPriority = val);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStorageSheet(BuildContext context) {
    final session = sl<SessionManager>();
    bool autoDownloadWifi = session.getBoolSetting('auto_download_wifi');

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (_, setModalState) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Text(
                  S.of(context).settings_storage,
                  style: AppTextStyles.titleLarge
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 1),
              const ListTile(
                leading: Icon(Icons.folder_outlined, color: AppColors.primary),
                title: Text('Manage storage'),
                subtitle: Text('142 MB used by WhatsApp media & chats'),
              ),
              const ListTile(
                leading: Icon(Icons.data_usage, color: AppColors.primary),
                title: Text('Network usage'),
                subtitle: Text('48.2 MB sent • 196.4 MB received'),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.wifi, color: AppColors.primary),
                title: const Text('Media auto-download on Wi-Fi'),
                activeThumbColor: AppColors.primary,
                value: autoDownloadWifi,
                onChanged: (val) async {
                  await session.setBoolSetting('auto_download_wifi', val);
                  setModalState(() => autoDownloadWifi = val);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: const Text('WhatsApp'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version 2.26.20'),
            SizedBox(height: 8),
            Text(
              'Clean Architecture Flutter simulation with end-to-end encrypted UI, calls, statuses, media sharing, and multi-language support.',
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

  void _showThemeDialog(BuildContext context) {
    final currentMode = context.read<ThemeCubit>().state;
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text(S.of(context).theme_title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(S.of(context).theme_system),
                trailing: Icon(
                  currentMode == ThemeMode.system
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: AppColors.primary,
                ),
                onTap: () {
                  context.read<ThemeCubit>().setThemeMode(ThemeMode.system);
                  Navigator.of(dialogCtx).pop();
                },
              ),
              ListTile(
                title: Text(S.of(context).theme_light),
                trailing: Icon(
                  currentMode == ThemeMode.light
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: AppColors.primary,
                ),
                onTap: () {
                  context.read<ThemeCubit>().setThemeMode(ThemeMode.light);
                  Navigator.of(dialogCtx).pop();
                },
              ),
              ListTile(
                title: Text(S.of(context).theme_dark),
                trailing: Icon(
                  currentMode == ThemeMode.dark
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: AppColors.primary,
                ),
                onTap: () {
                  context.read<ThemeCubit>().setThemeMode(ThemeMode.dark);
                  Navigator.of(dialogCtx).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLanguageBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (bottomSheetContext) {
        final currentLocale =
            context.read<LanguageCubit>().state.languageCode;

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  S.of(context).settings_app_language,
                  style: AppTextStyles.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 12.h),
                ListTile(
                  title: const Text('English'),
                  trailing: Icon(
                    currentLocale == 'en'
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: AppColors.primary,
                  ),
                  onTap: () {
                    context.read<LanguageCubit>().setLanguage('en');
                    Navigator.of(bottomSheetContext).pop();
                  },
                ),
                ListTile(
                  title: const Text('العربية (Arabic)'),
                  trailing: Icon(
                    currentLocale == 'ar'
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: AppColors.primary,
                  ),
                  onTap: () {
                    context.read<LanguageCubit>().setLanguage('ar');
                    Navigator.of(bottomSheetContext).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final currentLang =
        context.watch<LanguageCubit>().state.languageCode == 'ar'
            ? 'العربية'
            : 'English';

    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).menu_settings),
      ),
      body: ListView(
        children: [
          // User Profile Card
          BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, state) {
              final avatarImg = _resolveAvatar(state.user.avatar);
              return ListTile(
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                leading: CircleAvatar(
                  radius: 30.r,
                  backgroundColor:
                      isDark ? AppColors.surfaceDark : Colors.grey.shade300,
                  backgroundImage: avatarImg,
                  child: avatarImg == null
                      ? Icon(Icons.person, size: 36.r, color: subtextColor)
                      : null,
                ),
                title: Text(
                  state.user.name,
                  style: AppTextStyles.titleLarge.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  state.user.bio,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      AppTextStyles.bodyMedium.copyWith(color: subtextColor),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.qr_code, color: AppColors.primary),
                  onPressed: () => _showQrCodeDialog(
                    context,
                    state.user.name,
                    state.user.phone,
                  ),
                ),
                onTap: () {
                  Navigator.of(context).pushNamed(RoutesName.profile);
                },
              );
            },
          ),

          const Divider(),

          // Account
          ListTile(
            leading: const Icon(Icons.key, color: AppColors.primary),
            title: Text(S.of(context).settings_account,
                style: AppTextStyles.titleMedium.copyWith(color: textColor)),
            subtitle: Text(S.of(context).settings_account_sub,
                style: AppTextStyles.labelSmall.copyWith(color: subtextColor)),
            onTap: () => _showAccountSheet(context),
          ),

          // Privacy
          ListTile(
            leading: const Icon(Icons.lock, color: AppColors.primary),
            title: Text(S.of(context).settings_privacy,
                style: AppTextStyles.titleMedium.copyWith(color: textColor)),
            subtitle: Text(S.of(context).settings_privacy_sub,
                style: AppTextStyles.labelSmall.copyWith(color: subtextColor)),
            onTap: () => _showPrivacySheet(context),
          ),

          // Chats
          ListTile(
            leading: const Icon(Icons.chat, color: AppColors.primary),
            title: Text(S.of(context).settings_chats,
                style: AppTextStyles.titleMedium.copyWith(color: textColor)),
            subtitle: Text(S.of(context).settings_chats_sub,
                style: AppTextStyles.labelSmall.copyWith(color: subtextColor)),
            onTap: () => _showThemeDialog(context),
          ),

          // Notifications
          ListTile(
            leading:
                const Icon(Icons.notifications, color: AppColors.primary),
            title: Text(S.of(context).settings_notifications,
                style: AppTextStyles.titleMedium.copyWith(color: textColor)),
            subtitle: Text(S.of(context).settings_notifications_sub,
                style: AppTextStyles.labelSmall.copyWith(color: subtextColor)),
            onTap: () => _showNotificationsSheet(context),
          ),

          // Storage and data
          ListTile(
            leading: const Icon(Icons.data_usage, color: AppColors.primary),
            title: Text(S.of(context).settings_storage,
                style: AppTextStyles.titleMedium.copyWith(color: textColor)),
            subtitle: Text(S.of(context).settings_storage_sub,
                style: AppTextStyles.labelSmall.copyWith(color: subtextColor)),
            onTap: () => _showStorageSheet(context),
          ),

          // App language
          ListTile(
            leading: const Icon(Icons.language, color: AppColors.primary),
            title: Text(S.of(context).settings_app_language,
                style: AppTextStyles.titleMedium.copyWith(color: textColor)),
            subtitle: Text(currentLang,
                style: AppTextStyles.labelSmall.copyWith(color: subtextColor)),
            onTap: () => _showLanguageBottomSheet(context),
          ),

          // Help
          ListTile(
            leading: const Icon(Icons.help_outline, color: AppColors.primary),
            title: Text(S.of(context).settings_help,
                style: AppTextStyles.titleMedium.copyWith(color: textColor)),
            subtitle: Text(S.of(context).settings_help_sub,
                style: AppTextStyles.labelSmall.copyWith(color: subtextColor)),
            onTap: () => _showHelpDialog(context),
          ),

          // Invite
          ListTile(
            leading: const Icon(Icons.people, color: AppColors.primary),
            title: Text(S.of(context).settings_invite,
                style: AppTextStyles.titleMedium.copyWith(color: textColor)),
            onTap: () {
              Clipboard.setData(const ClipboardData(
                  text: 'Let\'s chat on WhatsApp! https://whatsapp.com/dl/'));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Invite link copied to clipboard'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
          ),

          const Divider(),

          // Logout
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: Text(
              S.of(context).logout,
              style: AppTextStyles.titleMedium.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () async {
              await context.read<AuthCubit>().logout();
              if (!context.mounted || context.read<AuthCubit>().state.hasError) return;
              Navigator.of(context).pushNamedAndRemoveUntil(
                RoutesName.initial,
                (route) => false,
              );
            },
          ),

          SizedBox(height: 24.h),
        ],
      ),
    );
  }
}
