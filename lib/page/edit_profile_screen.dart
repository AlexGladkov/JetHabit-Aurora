// EditProfileScreen — mirrors EditProfileView.kt from original project.

import 'package:flutter/material.dart';
import 'package:scoped_model/scoped_model.dart';
import '../component/theme.dart';
import '../component/app_header.dart';
import '../model/user_profile_model.dart';
import '../scopedmodel/profile_model.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    final profile = ScopedModel.of<ProfileScopedModel>(context).profile;
    _nameCtrl = TextEditingController(text: profile?.name ?? '');
    _emailCtrl = TextEditingController(text: profile?.email ?? '');
    _phoneCtrl = TextEditingController(text: profile?.phoneNumber ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = JetHabitTheme.of(context);

    return Scaffold(
      backgroundColor: theme.colors.primaryBackground,
      appBar: AppHeader(
        title: 'Edit profile',
        showBack: true,
        actions: [
          TextButton(
            onPressed: () => _save(context),
            child: Text(
              'Save',
              style: TextStyle(color: theme.colors.tintColor),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(theme.shape.padding),
        children: [
          _buildField(
            label: 'Name',
            controller: _nameCtrl,
            theme: theme,
          ),
          const SizedBox(height: 16),
          _buildField(
            label: 'Email',
            controller: _emailCtrl,
            theme: theme,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          _buildField(
            label: 'Phone',
            controller: _phoneCtrl,
            theme: theme,
            keyboardType: TextInputType.phone,
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required JetHabitTheme theme,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.typography.caption.copyWith(
            color: theme.colors.secondaryText,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: theme.typography.body.copyWith(color: theme.colors.primaryText),
          decoration: InputDecoration(
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: theme.colors.controlColor),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: theme.colors.tintColor),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _save(BuildContext context) async {
    final model = ScopedModel.of<ProfileScopedModel>(context);
    final existing = model.profile;

    await model.saveProfile(
      UserProfileModel(
        id: existing?.id ?? 1,
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phoneNumber: _phoneCtrl.text.trim(),
        avatarUri: existing?.avatarUri,
      ),
    );

    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }
}
