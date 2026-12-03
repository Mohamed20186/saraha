import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/entities/upload_file.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/file_picker.dart';
import '../../../../core/animations/pop_in.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/ambient_background.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../../core/widgets/language_button.dart';
import '../../../../core/widgets/snackbar.dart';
import '../cubit/send_message_cubit.dart';

/// Public page: `/u/<userId>`. Anyone can send an anonymous message.
class SendMessagePage extends StatelessWidget {
  const SendMessagePage({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<SendMessageCubit>()..loadRecipient(userId),
        child: _SendView(userId: userId),
      );
}

class _SendView extends StatefulWidget {
  const _SendView({required this.userId});
  final String userId;

  @override
  State<_SendView> createState() => _SendViewState();
}

class _SendViewState extends State<_SendView> {
  static const _maxFiles = 3;
  final _text = TextEditingController();
  final List<UploadFile> _files = [];

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _attach() async {
    final picked = await pickImages(multiple: true, max: _maxFiles);
    // The gallery can stay open while the user leaves this page; calling
    // setState after dispose crashes, so check mounted first.
    if (picked.isEmpty || !mounted) return;
    setState(() {
      _files.addAll(picked);
      if (_files.length > _maxFiles) {
        _files.removeRange(_maxFiles, _files.length);
      }
    });
  }

  void _send() {
    final text = _text.text.trim();
    if (text.isEmpty && _files.isEmpty) {
      showMessage(context, context.tr('message_empty'), error: true);
      return;
    }
    context.read<SendMessageCubit>().send(
          userId: widget.userId,
          content: text.isEmpty ? null : text,
          attachments: List.of(_files),
        );
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SendMessageCubit, SendMessageState>(
      listener: (context, state) {
        if (state.status == SendStatus.sent) {
          _text.clear();
          setState(_files.clear);
        } else if (state.status == SendStatus.error &&
            state.recipient != null) {
          showMessage(context, state.failure!.message, error: true);
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            leading: BackButton(onPressed: _leave),
            actions: const [LanguageButton()],
          ),
          extendBodyBehindAppBar: true,
          body: AmbientBackground(
            child: SafeArea(child: _body(context, state)),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, SendMessageState state) {
    switch (state.status) {
      case SendStatus.loadingRecipient:
        return const Center(child: CircularProgressIndicator());

      case SendStatus.error when state.recipient == null:
        // The profile could not be loaded (wrong id, no network...).
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(state.failure!.message),
              TextButton(
                onPressed: () => context
                    .read<SendMessageCubit>()
                    .loadRecipient(widget.userId),
                child: Text(context.tr('retry')),
              ),
            ],
          ),
        );

      case SendStatus.sent:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: AppCard(
              enterDelay: Duration.zero,
              enterScale: 0.9,
              color: AppColors.emerald50,
              borderColor: AppColors.emerald700.withValues(alpha: 0.2),
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PopIn(
                    child: Icon(Icons.check_circle,
                        size: 56, color: AppColors.emerald700),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.tr('sent_ok'),
                    style: const TextStyle(
                      color: AppColors.emerald700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: context.read<SendMessageCubit>().reset,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      backgroundColor: Colors.white,
                    ),
                    child: Text(context.tr('send_another')),
                  ),
                ],
              ),
            ),
          ),
        );

      default:
        final sending = state.status == SendStatus.sending;
        final name = state.recipient?.fullName ?? '';
        final count = _text.text.length;
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: AppCard(
                enterDelay: Duration.zero,
                enterScale: 0.97,
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: PopIn(
                        child: UserAvatar(
                          name: name,
                          image: state.recipient?.image,
                          size: 84,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('send_to'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.slate500),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _text,
                      maxLines: 6,
                      minLines: 5,
                      maxLength: 5000,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: context.tr('message_hint'),
                        counterText: '',
                      ),
                    ),
                    if (_files.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Wrap(
                          spacing: 8,
                          children: [
                            for (var i = 0; i < _files.length; i++)
                              InputChip(
                                avatar: const Icon(Icons.image, size: 18),
                                label: Text(_files[i].name,
                                    overflow: TextOverflow.ellipsis),
                                onDeleted: () =>
                                    setState(() => _files.removeAt(i)),
                              ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: (sending || _files.length >= _maxFiles)
                              ? null
                              : _attach,
                          icon: const Icon(Icons.attach_file, size: 18),
                          label: Text(context.tr('attach')),
                        ),
                        const Spacer(),
                        Text(
                          '$count/5000',
                          style: TextStyle(
                            fontSize: 12,
                            color: count > 4500
                                ? AppColors.amber400
                                : AppColors.slate400,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GradientButton(
                      label: context.tr('send'),
                      icon: Icons.send,
                      loading: sending,
                      onPressed: sending ? null : _send,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    }
  }
}
