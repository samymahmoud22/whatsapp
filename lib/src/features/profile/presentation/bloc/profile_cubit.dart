import 'package:clone_whatsapp_round34/src/features/profile/domain/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepository profileRepository;

  ProfileCubit({required this.profileRepository}) : super(const ProfileState());

  Future<void> loadProfile() async {
    emit(state.copyWith(isLoading: true));
    final result = await profileRepository.getProfile();
    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      )),
      (user) => emit(state.copyWith(
        isLoading: false,
        user: user,
      )),
    );
  }

  Future<void> updateName(String name) async {
    final result = await profileRepository.updateName(name);
    result.fold(
      (_) {},
      (user) => emit(state.copyWith(user: user)),
    );
  }

  Future<void> updateBio(String bio) async {
    final result = await profileRepository.updateBio(bio);
    result.fold(
      (_) {},
      (user) => emit(state.copyWith(user: user)),
    );
  }

  Future<void> updateAvatar(String avatarPath) async {
    final result = await profileRepository.updateAvatar(avatarPath);
    result.fold(
      (_) {},
      (user) => emit(state.copyWith(user: user)),
    );
  }
}

