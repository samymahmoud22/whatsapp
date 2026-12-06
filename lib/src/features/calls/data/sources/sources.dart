import 'package:clone_whatsapp_round34/src/core/enums/app_enums.dart';
import 'package:clone_whatsapp_round34/src/features/calls/domain/entities/entities.dart';

abstract class CallsRemoteDataSource {
  Future<List<CallEntity>> getCalls();
  Future<void> addCall(CallEntity call);
  Future<void> clearCalls();
}

class CallsRemoteDataSourceImpl implements CallsRemoteDataSource {
  final bool seedDemo;
  CallsRemoteDataSourceImpl({this.seedDemo = true}) {
    if (!seedDemo) _mockCalls.clear();
  }
  final List<CallEntity> _mockCalls = [
    const CallEntity(
      id: 'c1',
      callerName: 'Ahmed Ali',
      callerAvatar: 'assets/images/circle.png',
      timestamp: 'Today, 10:30 AM',
      callType: CallType.audio,
      callDirection: CallDirection.incoming,
      duration: '04:12',
    ),
    const CallEntity(
      id: 'c2',
      callerName: 'Sarah Connor',
      callerAvatar: 'assets/images/circle.png',
      timestamp: 'Today, 9:15 AM',
      callType: CallType.video,
      callDirection: CallDirection.missed,
      duration: '00:00',
    ),
    const CallEntity(
      id: 'c3',
      callerName: 'Mariam Khaled',
      callerAvatar: 'assets/images/circle.png',
      timestamp: 'Yesterday, 8:40 PM',
      callType: CallType.audio,
      callDirection: CallDirection.outgoing,
      duration: '12:05',
    ),
    const CallEntity(
      id: 'c4',
      callerName: 'Mohamed Abouzaid',
      callerAvatar: 'assets/images/circle.png',
      timestamp: 'Sunday, 3:20 PM',
      callType: CallType.video,
      callDirection: CallDirection.incoming,
      duration: '18:40',
    ),
  ];

  @override
  Future<List<CallEntity>> getCalls() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return List.from(_mockCalls);
  }

  @override
  Future<void> addCall(CallEntity call) async {
    if (!seedDemo) {
      throw UnsupportedError('Calling service is not connected yet.');
    }
    final idx = _mockCalls.indexWhere((c) => c.id == call.id);
    if (idx != -1) {
      _mockCalls[idx] = call;
    } else {
      _mockCalls.insert(0, call);
    }
  }

  @override
  Future<void> clearCalls() async {
    await Future.delayed(const Duration(milliseconds: 100));
    _mockCalls.clear();
  }
}
