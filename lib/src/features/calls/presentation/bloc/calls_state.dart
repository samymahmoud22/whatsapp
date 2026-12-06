import 'package:clone_whatsapp_round34/src/features/calls/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

enum CallsLoadingStatus { initial, loading, loaded, failure }

class CallsState extends Equatable {
  final CallsLoadingStatus status;
  final List<CallEntity> calls;
  final String? errorMessage;

  const CallsState({
    this.status = CallsLoadingStatus.initial,
    this.calls = const [],
    this.errorMessage,
  });

  bool get isLoading => status == CallsLoadingStatus.loading;
  bool get isLoaded => status == CallsLoadingStatus.loaded;

  CallsState copyWith({
    CallsLoadingStatus? status,
    List<CallEntity>? calls,
    String? errorMessage,
  }) {
    return CallsState(
      status: status ?? this.status,
      calls: calls ?? this.calls,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, calls, errorMessage];
}

