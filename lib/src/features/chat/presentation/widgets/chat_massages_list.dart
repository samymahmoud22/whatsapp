import 'dart:async';
import 'dart:io';
import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/di/service_locator.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_event.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_state.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/repositories/repositories.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/bloc/home_cubit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChatMessagesList extends StatelessWidget {
  final String contactName;
  final String searchQuery;

  const ChatMessagesList({
    super.key,
    this.contactName = 'Ahmed Ali',
    this.searchQuery = '',
  });

  void _showMessageInfoSheet(BuildContext context, Map<String, dynamic> msg) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.75,
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Message info',
                  style: AppTextStyles.titleMedium
                      .copyWith(fontWeight: FontWeight.bold, color: textColor),
                ),
                SizedBox(height: 12.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.myMessageBubbleDark
                        : AppColors.myMessageBubbleLight,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    msg['msg'] as String? ?? '',
                    style: TextStyle(color: textColor),
                  ),
                ),
                SizedBox(height: 14.h),
                ListTile(
                  leading: const Icon(Icons.done, color: Colors.grey),
                  title: Text('Read', style: TextStyle(color: textColor)),
                  trailing: Text(S.of(context).receipt_unavailable,
                      style: const TextStyle(color: Colors.grey)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.done, color: Colors.grey),
                  title: Text('Delivered', style: TextStyle(color: textColor)),
                  trailing: Text(S.of(context).receipt_unavailable,
                      style: const TextStyle(color: Colors.grey)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showForwardSheet(BuildContext context, Map<String, dynamic> msg) {
    final chats = context.read<HomeCubit>().state.chats;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Text(
                  'Forward to...',
                  style: AppTextStyles.titleMedium
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: chats.length,
                  itemBuilder: (_, idx) {
                    final target = chats[idx];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.15),
                        child: Text(
                          target.name.isNotEmpty ? target.name[0] : '?',
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(target.name),
                      subtitle: Text(target.isGroup ? 'Group' : 'Contact'),
                      onTap: () async {
                        Navigator.of(sheetCtx).pop();
                        final forwardedMsg = <String, dynamic>{
                          "id":
                              DateTime.now().millisecondsSinceEpoch.toString(),
                          "msg": msg['msg'] as String? ?? '',
                          if (msg['audioPath'] != null)
                            "audioPath": msg['audioPath'],
                          if (msg['waveform'] != null)
                            "waveform": msg['waveform'],
                          "isMe": true,
                          "time": msg['time'] as String? ?? 'Just now',
                          "isStarred": false,
                          "isPinned": false,
                          "reaction": null,
                          "replyTo": null,
                        };
                        await sl<HomeRepository>()
                            .addMessage(target.id, forwardedMsg);
                        if (context.mounted) {
                          context.read<HomeCubit>().fetchChats();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Forwarded to ${target.name}'),
                              backgroundColor: AppColors.primary,
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMessageOptions(
    BuildContext context,
    int originalIndex,
    Map<String, dynamic> msg,
  ) {
    final isStarred = msg["isStarred"] == true;
    final isPinned = msg["isPinned"] == true;
    final chatBloc = context.read<ChatBloc>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final sheetBg = isDark ? AppColors.surfaceDark : Colors.white;
        final textColor =
            isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.85,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Floating Emojis Reaction Bar
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: sheetBg,
                      borderRadius: BorderRadius.circular(30.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildReactionEmoji(
                            context, chatBloc, originalIndex, '👍'),
                        _buildReactionEmoji(
                            context, chatBloc, originalIndex, '❤️'),
                        _buildReactionEmoji(
                            context, chatBloc, originalIndex, '😂'),
                        _buildReactionEmoji(
                            context, chatBloc, originalIndex, '😮'),
                        _buildReactionEmoji(
                            context, chatBloc, originalIndex, '😢'),
                        _buildReactionEmoji(
                            context, chatBloc, originalIndex, '🙏'),
                        _buildReactionEmoji(
                            context, chatBloc, originalIndex, '🎉'),
                      ],
                    ),
                  ),
                  SizedBox(height: 10.h),

                  // Actions Menu
                  Material(
                    color: sheetBg,
                    borderRadius: BorderRadius.circular(16.r),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          dense: true,
                          visualDensity: const VisualDensity(vertical: -1),
                          leading:
                              const Icon(Icons.reply, color: AppColors.primary),
                          title: Text(S.of(context).reply,
                              style: TextStyle(color: textColor)),
                          onTap: () {
                            Navigator.of(context).pop();
                            chatBloc.add(SetReplyingMessageEvent(msg));
                          },
                        ),
                        ListTile(
                          dense: true,
                          visualDensity: const VisualDensity(vertical: -1),
                          leading:
                              const Icon(Icons.copy, color: AppColors.primary),
                          title: Text(S.of(context).copy,
                              style: TextStyle(color: textColor)),
                          onTap: () {
                            Navigator.of(context).pop();
                            Clipboard.setData(
                                ClipboardData(text: msg["msg"] as String));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(S.of(context).message_copied),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                          },
                        ),
                        ListTile(
                          dense: true,
                          visualDensity: const VisualDensity(vertical: -1),
                          leading: Icon(
                            isStarred ? Icons.star_border : Icons.star,
                            color: Colors.amber,
                          ),
                          title: Text(
                            isStarred
                                ? S.of(context).unstar
                                : S.of(context).star,
                            style: TextStyle(color: textColor),
                          ),
                          onTap: () {
                            Navigator.of(context).pop();
                            chatBloc.add(ToggleStarMessageEvent(originalIndex));
                          },
                        ),
                        ListTile(
                          dense: true,
                          visualDensity: const VisualDensity(vertical: -1),
                          leading: Icon(
                            isPinned ? Icons.push_pin_outlined : Icons.push_pin,
                            color: Colors.orange,
                          ),
                          title: Text(
                            isPinned ? S.of(context).unpin : S.of(context).pin,
                            style: TextStyle(color: textColor),
                          ),
                          onTap: () {
                            Navigator.of(context).pop();
                            chatBloc.add(TogglePinMessageEvent(originalIndex));
                          },
                        ),
                        ListTile(
                          dense: true,
                          visualDensity: const VisualDensity(vertical: -1),
                          leading: const Icon(Icons.forward,
                              color: Colors.blueAccent),
                          title: Text(S.of(context).forward,
                              style: TextStyle(color: textColor)),
                          onTap: () {
                            Navigator.of(context).pop();
                            _showForwardSheet(context, msg);
                          },
                        ),
                        ListTile(
                          dense: true,
                          visualDensity: const VisualDensity(vertical: -1),
                          leading: const Icon(Icons.info_outline,
                              color: Colors.grey),
                          title:
                              Text('Info', style: TextStyle(color: textColor)),
                          onTap: () {
                            Navigator.of(context).pop();
                            _showMessageInfoSheet(context, msg);
                          },
                        ),
                        ListTile(
                          dense: true,
                          visualDensity: const VisualDensity(vertical: -1),
                          leading:
                              const Icon(Icons.delete, color: AppColors.error),
                          title: Text(S.of(context).delete,
                              style: const TextStyle(color: AppColors.error)),
                          onTap: () {
                            Navigator.of(context).pop();
                            chatBloc.add(DeleteMessageEvent(originalIndex));
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildReactionEmoji(BuildContext context, ChatBloc chatBloc,
      int originalIndex, String emoji) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
        chatBloc
            .add(ReactToMessageEvent(index: originalIndex, reaction: emoji));
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
        child: Text(
          emoji,
          style: TextStyle(fontSize: 26.sp),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        if (state is! ChatLoadedState) {
          return const SizedBox.shrink();
        }

        final messages = state.messages;
        final pinnedList =
            messages.where((m) => m['isPinned'] == true).toList();
        final latestPinned = pinnedList.isNotEmpty ? pinnedList.last : null;

        return Column(
          children: [
            if (latestPinned != null)
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : Colors.white,
                  border: Border(
                    bottom: BorderSide(
                      color:
                          isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.push_pin,
                        size: 16, color: AppColors.primary),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        latestPinned['msg'] as String? ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        final idx = messages.indexOf(latestPinned);
                        if (idx >= 0) {
                          context
                              .read<ChatBloc>()
                              .add(TogglePinMessageEvent(idx));
                        }
                      },
                      child: Icon(Icons.close,
                          size: 18,
                          color: isDark ? Colors.white54 : Colors.grey),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                itemCount: messages.length + 1,
                reverse: true,
                itemBuilder: (context, index) {
                  if (index == messages.length) {
                    return Column(
                      children: [
                        Container(
                          margin: EdgeInsets.symmetric(
                              horizontal: 16.w, vertical: 8.h),
                          padding: EdgeInsets.symmetric(
                              horizontal: 14.w, vertical: 10.h),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1F2C34)
                                : const Color(0xFFFFF3C4),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Text(
                            S.of(context).chat_security_notice,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              color: isDark
                                  ? const Color(0xFFFFD279)
                                  : const Color(0xFF54656F),
                            ),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(bottom: 10.h),
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1F2C34)
                                : Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            'Today',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.white70
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  final originalIndex = messages.length - 1 - index;
                  final msg = messages[originalIndex];
                  final text = msg["msg"] as String? ?? "";
                  final isMe = msg["isMe"] == true;
                  final isStarred = msg["isStarred"] == true;
                  final isPinned = msg["isPinned"] == true;
                  final reaction = msg["reaction"] as String?;
                  final allReactions = (msg['reactions'] as Map?)
                      ?.values
                      .cast<String>()
                      .toSet()
                      .join(' ');
                  final displayedReaction =
                      allReactions != null && allReactions.isNotEmpty
                          ? allReactions
                          : reaction;
                  final replyTo = msg["replyTo"] as Map<String, dynamic>?;
                  final time = msg["time"] as String? ?? "11:42 AM";

                  final isVoice = text.startsWith("🎤 Voice message");
                  final isAudio = text.startsWith("🎵 Audio");
                  final isImage = text.startsWith("📷 Image") ||
                      text.startsWith("📸 Photo");
                  final isDoc = text.startsWith("📄 Document");
                  final isLoc = text.startsWith("📍 Location") ||
                      text.startsWith("📍 Exact Location");
                  final isContact = text.startsWith("👤 Contact");

                  final bubbleColor = isMe
                      ? (isDark
                          ? AppColors.myMessageBubbleDark
                          : AppColors.myMessageBubbleLight)
                      : (isDark
                          ? AppColors.otherMessageBubbleDark
                          : AppColors.otherMessageBubbleLight);

                  final textColor = isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight;

                  return Dismissible(
                    key: ValueKey('swipe_${msg["id"] ?? originalIndex}'),
                    direction: DismissDirection.startToEnd,
                    dismissThresholds: const {
                      DismissDirection.startToEnd: 0.18,
                    },
                    confirmDismiss: (_) async {
                      HapticFeedback.lightImpact();
                      context
                          .read<ChatBloc>()
                          .add(SetReplyingMessageEvent(msg));
                      return false;
                    },
                    background: Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(left: 14.w),
                        child: CircleAvatar(
                          radius: 15.r,
                          backgroundColor: Colors.black.withValues(alpha: 0.25),
                          child: const Icon(Icons.reply,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                    child: Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: GestureDetector(
                        onDoubleTap: () {
                          context
                              .read<ChatBloc>()
                              .add(SetReplyingMessageEvent(msg));
                        },
                        onLongPress: () =>
                            _showMessageOptions(context, originalIndex, msg),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.sizeOf(context).width * 0.82,
                          ),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                margin: EdgeInsets.symmetric(vertical: 4.h),
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12.w, vertical: 8.h),
                                decoration: BoxDecoration(
                                  color: bubbleColor,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(12.r),
                                    topRight: Radius.circular(12.r),
                                    bottomLeft:
                                        Radius.circular(isMe ? 12.r : 2.r),
                                    bottomRight:
                                        Radius.circular(isMe ? 2.r : 12.r),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.05),
                                      offset: const Offset(0, 1),
                                      blurRadius: 1,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Reply Quote Card inside bubble (Standard or Status reply)
                                    if (replyTo != null) ...[
                                      if (replyTo['isStatus'] == true)
                                        _buildStatusReplyQuote(replyTo, isDark)
                                      else
                                        _buildStandardReplyQuote(
                                            replyTo, contactName, isDark),
                                      SizedBox(height: 4.h),
                                    ],

                                    // Content: Voice Note Player or Rich Card or Standard Text
                                    if (isVoice)
                                      WhatsAppVoiceMessageWidget(
                                        text: text,
                                        audioPath: msg["audioPath"] as String?,
                                        waveform: (msg["waveform"] as List?)
                                            ?.map((e) => (e as num).toDouble())
                                            .toList(),
                                        time: time,
                                        isMe: isMe,
                                        isDark: isDark,
                                        isStarred: isStarred,
                                        isPinned: isPinned,
                                      )
                                    else if (isAudio)
                                      _buildAudioCard(text, time, isMe, isDark,
                                          isStarred, isPinned)
                                    else if (isImage)
                                      _buildImageCard(context, text, time, isMe,
                                          isDark, isStarred, isPinned)
                                    else if (isDoc)
                                      _buildDocumentCard(text, time, isMe,
                                          isDark, isStarred, isPinned)
                                    else if (isLoc)
                                      _buildLocationCard(text, time, isMe,
                                          isDark, isStarred, isPinned)
                                    else if (isContact)
                                      _buildContactCard(context, text, time,
                                          isMe, isDark, isStarred, isPinned)
                                    else
                                      _buildStandardTextBubble(
                                        text,
                                        time,
                                        isMe,
                                        isDark,
                                        textColor,
                                        isStarred,
                                        isPinned,
                                        pending:
                                            msg['deliveryStatus'] == 'pending',
                                      ),
                                  ],
                                ),
                              ),

                              // Reaction Badge on bottom edge
                              if (displayedReaction != null)
                                Positioned(
                                  bottom: -6.h,
                                  right: isMe ? 8.w : null,
                                  left: isMe ? null : 8.w,
                                  child: GestureDetector(
                                    onTap: () {
                                      context.read<ChatBloc>().add(
                                          ReactToMessageEvent(
                                              index: originalIndex,
                                              reaction: reaction ??
                                                  displayedReaction
                                                      .split(' ')
                                                      .first));
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 6.w, vertical: 1.h),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? AppColors.surfaceDark
                                            : Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                        border: Border.all(
                                          color: isDark
                                              ? Colors.grey.shade800
                                              : Colors.grey.shade300,
                                          width: 0.8,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.12),
                                            blurRadius: 3,
                                            offset: const Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        displayedReaction,
                                        style: TextStyle(fontSize: 13.sp),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStandardTextBubble(
    String text,
    String time,
    bool isMe,
    bool isDark,
    Color textColor,
    bool isStarred,
    bool isPinned, {
    bool pending = false,
  }) {
    Widget textWidget;
    if (searchQuery.isNotEmpty &&
        text.toLowerCase().contains(searchQuery.toLowerCase())) {
      final lowerText = text.toLowerCase();
      final lowerQuery = searchQuery.toLowerCase();
      final spans = <TextSpan>[];
      int start = 0;
      while (true) {
        final matchIndex = lowerText.indexOf(lowerQuery, start);
        if (matchIndex == -1) {
          if (start < text.length) {
            spans.add(TextSpan(text: text.substring(start)));
          }
          break;
        }
        if (matchIndex > start) {
          spans.add(TextSpan(text: text.substring(start, matchIndex)));
        }
        spans.add(
          TextSpan(
            text: text.substring(matchIndex, matchIndex + searchQuery.length),
            style: TextStyle(
              backgroundColor: Colors.amber.withValues(alpha: 0.7),
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
        start = matchIndex + searchQuery.length;
      }
      textWidget = RichText(
        text: TextSpan(
          style: AppTextStyles.bodyLarge.copyWith(
            color: textColor,
            fontSize: 15.sp,
          ),
          children: spans,
        ),
      );
    } else {
      textWidget = Text(
        text,
        style: AppTextStyles.bodyLarge.copyWith(
          color: textColor,
          fontSize: 15.sp,
        ),
      );
    }

    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 2.h, right: 6.w),
          child: textWidget,
        ),
        _buildMetaInfo(time, isMe, isDark, isStarred, isPinned,
            pending: pending),
      ],
    );
  }

  Widget _buildImageCard(BuildContext context, String text, String time,
      bool isMe, bool isDark, bool isStarred, bool isPinned) {
    final cleanPath = text
        .replaceFirst("📷 Image: ", "")
        .replaceFirst("📸 Photo: ", "")
        .trim();

    Widget imageWidget = _buildFallbackImagePlaceholder(cleanPath);
    bool isFile = false;
    try {
      if (!kIsWeb && File(cleanPath).existsSync()) {
        imageWidget = Image.file(
          File(cleanPath),
          fit: BoxFit.cover,
          width: 220.w,
          height: 180.h,
        );
        isFile = true;
      }
    } catch (_) {}

    if (!isFile) {
      if (cleanPath.startsWith('http')) {
        imageWidget = Image.network(
          cleanPath,
          fit: BoxFit.cover,
          width: 220.w,
          height: 180.h,
          errorBuilder: (_, __, ___) =>
              _buildFallbackImagePlaceholder(cleanPath),
        );
      } else {
        String sampleUrl =
            'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=600&q=80';
        if (cleanPath.toLowerCase().contains('office') ||
            cleanPath.toLowerCase().contains('desk')) {
          sampleUrl =
              'https://images.unsplash.com/photo-1497366216548-37526070297c?w=600&q=80';
        } else if (cleanPath.toLowerCase().contains('flutter') ||
            cleanPath.toLowerCase().contains('code') ||
            cleanPath.toLowerCase().contains('architecture')) {
          sampleUrl =
              'https://images.unsplash.com/photo-1555066931-4365d14bab8c?w=600&q=80';
        }

        imageWidget = Image.network(
          sampleUrl,
          fit: BoxFit.cover,
          width: 220.w,
          height: 180.h,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              width: 220.w,
              height: 180.h,
              color: Colors.black12,
              child: const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            );
          },
          errorBuilder: (_, __, ___) =>
              _buildFallbackImagePlaceholder(cleanPath),
        );
      }
    }

    return GestureDetector(
      onTap: () => _openFullScreenImage(context, imageWidget, cleanPath),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: Stack(
              children: [
                imageWidget,
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 36.h,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Colors.black54],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    padding:
                        EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    alignment: Alignment.bottomRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          time,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.sp,
                            shadows: const [
                              Shadow(color: Colors.black87, blurRadius: 2),
                            ],
                          ),
                        ),
                        if (isMe) ...[
                          SizedBox(width: 4.w),
                          const Icon(Icons.done, size: 15, color: Colors.grey),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackImagePlaceholder(String title) {
    return Container(
      width: 220.w,
      height: 180.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE65C00), Color(0xFFF9D423)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Stack(
        children: [
          Center(
            child: Icon(Icons.beach_access, size: 48.r, color: Colors.white),
          ),
          Positioned(
            bottom: 8.h,
            left: 8.w,
            right: 8.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Text(
                title.length > 25 ? "${title.substring(0, 22)}..." : title,
                style: const TextStyle(color: Colors.white, fontSize: 10),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openFullScreenImage(
      BuildContext context, Widget imageWidget, String title) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        pageBuilder: (context, _, __) {
          return Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              title: Text(
                title.length > 20 ? "${title.substring(0, 18)}..." : title,
                style: const TextStyle(fontSize: 16),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.share),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Sharing photo..."),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  },
                ),
              ],
            ),
            body: Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: Hero(
                  tag: 'full_image_$title',
                  child: imageWidget,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContactCard(BuildContext context, String text, String time,
      bool isMe, bool isDark, bool isStarred, bool isPinned) {
    final raw = text.replaceFirst("👤 Contact: ", "").trim();
    String name = raw;
    String phone = "+20 100 123 4567";
    if (raw.contains("(") && raw.contains(")")) {
      final parts = raw.split("(");
      name = parts[0].trim();
      phone = parts[1].replaceAll(")", "").trim();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 230.w,
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20.r,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : "C",
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          phone,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color:
                                isDark ? Colors.white70 : Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Divider(height: 16.h, thickness: 0.8),
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Chat with $name ($phone)"),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.chat, size: 16, color: AppColors.primary),
                    SizedBox(width: 6.w),
                    Text(
                      "Message",
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 4.h),
        Align(
          alignment: Alignment.centerRight,
          child: _buildMetaInfo(time, isMe, isDark, isStarred, isPinned),
        ),
      ],
    );
  }

  Widget _buildAudioCard(String text, String time, bool isMe, bool isDark,
      bool isStarred, bool isPinned) {
    final trackName = text
        .replaceFirst("🎵 Audio: ", "")
        .replaceFirst("🎵 Audio track: ", "")
        .trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 240.w,
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18.r,
                backgroundColor: AppColors.primary,
                child:
                    const Icon(Icons.music_note, color: Colors.white, size: 20),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trackName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.sp,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "3:45 • Audio track",
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.play_arrow, color: AppColors.primary),
                onPressed: () {
                  try {
                    const MethodChannel('com.clone_whatsapp.audio')
                        .invokeMethod(
                            'playVoiceNoteTone', {'tone': 'voice_note'});
                  } catch (_) {}
                },
              ),
            ],
          ),
        ),
        SizedBox(height: 4.h),
        Align(
          alignment: Alignment.centerRight,
          child: _buildMetaInfo(time, isMe, isDark, isStarred, isPinned),
        ),
      ],
    );
  }

  Widget _buildDocumentCard(String text, String time, bool isMe, bool isDark,
      bool isStarred, bool isPinned) {
    final docName = text.replaceFirst("📄 Document: ", "").trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 230.w,
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Row(
            children: [
              Container(
                width: 42.w,
                height: 48.h,
                decoration: BoxDecoration(
                  color: Colors.red.shade700,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Center(
                  child: Text(
                    "PDF",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 11.sp,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      docName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.sp,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      "1.8 MB • PDF document",
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_downward, size: 18, color: Colors.grey),
            ],
          ),
        ),
        SizedBox(height: 4.h),
        Align(
          alignment: Alignment.centerRight,
          child: _buildMetaInfo(time, isMe, isDark, isStarred, isPinned),
        ),
      ],
    );
  }

  Widget _buildLocationCard(String text, String time, bool isMe, bool isDark,
      bool isStarred, bool isPinned) {
    final locationName = text
        .replaceFirst("📍 Exact Location: ", "")
        .replaceFirst("📍 Location: ", "")
        .trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 240.w,
          decoration: BoxDecoration(
            color: isDark ? Colors.black26 : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10.r),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 90.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF1B2A32), const Color(0xFF263843)]
                        : [const Color(0xFFE8ECEF), const Color(0xFFCFD8DC)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: Size(240.w, 90.h),
                      painter: _MapGridPainter(isDark: isDark),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.redAccent,
                          size: 32,
                        ),
                        Container(
                          width: 8.w,
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: Colors.black38,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      bottom: 6.h,
                      right: 6.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 6.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: const Text(
                          "GPS Live",
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.all(8.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      locationName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.sp,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "Accurate to 15 m • Live location",
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 4.h),
        Align(
          alignment: Alignment.centerRight,
          child: _buildMetaInfo(time, isMe, isDark, isStarred, isPinned),
        ),
      ],
    );
  }

  Widget _buildStatusReplyQuote(Map<String, dynamic> replyTo, bool isDark) {
    final statusText = replyTo['statusText'] as String? ?? 'Status update';
    final statusUser = replyTo['statusUser'] as String? ?? 'Status';
    final colorVal = replyTo['statusColor'] as int? ?? 0xFF00A884;

    return Container(
      margin: EdgeInsets.only(bottom: 6.h),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
        borderRadius: BorderRadius.circular(8.r),
        border: Border(
          left: BorderSide(
            color: AppColors.primary,
            width: 4.w,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: Color(colorVal),
              borderRadius: BorderRadius.circular(6.r),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.amp_stories_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.circle, size: 8, color: AppColors.primary),
                    SizedBox(width: 4.w),
                    Text(
                      'Status • $statusUser',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  statusText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isDark ? Colors.white70 : Colors.black87,
                    fontSize: 11.sp,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStandardReplyQuote(
      Map<String, dynamic> replyTo, String contactName, bool isDark) {
    return Container(
      margin: EdgeInsets.only(bottom: 6.h),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
        borderRadius: BorderRadius.circular(6.r),
        border: Border(
          left: BorderSide(
            color: AppColors.primary,
            width: 3.w,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            replyTo['isMe'] == true ? 'You' : contactName,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            replyTo['msg'] as String? ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyMedium.copyWith(
              color: isDark ? Colors.white70 : Colors.black87,
              fontSize: 11.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaInfo(
      String time, bool isMe, bool isDark, bool isStarred, bool isPinned,
      {bool pending = false}) {
    final subtextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isPinned) ...[
          Icon(Icons.push_pin, size: 13.r, color: subtextColor),
          SizedBox(width: 3.w),
        ],
        if (isStarred) ...[
          const Icon(Icons.star, size: 13, color: Colors.amber),
          SizedBox(width: 3.w),
        ],
        Text(
          time,
          style: AppTextStyles.labelSmall.copyWith(
            color: subtextColor,
            fontSize: 11.sp,
          ),
        ),
        if (isMe) ...[
          SizedBox(width: 4.w),
          Icon(
            pending ? Icons.schedule : Icons.done,
            size: 15,
            color: Colors.grey,
          ),
        ],
      ],
    );
  }
}

// Interactive Real WhatsApp Voice Note Player Widget with Real File Playback & Waveforms
class WhatsAppVoiceMessageWidget extends StatefulWidget {
  final String text;
  final String? audioPath;
  final List<double>? waveform;
  final String time;
  final bool isMe;
  final bool isDark;
  final bool isStarred;
  final bool isPinned;

  const WhatsAppVoiceMessageWidget({
    super.key,
    required this.text,
    this.audioPath,
    this.waveform,
    required this.time,
    required this.isMe,
    required this.isDark,
    this.isStarred = false,
    this.isPinned = false,
  });

  @override
  State<WhatsAppVoiceMessageWidget> createState() =>
      _WhatsAppVoiceMessageWidgetState();
}

class _WhatsAppVoiceMessageWidgetState
    extends State<WhatsAppVoiceMessageWidget> {
  static const MethodChannel _audioChannel =
      MethodChannel('com.clone_whatsapp.audio');
  static final ValueNotifier<int?> _activeInstanceNotifier =
      ValueNotifier<int?>(null);

  bool _isPlaying = false;
  double _progress = 0.0;
  Timer? _playTimer;
  double _playbackSpeed = 1.0;
  int _elapsedMs = 0;
  int _totalDurationSeconds = 5;
  int _totalDurationMs = 5000;
  String _formattedDuration = "0:05";
  List<double> _waveformHeights = const [];

  @override
  void initState() {
    super.initState();
    _initVoiceData();
    _activeInstanceNotifier.addListener(_onGlobalPlayerChanged);
  }

  @override
  void didUpdateWidget(covariant WhatsAppVoiceMessageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text ||
        oldWidget.audioPath != widget.audioPath) {
      _initVoiceData();
    }
  }

  void _onGlobalPlayerChanged() {
    final activeId = _activeInstanceNotifier.value;
    if (_isPlaying && activeId != identityHashCode(this)) {
      _playTimer?.cancel();
      if (mounted) {
        setState(() => _isPlaying = false);
      }
    }
  }

  void _initVoiceData() {
    _totalDurationSeconds = _parseDuration(widget.text);
    _totalDurationMs = _totalDurationSeconds * 1000;
    final min = _totalDurationSeconds ~/ 60;
    final sec = _totalDurationSeconds % 60;
    _formattedDuration = '$min:${sec.toString().padLeft(2, '0')}';
    if (widget.waveform != null && widget.waveform!.isNotEmpty) {
      _waveformHeights = widget.waveform!;
    } else {
      _waveformHeights = _generateWaveform(
        '${widget.text}${widget.time}${widget.audioPath ?? ''}',
        24,
      );
    }
  }

  int _parseDuration(String text) {
    final match = RegExp(r'\((\d+):(\d+)\)').firstMatch(text);
    if (match != null) {
      final m = int.tryParse(match.group(1) ?? '0') ?? 0;
      final s = int.tryParse(match.group(2) ?? '0') ?? 0;
      final total = m * 60 + s;
      return total > 0 ? total : 5;
    }
    final hash = text.hashCode.abs();
    return 3 + (hash % 16);
  }

  List<double> _generateWaveform(String seed, int count) {
    final rand = seed.hashCode.abs();
    final list = <double>[];
    for (int i = 0; i < count; i++) {
      final stepSeed = (rand ^ (i * 73 + 17));
      final h = 7.0 + (stepSeed % 20).toDouble();
      list.add(h);
    }
    return list;
  }

  @override
  void dispose() {
    _activeInstanceNotifier.removeListener(_onGlobalPlayerChanged);
    _playTimer?.cancel();
    if (_isPlaying) {
      if (_activeInstanceNotifier.value == identityHashCode(this)) {
        _activeInstanceNotifier.value = null;
      }
      try {
        _audioChannel.invokeMethod('stopAudio');
      } catch (_) {}
    }
    super.dispose();
  }

  Future<void> _toggleSpeed() async {
    setState(() {
      if (_playbackSpeed == 1.0) {
        _playbackSpeed = 1.5;
      } else if (_playbackSpeed == 1.5) {
        _playbackSpeed = 2.0;
      } else {
        _playbackSpeed = 1.0;
      }
    });

    if (_isPlaying) {
      final hasRealFile = _hasLocalAudioFile();
      if (hasRealFile) {
        try {
          await _audioChannel.invokeMethod('setPlaybackSpeed', {
            'speed': _playbackSpeed,
          });
        } catch (_) {}
      } else {
        try {
          await _audioChannel.invokeMethod('stopAudio');
          await _audioChannel.invokeMethod('playVoiceNoteTone', {
            'duration':
                ((_totalDurationMs - _elapsedMs) / 1000).ceil().clamp(1, 3600),
            'speed': _playbackSpeed,
          });
        } catch (_) {}
      }
      _startPlaybackTimer();
    }
  }

  bool _hasLocalAudioFile() {
    final path = widget.audioPath;
    if (path == null || path.isEmpty || kIsWeb) return false;
    try {
      return File(path).existsSync();
    } catch (_) {
      return false;
    }
  }

  void _startPlaybackTimer() {
    _playTimer?.cancel();
    const tickMs = 100;
    _playTimer = Timer.periodic(const Duration(milliseconds: tickMs), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _elapsedMs += (tickMs * _playbackSpeed).round();
        _progress = (_elapsedMs / _totalDurationMs).clamp(0.0, 1.0);

        if (_elapsedMs >= _totalDurationMs) {
          _progress = 0.0;
          _elapsedMs = 0;
          _isPlaying = false;
          if (_activeInstanceNotifier.value == identityHashCode(this)) {
            _activeInstanceNotifier.value = null;
          }
          try {
            _audioChannel.invokeMethod('stopAudio');
          } catch (_) {}
          timer.cancel();
        }
      });
    });
  }

  Future<void> _seekToRatio(double ratio) async {
    final clamped = ratio.clamp(0.0, 0.98);
    setState(() {
      _progress = clamped;
      _elapsedMs = (clamped * _totalDurationMs).round();
    });
    if (_isPlaying) {
      await _startAudioPlayback();
    }
  }

  Future<void> _startAudioPlayback() async {
    final path = widget.audioPath;
    try {
      final res = await _audioChannel.invokeMethod<dynamic>('playAudioFile', {
        'path': path,
        'duration':
            ((_totalDurationMs - _elapsedMs) / 1000).ceil().clamp(1, 3600),
        'speed': _playbackSpeed,
        'seekMs': _elapsedMs,
      });
      if (res is Map && mounted) {
        final durMs = (res['durationMs'] as num?)?.toInt();
        if (durMs != null && durMs > 0) {
          setState(() {
            _totalDurationMs = durMs;
            _totalDurationSeconds = (durMs / 1000).ceil().clamp(1, 3600);
            final min = _totalDurationSeconds ~/ 60;
            final sec = _totalDurationSeconds % 60;
            _formattedDuration = '$min:${sec.toString().padLeft(2, '0')}';
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _togglePlay() async {
    HapticFeedback.lightImpact();
    if (_isPlaying) {
      _playTimer?.cancel();
      if (_activeInstanceNotifier.value == identityHashCode(this)) {
        _activeInstanceNotifier.value = null;
      }
      try {
        await _audioChannel.invokeMethod('stopAudio');
      } catch (_) {}
      if (mounted) {
        setState(() => _isPlaying = false);
      }
    } else {
      _activeInstanceNotifier.value = identityHashCode(this);
      setState(() {
        _isPlaying = true;
        if (_elapsedMs >= _totalDurationMs) {
          _elapsedMs = 0;
          _progress = 0.0;
        }
      });
      await _startAudioPlayback();
      if (mounted && _isPlaying) {
        _startPlaybackTimer();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_waveformHeights.isEmpty) {
      _initVoiceData();
    }
    final subtextColor = widget.isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

    final currentSec =
        (_elapsedMs / 1000).floor().clamp(0, _totalDurationSeconds);
    final displayTime = _isPlaying || _elapsedMs > 0
        ? '${currentSec ~/ 60}:${(currentSec % 60).toString().padLeft(2, '0')}'
        : _formattedDuration;

    final waveWidth = 120.w;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // User Avatar with microphone badge
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 20.r,
                  backgroundColor: widget.isDark
                      ? AppColors.surfaceDark
                      : Colors.grey.shade300,
                  child: Icon(Icons.person, size: 24.r, color: subtextColor),
                ),
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.grey,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.mic,
                      size: 11,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(width: 8.w),

            // Interactive Play / Pause Button
            GestureDetector(
              onTap: _togglePlay,
              child: CircleAvatar(
                radius: 17.r,
                backgroundColor: AppColors.primary,
                child: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 20.r,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(width: 8.w),

            // Interactive Seekable Waveform Visualizer
            GestureDetector(
              onTapDown: (details) {
                if (waveWidth > 0) {
                  _seekToRatio(details.localPosition.dx / waveWidth);
                }
              },
              child: SizedBox(
                width: waveWidth,
                height: 30.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: List.generate(_waveformHeights.length, (index) {
                    final barProgress = index / _waveformHeights.length;
                    final isPlayed = barProgress <= _progress;
                    return Container(
                      width: 2.2.w,
                      height: _waveformHeights[index].clamp(5.0, 26.0).h,
                      decoration: BoxDecoration(
                        color: isPlayed
                            ? (widget.isMe
                                ? AppColors.primary
                                : const Color(0xFF53BDEB))
                            : (widget.isDark
                                ? Colors.grey.shade600
                                : Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    );
                  }),
                ),
              ),
            ),
            SizedBox(width: 6.w),

            // Playback Speed Toggle Pill (1x / 1.5x / 2x)
            GestureDetector(
              onTap: _toggleSpeed,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: widget.isDark
                      ? Colors.grey.shade800
                      : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  '${_playbackSpeed == 1.0 ? "1" : _playbackSpeed}x',
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    color: widget.isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),

        // Real Duration & Timestamp & Status
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              displayTime,
              style: AppTextStyles.labelSmall.copyWith(
                color: subtextColor,
                fontSize: 11.sp,
                fontWeight: _isPlaying ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            SizedBox(width: 20.w),
            if (widget.isPinned) ...[
              Icon(Icons.push_pin, size: 12.r, color: subtextColor),
              SizedBox(width: 3.w),
            ],
            if (widget.isStarred) ...[
              const Icon(Icons.star, size: 12, color: Colors.amber),
              SizedBox(width: 3.w),
            ],
            Text(
              widget.time,
              style: AppTextStyles.labelSmall.copyWith(
                color: subtextColor,
                fontSize: 11.sp,
              ),
            ),
            if (widget.isMe) ...[
              SizedBox(width: 4.w),
              const Icon(
                Icons.done,
                size: 15,
                color: Colors.grey,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _MapGridPainter extends CustomPainter {
  final bool isDark;
  const _MapGridPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isDark ? Colors.white10 : Colors.black12)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 30) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 25) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    final avenuePaint = Paint()
      ..color = (isDark
          ? Colors.teal.withValues(alpha: 0.15)
          : Colors.orange.withValues(alpha: 0.2))
      ..strokeWidth = 3;
    canvas.drawLine(Offset(0, size.height * 0.3),
        Offset(size.width, size.height * 0.7), avenuePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
