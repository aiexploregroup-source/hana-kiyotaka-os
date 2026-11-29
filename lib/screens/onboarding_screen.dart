import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/hana_theme.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';

/// First-run experience. Sets identity, daily goal and visual mood before the
/// user enters the Study OS.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameController = TextEditingController(text: 'Friend');
  double _goal = 4;
  String _accent = 'violet';
  bool _includeDemo = true;
  int _step = 0;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _finish() {
    final state = context.read<AppState>();
    state.completeOnboarding(
      name: _nameController.text,
      dailyGoalHours: _goal,
      accent: _accent,
      includeDemo: _includeDemo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final mobile = MediaQuery.sizeOf(context).width < 720;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const Positioned.fill(child: AppBackground()),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(mobile ? 18 : 32, 24, mobile ? 18 : 32, 28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 980),
                  child: mobile ? _mobile(c) : _desktop(c),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _desktop(HanaColors c) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 5, child: _hero(c, compact: false)),
          const SizedBox(width: 22),
          Expanded(flex: 6, child: _form(c)),
        ],
      ),
    );
  }

  Widget _mobile(HanaColors c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _hero(c, compact: true),
        const SizedBox(height: 18),
        _form(c),
      ],
    );
  }

  Widget _hero(HanaColors c, {required bool compact}) {
    return FadeIn(
      child: GlassCard(
        padding: const EdgeInsets.all(28),
        radius: 28,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            c.accent.withValues(alpha: 0.20),
            c.surface.withValues(alpha: 0.90),
            c.accent2.withValues(alpha: 0.10),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
          children: [
            const LogoBadge(size: 54),
            SizedBox(height: compact ? 20 : 44),
            Text(
              'Hana Kiyotaka',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontSize: compact ? 30 : 40,
                    fontFamily: 'InterDisplay',
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.6,
                  ),
            ),
            Text(
              'STUDY OS',
              style: TextStyle(
                fontSize: compact ? 13 : 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 5.2,
                color: c.accent,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Turn intention into output.',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontSize: compact ? 20 : 25,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              'Daily, weekly and monthly targets. A calendar that keeps the whole picture. Focus sessions that become real study hours. Insights that show what is actually working.',
              style: TextStyle(fontSize: 13, height: 1.65, color: c.muted),
            ),
            if (!compact) const Spacer(),
            SizedBox(height: compact ? 22 : 36),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FeatureChip(icon: Icons.checklist_rounded, label: 'Targets', color: c.accent),
                _FeatureChip(icon: Icons.calendar_month_rounded, label: 'Calendar', color: c.blue),
                _FeatureChip(icon: Icons.timer_rounded, label: 'Pomodoro', color: c.mint),
                _FeatureChip(icon: Icons.insights_rounded, label: 'Insights', color: c.amber),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _form(HanaColors c) {
    return FadeIn(
      delay: const Duration(milliseconds: 90),
      child: GlassCard(
        padding: const EdgeInsets.all(26),
        radius: 28,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  'MAKE IT YOURS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.8,
                    color: c.accent,
                  ),
                ),
                const Spacer(),
                Text('0${_step + 1} / 03', style: TextStyle(fontSize: 11, color: c.faint)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (_step + 1) / 3,
                minHeight: 4,
                backgroundColor: c.surfaceHi,
                valueColor: AlwaysStoppedAnimation<Color>(c.accent),
              ),
            ),
            const SizedBox(height: 26),
            if (_step == 0) ...[
              Text(
                'What should I call you?',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 6),
              Text('Used in your daily briefing.', style: TextStyle(fontSize: 12.5, color: c.muted)),
              const SizedBox(height: 18),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                style: const TextStyle(fontSize: 15),
                decoration: hanaInput(context, hint: 'Your name', icon: Icons.person_outline_rounded),
              ),
            ] else if (_step == 1) ...[
              Text(
                'Set your daily study goal',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 6),
              Text('You can change this any time.', style: TextStyle(fontSize: 12.5, color: c.muted)),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  '${_goal.toStringAsFixed(1)}h',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontSize: 46,
                        fontFamily: 'InterDisplay',
                        color: c.accent,
                      ),
                ),
              ),
              Slider(
                value: _goal,
                min: 0.5,
                max: 12,
                divisions: 23,
                onChanged: (v) => setState(() => _goal = v),
                activeColor: c.accent,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('30m', style: TextStyle(fontSize: 11, color: c.faint)),
                    Text('12h', style: TextStyle(fontSize: 11, color: c.faint)),
                  ],
                ),
              ),
            ] else ...[
              Text(
                'Choose your atmosphere',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 6),
              Text('A palette for your focus.', style: TextStyle(fontSize: 12.5, color: c.muted)),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: AccentOption.values.map((option) {
                  final colors = option.colors;
                  final selected = option.name == _accent;
                  return GestureDetector(
                    onTap: () => setState(() => _accent = option.name),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(13),
                        color: selected ? c.surfaceHi : c.surfaceAlt.withValues(alpha: 0.5),
                        border: Border.all(
                          color: selected ? c.accent : c.border,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(colors: [colors.primary, colors.secondary]),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Text(
                            option.label,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected ? c.text : c.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _includeDemo,
                onChanged: (v) => setState(() => _includeDemo = v),
                activeTrackColor: c.accent,
                title: Text('Start with sample data', style: TextStyle(fontSize: 13.5, color: c.text)),
                subtitle: Text(
                  'Explore charts and the calendar instantly. You can clear it later.',
                  style: TextStyle(fontSize: 11.5, color: c.muted),
                ),
              ),
            ],
            const SizedBox(height: 30),
            Row(
              children: [
                if (_step > 0)
                  Flexible(
                    child: GhostButton(
                      label: 'Back',
                      icon: Icons.arrow_back_rounded,
                      onPressed: () => setState(() => _step--),
                    ),
                  ),
                const Spacer(),
                Flexible(
                  child: GradientButton(
                    label: _step == 2 ? 'Enter Study OS' : 'Continue',
                    icon: _step == 2 ? Icons.arrow_forward_rounded : null,
                    onPressed: () {
                      if (_step < 2) {
                        setState(() => _step++);
                      } else {
                        _finish();
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _FeatureChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c.text)),
        ],
      ),
    );
  }
}
