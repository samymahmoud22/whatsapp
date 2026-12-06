import '../../../../core/config/backend_config.dart';
import 'start_conversation_page.dart';
import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_color.dart';
import 'package:clone_whatsapp_round34/src/core/theme/app_text.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/bloc/home_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SelectContactPage extends StatefulWidget {
  const SelectContactPage({super.key});

  @override
  State<SelectContactPage> createState() => _SelectContactPageState();
}

class _SelectContactPageState extends State<SelectContactPage> {
  final List<Map<String, String>> _contacts = [
    {
      'name': 'Ahmed Ali',
      'about': 'Hey there! I am using WhatsApp.',
      'phone': '+20 100 111 2222'
    },
    {'name': 'Sarah Connor', 'about': 'Available', 'phone': '+20 111 333 4444'},
    {
      'name': 'Mohamed Abouzaid',
      'about': 'Clean Architecture advocate',
      'phone': '+20 100 123 4567'
    },
    {'name': 'Mariam Khaled', 'about': 'At work', 'phone': '+20 155 777 8888'},
    {
      'name': 'Khaled Hassan',
      'about': 'In a meeting',
      'phone': '+20 122 555 6666'
    },
    {
      'name': 'Omar Tarek',
      'about': 'Flutter developer & Tech lover',
      'phone': '+20 102 999 8888'
    },
    {
      'name': 'Nour Ibrahim',
      'about': 'Busy coding Flutter',
      'phone': '+20 109 444 3333'
    },
    {
      'name': 'Youssef Adel',
      'about': 'Urgent calls only',
      'phone': '+20 114 222 7777'
    },
  ];

  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openDirectChat(String name) async {
    final chat =
        await context.read<HomeCubit>().openOrCreateDirectChat(name: name);
    if (!mounted || chat == null) return;
    Navigator.of(context).pushReplacementNamed(
      RoutesName.chat,
      arguments: {
        'chatId': chat.id,
        'contactName': chat.name,
        'contactAvatar': chat.avatar,
        'isOnline': chat.isOnline,
        'isMuted': chat.isMuted,
        'isGroup': chat.isGroup,
      },
    );
  }

  void _showAddContactDialog() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: '+20 ');
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Text('New contact'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(S.of(context).cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final name = nameCtrl.text.trim();
                final phone = phoneCtrl.text.trim();
                if (name.isEmpty) return;
                setState(() {
                  _contacts.insert(0, {
                    'name': name,
                    'about': 'Hey there! I am using WhatsApp.',
                    'phone': phone,
                  });
                });
                Navigator.of(dialogCtx).pop();
                _openDirectChat(name);
              },
              child: Text(S.of(context).save),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!BackendConfig.demoMode) return const StartConversationPage();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final filtered = _contacts.where((c) {
      if (_query.isEmpty) return true;
      return c['name']!.toLowerCase().contains(_query.toLowerCase()) ||
          c['phone']!.contains(_query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.secondary,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: S.of(context).search_hint,
                  hintStyle: const TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: (v) => setState(() => _query = v.trim()),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select contact',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${_contacts.length} contacts',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _searchController.clear();
                  _query = '';
                }
                _isSearching = !_isSearching;
              });
            },
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        children: [
          if (!_isSearching) ...[
            ListTile(
              leading: CircleAvatar(
                radius: 22.r,
                backgroundColor: AppColors.primary,
                child: const Icon(Icons.group_add, color: Colors.white),
              ),
              title: Text(
                S.of(context).menu_new_group,
                style: AppTextStyles.titleMedium.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () {
                Navigator.of(context).pushReplacementNamed(RoutesName.newGroup);
              },
            ),
            ListTile(
              leading: CircleAvatar(
                radius: 22.r,
                backgroundColor: AppColors.primary,
                child: const Icon(Icons.person_add, color: Colors.white),
              ),
              title: Text(
                'New contact',
                style: AppTextStyles.titleMedium.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: const Icon(Icons.qr_code, color: AppColors.primary),
              onTap: _showAddContactDialog,
            ),
            ListTile(
              leading: CircleAvatar(
                radius: 22.r,
                backgroundColor: AppColors.primary,
                child: const Icon(Icons.groups, color: Colors.white),
              ),
              title: Text(
                'New community',
                style: AppTextStyles.titleMedium.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              child: Text(
                'Contacts on WhatsApp',
                style: AppTextStyles.labelMedium.copyWith(
                  color: subtextColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
          ...filtered.map(
            (c) => ListTile(
              leading: CircleAvatar(
                radius: 22.r,
                backgroundColor:
                    isDark ? AppColors.surfaceDark : Colors.grey.shade300,
                child: Text(
                  c['name']![0],
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                  ),
                ),
              ),
              title: Text(
                c['name']!,
                style: AppTextStyles.titleMedium.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                c['about']!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMedium.copyWith(color: subtextColor),
              ),
              onTap: () => _openDirectChat(c['name']!),
            ),
          ),
        ],
      ),
    );
  }
}
