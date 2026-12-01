import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/language_button.dart';
import '../../../../core/widgets/snackbar.dart';
import '../../../auth/presentation/cubit/session_cubit.dart';
import '../cubit/account_cubit.dart';
import '../cubit/profile_cubit.dart';
import '../widgets/change_password_form.dart';
import '../widgets/profile_form.dart';

/// Settings tab: profile, change password, logout, delete account.
/// ProfileCubit comes from HomePage; AccountCubit is local to this page.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AccountCubit>(),
      child: MultiBlocListener(
        listeners: [
          BlocListener<ProfileCubit, ProfileState>(
            listener: (context, state) {
              if (state is ProfileLoaded && state.saved) {
                showMessage(context, context.tr('saved'));
              } else if (state is ProfileError && state.previous != null) {
                showMessage(context, state.failure.message, error: true);
              }
            },
          ),
          BlocListener<AccountCubit, AccountState>(
            listener: (context, state) {
              if (state is PasswordChanged) {
                showMessage(context, context.tr('password_changed'));
              } else if (state is AccountDeleted) {
                // Tokens are cleared; the router sends the user to /login.
                sl<SessionCubit>().logout();
              } else if (state is AccountError) {
                showMessage(context, state.failure.message, error: true);
              }
            },
          ),
        ],
        child: const _SettingsView(),
      ),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  Future<void> _deleteAccount(BuildContext context) async {
    final controller = TextEditingController();
    final password = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.tr('delete_account')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(c.tr('delete_account_warning')),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: InputDecoration(labelText: c.tr('password')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(c.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, controller.text),
            child: Text(
              c.tr('delete'),
              style: TextStyle(color: Theme.of(c).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    controller.dispose();
    if (password != null && password.isNotEmpty && context.mounted) {
      context.read<AccountCubit>().deleteAccount(password);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Text(context.tr('settings'),
                style: Theme.of(context).textTheme.headlineSmall),
            const Spacer(),
            const LanguageButton(),
          ],
        ),
        const SizedBox(height: 12),
        BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            final user = switch (state) {
              ProfileLoaded(:final user) => user,
              ProfileError(:final previous) => previous,
              _ => null,
            };
            if (user != null) return ProfileForm(user: user);
            if (state is ProfileError) {
              return Column(
                children: [
                  Text(state.failure.message),
                  TextButton(
                    onPressed: context.read<ProfileCubit>().load,
                    child: Text(context.tr('retry')),
                  ),
                ],
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
        const Divider(height: 40),
        const ChangePasswordForm(),
        const Divider(height: 40),
        OutlinedButton.icon(
          onPressed: sl<SessionCubit>().logout,
          icon: const Icon(Icons.logout),
          label: Text(context.tr('logout')),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => _deleteAccount(context),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          icon: const Icon(Icons.delete_forever),
          label: Text(context.tr('delete_account')),
        ),
      ],
    );
  }
}
