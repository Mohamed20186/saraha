import 'dart:async';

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
import '../validators.dart';

/// Step 2 of signup: the 6-digit code that was emailed (OTP).
class ConfirmEmailPage extends StatelessWidget {
  const ConfirmEmailPage({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<AuthCubit>(),
        child: _ConfirmEmailView(email: email),
      );
}

class _ConfirmEmailView extends StatefulWidget {
  const _ConfirmEmailView({required this.email});

  final String email;

  @override
  State<_ConfirmEmailView> createState() => _ConfirmEmailViewState();
}

class _ConfirmEmailViewState extends State<_ConfirmEmailView> {
  static const _cooldownSeconds = 60;

  final _formKey = GlobalKey<FormState>();
  final _otp = TextEditingController();
  Timer? _timer;
  int _secondsLeft = _cooldownSeconds;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  // The backend limits how often a code can be resent, so the button waits.
  void _startCooldown() {
    _timer?.cancel();
    setState(() => _secondsLeft = _cooldownSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) t.cancel();
      setState(() => _secondsLeft--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otp.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().confirmEmail(widget.email, _otp.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is EmailConfirmed) {
          showMessage(context, context.tr('email_confirmed'));
          context.go(Routes.login);
        } else if (state is OtpResent) {
          showMessage(context, context.tr('code_sent'));
          _startCooldown();
        } else if (state is AuthError) {
          showMessage(context, state.failure.message, error: true);
        }
      },
      builder: (context, state) {
        final loading = state is AuthLoading;
        return Scaffold(
          appBar: AppBar(
            title: Text(context.tr('confirm_email_title')),
            actions: const [LanguageButton()],
          ),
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
                        Text(context.tr('confirm_email_hint')),
                        const SizedBox(height: 4),
                        Text(
                          widget.email,
                          textDirection: TextDirection.ltr,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 24),
                        AppTextField(
                          controller: _otp,
                          label: context.tr('otp'),
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          textInputAction: TextInputAction.done,
                          validator: (v) => Validators.otp(context, v),
                          onSubmitted: _submit,
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: loading ? null : _submit,
                          child: Text(context.tr('confirm')),
                        ),
                        TextButton(
                          onPressed: (loading || _secondsLeft > 0)
                              ? null
                              : () => context
                                  .read<AuthCubit>()
                                  .resendOtp(widget.email),
                          child: Text(
                            _secondsLeft > 0
                                ? '${context.tr('resend_in')} $_secondsLeft'
                                : context.tr('resend_code'),
                          ),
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
