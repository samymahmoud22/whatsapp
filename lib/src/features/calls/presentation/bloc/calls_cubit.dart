import 'package:clone_whatsapp_round34/src/core/enums/app_enums.dart';
import 'package:clone_whatsapp_round34/src/features/calls/domain/entities/entities.dart';
import 'package:clone_whatsapp_round34/src/features/calls/domain/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'calls_state.dart';

class CallsCubit extends Cubit<CallsState> {
  final CallsRepository callsRepository;

  CallsCubit({required this.callsRepository}) : super(const CallsState());

  Future<void> fetchCalls() async {
    emit(state.copyWith(status: CallsLoadingStatus.loading));
    final result = await callsRepository.getCalls();
    result.fold(
      (failure) => emit(state.copyWith(
        status: CallsLoadingStatus.failure,
        errorMessage: failure.message ?? 'Failed to load calls',
      )),
      (calls) => emit(state.copyWith(
        status: CallsLoadingStatus.loaded,
        calls: calls,
      )),
    );
  }

  Future<void> logOutgoingCall({
    required String callerName,
    required CallType callType,
    String duration = '00:00',
  }) async {
    await logCall(
      callerName: callerName,
      callType: callType,
      direction: CallDirection.outgoing,
      duration: duration,
    );
  }

  Future<void> logCall({
    required String callerName,
    required CallType callType,
    required CallDirection direction,
    String duration = '00:00',
  }) async {
    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final ampm = now.hour >= 12 ? 'PM' : 'AM';
    final call = CallEntity(
      id: 'c_${now.millisecondsSinceEpoch}',
      callerName: callerName,
      callerAvatar: 'assets/images/circle.png',
      timestamp: 'Today, $hour:$minute $ampm',
      callType: callType,
      callDirection: direction,
      duration: duration,
    );
    final result = await callsRepository.addCall(call);
    result.fold(
      (failure) => emit(state.copyWith(
          status: CallsLoadingStatus.failure, errorMessage: failure.message)),
      (_) => emit(state.copyWith(calls: [call, ...state.calls])),
    );
  }

  Future<void> updateLatestCallDuration(String duration) async {
    if (state.calls.isEmpty || duration.isEmpty) return;
    final latest = state.calls.first;
    final updated = latest.copyWith(duration: duration);
    await callsRepository.addCall(updated);
    final updatedList = [updated, ...state.calls.skip(1)];
    emit(state.copyWith(calls: updatedList));
  }

  Future<void> clearCalls() async {
    await callsRepository.clearCalls();
    emit(state.copyWith(calls: []));
  }
}
