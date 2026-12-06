import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/core/utils/country_code_picker.dart';
import 'package:clone_whatsapp_round34/src/core/widgets/custom_elevated_button.dart';
import 'package:clone_whatsapp_round34/src/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/auth/presentation/bloc/auth_state.dart';
import 'package:country_picker/country_picker.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _phoneController = TextEditingController();
  Country _selectedCountry = Country(
    phoneCode: '20',
    countryCode: 'EG',
    e164Sc: 0,
    geographic: true,
    level: 1,
    name: 'Egypt',
    example: '1001234567',
    displayName: 'Egypt (EG) [+20]',
    displayNameNoCountryCode: 'Egypt (EG)',
    e164Key: '',
  );

  String? _phoneError;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _onNext() {
    final text = _phoneController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _phoneError = S.of(context).phone_empty_error;
      });
      return;
    }

    if (text.length < 8) {
      setState(() {
        _phoneError = S.of(context).phone_invalid_error;
      });
      return;
    }

    setState(() {
      _phoneError = null;
    });

    try {
      final parsed = PhoneNumber.parse(text,
          callerCountry: IsoCode.values
              .firstWhere((c) => c.name == _selectedCountry.countryCode));
      if (!parsed.isValid()) throw const FormatException();
      context.read<AuthCubit>().sendOtp(parsed.international);
    } catch (_) {
      setState(() => _phoneError = S.of(context).phone_invalid_error);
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
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state.isAuthenticated) {
          Navigator.of(context).pushReplacementNamed(RoutesName.fingerPrint);
        } else if (state.isCodeSent) {
          Navigator.of(context).pushNamed(RoutesName.otp);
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
              S.of(context).login_title,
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
                    S.of(context).login_subtitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: subtextColor,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 28.h),

                  // Country Selector
                  InkWell(
                    onTap: () {
                      showCountryPickerDialog(
                        context,
                        onSelect: (country) {
                          setState(() {
                            _selectedCountry = country;
                          });
                        },
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          vertical: 10.h, horizontal: 12.w),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom:
                              BorderSide(color: AppColors.primary, width: 1),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _selectedCountry.displayNameNoCountryCode,
                            style: AppTextStyles.titleMedium.copyWith(
                              color: textColor,
                            ),
                          ),
                          const Icon(
                            Icons.arrow_drop_down,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // Phone Input Row
                  Row(
                    children: [
                      // Country Code Box
                      Container(
                        width: 72.w,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom:
                                BorderSide(color: AppColors.primary, width: 1),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '+${_selectedCountry.phoneCode}',
                          style: AppTextStyles.titleMedium.copyWith(
                            color: textColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(width: 14.w),

                      // Number Field
                      Expanded(
                        child: TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          style: AppTextStyles.titleMedium.copyWith(
                            color: textColor,
                          ),
                          decoration: InputDecoration(
                            hintText: S.of(context).login_field_hint,
                            hintStyle: AppTextStyles.bodyMedium.copyWith(
                              color: subtextColor,
                            ),
                            border: const UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: AppColors.primary, width: 1),
                            ),
                            enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: AppColors.primary, width: 1),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: AppColors.primary, width: 2),
                            ),
                            contentPadding:
                                EdgeInsets.symmetric(vertical: 12.h),
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (_phoneError != null) ...[
                    SizedBox(height: 8.h),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _phoneError!,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],

                  SizedBox(height: 16.h),

                  Text(
                    S.of(context).login_charges_info,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: subtextColor,
                    ),
                  ),

                  const Spacer(),

                  CustomElevatedButton(
                    onPressed: _onNext,
                    isLoading: state.isLoading,
                    text: S.of(context).btn_next,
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
