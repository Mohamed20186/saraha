import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/language_button.dart';
import '../../../../core/widgets/snackbar.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../validators.dart';

class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<AuthCubit>(),
        child: const _SignupView(),
      );
}

class _SignupView extends StatefulWidget {
  const _SignupView();

  @override
  State<_SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<_SignupView> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [_firstName, _lastName, _email, _phone, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().signup(
          SignupParams(
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
            email: _email.text.trim(),
            phone: _phone.text.trim(),
            password: _password.text,
            confirmPassword: _confirm.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is SignupSuccess) {
          showMessage(context, context.tr('signup_done'));
          context.go(
            '${Routes.confirmEmail}?email=${Uri.encodeQueryComponent(state.email)}',
          );
        } else if (state is AuthError) {
          showMessage(context, state.failure.message, error: true);
        }
      },
      builder: (context, state) {
        final loading = state is AuthLoading;
        return Scaffold(
          appBar: AppBar(
            title: Text(context.tr('signup')),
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
                        AppTextField(
                          controller: _firstName,
                          label: context.tr('first_name'),
                          validator: (v) => Validators.name(context, v),
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: _lastName,
                          label: context.tr('last_name'),
                          validator: (v) => Validators.name(context, v),
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: _email,
                          label: context.tr('email'),
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) => Validators.email(context, v),
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: _phone,
                          label: context.tr('phone_optional'),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: _password,
                          label: context.tr('password'),
                          obscure: true,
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
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: loading ? null : _submit,
                          child: loading
                              ? const SizedBox.square(
                                  dimension: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(context.tr('signup')),
                        ),
                        TextButton(
                          onPressed: () => context.go(Routes.login),
                          child: Text(context.tr('have_account')),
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
