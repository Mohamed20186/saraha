import 'package:dartz/dartz.dart';

import '../../../../core/entities/upload_file.dart';
import '../../../../core/error/error_handler.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/messages_repository.dart';
import '../datasources/messages_remote_data_source.dart';

class MessagesRepositoryImpl implements MessagesRepository {
  MessagesRepositoryImpl(this.remote);
  final MessagesRemoteDataSource remote;

  @override
  Future<Either<Failure, MessagesPage>> list({
    required int page,
    required int limit,
    required MessageFilter filter,
  }) =>
      guard(() => remote.list(page: page, limit: limit, filter: filter));

  @override
  Future<Either<Failure, Message>> update(
    String id, {
    bool? isRead,
    bool? isStarred,
  }) =>
      guard(
        () => remote.update(id, {
          if (isRead != null) 'isRead': isRead,
          if (isStarred != null) 'isStarred': isStarred,
        }),
      );

  @override
  Future<Either<Failure, Unit>> delete(String id) => guard(() async {
        await remote.delete(id);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> send({
    required String userId,
    String? content,
    List<UploadFile> attachments = const [],
  }) =>
      guard(() async {
        await remote.send(
          userId: userId,
          content: content,
          attachments: attachments,
        );
        return unit;
      });
}
