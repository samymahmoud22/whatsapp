import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/di/service_locator.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/repositories/repositories.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StarredMessagesPage extends StatefulWidget {
  const StarredMessagesPage({super.key});

  @override
  State<StarredMessagesPage> createState() => _StarredMessagesPageState();
}

class _StarredMessagesPageState extends State<StarredMessagesPage> {
  List<Map<String, dynamic>> _starredMessages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStarred();
  }

  Future<void> _loadStarred() async {
    final res = await sl<HomeRepository>().getStarredMessages();
    if (!mounted) return;
    res.fold(
      (_) => setState(() => _isLoading = false),
      (list) => setState(() {
        _starredMessages = list;
        _isLoading = false;
      }),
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
        title: Text(S.of(context).menu_starred_messages),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _starredMessages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.star_border, size: 72.r, color: subtextColor),
                      SizedBox(height: 16.h),
                      Text(
                        "No starred messages yet",
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: subtextColor),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        "Tap and hold any message in a chat to star it",
                        style: AppTextStyles.labelSmall
                            .copyWith(color: subtextColor),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  itemCount: _starredMessages.length,
                  itemBuilder: (context, index) {
                    final item = _starredMessages[index];
                    final chatId = item['chatId'] as String? ?? '1';
                    final chatName = item['chatName'] as String? ?? '';
                    final sender = item['sender'] as String? ?? '';
                    final date = item['date'] as String? ?? '';
                    final message = item['message'] as String? ?? '';
                    final msgIndex = item['index'] as int? ?? 0;

                    return InkWell(
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          RoutesName.chat,
                          arguments: {
                            'chatId': chatId,
                            'contactName': chatName,
                            'contactAvatar': '',
                            'isOnline': true,
                          },
                        ).then((_) => _loadStarred());
                      },
                      child: Card(
                        margin: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 6.h),
                        color: isDark ? AppColors.surfaceDark : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          side: BorderSide(
                            color: isDark
                                ? Colors.grey.shade800
                                : Colors.grey.shade200,
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(12.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 16.r,
                                    backgroundColor: isDark
                                        ? AppColors.surfaceDark
                                        : Colors.grey.shade300,
                                    child: Icon(Icons.person,
                                        size: 18.r, color: subtextColor),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: Text(
                                      sender == 'You'
                                          ? 'You → $chatName'
                                          : sender,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.titleMedium.copyWith(
                                        color: textColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    date,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: subtextColor,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.star,
                                        color: Colors.amber, size: 20),
                                    onPressed: () async {
                                      await sl<HomeRepository>()
                                          .toggleStarMessage(chatId, msgIndex);
                                      await _loadStarred();
                                    },
                                  ),
                                ],
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                message,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: textColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
