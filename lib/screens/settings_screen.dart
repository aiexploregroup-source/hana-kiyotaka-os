import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/hana_theme.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';

/// Full-screen preferences. Reached from the header avatar on every platform.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameController = TextEditingController();
  final _subjectController = TextEditingController();
  final _importController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = context.read<AppState>().settings.name;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subjectController.dispose();
    _importController.dispose();
    super.dispose();
  }

  Future<void> _export(BuildContext context) async {
    final json = context.read<AppState>().exportJson();
    await Clipboard.setData(ClipboardData(text: json));
    if (context.mounted) {
      showToast(context, 'Data copied to clipboard', icon: Icons.copy_all_rounded);
    }
  }

  Future<void> _import(BuildContext context) async {
    _importController.clear();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final c = dialogContext.hana;
        return AlertDialog(
          backgroundColor: c.surfaceHi,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Import data', style: TextStyle(fontSize: 16, color: c.text)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Paste a Hana Kiyotaka Study OS export below.',
                style: TextStyle(fontSize: 12, color: c.muted),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _importController,
                maxLines: 6,
                style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                decoration: hanaInput(dialogContext, hint: 'Paste JSON here…'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Import'),
            ),
          ],
        );
      },
    );
    if (ok != true || !context.mounted) return;
    final error = context.read<AppState>().importJson(_importController.text);
    if (!context.mounted) return;
    if (error != null) {
      showToast(context, error, icon: Icons.error_outline_rounded, color: context.hana.rose);
    } else {
      showToast(context, 'Your data has been restored');
    }
  }

  Future<void> _reset(BuildContext context) async {
    final ok = await showConfirm(
      context,
      title: 'Reset everything?',
      message: 'All targets, sessions and preferences will be erased. This cannot be undone.',
      confirmLabel: 'Reset app',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    context.read<AppState>().resetEverything();
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _pickPhoto(BuildContext context) async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 512,
      maxHeight: 512,
    );
    if (image == null || !context.mounted) return;
    final bytes = await image.readAsBytes();
    if (!context.mounted) return;
    await context.read<AppState>().setProfileImage(bytes);
    if (context.mounted) showToast(context, 'Profile photo updated');
  }

  void _addSubject(BuildContext context) {
    final name = _subjectController.text.trim();
    if (name.isEmpty) return;
    context.read<AppState>().addSubject(name);
    _subjectController.clear();
    showToast(context, 'Subject saved: $name');
  }

  Future<void> _renameSubject(BuildContext context, String oldName) async {
    final controller = TextEditingController(text: oldName);
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final c = dialogContext.hana;
        return AlertDialog(
          backgroundColor: c.surfaceHi,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Rename subject', style: TextStyle(fontSize: 16, color: c.text)),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(fontSize: 13),
            decoration: hanaInput(dialogContext, hint: 'Subject name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (newName != null && newName.isNotEmpty && context.mounted) {
      context.read<AppState>().renameSubject(oldName, newName);
    }
  }

  Future<void> _deleteSubject(BuildContext context, String name) async {
    final ok = await showConfirm(
      context,
      title: 'Delete "$name"?',
      message: 'It will no longer be suggested for targets or sessions. Existing study history is kept.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (ok && context.mounted) context.read<AppState>().deleteSubject(name);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = context.hana;
    final mobile = MediaQuery.sizeOf(context).width < 720;
    final s = state.settings;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const Positioned.fill(child: AppBackground()),
          SafeArea(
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
                              'PREFERENCES',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.6,
                                color: c.accent,
                              ),
                            ),
                            Text(
                              'Make it yours',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 22),
                            ),
                          ],
                        ),
                      ),
                      const LogoBadge(size: 36),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(mobile ? 14 : 24, 0, mobile ? 14 : 24, 30),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 880),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            GlassCard(
                              padding: const EdgeInsets.all(22),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const _CardTitle(icon: Icons.person_outline_rounded, title: 'Identity'),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      ProfileAvatar(
                                        name: s.name,
                                        imageData: s.profileImage,
                                        size: 52,
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Profile photo',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                                color: c.text,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              'Optional — upload a photo or keep the name initial.',
                                              style: TextStyle(fontSize: 11, color: c.muted),
                                            ),
                                            const SizedBox(height: 9),
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 8,
                                              children: [
                                                GhostButton(
                                                  label: 'Upload photo',
                                                  icon: Icons.photo_camera_outlined,
                                                  onPressed: () => _pickPhoto(context),
                                                ),
                                                if (s.profileImage != null)
                                                  GhostButton(
                                                    label: 'Remove photo',
                                                    icon: Icons.close_rounded,
                                                    onPressed: () {
                                                      state.clearProfileImage();
                                                      showToast(context, 'Profile photo removed');
                                                    },
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  TextField(
                                    controller: _nameController,
                                    onChanged: state.setName,
                                    decoration: hanaInput(context, hint: 'Your name', icon: Icons.badge_outlined),
                                  ),
                                  const SizedBox(height: 22),
                                  Row(
                                    children: [
                                      Text('Daily study goal',
                                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.text)),
                                      const Spacer(),
                                      Text(
                                        '${s.dailyGoalHours.toStringAsFixed(1)}h',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: c.accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Slider(
                                    value: s.dailyGoalHours.clamp(0.5, 12.0),
                                    min: 0.5,
                                    max: 12,
                                    divisions: 23,
                                    onChanged: state.setDailyGoal,
                                    activeColor: c.accent,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            GlassCard(
                              padding: const EdgeInsets.all(22),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const _CardTitle(icon: Icons.menu_book_rounded, title: 'Subjects'),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Add your own subjects. No presets — saved subjects appear when you create a target or log a session.',
                                    style: TextStyle(fontSize: 12, height: 1.5, color: c.muted),
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _subjectController,
                                          style: const TextStyle(fontSize: 13),
                                          decoration: hanaInput(
                                            context,
                                            hint: 'New subject name',
                                            icon: Icons.add_rounded,
                                          ),
                                          onSubmitted: (_) => _addSubject(context),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      IconAction(
                                        icon: Icons.add_rounded,
                                        tooltip: 'Add subject',
                                        filled: true,
                                        onPressed: () => _addSubject(context),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  if (state.subjects.isEmpty)
                                    Text(
                                      'No subjects yet — type one above.',
                                      style: TextStyle(fontSize: 11.5, color: c.faint),
                                    )
                                  else
                                    Column(
                                      children: state.subjects.map((subject) {
                                        return ListTile(
                                          contentPadding: EdgeInsets.zero,
                                          leading: CircleAvatar(
                                            radius: 16,
                                            backgroundColor: c.accent.withValues(alpha: 0.14),
                                            child: Text(
                                              subject.substring(0, 1).toUpperCase(),
                                              style: TextStyle(fontSize: 12, color: c.accent),
                                            ),
                                          ),
                                          title: Text(
                                            subject,
                                            style: TextStyle(fontSize: 13, color: c.text),
                                          ),
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                tooltip: 'Rename',
                                                icon: Icon(Icons.edit_outlined, size: 17, color: c.muted),
                                                onPressed: () => _renameSubject(context, subject),
                                              ),
                                              IconButton(
                                                tooltip: 'Delete',
                                                icon: Icon(Icons.delete_outline_rounded, size: 17, color: c.rose),
                                                onPressed: () => _deleteSubject(context, subject),
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            GlassCard(
                              padding: const EdgeInsets.all(22),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const _CardTitle(icon: Icons.palette_outlined, title: 'Appearance'),
                                  const SizedBox(height: 16),
                                  Text('Theme', style: TextStyle(fontSize: 11.5, color: c.muted)),
                                  const SizedBox(height: 9),
                                  SegmentedTabs<String>(
                                    items: [
                                      SegmentItem(value: 'system', label: 'System'),
                                      SegmentItem(value: 'dark', label: 'Dark'),
                                      SegmentItem(value: 'light', label: 'Light'),
                                    ],
                                    value: s.themeMode,
                                    onChanged: state.setThemeMode,
                                    expand: true,
                                    dense: true,
                                  ),
                                  const SizedBox(height: 20),
                                  Text('Accent', style: TextStyle(fontSize: 11.5, color: c.muted)),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 9,
                                    runSpacing: 9,
                                    children: AccentOption.values.map((option) {
                                      final selected = option.name == s.accent;
                                      return TagChip(
                                        label: option.label,
                                        selected: selected,
                                        color: option.colors.primary,
                                        onTap: () => state.setAccent(option.name),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            GlassCard(
                              padding: const EdgeInsets.all(22),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const _CardTitle(icon: Icons.timer_rounded, title: 'Focus defaults'),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      _DefaultPill(label: 'Focus', value: '${s.focusMinutes}m', color: c.accent),
                                      const SizedBox(width: 8),
                                      _DefaultPill(label: 'Short', value: '${s.shortBreakMinutes}m', color: c.mint),
                                      const SizedBox(width: 8),
                                      _DefaultPill(label: 'Long', value: '${s.longBreakMinutes}m', color: c.blue),
                                      const SizedBox(width: 8),
                                      _DefaultPill(label: 'Rounds', value: '${s.roundsBeforeLong}', color: c.amber),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  GhostButton(
                                    label: 'Edit timer defaults',
                                    icon: Icons.tune_rounded,
                                    expand: true,
                                    onPressed: () => showTimerDefaults(context),
                                  ),
                                  const SizedBox(height: 16),
                                  Text('Quick presets', style: TextStyle(fontSize: 11.5, color: c.muted)),
                                  const SizedBox(height: 9),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      (25, 5, 15, 'Classic'),
                                      (50, 10, 20, 'Deep work'),
                                      (90, 15, 30, 'Ultra'),
                                    ].map(
                                      (p) => TagChip(
                                        label: p.$4,
                                        dense: true,
                                        color: c.accent,
                                        onTap: () {
                                          state.applyPreset(p.$1, p.$2, p.$3);
                                          showToast(context, '${p.$4} preset applied');
                                        },
                                      ),
                                    ).toList(),
                                  ),
                                  const SizedBox(height: 10),
                                  _Toggle(
                                    icon: Icons.notifications_active_outlined,
                                    title: 'Completion sound',
                                    subtitle: 'Play a chime when a block ends',
                                    value: s.soundEnabled,
                                    color: c.accent,
                                    onChanged: state.setSound,
                                  ),
                                  _Toggle(
                                    icon: Icons.auto_mode_rounded,
                                    title: 'Auto-start breaks',
                                    subtitle: 'Flow straight into recovery',
                                    value: s.autoStartBreaks,
                                    color: c.mint,
                                    onChanged: (v) => state.setAutoStart(breaks: v),
                                  ),
                                  _Toggle(
                                    icon: Icons.play_arrow_rounded,
                                    title: 'Auto-start next focus',
                                    subtitle: 'Begin the next block automatically',
                                    value: s.autoStartFocus,
                                    color: c.blue,
                                    onChanged: (v) => state.setAutoStart(focus: v),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            GlassCard(
                              padding: const EdgeInsets.all(22),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const _CardTitle(icon: Icons.storage_rounded, title: 'Your data'),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Everything stays on this device. Export to keep a backup or move to another device.',
                                    style: TextStyle(fontSize: 12, height: 1.5, color: c.muted),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: GhostButton(
                                          label: 'Copy backup',
                                          icon: Icons.copy_all_rounded,
                                          expand: true,
                                          onPressed: () => _export(context),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: GhostButton(
                                          label: 'Import backup',
                                          icon: Icons.upload_file_rounded,
                                          expand: true,
                                          onPressed: () => _import(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  GhostButton(
                                    label: 'Load sample data',
                                    icon: Icons.auto_awesome_rounded,
                                    expand: true,
                                    onPressed: () async {
                                      final ok = await showConfirm(
                                        context,
                                        title: 'Load sample data?',
                                        message: 'This replaces your current targets and sessions with a demo set.',
                                      );
                                      if (!ok || !context.mounted) return;
                                      state.loadSampleData();
                                      showToast(context, 'Sample data loaded');
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  DividerLine(height: 1),
                                  const SizedBox(height: 12),
                                  GestureDetector(
                                    onTap: () => _reset(context),
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete_forever_outlined, size: 17, color: c.rose),
                                        const SizedBox(width: 9),
                                        Text(
                                          'Reset everything',
                                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.rose),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),
                            Center(
                              child: Column(
                                children: [
                                  const LogoWordmark(
                                    iconSize: 40,
                                    titleHeight: 26,
                                    subtitleHeight: 11,
                                    gap: 10,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  const _CardTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Row(
      children: [
        Icon(icon, size: 17, color: c.accent),
        const SizedBox(width: 9),
        Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15)),
      ],
    );
  }
}

class _DefaultPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _DefaultPill({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.18)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 10, color: c.muted)),
          ],
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final Color color;
  final ValueChanged<bool> onChanged;

  const _Toggle({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: value,
        onChanged: onChanged,
        activeTrackColor: color,
        secondary: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 17, color: color),
        ),
        title: Text(title, style: TextStyle(fontSize: 12.5, color: c.text)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 10.5, color: c.muted)),
      ),
    );
  }
}
