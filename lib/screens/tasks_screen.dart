import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/hana_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';

class TasksScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const TasksScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final scope = state.tasksScope;
    final anchor = state.tasksAnchor;
    final tasks = state.tasksForScope(scope, anchor);
    final progress = state.periodProgress(scope, anchor);
    final todo = tasks.where((t) => t.status == TaskStatus.todo).toList();
    final doing = tasks.where((t) => t.status == TaskStatus.doing).toList();
    final done = tasks.where((t) => t.status == TaskStatus.done).toList();
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < 840;
    final current = _isCurrent(scope, anchor);
    final periodLabel = scopePeriodLabel(scope.name, anchor);

    final defaultDate = _defaultDate(scope, anchor);

    return Padding(
      padding: EdgeInsets.fromLTRB(mobile ? 16 : 28, mobile ? 10 : 22, mobile ? 16 : 28, mobile ? 8 : 18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                eyebrow: 'Plan · move · finish',
                title: 'Targets',
                subtitle: 'Turn intentions into visible progress, one column at a time.',
                actions: GradientButton(
                  label: 'New target',
                  icon: Icons.add_rounded,
                  onPressed: () => showTaskEditor(
                    context,
                    initialDate: defaultDate,
                    initialScope: scope,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final narrow = constraints.maxWidth < 700;
                  final tabs = SegmentedTabs<TaskScope>(
                    expand: narrow,
                    value: scope,
                    items: [
                      SegmentItem(
                        value: TaskScope.daily,
                        label: 'Daily',
                        badge: '${state.tasksForScope(TaskScope.daily, anchor).length}',
                      ),
                      SegmentItem(
                        value: TaskScope.weekly,
                        label: 'Weekly',
                        badge: '${state.tasksForScope(TaskScope.weekly, anchor).length}',
                      ),
                      SegmentItem(
                        value: TaskScope.monthly,
                        label: 'Monthly',
                        badge: '${state.tasksForScope(TaskScope.monthly, anchor).length}',
                      ),
                    ],
                    onChanged: state.setTasksScope,
                  );
                  final nav = _PeriodNavigator(
                    label: periodLabel,
                    current: current,
                    onPrev: () => state.shiftTasksPeriod(-1),
                    onNext: () => state.shiftTasksPeriod(1),
                    onToday: state.resetTasksAnchor,
                  );
                  if (narrow) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        tabs,
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(child: nav),
                            const SizedBox(width: 10),
                            _ProgressPill(progress: progress),
                          ],
                        ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      tabs,
                      const SizedBox(width: 14),
                      Expanded(child: nav),
                      const SizedBox(width: 10),
                      _ProgressPill(progress: progress),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              _BoardSummary(
                todo: todo.length,
                doing: doing.length,
                done: done.length,
                progress: progress,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 840) {
                      final columnWidth = (constraints.maxWidth * 0.86).clamp(250.0, 330.0);
                      return ListView.separated(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: 3,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final status = TaskStatus.values[index];
                          return SizedBox(
                            width: columnWidth,
                            height: constraints.maxHeight,
                            child: _BoardColumn(
                              status: status,
                              tasks: _forStatus(status, tasks),
                              onDrop: (id) => state.setTaskStatus(id, status),
                              onAdd: () => showTaskEditor(
                                context,
                                initialDate: defaultDate,
                                initialScope: scope,
                              ),
                              onTaskTap: (task) => showTaskEditor(context, task: task),
                              onTaskMore: (task) => showTaskActions(context, task),
                              onTaskToggle: (task) => state.toggleTask(task.id),
                              draggingWidth: columnWidth - 24,
                            ),
                          );
                        },
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < 3; i++) ...[
                          Expanded(
                            child: _BoardColumn(
                              status: TaskStatus.values[i],
                              tasks: _forStatus(TaskStatus.values[i], tasks),
                              onDrop: (id) => state.setTaskStatus(id, TaskStatus.values[i]),
                              onAdd: () => showTaskEditor(
                                context,
                                initialDate: defaultDate,
                                initialScope: scope,
                              ),
                              onTaskTap: (task) => showTaskEditor(context, task: task),
                              onTaskMore: (task) => showTaskActions(context, task),
                              onTaskToggle: (task) => state.toggleTask(task.id),
                              draggingWidth: (constraints.maxWidth - 28) / 3 - 24,
                            ),
                          ),
                          if (i != 2) const SizedBox(width: 14),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static List<StudyTask> _forStatus(TaskStatus status, List<StudyTask> tasks) {
    final list = tasks.where((t) => t.status == status).toList();
    if (status == TaskStatus.done) {
      list.sort((a, b) => (b.completedAt ?? b.due).compareTo(a.completedAt ?? a.due));
    }
    return list;
  }

  static bool _isCurrent(TaskScope scope, DateTime anchor) {
    final now = DateTime.now();
    return switch (scope) {
      TaskScope.daily => isSameDay(anchor, now),
      TaskScope.weekly => isSameDay(startOfWeek(anchor), startOfWeek(now)),
      TaskScope.monthly => isSameMonth(anchor, now),
    };
  }

  static DateTime _defaultDate(TaskScope scope, DateTime anchor) {
    final now = dateOnly(DateTime.now());
    return switch (scope) {
      TaskScope.daily => anchor,
      TaskScope.weekly =>
        !now.isBefore(startOfWeek(anchor)) && now.isBefore(startOfWeek(anchor).add(const Duration(days: 7)))
            ? now
            : anchor,
      TaskScope.monthly => isSameMonth(now, anchor) ? now : anchor,
    };
  }
}

class _PeriodNavigator extends StatelessWidget {
  final String label;
  final bool current;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToday;

  const _PeriodNavigator({
    required this.label,
    required this.current,
    required this.onPrev,
    required this.onNext,
    required this.onToday,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: c.surface.withValues(alpha: c.isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          IconAction(
            icon: Icons.chevron_left_rounded,
            tooltip: 'Previous period',
            size: 32,
            onPressed: onPrev,
          ),
          Expanded(
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: current ? c.text : c.accent,
                ),
              ),
            ),
          ),
          if (!current) ...[
            TextButton(
              onPressed: onToday,
              style: TextButton.styleFrom(
                foregroundColor: c.accent,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
              ),
              child: const Text('Today'),
            ),
            const SizedBox(width: 2),
          ],
          IconAction(
            icon: Icons.chevron_right_rounded,
            tooltip: 'Next period',
            size: 32,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class _ProgressPill extends StatelessWidget {
  final PeriodProgress progress;
  const _ProgressPill({required this.progress});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: c.accent.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: c.accent.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${(progress.value * 100).round()}%',
            style: TextStyle(
              fontFamily: 'InterDisplay',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: c.accent,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${progress.done}/${progress.total}',
            style: TextStyle(fontSize: 10.5, color: c.muted),
          ),
        ],
      ),
    );
  }
}

class _BoardSummary extends StatelessWidget {
  final int todo;
  final int doing;
  final int done;
  final PeriodProgress progress;

  const _BoardSummary({
    required this.todo,
    required this.doing,
    required this.done,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Row(
      children: [
        Expanded(
          child: ProgressBar(
            value: progress.value,
            height: 5,
            gradient: LinearGradient(colors: [c.accent, c.mint]),
          ),
        ),
        const SizedBox(width: 14),
        _Count(label: 'To do', count: todo, color: c.faint),
        const SizedBox(width: 12),
        _Count(label: 'Doing', count: doing, color: c.amber),
        const SizedBox(width: 12),
        _Count(label: 'Done', count: done, color: c.mint),
      ],
    );
  }
}

class _Count extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _Count({required this.label, required this.count, required this.color});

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
        Text('$count', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c.text)),
        const SizedBox(width: 3),
        Text(label, style: TextStyle(fontSize: 9.5, color: c.faint)),
      ],
    );
  }
}

class _BoardColumn extends StatefulWidget {
  final TaskStatus status;
  final List<StudyTask> tasks;
  final ValueChanged<String> onDrop;
  final VoidCallback onAdd;
  final ValueChanged<StudyTask> onTaskTap;
  final ValueChanged<StudyTask> onTaskMore;
  final ValueChanged<StudyTask> onTaskToggle;
  final double draggingWidth;

  const _BoardColumn({
    required this.status,
    required this.tasks,
    required this.onDrop,
    required this.onAdd,
    required this.onTaskTap,
    required this.onTaskMore,
    required this.onTaskToggle,
    required this.draggingWidth,
  });

  @override
  State<_BoardColumn> createState() => _BoardColumnState();
}

class _BoardColumnState extends State<_BoardColumn> {
  bool _candidate = false;

  Color _color(HanaColors c) {
    return switch (widget.status) {
      TaskStatus.todo => c.faint,
      TaskStatus.doing => c.amber,
      TaskStatus.done => c.mint,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final color = _color(c);
    final mobile = MediaQuery.sizeOf(context).width < 840;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      decoration: BoxDecoration(
        gradient: c.cardGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _candidate ? color.withValues(alpha: 0.55) : c.border,
          width: _candidate ? 1.4 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: c.isDark ? 0.18 : 0.04),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 8, 10),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 7),
                Text(
                  widget.status.label,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: c.surfaceHi,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${widget.tasks.length}',
                    style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: c.muted),
                  ),
                ),
                const Spacer(),
                if (widget.status == TaskStatus.todo)
                  IconAction(
                    icon: Icons.add_rounded,
                    tooltip: 'Add target',
                    size: 30,
                    onPressed: widget.onAdd,
                  ),
              ],
            ),
          ),
          DividerLine(),
          Expanded(
            child: DragTarget<String>(
              onWillAcceptWithDetails: (details) {
                setState(() => _candidate = true);
                return true;
              },
              onLeave: (_) => setState(() => _candidate = false),
              onAcceptWithDetails: (details) {
                setState(() => _candidate = false);
                HapticFeedback.selectionClick();
                widget.onDrop(details.data);
              },
              builder: (context, candidateData, rejectedData) {
                return widget.tasks.isEmpty
                    ? _EmptyColumn(status: widget.status)
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                        physics: const BouncingScrollPhysics(),
                        itemCount: widget.tasks.length,
                        itemBuilder: (context, index) {
                          final task = widget.tasks[index];
                          final card = _TaskCard(
                            task: task,
                            onTap: () => widget.onTaskTap(task),
                            onMore: () => widget.onTaskMore(task),
                            onToggle: () => widget.onTaskToggle(task),
                          );
                          final feedback = Material(
                            color: Colors.transparent,
                            child: SizedBox(
                              width: widget.draggingWidth,
                              child: _TaskCard(
                                task: task,
                                onTap: () {},
                                onMore: () {},
                                onToggle: () {},
                                dragging: true,
                              ),
                            ),
                          );
                          if (mobile) {
                            return LongPressDraggable<String>(
                              data: task.id,
                              feedback: feedback,
                              childWhenDragging: Opacity(opacity: 0.3, child: card),
                              child: card,
                            );
                          }
                          return Draggable<String>(
                            data: task.id,
                            feedback: feedback,
                            childWhenDragging: Opacity(opacity: 0.3, child: card),
                            child: card,
                          );
                        },
                      );
              },
            ),
          ),
          if (widget.status == TaskStatus.todo)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onAdd,
                  borderRadius: BorderRadius.circular(11),
                  child: Container(
                    height: 38,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: c.border),
                      color: c.surfaceAlt.withValues(alpha: 0.28),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_rounded, size: 15, color: c.muted),
                        const SizedBox(width: 5),
                        Text(
                          'Add target',
                          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: c.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyColumn extends StatelessWidget {
  final TaskStatus status;
  const _EmptyColumn({required this.status});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final text = switch (status) {
      TaskStatus.todo => 'Nothing queued. Add the next meaningful move.',
      TaskStatus.doing => 'Drag a target here when you begin working on it.',
      TaskStatus.done => 'Finished targets will land here.',
    };
    final icon = switch (status) {
      TaskStatus.todo => Icons.inbox_rounded,
      TaskStatus.doing => Icons.timelapse_rounded,
      TaskStatus.done => Icons.task_alt_rounded,
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: c.faint),
            const SizedBox(height: 8),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.5, height: 1.5, color: c.faint),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskCard extends StatefulWidget {
  final StudyTask task;
  final VoidCallback onTap;
  final VoidCallback onMore;
  final VoidCallback onToggle;
  final bool dragging;

  const _TaskCard({
    required this.task,
    required this.onTap,
    required this.onMore,
    required this.onToggle,
    this.dragging = false,
  });

  @override
  State<_TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<_TaskCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final task = widget.task;
    final done = task.isDone;
    final accent = priorityColor(task.priority, c);
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: widget.dragging
              ? c.surfaceHi
              : (_hover ? c.surfaceAlt : c.surfaceAlt.withValues(alpha: 0.55)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _hover || widget.dragging ? c.borderStrong : c.border),
          boxShadow: widget.dragging
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 26,
                    offset: const Offset(0, 14),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(11, 11, 7, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TaskCheck(status: task.status, onTap: widget.onToggle, size: 20),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          task.title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                            color: done ? c.faint : c.text,
                            decoration: done ? TextDecoration.lineThrough : null,
                            decorationColor: c.faint,
                          ),
                        ),
                      ),
                      IconAction(
                        icon: Icons.more_horiz_rounded,
                        tooltip: 'Target options',
                        size: 28,
                        onPressed: widget.onMore,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(left: 29),
                    child: Wrap(
                      spacing: 7,
                      runSpacing: 5,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                        ),
                        Text(task.subject, style: TextStyle(fontSize: 9.5, color: c.muted)),
                        Text('·', style: TextStyle(fontSize: 9.5, color: c.faint)),
                        Text('${task.estimateMinutes}m', style: TextStyle(fontSize: 9.5, color: c.faint)),
                        if (!isSameDay(task.due, DateTime.now())) ...[
                          Text('·', style: TextStyle(fontSize: 9.5, color: c.faint)),
                          Text(
                            shortDate(task.due),
                            style: TextStyle(
                              fontSize: 9.5,
                              color: task.due.isBefore(dateOnly(DateTime.now())) && !done ? c.rose : c.faint,
                            ),
                          ),
                        ],
                        TagChip(
                          label: task.scope.label,
                          dense: true,
                          color: task.scope == TaskScope.daily ? c.accent : c.muted,
                        ),
                      ],
                    ),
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
