import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/entities/upload_file.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/profile_usecases.dart';

// ---- states ----
sealed class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object?> get props => [];
}

class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

/// [saved] is true right after an update so the page can show a snackbar once.
class ProfileLoaded extends ProfileState {
  const ProfileLoaded(this.user, {this.saved = false});
  final UserProfile user;
  final bool saved;

  @override
  List<Object?> get props => [user, saved];
}

class ProfileError extends ProfileState {
  const ProfileError(this.failure, {this.previous});
  final Failure failure;

  /// Last good profile, so a failed save does not blank the screen.
  final UserProfile? previous;

  @override
  List<Object?> get props => [failure, previous];
}

// ---- cubit ----
/// The logged-in user's profile (used by the inbox header and settings).
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required this.getProfileUseCase,
    required this.updateProfileUseCase,
    required this.uploadImageUseCase,
  }) : super(const ProfileLoading());

  final GetProfileUseCase getProfileUseCase;
  final UpdateProfileUseCase updateProfileUseCase;
  final UploadProfileImageUseCase uploadImageUseCase;

  UserProfile? get _current => switch (state) {
        ProfileLoaded(:final user) => user,
        ProfileError(:final previous) => previous,
        _ => null,
      };

  Future<void> load() async {
    emit(const ProfileLoading());
    final result = await getProfileUseCase(const NoParams());
    result.fold(
      (f) => emit(ProfileError(f)),
      (user) => emit(ProfileLoaded(user)),
    );
  }

  Future<void> update(UpdateProfileParams params) async {
    final previous = _current;
    final result = await updateProfileUseCase(params);
    result.fold(
      (f) => emit(ProfileError(f, previous: previous)),
      (user) => emit(ProfileLoaded(user, saved: true)),
    );
  }

  Future<void> changeImage(UploadFile file) async {
    final previous = _current;
    final result = await uploadImageUseCase(file);
    result.fold(
      (f) => emit(ProfileError(f, previous: previous)),
      (user) => emit(ProfileLoaded(user, saved: true)),
    );
  }
}
