// JetHabit-Aurora — main entry point.
// Aurora OS 5.2 / Flutter.
// State management: ScopedModel.
// DB: sqflite + sqflite_aurora.

import 'package:flutter/material.dart';
import 'package:scoped_model/scoped_model.dart';

import 'component/theme.dart';
import 'db/db_provider.dart';
import 'page/chat_screen.dart';
import 'page/daily_screen.dart';
import 'page/health_screen.dart';
import 'page/profile_screen.dart';
import 'page/statistics_screen.dart';
import 'scopedmodel/app_model.dart';
import 'scopedmodel/chat_model.dart';
import 'scopedmodel/daily_model.dart';
import 'scopedmodel/habit_create_model.dart';
import 'scopedmodel/health_model.dart';
import 'scopedmodel/profile_model.dart';
import 'scopedmodel/projects_model.dart';
import 'scopedmodel/statistics_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final db = DbProvider();
  final appModel = AppModel();
  final dailyModel = DailyScopedModel(db);
  final habitCreateModel = HabitCreateModel(db);
  final healthModel = HealthScopedModel(db);
  final statisticsModel = StatisticsScopedModel(db);
  final profileModel = ProfileScopedModel(db);
  final projectsModel = ProjectsScopedModel(db);
  final chatModel = ChatScopedModel();

  appModel.loadSettings();

  runApp(
    ScopedModel<AppModel>(
      model: appModel,
      child: ScopedModel<DbProvider>(
        model: db,
        child: ScopedModel<DailyScopedModel>(
          model: dailyModel,
          child: ScopedModel<HabitCreateModel>(
            model: habitCreateModel,
            child: ScopedModel<HealthScopedModel>(
              model: healthModel,
              child: ScopedModel<StatisticsScopedModel>(
                model: statisticsModel,
                child: ScopedModel<ProfileScopedModel>(
                  model: profileModel,
                  child: ScopedModel<ProjectsScopedModel>(
                    model: projectsModel,
                    child: ScopedModel<ChatScopedModel>(
                      model: chatModel,
                      child: const JetHabitApp(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class JetHabitApp extends StatelessWidget {
  const JetHabitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScopedModelDescendant<AppModel>(
      builder: (context, child, appModel) {
        return JetHabitThemeProvider(
          settings: appModel.settings,
          child: Builder(
            builder: (themeContext) {
              final theme = JetHabitTheme.of(themeContext);
              return MaterialApp(
                title: 'JetHabit',
                debugShowCheckedModeBanner: false,
                theme: ThemeData(
                  brightness: appModel.settings.isDarkMode
                      ? Brightness.dark
                      : Brightness.light,
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: theme.colors.tintColor,
                    brightness: appModel.settings.isDarkMode
                        ? Brightness.dark
                        : Brightness.light,
                  ),
                  scaffoldBackgroundColor: theme.colors.primaryBackground,
                ),
                home: const MainShell(),
              );
            },
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// MainShell — bottom nav with 5 tabs.
// Mirrors MainScreen.kt from original project.
// ---------------------------------------------------------------------------

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  static const _tabs = <Widget>[
    DailyScreen(),
    HealthScreen(),
    StatisticsScreen(),
    ChatScreen(),
    ProfileScreen(),
  ];

  static const _labels = ['Daily', 'Health', 'Stats', 'Chat', 'Profile'];

  static const _icons = <IconData>[
    Icons.today_outlined,
    Icons.monitor_heart_outlined,
    Icons.bar_chart_outlined,
    Icons.chat_bubble_outline,
    Icons.person_outline,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = JetHabitTheme.of(context);

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: theme.colors.secondaryBackground,
        selectedItemColor: theme.colors.tintColor,
        unselectedItemColor: theme.colors.primaryText,
        items: List.generate(
          _tabs.length,
          (i) => BottomNavigationBarItem(
            icon: Icon(_icons[i]),
            label: _labels[i],
          ),
        ),
      ),
    );
  }
}
