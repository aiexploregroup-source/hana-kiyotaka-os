import 'package:flutter/material.dart';

import '../utils/date_utils.dart';

enum TaskScope { daily, weekly, monthly }

extension TaskScopeX on TaskScope {
  String get label => switch (this) {
        TaskScope.daily => 'Daily',
        TaskScope.weekly => 'Weekly',
        TaskScope.monthly => 'Monthly',
      };

  String get noun => switch (this) {
        TaskScope.daily => 'target',
        TaskScope.weekly => 'weekly goal',
        TaskScope.monthly => 'monthly goal',
      };

  String get id => name;

  static TaskScope fromId(String? id) {
    return TaskScope.values.firstWhere(
      (s) => s.name == id,
      orElse: () => TaskScope.daily,
    );
  }
}

enum TaskStatus { todo, doing, done }

extension TaskStatusX on TaskStatus {
  String get label => switch (this) {
        TaskStatus.todo => 'To do',
        TaskStatus.doing => 'In progress',
        TaskStatus.done => 'Done',
      };

  String get id => name;

  static TaskStatus fromId(String? id) {
    return TaskStatus.values.firstWhere(
      (s) => s.name == id,
      orElse: () => TaskStatus.todo,
    );
  }
}

enum TaskPriority { low, medium, high }

extension TaskPriorityX on TaskPriority {
  String get label => switch (this) {
        TaskPriority.low => 'Low',
        TaskPriority.medium => 'Medium',
        TaskPriority.high => 'High',
      };

  String get id => name;

  int get weight => switch (this) {
        TaskPriority.low => 0,
        TaskPriority.medium => 1,
        TaskPriority.high => 2,
      };

  static TaskPriority fromId(String? id) {
    return TaskPriority.values.firstWhere(
      (p) => p.name == id,
      orElse: () => TaskPriority.medium,
    );
  }
}

class StudyTask {
  final String id;
  String title;
  String note;
  TaskScope scope;
  DateTime due;
  String subject;
  TaskPriority priority;
  int estimateMinutes;
  TaskStatus status;
  DateTime createdAt;
  DateTime? completedAt;

  StudyTask({
    required this.id,
    required this.title,
    this.note = '',
    required this.scope,
    required this.due,
    this.subject = 'General',
    this.priority = TaskPriority.medium,
    this.estimateMinutes = 30,
    this.status = TaskStatus.todo,
    DateTime? createdAt,
    this.completedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isDone => status == TaskStatus.done;

  StudyTask copyWith({
    String? title,
    String? note,
    TaskScope? scope,
    DateTime? due,
    String? subject,
    TaskPriority? priority,
    int? estimateMinutes,
    TaskStatus? status,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return StudyTask(
      id: id,
      title: title ?? this.title,
      note: note ?? this.note,
      scope: scope ?? this.scope,
      due: due ?? this.due,
      subject: subject ?? this.subject,
      priority: priority ?? this.priority,
      estimateMinutes: estimateMinutes ?? this.estimateMinutes,
      status: status ?? this.status,
      createdAt: createdAt,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'scope': scope.id,
        'due': dateKey(due),
        'subject': subject,
        'priority': priority.id,
        'estimateMinutes': estimateMinutes,
        'status': status.id,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory StudyTask.fromJson(Map<String, dynamic> json) {
    return StudyTask(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled').toString(),
      note: (json['note'] ?? '').toString(),
      scope: TaskScopeX.fromId(json['scope'] as String?),
      due: parseDateKey(json['due'] as String?) ?? DateTime.now(),
      subject: (json['subject'] ?? 'General').toString(),
      priority: TaskPriorityX.fromId(json['priority'] as String?),
      estimateMinutes: (json['estimateMinutes'] as num?)?.toInt() ?? 30,
      status: TaskStatusX.fromId(json['status'] as String?),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.now(),
      completedAt: DateTime.tryParse((json['completedAt'] ?? '').toString()),
    );
  }
}

class StudySession {
  final String id;
  String topic;
  String subject;
  int minutes;
  DateTime startedAt;
  DateTime endedAt;
  String? taskId;

  StudySession({
    required this.id,
    required this.topic,
    this.subject = 'General',
    required this.minutes,
    required this.startedAt,
    required this.endedAt,
    this.taskId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'topic': topic,
        'subject': subject,
        'minutes': minutes,
        'startedAt': startedAt.toIso8601String(),
        'endedAt': endedAt.toIso8601String(),
        'taskId': taskId,
      };

  factory StudySession.fromJson(Map<String, dynamic> json) {
    return StudySession(
      id: (json['id'] ?? '').toString(),
      topic: (json['topic'] ?? 'Study session').toString(),
      subject: (json['subject'] ?? 'General').toString(),
      minutes: (json['minutes'] as num?)?.toInt() ?? 0,
      startedAt: DateTime.tryParse((json['startedAt'] ?? '').toString()) ?? DateTime.now(),
      endedAt: DateTime.tryParse((json['endedAt'] ?? '').toString()) ?? DateTime.now(),
      taskId: json['taskId']?.toString(),
    );
  }
}

enum TimerMode { focus, shortBreak, longBreak }

extension TimerModeX on TimerMode {
  String get label => switch (this) {
        TimerMode.focus => 'Focus',
        TimerMode.shortBreak => 'Short break',
        TimerMode.longBreak => 'Long break',
      };

  String get shortLabel => switch (this) {
        TimerMode.focus => 'Focus',
        TimerMode.shortBreak => 'Short break',
        TimerMode.longBreak => 'Long break',
      };

  String get id => name;

  static TimerMode fromId(String? id) {
    return TimerMode.values.firstWhere(
      (m) => m.name == id,
      orElse: () => TimerMode.focus,
    );
  }
}

class AppSettings {
  String name;
  double dailyGoalHours;
  int focusMinutes;
  int shortBreakMinutes;
  int longBreakMinutes;
  int roundsBeforeLong;
  bool autoStartBreaks;
  bool autoStartFocus;
  bool soundEnabled;
  String accent;
  String themeMode; // system | dark | light
  String? profileImage; // base64-encoded photo, optional

  AppSettings({
    this.name = 'Friend',
    this.dailyGoalHours = 4,
    this.focusMinutes = 25,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
    this.roundsBeforeLong = 4,
    this.autoStartBreaks = false,
    this.autoStartFocus = false,
    this.soundEnabled = true,
    this.accent = 'violet',
    this.themeMode = 'dark',
    this.profileImage,
  });

  ThemeMode get mode => switch (themeMode) {
        'light' => ThemeMode.light,
        'system' => ThemeMode.system,
        _ => ThemeMode.dark,
      };

  AppSettings copyWith({
    String? name,
    double? dailyGoalHours,
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? roundsBeforeLong,
    bool? autoStartBreaks,
    bool? autoStartFocus,
    bool? soundEnabled,
    String? accent,
    String? themeMode,
    String? profileImage,
    bool clearProfileImage = false,
  }) {
    return AppSettings(
      name: name ?? this.name,
      dailyGoalHours: dailyGoalHours ?? this.dailyGoalHours,
      focusMinutes: focusMinutes ?? this.focusMinutes,
      shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
      roundsBeforeLong: roundsBeforeLong ?? this.roundsBeforeLong,
      autoStartBreaks: autoStartBreaks ?? this.autoStartBreaks,
      autoStartFocus: autoStartFocus ?? this.autoStartFocus,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      accent: accent ?? this.accent,
      themeMode: themeMode ?? this.themeMode,
      profileImage: clearProfileImage ? null : profileImage ?? this.profileImage,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'dailyGoalHours': dailyGoalHours,
        'focusMinutes': focusMinutes,
        'shortBreakMinutes': shortBreakMinutes,
        'longBreakMinutes': longBreakMinutes,
        'roundsBeforeLong': roundsBeforeLong,
        'autoStartBreaks': autoStartBreaks,
        'autoStartFocus': autoStartFocus,
        'soundEnabled': soundEnabled,
        'accent': accent,
        'themeMode': themeMode,
        'profileImage': profileImage,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      name: (json['name'] ?? 'Friend').toString(),
      dailyGoalHours: (json['dailyGoalHours'] as num?)?.toDouble() ?? 4,
      focusMinutes: (json['focusMinutes'] as num?)?.toInt() ?? 25,
      shortBreakMinutes: (json['shortBreakMinutes'] as num?)?.toInt() ?? 5,
      longBreakMinutes: (json['longBreakMinutes'] as num?)?.toInt() ?? 15,
      roundsBeforeLong: (json['roundsBeforeLong'] as num?)?.toInt() ?? 4,
      autoStartBreaks: json['autoStartBreaks'] as bool? ?? false,
      autoStartFocus: json['autoStartFocus'] as bool? ?? false,
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      accent: (json['accent'] ?? 'violet').toString(),
      themeMode: (json['themeMode'] ?? 'dark').toString(),
      profileImage: json['profileImage']?.toString(),
    );
  }
}

class PeriodProgress {
  final int done;
  final int total;
  const PeriodProgress(this.done, this.total);
  double get value => total == 0 ? 0 : done / total;
  int get remaining => (total - done).clamp(0, total);
}

class DayStat {
  final DateTime date;
  final int minutes;
  final int sessions;
  final int tasksDone;
  const DayStat({
    required this.date,
    required this.minutes,
    required this.sessions,
    required this.tasksDone,
  });
  double get hours => minutes / 60;
}

class SubjectStat {
  final String subject;
  final int minutes;
  const SubjectStat(this.subject, this.minutes);
}
