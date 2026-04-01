// Profile screen — user info, settings link, projects link.
// Mirrors ProfileScreen.kt / ProfileView.kt from original project.

import 'package:flutter/material.dart';
import 'package:scoped_model/scoped_model.dart';
import '../component/theme.dart';
import '../scopedmodel/profile_model.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';
import 'projects_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScopedModel.of<ProfileScopedModel>(context).loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = JetHabitTheme.of(context);

    return ScopedModelDescendant<ProfileScopedModel>(
      builder: (context, child, model) {
        final profile = model.profile;

        return Scaffold(
          backgroundColor: theme.colors.primaryBackground,
          body: SafeArea(
            child: Column(
              children: [
                // User header
                Container(
                  padding: EdgeInsets.all(theme.shape.padding),
                  color: theme.colors.secondaryBackground,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: theme.colors.tintColor.withValues(alpha: 0.2),
                        child: Icon(
                          Icons.person,
                          size: 32,
                          color: theme.colors.tintColor,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile?.name.isNotEmpty == true
                                  ? profile!.name
                                  : 'Your name',
                              style: theme.typography.toolbar.copyWith(
                                color: theme.colors.primaryText,
                              ),
                            ),
                            if (profile?.email.isNotEmpty == true)
                              Text(
                                profile!.email,
                                style: theme.typography.caption.copyWith(
                                  color: theme.colors.secondaryText,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.edit, color: theme.colors.tintColor),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const EditProfileScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Menu items
                _MenuItem(
                  icon: Icons.folder_outlined,
                  label: 'Projects',
                  theme: theme,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProjectsScreen()),
                  ),
                ),
                _Divider(theme: theme),
                _MenuItem(
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  theme: theme,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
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

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final JetHabitTheme theme;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: theme.colors.tintColor),
      title: Text(
        label,
        style: theme.typography.body.copyWith(color: theme.colors.primaryText),
      ),
      trailing: Icon(Icons.chevron_right, color: theme.colors.secondaryText),
      onTap: onTap,
    );
  }
}

class _Divider extends StatelessWidget {
  final JetHabitTheme theme;

  const _Divider({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: theme.shape.padding,
      color: theme.colors.secondaryText.withValues(alpha: 0.3),
    );
  }
}
