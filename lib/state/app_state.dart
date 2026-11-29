import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../data/demo_data.dart';
import '../models/models.dart';
import '../utils/date_utils.dart';

class AppState extends ChangeNotifier with WidgetsBindingObserver {
  static const String _stateKey = 'hana.studyos.v1';
  static const int schemaVersion = 1;

  final SharedPreferences _prefs;

  AppSettings settings = AppSettings();
  List<StudyTask> tasks = [];
  List<StudySession> sessions = [];

  /// Subjects the user has created. This is the only source for subject
  /// suggestions — there are no built-in/preset subjects.
  List<String> savedSubjects = [];

  bool onboarded = false;
  bool isDemo = false;

  // Navigation state for the targets page.
  TaskScope tasksScope = TaskScope.daily;
  DateTime tasksAnchor = dateOnly(DateTime.now());

  // Timer.
  TimerMode timerMode = TimerMode.focus;
  int timerTotalSeconds = 1500;
  int timerRemainingSeconds = 1500;
  bool timerRunning = false;
  DateTime? _timerEndAt;
  DateTime? _timerStartedAt;
  int cycleRound = 1;
  String timerTopic = '';
  String timerSubject = 'General';
  String? timerTaskId;

  /// Incremented every second while the timer runs. Widgets that display the
  /// countdown listen to this instead of rebuilding the entire app.
  final ValueNotifier<int> timerTick = ValueNotifier<int>(0);

  // Completion feedback for the shell.
  int completionTick = 0;
  bool completionIsFocus = false;
  String completionTitle = '';
  String completionSubtitle = '';

  Timer? _ticker;
  Timer? _saveDebounce;
  Timer? _dayTicker;
  String _currentDayKey = dateKey(DateTime.now());
  bool _completing = false;
  bool _wakelockOn = false;

  final AudioPlayer _player = AudioPlayer();

  AppState._(this._prefs);

  static Future<AppState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final state = AppState._(prefs);
    state._restore();
    state._startDayTicker();
    WidgetsBinding.instance.addObserver(state);
    return state;
  }

  // ---------------------------------------------------------------------------
  // Persistence
  // ---------------------------------------------------------------------------

  void _restore() {
    final raw = _prefs.getString(_stateKey);
    if (raw == null) return;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      settings = AppSettings.fromJson(
        (data['settings'] as Map?)?.cast<String, dynamic>() ?? {},
      );
      tasks = ((data['tasks'] as List?) ?? [])
          .whereType<Map>()
          .map((t) => StudyTask.fromJson(t.cast<String, dynamic>()))
          .where((t) => t.id.isNotEmpty)
          .toList();
      sessions = ((data['sessions'] as List?) ?? [])
          .whereType<Map>()
          .map((s) => StudySession.fromJson(s.cast<String, dynamic>()))
          .where((s) => s.id.isNotEmpty)
          .toList();
      // Older saves have no subject list, so derive one from existing data.
      final storedSubjects = data['subjects'];
      savedSubjects = storedSubjects is List
          ? _cleanSubjects(storedSubjects.whereType<String>())
          : _cleanSubjects([
              ...tasks.map((t) => t.subject),
              ...sessions.map((s) => s.subject),
            ]);
      onboarded = data['onboarded'] as bool? ?? false;
      isDemo = data['isDemo'] as bool? ?? false;
      final timer = (data['timer'] as Map?)?.cast<String, dynamic>();
      if (timer != null) _restoreTimer(timer);
    } catch (_) {
      // Corrupted state should never stop the app from opening.
      settings = AppSettings();
      tasks = [];
      sessions = [];
      onboarded = false;
    }
  }

  List<String> _cleanSubjects(Iterable<String> input) {
    final seen = <String>{};
    final result = <String>[];
    for (final raw in input) {
      final subject = raw.trim();
      if (subject.isEmpty || subject.toLowerCase() == 'general') continue;
      if (seen.add(subject.toLowerCase())) result.add(subject);
    }
    result.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return result;
  }

  void _restoreTimer(Map<String, dynamic> data) {
    timerMode = TimerModeX.fromId(data['mode'] as String?);
    timerTotalSeconds = (data['total'] as num?)?.toInt() ?? 1500;
    timerRemainingSeconds = (data['remaining'] as num?)?.toInt() ?? timerTotalSeconds;
    timerRunning = data['running'] as bool? ?? false;
    _timerEndAt = DateTime.tryParse((data['endAt'] ?? '').toString());
    _timerStartedAt = DateTime.tryParse((data['startedAt'] ?? '').toString());
    cycleRound = (data['cycleRound'] as num?)?.toInt() ?? 1;
    timerTopic = (data['topic'] ?? '').toString();
    timerSubject = (data['subject'] ?? 'General').toString();
    timerTaskId = data['taskId']?.toString();

    if (timerRunning && _timerEndAt != null) {
      if (!_timerEndAt!.isAfter(DateTime.now())) {
        timerRemainingSeconds = 0;
        scheduleMicrotask(_completeTimer);
      } else {
        timerRemainingSeconds = _timerEndAt!.difference(DateTime.now()).inSeconds;
        _startTicker();
        _setWakelock(true);
      }
    }
  }

  Map<String, dynamic> _toJson() => {
        'version': schemaVersion,
        'onboarded': onboarded,
        'isDemo': isDemo,
        'settings': settings.toJson(),
        'tasks': tasks.map((t) => t.toJson()).toList(),
        'sessions': sessions.map((s) => s.toJson()).toList(),
        'subjects': savedSubjects,
        'timer': {
          'mode': timerMode.id,
          'total': timerTotalSeconds,
          'remaining': timerRemainingSeconds,
          'running': timerRunning,
          'endAt': _timerEndAt?.toIso8601String(),
          'startedAt': _timerStartedAt?.toIso8601String(),
          'cycleRound': cycleRound,
          'topic': timerTopic,
          'subject': timerSubject,
          'taskId': timerTaskId,
        },
      };

  void _scheduleSave() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 220), saveNow);
  }

  Future<void> saveNow() async {
    _saveDebounce?.cancel();
    try {
      await _prefs.setString(_stateKey, jsonEncode(_toJson()));
    } catch (_) {
      // Storage failures are non-fatal.
    }
  }

  void _changed() {
    _scheduleSave();
    notifyListeners();
  }

  void _startDayTicker() {
    _dayTicker?.cancel();
    _dayTicker = Timer.periodic(const Duration(minutes: 1), (_) {
      final key = dateKey(DateTime.now());
      if (key != _currentDayKey) {
        _currentDayKey = key;
        notifyListeners();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _syncTimer();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _saveDebounce?.cancel();
    _dayTicker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _player.dispose();
    timerTick.dispose();
    saveNow();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Date + data getters
  // ---------------------------------------------------------------------------

  DateTime get today => dateOnly(DateTime.now());
  int get goalMinutes => (settings.dailyGoalHours * 60).round();

  List<StudyTask> tasksForDay(DateTime day) {
    final list = tasks.where((t) => isSameDay(t.due, day)).toList();
    list.sort(_taskSort);
    return list;
  }

  List<StudyTask> tasksForScope(TaskScope scope, DateTime anchor) {
    final list = tasks.where((t) {
      if (t.scope != scope) return false;
      switch (scope) {
        case TaskScope.daily:
          return isSameDay(t.due, anchor);
        case TaskScope.weekly:
          final start = startOfWeek(anchor);
          final end = start.add(const Duration(days: 7));
          return !t.due.isBefore(start) && t.due.isBefore(end);
        case TaskScope.monthly:
          return isSameMonth(t.due, anchor);
      }
    }).toList();
    list.sort(_taskSort);
    return list;
  }

  int _taskSort(StudyTask a, StudyTask b) {
    if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
    final p = b.priority.weight.compareTo(a.priority.weight);
    if (p != 0) return p;
    final d = a.due.compareTo(b.due);
    if (d != 0) return d;
    return a.createdAt.compareTo(b.createdAt);
  }

  PeriodProgress periodProgress(TaskScope scope, DateTime anchor) {
    final list = tasksForScope(scope, anchor);
    final done = list.where((t) => t.isDone).length;
    return PeriodProgress(done, list.length);
  }

  PeriodProgress get todayProgress => periodProgress(TaskScope.daily, today);
  PeriodProgress get weeklyProgress => periodProgress(TaskScope.weekly, today);
  PeriodProgress get monthlyProgress => periodProgress(TaskScope.monthly, today);

  List<StudyTask> get todayTargets => tasksForDay(today);

  /// Completed and manual focus sessions logged today, newest first.
  List<StudySession> get todaySessions => sessionsForDay(today);

  StudyTask? get upNext {
    final candidates = tasks
        .where((t) => !t.isDone)
        .toList()
      ..sort((a, b) {
        final overdueA = a.due.isBefore(today);
        final overdueB = b.due.isBefore(today);
        if (overdueA != overdueB) return overdueA ? -1 : 1;
        final p = b.priority.weight.compareTo(a.priority.weight);
        if (p != 0) return p;
        return a.due.compareTo(b.due);
      });
    if (candidates.isEmpty) return null;
    return candidates.first;
  }

  List<StudyTask> get completedTasks =>
      tasks.where((t) => t.isDone).toList();

  int get totalTaskCount => tasks.length;
  int get doneTaskCount => tasks.where((t) => t.isDone).length;

  /// Only subjects the user has typed are suggested. Nothing is preset.
  List<String> get subjects => List.unmodifiable(savedSubjects);

  void _rememberSubject(String name) {
    final subject = name.trim();
    if (subject.isEmpty || subject.toLowerCase() == 'general') return;
    if (savedSubjects.any((s) => s.toLowerCase() == subject.toLowerCase())) return;
    savedSubjects = _cleanSubjects([...savedSubjects, subject]);
  }

  void addSubject(String name) {
    _rememberSubject(name);
    _changed();
  }

  void renameSubject(String oldName, String newName) {
    final replacement = newName.trim();
    if (replacement.isEmpty || replacement == oldName) return;
    if (replacement.toLowerCase() == 'general') return;
    if (savedSubjects.any(
        (s) => s != oldName && s.toLowerCase() == replacement.toLowerCase())) {
      return;
    }
    final index = savedSubjects.indexOf(oldName);
    if (index == -1) return;
    savedSubjects[index] = replacement;
    savedSubjects = _cleanSubjects(savedSubjects);
    for (final task in tasks) {
      if (task.subject == oldName) task.subject = replacement;
    }
    for (final session in sessions) {
      if (session.subject == oldName) session.subject = replacement;
    }
    if (timerSubject == oldName) timerSubject = replacement;
    _changed();
  }

  void deleteSubject(String name) {
    if (!savedSubjects.remove(name)) return;
    _changed();
  }

  Future<void> setProfileImage(Uint8List bytes) async {
    settings.profileImage = base64Encode(bytes);
    _changed();
    await saveNow();
  }

  void clearProfileImage() {
    if (settings.profileImage == null) return;
    settings.profileImage = null;
    _changed();
  }

  // ---------------------------------------------------------------------------
  // Tasks
  // ---------------------------------------------------------------------------

  void addTask(StudyTask task) {
    _rememberSubject(task.subject);
    tasks.insert(0, task);
    _changed();
  }

  void updateTask(StudyTask task) {
    _rememberSubject(task.subject);
    final i = tasks.indexWhere((t) => t.id == task.id);
    if (i == -1) {
      tasks.insert(0, task);
    } else {
      tasks[i] = task;
    }
    _changed();
  }

  void deleteTask(String id) {
    tasks.removeWhere((t) => t.id == id);
    if (timerTaskId == id) timerTaskId = null;
    _changed();
  }

  void setTaskStatus(String id, TaskStatus status) {
    final i = tasks.indexWhere((t) => t.id == id);
    if (i == -1) return;
    final t = tasks[i];
    if (t.status == status) return;
    t.status = status;
    t.completedAt = status == TaskStatus.done ? DateTime.now() : null;
    _changed();
  }

  void toggleTask(String id) {
    final task = _firstWhereOrNull(tasks, (t) => t.id == id);
    if (task == null) return;
    setTaskStatus(id, task.isDone ? TaskStatus.todo : TaskStatus.done);
  }

  void openTasks(TaskScope scope, DateTime anchor) {
    tasksScope = scope;
    tasksAnchor = dateOnly(anchor);
    notifyListeners();
  }

  void setTasksScope(TaskScope scope) {
    tasksScope = scope;
    tasksAnchor = today;
    notifyListeners();
  }

  void shiftTasksPeriod(int direction) {
    switch (tasksScope) {
      case TaskScope.daily:
        tasksAnchor = addDays(tasksAnchor, direction);
      case TaskScope.weekly:
        tasksAnchor = addDays(tasksAnchor, direction * 7);
      case TaskScope.monthly:
        tasksAnchor = DateTime(tasksAnchor.year, tasksAnchor.month + direction, 1);
    }
    notifyListeners();
  }

  void resetTasksAnchor() {
    tasksAnchor = today;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Sessions + analytics
  // ---------------------------------------------------------------------------

  List<StudySession> sessionsInRange(DateTime start, DateTime end) {
    final s = dateOnly(start);
    final e = dateOnly(end);
    return sessions
        .where((x) => !x.startedAt.isBefore(s) && x.startedAt.isBefore(e.add(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
  }

  List<StudySession> sessionsForDay(DateTime day) {
    final list = sessions.where((s) => isSameDay(s.startedAt, day)).toList();
    list.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return list;
  }

  int minutesInRange(DateTime start, DateTime end) {
    return sessionsInRange(start, end).fold(0, (sum, s) => sum + s.minutes);
  }

  int minutesForDay(DateTime day) => minutesInRange(day, day);

  int get todayMinutes => minutesForDay(today);

  int get weekMinutes => minutesInRange(startOfWeek(today), today);

  int get monthMinutes => minutesInRange(startOfMonth(today), today);

  int get totalMinutes => sessions.fold(0, (sum, s) => sum + s.minutes);

  int get totalSessions => sessions.length;

  double get todayGoalValue => (todayMinutes / math.max(1, goalMinutes)).clamp(0.0, 1.0);

  int get streak {
    if (sessions.isEmpty) return 0;
    final days = sessions.map((s) => dateKey(s.startedAt)).toSet();
    var cursor = today;
    if (!days.contains(dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (days.contains(dateKey(cursor)) && count < 4000) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int tasksCompletedInRange(DateTime start, DateTime end) {
    final s = dateOnly(start);
    final e = dateOnly(end);
    return tasks.where((t) {
      if (!t.isDone || t.completedAt == null) return false;
      final d = dateOnly(t.completedAt!);
      return !d.isBefore(s) && !d.isAfter(e);
    }).length;
  }

  int get todayTasksDone => tasksCompletedInRange(today, today);

  int get weekTasksDone => tasksCompletedInRange(startOfWeek(today), today);

  List<DayStat> dayStats(int days, {DateTime? end}) {
    final last = dateOnly(end ?? today);
    final start = last.subtract(Duration(days: days - 1));
    final minutes = <String, int>{};
    final counts = <String, int>{};
    final tasksDone = <String, int>{};
    for (final s in sessionsInRange(start, last)) {
      final key = dateKey(s.startedAt);
      minutes[key] = (minutes[key] ?? 0) + s.minutes;
      counts[key] = (counts[key] ?? 0) + 1;
    }
    for (final t in tasks) {
      if (!t.isDone || t.completedAt == null) continue;
      final d = dateOnly(t.completedAt!);
      if (d.isBefore(start) || d.isAfter(last)) continue;
      final key = dateKey(d);
      tasksDone[key] = (tasksDone[key] ?? 0) + 1;
    }
    return List.generate(days, (i) {
      final date = start.add(Duration(days: i));
      final key = dateKey(date);
      return DayStat(
        date: date,
        minutes: minutes[key] ?? 0,
        sessions: counts[key] ?? 0,
        tasksDone: tasksDone[key] ?? 0,
      );
    });
  }

  List<SubjectStat> subjectStats(DateTime start, DateTime end) {
    final map = <String, int>{};
    for (final s in sessionsInRange(start, end)) {
      map[s.subject] = (map[s.subject] ?? 0) + s.minutes;
    }
    final list = map.entries.map((e) => SubjectStat(e.key, e.value)).toList()
      ..sort((a, b) => b.minutes.compareTo(a.minutes));
    return list;
  }

  List<double> weekdayAverages(DateTime start, DateTime end) {
    final totals = List<double>.filled(7, 0);
    final counts = List<int>.filled(7, 0);
    var cursor = dateOnly(start);
    final last = dateOnly(end);
    while (!cursor.isAfter(last)) {
      totals[cursor.weekday - 1] += minutesForDay(cursor).toDouble();
      counts[cursor.weekday - 1]++;
      cursor = cursor.add(const Duration(days: 1));
    }
    return List.generate(7, (i) => counts[i] == 0 ? 0 : totals[i] / counts[i]);
  }

  DayStat? bestDay(int days) {
    final stats = dayStats(days);
    if (stats.isEmpty) return null;
    final withStudy = stats.where((s) => s.minutes > 0).toList();
    if (withStudy.isEmpty) return null;
    withStudy.sort((a, b) => b.minutes.compareTo(a.minutes));
    return withStudy.first;
  }

  double get averageSessionMinutes {
    if (sessions.isEmpty) return 0;
    return totalMinutes / sessions.length;
  }

  StudySession? get longestSession {
    if (sessions.isEmpty) return null;
    return sessions.reduce((a, b) => a.minutes >= b.minutes ? a : b);
  }

  int get studyDayCount => sessions.map((s) => dateKey(s.startedAt)).toSet().length;

  int minutesInPreviousRange(int days) {
    final end = today.subtract(Duration(days: days));
    final start = end.subtract(Duration(days: days - 1));
    return minutesInRange(start, end);
  }

  double get weekDelta {
    final thisWeek = weekMinutes;
    final previousStart = startOfWeek(today).subtract(const Duration(days: 7));
    final previousEnd = startOfWeek(today).subtract(const Duration(days: 1));
    final previous = minutesInRange(previousStart, previousEnd);
    if (previous == 0) return thisWeek == 0 ? 0 : 1;
    return (thisWeek - previous) / previous;
  }

  // ---------------------------------------------------------------------------
  // Sessions CRUD
  // ---------------------------------------------------------------------------

  void addSession(StudySession session) {
    _rememberSubject(session.subject);
    sessions.add(session);
    sessions.sort((a, b) => a.startedAt.compareTo(b.startedAt));
    _changed();
  }

  void deleteSession(String id) {
    sessions.removeWhere((s) => s.id == id);
    _changed();
  }

  void logManualSession({
    required String topic,
    required String subject,
    required int minutes,
    required DateTime date,
    DateTime? startedAt,
  }) {
    final start = startedAt ??
        (isSameDay(date, today)
            ? DateTime.now().subtract(Duration(minutes: minutes))
            : DateTime(date.year, date.month, date.day, 9));
    addSession(StudySession(
      id: 'session-${DateTime.now().microsecondsSinceEpoch}',
      topic: topic.trim().isEmpty ? 'Study session' : topic.trim(),
      subject: subject,
      minutes: minutes,
      startedAt: start,
      endedAt: start.add(Duration(minutes: minutes)),
    ));
  }

  // ---------------------------------------------------------------------------
  // Focus timer
  // ---------------------------------------------------------------------------

  int durationForMode(TimerMode mode) {
    return switch (mode) {
      TimerMode.focus => settings.focusMinutes * 60,
      TimerMode.shortBreak => settings.shortBreakMinutes * 60,
      TimerMode.longBreak => settings.longBreakMinutes * 60,
    };
  }

  double get timerProgress {
    if (timerTotalSeconds <= 0) return 0;
    return (1 - timerRemainingSeconds / timerTotalSeconds).clamp(0.0, 1.0);
  }

  StudyTask? get timerTask =>
      timerTaskId == null ? null : _firstWhereOrNull(tasks, (t) => t.id == timerTaskId);

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _tick() {
    if (!timerRunning || _timerEndAt == null) return;
    final remaining = _timerEndAt!.difference(DateTime.now()).inSeconds;
    if (remaining <= 0) {
      _completeTimer();
    } else if (remaining != timerRemainingSeconds) {
      timerRemainingSeconds = remaining;
      timerTick.value++;
    }
  }

  void _syncTimer() {
    if (!timerRunning || _timerEndAt == null) return;
    final remaining = _timerEndAt!.difference(DateTime.now()).inSeconds;
    if (remaining <= 0) {
      _completeTimer();
    } else {
      timerRemainingSeconds = remaining;
      timerTick.value++;
    }
  }

  void startTimer() {
    if (timerRunning) return;
    if (timerRemainingSeconds <= 0) {
      timerRemainingSeconds = timerTotalSeconds;
    }
    _timerStartedAt ??= DateTime.now();
    _timerEndAt = DateTime.now().add(Duration(seconds: timerRemainingSeconds));
    timerRunning = true;
    _startTicker();
    _setWakelock(true);
    _changed();
    timerTick.value++;
  }

  void pauseTimer() {
    if (!timerRunning) return;
    final remaining = _timerEndAt?.difference(DateTime.now()).inSeconds ?? timerRemainingSeconds;
    timerRemainingSeconds = remaining.clamp(0, timerTotalSeconds);
    timerRunning = false;
    _timerEndAt = null;
    _stopTicker();
    _setWakelock(false);
    _changed();
    timerTick.value++;
  }

  void toggleTimer() {
    if (timerRunning) {
      pauseTimer();
    } else {
      startTimer();
    }
  }

  void resetTimer() {
    timerRunning = false;
    _timerEndAt = null;
    _timerStartedAt = null;
    timerRemainingSeconds = durationForMode(timerMode);
    timerTotalSeconds = timerRemainingSeconds;
    _stopTicker();
    _setWakelock(false);
    _changed();
    timerTick.value++;
  }

  void setTimerMode(TimerMode mode) {
    if (mode == timerMode && !timerRunning) return;
    timerMode = mode;
    _timerStartedAt = null;
    timerRemainingSeconds = durationForMode(mode);
    timerTotalSeconds = timerRemainingSeconds;
    timerRunning = false;
    _timerEndAt = null;
    _stopTicker();
    _setWakelock(false);
    _changed();
    timerTick.value++;
  }

  void skipTimer() {
    timerRunning = false;
    _timerEndAt = null;
    _timerStartedAt = null;
    _stopTicker();
    _setWakelock(false);
    if (timerMode == TimerMode.focus) {
      timerMode = cycleRound >= settings.roundsBeforeLong
          ? TimerMode.longBreak
          : TimerMode.shortBreak;
    } else {
      if (timerMode == TimerMode.longBreak) cycleRound = 1;
      timerMode = TimerMode.focus;
    }
    timerRemainingSeconds = durationForMode(timerMode);
    timerTotalSeconds = timerRemainingSeconds;
    _changed();
    timerTick.value++;
  }

  void _prepareMode(TimerMode mode, {required bool autoStart}) {
    timerMode = mode;
    timerTotalSeconds = durationForMode(mode);
    timerRemainingSeconds = timerTotalSeconds;
    timerRunning = false;
    _timerEndAt = null;
    _timerStartedAt = null;
    _stopTicker();
    _setWakelock(false);
    if (autoStart) {
      _timerStartedAt = DateTime.now();
      _timerEndAt = DateTime.now().add(Duration(seconds: timerRemainingSeconds));
      timerRunning = true;
      _startTicker();
      _setWakelock(true);
    }
  }

  void _completeTimer() {
    if (_completing) return;
    _completing = true;
    final finishedMode = timerMode;
    final endedAt = _timerEndAt ?? DateTime.now();
    final startedAt = _timerStartedAt;
    timerRunning = false;
    _timerEndAt = null;
    timerRemainingSeconds = 0;
    _stopTicker();
    _setWakelock(false);

    if (finishedMode == TimerMode.focus) {
      final minutes = math.max(1, (timerTotalSeconds / 60).round());
      final task = timerTask;
      final topic = timerTopic.trim().isNotEmpty
          ? timerTopic.trim()
          : (task?.title ?? 'Focus session');
      final subject = timerSubject.trim().isNotEmpty
          ? timerSubject
          : (task?.subject ?? 'General');
      sessions.add(StudySession(
        id: 'session-${DateTime.now().microsecondsSinceEpoch}',
        topic: topic,
        subject: subject,
        minutes: minutes,
        startedAt: startedAt ?? endedAt.subtract(Duration(minutes: minutes)),
        endedAt: endedAt,
        taskId: timerTaskId,
      ));
      sessions.sort((a, b) => a.startedAt.compareTo(b.startedAt));
      _playSound('audio/chime.wav');
      HapticFeedback.mediumImpact();
      completionTick++;
      completionIsFocus = true;
      completionTitle = 'Focus session logged';
      completionSubtitle = '$minutes min · $topic';

      final isLast = cycleRound >= settings.roundsBeforeLong;
      if (!isLast) cycleRound += 1;
      final next = isLast ? TimerMode.longBreak : TimerMode.shortBreak;
      _prepareMode(next, autoStart: settings.autoStartBreaks);
    } else {
      _playSound('audio/break.wav');
      HapticFeedback.lightImpact();
      completionTick++;
      completionIsFocus = false;
      completionTitle = finishedMode == TimerMode.longBreak
          ? 'Long break complete'
          : 'Break complete';
      completionSubtitle = 'A fresh round is ready when you are.';
      if (finishedMode == TimerMode.longBreak) cycleRound = 1;
      _prepareMode(TimerMode.focus, autoStart: settings.autoStartFocus);
    }

    _completing = false;
    _changed();
    timerTick.value++;
  }

  void setTimerTopic(String value) {
    timerTopic = value;
    _scheduleSave();
  }

  void setTimerSubject(String value) {
    timerSubject = value;
    _rememberSubject(value);
    _changed();
  }

  void selectTimerTask(StudyTask? task) {
    if (task == null) {
      timerTaskId = null;
      _changed();
      return;
    }
    timerTaskId = task.id;
    timerTopic = task.title;
    timerSubject = task.subject;
    _changed();
  }

  /// Sets a one-off duration for the current timer without changing defaults.
  void setCustomTimerMinutes(int minutes) {
    final clamped = minutes.clamp(1, 240);
    timerTotalSeconds = clamped * 60;
    timerRemainingSeconds = timerTotalSeconds;
    timerRunning = false;
    _timerEndAt = null;
    _timerStartedAt = null;
    _stopTicker();
    _setWakelock(false);
    _changed();
    timerTick.value++;
  }

  void applyPreset(int focus, int short, int long) {
    settings.focusMinutes = focus;
    settings.shortBreakMinutes = short;
    settings.longBreakMinutes = long;
    if (!timerRunning) {
      timerTotalSeconds = durationForMode(timerMode);
      timerRemainingSeconds = timerTotalSeconds;
      _timerStartedAt = null;
    }
    _changed();
    timerTick.value++;
  }

  Future<void> _playSound(String asset) async {
    if (!settings.soundEnabled) return;
    try {
      await _player.stop();
      await _player.play(AssetSource(asset));
    } catch (_) {
      // Sound is a nicety, never a failure.
    }
  }

  Future<void> _setWakelock(bool on) async {
    if (_wakelockOn == on) return;
    _wakelockOn = on;
    try {
      if (on) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (_) {
      // Not supported on every platform.
    }
  }

  // ---------------------------------------------------------------------------
  // Settings + lifecycle
  // ---------------------------------------------------------------------------

  void setName(String value) {
    settings.name = value;
    _changed();
  }

  void setDailyGoal(double hours) {
    settings.dailyGoalHours = hours;
    _changed();
  }

  void setAccent(String id) {
    settings.accent = id;
    _changed();
  }

  void setThemeMode(String mode) {
    settings.themeMode = mode;
    _changed();
  }

  void setSound(bool value) {
    settings.soundEnabled = value;
    _changed();
  }

  void setAutoStart({bool? breaks, bool? focus}) {
    if (breaks != null) settings.autoStartBreaks = breaks;
    if (focus != null) settings.autoStartFocus = focus;
    _changed();
  }

  void setTimerDefaults({
    int? focus,
    int? short,
    int? long,
    int? rounds,
  }) {
    if (focus != null) settings.focusMinutes = focus.clamp(1, 180);
    if (short != null) settings.shortBreakMinutes = short.clamp(1, 60);
    if (long != null) settings.longBreakMinutes = long.clamp(1, 120);
    if (rounds != null) settings.roundsBeforeLong = rounds.clamp(2, 8);
    if (!timerRunning) {
      timerTotalSeconds = durationForMode(timerMode);
      if (timerRemainingSeconds <= 0 || timerRemainingSeconds == timerTotalSeconds) {
        timerRemainingSeconds = timerTotalSeconds;
      }
      timerRemainingSeconds = timerRemainingSeconds.clamp(0, timerTotalSeconds);
    }
    cycleRound = cycleRound.clamp(1, settings.roundsBeforeLong);
    _changed();
    timerTick.value++;
  }

  void completeOnboarding({
    required String name,
    required double dailyGoalHours,
    required String accent,
    required bool includeDemo,
  }) {
    settings.name = name.trim().isEmpty ? 'Friend' : name.trim();
    settings.dailyGoalHours = dailyGoalHours;
    settings.accent = accent;
    onboarded = true;
    if (includeDemo) {
      tasks = demoTasks(DateTime.now());
      sessions = demoSessions(DateTime.now());
      savedSubjects = _cleanSubjects([
        ...tasks.map((t) => t.subject),
        ...sessions.map((s) => s.subject),
      ]);
      isDemo = true;
    } else {
      tasks = [];
      sessions = [];
      savedSubjects = [];
      isDemo = false;
    }
    _resetTimerState();
    _changed();
  }

  void startFresh() {
    tasks = [];
    sessions = [];
    savedSubjects = [];
    isDemo = false;
    _resetTimerState();
    _changed();
  }

  void loadSampleData() {
    tasks = demoTasks(DateTime.now());
    sessions = demoSessions(DateTime.now());
    savedSubjects = _cleanSubjects([
      ...tasks.map((t) => t.subject),
      ...sessions.map((s) => s.subject),
    ]);
    isDemo = true;
    _resetTimerState();
    _changed();
  }

  void _resetTimerState() {
    timerMode = TimerMode.focus;
    timerTotalSeconds = durationForMode(timerMode);
    timerRemainingSeconds = timerTotalSeconds;
    timerRunning = false;
    _timerEndAt = null;
    _timerStartedAt = null;
    cycleRound = 1;
    timerTopic = '';
    timerSubject = 'General';
    timerTaskId = null;
    _stopTicker();
    _setWakelock(false);
    timerTick.value++;
  }

  String exportJson() {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(_toJson());
  }

  String? importJson(String raw) {
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final newTasks = ((data['tasks'] as List?) ?? [])
          .whereType<Map>()
          .map((t) => StudyTask.fromJson(t.cast<String, dynamic>()))
          .where((t) => t.id.isNotEmpty)
          .toList();
      final newSessions = ((data['sessions'] as List?) ?? [])
          .whereType<Map>()
          .map((s) => StudySession.fromJson(s.cast<String, dynamic>()))
          .where((s) => s.id.isNotEmpty)
          .toList();
      if (data['settings'] is Map) {
        settings = AppSettings.fromJson((data['settings'] as Map).cast<String, dynamic>());
      }
      tasks = newTasks;
      sessions = newSessions;
      savedSubjects = data['subjects'] is List
          ? _cleanSubjects((data['subjects'] as List).whereType<String>())
          : _cleanSubjects([
              ...newTasks.map((t) => t.subject),
              ...newSessions.map((s) => s.subject),
            ]);
      isDemo = data['isDemo'] as bool? ?? false;
      onboarded = true;
      _resetTimerState();
      _changed();
      return null;
    } catch (e) {
      return 'That data could not be read. Check that it is a Hana Kiyotaka Study OS export.';
    }
  }

  void resetEverything() {
    _resetTimerState();
    tasks = [];
    sessions = [];
    savedSubjects = [];
    settings = AppSettings();
    onboarded = false;
    isDemo = false;
    _changed();
  }

  T? _firstWhereOrNull<T>(Iterable<T> items, bool Function(T) test) {
    for (final item in items) {
      if (test(item)) return item;
    }
    return null;
  }
}
