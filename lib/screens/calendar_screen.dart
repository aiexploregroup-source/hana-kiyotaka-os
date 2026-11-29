import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/hana_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';

class CalendarScreen extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const CalendarScreen({super.key, required this.onNavigate});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final now = dateOnly(DateTime.now());
    _month = startOfMonth(now);
    _selected = now;
  }

  void _shiftMonth(int direction) {
    final next = addMonths(_month, direction);
    final now = dateOnly(DateTime.now());
    setState(() {
      _month = next;
      _selected = isSameMonth(next, now) ? now : DateTime(next.year, next.month, 1);
    });
  }

  void _today() {
    final now = dateOnly(DateTime.now());
    setState(() {
      _month = startOfMonth(now);
      _selected = now;
    });
  }

  void _select(DateTime date) {
    setState(() {
      _selected = date;
      if (!isSameMonth(date, _month)) _month = startOfMonth(date);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = context.hana;
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < 840;
    final today = state.today;
    final monthStart = startOfMonth(_month);
    final monthEnd = endOfMonth(_month);
    final monthTasks = state.tasks
        .where((t) => isSameMonth(t.due, _month))
        .toList();
    final monthDone = monthTasks.where((t) => t.isDone).length;
    final monthMinutes = state.minutesInRange(monthStart, monthEnd);
    final grid = monthGrid(_month);
    final selectedTasks = state.tasksForDay(_selected);
    final selectedSessions = state.sessionsForDay(_selected);
    final tasksByDay = <String, List<StudyTask>>{};
    for (final task in state.tasks) {
      tasksByDay.putIfAbsent(dateKey(task.due), () => []).add(task);
    }

    final calendarCard = _CalendarCard(
      month: _month,
      selected: _selected,
      today: today,
      grid: grid,
      tasksByDay: tasksByDay,
      onSelect: _select,
    );

    final dayPanel = _DayPanel(
      selected: _selected,
      today: today,
      tasks: selectedTasks,
      sessions: selectedSessions,
      onAdd: () => showTaskEditor(context, initialDate: _selected),
      onTaskTap: (task) => showTaskEditor(context, task: task),
      onTaskMore: (task) => showTaskActions(context, task),
      onTaskToggle: (task) => state.toggleTask(task.id),
    );

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(mobile ? 16 : 28, mobile ? 10 : 22, mobile ? 16 : 28, mobile ? 24 : 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                eyebrow: 'The whole picture',
                title: 'Calendar',
                subtitle: 'Every target has a place. Select a day to see the plan.',
                actions: GradientButton(
                  label: 'New target',
                  icon: Icons.add_rounded,
                  onPressed: () => showTaskEditor(context, initialDate: _selected),
                ),
              ),
              const SizedBox(height: 16),
              _MonthBar(
                month: _month,
                isCurrent: isSameMonth(_month, today),
                onPrev: () => _shiftMonth(-1),
                onNext: () => _shiftMonth(1),
                onToday: _today,
              ),
              const SizedBox(height: 12),
              _MonthStats(
                tasks: monthTasks.length,
                done: monthDone,
                minutes: monthMinutes,
                mobile: mobile,
              ),
              const SizedBox(height: 12),
              if (!mobile && width >= 1000)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: calendarCard),
                    const SizedBox(width: 16),
                    SizedBox(width: 360, child: dayPanel),
                  ],
                )
              else ...[
                calendarCard,
                const SizedBox(height: 16),
                dayPanel,
              ],
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LegendDot(color: c.mint, label: 'Done'),
                  const SizedBox(width: 16),
                  _LegendDot(color: c.amber, label: 'In progress'),
                  const SizedBox(width: 16),
                  _LegendDot(color: c.accent, label: 'To do'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthBar extends StatelessWidget {
  final DateTime month;
  final bool isCurrent;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToday;

  const _MonthBar({
    required this.month,
    required this.isCurrent,
    required this.onPrev,
    required this.onNext,
    required this.onToday,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: c.surface.withValues(alpha: c.isDark ? 0.55 : 0.72),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          IconAction(
            icon: Icons.chevron_left_rounded,
            tooltip: 'Previous month',
            onPressed: onPrev,
          ),
          const SizedBox(width: 4),
          Text(
            monthYear(month),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 19),
          ),
          const SizedBox(width: 8),
          if (!isCurrent)
            TagChip(
              label: 'Today',
              color: c.accent,
              icon: Icons.today_rounded,
              onTap: onToday,
              dense: true,
            ),
          const Spacer(),
          Text(
            '${daysInMonth(month)} days',
            style: TextStyle(fontSize: 10.5, color: c.faint),
          ),
          const SizedBox(width: 4),
          IconAction(
            icon: Icons.chevron_right_rounded,
            tooltip: 'Next month',
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class _MonthStats extends StatelessWidget {
  final int tasks;
  final int done;
  final int minutes;
  final bool mobile;

  const _MonthStats({
    required this.tasks,
    required this.done,
    required this.minutes,
    required this.mobile,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final items = [
      _MonthStatData(Icons.flag_outlined, '$tasks', 'Targets', c.accent),
      _MonthStatData(Icons.task_alt_rounded, '$done', 'Completed', c.mint),
      _MonthStatData(Icons.schedule_rounded, formatMinutes(minutes, compact: true), 'Studied', c.amber),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: mobile ? 10 : 14, vertical: 11),
              decoration: BoxDecoration(
                color: c.surface.withValues(alpha: c.isDark ? 0.36 : 0.55),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.border),
              ),
              child: Row(
                children: [
                  Icon(items[i].icon, size: 15, color: items[i].color),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          items[i].value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'InterDisplay',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                        Text(
                          items[i].label,
                          maxLines: 1,
                          style: TextStyle(fontSize: 9, color: c.faint),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (i != items.length - 1) const SizedBox(width: 9),
        ],
      ],
    );
  }
}

class _MonthStatData {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  const _MonthStatData(this.icon, this.value, this.label, this.color);
}

class _CalendarCard extends StatelessWidget {
  final DateTime month;
  final DateTime selected;
  final DateTime today;
  final List<DateTime> grid;
  final Map<String, List<StudyTask>> tasksByDay;
  final ValueChanged<DateTime> onSelect;

  const _CalendarCard({
    required this.month,
    required this.selected,
    required this.today,
    required this.grid,
    required this.tasksByDay,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      child: Column(
        children: [
          Row(
            children: [
              for (final label in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'])
                Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                        color: label == 'Sat' || label == 'Sun' ? c.faint : c.muted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final cellWidth = (constraints.maxWidth - 4) / 7;
              final cellHeight = (cellWidth * 0.86).clamp(44.0, 82.0);
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 42,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisExtent: cellHeight,
                  crossAxisSpacing: 2,
                  mainAxisSpacing: 2,
                ),
                itemBuilder: (context, index) {
                  final date = grid[index];
                  return _CalendarCell(
                    date: date,
                    inMonth: isSameMonth(date, month),
                    selected: isSameDay(date, selected),
                    today: isSameDay(date, today),
                    tasks: tasksByDay[dateKey(date)] ?? const [],
                    onTap: () => onSelect(date),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CalendarCell extends StatefulWidget {
  final DateTime date;
  final bool inMonth;
  final bool selected;
  final bool today;
  final List<StudyTask> tasks;
  final VoidCallback onTap;

  const _CalendarCell({
    required this.date,
    required this.inMonth,
    required this.selected,
    required this.today,
    required this.tasks,
    required this.onTap,
  });

  @override
  State<_CalendarCell> createState() => _CalendarCellState();
}

class _CalendarCellState extends State<_CalendarCell> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final selected = widget.selected;
    final today = widget.today;
    final taskColors = widget.tasks.take(3).map((t) {
      return switch (t.status) {
        TaskStatus.done => c.mint,
        TaskStatus.doing => c.amber,
        TaskStatus.todo => c.accent,
      };
    }).toList();
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.fromLTRB(7, 6, 7, 5),
            decoration: BoxDecoration(
              color: selected
                  ? c.accent.withValues(alpha: 0.14)
                  : (_hover && widget.inMonth
                      ? c.surfaceAlt.withValues(alpha: 0.7)
                      : Colors.transparent),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected
                    ? c.accent.withValues(alpha: 0.45)
                    : (today
                        ? c.accent.withValues(alpha: 0.30)
                        : Colors.transparent),
              ),
            ),
            child: Opacity(
              opacity: widget.inMonth ? 1 : 0.32,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${widget.date.day}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: today || selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected
                              ? c.accent
                              : (today ? c.accent : c.text),
                        ),
                      ),
                      const Spacer(),
                      if (today)
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  const Spacer(),
                  if (widget.tasks.isNotEmpty)
                    Row(
                      children: [
                        for (final color in taskColors)
                          Container(
                            width: 4.5,
                            height: 4.5,
                            margin: const EdgeInsets.only(right: 2.5),
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                        if (widget.tasks.length > 3)
                          Text(
                            '+${widget.tasks.length - 3}',
                            style: TextStyle(fontSize: 7, color: c.faint, fontWeight: FontWeight.w600),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayPanel extends StatelessWidget {
  final DateTime selected;
  final DateTime today;
  final List<StudyTask> tasks;
  final List<StudySession> sessions;
  final VoidCallback onAdd;
  final ValueChanged<StudyTask> onTaskTap;
  final ValueChanged<StudyTask> onTaskMore;
  final ValueChanged<StudyTask> onTaskToggle;

  const _DayPanel({
    required this.selected,
    required this.today,
    required this.tasks,
    required this.sessions,
    required this.onAdd,
    required this.onTaskTap,
    required this.onTaskMore,
    required this.onTaskToggle,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final minutes = sessions.fold<int>(0, (s, e) => s + e.minutes);
    final done = tasks.where((t) => t.isDone).length;
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      relativeDayLabel(selected, today).toUpperCase(),
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.3,
                        color: isSameDay(selected, today) ? c.accent : c.faint,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      fullDate(selected),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 19),
                    ),
                  ],
                ),
              ),
              IconAction(
                icon: Icons.add_rounded,
                tooltip: 'Add target for this day',
                filled: true,
                onPressed: onAdd,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                c.accent.withValues(alpha: 0.09),
                c.accent3.withValues(alpha: 0.04),
              ]),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.accent.withValues(alpha: 0.14)),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: c.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.timer_outlined, size: 17, color: c.accent),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        minutes == 0 ? 'No study logged' : formatMinutes(minutes),
                        style: const TextStyle(
                          fontFamily: 'InterDisplay',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                        ),
                      ),
                      Text(
                        '${sessions.length} ${plural(sessions.length, 'session')} · $done/${tasks.length} targets done',
                        style: TextStyle(fontSize: 9.5, color: c.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                'TARGETS',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.3,
                  color: c.muted,
                ),
              ),
              const Spacer(),
              Text('${tasks.length}', style: TextStyle(fontSize: 10, color: c.faint)),
            ],
          ),
          const SizedBox(height: 6),
          if (tasks.isEmpty)
            EmptyState(
              icon: Icons.event_available_rounded,
              title: 'Nothing planned',
              message: 'A clear day is an opportunity. Add one target worth showing up for.',
              actionLabel: 'Add a target',
              onAction: onAdd,
              padding: const EdgeInsets.symmetric(vertical: 18),
            )
          else
            for (final task in tasks)
              TaskListTile(
                task: task,
                onTap: () => onTaskTap(task),
                onToggle: () => onTaskToggle(task),
                onMore: () => onTaskMore(task),
                showScope: true,
              ),
          if (sessions.isNotEmpty) ...[
            const SizedBox(height: 12),
            DividerLine(),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  'STUDY LOG',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.3,
                    color: c.muted,
                  ),
                ),
                const Spacer(),
                Text(formatMinutes(minutes, compact: true), style: TextStyle(fontSize: 10, color: c.faint)),
              ],
            ),
            const SizedBox(height: 4),
            for (final session in sessions.take(4))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(color: c.mint, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            session.topic,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                          ),
                          Text(
                            '${timeLabel(session.startedAt)} · ${session.subject}',
                            style: TextStyle(fontSize: 9, color: c.faint),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${session.minutes}m',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: c.muted),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(fontSize: 9.5, color: c.faint)),
      ],
    );
  }
}
