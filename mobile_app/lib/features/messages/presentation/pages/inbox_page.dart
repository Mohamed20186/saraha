import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/language_button.dart';
import '../../../../core/widgets/snackbar.dart';
import '../../../profile/presentation/cubit/profile_cubit.dart';
import '../../domain/entities/message.dart';
import '../cubit/inbox_cubit.dart';
import '../widgets/message_tile.dart';

/// Inbox tab. InboxCubit comes from HomePage (BlocProvider above this widget).
class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  static String _filterLabel(BuildContext c, MessageFilter f) => switch (f) {
        MessageFilter.all => c.tr('filter_all'),
        MessageFilter.unread => c.tr('filter_unread'),
        MessageFilter.starred => c.tr('filter_starred'),
      };

  Future<void> _confirmDelete(BuildContext context, Message m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.tr('delete_message_q')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(c.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(c.tr('delete')),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) context.read<InboxCubit>().delete(m);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<InboxCubit>();
    return BlocListener<InboxCubit, InboxState>(
      // Show action failures (star/delete) that happen while the list is visible.
      listenWhen: (prev, curr) =>
          curr.failure != null && curr.status == InboxStatus.loaded,
      listener: (context, state) =>
          showMessage(context, state.failure!.message, error: true),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 0),
            child: Row(
              children: [
                Text(context.tr('inbox'),
                    style: Theme.of(context).textTheme.headlineSmall),
                const Spacer(),
                const LanguageButton(),
              ],
            ),
          ),
          const _ShareCard(),
          BlocBuilder<InboxCubit, InboxState>(
            buildWhen: (p, c) => p.filter != c.filter,
            builder: (context, state) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final f in MessageFilter.values)
                    ChoiceChip(
                      label: Text(_filterLabel(context, f)),
                      selected: state.filter == f,
                      onSelected: (_) => cubit.load(filter: f),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<InboxCubit, InboxState>(
              builder: (context, state) {
                switch (state.status) {
                  case InboxStatus.loading:
                    return const Center(child: CircularProgressIndicator());
                  case InboxStatus.error:
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(state.failure!.message),
                          TextButton(
                            onPressed: cubit.load,
                            child: Text(context.tr('retry')),
                          ),
                        ],
                      ),
                    );
                  case InboxStatus.loaded:
                    if (state.items.isEmpty) {
                      return Center(child: Text(context.tr('no_messages')));
                    }
                    return RefreshIndicator(
                      onRefresh: cubit.load,
                      child: ListView(
                        children: [
                          for (final m in state.items)
                            MessageTile(
                              message: m,
                              onTap: () => cubit.markRead(m),
                              onStar: () => cubit.toggleStar(m),
                              onDelete: () => _confirmDelete(context, m),
                            ),
                          if (state.hasNextPage)
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: state.loadingMore
                                  ? const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  : OutlinedButton(
                                      onPressed: cubit.loadMore,
                                      child: Text(context.tr('load_more')),
                                    ),
                            ),
                        ],
                      ),
                    );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows the user's own ID (from ProfileCubit) so they can share it.
class _ShareCard extends StatelessWidget {
  const _ShareCard();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final user = switch (state) {
          ProfileLoaded(:final user) => user,
          ProfileError(:final previous) => previous,
          _ => null,
        };
        if (user == null) return const SizedBox.shrink();
        return Card(
          margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: ListTile(
            title: Text(context.tr('share_title')),
            subtitle: Text(
              '${user.id}\n${context.tr('share_hint')}',
              textDirection: TextDirection.ltr,
            ),
            isThreeLine: true,
            trailing: IconButton(
              tooltip: context.tr('copy'),
              icon: const Icon(Icons.copy),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: user.id));
                showMessage(context, context.tr('copied'));
              },
            ),
          ),
        );
      },
    );
  }
}
