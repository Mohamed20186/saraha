import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saraha_mobile/core/error/failures.dart';
import 'package:saraha_mobile/features/messages/domain/entities/message.dart';
import 'package:saraha_mobile/features/messages/domain/repositories/messages_repository.dart';
import 'package:saraha_mobile/features/messages/domain/usecases/messages_usecases.dart';
import 'package:saraha_mobile/features/messages/presentation/cubit/inbox_cubit.dart';

Message msg(String id) => Message(
      id: id,
      content: id,
      attachments: const [],
      isRead: false,
      isStarred: false,
      createdAt: DateTime(2026, 12, 3),
    );

/// Page 2 of "all" is deliberately slow, so a filter change can overtake it.
class FakeMessagesRepository implements MessagesRepository {
  @override
  Future<Either<Failure, MessagesPage>> list({
    required int page,
    required int limit,
    required MessageFilter filter,
  }) async {
    if (filter == MessageFilter.unread) {
      return Right(
          MessagesPage(items: [msg('u1')], hasNextPage: false, totalItems: 1));
    }
    if (page == 1) {
      return Right(
          MessagesPage(items: [msg('m1')], hasNextPage: true, totalItems: 2));
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return Right(
        MessagesPage(items: [msg('m2')], hasNextPage: false, totalItems: 2));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

InboxCubit buildCubit() {
  final repo = FakeMessagesRepository();
  return InboxCubit(
    listUseCase: ListMessagesUseCase(repo),
    updateUseCase: UpdateMessageUseCase(repo),
    deleteUseCase: DeleteMessageUseCase(repo),
  );
}

void main() {
  test('loadMore overtaken by a filter change does not mix the pages',
      () async {
    final cubit = buildCubit();

    await cubit.load();
    expect(cubit.state.items.map((m) => m.id).toList(), ['m1']);

    // Start paging "all" (slow), then switch the filter before it lands.
    final paging = cubit.loadMore();
    await cubit.load(filter: MessageFilter.unread);
    await paging;
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.filter, MessageFilter.unread);
    expect(cubit.state.items.map((m) => m.id).toList(), ['u1']);
    expect(cubit.state.page, 1);
    await cubit.close();
  });
}
