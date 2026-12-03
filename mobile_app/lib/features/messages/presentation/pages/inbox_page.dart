import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/animations/animated_gradient.dart';
import '../../../../core/animations/fade_slide_in.dart';
import '../../../../core/animations/floating.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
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

  Future<bool> _confirmDelete(BuildContext context) async {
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
    return ok == true;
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
            padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 8, 0),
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
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final f in MessageFilter.values)
                    ChoiceChip(
                      showCheckmark: false,
                      selectedColor: AppColors.brand600,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: state.filter == f ? Colors.white : null,
                      ),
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
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Floating(
                              child: Icon(Icons.inbox,
                                  size: 42, color: AppColors.brand400),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              context.tr('no_messages'),
                              style: const TextStyle(color: AppColors.slate500),
                            ),
                          ],
                        ),
                      );
                    }
                    // ListView.builder builds only the visible tiles, so a
                    // long inbox doesn't create every entrance
                    // AnimationController (and decode every image) at once.
                    return RefreshIndicator(
                      onRefresh: cubit.load,
                      child: ListView.builder(
                        itemCount:
                            state.items.length + (state.hasNextPage ? 1 : 0),
                        itemBuilder: (context, i) {
                          if (i >= state.items.length) {
                            return Padding(
                              padding: const EdgeInsets.all(12),
                              child: state.loadingMore
                                  ? const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  : OutlinedButton(
                                      onPressed: cubit.loadMore,
                                      child: Text(context.tr('load_more')),
                                    ),
                            );
                          }
                          final m = state.items[i];
                          return MessageTile(
                            key: ValueKey(m.id),
                            index: i,
                            message: m,
                            onTap: () => cubit.markRead(m),
                            onStar: () => cubit.toggleStar(m),
                            confirmDelete: () => _confirmDelete(context),
                            onDeleted: () => cubit.delete(m),
                          );
                        },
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
        return FadeSlideIn(
          child: AnimatedGradient(
            colors: const [
              AppColors.brand600,
              AppColors.fuchsia600,
              AppColors.pink500,
            ],
            builder: (context, gradient) => Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.brand600.withValues(alpha: 0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('share_title'),
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            user.id,
                            textDirection: TextDirection.ltr,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 13),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.brand700,
                          minimumSize: const Size(0, 44),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.copy, size: 16),
                        label: Text(context.tr('copy')),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: user.id));
                          showMessage(context, context.tr('copied'));
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('share_hint'),
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
