import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/hana_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';
import 'sessions_screen.dart';

/// Pomodoro room: custom blocks, breaks, cycle tracking and a session log.
class FocusScreen extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const FocusScreen({super.key, required this.onNavigate});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  final _topicController = TextEditingController();
  final _customController = TextEditingController();
  final _topicFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _topicController.text = state.timerTopic;
    _customController.text = '${state.timerTotalSeconds ~/ 60}';
  }

  @override
  void dispose() {
    _topicController.dispose();
    _customController.dispose();
    _topicFocus.dispose();
    super.dispose();
  }

  void _syncTopic(AppState state) {
    if (!_topicFocus.hasFocus && _topicController.text != state.timerTopic) {
      _topicController.text = state.timerTopic;
    }
  }

  void _applyCustom(AppState state) {
    final minutes = int.tryParse(_customController.text.trim());
    if (minutes == null || minutes < 1) {
      showToast(context, 'Enter a duration between 1 and 240 minutes',
          icon: Icons.error_outline_rounded, color: context.hana.rose);
      return;
    }
    final clamped = minutes.clamp(1, 240);
    state.setCustomTimerMinutes(clamped);
    _customController.text = '$clamped';
    FocusScope.of(context).unfocus();
    showToast(context, 'Timer set to $clamped minutes');
  }

  void _stepCustom(int delta) {
    final current = int.tryParse(_customController.text.trim()) ?? 25;
    final next = (current + delta).clamp(1, 240);
    _customController.text = '$next';
  }

  Future<void> _deleteSession(StudySession session) async {
    final state = context.read<AppState>();
    final rose = context.hana.rose;
    final ok = await showConfirm(
      context,
      title: 'Remove this session?',
      message: '${session.topic} · ${formatMinutes(session.minutes)}. Your daily totals will update.',
    );
    if (!ok || !mounted) return;
    state.deleteSession(session.id);
    showToast(context, 'Session removed',
        icon: Icons.delete_outline_rounded, color: rose);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = context.hana;
    final mobile = MediaQuery.sizeOf(context).width < 900;
    _syncTopic(state);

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
                eyebrow: 'Focus room',
                title: 'Enter deep work',
                subtitle: 'One block at a time. Every finished block becomes a logged session.',
                actions: IconAction(
                  icon: Icons.history_edu_rounded,
                  tooltip: 'Study log',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SessionsScreen()),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (mobile) ...[
                _TimerPanel(state: state, c: c),
                const SizedBox(height: 14),
                _SetupPanel(
                  state: state,
                  c: c,
                  controller: _topicController,
                  focusNode: _topicFocus,
                  customController: _customController,
                  onApplyCustom: () => _applyCustom(state),
                  onStepCustom: _stepCustom,
                  onLog: () => showSessionLogger(context),
                ),
                const SizedBox(height: 14),
                _SessionLog(state: state, c: c, onDelete: _deleteSession),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: _TimerPanel(state: state, c: c)),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _SetupPanel(
                            state: state,
                            c: c,
                            controller: _topicController,
                            focusNode: _topicFocus,
                            customController: _customController,
                            onApplyCustom: () => _applyCustom(state),
                            onStepCustom: _stepCustom,
                            onLog: () => showSessionLogger(context),
                          ),
                          const SizedBox(height: 14),
                          _SessionLog(state: state, c: c, onDelete: _deleteSession),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimerPanel extends StatelessWidget {
  final AppState state;
  final HanaColors c;

  const _TimerPanel({required this.state, required this.c});

  @override
  Widget build(BuildContext context) {
    final focus = state.timerMode == TimerMode.focus;
    final color = switch (state.timerMode) {
      TimerMode.focus => c.accent,
      TimerMode.shortBreak => c.mint,
      TimerMode.longBreak => c.blue,
    };
    final label = switch (state.timerMode) {
      TimerMode.focus => 'FOCUS BLOCK',
      TimerMode.shortBreak => 'SHORT BREAK',
      TimerMode.longBreak => 'LONG BREAK',
    };

    return GlassCard(
      padding: const EdgeInsets.all(24),
      radius: 28,
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  focus ? Icons.psychology_alt_rounded : Icons.coffee_rounded,
                  size: 18,
                  color: color,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.7,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    state.timerRunning ? 'In session · stay with it' : 'Ready when you are',
                    style: TextStyle(fontSize: 11.5, color: c.muted),
                  ),
                ],
              ),
              const Spacer(),
              _RoundDots(state: state, c: c),
            ],
          ),
          const SizedBox(height: 20),
          SegmentedTabs<TimerMode>(
            items: [
              SegmentItem(value: TimerMode.focus, label: 'Focus', icon: Icons.center_focus_strong_rounded),
              SegmentItem(value: TimerMode.shortBreak, label: 'Break', icon: Icons.coffee_rounded),
              SegmentItem(value: TimerMode.longBreak, label: 'Long', icon: Icons.weekend_rounded),
            ],
            value: state.timerMode,
            onChanged: state.setTimerMode,
            expand: true,
            dense: true,
          ),
          const SizedBox(height: 26),
          ValueListenableBuilder<int>(
            valueListenable: state.timerTick,
            builder: (context, _, __) {
              final progress = state.timerProgress;
              return Column(
                children: [
                  RadialRing(
                    value: progress,
                    size: 244,
                    strokeWidth: 13,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [color, c.accent2],
                    ),
                    glow: state.timerRunning,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatClock(state.timerRemainingSeconds),
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                fontSize: 44,
                                fontFamily: 'InterDisplay',
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [FontFeature.tabularFigures()],
                                letterSpacing: -1.5,
                              ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          state.timerRunning ? 'FOCUS' : (progress > 0 ? 'PAUSED' : 'READY'),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.4,
                            color: c.muted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: c.surfaceAlt.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            '${state.timerTotalSeconds ~/ 60} min block',
                            style: TextStyle(fontSize: 10.5, color: c.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              Expanded(
                child: GradientButton(
                  label: state.timerRunning
                      ? 'Pause'
                      : (state.timerRemainingSeconds < state.timerTotalSeconds && state.timerRemainingSeconds > 0
                          ? 'Resume'
                          : 'Start timer'),
                  icon: state.timerRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  expand: true,
                  onPressed: state.toggleTimer,
                ),
              ),
              const SizedBox(width: 8),
              IconAction(
                icon: Icons.restart_alt_rounded,
                tooltip: 'Reset timer',
                onPressed: state.resetTimer,
              ),
              const SizedBox(width: 6),
              IconAction(
                icon: Icons.skip_next_rounded,
                tooltip: 'Skip to next',
                onPressed: state.skipTimer,
              ),
            ],
          ),
          const SizedBox(height: 18),
          DividerLine(height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.local_fire_department_rounded, size: 15, color: c.amber),
              const SizedBox(width: 7),
              Text(
                '${state.todaySessions.length} sessions today',
                style: TextStyle(fontSize: 12, color: c.muted),
              ),
              const Spacer(),
              Text(
                formatMinutes(state.todayMinutes, compact: true),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoundDots extends StatelessWidget {
  final AppState state;
  final HanaColors c;

  const _RoundDots({required this.state, required this.c});

  @override
  Widget build(BuildContext context) {
    final rounds = state.settings.roundsBeforeLong;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(rounds, (i) {
        final done = i + 1 < state.cycleRound;
        final current = i + 1 == state.cycleRound;
        return Container(
          width: current ? 18 : 7,
          height: 7,
          margin: const EdgeInsets.only(left: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: done
                ? c.accent.withValues(alpha: 0.75)
                : (current ? c.accent : c.borderStrong),
          ),
        );
      }),
    );
  }
}

class _SetupPanel extends StatelessWidget {
  final AppState state;
  final HanaColors c;
  final TextEditingController controller;
  final FocusNode focusNode;
  final TextEditingController customController;
  final VoidCallback onApplyCustom;
  final void Function(int delta) onStepCustom;
  final VoidCallback onLog;

  const _SetupPanel({
    required this.state,
    required this.c,
    required this.controller,
    required this.focusNode,
    required this.customController,
    required this.onApplyCustom,
    required this.onStepCustom,
    required this.onLog,
  });

  @override
  Widget build(BuildContext context) {
    final incomplete = state.tasks.where((t) => !t.isDone).toList();
    final selectedId = state.timerTaskId;
    if (selectedId != null && !incomplete.any((t) => t.id == selectedId)) {
      final linked = state.timerTask;
      if (linked != null) incomplete.insert(0, linked);
    }

    return GlassCard(
      padding: const EdgeInsets.all(22),
      radius: 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Session details',
            subtitle: 'Give this block a name and a reason.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: state.setTimerTopic,
            style: const TextStyle(fontSize: 13.5),
            textCapitalization: TextCapitalization.sentences,
            decoration: hanaInput(
              context,
              hint: 'e.g. Organic chemistry · reaction mechanisms',
              icon: Icons.edit_note_rounded,
            ),
          ),
          const SizedBox(height: 16),
          Text('Subject', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c.muted)),
          const SizedBox(height: 9),
          SubjectChipPicker(
            value: state.timerSubject,
            onChanged: state.setTimerSubject,
            subjects: state.subjects,
          ),
          const SizedBox(height: 18),
          Text('Linked target', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c.muted)),
          const SizedBox(height: 9),
          DropdownButtonFormField<String?>(
            value: selectedId,
            isExpanded: true,
            decoration: hanaInput(context, icon: Icons.checklist_rounded),
            items: [
              const DropdownMenuItem<String?>(value: null, child: Text('No linked target')),
              ...incomplete.map(
                (t) => DropdownMenuItem<String?>(
                  value: t.id,
                  child: Text(t.title, overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
            onChanged: (value) {
              if (value == null) {
                state.selectTimerTask(null);
              } else {
                state.selectTimerTask(
                  incomplete.firstWhere((t) => t.id == value),
                );
              }
            },
          ),
          const SizedBox(height: 20),
          DividerLine(height: 1),
          const SizedBox(height: 16),
          SectionHeader(title: 'Custom length', subtitle: 'Override the default block.'),
          const SizedBox(height: 12),
          Row(
            children: [
              _StepButton(icon: Icons.remove_rounded, onTap: () => onStepCustom(-5)),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: customController,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  decoration: hanaInput(context, hint: 'minutes'),
                ),
              ),
              const SizedBox(width: 8),
              _StepButton(icon: Icons.add_rounded, onTap: () => onStepCustom(5)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GhostButton(label: 'Apply timer', icon: Icons.check_rounded, onPressed: onApplyCustom),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [15, 25, 50, 90].map((minutes) {
              return TagChip(
                label: '${minutes}m',
                dense: true,
                selected: state.timerTotalSeconds == minutes * 60,
                color: c.accent,
                onTap: () {
                  state.setCustomTimerMinutes(minutes);
                  customController.text = '$minutes';
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          GhostButton(
            label: 'Log study time manually',
            icon: Icons.add_task_rounded,
            expand: true,
            onPressed: onLog,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 44,
          height: 46,
          decoration: BoxDecoration(
            color: c.surfaceAlt.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.border),
          ),
          child: Icon(icon, size: 18, color: c.accent),
        ),
      ),
    );
  }
}

class _SessionLog extends StatelessWidget {
  final AppState state;
  final HanaColors c;
  final Future<void> Function(StudySession session) onDelete;

  const _SessionLog({
    required this.state,
    required this.c,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final sessions = state.todaySessions.take(6).toList();
    return GlassCard(
      padding: const EdgeInsets.all(22),
      radius: 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Today’s sessions',
            subtitle: 'Logged automatically when a focus block ends.',
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: c.accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                '${state.todaySessions.length}',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c.accent),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (sessions.isEmpty)
            EmptyState(
              icon: Icons.timer_off_rounded,
              title: 'No sessions yet',
              message: 'Start a focus block above and it will be logged here automatically.',
            )
          else
            ...sessions.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: c.accent.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(Icons.check_rounded, size: 17, color: c.accent),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.topic,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.text),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${s.subject} · ${timeLabel(s.startedAt)}',
                            style: TextStyle(fontSize: 10.5, color: c.muted),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${s.minutes}m',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.accent),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, size: 16, color: c.faint),
                      tooltip: 'Remove session',
                      onPressed: () => onDelete(s),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

