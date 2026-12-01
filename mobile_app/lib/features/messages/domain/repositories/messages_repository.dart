import 'package:dartz/dartz.dart';

import '../../../../core/entities/upload_file.dart';
import '../../../../core/error/failures.dart';
import '../entities/message.dart';

abstract class MessagesRepository {
  Future<Either<Failure, MessagesPage>> list({
    required int page,
    required int limit,
    required MessageFilter filter,
  });

  Future<Either<Failure, Message>> update(
    String id, {
    bool? isRead,
    bool? isStarred,
  });

  Future<Either<Failure, Unit>> delete(String id);

  /// Public: anyone with the user's id can send. Text, files, or both.
  Future<Either<Failure, Unit>> send({
    required String userId,
    String? content,
    List<UploadFile> attachments,
  });
}
