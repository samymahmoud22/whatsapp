import 'package:clone_whatsapp_round34/src/core/enums/app_enums.dart';
import 'package:equatable/equatable.dart';

class CallEntity extends Equatable {
  final String id;
  final String callerName;
  final String callerAvatar;
  final String timestamp;
  final CallType callType;
  final CallDirection callDirection;
  final String duration;

  const CallEntity({
    required this.id,
    required this.callerName,
    required this.callerAvatar,
    required this.timestamp,
    required this.callType,
    required this.callDirection,
    this.duration = '00:00',
  });

  CallEntity copyWith({
    String? id,
    String? callerName,
    String? callerAvatar,
    String? timestamp,
    CallType? callType,
    CallDirection? callDirection,
    String? duration,
  }) {
    return CallEntity(
      id: id ?? this.id,
      callerName: callerName ?? this.callerName,
      callerAvatar: callerAvatar ?? this.callerAvatar,
      timestamp: timestamp ?? this.timestamp,
      callType: callType ?? this.callType,
      callDirection: callDirection ?? this.callDirection,
      duration: duration ?? this.duration,
    );
  }

  @override
  List<Object?> get props => [
        id,
        callerName,
        callerAvatar,
        timestamp,
        callType,
        callDirection,
        duration,
      ];
}
