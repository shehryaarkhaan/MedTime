import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/user_profile.dart';
import '../router/app_router.dart';
import '../services/profile_store.dart';
import '../theme/app_text.dart';
import '../widgets/buttons.dart';
import '../widgets/form_widgets.dart';
import '../widgets/page_scaffold.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = ProfileStore.instance.profile;
    _name = TextEditingController(text: p.name);
    _email = TextEditingController(text: p.email);
    _phone = TextEditingController(text: p.phone);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    // Stops here, and shows a message under each wrong field.
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ProfileStore.instance.save(
        UserProfile(
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
        ),
      );
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Profile updated')));
      goBack(context, AppRoutes.profile);
    } catch (e) {
      debugPrint('Profile save failed: $e');
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not save. Please try again.')),
        );
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      topBar: AppTopBar.back(
        context: context,
        title: 'Edit Profile',
        onBack: () => goBack(context, AppRoutes.profile),
      ),
      children: [
        const Text('Your details', style: AppText.h1),
        const SizedBox(height: 7),
        const Text('Update your personal information.', style: AppText.sub),
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              LabeledField(
                label: 'Full name',
                child: TextFormField(
                  controller: _name,
                  validator: ProfileValidators.name,
                  keyboardType: TextInputType.name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(hintText: 'e.g. Ali Khan'),
                ),
              ),
              LabeledField(
                label: 'Email address',
                child: TextFormField(
                  controller: _email,
                  validator: ProfileValidators.email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration:
                      const InputDecoration(hintText: 'name@example.com'),
                ),
              ),
              LabeledField(
                label: 'Phone number (optional)',
                child: TextFormField(
                  controller: _phone,
                  validator: ProfileValidators.phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-() ]')),
                  ],
                  onFieldSubmitted: (_) => _save(),
                  decoration:
                      const InputDecoration(hintText: '0300 1234567'),
                ),
              ),
            ],
          ),
        ),
        PrimaryButton(
          label: _saving ? 'Saving...' : 'Save Profile',
          onPressed: _saving ? null : _save,
        ),
        SecondaryButton(
          label: 'Cancel',
          onPressed: () => goBack(context, AppRoutes.profile),
        ),
      ],
    );
  }
}