import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/hana_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';

enum _Range { week, month, quarter }

extension _RangeX on _Range {
  int get days => switch (this) {
        _Range.week => 7,
        _Range.month => 30,
        _Range.quarter => 90,
      };
  String get label => switch (this) {
        _Range.week => '7 days',
        _Range.month => '30 days',
        _Range.quarter => '90 days',
      };
}

/// The analytics room: study hours, targets, subjects and consistency.
class InsightsScreen extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  const InsightsScreen({super.key, required this.onNavigate});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  _Range _range = _Range.week;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = context.hana;
    final mobile = MediaQuery.sizeOf(context).width < 900;

    final days = _range.days;
    final stats = state.dayStats(days);
    final start = stats.first.date;
    final end = stats.last.date;
    final minutes = state.minutesInRange(start, end);
    final sessions = state.sessionsInRange(start, end).length;
    final tasksDone = stats.fold<int>(0, (sum, d) => sum + d.tasksDone);
    final subjects = state.subjectStats(start, end);
    final goal = state.goalMinutes;
    final best = state.bestDay(days);
    final completed = state.tasks
        .where((t) => t.isDone && t.completedAt != null)
        .where((t) {
          final d = dateOnly(t.completedAt!);
          return !d.isBefore(start) && !d.isAfter(end);
        })
        .toList();

    final heat = <String, int>{};
    for (final d in state.dayStats(112)) {
      heat[dateKey(d.date)] = d.minutes;
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(mobile ? 16 : 28, mobile ? 10 : 22, mobile ? 16 : 28, 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                eyebrow: 'Intelligence',
                title: 'Your momentum, decoded',
                subtitle: 'Every hour and every finished target, visualised.',
                actions: SegmentedTabs<_Range>(
                  items: [
                    SegmentItem(value: _Range.week, label: '7D', badge: null),
                    SegmentItem(value: _Range.month, label: '30D', badge: null),
                    SegmentItem(value: _Range.quarter, label: '90D', badge: null),
                  ],
                  value: _range,
                  onChanged: (v) => setState(() => _range = v),
                  dense: true,
                ),
              ),
              const SizedBox(height: 18),
              _SummaryStrip(
                minutes: minutes,
                sessions: sessions,
                tasksDone: tasksDone,
                streak: state.streak,
                c: c,
              ),
              const SizedBox(height: 14),
              if (mobile) ...[
                _StudyChartCard(stats: stats, goal: goal, c: c, label: _range.label),
                const SizedBox(height: 14),
                _SubjectCard(subjects: subjects, c: c),
                const SizedBox(height: 14),
                _TargetsCard(completed: completed, c: c),
                const SizedBox(height: 14),
                _RhythmCard(state: state, start: start, end: end, c: c),
                const SizedBox(height: 14),
                _ConsistencyCard(heat: heat, c: c),
                const SizedBox(height: 14),
                _PeriodPulse(state: state, c: c),
              ] else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: _StudyChartCard(stats: stats, goal: goal, c: c, label: _range.label)),
                    const SizedBox(width: 14),
                    Expanded(flex: 5, child: _SubjectCard(subjects: subjects, c: c)),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: _TargetsCard(completed: completed, c: c)),
                    const SizedBox(width: 14),
                    Expanded(flex: 5, child: _RhythmCard(state: state, start: start, end: end, c: c)),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: _ConsistencyCard(heat: heat, c: c)),
                    const SizedBox(width: 14),
                    Expanded(flex: 5, child: _PeriodPulse(state: state, c: c)),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              _RecordsCard(state: state, best: best, c: c),
              if (state.sessions.isEmpty && state.tasks.isEmpty) ...[
                const SizedBox(height: 14),
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: EmptyState(
                    icon: Icons.auto_awesome_rounded,
                    title: 'Your story starts here',
                    message: 'Add a target or finish a focus block. These charts will fill in as you go.',
                    actionLabel: 'Go to focus',
                    onAction: () => widget.onNavigate(3),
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

class _SummaryStrip extends StatelessWidget {
  final int minutes;
  final int sessions;
  final int tasksDone;
  final int streak;
  final HanaColors c;

  const _SummaryStrip({
    required this.minutes,
    required this.sessions,
    required this.tasksDone,
    required this.streak,
    required this.c,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.schedule_rounded, 'Study time', formatMinutes(minutes, compact: true), c.accent),
      (Icons.timer_outlined, 'Sessions', '$sessions', c.mint),
      (Icons.task_alt_rounded, 'Targets done', '$tasksDone', c.amber),
      (Icons.local_fire_department_rounded, 'Streak', '$streak days', c.rose),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 620;
        if (narrow) {
          return Column(
            children: [
              for (final item in items) ...[
                StatTile(
                  icon: item.$1,
                  label: item.$2,
                  value: item.$3,
                  color: item.$4,
                ),
                const SizedBox(height: 8),
              ],
            ],
          );
        }
        return Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  icon: items[i].$1,
                  label: items[i].$2,
                  value: items[i].$3,
                  color: items[i].$4,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

Widget _cardShell({required Widget child}) => GlassCard(padding: const EdgeInsets.all(20), child: child);

class _StudyChartCard extends StatelessWidget {
  final List<DayStat> stats;
  final int goal;
  final HanaColors c;
  final String label;

  const _StudyChartCard({
    required this.stats,
    required this.goal,
    required this.c,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return _cardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Study hours',
            subtitle: 'Daily focus over the last $label',
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: c.accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 12, height: 3, color: c.accent),
                  const SizedBox(width: 6),
                  Text('Goal ${formatMinutes(goal, compact: true)}',
                      style: TextStyle(fontSize: 10, color: c.muted)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          StudyAreaChart(data: stats, height: 216, goalMinutes: goal, showGoal: true),
          const SizedBox(height: 12),
          TaskBarChart(data: stats, height: 130, color: c.mint),
          Row(
            children: [
              Icon(Icons.bar_chart_rounded, size: 13, color: c.mint),
              const SizedBox(width: 5),
              Text('Targets completed per day', style: TextStyle(fontSize: 11, color: c.muted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final List<SubjectStat> subjects;
  final HanaColors c;

  const _SubjectCard({required this.subjects, required this.c});

  @override
  Widget build(BuildContext context) {
    return _cardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: 'Where the time went', subtitle: 'Split by subject'),
          const SizedBox(height: 10),
          if (subjects.isEmpty)
            SizedBox(
              height: 190,
              child: Center(
                child: Text('Log a session to see the breakdown',
                    style: TextStyle(fontSize: 12, color: c.muted)),
              ),
            )
          else ...[
            Center(child: SubjectDonut(data: subjects, size: 178)),
            const SizedBox(height: 14),
            SubjectLegend(data: subjects),
          ],
        ],
      ),
    );
  }
}

class _TargetsCard extends StatelessWidget {
  final List<StudyTask> completed;
  final HanaColors c;

  const _TargetsCard({required this.completed, required this.c});

  @override
  Widget build(BuildContext context) {
    final counts = <TaskScope, int>{};
    for (final t in completed) {
      counts[t.scope] = (counts[t.scope] ?? 0) + 1;
    }
    final total = completed.length;
    final scopes = [TaskScope.daily, TaskScope.weekly, TaskScope.monthly];
    final palette = [c.accent, c.mint, c.amber];

    return _cardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Targets completed',
            subtitle: 'Decoded by horizon · $total finished',
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: 16,
              child: Row(
                children: total == 0
                    ? [Expanded(child: Container(color: c.surfaceHi))]
                    : [
                        for (var i = 0; i < scopes.length; i++)
                          if ((counts[scopes[i]] ?? 0) > 0)
                            Expanded(
                              flex: counts[scopes[i]]!,
                              child: Container(color: palette[i]),
                            ),
                      ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < scopes.length; i++) ...[
            Row(
              children: [
                Container(width: 9, height: 9, decoration: BoxDecoration(color: palette[i], borderRadius: BorderRadius.circular(3))),
                const SizedBox(width: 9),
                Text(
                  switch (scopes[i]) {
                    TaskScope.daily => 'Daily targets',
                    TaskScope.weekly => 'Weekly goals',
                    TaskScope.monthly => 'Monthly goals',
                  },
                  style: TextStyle(fontSize: 12.5, color: c.text),
                ),
                const Spacer(),
                Text(
                  '${counts[scopes[i]] ?? 0}',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: palette[i]),
                ),
              ],
            ),
            if (i < 2) const SizedBox(height: 13),
          ],
          const SizedBox(height: 18),
          DividerLine(height: 1),
          const SizedBox(height: 12),
          Text(
            total == 0
                ? 'Finish a target to unlock this breakdown.'
                : '${((counts[TaskScope.daily] ?? 0) / total * 100).round()}% of finished work came from daily targets.',
            style: TextStyle(fontSize: 11.5, color: c.muted),
          ),
        ],
      ),
    );
  }
}

class _RhythmCard extends StatelessWidget {
  final AppState state;
  final DateTime start;
  final DateTime end;
  final HanaColors c;

  const _RhythmCard({
    required this.state,
    required this.start,
    required this.end,
    required this.c,
  });

  @override
  Widget build(BuildContext context) {
    return _cardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: 'Weekly rhythm', subtitle: 'Average hours by weekday'),
          const SizedBox(height: 18),
          WeekdayPatternChart(averages: state.weekdayAverages(start, end), height: 148, color: c.accent2),
        ],
      ),
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  final Map<String, int> heat;
  final HanaColors c;

  const _ConsistencyCard({required this.heat, required this.c});

  @override
  Widget build(BuildContext context) {
    return _cardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: 'Consistency map', subtitle: 'Your last 16 weeks of study'),
          const SizedBox(height: 16),
          StudyHeatmap(minutesByDay: heat, weeks: 16),
        ],
      ),
    );
  }
}

class _PeriodPulse extends StatelessWidget {
  final AppState state;
  final HanaColors c;

  const _PeriodPulse({required this.state, required this.c});

  @override
  Widget build(BuildContext context) {
    final goal = state.goalMinutes;
    final monthDays = daysInMonth(state.today);
    final items = [
      (
        'Today',
        state.todayMinutes / (goal == 0 ? 1 : goal),
        formatMinutes(state.todayMinutes, compact: true),
        c.accent,
      ),
      (
        'Week',
        state.weekMinutes / (goal * 7 == 0 ? 1 : goal * 7),
        formatMinutes(state.weekMinutes, compact: true),
        c.mint,
      ),
      (
        'Month',
        state.monthMinutes / (goal * monthDays == 0 ? 1 : goal * monthDays),
        formatMinutes(state.monthMinutes, compact: true),
        c.amber,
      ),
    ];

    return _cardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: 'Goal pulse', subtitle: 'Daily · weekly · monthly'),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: items.map((item) {
              return Column(
                children: [
                  RadialRing(
                    value: item.$2.clamp(0.0, 1.0),
                    size: 84,
                    strokeWidth: 7,
                    gradient: LinearGradient(colors: [item.$4, c.accent2]),
                    child: Text(
                      '${(item.$2.clamp(0.0, 1.0) * 100).round()}%',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.text),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(item.$1, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c.text)),
                  Text(item.$3, style: TextStyle(fontSize: 10.5, color: c.muted)),
                ],
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          DividerLine(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                state.weekDelta >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                size: 16,
                color: state.weekDelta >= 0 ? c.mint : c.rose,
              ),
              const SizedBox(width: 7),
              Text(
                '${(state.weekDelta * 100).abs().round()}% ${state.weekDelta >= 0 ? 'up' : 'down'} vs last week',
                style: TextStyle(fontSize: 11.5, color: c.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecordsCard extends StatelessWidget {
  final AppState state;
  final DayStat? best;
  final HanaColors c;

  const _RecordsCard({required this.state, required this.best, required this.c});

  @override
  Widget build(BuildContext context) {
    final longest = state.longestSession;
    final bestDay = best;
    final items = [
      (
        Icons.emoji_events_rounded,
        'Best day',
        bestDay == null ? '—' : formatMinutes(bestDay.minutes, compact: true),
        c.amber,
      ),
      (Icons.hourglass_bottom_rounded, 'Avg. session', '${state.averageSessionMinutes.round()}m', c.accent),
      (Icons.stacked_line_chart_rounded, 'Longest block', longest == null ? '—' : '${longest.minutes}m', c.mint),
      (Icons.calendar_today_rounded, 'Study days', '${state.studyDayCount}', c.blue),
    ];
    return _cardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: 'Personal records', subtitle: 'Across everything you have logged'),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 620;
              if (narrow) {
                return Column(
                  children: items
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _RecordRow(item: item, c: c),
                        ),
                      )
                      .toList(),
                );
              }
              return Row(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(child: _RecordRow(item: items[i], c: c)),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RecordRow extends StatelessWidget {
  final (IconData, String, String, Color) item;
  final HanaColors c;

  const _RecordRow({required this.item, required this.c});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: c.surfaceAlt.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Icon(item.$1, size: 17, color: item.$4),
          const SizedBox(width: 9),
          Expanded(
            child: Text(item.$2, style: TextStyle(fontSize: 11, color: c.muted)),
          ),
          Text(item.$3, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.text)),
        ],
      ),
    );
  }
}
