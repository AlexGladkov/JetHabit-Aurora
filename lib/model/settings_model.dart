// App-wide UI settings (mirroring SettingsBundle from original project).
// Persisted in SharedPreferences.

enum JetHabitStyle { purple, blue, orange, red, green }

enum JetHabitSize { small, medium, big }

enum JetHabitCorners { rounded, flat }

class SettingsModel {
  final bool isDarkMode;
  final JetHabitStyle style;
  final JetHabitSize textSize;
  final JetHabitSize paddingSize;
  final JetHabitCorners cornerStyle;

  const SettingsModel({
    this.isDarkMode = false,
    this.style = JetHabitStyle.purple,
    this.textSize = JetHabitSize.medium,
    this.paddingSize = JetHabitSize.medium,
    this.cornerStyle = JetHabitCorners.rounded,
  });

  SettingsModel copyWith({
    bool? isDarkMode,
    JetHabitStyle? style,
    JetHabitSize? textSize,
    JetHabitSize? paddingSize,
    JetHabitCorners? cornerStyle,
  }) {
    return SettingsModel(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      style: style ?? this.style,
      textSize: textSize ?? this.textSize,
      paddingSize: paddingSize ?? this.paddingSize,
      cornerStyle: cornerStyle ?? this.cornerStyle,
    );
  }
}
