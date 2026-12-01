import 'package:dartz/dartz.dart';

import '../../../../core/entities/upload_file.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_profile.dart';

abstract class ProfileRepository {
  Future<Either<Failure, UserProfile>> getProfile();

  Future<Either<Failure, UserProfile>> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
  });

  /// Uploads a new profile photo and returns the refreshed profile.
  Future<Either<Failure, UserProfile>> uploadImage(UploadFile file);

  /// Public (no login needed): who will receive the message?
  Future<Either<Failure, UserProfile>> getPublicProfile(String userId);

  /// Permanent. Needs the current password.
  Future<Either<Failure, Unit>> deleteAccount(String password);
}
