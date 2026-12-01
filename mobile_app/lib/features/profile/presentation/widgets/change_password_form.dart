import 'package:flutter/material.dart';
import '../../../../core/widgets/gradient_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../auth/domain/usecases/auth_usecases.dart';
import '../../../auth/presentation/validators.dart';
import '../cubit/account_cubit.dart';

class ChangePasswordForm extends StatefulWidget {
  const ChangePasswordForm({super.key});

  @override
  State<ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<ChangePasswordForm> {
  final _formKey = GlobalKey<FormState>();
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AccountCubit>().changePassword(
          ChangePasswordParams(
            oldPassword: _old.text,
            password: _new.text,
            confirmPassword: _confirm.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AccountCubit, AccountState>(
      listener: (context, state) {
        if (state is PasswordChanged) {
          _formKey.currentState?.reset();
          _old.clear();
          _new.clear();
          _confirm.clear();
        }
      },
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.tr('change_password'),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            AppTextField(
              controller: _old,
              label: context.tr('current_password'),
              obscure: true,
              validator: (v) => Validators.password(context, v),
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _new,
              label: context.tr('new_password'),
              obscure: true,
              validator: (v) => Validators.strongPassword(context, v),
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _confirm,
              label: context.tr('confirm_password'),
              obscure: true,
              textInputAction: TextInputAction.done,
              validator: (v) =>
                  v == _new.text ? null : context.tr('password_mismatch'),
              onSubmitted: _submit,
            ),
            const SizedBox(height: 16),
            BlocBuilder<AccountCubit, AccountState>(
              builder: (context, state) => GradientButton(
                onPressed: state is AccountBusy ? null : _submit,
                loading: state is AccountBusy,
                label: context.tr('change_password'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
