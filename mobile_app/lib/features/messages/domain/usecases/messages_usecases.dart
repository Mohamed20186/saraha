import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/entities/upload_file.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/message.dart';
import '../repositories/messages_repository.dart';

class ListMessagesParams extends Equatable {
  const ListMessagesParams({
    required this.page,
    this.limit = 10,
    this.filter = MessageFilter.all,
  });
  final int page;
  final int limit;
  final MessageFilter filter;

  @override
  List<Object?> get props => [page, limit, filter];
}

class ListMessagesUseCase implements UseCase<MessagesPage, ListMessagesParams> {
  ListMessagesUseCase(this._repository);
  final MessagesRepository _repository;

  @override
  Future<Either<Failure, MessagesPage>> call(ListMessagesParams p) =>
      _repository.list(page: p.page, limit: p.limit, filter: p.filter);
}

class UpdateMessageParams extends Equatable {
  const UpdateMessageParams(this.id, {this.isRead, this.isStarred});
  final String id;
  final bool? isRead;
  final bool? isStarred;

  @override
  List<Object?> get props => [id, isRead, isStarred];
}

class UpdateMessageUseCase implements UseCase<Message, UpdateMessageParams> {
  UpdateMessageUseCase(this._repository);
  final MessagesRepository _repository;

  @override
  Future<Either<Failure, Message>> call(UpdateMessageParams p) =>
      _repository.update(p.id, isRead: p.isRead, isStarred: p.isStarred);
}

class DeleteMessageUseCase implements UseCase<Unit, String> {
  DeleteMessageUseCase(this._repository);
  final MessagesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String id) => _repository.delete(id);
}

class SendMessageParams extends Equatable {
  const SendMessageParams({
    required this.userId,
    this.content,
    this.attachments = const [],
  });
  final String userId;
  final String? content;
  final List<UploadFile> attachments;

  @override
  List<Object?> get props => [userId, content, attachments];
}

class SendMessageUseCase implements UseCase<Unit, SendMessageParams> {
  SendMessageUseCase(this._repository);
  final MessagesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SendMessageParams p) => _repository.send(
        userId: p.userId,
        content: p.content,
        attachments: p.attachments,
      );
}
