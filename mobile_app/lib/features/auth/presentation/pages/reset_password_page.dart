import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/auth_shell.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/snackbar.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../cubit/password_reset_cubit.dart';
import '../validators.dart';

/// Step 2 of "forgot password": the emailed code + the new password.
class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<PasswordResetCubit>(),
        child: _ResetView(email: email),
      );
}

class _ResetView extends StatefulWidget {
  const _ResetView({required this.email});

  final String email;

  @override
  State<_ResetView> createState() => _ResetViewState();
}

class _ResetViewState extends State<_ResetView> {
  // The backend sends at most one code per minute, so "resend" waits.
  static const _cooldownSeconds = 60;

  final _formKey = GlobalKey<FormState>();
  final _otp = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  Timer? _timer;
  int _secondsLeft = _cooldownSeconds;

  @override
  void initState() {
    super.initState();
    // Opened without an email (deep link / refresh): start from step 1.
    if (widget.email.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(Routes.forgotPassword);
      });
    }
    _startCooldown();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _secondsLeft = _cooldownSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (_secondsLeft <= 1) t.cancel();
      setState(() => _secondsLeft--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otp.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<PasswordResetCubit>().reset(
          ResetPasswordParams(
            email: widget.email,
            otp: _otp.text.trim(),
            password: _password.text,
            confirmPassword: _confirm.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PasswordResetCubit, PasswordResetState>(
      listener: (context, state) {
        if (state is PasswordResetDone) {
          showMessage(context, context.tr('password_reset_done'));
          context.go(Routes.login);
        } else if (state is ResetCodeSent) {
          showMessage(context, context.tr('code_sent'));
          _startCooldown();
        } else if (state is PasswordResetError) {
          showMessage(context, state.failure.message, error: true);
        }
      },
      builder: (context, state) {
        final loading = state is PasswordResetLoading;
        return AuthShell(
          title: context.tr('reset_title'),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.tr('reset_hint')),
              Text(
                widget.email,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.brand600,
                ),
              ),
            ],
          ),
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
                  controller: _otp,
                  label: context.tr('otp'),
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  validator: (v) => Validators.otp(context, v),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _password,
                  label: context.tr('new_password'),
                  obscure: true,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: (v) => Validators.strongPassword(context, v),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _confirm,
                  label: context.tr('confirm_password'),
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  validator: (v) => v == _password.text
                      ? null
                      : context.tr('password_mismatch'),
                  onSubmitted: _submit,
                ),
                const SizedBox(height: 20),
                GradientButton(
                  label: context.tr('reset_button'),
                  loading: loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: (loading || _secondsLeft > 0)
                      ? null
                      : () => context
                          .read<PasswordResetCubit>()
                          .requestCode(widget.email, resend: true),
                  child: Text(
                    _secondsLeft > 0
                        ? '${context.tr('resend_in')} $_secondsLeft'
                        : context.tr('resend_code'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
