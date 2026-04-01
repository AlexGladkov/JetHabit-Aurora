// JetHabit theming system — mirrors the Kotlin JetHabitTheme.
// Provides colour palettes, typography and shape settings via InheritedWidget.

import 'package:flutter/material.dart';
import '../model/settings_model.dart';

// ---------------------------------------------------------------------------
// Colour palettes
// ---------------------------------------------------------------------------

class JetHabitColors {
  final Color primaryBackground;
  final Color primaryText;
  final Color secondaryBackground;
  final Color secondaryText;
  final Color tintColor;
  final Color controlColor;
  final Color errorColor;

  const JetHabitColors({
    required this.primaryBackground,
    required this.primaryText,
    required this.secondaryBackground,
    required this.secondaryText,
    required this.tintColor,
    required this.controlColor,
    required this.errorColor,
  });

  JetHabitColors copyWith({Color? tintColor}) {
    return JetHabitColors(
      primaryBackground: primaryBackground,
      primaryText: primaryText,
      secondaryBackground: secondaryBackground,
      secondaryText: secondaryText,
      tintColor: tintColor ?? this.tintColor,
      controlColor: controlColor,
      errorColor: errorColor,
    );
  }
}

const _baseLightColors = JetHabitColors(
  primaryBackground: Color(0xFFFFFFFF),
  primaryText: Color(0xFF3D454C),
  secondaryBackground: Color(0xFFF3F4F5),
  secondaryText: Color(0xCC7A8A99),
  tintColor: Colors.purple,
  controlColor: Color(0xFF7A8A99),
  errorColor: Color(0xFFFF3377),
);

const _baseDarkColors = JetHabitColors(
  primaryBackground: Color(0xFF23282D),
  primaryText: Color(0xFFF2F4F5),
  secondaryBackground: Color(0xFF191E23),
  secondaryText: Color(0xCC7A8A99),
  tintColor: Colors.purple,
  controlColor: Color(0xFF7A8A99),
  errorColor: Color(0xFFFF6699),
);

JetHabitColors paletteFor(JetHabitStyle style, bool dark) {
  final tint = _tintFor(style, dark);
  return (dark ? _baseDarkColors : _baseLightColors).copyWith(tintColor: tint);
}

Color _tintFor(JetHabitStyle style, bool dark) {
  switch (style) {
    case JetHabitStyle.purple:
      return dark ? const Color(0xFFD580FF) : const Color(0xFFAD57D9);
    case JetHabitStyle.blue:
      return dark ? const Color(0xFF99BBFF) : const Color(0xFF4D88FF);
    case JetHabitStyle.orange:
      return dark ? const Color(0xFFFF974D) : const Color(0xFFFF6619);
    case JetHabitStyle.red:
      return dark ? const Color(0xFFFF5975) : const Color(0xFFE63956);
    case JetHabitStyle.green:
      return dark ? const Color(0xFF7EE6C3) : const Color(0xFF12B37D);
  }
}

// ---------------------------------------------------------------------------
// Typography
// ---------------------------------------------------------------------------

class JetHabitTypography {
  final TextStyle heading;
  final TextStyle body;
  final TextStyle toolbar;
  final TextStyle caption;

  const JetHabitTypography({
    required this.heading,
    required this.body,
    required this.toolbar,
    required this.caption,
  });
}

JetHabitTypography typographyFor(JetHabitSize textSize) {
  double headingSize;
  double bodySize;
  double toolbarSize;
  double captionSize;

  switch (textSize) {
    case JetHabitSize.small:
      headingSize = 24;
      bodySize = 14;
      toolbarSize = 18;
      captionSize = 10;
      break;
    case JetHabitSize.medium:
      headingSize = 28;
      bodySize = 16;
      toolbarSize = 20;
      captionSize = 12;
      break;
    case JetHabitSize.big:
      headingSize = 32;
      bodySize = 18;
      toolbarSize = 22;
      captionSize = 14;
      break;
  }

  return JetHabitTypography(
    heading: TextStyle(fontSize: headingSize, fontWeight: FontWeight.bold),
    body: TextStyle(fontSize: bodySize, fontWeight: FontWeight.normal),
    toolbar: TextStyle(fontSize: toolbarSize, fontWeight: FontWeight.w600),
    caption: TextStyle(fontSize: captionSize),
  );
}

// ---------------------------------------------------------------------------
// Shape
// ---------------------------------------------------------------------------

class JetHabitShape {
  final double padding;
  final BorderRadius cornerRadius;

  const JetHabitShape({required this.padding, required this.cornerRadius});
}

JetHabitShape shapeFor(JetHabitSize paddingSize, JetHabitCorners corners) {
  final pad = switch (paddingSize) {
    JetHabitSize.small => 12.0,
    JetHabitSize.medium => 16.0,
    JetHabitSize.big => 20.0,
  };
  final radius = corners == JetHabitCorners.rounded
      ? BorderRadius.circular(8)
      : BorderRadius.zero;
  return JetHabitShape(padding: pad, cornerRadius: radius);
}

// ---------------------------------------------------------------------------
// InheritedWidget — JetHabitTheme
// ---------------------------------------------------------------------------

class JetHabitTheme extends InheritedWidget {
  final JetHabitColors colors;
  final JetHabitTypography typography;
  final JetHabitShape shape;

  const JetHabitTheme({
    super.key,
    required this.colors,
    required this.typography,
    required this.shape,
    required super.child,
  });

  static JetHabitTheme of(BuildContext context) {
    final theme = context.dependOnInheritedWidgetOfExactType<JetHabitTheme>();
    assert(theme != null, 'JetHabitTheme not found in widget tree');
    return theme!;
  }

  @override
  bool updateShouldNotify(JetHabitTheme oldWidget) =>
      colors != oldWidget.colors ||
      typography != oldWidget.typography ||
      shape != oldWidget.shape;
}

// ---------------------------------------------------------------------------
// JetHabitApp wrapper — applies theme from SettingsModel
// ---------------------------------------------------------------------------

class JetHabitThemeProvider extends StatelessWidget {
  final SettingsModel settings;
  final Widget child;

  const JetHabitThemeProvider({
    super.key,
    required this.settings,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colors = paletteFor(settings.style, settings.isDarkMode);
    final typography = typographyFor(settings.textSize);
    final shape = shapeFor(settings.paddingSize, settings.cornerStyle);

    return JetHabitTheme(
      colors: colors,
      typography: typography,
      shape: shape,
      child: Theme(
        data: ThemeData(
          brightness: settings.isDarkMode ? Brightness.dark : Brightness.light,
          colorScheme: ColorScheme.fromSeed(
            seedColor: colors.tintColor,
            brightness: settings.isDarkMode ? Brightness.dark : Brightness.light,
          ),
          scaffoldBackgroundColor: colors.primaryBackground,
          cardColor: colors.primaryBackground,
        ),
        child: child,
      ),
    );
  }
}
