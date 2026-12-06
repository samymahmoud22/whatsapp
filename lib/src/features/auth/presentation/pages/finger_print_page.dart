import '../../../../core/config/backend_config.dart';
import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/core/widgets/custom_elevated_button.dart';
import 'package:clone_whatsapp_round34/src/core/widgets/custom_text_field.dart';
import 'package:clone_whatsapp_round34/src/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FingerPrintPage extends StatefulWidget {
  const FingerPrintPage({super.key});

  @override
  State<FingerPrintPage> createState() => _FingerPrintPageState();
}

class _FingerPrintPageState extends State<FingerPrintPage> {
  final TextEditingController _nameController = TextEditingController();
  bool _enableFingerprint = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = 'User';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _onFinish() async {
    final name = _nameController.text.trim();
    if (context.read<AuthCubit>().state.isLoading) return;
    if (name.isNotEmpty) {
      await context.read<AuthCubit>().updateProfile(name: name);
    }
    if (!mounted) return;
    if (!context.read<AuthCubit>().state.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.read<AuthCubit>().state.errorMessage ??
              S.of(context).required_field)));
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      RoutesName.home,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            title: Text(
              S.of(context).profile_setup_title,
              style: AppTextStyles.titleLarge.copyWith(
                color: isDark ? AppColors.textPrimaryDark : AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: Column(
                children: [
                  Text(
                    S.of(context).profile_setup_subtitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: subtextColor,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 32.h),

                  // Profile Avatar
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 54.r,
                        backgroundColor: isDark
                            ? AppColors.surfaceDark
                            : Colors.grey.shade300,
                        child: Icon(
                          Icons.person,
                          size: 64.r,
                          color: subtextColor,
                        ),
                      ),
                      CircleAvatar(
                        radius: 18.r,
                        backgroundColor: AppColors.primary,
                        child: Icon(
                          Icons.camera_alt,
                          size: 18.r,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 32.h),

                  // Name Field
                  CustomTextField(
                    controller: _nameController,
                    hintText: S.of(context).type_your_name,
                    prefixIcon: const Icon(Icons.person_outline,
                        color: AppColors.primary),
                  ),

                  SizedBox(height: 24.h),

                  if (BackendConfig.demoMode)
                    // Fingerprint switch option
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.surfaceDark
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.fingerprint,
                                  color: AppColors.primary, size: 28),
                              SizedBox(width: 12.w),
                              Text(
                                "Fingerprint Unlock",
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: textColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Switch(
                            value: _enableFingerprint,
                            activeThumbColor: AppColors.primary,
                            onChanged: (val) {
                              setState(() {
                                _enableFingerprint = val;
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                  const Spacer(),

                  CustomElevatedButton(
                    onPressed: _onFinish,
                    isLoading: state.isLoading,
                    text: S.of(context).btn_finish,
                  ),
                  SizedBox(height: 16.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
