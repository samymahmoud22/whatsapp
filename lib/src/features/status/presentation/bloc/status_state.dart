import 'package:clone_whatsapp_round34/src/features/status/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

enum StatusLoadingStatus { initial, loading, loaded, failure }

class StatusState extends Equatable {
  final StatusLoadingStatus status;
  final List<UserStatusEntity> statuses;
  final String? errorMessage;

  const StatusState({
    this.status = StatusLoadingStatus.initial,
    this.statuses = const [],
    this.errorMessage,
  });

  bool get isLoading => status == StatusLoadingStatus.loading;
  bool get isLoaded => status == StatusLoadingStatus.loaded;

  UserStatusEntity? get myStatus {
    try {
      return statuses.firstWhere((s) => s.isMyStatus);
    } catch (_) {
      return null;
    }
  }

  List<UserStatusEntity> get recentStatuses =>
      statuses.where((s) => !s.isMyStatus && !s.isViewed).toList();

  List<UserStatusEntity> get viewedStatuses =>
      statuses.where((s) => !s.isMyStatus && s.isViewed).toList();

  StatusState copyWith({
    StatusLoadingStatus? status,
    List<UserStatusEntity>? statuses,
    String? errorMessage,
  }) {
    return StatusState(
      status: status ?? this.status,
      statuses: statuses ?? this.statuses,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, statuses, errorMessage];
}

