import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/hana_theme.dart';
import '../utils/date_utils.dart';
import 'common.dart';

Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
}) {
  final wide = MediaQuery.sizeOf(context).width >= 760;
  if (wide) {
    return showDialog<T>(
      context: context,
      barrierDismissible: dismissible,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: builder(ctx),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (ctx) {
      final bottom = MediaQuery.paddingOf(ctx).bottom;
      final insets = MediaQuery.viewInsetsOf(ctx).bottom;
      return Padding(
        padding: EdgeInsets.only(left: 10, right: 10, bottom: bottom + 10 + insets),
        child: builder(ctx),
      );
    },
  );
}

class AppSheetFrame extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? footer;
  final IconData? icon;

  const AppSheetFrame({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.footer,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;
    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: c.isDark ? 0.45 : 0.12),
            blurRadius: 50,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 14, 12),
            child: Row(
              children: [
                if (icon != null) ...[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: c.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, size: 18, color: c.accent),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 20),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: TextStyle(fontSize: 11.5, color: c.muted),
                        ),
                      ],
                    ],
                  ),
                ),
                IconAction(
                  icon: Icons.close_rounded,
                  tooltip: 'Close',
                  size: 36,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          DividerLine(),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
              child: child,
            ),
          ),
          if (footer != null) ...[
            DividerLine(),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 16),
              child: footer!,
            ),
          ],
        ],
      ),
    );
  }
}

InputDecoration hanaInput(
  BuildContext context, {
  String? hint,
  String? label,
  IconData? icon,
  String? prefixText,
}) {
  final c = context.hana;
  OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hint,
    labelText: label,
    filled: true,
    fillColor: c.surfaceAlt.withValues(alpha: 0.55),
    prefixIcon: icon != null ? Icon(icon, size: 18, color: c.muted) : null,
    prefixText: prefixText,
    prefixStyle: TextStyle(fontSize: 13, color: c.muted),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: border(c.border),
    enabledBorder: border(c.border),
    focusedBorder: border(c.accent, 1.4),
    errorBorder: border(c.rose),
    hintStyle: TextStyle(fontSize: 13, color: c.faint),
    labelStyle: TextStyle(fontSize: 13, color: c.muted),
    floatingLabelStyle: TextStyle(fontSize: 12, color: c.accent),
  );
}

Future<bool> showConfirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
  bool destructive = true,
}) async {
  final c = context.hana;
  final result = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: c.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: c.isDark ? 0.45 : 0.12),
                blurRadius: 50,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: (destructive ? c.rose : c.accent).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  destructive ? Icons.delete_outline_rounded : Icons.help_outline_rounded,
                  color: destructive ? c.rose : c.accent,
                  size: 21,
                ),
              ),
              const SizedBox(height: 16),
              Text(title, style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(fontSize: 19)),
              const SizedBox(height: 7),
              Text(message, style: TextStyle(fontSize: 12.5, height: 1.5, color: c.muted)),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GhostButton(label: 'Cancel', onPressed: () => Navigator.pop(ctx, false)),
                  const SizedBox(width: 10),
                  GradientButton(
                    label: confirmLabel,
                    onPressed: () => Navigator.pop(ctx, true),
                    gradient: destructive
                        ? LinearGradient(colors: [c.rose, darken(c.rose, 0.12)])
                        : c.accentGradient,
                    height: 44,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return result ?? false;
}

void showToast(
  BuildContext context,
  String message, {
  IconData icon = Icons.check_circle_outline_rounded,
  Color? color,
}) {
  final c = context.hana;
  final mobile = MediaQuery.sizeOf(context).width < 840;
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.surfaceHi,
      elevation: 0,
      margin: EdgeInsets.fromLTRB(16, 0, 16, mobile ? 104 : 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.borderStrong),
      ),
      content: Row(
        children: [
          Icon(icon, size: 18, color: color ?? c.mint),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 12.5, color: c.text, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
      duration: const Duration(seconds: 3),
    ),
  );
}

// -----------------------------------------------------------------------------
// Task editor
// -----------------------------------------------------------------------------

Future<void> showTaskEditor(
  BuildContext context, {
  StudyTask? task,
  DateTime? initialDate,
  TaskScope? initialScope,
}) async {
  await showAppSheet<void>(
    context,
    builder: (_) => _TaskEditor(
      task: task,
      initialDate: initialDate,
      initialScope: initialScope,
    ),
  );
}

class _TaskEditor extends StatefulWidget {
  final StudyTask? task;
  final DateTime? initialDate;
  final TaskScope? initialScope;

  const _TaskEditor({this.task, this.initialDate, this.initialScope});

  @override
  State<_TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<_TaskEditor> {
  late final TextEditingController _title;
  late final TextEditingController _subject;
  late final TextEditingController _note;
  late TaskScope _scope;
  late TaskPriority _priority;
  late TaskStatus _status;
  late DateTime _due;
  late int _estimate;
  String? _error;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _title = TextEditingController(text: task?.title ?? '');
    _subject = TextEditingController(text: task?.subject ?? '');
    _note = TextEditingController(text: task?.note ?? '');
    _scope = task?.scope ?? widget.initialScope ?? TaskScope.daily;
    _priority = task?.priority ?? TaskPriority.medium;
    _status = task?.status ?? TaskStatus.todo;
    _due = task?.due ?? widget.initialDate ?? dateOnly(DateTime.now());
    _estimate = task?.estimateMinutes ?? 30;
  }

  @override
  void dispose() {
    _title.dispose();
    _subject.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: 'When is this target due?',
    );
    if (picked != null) setState(() => _due = dateOnly(picked));
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Give this target a name.');
      return;
    }
    final state = context.read<AppState>();
    final subject = _subject.text.trim().isEmpty ? 'General' : _subject.text.trim();
    final now = DateTime.now();
    if (widget.task == null) {
      state.addTask(StudyTask(
        id: 'task-${now.microsecondsSinceEpoch}',
        title: title,
        note: _note.text.trim(),
        scope: _scope,
        due: _due,
        subject: subject,
        priority: _priority,
        estimateMinutes: _estimate,
        status: _status,
        completedAt: _status == TaskStatus.done ? now : null,
      ));
    } else {
      final old = widget.task!;
      final completedAt = _status == TaskStatus.done
          ? (old.completedAt ?? now)
          : null;
      state.updateTask(old.copyWith(
        title: title,
        note: _note.text.trim(),
        scope: _scope,
        due: _due,
        subject: subject,
        priority: _priority,
        estimateMinutes: _estimate,
        status: _status,
        completedAt: completedAt,
        clearCompletedAt: completedAt == null,
      ));
    }
    showToast(context, widget.task == null ? 'Target added' : 'Target updated');
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final task = widget.task;
    if (task == null) return;
    final ok = await showConfirm(
      context,
      title: 'Delete this target?',
      message: '"${task.title}" will be removed. Logged study sessions stay intact.',
    );
    if (!ok || !mounted) return;
    context.read<AppState>().deleteTask(task.id);
    showToast(context, 'Target deleted', icon: Icons.delete_outline_rounded, color: context.hana.rose);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final editing = widget.task != null;
    return AppSheetFrame(
      title: editing ? 'Edit target' : 'New target',
      subtitle: editing ? 'Keep the plan honest and moving.' : 'A small, specific commitment beats a vague intention.',
      icon: editing ? Icons.edit_rounded : Icons.add_task_rounded,
      footer: Row(
        children: [
          if (editing)
            IconAction(
              icon: Icons.delete_outline_rounded,
              tooltip: 'Delete target',
              onPressed: _delete,
              color: c.rose,
            ),
          const Spacer(),
          GhostButton(
            label: 'Cancel',
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 10),
          GradientButton(
            label: editing ? 'Save changes' : 'Add target',
            icon: Icons.check_rounded,
            onPressed: _save,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _title,
            autofocus: !editing,
            textInputAction: TextInputAction.next,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            decoration: hanaInput(
              context,
              hint: 'e.g. Finish calculus problem set',
              label: 'Target',
              icon: Icons.flag_outlined,
            ).copyWith(errorText: _error),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: 18),
          _FieldLabel('Hana Kiyotaka Study OS'),
          const SizedBox(height: 8),
          SegmentedTabs<TaskScope>(
            expand: true,
            value: _scope,
            items: const [
              SegmentItem(value: TaskScope.daily, label: 'Daily'),
              SegmentItem(value: TaskScope.weekly, label: 'Weekly'),
              SegmentItem(value: TaskScope.monthly, label: 'Monthly'),
            ],
            onChanged: (v) => setState(() => _scope = v),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel('Due date'),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        decoration: BoxDecoration(
                          color: c.surfaceAlt.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.border),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today_rounded, size: 16, color: c.accent),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                mediumDate(_due),
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
                              ),
                            ),
                            Icon(Icons.expand_more_rounded, size: 17, color: c.muted),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel('Estimate'),
                    const SizedBox(height: 8),
                    PopupMenuButton<int>(
                      onSelected: (v) => setState(() => _estimate = v),
                      color: c.surfaceHi,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      itemBuilder: (ctx) => [15, 25, 30, 45, 60, 90, 120]
                          .map((m) => PopupMenuItem(
                                value: m,
                                child: Text('$m minutes', style: const TextStyle(fontSize: 12.5)),
                              ))
                          .toList(),
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        decoration: BoxDecoration(
                          color: c.surfaceAlt.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.border),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.schedule_rounded, size: 16, color: c.accent),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                '$_estimate min',
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
                              ),
                            ),
                            Icon(Icons.expand_more_rounded, size: 17, color: c.muted),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _FieldLabel('Subject'),
          const SizedBox(height: 8),
          TextField(
            controller: _subject,
            style: const TextStyle(fontSize: 13),
            decoration: hanaInput(
              context,
              hint: 'Type a subject, e.g. Mathematics',
              icon: Icons.menu_book_rounded,
            ),
          ),
          const SizedBox(height: 9),
          Text('Your subjects', style: TextStyle(fontSize: 11, color: c.muted)),
          const SizedBox(height: 7),
          SubjectChipPicker(
            value: _subject.text.trim(),
            subjects: context.read<AppState>().subjects,
            onChanged: (s) {
              _subject.text = s;
              setState(() {});
            },
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel('Priority'),
                    const SizedBox(height: 8),
                    SegmentedTabs<TaskPriority>(
                      expand: true,
                      dense: true,
                      value: _priority,
                      items: const [
                        SegmentItem(value: TaskPriority.low, label: 'Low'),
                        SegmentItem(value: TaskPriority.medium, label: 'Medium'),
                        SegmentItem(value: TaskPriority.high, label: 'High'),
                      ],
                      onChanged: (v) => setState(() => _priority = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel('Status'),
                    const SizedBox(height: 8),
                    SegmentedTabs<TaskStatus>(
                      expand: true,
                      dense: true,
                      value: _status,
                      items: const [
                        SegmentItem(value: TaskStatus.todo, label: 'To do'),
                        SegmentItem(value: TaskStatus.doing, label: 'Doing'),
                        SegmentItem(value: TaskStatus.done, label: 'Done'),
                      ],
                      onChanged: (v) => setState(() => _status = v),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _FieldLabel('Notes'),
          const SizedBox(height: 8),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 4,
            style: const TextStyle(fontSize: 13),
            decoration: hanaInput(
              context,
              hint: 'Optional context, resources or a definition of done…',
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.3,
        color: context.hana.muted,
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Session logger
// -----------------------------------------------------------------------------

Future<void> showSessionLogger(BuildContext context, {DateTime? initialDate}) async {
  await showAppSheet<void>(
    context,
    builder: (_) => _SessionLogger(initialDate: initialDate),
  );
}

class _SessionLogger extends StatefulWidget {
  final DateTime? initialDate;
  const _SessionLogger({this.initialDate});

  @override
  State<_SessionLogger> createState() => _SessionLoggerState();
}

class _SessionLoggerState extends State<_SessionLogger> {
  late final TextEditingController _topic;
  late final TextEditingController _subject;
  late DateTime _date;
  int _minutes = 45;

  @override
  void initState() {
    super.initState();
    _topic = TextEditingController();
    _subject = TextEditingController();
    _date = widget.initialDate ?? dateOnly(DateTime.now());
  }

  @override
  void dispose() {
    _topic.dispose();
    _subject.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) setState(() => _date = dateOnly(picked));
  }

  void _save() {
    final state = context.read<AppState>();
    state.logManualSession(
      topic: _topic.text,
      subject: _subject.text.trim().isEmpty ? 'General' : _subject.text.trim(),
      minutes: _minutes,
      date: _date,
    );
    showToast(context, '${_minutes}m study session logged');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return AppSheetFrame(
      title: 'Log a session',
      subtitle: 'Studied away from the timer? Add it to the record.',
      icon: Icons.history_edu_rounded,
      footer: Row(
        children: [
          const Spacer(),
          GhostButton(label: 'Cancel', onPressed: () => Navigator.pop(context)),
          const SizedBox(width: 10),
          GradientButton(
            label: 'Log session',
            icon: Icons.add_rounded,
            onPressed: _save,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _topic,
            autofocus: true,
            style: const TextStyle(fontSize: 14),
            decoration: hanaInput(
              context,
              label: 'What did you study?',
              hint: 'e.g. Integration by parts practice',
              icon: Icons.edit_note_rounded,
            ),
          ),
          const SizedBox(height: 18),
          _FieldLabel('Subject'),
          const SizedBox(height: 8),
          TextField(
            controller: _subject,
            style: const TextStyle(fontSize: 13),
            decoration: hanaInput(
              context,
              hint: 'Type a subject, e.g. Biology',
              icon: Icons.menu_book_rounded,
            ),
          ),
          const SizedBox(height: 9),
          SubjectChipPicker(
            value: _subject.text.trim(),
            subjects: context.read<AppState>().subjects,
            onChanged: (s) {
              _subject.text = s;
              setState(() {});
            },
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel('Date'),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        decoration: BoxDecoration(
                          color: c.surfaceAlt.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.border),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today_rounded, size: 16, color: c.accent),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                mediumDate(_date),
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel('Duration'),
                    const SizedBox(height: 8),
                    Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: c.surfaceAlt.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: c.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconAction(
                            icon: Icons.remove_rounded,
                            tooltip: 'Less time',
                            size: 30,
                            onPressed: _minutes > 5
                                ? () => setState(() => _minutes -= 5)
                                : null,
                          ),
                          Text(
                            '$_minutes min',
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                          IconAction(
                            icon: Icons.add_rounded,
                            tooltip: 'More time',
                            size: 30,
                            onPressed: _minutes < 600
                                ? () => setState(() => _minutes += 5)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [15, 25, 30, 45, 60, 90, 120]
                .map((m) => TagChip(
                      label: '${m}m',
                      selected: _minutes == m,
                      color: _minutes == m ? c.accent : c.muted,
                      onTap: () => setState(() => _minutes = m),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Task actions
// -----------------------------------------------------------------------------

Future<void> showTaskActions(BuildContext context, StudyTask task) async {
  final action = await showAppSheet<String>(
    context,
    builder: (ctx) {
      final c = ctx.hana;
      return AppSheetFrame(
        title: task.title,
        subtitle: '${task.subject} · ${task.scope.label}',
        icon: Icons.flag_outlined,
        child: Column(
          children: [
            _ActionTile(
              icon: Icons.edit_rounded,
              label: 'Edit target',
              onTap: () => Navigator.pop(ctx, 'edit'),
            ),
            _ActionTile(
              icon: Icons.radio_button_unchecked_rounded,
              label: 'Move to To do',
              selected: task.status == TaskStatus.todo,
              onTap: () => Navigator.pop(ctx, 'todo'),
            ),
            _ActionTile(
              icon: Icons.timelapse_rounded,
              label: 'Move to In progress',
              selected: task.status == TaskStatus.doing,
              onTap: () => Navigator.pop(ctx, 'doing'),
            ),
            _ActionTile(
              icon: Icons.check_circle_outline_rounded,
              label: 'Mark as Done',
              selected: task.status == TaskStatus.done,
              onTap: () => Navigator.pop(ctx, 'done'),
            ),
            const SizedBox(height: 4),
            DividerLine(),
            const SizedBox(height: 4),
            _ActionTile(
              icon: Icons.delete_outline_rounded,
              label: 'Delete target',
              danger: true,
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: Text(
                'Tip: drag a card between columns to update its status.',
                style: TextStyle(fontSize: 10.5, color: c.faint),
              ),
            ),
          ],
        ),
      );
    },
  );
  if (!context.mounted || action == null) return;
  final state = context.read<AppState>();
  switch (action) {
    case 'edit':
      await showTaskEditor(context, task: task);
      break;
    case 'todo':
      state.setTaskStatus(task.id, TaskStatus.todo);
      break;
    case 'doing':
      state.setTaskStatus(task.id, TaskStatus.doing);
      break;
    case 'done':
      state.setTaskStatus(task.id, TaskStatus.done);
      break;
    case 'delete':
      final ok = await showConfirm(
        context,
        title: 'Delete this target?',
        message: '"${task.title}" will be removed. Logged sessions stay intact.',
      );
      if (ok && context.mounted) {
        state.deleteTask(task.id);
        showToast(context, 'Target deleted', icon: Icons.delete_outline_rounded, color: context.hana.rose);
      }
      break;
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
  final bool selected;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final color = danger ? c.rose : (selected ? c.accent : c.text);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: selected ? c.accent.withValues(alpha: 0.08) : c.surfaceAlt.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? c.accent.withValues(alpha: 0.22) : c.border),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: color),
                ),
              ),
              if (selected)
                Icon(Icons.check_rounded, size: 16, color: c.accent),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Timer defaults
// -----------------------------------------------------------------------------

Future<void> showTimerDefaults(BuildContext context) async {
  await showAppSheet<void>(
    context,
    builder: (_) => const _TimerDefaultsSheet(),
  );
}

class _TimerDefaultsSheet extends StatefulWidget {
  const _TimerDefaultsSheet();

  @override
  State<_TimerDefaultsSheet> createState() => _TimerDefaultsSheetState();
}

class _TimerDefaultsSheetState extends State<_TimerDefaultsSheet> {
  late int _focus;
  late int _short;
  late int _long;
  late int _rounds;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>().settings;
    _focus = s.focusMinutes;
    _short = s.shortBreakMinutes;
    _long = s.longBreakMinutes;
    _rounds = s.roundsBeforeLong;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return AppSheetFrame(
      title: 'Custom timer',
      subtitle: 'Shape a rhythm that fits the way you work.',
      icon: Icons.tune_rounded,
      footer: Row(
        children: [
          const Spacer(),
          GhostButton(label: 'Cancel', onPressed: () => Navigator.pop(context)),
          const SizedBox(width: 10),
          GradientButton(
            label: 'Save timer',
            icon: Icons.check_rounded,
            onPressed: () {
              context.read<AppState>().setTimerDefaults(
                    focus: _focus,
                    short: _short,
                    long: _long,
                    rounds: _rounds,
                  );
              Navigator.pop(context);
              showToast(context, 'Timer defaults updated');
            },
          ),
        ],
      ),
      child: Column(
        children: [
          _StepperRow(
            label: 'Focus length',
            value: '$_focus min',
            onMinus: _focus > 5 ? () => setState(() => _focus -= 5) : null,
            onPlus: _focus < 180 ? () => setState(() => _focus += 5) : null,
          ),
          const SizedBox(height: 10),
          _StepperRow(
            label: 'Short break',
            value: '$_short min',
            onMinus: _short > 1 ? () => setState(() => _short -= 1) : null,
            onPlus: _short < 60 ? () => setState(() => _short += 1) : null,
          ),
          const SizedBox(height: 10),
          _StepperRow(
            label: 'Long break',
            value: '$_long min',
            onMinus: _long > 5 ? () => setState(() => _long -= 5) : null,
            onPlus: _long < 120 ? () => setState(() => _long += 5) : null,
          ),
          const SizedBox(height: 10),
          _StepperRow(
            label: 'Rounds before long break',
            value: '$_rounds',
            onMinus: _rounds > 2 ? () => setState(() => _rounds -= 1) : null,
            onPlus: _rounds < 8 ? () => setState(() => _rounds += 1) : null,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.accent.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.accent.withValues(alpha: 0.14)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline_rounded, size: 17, color: c.accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'A ${_focus}m focus block followed by a ${_short}m reset. Every $_rounds rounds, take $_long min to fully recharge.',
                    style: TextStyle(fontSize: 11.5, height: 1.5, color: c.muted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  const _StepperRow({
    required this.label,
    required this.value,
    this.onMinus,
    this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.surfaceAlt.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
          ),
          IconAction(
            icon: Icons.remove_rounded,
            tooltip: 'Decrease',
            size: 32,
            onPressed: onMinus,
          ),
          SizedBox(
            width: 66,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'InterDisplay',
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconAction(
            icon: Icons.add_rounded,
            tooltip: 'Increase',
            size: 32,
            onPressed: onPlus,
          ),
        ],
      ),
    );
  }
}
