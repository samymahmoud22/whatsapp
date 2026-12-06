import '../../../../core/config/backend_config.dart';
import '../../../../core/widgets/unavailable_feature.dart';
import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/enums/app_enums.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/bloc/calls_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/bloc/calls_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CallsPage extends StatelessWidget {
  const CallsPage({super.key});

  void _showCreateCallLinkDialog(BuildContext context) {
    const callUrl = 'https://call.whatsapp.com/video/xy98z-flutter34';
    showDialog(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: const Text('Create call link'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Anyone with WhatsApp can use this link to join this call. Only share it with people you trust.',
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: const Row(
                children: [
                  Icon(Icons.videocam, color: AppColors.primary),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      callUrl,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(const ClipboardData(text: callUrl));
              Navigator.of(dlgCtx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Call link copied to clipboard'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
            child: const Text('Copy link'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dlgCtx).pop(),
            child: Text(S.of(context).cancel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!BackendConfig.demoMode) return const UnavailableFeature();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return BlocBuilder<CallsCubit, CallsState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final calls = state.calls;

        return ListView(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          children: [
            ListTile(
              leading: CircleAvatar(
                radius: 26.r,
                backgroundColor: AppColors.primary,
                child: const Icon(Icons.link, color: Colors.white),
              ),
              title: Text(
                'Create call link',
                style: AppTextStyles.titleMedium.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                'Share a link for your WhatsApp call',
                style: AppTextStyles.labelSmall.copyWith(color: subtextColor),
              ),
              onTap: () => _showCreateCallLinkDialog(context),
            ),
            ListTile(
              leading: CircleAvatar(
                radius: 26.r,
                backgroundColor:
                    isDark ? AppColors.surfaceDark : Colors.teal.shade50,
                child: const Icon(Icons.ring_volume, color: AppColors.primary),
              ),
              title: Text(
                'Test incoming call',
                style: AppTextStyles.titleMedium.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                'Preview incoming voice or video call screen',
                style: AppTextStyles.labelSmall.copyWith(color: subtextColor),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.call, color: AppColors.primary),
                    tooltip: 'Incoming Voice Call',
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        RoutesName.incomingCall,
                        arguments: {
                          'callerName': 'Ahmed Ali',
                          'isVideo': false,
                        },
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.videocam, color: AppColors.primary),
                    tooltip: 'Incoming Video Call',
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        RoutesName.incomingCall,
                        arguments: {
                          'callerName': 'Sarah Connor',
                          'isVideo': true,
                        },
                      );
                    },
                  ),
                ],
              ),
              onTap: () {
                Navigator.of(context).pushNamed(
                  RoutesName.incomingCall,
                  arguments: {
                    'callerName': 'Ahmed Ali',
                    'isVideo': false,
                  },
                );
              },
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: subtextColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (calls.isNotEmpty)
                    GestureDetector(
                      onTap: () => context.read<CallsCubit>().clearCalls(),
                      child: Text(
                        'Clear log',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (calls.isEmpty)
              Padding(
                padding: EdgeInsets.all(32.w),
                child: Center(
                  child: Text(
                    S.of(context).start_call,
                    textAlign: TextAlign.center,
                    style:
                        AppTextStyles.bodyMedium.copyWith(color: subtextColor),
                  ),
                ),
              )
            else
              ...calls.map((call) {
                final isMissed = call.callDirection == CallDirection.missed;
                final isVideo = call.callType == CallType.video;

                void launchCall() {
                  context.read<CallsCubit>().logOutgoingCall(
                        callerName: call.callerName,
                        callType: call.callType,
                      );
                  Navigator.of(context).pushNamed(
                    isVideo ? RoutesName.videoCalls : RoutesName.voiceCalls,
                    arguments: call.callerName,
                  );
                }

                return ListTile(
                  leading: CircleAvatar(
                    radius: 26.r,
                    backgroundColor:
                        isDark ? AppColors.surfaceDark : Colors.grey.shade200,
                    child: Icon(Icons.person, size: 30.r, color: subtextColor),
                  ),
                  title: Text(
                    call.callerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: isMissed ? AppColors.error : textColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Row(
                    children: [
                      Icon(
                        call.callDirection == CallDirection.incoming
                            ? Icons.call_received
                            : (call.callDirection == CallDirection.outgoing
                                ? Icons.call_made
                                : Icons.call_missed),
                        size: 16.r,
                        color: isMissed ? AppColors.error : AppColors.primary,
                      ),
                      SizedBox(width: 6.w),
                      Flexible(
                        child: Text(
                          call.duration != '00:00'
                              ? '${call.timestamp} • ${call.duration}'
                              : call.timestamp,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSmall
                              .copyWith(color: subtextColor),
                        ),
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      isVideo ? Icons.videocam : Icons.call,
                      color: AppColors.primary,
                    ),
                    onPressed: launchCall,
                  ),
                  onTap: launchCall,
                );
              }),
          ],
        );
      },
    );
  }
}
