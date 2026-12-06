import 'package:clone_whatsapp_round34/src/features/status/domain/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'status_state.dart';

class StatusCubit extends Cubit<StatusState> {
  final StatusRepository statusRepository;

  StatusCubit({required this.statusRepository}) : super(const StatusState());

  Future<void> fetchStatuses() async {
    emit(state.copyWith(status: StatusLoadingStatus.loading));
    final result = await statusRepository.getStatuses();
    result.fold(
      (failure) => emit(state.copyWith(
        status: StatusLoadingStatus.failure,
        errorMessage: failure.message ?? 'Failed to load statuses',
      )),
      (statuses) => emit(state.copyWith(
        status: StatusLoadingStatus.loaded,
        statuses: statuses,
      )),
    );
  }

  Future<void> addTextStatus(String text, int colorValue) async {
    final result = await statusRepository.addTextStatus(text, colorValue);
    await result.fold(
      (failure) async => emit(state.copyWith(
          status: StatusLoadingStatus.failure, errorMessage: failure.message)),
      (_) async => await fetchStatuses(),
    );
  }

  Future<void> addMediaStatus(String mediaPath, String caption) async {
    final result = await statusRepository.addMediaStatus(mediaPath, caption);
    await result.fold(
      (failure) async => emit(state.copyWith(
          status: StatusLoadingStatus.failure, errorMessage: failure.message)),
      (_) async => await fetchStatuses(),
    );
  }

  Future<void> deleteMyStory(String storyId) async {
    final result = await statusRepository.deleteMyStory(storyId);
    await result.fold(
      (failure) async => emit(state.copyWith(
          status: StatusLoadingStatus.failure, errorMessage: failure.message)),
      (_) async => await fetchStatuses(),
    );
  }

  Future<void> markAsViewed(String statusId) async {
    await statusRepository.markAsViewed(statusId);
    await fetchStatuses();
  }
}
