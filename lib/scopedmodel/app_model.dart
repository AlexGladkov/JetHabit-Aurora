import 'package:scoped_model/scoped_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/settings_model.dart';

// AppModel holds app-wide state: settings.
// Feature-specific state lives in their own ScopedModels.
class AppModel extends Model {
  SettingsModel _settings = const SettingsModel();

  SettingsModel get settings => _settings;

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('isDarkMode') ?? false;
    final styleIndex = prefs.getInt('style') ?? 0;
    final textSizeIndex = prefs.getInt('textSize') ?? 1;
    final paddingIndex = prefs.getInt('paddingSize') ?? 1;
    final cornersIndex = prefs.getInt('cornerStyle') ?? 0;

    _settings = SettingsModel(
      isDarkMode: isDark,
      style: JetHabitStyle.values[styleIndex.clamp(0, JetHabitStyle.values.length - 1)],
      textSize: JetHabitSize.values[textSizeIndex.clamp(0, JetHabitSize.values.length - 1)],
      paddingSize: JetHabitSize.values[paddingIndex.clamp(0, JetHabitSize.values.length - 1)],
      cornerStyle: JetHabitCorners.values[cornersIndex.clamp(0, JetHabitCorners.values.length - 1)],
    );
    notifyListeners();
  }

  Future<void> updateDarkMode(bool value) async {
    _settings = _settings.copyWith(isDarkMode: value);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
  }

  Future<void> updateStyle(JetHabitStyle style) async {
    _settings = _settings.copyWith(style: style);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('style', style.index);
  }

  Future<void> updateTextSize(JetHabitSize size) async {
    _settings = _settings.copyWith(textSize: size);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('textSize', size.index);
  }

  Future<void> updatePaddingSize(JetHabitSize size) async {
    _settings = _settings.copyWith(paddingSize: size);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('paddingSize', size.index);
  }

  Future<void> updateCornerStyle(JetHabitCorners corners) async {
    _settings = _settings.copyWith(cornerStyle: corners);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('cornerStyle', corners.index);
  }
}
