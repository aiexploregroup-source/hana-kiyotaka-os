import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/hana_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';

class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key});

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  String _query = '';
  String _subject = 'All';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = context.hana;
    final all = state.sessions.toList()..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    final subjects = <String>{for (final s in all) s.subject}.toList()..sort();
    final filtered = all.where((s) {
      final matchesSubject = _subject == 'All' || s.subject == _subject;
      final matchesQuery = _query.trim().isEmpty ||
          s.topic.toLowerCase().contains(_query.trim().toLowerCase()) ||
          s.subject.toLowerCase().contains(_query.trim().toLowerCase());
      return matchesSubject && matchesQuery;
    }).toList();

    final groups = <String, List<StudySession>>{};
    for (final session in filtered) {
      groups.putIfAbsent(dateKey(session.startedAt), () => []).add(session);
    }
    final keys = groups.keys.toList()..sort((a, b) => b.compareTo(a));
    final totalMinutes = filtered.fold<int>(0, (s, e) => s + e.minutes);
    final mobile = MediaQuery.sizeOf(context).width < 840;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const Positioned.fill(child: AppBackground()),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(mobile ? 14 : 24, 10, mobile ? 14 : 24, 0),
                      child: Row(
                        children: [
                          IconAction(
                            icon: Icons.arrow_back_rounded,
                            tooltip: 'Back',
                            filled: true,
                            onPressed: () => Navigator.pop(context),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'STUDY LOG',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.5,
                                    color: c.accent,
                                  ),
                                ),
                                Text(
                                  'Every session counts',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 22),
                                ),
                              ],
                            ),
                          ),
                          GradientButton(
                            label: 'Log session',
                            icon: Icons.add_rounded,
                            height: 42,
                            onPressed: () => showSessionLogger(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(mobile ? 14 : 24, 0, mobile ? 14 : 24, 24),
                        children: [
                          _SummaryStrip(
                            sessions: filtered.length,
                            minutes: totalMinutes,
                            avg: filtered.isEmpty ? 0 : (totalMinutes / filtered.length).round(),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            onChanged: (v) => setState(() => _query = v),
                            style: const TextStyle(fontSize: 13),
                            decoration: hanaInput(
                              context,
                              hint: 'Search topics and subjects…',
                              icon: Icons.search_rounded,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: Row(
                              children: [
                                TagChip(
                                  label: 'All',
                                  selected: _subject == 'All',
                                  color: _subject == 'All' ? c.accent : c.muted,
                                  onTap: () => setState(() => _subject = 'All'),
                                ),
                                for (final subject in subjects) ...[
                                  const SizedBox(width: 6),
                                  TagChip(
                                    label: subject,
                                    selected: _subject == subject,
                                    color: _subject == subject ? c.accent : c.muted,
                                    onTap: () => setState(() => _subject = subject),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (keys.isEmpty)
                            GlassCard(
                              padding: const EdgeInsets.all(16),
                              child: EmptyState(
                                icon: Icons.history_edu_rounded,
                                title: _query.isEmpty && _subject == 'All'
                                    ? 'No sessions yet'
                                    : 'Nothing matches',
                                message: _query.isEmpty && _subject == 'All'
                                    ? 'Finish a focus block or log study time manually. Your record starts here.'
                                    : 'Try another search or subject filter.',
                                actionLabel: 'Log a session',
                                onAction: () => showSessionLogger(context),
                              ),
                            )
                          else
                            for (final key in keys) ...[
                              _SessionGroup(
                                sessions: groups[key]!,
                                onDelete: (session) => _delete(context, session),
                              ),
                              const SizedBox(height: 12),
                            ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, StudySession session) async {
    final ok = await showConfirm(
      context,
      title: 'Delete this session?',
      message: '"${session.topic}" · ${session.minutes} minutes. This will update your study totals.',
    );
    if (!ok || !context.mounted) return;
    context.read<AppState>().deleteSession(session.id);
    showToast(context, 'Session deleted', icon: Icons.delete_outline_rounded, color: context.hana.rose);
  }
}

class _SummaryStrip extends StatelessWidget {
  final int sessions;
  final int minutes;
  final int avg;

  const _SummaryStrip({
    required this.sessions,
    required this.minutes,
    required this.avg,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final items = [
      (Icons.timer_outlined, formatMinutes(minutes, compact: true), 'Total time', c.accent),
      (Icons.checklist_rounded, '$sessions', 'Sessions', c.mint),
      (Icons.stacked_line_chart_rounded, '${avg}m', 'Average', c.amber),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: c.surface.withValues(alpha: c.isDark ? 0.5 : 0.7),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: c.border),
              ),
              child: Row(
                children: [
                  Icon(items[i].$1, size: 16, color: items[i].$4),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i].$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'InterDisplay',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                        Text(items[i].$3, style: TextStyle(fontSize: 9, color: c.faint)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (i != items.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _SessionGroup extends StatelessWidget {
  final List<StudySession> sessions;
  final ValueChanged<StudySession> onDelete;

  const _SessionGroup({required this.sessions, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final day = sessions.first.startedAt;
    final minutes = sessions.fold<int>(0, (s, e) => s + e.minutes);
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                isSameDay(day, DateTime.now())
                    ? 'Today'
                    : isSameDay(day, DateTime.now().subtract(const Duration(days: 1)))
                        ? 'Yesterday'
                        : fullDate(day),
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 8),
              Text(
                shortDate(day),
                style: TextStyle(fontSize: 9.5, color: c.faint),
              ),
              const Spacer(),
              TagChip(
                label: formatMinutes(minutes, compact: true),
                dense: true,
                color: c.mint,
                icon: Icons.timer_outlined,
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final session in sessions)
            _SessionRow(session: session, onDelete: () => onDelete(session)),
        ],
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  final StudySession session;
  final VoidCallback onDelete;

  const _SessionRow({required this.session, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: c.surfaceAlt.withValues(alpha: 0.28),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: c.accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(Icons.menu_book_rounded, size: 15, color: c.accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.topic,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  '${timeLabel(session.startedAt)} · ${session.subject}',
                  style: TextStyle(fontSize: 9.5, color: c.faint),
                ),
              ],
            ),
          ),
          Text(
            '${session.minutes}m',
            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: c.muted),
          ),
          const SizedBox(width: 2),
          IconAction(
            icon: Icons.delete_outline_rounded,
            tooltip: 'Delete session',
            size: 28,
            color: c.faint,
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
