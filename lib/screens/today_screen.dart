import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/demo_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/hana_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';

class TodayScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const TodayScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = context.hana;
    final today = state.today;
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < 840;
    final compact = width < 620;
    final stats = state.dayStats(7);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(mobile ? 16 : 28, mobile ? 10 : 22, mobile ? 16 : 28, mobile ? 24 : 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _GreetingHeader(
                name: state.settings.name,
                today: today,
                onAdd: () => showTaskEditor(context, initialDate: today),
                onLog: () => showSessionLogger(context),
                mobile: mobile,
              ),
              const SizedBox(height: 18),
              if (state.isDemo) ...[
                _DemoBanner(
                  onStartFresh: () async {
                    final ok = await showConfirm(
                      context,
                      title: 'Start with a clean slate?',
                      message: 'This removes the sample targets and study sessions. Your settings stay as they are.',
                      confirmLabel: 'Start fresh',
                      destructive: false,
                    );
                    if (!ok || !context.mounted) return;
                    state.startFresh();
                    showToast(context, 'Your clean slate is ready', icon: Icons.auto_awesome_rounded);
                  },
                ),
                const SizedBox(height: 16),
              ],
              _HeroCard(
                name: state.settings.name,
                today: today,
                minutes: state.todayMinutes,
                goalMinutes: state.goalMinutes,
                progress: state.todayGoalValue,
                sessions: state.todaySessions.length,
                tasksDone: state.todayProgress.done,
                tasksTotal: state.todayProgress.total,
                onStartFocus: () => onNavigate(3),
                onLog: () => showSessionLogger(context),
              ),
              const SizedBox(height: 16),
              _StatsGrid(
                streak: state.streak,
                sessions: state.todaySessions.length,
                tasksDone: state.todayProgress.done,
                tasksTotal: state.todayProgress.total,
                weekMinutes: state.weekMinutes,
              ),
              const SizedBox(height: 18),
              if (!mobile && width >= 1040)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 7,
                      child: Column(
                        children: [
                          _TodayTargets(state: state, onViewAll: () {
                            state.openTasks(TaskScope.daily, today);
                            onNavigate(1);
                          }),
                          const SizedBox(height: 18),
                          _MomentumCard(state: state, data: stats, onDetails: () => onNavigate(4)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      flex: 4,
                      child: Column(
                        children: [
                          _PeriodCard(
                            title: 'Weekly goals',
                            subtitle: weekRangeLabel(today),
                            icon: Icons.view_week_rounded,
                            color: c.accent,
                            progress: state.weeklyProgress,
                            onTap: () {
                              state.openTasks(TaskScope.weekly, today);
                              onNavigate(1);
                            },
                          ),
                          const SizedBox(height: 12),
                          _PeriodCard(
                            title: 'Monthly goals',
                            subtitle: monthYear(today),
                            icon: Icons.calendar_view_month_rounded,
                            color: c.mint,
                            progress: state.monthlyProgress,
                            onTap: () {
                              state.openTasks(TaskScope.monthly, today);
                              onNavigate(1);
                            },
                          ),
                          const SizedBox(height: 12),
                          _NextUpCard(state: state, onFocus: () => _startFocus(context, state, onNavigate)),
                          const SizedBox(height: 12),
                          _QuoteCard(day: today),
                        ],
                      ),
                    ),
                  ],
                )
              else ...[
                _TodayTargets(state: state, onViewAll: () {
                  state.openTasks(TaskScope.daily, today);
                  onNavigate(1);
                }),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final weekly = _PeriodCard(
                      title: 'Weekly goals',
                      subtitle: weekRangeLabel(today),
                      icon: Icons.view_week_rounded,
                      color: c.accent,
                      progress: state.weeklyProgress,
                      onTap: () {
                        state.openTasks(TaskScope.weekly, today);
                        onNavigate(1);
                      },
                    );
                    final monthly = _PeriodCard(
                      title: 'Monthly goals',
                      subtitle: monthYear(today),
                      icon: Icons.calendar_view_month_rounded,
                      color: c.mint,
                      progress: state.monthlyProgress,
                      onTap: () {
                        state.openTasks(TaskScope.monthly, today);
                        onNavigate(1);
                      },
                    );
                    if (constraints.maxWidth < 600) {
                      return Column(
                        children: [weekly, const SizedBox(height: 12), monthly],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: weekly),
                        const SizedBox(width: 12),
                        Expanded(child: monthly),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                _MomentumCard(state: state, data: stats, onDetails: () => onNavigate(4)),
                const SizedBox(height: 16),
                _NextUpCard(state: state, onFocus: () => _startFocus(context, state, onNavigate)),
                const SizedBox(height: 16),
                _QuoteCard(day: today),
                if (compact) const SizedBox(height: 4),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _startFocus(BuildContext context, AppState state, ValueChanged<int> onNavigate) {
    final task = state.upNext;
    if (task != null) {
      state.selectTimerTask(task);
      if (!state.timerRunning) {
        state.setTimerMode(TimerMode.focus);
        state.selectTimerTask(task);
        state.startTimer();
      }
    }
    onNavigate(3);
  }
}

class _GreetingHeader extends StatelessWidget {
  final String name;
  final DateTime today;
  final VoidCallback onAdd;
  final VoidCallback onLog;
  final bool mobile;

  const _GreetingHeader({
    required this.name,
    required this.today,
    required this.onAdd,
    required this.onLog,
    required this.mobile,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final greeting = greetingFor(DateTime.now());
    final first = name.trim().isEmpty ? 'Friend' : name.trim().split(' ').first;
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GhostButton(
          label: 'Log session',
          icon: Icons.add_rounded,
          onPressed: onLog,
        ),
        const SizedBox(width: 9),
        GradientButton(
          label: 'New target',
          icon: Icons.flag_rounded,
          onPressed: onAdd,
          height: 44,
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: c.mint, shape: BoxShape.circle),
                ),
                const SizedBox(width: 7),
                Text(
                  fullDate(today).toUpperCase(),
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: c.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '$greeting, $first.',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontSize: constraints.maxWidth < 500 ? 27 : 33,
                    letterSpacing: -1.1,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Make today count — one focused block at a time.',
              style: TextStyle(fontSize: 12.5, color: c.muted),
            ),
          ],
        );
        if (constraints.maxWidth < 720) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [text, const SizedBox(height: 15), actions],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [Expanded(child: text), const SizedBox(width: 16), actions],
        );
      },
    );
  }
}

class _DemoBanner extends StatelessWidget {
  final VoidCallback onStartFresh;
  const _DemoBanner({required this.onStartFresh});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          c.accent.withValues(alpha: 0.09),
          c.accent2.withValues(alpha: 0.05),
        ]),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.accent.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Icon(Icons.science_outlined, size: 17, color: c.accent),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              'You are exploring sample data. Make it yours whenever you are ready.',
              style: TextStyle(fontSize: 11.5, color: c.muted),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onStartFresh,
            style: TextButton.styleFrom(
              foregroundColor: c.accent,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
            ),
            child: const Text('Start fresh'),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String name;
  final DateTime today;
  final int minutes;
  final int goalMinutes;
  final double progress;
  final int sessions;
  final int tasksDone;
  final int tasksTotal;
  final VoidCallback onStartFocus;
  final VoidCallback onLog;

  const _HeroCard({
    required this.name,
    required this.today,
    required this.minutes,
    required this.goalMinutes,
    required this.progress,
    required this.sessions,
    required this.tasksDone,
    required this.tasksTotal,
    required this.onStartFocus,
    required this.onLog,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final pct = (progress * 100).round();
    final remaining = math.max(0, goalMinutes - minutes);
    return GlassCard(
      clip: true,
      padding: EdgeInsets.zero,
      borderColor: c.accent.withValues(alpha: 0.18),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: c.isDark
            ? [
                c.accent.withValues(alpha: 0.15),
                c.surface,
                c.accent3.withValues(alpha: 0.05),
              ]
            : [
                c.accent.withValues(alpha: 0.10),
                Colors.white,
                c.accent3.withValues(alpha: 0.05),
              ],
        stops: const [0.0, 0.55, 1.0],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -100,
            right: -70,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  c.accent.withValues(alpha: 0.18),
                  c.accent.withValues(alpha: 0),
                ]),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 620 ? 20 : 28),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 560;
                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 7),
                              Text(
                                'DAILY TARGET',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                  color: c.accent,
                                ),
                              ),
                              if (!narrow) ...[
                                const SizedBox(width: 10),
                                TagChip(
                                  label: relativeDayLabel(today, DateTime.now()),
                                  dense: true,
                                  color: c.muted,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 10),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: formatMinutes(minutes, compact: true),
                                  style: TextStyle(
                                    fontFamily: 'InterDisplay',
                                    fontSize: narrow ? 34 : 44,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -1.8,
                                    height: 1.0,
                                    color: c.text,
                                  ),
                                ),
                                TextSpan(
                                  text: '  / ${formatMinutes(goalMinutes, compact: true)}',
                                  style: TextStyle(
                                    fontFamily: 'InterDisplay',
                                    fontSize: narrow ? 14 : 17,
                                    fontWeight: FontWeight.w500,
                                    color: c.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            pct >= 100
                                ? 'Daily goal complete. That is how momentum is built.'
                                : remaining == 0
                                    ? 'A focused start. Keep the thread going.'
                                    : '$pct% of today’s goal · ${formatMinutes(remaining)} to go',
                            style: TextStyle(fontSize: 11.5, height: 1.4, color: c.muted),
                          ),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: progress),
                              duration: const Duration(milliseconds: 800),
                              curve: Curves.easeOutCubic,
                              builder: (_, v, __) => Stack(
                                children: [
                                  Container(height: 7, color: c.surfaceHi),
                                  FractionallySizedBox(
                                    widthFactor: v,
                                    child: Container(
                                      height: 7,
                                      decoration: BoxDecoration(
                                        gradient: c.accentGradient,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 9,
                            runSpacing: 8,
                            children: [
                              GradientButton(
                                label: 'Start focus',
                                icon: Icons.play_arrow_rounded,
                                onPressed: onStartFocus,
                                height: 42,
                              ),
                              GhostButton(
                                label: 'Log session',
                                icon: Icons.add_rounded,
                                onPressed: onLog,
                              ),
                            ],
                          ),
                          const SizedBox(height: 13),
                          Wrap(
                            spacing: 13,
                            runSpacing: 6,
                            children: [
                              _HeroMeta(icon: Icons.timer_outlined, text: '$sessions sessions'),
                              _HeroMeta(icon: Icons.check_circle_outline_rounded, text: '$tasksDone/$tasksTotal targets'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    RadialRing(
                      value: progress,
                      size: narrow ? 104 : 142,
                      strokeWidth: narrow ? 9 : 11,
                      gradient: c.accentGradient,
                      glow: true,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$pct%',
                            style: TextStyle(
                              fontFamily: 'InterDisplay',
                              fontSize: narrow ? 22 : 30,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -1,
                              color: c.text,
                            ),
                          ),
                          Text(
                            'of goal',
                            style: TextStyle(fontSize: narrow ? 8.5 : 10, color: c.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMeta extends StatelessWidget {
  final IconData icon;
  final String text;
  const _HeroMeta({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: c.faint),
        const SizedBox(width: 5),
        Text(text, style: TextStyle(fontSize: 10.5, color: c.muted)),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final int streak;
  final int sessions;
  final int tasksDone;
  final int tasksTotal;
  final int weekMinutes;

  const _StatsGrid({
    required this.streak,
    required this.sessions,
    required this.tasksDone,
    required this.tasksTotal,
    required this.weekMinutes,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final width = MediaQuery.sizeOf(context).width;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = width >= 900 ? 4 : 2;
        const spacing = 12.0;
        final tileWidth = (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            SizedBox(
              width: tileWidth,
              child: StatTile(
                icon: Icons.local_fire_department_rounded,
                label: 'Day streak',
                value: '$streak',
                color: c.amber,
              ),
            ),
            SizedBox(
              width: tileWidth,
              child: StatTile(
                icon: Icons.timer_rounded,
                label: 'Sessions today',
                value: '$sessions',
                color: c.accent,
              ),
            ),
            SizedBox(
              width: tileWidth,
              child: StatTile(
                icon: Icons.task_alt_rounded,
                label: 'Targets done',
                value: '$tasksDone/$tasksTotal',
                color: c.mint,
              ),
            ),
            SizedBox(
              width: tileWidth,
              child: StatTile(
                icon: Icons.auto_graph_rounded,
                label: 'This week',
                value: formatMinutes(weekMinutes, compact: true),
                color: c.blue,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TodayTargets extends StatelessWidget {
  final AppState state;
  final VoidCallback onViewAll;

  const _TodayTargets({required this.state, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final tasks = state.todayTargets;
    final progress = state.todayProgress;
    final visible = tasks.take(7).toList();
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Today’s targets',
            subtitle: progress.total == 0
                ? 'A clean slate for a focused day.'
                : '${progress.done} of ${progress.total} complete · ${formatMinutes(state.todayMinutes, compact: true)} studied',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconAction(
                  icon: Icons.add_rounded,
                  tooltip: 'Add target',
                  filled: true,
                  onPressed: () => showTaskEditor(context, initialDate: state.today),
                ),
              ],
            ),
          ),
          if (progress.total > 0) ...[
            const SizedBox(height: 13),
            ProgressBar(value: progress.value, height: 5),
          ],
          const SizedBox(height: 8),
          if (tasks.isEmpty)
            EmptyState(
              icon: Icons.flag_outlined,
              title: 'A clean slate',
              message: 'Set one meaningful target for today. Small, specific and finishable.',
              actionLabel: 'Add a target',
              onAction: () => showTaskEditor(context, initialDate: state.today),
            )
          else
            for (final task in visible)
              TaskListTile(
                task: task,
                onTap: () => showTaskEditor(context, task: task),
                onToggle: () => state.toggleTask(task.id),
                onMore: () => showTaskActions(context, task),
              ),
          if (tasks.length > 7)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: onViewAll,
                style: TextButton.styleFrom(
                  foregroundColor: c.accent,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  textStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                ),
                child: Text('View all ${tasks.length} targets'),
              ),
            ),
          if (tasks.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onViewAll,
                icon: const Icon(Icons.arrow_forward_rounded, size: 14),
                label: const Text('Open board'),
                style: TextButton.styleFrom(
                  foregroundColor: c.muted,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  textStyle: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PeriodCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final PeriodProgress progress;
  final VoidCallback onTap;

  const _PeriodCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(15),
      radius: 20,
      child: Row(
        children: [
          RadialRing(
            value: progress.value,
            size: 44,
            strokeWidth: 4.5,
            gradient: LinearGradient(colors: [color, lighten(color, 0.12)]),
            child: Icon(icon, size: 15, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 9.5, color: c.faint),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(child: ProgressBar(value: progress.value, height: 4, gradient: LinearGradient(colors: [color, lighten(color, 0.1)]))),
                    const SizedBox(width: 8),
                    Text(
                      '${progress.done}/${progress.total}',
                      style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: c.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded, size: 17, color: c.faint),
        ],
      ),
    );
  }
}

class _MomentumCard extends StatelessWidget {
  final AppState state;
  final List<DayStat> data;
  final VoidCallback onDetails;

  const _MomentumCard({required this.state, required this.data, required this.onDetails});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final total = data.fold<int>(0, (s, d) => s + d.minutes);
    final best = state.bestDay(7);
    final avg = data.isEmpty ? 0 : (total / data.length).round();
    final delta = state.weekDelta;
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Momentum',
            subtitle: 'Your last seven days of deep work',
            trailing: TagChip(
              label: delta >= 0 ? '+${(delta * 100).round()}%' : '${(delta * 100).round()}%',
              color: delta >= 0 ? c.mint : c.rose,
              icon: delta >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              dense: true,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatMinutes(total, compact: true),
                style: const TextStyle(
                  fontFamily: 'InterDisplay',
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(width: 7),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('this week', style: TextStyle(fontSize: 10.5, color: c.muted)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          StudyAreaChart(data: data, height: 165, color: c.accent),
          const SizedBox(height: 8),
          Row(
            children: [
              _MiniMetric(
                label: 'Best day',
                value: best == null ? '—' : weekdayShort(best.date),
                accent: c.amber,
              ),
              const SizedBox(width: 18),
              _MiniMetric(
                label: 'Daily average',
                value: formatMinutes(avg, compact: true),
                accent: c.mint,
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onDetails,
                icon: const Icon(Icons.open_in_new_rounded, size: 13),
                label: const Text('Details'),
                style: TextButton.styleFrom(
                  foregroundColor: c.faint,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  const _MiniMetric({required this.label, required this.value, required this.accent});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Row(
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 10, color: c.faint)),
        const SizedBox(width: 5),
        Text(value, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: c.text)),
      ],
    );
  }
}

class _NextUpCard extends StatelessWidget {
  final AppState state;
  final VoidCallback onFocus;

  const _NextUpCard({required this.state, required this.onFocus});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final task = state.upNext;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bolt_rounded, size: 16, color: c.amber),
              const SizedBox(width: 6),
              Text(
                'NEXT UP',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.3,
                  color: c.amber,
                ),
              ),
              const Spacer(),
              if (task != null)
                IconAction(
                  icon: Icons.edit_rounded,
                  tooltip: 'Edit target',
                  size: 30,
                  onPressed: () => showTaskEditor(context, task: task),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (task == null)
            Text(
              'Everything is clear. Add a target or take a well-earned break.',
              style: TextStyle(fontSize: 11.5, height: 1.5, color: c.muted),
            )
          else ...[
            Text(
              task.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.3),
            ),
            const SizedBox(height: 7),
            Wrap(
              spacing: 7,
              runSpacing: 5,
              children: [
                TagChip(label: task.subject, dense: true, color: c.accent),
                TagChip(
                  label: task.priority.label,
                  dense: true,
                  color: priorityColor(task.priority, c),
                ),
                TagChip(label: '${task.estimateMinutes}m', dense: true, color: c.muted),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: GradientButton(
                label: 'Start a focus block',
                icon: Icons.play_arrow_rounded,
                height: 42,
                onPressed: onFocus,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  final DateTime day;
  const _QuoteCard({required this.day});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return GlassCard(
      padding: const EdgeInsets.all(18),
      radius: 20,
      gradient: LinearGradient(
        colors: [
          c.accent2.withValues(alpha: c.isDark ? 0.10 : 0.07),
          c.surface,
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '“',
                style: TextStyle(
                  fontFamily: 'InterDisplay',
                  fontSize: 38,
                  height: 0.7,
                  color: c.accent.withValues(alpha: 0.6),
                ),
              ),
              const Spacer(),
              Text(
                'DAILY NOTE',
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.3,
                  color: c.faint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            quoteForDay(day),
            style: TextStyle(fontSize: 12.5, height: 1.55, color: c.text.withValues(alpha: 0.88)),
          ),
          const SizedBox(height: 8),
          Text('— Hana Kiyotaka Study OS', style: TextStyle(fontSize: 10, color: c.faint)),
        ],
      ),
    );
  }
}
