import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/core/widgets/custom_elevated_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LinkedDevicesPage extends StatelessWidget {
  const LinkedDevicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).linked_devices_title),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        children: [
          // Illustration / Icon
          Center(
            child: Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? AppColors.surfaceDark : Colors.grey.shade100,
              ),
              child: Icon(
                Icons.laptop_chromebook,
                size: 80.r,
                color: AppColors.primary,
              ),
            ),
          ),
          SizedBox(height: 20.h),

          Text(
            "Use WhatsApp on Web, Desktop, and other devices.",
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(color: subtextColor),
          ),

          SizedBox(height: 24.h),

          // Link a device button
          Center(
            child: CustomElevatedButton(
              buttonWidth: 260.w,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("QR Code Scanner initiated"),
                    backgroundColor: AppColors.primary,
                  ),
                );
              },
              text: S.of(context).link_a_device,
            ),
          ),

          SizedBox(height: 32.h),

          Text(
            S.of(context).device_status,
            style: AppTextStyles.labelMedium.copyWith(
              color: subtextColor,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 8.h),

          // Active Devices
          Card(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
              side: BorderSide(
                color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
              ),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.desktop_windows,
                      color: AppColors.primary),
                  title: Text("Windows (Chrome)",
                      style: AppTextStyles.titleMedium
                          .copyWith(color: textColor)),
                  subtitle: Text("Last active today at 08:14 PM",
                      style: AppTextStyles.labelSmall
                          .copyWith(color: subtextColor)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.laptop_mac,
                      color: AppColors.primary),
                  title: Text("macOS (Safari)",
                      style: AppTextStyles.titleMedium
                          .copyWith(color: textColor)),
                  subtitle: Text("Last active Yesterday at 11:30 AM",
                      style: AppTextStyles.labelSmall
                          .copyWith(color: subtextColor)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
