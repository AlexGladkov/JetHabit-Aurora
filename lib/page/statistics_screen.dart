// Statistics screen — habit completion rates.
// Mirrors StatisticsScreen.kt from original project.

import 'package:flutter/material.dart';
import 'package:scoped_model/scoped_model.dart';
import '../component/theme.dart';
import '../scopedmodel/statistics_model.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScopedModel.of<StatisticsScopedModel>(context).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = JetHabitTheme.of(context);

    return ScopedModelDescendant<StatisticsScopedModel>(
      builder: (context, child, model) {
        return Scaffold(
          backgroundColor: theme.colors.primaryBackground,
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(theme.shape.padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Statistics',
                    style: theme.typography.heading.copyWith(
                      color: theme.colors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: model.isLoading
                        ? Center(
                            child: CircularProgressIndicator(
                              color: theme.colors.tintColor,
                            ),
                          )
                        : !model.hasData
                            ? _buildEmpty(theme)
                            : ListView.separated(
                                itemCount: model.statistics.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final stat = model.statistics[index];
                                  return _StatCard(stat: stat, theme: theme);
                                },
                              ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmpty(JetHabitTheme theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bar_chart, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'No habits to show statistics for',
            style: theme.typography.body.copyWith(
              color: theme.colors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final HabitStatistics stat;
  final JetHabitTheme theme;

  const _StatCard({required this.stat, required this.theme});

  @override
  Widget build(BuildContext context) {
    final percent = (stat.completionRate * 100).round();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colors.secondaryBackground,
        borderRadius: theme.shape.cornerRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  stat.title,
                  style: theme.typography.body.copyWith(
                    color: theme.colors.primaryText,
                  ),
                ),
              ),
              Text(
                '$percent%',
                style: theme.typography.body.copyWith(
                  color: theme.colors.tintColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: stat.completionRate.clamp(0.0, 1.0),
              backgroundColor: theme.colors.controlColor.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(theme.colors.tintColor),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${stat.trackedDays} days tracked',
            style: theme.typography.caption.copyWith(
              color: theme.colors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
