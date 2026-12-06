import 'package:flutter/services.dart';
import 'dart:async';
import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/core/widgets/custom_elevated_button.dart';
import 'package:clone_whatsapp_round34/src/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OtpPage extends StatefulWidget {
  const OtpPage({super.key});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  int _countdown = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _countdown = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otpCode => _controllers.map((c) => c.text.trim()).join();

  void _verify() {
    if (context.read<AuthCubit>().state.isLoading) return;
    final code = _otpCode;
    if (code.length == 6) {
      context.read<AuthCubit>().verifyOtp(code);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context).error_verify_failed),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.isAuthenticated) {
          Navigator.of(context).pushReplacementNamed(RoutesName.fingerPrint);
        } else if (state.isCodeSent) {
          setState(_startCountdown);
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(S.of(context).otp_resent)));
        } else if (state.hasError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? S.of(context).error_unknown),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            title: Text(
              S.of(context).otp_title,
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
                    '${S.of(context).otp_subtitle} ${state.phoneNumber ?? ""}.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: subtextColor,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Text(
                      S.of(context).otp_wrong_number,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 32.h),

                  // 6 Digit OTP fields
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(6, (index) {
                      return SizedBox(
                        width: 44.w,
                        height: 52.h,
                        child: TextField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 6,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          autofillHints: index == 0
                              ? const [AutofillHints.oneTimeCode]
                              : null,
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            filled: true,
                            fillColor: isDark
                                ? AppColors.surfaceDark
                                : Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.r),
                              borderSide: BorderSide(
                                color: isDark
                                    ? Colors.grey.shade700
                                    : Colors.grey.shade300,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.r),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                          ),
                          onChanged: (val) {
                            if (val.length > 1) {
                              final digits = val.replaceAll(RegExp(r'\D'), '');
                              for (int i = 0;
                                  i < digits.length && (index + i) < 6;
                                  i++) {
                                _controllers[index + i].text = digits[i];
                              }
                              final nextFocus =
                                  (index + digits.length).clamp(0, 5);
                              _focusNodes[nextFocus].requestFocus();
                              setState(() {});
                              if (_otpCode.length == 6) {
                                _verify();
                              }
                              return;
                            }
                            if (val.isNotEmpty && index < 5) {
                              _focusNodes[index + 1].requestFocus();
                            } else if (val.isEmpty && index > 0) {
                              _focusNodes[index - 1].requestFocus();
                            }
                            if (_otpCode.length == 6) {
                              _verify();
                            }
                          },
                        ),
                      );
                    }),
                  ),

                  SizedBox(height: 32.h),

                  // Resend SMS row
                  ListTile(
                    leading:
                        const Icon(Icons.message, color: AppColors.primary),
                    title: Text(
                      S.of(context).otp_resend,
                      style:
                          AppTextStyles.bodyMedium.copyWith(color: textColor),
                    ),
                    trailing: Text(
                      _countdown > 0
                          ? '${_countdown ~/ 60}:${(_countdown % 60).toString().padLeft(2, '0')}'
                          : '',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: subtextColor,
                      ),
                    ),
                    onTap: _countdown == 0 && !state.isLoading
                        ? () {
                            if (state.phoneNumber != null) {
                              context
                                  .read<AuthCubit>()
                                  .sendOtp(state.phoneNumber!);
                            }
                          }
                        : null,
                  ),
                  const Divider(),

                  ListTile(
                    leading: const Icon(Icons.call, color: AppColors.primary),
                    title: Text(
                      S.of(context).otp_call_me,
                      style:
                          AppTextStyles.bodyMedium.copyWith(color: textColor),
                    ),
                    onTap: null,
                  ),

                  const Spacer(),

                  CustomElevatedButton(
                    onPressed: _verify,
                    isLoading: state.isLoading,
                    text: S.of(context).btn_verify,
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
