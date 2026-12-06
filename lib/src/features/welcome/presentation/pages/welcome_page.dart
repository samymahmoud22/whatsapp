import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/localization/language_cubit.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/core/widgets/custom_elevated_button.dart';
import 'package:clone_whatsapp_round34/src/core/widgets/logo_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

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
    final subtextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final currentLangCode =
        context.watch<LanguageCubit>().state.languageCode;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: Column(
            children: [
              SizedBox(height: 16.h),

              // Title and Central illustration
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: LogoHeader(
                      title: S.of(context).welcome_title,
                      imageSize: 240.w,
                    ),
                  ),
                ),
              ),

              // Terms & Privacy Policy
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: subtextColor,
                      fontSize: 13.sp,
                    ),
                    children: [
                      TextSpan(
                        text: currentLangCode == 'ar'
                            ? 'اقرأ '
                            : 'Read our ',
                      ),
                      TextSpan(
                        text: S.of(context).privacy_policy,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: currentLangCode == 'ar'
                            ? '. اضغط على "الموافقة والمتابعة" لقبول '
                            : '. Tap "Agree and continue" to accept the ',
                      ),
                      TextSpan(
                        text: S.of(context).terms_of_service,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 20.h),

              // Language selector button
              InkWell(
                onTap: () => _showLanguageBottomSheet(context),
                borderRadius: BorderRadius.circular(20.r),
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.surfaceDark
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.language,
                          color: AppColors.primary, size: 20),
                      SizedBox(width: 8.w),
                      Text(
                        currentLangCode == 'ar' ? 'العربية' : 'English',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      const Icon(Icons.keyboard_arrow_down,
                          color: AppColors.primary, size: 20),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 24.h),

              // Agree & Continue Button
              CustomElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(RoutesName.login);
                },
                text: S.of(context).welcome_btn,
              ),

              SizedBox(height: 12.h),
            ],
          ),
        ),
      ),
    );
  }
}
