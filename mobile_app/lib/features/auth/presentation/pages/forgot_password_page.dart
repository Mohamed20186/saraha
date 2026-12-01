import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/auth_shell.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/snackbar.dart';
import '../cubit/password_reset_cubit.dart';
import '../validators.dart';

/// Step 1 of "forgot password": ask for the email, the backend emails a code.
class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key, this.initialEmail = ''});

  /// Pre-filled from the login form when the user came from there.
  final String initialEmail;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<PasswordResetCubit>(),
        child: _ForgotView(initialEmail: initialEmail),
      );
}

class _ForgotView extends StatefulWidget {
  const _ForgotView({required this.initialEmail});

  final String initialEmail;

  @override
  State<_ForgotView> createState() => _ForgotViewState();
}

class _ForgotViewState extends State<_ForgotView> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<PasswordResetCubit>().requestCode(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PasswordResetCubit, PasswordResetState>(
      listener: (context, state) {
        if (state is ResetCodeSent) {
          showMessage(context, context.tr('forgot_sent'));
          context.go(
            '${Routes.resetPassword}?email=${Uri.encodeQueryComponent(state.email)}',
          );
        } else if (state is PasswordResetError) {
          showMessage(context, state.failure.message, error: true);
        }
      },
      builder: (context, state) {
        final loading = state is PasswordResetLoading;
        return AuthShell(
          title: context.tr('forgot_title'),
          subtitle: Text(context.tr('forgot_hint')),
          footer: TextButton(
            onPressed: () => context.go(Routes.login),
            child: Text(context.tr('back_to_login')),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _email,
                  label: context.tr('email'),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                  validator: (v) => Validators.email(context, v),
                  onSubmitted: _submit,
                ),
                const SizedBox(height: 20),
                GradientButton(
                  label: context.tr('send_code'),
                  loading: loading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
