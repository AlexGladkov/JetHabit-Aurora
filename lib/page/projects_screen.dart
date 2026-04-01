// Projects screen — manage habit projects (groups).
// Mirrors ProjectListScreen.kt from original project.

import 'package:flutter/material.dart';
import 'package:scoped_model/scoped_model.dart';
import '../component/theme.dart';
import '../component/app_header.dart';
import '../scopedmodel/projects_model.dart';
import '../model/project_model.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  static const _colorOptions = [
    '#AD57D9', '#4D88FF', '#FF6619', '#E63956', '#12B37D',
    '#FFB300', '#00BCD4', '#8D6E63',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScopedModel.of<ProjectsScopedModel>(context).loadProjects();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = JetHabitTheme.of(context);

    return ScopedModelDescendant<ProjectsScopedModel>(
      builder: (context, child, model) {
        return Scaffold(
          backgroundColor: theme.colors.primaryBackground,
          appBar: const AppHeader(title: 'Projects', showBack: true),
          floatingActionButton: FloatingActionButton(
            backgroundColor: theme.colors.tintColor,
            child: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _showEditDialog(context, model),
          ),
          body: model.isLoading
              ? Center(
                  child: CircularProgressIndicator(color: theme.colors.tintColor),
                )
              : model.projects.isEmpty
                  ? Center(
                      child: Text(
                        'No projects yet',
                        style: theme.typography.body.copyWith(
                          color: theme.colors.secondaryText,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.all(theme.shape.padding),
                      itemCount: model.projects.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: theme.colors.secondaryText.withValues(alpha: 0.2),
                      ),
                      itemBuilder: (context, index) {
                        final project = model.projects[index];
                        return _ProjectTile(
                          project: project,
                          theme: theme,
                          onEdit: () => _showEditDialog(context, model, project),
                          onDelete: () => model.deleteProject(project.id),
                        );
                      },
                    ),
        );
      },
    );
  }

  Future<void> _showEditDialog(
    BuildContext context,
    ProjectsScopedModel model, [
    ProjectModel? existing,
  ]) async {
    final theme = JetHabitTheme.of(context);
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    String selectedColor = existing?.colorHex ?? _colorOptions.first;

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: theme.colors.primaryBackground,
              title: Text(
                existing == null ? 'New project' : 'Edit project',
                style: theme.typography.toolbar.copyWith(
                  color: theme.colors.primaryText,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    style: theme.typography.body.copyWith(
                      color: theme.colors.primaryText,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Project name',
                      hintStyle: TextStyle(color: theme.colors.secondaryText),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: theme.colors.tintColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _colorOptions.map((hex) {
                      final color = _hexToColor(hex);
                      final isSelected = selectedColor == hex;
                      return GestureDetector(
                        onTap: () => setDialogState(() => selectedColor = hex),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(
                                    color: theme.colors.primaryText,
                                    width: 3,
                                  )
                                : null,
                          ),
                          child: isSelected
                              ? const Icon(Icons.check, color: Colors.white, size: 16)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: theme.colors.controlColor),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    final title = titleCtrl.text.trim();
                    if (title.isNotEmpty) {
                      if (existing == null) {
                        model.createProject(title, selectedColor);
                      } else {
                        model.updateProject(
                          existing.copyWith(title: title, colorHex: selectedColor),
                        );
                      }
                      Navigator.of(ctx).pop();
                    }
                  },
                  child: Text(
                    'Save',
                    style: TextStyle(color: theme.colors.tintColor),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  static Color _hexToColor(String hex) {
    final h = hex.replaceAll('#', '');
    return Color(int.parse('FF$h', radix: 16));
  }
}

class _ProjectTile extends StatelessWidget {
  final ProjectModel project;
  final JetHabitTheme theme;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProjectTile({
    required this.project,
    required this.theme,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final hex = project.colorHex.replaceAll('#', '');
    final color = Color(int.parse('FF$hex', radix: 16));

    return ListTile(
      leading: CircleAvatar(radius: 12, backgroundColor: color),
      title: Text(
        project.title,
        style: theme.typography.body.copyWith(color: theme.colors.primaryText),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(Icons.edit_outlined, color: theme.colors.tintColor, size: 20),
            onPressed: onEdit,
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: theme.colors.errorColor, size: 20),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
