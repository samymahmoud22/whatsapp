import '../config/backend_config.dart';
import '../widgets/unavailable_feature.dart';
import 'package:clone_whatsapp_round34/src/core/animation/animation.dart';
import 'package:clone_whatsapp_round34/src/features/auth/presentation/pages/finger_print_page.dart';
import 'package:clone_whatsapp_round34/src/features/auth/presentation/pages/login_page.dart';
import 'package:clone_whatsapp_round34/src/features/auth/presentation/pages/otp_page.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/pages/calls_page.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/pages/incoming_call_page.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/pages/video_call_page.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/pages/voice_call_page.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/pages/camera_page.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/pages/chat_page.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/pages/contact_info_page.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/pages/home_page.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/pages/new_group_page.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/pages/select_contact_page.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/pages/starred_messages_page.dart';
import 'package:clone_whatsapp_round34/src/features/profile/presentation/pages/profile_page.dart';
import 'package:clone_whatsapp_round34/src/features/settings/presentation/pages/linked_devices_page.dart';
import 'package:clone_whatsapp_round34/src/features/settings/presentation/pages/setting_page.dart';
import 'package:clone_whatsapp_round34/src/features/status/domain/entities/entities.dart';
import 'package:clone_whatsapp_round34/src/features/status/presentation/pages/status_create_page.dart';
import 'package:clone_whatsapp_round34/src/features/status/presentation/pages/status_page.dart';
import 'package:clone_whatsapp_round34/src/features/status/presentation/pages/status_view_page.dart';
import 'package:clone_whatsapp_round34/src/features/welcome/presentation/pages/welcome_page.dart';
import 'package:flutter/material.dart';
import '/src/core/error/error.dart';
import 'routes.dart';

class AppRoute {
  static Route<dynamic> generate(RouteSettings? settings) {
    if (!BackendConfig.demoMode &&
        const {
          RoutesName.voiceCalls,
          RoutesName.videoCalls,
          RoutesName.incomingCall,
          RoutesName.linkedDevices,
        }.contains(settings?.name)) {
      return CustomPageRoute(page: const UnavailableFeature());
    }
    switch (settings?.name) {
      case RoutesName.initial:
        return CustomPageRoute(page: const WelcomePage());
      case RoutesName.login:
        return CustomPageRoute(page: const LoginPage());
      case RoutesName.otp:
        return CustomPageRoute(page: const OtpPage());
      case RoutesName.fingerPrint:
        return CustomPageRoute(page: const FingerPrintPage());
      case RoutesName.home:
        return CustomPageRoute(page: const HomePage());
      case RoutesName.newGroup:
        final isBroadcast = settings?.arguments == true;
        return CustomPageRoute(page: NewGroupPage(isBroadcast: isBroadcast));
      case RoutesName.selectContact:
        return CustomPageRoute(page: const SelectContactPage());
      case RoutesName.starredMessages:
        return CustomPageRoute(page: const StarredMessagesPage());
      case RoutesName.chat:
        return CustomPageRoute(
          page: ChatPage(
            arguments: settings?.arguments as Map<String, dynamic>?,
          ),
        );
      case RoutesName.contactInfo:
        return CustomPageRoute(
          page: ContactInfoPage(
            arguments: settings?.arguments as Map<String, dynamic>?,
          ),
        );
      case RoutesName.camera:
        return CustomPageRoute(page: const CameraPage());
      case RoutesName.settings:
        return CustomPageRoute(page: const SettingPage());
      case RoutesName.linkedDevices:
        return CustomPageRoute(page: const LinkedDevicesPage());
      case RoutesName.profile:
        return CustomPageRoute(page: const ProfilePage());
      case RoutesName.status:
        return CustomPageRoute(page: const StatusPage());
      case RoutesName.statusView:
        final args = settings?.arguments;
        UserStatusEntity? status;
        List<UserStatusEntity>? allStatuses;
        int initialIndex = 0;
        if (args is UserStatusEntity) {
          status = args;
        } else if (args is Map<String, dynamic>) {
          status = args['status'] as UserStatusEntity?;
          allStatuses = args['allStatuses'] as List<UserStatusEntity>?;
          initialIndex = args['initialIndex'] as int? ?? 0;
        }
        return CustomPageRoute(
          page: StatusViewPage(
            status: status,
            allStatuses: allStatuses,
            initialIndex: initialIndex,
          ),
        );
      case RoutesName.statusCreate:
        return CustomPageRoute(page: const StatusCreatePage());
      case RoutesName.calls:
        return CustomPageRoute(page: const CallsPage());
      case RoutesName.videoCalls:
        return CustomPageRoute(
          page: VideoCallPage(
            callerName: settings?.arguments as String?,
          ),
        );
      case RoutesName.voiceCalls:
        return CustomPageRoute(
          page: VoiceCallPage(
            callerName: settings?.arguments as String?,
          ),
        );
      case RoutesName.incomingCall:
        final args = settings?.arguments as Map<String, dynamic>?;
        return CustomPageRoute(
          page: IncomingCallPage(
            callerName: args?['callerName'] as String?,
            isVideo: args?['isVideo'] as bool? ?? false,
          ),
        );
      default:
        throw const RouteException('Route not found!');
    }
  }
}
