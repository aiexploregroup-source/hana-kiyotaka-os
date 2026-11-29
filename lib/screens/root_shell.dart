import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/hana_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';
import 'calendar_screen.dart';
import 'focus_screen.dart';
import 'insights_screen.dart';
import 'settings_screen.dart';
import 'tasks_screen.dart';
import 'today_screen.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  final PageController _controller = PageController();
  int _tab = 0;
  late AppState _state;
  int _seenCompletion = 0;

  static const _destinations = [
    _Destination('Today', Icons.wb_sunny_outlined, Icons.wb_sunny_rounded),
    _Destination('Targets', Icons.checklist_rounded, Icons.checklist_rtl_rounded),
    _Destination('Calendar', Icons.calendar_month_outlined, Icons.calendar_month_rounded),
    _Destination('Focus', Icons.timer_outlined, Icons.timer_rounded),
    _Destination('Insights', Icons.insights_outlined, Icons.insights_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _state = context.read<AppState>();
    _seenCompletion = _state.completionTick;
    _state.addListener(_onStateChanged);
    HardwareKeyboard.instance.addHandler(_handleKey);
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChanged);
    HardwareKeyboard.instance.removeHandler(_handleKey);
    _controller.dispose();
    super.dispose();
  }

  bool _handleKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final keyboard = HardwareKeyboard.instance;
    if (!keyboard.isControlPressed) return false;
    final index = switch (event.logicalKey) {
      LogicalKeyboardKey.digit1 => 0,
      LogicalKeyboardKey.digit2 => 1,
      LogicalKeyboardKey.digit3 => 2,
      LogicalKeyboardKey.digit4 => 3,
      LogicalKeyboardKey.digit5 => 4,
      _ => -1,
    };
    if (index == -1) return false;
    _go(index);
    return true;
  }

  void _onStateChanged() {
    if (!mounted) return;
    if (_state.completionTick != _seenCompletion) {
      _seenCompletion = _state.completionTick;
      WidgetsBinding.instance.addPostFrameCallback((_) => _showCompletion());
    }
  }

  void _showCompletion() {
    if (!mounted) return;
    final c = context.hana;
    final s = _state;
    final messenger = ScaffoldMessenger.of(context);
    final mobile = MediaQuery.sizeOf(context).width < 840;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.surfaceHi,
        elevation: 0,
        margin: EdgeInsets.fromLTRB(16, 0, 16, mobile ? 100 : 24),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.borderStrong),
        ),
        duration: const Duration(seconds: 5),
        content: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: (s.completionIsFocus ? c.mint : c.accent).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                s.completionIsFocus ? Icons.check_rounded : Icons.local_cafe_rounded,
                size: 19,
                color: s.completionIsFocus ? c.mint : c.accent,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s.completionTitle,
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.text),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s.completionSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.5, color: c.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        action: SnackBarAction(
          label: s.completionIsFocus ? 'Log' : 'Focus',
          textColor: c.accent,
          onPressed: () => _go(3),
        ),
      ),
    );
  }

  void _go(int index) {
    if (index == _tab) return;
    setState(() => _tab = index);
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(0);
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            const Positioned.fill(child: AppBackground()),
            SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final mobile = constraints.maxWidth < 840;
                  return Column(
                    children: [
                      if (!mobile)
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1280),
                            child: _DesktopNav(
                              tab: _tab,
                              onSelect: _go,
                              streak: state.streak,
                              name: state.settings.name,
                            ),
                          ),
                        )
                      else
                        _MobileHeader(
                          streak: state.streak,
                          name: state.settings.name,
                        ),
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: mobile ? double.infinity : 1280),
                            child: Padding(
                              padding: EdgeInsets.only(bottom: mobile ? 88 : 0),
                              child: PageView(
                                controller: _controller,
                                physics: const NeverScrollableScrollPhysics(),
                                onPageChanged: (i) => setState(() => _tab = i),
                                children: [
                                  TodayScreen(onNavigate: _go),
                                  TasksScreen(onNavigate: _go),
                                  CalendarScreen(onNavigate: _go),
                                  FocusScreen(onNavigate: _go),
                                  InsightsScreen(onNavigate: _go),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            if (MediaQuery.sizeOf(context).width < 840)
              _MobileBottomNav(tab: _tab, onSelect: _go),
          ],
        ),
      ),
    );
  }
}

class _Destination {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  const _Destination(this.label, this.icon, this.activeIcon);
}

class _DesktopNav extends StatelessWidget {
  final int tab;
  final ValueChanged<int> onSelect;
  final int streak;
  final String name;

  const _DesktopNav({
    required this.tab,
    required this.onSelect,
    required this.streak,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 1080;
        return Container(
          margin: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            gradient: c.isDark
                ? LinearGradient(colors: [
                    c.surface.withValues(alpha: 0.88),
                    c.bg2.withValues(alpha: 0.78),
                  ])
                : LinearGradient(colors: [Colors.white.withValues(alpha: 0.92), Colors.white.withValues(alpha: 0.78)]),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: c.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: c.isDark ? 0.18 : 0.05),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LogoBadge(size: 38),
                  const SizedBox(width: 11),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Hana Kiyotaka',
                        style: TextStyle(
                          fontFamily: 'InterDisplay',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.7,
                          color: c.text,
                        ),
                      ),
                      if (!compact)
                        Text(
                          'STUDY OS · DISCIPLINE IN MOTION',
                          style: TextStyle(
                            fontSize: 9.5,
                            letterSpacing: 0.4,
                            color: c.faint,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: c.surface.withValues(alpha: c.isDark ? 0.36 : 0.55),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: c.border.withValues(alpha: 0.7)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < _RootShellState._destinations.length; i++)
                      _DesktopNavItem(
                        destination: _RootShellState._destinations[i],
                        selected: tab == i,
                        compact: compact,
                        onTap: () => onSelect(i),
                      ),
                  ],
                ),
              ),
              const Spacer(),
              _StreakChip(streak: streak),
              const SizedBox(width: 8),
              const _MiniTimerChip(compact: true),
              const SizedBox(width: 4),
              IconAction(
                icon: Icons.add_rounded,
                tooltip: 'New target',
                filled: true,
                onPressed: () => showTaskEditor(context),
              ),
              const SizedBox(width: 2),
              _SettingsAvatar(name: name),
            ],
          ),
        );
      },
    );
  }
}

class _DesktopNavItem extends StatefulWidget {
  final _Destination destination;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  const _DesktopNavItem({
    required this.destination,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  @override
  State<_DesktopNavItem> createState() => _DesktopNavItemState();
}

class _DesktopNavItemState extends State<_DesktopNavItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final selected = widget.selected;
    final item = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.symmetric(horizontal: widget.compact ? 11 : 14, vertical: 9),
      decoration: BoxDecoration(
        color: selected
            ? c.accent.withValues(alpha: 0.14)
            : (_hover ? c.surfaceAlt.withValues(alpha: 0.6) : Colors.transparent),
        borderRadius: BorderRadius.circular(11),
        border: selected ? Border.all(color: c.accent.withValues(alpha: 0.22)) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            selected ? widget.destination.activeIcon : widget.destination.icon,
            size: 17,
            color: selected ? c.accent : c.muted,
          ),
          if (!widget.compact) ...[
            const SizedBox(width: 7),
            Text(
              widget.destination.label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? c.text : c.muted,
              ),
            ),
          ],
        ],
      ),
    );
    return Tooltip(
      message: widget.compact ? widget.destination.label : '',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(11),
            child: item,
          ),
        ),
      ),
    );
  }
}

class _MobileHeader extends StatelessWidget {
  final int streak;
  final String name;

  const _MobileHeader({required this.streak, required this.name});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 4),
      child: Row(
        children: [
          const LogoBadge(size: 36),
          const SizedBox(width: 10),
          Text(
            'Hana Kiyotaka',
            style: TextStyle(
              fontFamily: 'InterDisplay',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
              color: c.text,
            ),
          ),
          const Spacer(),
          _StreakChip(streak: streak),
          const _MiniTimerChip(compact: true),
          _SettingsAvatar(name: name),
        ],
      ),
    );
  }
}

class _StreakChip extends StatelessWidget {
  final int streak;
  const _StreakChip({required this.streak});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Tooltip(
      message: streak == 0 ? 'Log a session to start your streak' : '$streak-day study streak',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: c.amber.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: c.amber.withValues(alpha: 0.20)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_fire_department_rounded, size: 15, color: c.amber),
            const SizedBox(width: 4),
            Text(
              '$streak',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: c.amber,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniTimerChip extends StatelessWidget {
  final bool compact;
  const _MiniTimerChip({this.compact = false});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final state = context.watch<AppState>();
    if (!state.timerRunning) return const SizedBox.shrink();
    return ValueListenableBuilder<int>(
      valueListenable: state.timerTick,
      builder: (context, _, __) {
        return Padding(
          padding: const EdgeInsets.only(left: 6),
          child: Tooltip(
            message: 'Open focus timer',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  // The shell is above the PageView; jump via the root context.
                  final shell = context.findAncestorStateOfType<_RootShellState>();
                  shell?._go(3);
                },
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                  decoration: BoxDecoration(
                    color: c.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: c.accent.withValues(alpha: 0.20)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timer_rounded, size: 14, color: c.accent),
                      const SizedBox(width: 5),
                      Text(
                        formatClock(state.timerRemainingSeconds),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: c.accent,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SettingsAvatar extends StatelessWidget {
  final String name;
  const _SettingsAvatar({required this.name});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final initial = name.trim().isEmpty ? 'C' : name.trim().characters.first.toUpperCase();
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Tooltip(
        message: 'Settings',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: c.accentGradient,
                boxShadow: [
                  BoxShadow(
                    color: c.accent.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileBottomNav extends StatelessWidget {
  final int tab;
  final ValueChanged<int> onSelect;

  const _MobileBottomNav({required this.tab, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Positioned(
      left: 12,
      right: 12,
      bottom: bottom > 0 ? bottom + 6 : 10,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: c.navBackground,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: c.borderStrong),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: c.isDark ? 0.35 : 0.10),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Row(
              children: [
                for (var i = 0; i < _RootShellState._destinations.length; i++)
                  Expanded(
                    child: _MobileNavItem(
                      destination: _RootShellState._destinations[i],
                      selected: tab == i,
                      isFocus: i == 3,
                      onTap: () => onSelect(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileNavItem extends StatelessWidget {
  final _Destination destination;
  final bool selected;
  final bool isFocus;
  final VoidCallback onTap;

  const _MobileNavItem({
    required this.destination,
    required this.selected,
    required this.isFocus,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final iconColor = selected ? c.accent : c.muted;
    Widget icon;
    if (isFocus) {
      icon = Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          gradient: selected ? c.accentGradient : null,
          color: selected ? null : c.surfaceAlt,
          shape: BoxShape.circle,
          border: Border.all(color: selected ? Colors.transparent : c.border),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: c.accent.withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Icon(
          destination.activeIcon,
          size: 19,
          color: selected ? Colors.white : c.muted,
        ),
      );
    } else {
      icon = Icon(selected ? destination.activeIcon : destination.icon, size: 21, color: iconColor);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: selected && !isFocus ? c.accent.withValues(alpha: 0.09) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              SizedBox(height: isFocus ? 2 : 3),
              Text(
                destination.label == 'Insights' ? 'Stats' : destination.label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 8.8,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? c.accent : c.faint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
