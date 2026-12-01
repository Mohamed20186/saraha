import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/network/image_url.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/file_picker.dart';
import '../../../auth/presentation/validators.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/profile_usecases.dart';
import '../cubit/profile_cubit.dart';

/// Avatar + editable name/phone. Email is shown read-only.
class ProfileForm extends StatefulWidget {
  const ProfileForm({super.key, required this.user});

  final UserProfile user;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _first = TextEditingController(text: widget.user.firstName);
  late final _last = TextEditingController(text: widget.user.lastName);
  late final _phone = TextEditingController(text: widget.user.phone ?? '');

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final files = await pickImages();
    if (files.isNotEmpty && mounted) {
      context.read<ProfileCubit>().changeImage(files.first);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ProfileCubit>().update(
          UpdateProfileParams(
            firstName: _first.text.trim(),
            lastName: _last.text.trim(),
            phone: _phone.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final image = absoluteUrl(widget.user.image);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundImage: image == null ? null : NetworkImage(image),
                  child: image == null ? const Icon(Icons.person, size: 44) : null,
                ),
                TextButton(
                  onPressed: _pickPhoto,
                  child: Text(context.tr('change_photo')),
                ),
              ],
            ),
          ),
          Text(
            widget.user.email ?? '',
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _first,
            label: context.tr('first_name'),
            validator: (v) => Validators.name(context, v),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _last,
            label: context.tr('last_name'),
            validator: (v) => Validators.name(context, v),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _phone,
            label: context.tr('phone_optional'),
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: Text(context.tr('save'))),
        ],
      ),
    );
  }
}
