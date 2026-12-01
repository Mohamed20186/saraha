import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/entities/upload_file.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class GetProfileUseCase implements UseCase<UserProfile, NoParams> {
  GetProfileUseCase(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Either<Failure, UserProfile>> call(NoParams params) =>
      _repository.getProfile();
}

class UpdateProfileParams extends Equatable {
  const UpdateProfileParams({this.firstName, this.lastName, this.phone});
  final String? firstName;
  final String? lastName;
  final String? phone;

  @override
  List<Object?> get props => [firstName, lastName, phone];
}

class UpdateProfileUseCase implements UseCase<UserProfile, UpdateProfileParams> {
  UpdateProfileUseCase(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Either<Failure, UserProfile>> call(UpdateProfileParams p) =>
      _repository.updateProfile(
        firstName: p.firstName,
        lastName: p.lastName,
        phone: p.phone,
      );
}

class UploadProfileImageUseCase implements UseCase<UserProfile, UploadFile> {
  UploadProfileImageUseCase(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Either<Failure, UserProfile>> call(UploadFile file) =>
      _repository.uploadImage(file);
}

class GetPublicProfileUseCase implements UseCase<UserProfile, String> {
  GetPublicProfileUseCase(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Either<Failure, UserProfile>> call(String userId) =>
      _repository.getPublicProfile(userId);
}

class DeleteAccountUseCase implements UseCase<Unit, String> {
  DeleteAccountUseCase(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String password) =>
      _repository.deleteAccount(password);
}
