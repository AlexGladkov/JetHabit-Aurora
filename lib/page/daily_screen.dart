// Daily screen — today's habits list with day navigation.
// Mirrors DailyView.kt / DailyScreen.kt from original project.

import 'package:flutter/material.dart';
import 'package:scoped_model/scoped_model.dart';
import '../component/habit_card.dart';
import '../component/theme.dart';
import '../component/tracker_value_dialog.dart';
import '../model/habit_model.dart';
import '../scopedmodel/daily_model.dart';
import 'create_habit_screen.dart';
import 'habit_detail_screen.dart';

class DailyScreen extends StatefulWidget {
  const DailyScreen({super.key});

  @override
  State<DailyScreen> createState() => _DailyScreenState();
}

class _DailyScreenState extends State<DailyScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final model = ScopedModel.of<DailyScopedModel>(context);
      model.loadProjects();
      model.loadHabitsForCurrentDate();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = JetHabitTheme.of(context);

    return ScopedModelDescendant<DailyScopedModel>(
      builder: (context, child, model) {
        return Scaffold(
          backgroundColor: theme.colors.primaryBackground,
          body: SafeArea(
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, theme, model),
                    if (model.projects.isNotEmpty)
                      _buildProjectFilter(context, theme, model),
                    Expanded(
                      child: model.isLoading
                          ? Center(
                              child: CircularProgressIndicator(
                                color: theme.colors.tintColor,
                              ),
                            )
                          : model.habits.isEmpty
                              ? _buildEmpty(context, theme)
                              : _buildHabitList(context, theme, model),
                    ),
                  ],
                ),
                if (model.habits.isNotEmpty)
                  Positioned(
                    bottom: theme.shape.padding,
                    right: theme.shape.padding,
                    child: FloatingActionButton(
                      backgroundColor: theme.colors.tintColor,
                      onPressed: () => _openCreateHabit(context),
                      child: const Icon(Icons.add, color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context,
    JetHabitTheme theme,
    DailyScopedModel model,
  ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        theme.shape.padding,
        theme.shape.padding + 8,
        theme.shape.padding,
        theme.shape.padding,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  model.currentDayTitle,
                  style: theme.typography.heading.copyWith(
                    color: theme.colors.primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () => model.goToPreviousDay(),
                  child: Text(
                    '< Previous day',
                    style: theme.typography.body.copyWith(
                      color: theme.colors.tintColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (model.hasNextDay)
            IconButton(
              icon: Icon(
                Icons.arrow_forward,
                color: theme.colors.tintColor,
              ),
              onPressed: () => model.goToNextDay(),
            ),
        ],
      ),
    );
  }

  Widget _buildProjectFilter(
    BuildContext context,
    JetHabitTheme theme,
    DailyScopedModel model,
  ) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: theme.shape.padding),
        children: [
          _FilterChip(
            label: 'All',
            selected: model.selectedProjectId == null,
            tintColor: theme.colors.tintColor,
            onTap: () => model.selectProject(null),
          ),
          ...model.projects.map((p) => _FilterChip(
                label: p.title,
                selected: model.selectedProjectId == p.id,
                tintColor: theme.colors.tintColor,
                onTap: () => model.selectProject(p.id),
              )),
        ],
      ),
    );
  }

  Widget _buildHabitList(
    BuildContext context,
    JetHabitTheme theme,
    DailyScopedModel model,
  ) {
    return ListView.builder(
      itemCount: model.habits.length,
      padding: EdgeInsets.only(bottom: theme.shape.padding * 4),
      itemBuilder: (context, index) {
        final item = model.habits[index];
        return HabitCardItem(
          habitId: item.habitId,
          title: item.title,
          isChecked: item.isChecked,
          type: item.type,
          trackerValue: item.value,
          measurementLabel: item.type == HabitType.tracker ? 'val' : '',
          onCheckedChange: item.type == HabitType.regular
              ? (v) => model.switchHabit(item.habitId, v)
              : null,
          onCardTap: item.type == HabitType.regular
              ? () => _openDetail(context, item.habitId)
              : null,
          onTrackerTap: item.type == HabitType.tracker
              ? () => _openTrackerDialog(context, item, model)
              : null,
        );
      },
    );
  }

  Widget _buildEmpty(BuildContext context, JetHabitTheme theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'No habits for today',
            style: theme.typography.body.copyWith(
              color: theme.colors.secondaryText,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colors.tintColor,
            ),
            onPressed: () => _openCreateHabit(context),
            child: const Text('Add habit', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _openCreateHabit(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CreateHabitScreen()),
    );
  }

  void _openDetail(BuildContext context, String habitId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => HabitDetailScreen(habitId: habitId)),
    );
  }

  void _openTrackerDialog(
    BuildContext context,
    DailyHabitItem item,
    DailyScopedModel model,
  ) {
    TrackerValueDialog.show(
      context: context,
      habitTitle: item.title,
      measurementLabel: 'value',
      currentValue: item.value,
      onSave: (v) => model.updateTrackerValue(item.habitId, v),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color tintColor;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.tintColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? tintColor : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: tintColor),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : tintColor,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
