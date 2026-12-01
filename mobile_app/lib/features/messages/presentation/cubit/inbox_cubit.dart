import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/message.dart';
import '../../domain/usecases/messages_usecases.dart';

enum InboxStatus { loading, loaded, error }

/// Lists need many fields at once (items, filter, paging...), so this state is
/// one class with copyWith instead of a sealed hierarchy.
class InboxState extends Equatable {
  const InboxState({
    this.status = InboxStatus.loading,
    this.items = const [],
    this.filter = MessageFilter.all,
    this.page = 1,
    this.hasNextPage = false,
    this.loadingMore = false,
    this.failure,
  });

  final InboxStatus status;
  final List<Message> items;
  final MessageFilter filter;
  final int page;
  final bool hasNextPage;
  final bool loadingMore;
  final Failure? failure;

  InboxState copyWith({
    InboxStatus? status,
    List<Message>? items,
    MessageFilter? filter,
    int? page,
    bool? hasNextPage,
    bool? loadingMore,
    Failure? failure,
  }) =>
      InboxState(
        status: status ?? this.status,
        items: items ?? this.items,
        filter: filter ?? this.filter,
        page: page ?? this.page,
        hasNextPage: hasNextPage ?? this.hasNextPage,
        loadingMore: loadingMore ?? this.loadingMore,
        failure: failure,
      );

  @override
  List<Object?> get props =>
      [status, items, filter, page, hasNextPage, loadingMore, failure];
}

class InboxCubit extends Cubit<InboxState> {
  InboxCubit({
    required this.listUseCase,
    required this.updateUseCase,
    required this.deleteUseCase,
  }) : super(const InboxState());

  final ListMessagesUseCase listUseCase;
  final UpdateMessageUseCase updateUseCase;
  final DeleteMessageUseCase deleteUseCase;

  static const _pageSize = 10;

  /// First page (also used for pull-to-refresh and when the filter changes).
  Future<void> load({MessageFilter? filter}) async {
    final f = filter ?? state.filter;
    emit(InboxState(filter: f)); // back to the loading state
    final result =
        await listUseCase(ListMessagesParams(page: 1, limit: _pageSize, filter: f));
    result.fold(
      (failure) => emit(InboxState(
        status: InboxStatus.error,
        filter: f,
        failure: failure,
      )),
      (page) => emit(InboxState(
        status: InboxStatus.loaded,
        filter: f,
        items: page.items,
        hasNextPage: page.hasNextPage,
      )),
    );
  }

  Future<void> loadMore() async {
    if (!state.hasNextPage || state.loadingMore) return;
    emit(state.copyWith(loadingMore: true));
    final next = state.page + 1;
    final result = await listUseCase(
      ListMessagesParams(page: next, limit: _pageSize, filter: state.filter),
    );
    result.fold(
      (failure) => emit(state.copyWith(loadingMore: false, failure: failure)),
      (page) => emit(state.copyWith(
        items: [...state.items, ...page.items],
        page: next,
        hasNextPage: page.hasNextPage,
        loadingMore: false,
      )),
    );
  }

  Future<void> toggleStar(Message m) =>
      _update(m, isStarred: !m.isStarred);

  Future<void> markRead(Message m) async {
    if (!m.isRead) await _update(m, isRead: true);
  }

  /// Replaces the message in the list with the server's version.
  Future<void> _update(Message m, {bool? isRead, bool? isStarred}) async {
    final result = await updateUseCase(
      UpdateMessageParams(m.id, isRead: isRead, isStarred: isStarred),
    );
    result.fold(
      (failure) => emit(state.copyWith(failure: failure)),
      (updated) {
        var items = [
          for (final x in state.items) x.id == updated.id ? updated : x,
        ];
        // Un-starring while looking at "starred" removes it from the list.
        if (state.filter == MessageFilter.starred && !updated.isStarred) {
          items = items.where((x) => x.id != updated.id).toList();
        }
        emit(state.copyWith(items: items));
      },
    );
  }

  Future<void> delete(Message m) async {
    final result = await deleteUseCase(m.id);
    result.fold(
      (failure) => emit(state.copyWith(failure: failure)),
      (_) => emit(state.copyWith(
        items: state.items.where((x) => x.id != m.id).toList(),
      )),
    );
  }
}
