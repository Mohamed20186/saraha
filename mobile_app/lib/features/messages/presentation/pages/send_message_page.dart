import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/entities/upload_file.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/file_picker.dart';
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
    if (picked.isEmpty) return;
    setState(() {
      _files.addAll(picked);
      if (_files.length > _maxFiles) _files.removeRange(_maxFiles, _files.length);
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
        } else if (state.status == SendStatus.error && state.recipient != null) {
          showMessage(context, state.failure!.message, error: true);
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            leading: BackButton(onPressed: _leave),
            actions: const [LanguageButton()],
          ),
          body: SafeArea(child: _body(context, state)),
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
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, size: 72, color: Colors.green),
                const SizedBox(height: 12),
                Text(context.tr('sent_ok')),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: context.read<SendMessageCubit>().reset,
                  child: Text(context.tr('send_another')),
                ),
              ],
            ),
          ),
        );

      default:
        final sending = state.status == SendStatus.sending;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(context.tr('send_to'),
                style: Theme.of(context).textTheme.bodyMedium),
            Text(
              state.recipient?.fullName ?? '',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _text,
              maxLines: 8,
              minLines: 5,
              maxLength: 5000,
              decoration: InputDecoration(hintText: context.tr('message_hint')),
            ),
            Wrap(
              spacing: 8,
              children: [
                for (var i = 0; i < _files.length; i++)
                  InputChip(
                    avatar: const Icon(Icons.image, size: 18),
                    label: Text(_files[i].name, overflow: TextOverflow.ellipsis),
                    onDeleted: () => setState(() => _files.removeAt(i)),
                  ),
              ],
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: (sending || _files.length >= _maxFiles)
                    ? null
                    : _attach,
                icon: const Icon(Icons.attach_file),
                label: Text(context.tr('attach')),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: sending ? null : _send,
              child: sending
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.tr('send')),
            ),
          ],
        );
    }
  }
}
