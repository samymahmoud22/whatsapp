import 'dart:io';
import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/profile/presentation/bloc/profile_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _pickAvatar(BuildContext context, ImageSource source) async {
    final cubit = context.read<ProfileCubit>();
    try {
      final XFile? file = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
      );
      if (file != null) {
        await cubit.updateAvatar(file.path);
      }
    } catch (_) {}
  }

  void _showAvatarOptions(BuildContext context, String currentAvatar) {
    final cubit = context.read<ProfileCubit>();
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Profile photo',
                    style: AppTextStyles.titleLarge
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (currentAvatar.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: AppColors.error),
                      tooltip: 'Remove photo',
                      onPressed: () {
                        Navigator.of(sheetCtx).pop();
                        cubit.updateAvatar('');
                      },
                    ),
                ],
              ),
              SizedBox(height: 16.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildPhotoSourceOption(
                    icon: Icons.camera_alt,
                    label: 'Camera',
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      _pickAvatar(context, ImageSource.camera);
                    },
                  ),
                  _buildPhotoSourceOption(
                    icon: Icons.photo_library,
                    label: 'Gallery',
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      _pickAvatar(context, ImageSource.gallery);
                    },
                  ),
                ],
              ),
              SizedBox(height: 12.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoSourceOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: Icon(icon, color: AppColors.primary, size: 28.r),
            ),
            SizedBox(height: 8.h),
            Text(label, style: AppTextStyles.bodyMedium),
          ],
        ),
      ),
    );
  }

  ImageProvider? _resolveAvatarImage(String avatarPath) {
    if (avatarPath.isEmpty) return null;
    if (avatarPath.startsWith('http')) {
      return NetworkImage(avatarPath);
    }
    if (avatarPath.startsWith('assets/')) {
      return AssetImage(avatarPath);
    }
    try {
      if (!kIsWeb && File(avatarPath).existsSync()) {
        return FileImage(File(avatarPath));
      }
    } catch (_) {}
    return null;
  }

  void _showEditNameDialog(BuildContext context, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text(S.of(context).name),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: S.of(context).type_your_name,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(S.of(context).cancel),
            ),
            ElevatedButton(
              onPressed: () {
                final newName = controller.text.trim();
                if (newName.isNotEmpty) {
                  context.read<ProfileCubit>().updateName(newName);
                }
                Navigator.of(dialogCtx).pop();
              },
              child: Text(S.of(context).save),
            ),
          ],
        );
      },
    );
  }

  void _showEditBioDialog(BuildContext context, String currentBio) {
    final controller = TextEditingController(text: currentBio);
    final presets = [
      'Available',
      'Busy',
      'At work',
      'In a meeting',
      'At school',
      'Sleeping',
      'Urgent calls only',
      'Hey there! I am using WhatsApp.',
    ];

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  S.of(context).about,
                  style: AppTextStyles.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        decoration: const InputDecoration(
                          hintText: "Enter your about status",
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.check, color: AppColors.primary),
                      onPressed: () {
                        final newBio = controller.text.trim();
                        if (newBio.isNotEmpty) {
                          context.read<ProfileCubit>().updateBio(newBio);
                        }
                        Navigator.of(sheetCtx).pop();
                      },
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Select About",
                    style: AppTextStyles.labelMedium.copyWith(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: presets.length,
                    itemBuilder: (_, idx) {
                      return ListTile(
                        title: Text(presets[idx]),
                        onTap: () {
                          context.read<ProfileCubit>().updateBio(presets[idx]);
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

    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).profile_title),
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          final user = state.user;

          return ListView(
            padding: EdgeInsets.symmetric(vertical: 24.h),
            children: [
              // Avatar
              Center(
                child: Builder(
                  builder: (context) {
                    final avatarImg = _resolveAvatarImage(user.avatar);
                    return Stack(
                      children: [
                        GestureDetector(
                          onTap: () {
                            if (avatarImg != null) {
                              showDialog(
                                context: context,
                                builder: (_) => Dialog(
                                  backgroundColor: Colors.black,
                                  insetPadding: EdgeInsets.zero,
                                  child: Stack(
                                    children: [
                                      Center(
                                        child: InteractiveViewer(
                                          child: Image(image: avatarImg),
                                        ),
                                      ),
                                      Positioned(
                                        top: 16.h,
                                        left: 8.w,
                                        child: IconButton(
                                          icon: const Icon(Icons.arrow_back,
                                              color: Colors.white),
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            } else {
                              _showAvatarOptions(context, user.avatar);
                            }
                          },
                          child: CircleAvatar(
                            radius: 72.r,
                            backgroundColor: isDark
                                ? AppColors.surfaceDark
                                : Colors.grey.shade300,
                            backgroundImage: avatarImg,
                            child: avatarImg == null
                                ? Icon(Icons.person,
                                    size: 84.r, color: subtextColor)
                                : null,
                          ),
                        ),
                        Positioned(
                          bottom: 4,
                          right: 4,
                          child: CircleAvatar(
                            radius: 22.r,
                            backgroundColor: AppColors.primary,
                            child: IconButton(
                              icon: const Icon(Icons.camera_alt,
                                  color: Colors.white, size: 22),
                              onPressed: () =>
                                  _showAvatarOptions(context, user.avatar),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              SizedBox(height: 28.h),

              // Name section
              ListTile(
                leading: const Icon(Icons.person, color: AppColors.primary),
                title: Text(
                  S.of(context).name,
                  style: AppTextStyles.labelMedium.copyWith(color: subtextColor),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      S.of(context).name_subtitle,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: subtextColor,
                      ),
                    ),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit, color: AppColors.primary),
                  onPressed: () => _showEditNameDialog(context, user.name),
                ),
              ),

              const Divider(indent: 64),

              // About section
              ListTile(
                leading: const Icon(Icons.info_outline, color: AppColors.primary),
                title: Text(
                  S.of(context).about,
                  style: AppTextStyles.labelMedium.copyWith(color: subtextColor),
                ),
                subtitle: Text(
                  user.bio,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: textColor,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit, color: AppColors.primary),
                  onPressed: () => _showEditBioDialog(context, user.bio),
                ),
              ),

              const Divider(indent: 64),

              // Phone section
              ListTile(
                leading: const Icon(Icons.phone, color: AppColors.primary),
                title: Text(
                  S.of(context).phone,
                  style: AppTextStyles.labelMedium.copyWith(color: subtextColor),
                ),
                subtitle: Text(
                  user.phone.isNotEmpty ? user.phone : '+20 100 000 0000',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: textColor,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
