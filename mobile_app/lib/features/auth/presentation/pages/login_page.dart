import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/language_button.dart';
import '../../../../core/widgets/snackbar.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../cubit/session_cubit.dart';
import '../validators.dart';

/// Pattern for every screen:
///   page  -> provides its Cubit (BlocProvider, created from get_it)
///   body  -> BlocConsumer: listener = one-shot reactions (navigate, snackbar),
///            builder = rebuild the UI from the state.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<AuthCubit>(),
        child: const _LoginView(),
      );
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().login(_email.text.trim(), _password.text);
  }

  /// Public feature: send a message without an account. The user pastes the
  /// recipient's ID (or a link ending with it) and we open `/u/<id>`.
  Future<void> _askRecipient(BuildContext context) async {
    final controller = TextEditingController();
    final input = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.tr('send_anonymous')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: c.tr('enter_id_or_link')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(c.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, controller.text),
            child: Text(c.tr('continue')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (input == null || !context.mounted) return;
    // A MongoDB ObjectId is 24 hex characters.
    final id = RegExp(r'[a-fA-F0-9]{24}').firstMatch(input)?.group(0);
    if (id == null) {
      showMessage(context, context.tr('id_invalid'), error: true);
    } else {
      context.go(Routes.sendTo(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is LoginSuccess) {
          // The router redirects to /home once the session is authenticated.
          sl<SessionCubit>().loggedIn();
        } else if (state is AuthError) {
          if (state.emailToConfirm != null) {
            // Email not confirmed yet: go enter the code.
            context.go(
              '${Routes.confirmEmail}?email=${Uri.encodeQueryComponent(state.emailToConfirm!)}',
            );
          }
          showMessage(context, state.failure.message, error: true);
        }
      },
      builder: (context, state) {
        final loading = state is AuthLoading;
        return Scaffold(
          appBar: AppBar(actions: const [LanguageButton()]),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          context.tr('app_name'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        const SizedBox(height: 32),
                        AppTextField(
                          controller: _email,
                          label: context.tr('email'),
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          validator: (v) => Validators.email(context, v),
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: _password,
                          label: context.tr('password'),
                          obscure: true,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          validator: (v) => Validators.password(context, v),
                          onSubmitted: _submit,
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: loading ? null : _submit,
                          child: loading
                              ? const SizedBox.square(
                                  dimension: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(context.tr('login')),
                        ),
                        TextButton(
                          onPressed: () => context.go(Routes.signup),
                          child: Text(context.tr('no_account')),
                        ),
                        TextButton(
                          onPressed: () => _askRecipient(context),
                          child: Text(context.tr('send_anonymous')),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
