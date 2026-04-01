// Settings screen — theme, font size, padding, corners, color palette.
// Mirrors SettingsScreen.kt from original project.

import 'package:flutter/material.dart';
import 'package:scoped_model/scoped_model.dart';
import '../component/theme.dart';
import '../component/app_header.dart';
import '../model/settings_model.dart';
import '../scopedmodel/app_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = JetHabitTheme.of(context);

    return ScopedModelDescendant<AppModel>(
      builder: (context, child, appModel) {
        final settings = appModel.settings;

        return Scaffold(
          backgroundColor: theme.colors.primaryBackground,
          appBar: const AppHeader(title: 'Settings', showBack: true),
          body: ListView(
            children: [
              // Dark mode toggle
              _SectionRow(
                label: 'Dark mode',
                theme: theme,
                trailing: Checkbox(
                  value: settings.isDarkMode,
                  onChanged: (_) => appModel.updateDarkMode(!settings.isDarkMode),
                  activeColor: theme.colors.tintColor,
                ),
              ),

              Divider(
                height: 1,
                indent: theme.shape.padding,
                color: theme.colors.secondaryText.withValues(alpha: 0.3),
              ),

              // Font size
              _SegmentRow(
                label: 'Font size',
                values: const ['Small', 'Medium', 'Large'],
                selected: settings.textSize.index,
                theme: theme,
                onSelected: (i) => appModel.updateTextSize(JetHabitSize.values[i]),
              ),

              Divider(
                height: 1,
                indent: theme.shape.padding,
                color: theme.colors.secondaryText.withValues(alpha: 0.3),
              ),

              // Padding size
              _SegmentRow(
                label: 'Padding',
                values: const ['Small', 'Medium', 'Large'],
                selected: settings.paddingSize.index,
                theme: theme,
                onSelected: (i) => appModel.updatePaddingSize(JetHabitSize.values[i]),
              ),

              Divider(
                height: 1,
                indent: theme.shape.padding,
                color: theme.colors.secondaryText.withValues(alpha: 0.3),
              ),

              // Corner style
              _SegmentRow(
                label: 'Corners',
                values: const ['Rounded', 'Flat'],
                selected: settings.cornerStyle.index,
                theme: theme,
                onSelected: (i) => appModel.updateCornerStyle(JetHabitCorners.values[i]),
              ),

              Divider(
                height: 1,
                indent: theme.shape.padding,
                color: theme.colors.secondaryText.withValues(alpha: 0.3),
              ),

              // Colour palette
              Padding(
                padding: EdgeInsets.all(theme.shape.padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Colour',
                      style: theme.typography.body.copyWith(
                        color: theme.colors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: JetHabitStyle.values.map((style) {
                        final color = paletteFor(style, settings.isDarkMode).tintColor;
                        final selected = settings.style == style;
                        return GestureDetector(
                          onTap: () => appModel.updateStyle(style),
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: theme.shape.cornerRadius,
                              boxShadow: selected
                                  ? [
                                      BoxShadow(
                                        color: color.withValues(alpha: 0.6),
                                        blurRadius: 8,
                                      )
                                    ]
                                  : [],
                              border: selected
                                  ? Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    )
                                  : null,
                            ),
                            child: selected
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionRow extends StatelessWidget {
  final String label;
  final JetHabitTheme theme;
  final Widget trailing;

  const _SectionRow({
    required this.label,
    required this.theme,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: theme.shape.padding,
        vertical: 4,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.typography.body.copyWith(
                color: theme.colors.primaryText,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _SegmentRow extends StatelessWidget {
  final String label;
  final List<String> values;
  final int selected;
  final JetHabitTheme theme;
  final ValueChanged<int> onSelected;

  const _SegmentRow({
    required this.label,
    required this.values,
    required this.selected,
    required this.theme,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: theme.shape.padding,
        vertical: 8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.typography.body.copyWith(color: theme.colors.primaryText),
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(values.length, (i) {
              final isSelected = selected == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onSelected(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    margin: EdgeInsets.only(right: i < values.length - 1 ? 4 : 0),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colors.tintColor
                          : theme.colors.secondaryBackground,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      values[i],
                      style: TextStyle(
                        color: isSelected ? Colors.white : theme.colors.primaryText,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
