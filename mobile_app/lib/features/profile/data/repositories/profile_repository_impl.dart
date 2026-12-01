import 'package:dartz/dartz.dart';

import '../../../../core/entities/upload_file.dart';
import '../../../../core/error/error_handler.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this.remote);
  final ProfileRemoteDataSource remote;

  @override
  Future<Either<Failure, UserProfile>> getProfile() =>
      guard(remote.getProfile);

  @override
  Future<Either<Failure, UserProfile>> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
  }) =>
      guard(
        () => remote.updateProfile({
          if (firstName != null) 'firstName': firstName,
          if (lastName != null) 'lastName': lastName,
          if (phone != null && phone.isNotEmpty) 'phone': phone,
        }),
      );

  @override
  Future<Either<Failure, UserProfile>> uploadImage(UploadFile file) =>
      guard(() => remote.uploadImage(file));

  @override
  Future<Either<Failure, UserProfile>> getPublicProfile(String userId) =>
      guard(() => remote.getPublicProfile(userId));

  @override
  Future<Either<Failure, Unit>> deleteAccount(String password) =>
      guard(() async {
        await remote.deleteAccount(password);
        return unit;
      });
}
