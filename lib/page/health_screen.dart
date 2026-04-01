// Health screen — TRACKER habits with graph.
// Mirrors HealthScreen.kt from original project.

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:scoped_model/scoped_model.dart';
import '../component/theme.dart';
import '../scopedmodel/health_model.dart';
import 'create_habit_screen.dart';
import 'track_habit_screen.dart';
import '../model/habit_model.dart';

class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScopedModel.of<HealthScopedModel>(context).loadTrackerHabits();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = JetHabitTheme.of(context);

    return ScopedModelDescendant<HealthScopedModel>(
      builder: (context, child, model) {
        return Scaffold(
          backgroundColor: theme.colors.primaryBackground,
          body: SafeArea(
            child: model.isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: theme.colors.tintColor,
                    ),
                  )
                : model.habits.isEmpty
                    ? _buildEmpty(context, theme)
                    : _buildList(context, theme, model),
          ),
        );
      },
    );
  }

  Widget _buildEmpty(BuildContext context, JetHabitTheme theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.monitor_heart_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'No tracker habits yet',
            style: theme.typography.body.copyWith(color: theme.colors.secondaryText),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colors.tintColor,
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CreateHabitScreen(initialType: HabitType.tracker),
              ),
            ),
            child: const Text('Add tracker', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    JetHabitTheme theme,
    HealthScopedModel model,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.all(theme.shape.padding),
          child: Text(
            'Health',
            style: theme.typography.heading.copyWith(color: theme.colors.primaryText),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: model.habits.length,
            padding: EdgeInsets.symmetric(horizontal: theme.shape.padding),
            itemBuilder: (context, index) {
              final habit = model.habits[index];
              return _TrackerCard(
                habit: habit,
                theme: theme,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TrackHabitScreen(habitId: habit.id),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TrackerCard extends StatelessWidget {
  final TrackerHabitItem habit;
  final JetHabitTheme theme;
  final VoidCallback onTap;

  const _TrackerCard({
    required this.habit,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: theme.colors.secondaryBackground,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.title,
                          style: theme.typography.body.copyWith(
                            color: theme.colors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          habit.lastValue != null
                              ? '${habit.lastValue!.toStringAsFixed(1)} ${habit.measurement.label}'
                              : 'No data yet',
                          style: theme.typography.caption.copyWith(
                            color: theme.colors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: theme.colors.primaryText,
                  ),
                ],
              ),
              if (habit.values.length > 1) ...[
                const SizedBox(height: 16),
                SizedBox(
                  height: 100,
                  child: _LineGraph(
                    values: habit.values,
                    tintColor: theme.colors.tintColor,
                    axisColor: theme.colors.secondaryText,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LineGraph extends StatelessWidget {
  final List<double> values;
  final Color tintColor;
  final Color axisColor;

  const _LineGraph({
    required this.values,
    required this.tintColor,
    required this.axisColor,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LinePainter(
        values: values,
        tintColor: tintColor,
        axisColor: axisColor,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<double> values;
  final Color tintColor;
  final Color axisColor;

  _LinePainter({
    required this.values,
    required this.tintColor,
    required this.axisColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final linePaint = Paint()
      ..color = tintColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = tintColor
      ..style = PaintingStyle.fill;

    final maxVal = values.reduce(max);
    final minVal = values.reduce(min);
    final range = (maxVal - minVal).abs().clamp(0.1, double.infinity);

    final xStep = size.width / (values.length - 1).clamp(1, double.infinity);

    final points = List.generate(values.length, (i) {
      final x = i * xStep;
      final y = size.height * (1 - (values[i] - minVal) / range);
      return Offset(x, y);
    });

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(path, linePaint);
    for (final p in points) {
      canvas.drawCircle(p, 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_LinePainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.tintColor != tintColor;
}
