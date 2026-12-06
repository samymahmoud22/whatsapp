import 'package:clone_whatsapp_round34/src/core/constants/images.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LogoHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final double? imageSize;

  const LogoHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.imageSize,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtextColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          AppImages.welcome,
          width: imageSize ?? 220.w,
          height: imageSize ?? 220.w,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Icon(
            Icons.chat_bubble_rounded,
            size: imageSize ?? 120.w,
            color: AppColors.primary,
          ),
        ),
        SizedBox(height: 24.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.headlineMedium.copyWith(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (subtitle != null) ...[
          SizedBox(height: 12.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: subtextColor,
                height: 1.5,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

