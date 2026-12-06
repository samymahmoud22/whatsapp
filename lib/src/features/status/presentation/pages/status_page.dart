import '../../../../core/config/backend_config.dart';
import 'dart:math';
import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/status/domain/entities/entities.dart';
import 'package:clone_whatsapp_round34/src/features/status/presentation/bloc/status_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/status/presentation/bloc/status_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StatusPage extends StatefulWidget {
  const StatusPage({super.key});

  @override
  State<StatusPage> createState() => _StatusPageState();
}

class _StatusPageState extends State<StatusPage> {
  final Set<String> _followedChannels = {'Flutter Dev News'};

  void _showMyStatusSheet(BuildContext context, UserStatusEntity myStatus) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Text(
                'My status updates',
                style: AppTextStyles.titleMedium
                    .copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: myStatus.stories.length,
                itemBuilder: (_, idx) {
                  final story = myStatus.stories[idx];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color(story.colorValue),
                      child: Icon(
                        story.mediaUrl.isNotEmpty
                            ? Icons.photo
                            : Icons.text_fields,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    title: Text(
                      story.text.isNotEmpty ? story.text : 'Photo update',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                        '${story.viewedBy.length} views • ${story.timestamp}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: AppColors.error),
                      onPressed: () async {
                        Navigator.of(sheetCtx).pop();
                        await context
                            .read<StatusCubit>()
                            .deleteMyStory(story.id);
                      },
                    ),
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      Navigator.of(context).pushNamed(
                        RoutesName.statusView,
                        arguments: {
                          'status': myStatus,
                          'allStatuses': [myStatus],
                          'initialIndex': 0,
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return BlocBuilder<StatusCubit, StatusState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final myStatus = state.myStatus;
        final recent = state.recentStatuses;
        final viewed = state.viewedStatuses;
        final hasMyStories = myStatus != null && myStatus.stories.isNotEmpty;

        return ListView(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          children: [
            // My Status Tile
            ListTile(
              leading: Stack(
                children: [
                  if (hasMyStories)
                    CustomPaint(
                      painter: _StatusRingPainter(
                        segmentCount: myStatus.stories.length,
                        color: AppColors.primary,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(3.5),
                        child: CircleAvatar(
                          radius: 23.r,
                          backgroundColor: isDark
                              ? AppColors.surfaceDark
                              : Colors.grey.shade300,
                          child: Icon(Icons.person,
                              size: 28.r, color: subtextColor),
                        ),
                      ),
                    )
                  else ...[
                    CircleAvatar(
                      radius: 26.r,
                      backgroundColor:
                          isDark ? AppColors.surfaceDark : Colors.grey.shade300,
                      child:
                          Icon(Icons.person, size: 30.r, color: subtextColor),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 10.r,
                        backgroundColor: AppColors.primary,
                        child: const Icon(
                          Icons.add,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              title: Text(
                S.of(context).my_status,
                style: AppTextStyles.titleMedium.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                hasMyStories
                    ? myStatus.stories.last.timestamp
                    : S.of(context).add_status_sub,
                style: AppTextStyles.bodyMedium.copyWith(color: subtextColor),
              ),
              trailing: hasMyStories
                  ? IconButton(
                      icon: Icon(Icons.more_horiz, color: subtextColor),
                      onPressed: () => _showMyStatusSheet(context, myStatus),
                    )
                  : null,
              onTap: () {
                if (hasMyStories) {
                  final all = [myStatus, ...recent, ...viewed];
                  Navigator.of(context).pushNamed(
                    RoutesName.statusView,
                    arguments: {
                      'status': myStatus,
                      'allStatuses': all,
                      'initialIndex': 0,
                    },
                  );
                } else {
                  Navigator.of(context).pushNamed(RoutesName.statusCreate);
                }
              },
            ),

            if (recent.isNotEmpty) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Text(
                  S.of(context).recent_updates,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: subtextColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ...recent.map((s) => _buildStatusTile(context, s, false)),
            ],

            if (viewed.isNotEmpty) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Text(
                  S.of(context).viewed_updates,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: subtextColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ...viewed.map((s) => _buildStatusTile(context, s, true)),
            ],

            const Divider(height: 24),

            if (BackendConfig.demoMode) ...[
              // WhatsApp Channels Section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Channels',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Find channels >',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              _buildChannelTile(
                'Flutter Dev News',
                '245K followers',
                Icons.flutter_dash,
                Colors.blue,
                textColor,
                subtextColor,
              ),
              _buildChannelTile(
                'Cairo Tech Community',
                '89K followers',
                Icons.code,
                Colors.teal,
                textColor,
                subtextColor,
              ),
            ],
            SizedBox(height: 72.h),
          ],
        );
      },
    );
  }

  Widget _buildChannelTile(
    String name,
    String followers,
    IconData icon,
    Color color,
    Color textColor,
    Color subtextColor,
  ) {
    final isFollowing = _followedChannels.contains(name);
    return ListTile(
      leading: CircleAvatar(
        radius: 22.r,
        backgroundColor: color.withValues(alpha: 0.15),
        child: Icon(icon, color: color),
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleMedium.copyWith(
                color: textColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: 4.w),
          const Icon(Icons.verified, size: 15, color: AppColors.primary),
        ],
      ),
      subtitle: Text(
        followers,
        style: AppTextStyles.labelSmall.copyWith(color: subtextColor),
      ),
      trailing: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: isFollowing ? Colors.grey : AppColors.primary,
          backgroundColor: isFollowing
              ? Colors.transparent
              : AppColors.primary.withValues(alpha: 0.1),
          side: BorderSide.none,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
          padding: EdgeInsets.symmetric(horizontal: 14.w),
        ),
        onPressed: () {
          setState(() {
            if (isFollowing) {
              _followedChannels.remove(name);
            } else {
              _followedChannels.add(name);
            }
          });
        },
        child: Text(isFollowing ? 'Following' : 'Follow'),
      ),
    );
  }

  Widget _buildStatusTile(
      BuildContext context, UserStatusEntity status, bool isViewed) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return ListTile(
      leading: CustomPaint(
        painter: _StatusRingPainter(
          segmentCount: status.stories.length.clamp(1, 12),
          color: isViewed ? Colors.grey.shade400 : AppColors.primary,
        ),
        child: Padding(
          padding: const EdgeInsets.all(3.5),
          child: CircleAvatar(
            radius: 23.r,
            backgroundColor:
                isDark ? AppColors.surfaceDark : Colors.grey.shade200,
            child: Icon(Icons.person, size: 28.r, color: subtextColor),
          ),
        ),
      ),
      title: Text(
        status.userName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.titleMedium.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        status.lastUpdated,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.bodyMedium.copyWith(color: subtextColor),
      ),
      onTap: () {
        context.read<StatusCubit>().markAsViewed(status.id);
        final state = context.read<StatusCubit>().state;
        final all = [...state.recentStatuses, ...state.viewedStatuses];
        final clickedIdx = all.indexWhere((s) => s.id == status.id);
        Navigator.of(context).pushNamed(
          RoutesName.statusView,
          arguments: {
            'status': status,
            'allStatuses': all,
            'initialIndex': clickedIdx >= 0 ? clickedIdx : 0,
          },
        );
      },
    );
  }
}

class _StatusRingPainter extends CustomPainter {
  final int segmentCount;
  final Color color;

  const _StatusRingPainter({required this.segmentCount, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    if (segmentCount <= 1) {
      canvas.drawArc(rect, 0, 2 * pi, false, paint);
      return;
    }

    const gapRadians = 0.22;
    final totalAngle = 2 * pi;
    final segmentAngle =
        (totalAngle - (segmentCount * gapRadians)) / segmentCount;

    for (int i = 0; i < segmentCount; i++) {
      final start = -pi / 2 + i * (segmentAngle + gapRadians);
      canvas.drawArc(rect, start, segmentAngle, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StatusRingPainter oldDelegate) =>
      oldDelegate.segmentCount != segmentCount || oldDelegate.color != color;
}
