import 'dart:math';

import '../models/models.dart';
import '../utils/date_utils.dart';

const List<String> kPresetSubjects = [
  'Mathematics',
  'Physics',
  'Biology',
  'Chemistry',
  'Computer Science',
  'History',
  'English',
  'Languages',
  'Economics',
  'General',
];

const Map<String, List<String>> _topics = {
  'Mathematics': ['Calculus II', 'Linear algebra', 'Probability', 'Problem set practice', 'Integration drills'],
  'Physics': ['Mechanics', 'Electromagnetism', 'Thermodynamics', 'Past paper questions', 'Waves & optics'],
  'Biology': ['Cell biology', 'Genetics', 'Human physiology', 'Ecology', 'Exam recall'],
  'Chemistry': ['Organic chemistry', 'Stoichiometry', 'Periodic trends', 'Reaction mechanisms'],
  'Computer Science': ['Data structures', 'Algorithms', 'Discrete maths', 'Build a side project', 'Databases'],
  'History': ['Cold War', 'Modern Europe', 'Source analysis', 'Essay planning'],
  'English': ['Literature analysis', 'Essay structure', 'Poetry', 'Vocabulary'],
  'Languages': ['Spanish vocabulary', 'Grammar drills', 'Listening practice', 'Speaking practice'],
  'Economics': ['Microeconomics', 'Macroeconomics', 'Graph practice', 'Case studies'],
  'General': ['Deep reading', 'Revision', 'Notes cleanup', 'Practice questions'],
};

const List<String> _quotes = [
  'Small daily improvements are the key to staggering long-term results.',
  'The secret of getting ahead is getting started.',
  'It always seems impossible until it is done.',
  'Discipline is choosing between what you want now and what you want most.',
  'You do not rise to the level of your goals. You fall to the level of your systems.',
  'Focus is the art of knowing what to ignore.',
];

String quoteForDay(DateTime day) {
  return _quotes[day.day % _quotes.length];
}

List<StudyTask> demoTasks(DateTime now) {
  final rnd = Random(11);
  final today = dateOnly(now);
  final tasks = <StudyTask>[];
  var n = 0;

  String id() => 'demo-task-${n++}';

  // A hand-crafted set for today so the dashboard tells a story.
  final todaySeeds = [
    ('Finish calculus problem set', 'Mathematics', TaskPriority.high, 60, TaskStatus.doing),
    ('Review cell biology notes', 'Biology', TaskPriority.medium, 30, TaskStatus.todo),
    ('Read 20 pages · Sapiens', 'History', TaskPriority.low, 45, TaskStatus.todo),
    ('Build flashcards for CS', 'Computer Science', TaskPriority.medium, 25, TaskStatus.done),
    ('Draft essay outline', 'English', TaskPriority.high, 50, TaskStatus.todo),
  ];
  for (var i = 0; i < todaySeeds.length; i++) {
    final seed = todaySeeds[i];
    tasks.add(StudyTask(
      id: id(),
      title: seed.$1,
      scope: TaskScope.daily,
      due: today,
      subject: seed.$2,
      priority: seed.$3,
      estimateMinutes: seed.$4,
      status: seed.$5,
      createdAt: today.subtract(const Duration(days: 1)),
      completedAt: seed.$5 == TaskStatus.done
          ? today.add(Duration(hours: 9 + i))
          : null,
    ));
  }

  // Past two weeks of daily targets, mostly completed.
  for (var offset = 1; offset <= 16; offset++) {
    final day = today.subtract(Duration(days: offset));
    final count = 1 + rnd.nextInt(3);
    for (var i = 0; i < count; i++) {
      final subject = kPresetSubjects[rnd.nextInt(kPresetSubjects.length)];
      final topic = _topics[subject]![rnd.nextInt(_topics[subject]!.length)];
      final done = rnd.nextDouble() > (offset < 4 ? 0.35 : 0.12);
      tasks.add(StudyTask(
        id: id(),
        title: done ? topic : '$topic · revisit',
        scope: TaskScope.daily,
        due: day,
        subject: subject,
        priority: TaskPriority.values[rnd.nextInt(3)],
        estimateMinutes: [20, 30, 45, 60][rnd.nextInt(4)],
        status: done ? TaskStatus.done : TaskStatus.todo,
        createdAt: day.subtract(const Duration(days: 1)),
        completedAt: done ? day.add(Duration(hours: 10 + i * 2)) : null,
      ));
    }
  }

  // Weekly goals anchored to this week.
  final week = startOfWeek(today);
  tasks.addAll([
    StudyTask(
      id: id(),
      title: 'Complete Linear Algebra module',
      note: 'Vectors, eigenvalues and two practice sets.',
      scope: TaskScope.weekly,
      due: week.add(const Duration(days: 2)),
      subject: 'Mathematics',
      priority: TaskPriority.high,
      estimateMinutes: 180,
      status: TaskStatus.doing,
      createdAt: week,
    ),
    StudyTask(
      id: id(),
      title: 'Write history essay draft',
      scope: TaskScope.weekly,
      due: week.add(const Duration(days: 4)),
      subject: 'History',
      priority: TaskPriority.high,
      estimateMinutes: 120,
      status: TaskStatus.todo,
      createdAt: week,
    ),
    StudyTask(
      id: id(),
      title: 'Two mock physics papers',
      scope: TaskScope.weekly,
      due: week.add(const Duration(days: 1)),
      subject: 'Physics',
      priority: TaskPriority.medium,
      estimateMinutes: 150,
      status: TaskStatus.done,
      createdAt: week,
      completedAt: week.add(const Duration(days: 1, hours: 15)),
    ),
    StudyTask(
      id: id(),
      title: 'Review CS data structures',
      scope: TaskScope.weekly,
      due: week.add(const Duration(days: 5)),
      subject: 'Computer Science',
      priority: TaskPriority.medium,
      estimateMinutes: 90,
      status: TaskStatus.todo,
      createdAt: week,
    ),
  ]);

  // Monthly goals.
  final monthStart = startOfMonth(today);
  final monthEnd = endOfMonth(today);
  tasks.addAll([
    StudyTask(
      id: id(),
      title: 'Finish Calculus II syllabus',
      scope: TaskScope.monthly,
      due: monthEnd,
      subject: 'Mathematics',
      priority: TaskPriority.high,
      estimateMinutes: 600,
      status: TaskStatus.doing,
      createdAt: monthStart,
    ),
    StudyTask(
      id: id(),
      title: 'Read two books cover to cover',
      scope: TaskScope.monthly,
      due: monthEnd,
      subject: 'English',
      priority: TaskPriority.medium,
      estimateMinutes: 480,
      status: TaskStatus.todo,
      createdAt: monthStart,
    ),
    StudyTask(
      id: id(),
      title: 'Master 300 Spanish words',
      scope: TaskScope.monthly,
      due: monthEnd,
      subject: 'Languages',
      priority: TaskPriority.medium,
      estimateMinutes: 300,
      status: TaskStatus.done,
      createdAt: monthStart,
      completedAt: today.subtract(const Duration(days: 3)),
    ),
  ]);

  // A few targets in the near future.
  for (var offset = 1; offset <= 7; offset++) {
    if (rnd.nextDouble() > 0.55) continue;
    final subject = kPresetSubjects[rnd.nextInt(kPresetSubjects.length)];
    final topic = _topics[subject]![rnd.nextInt(_topics[subject]!.length)];
    tasks.add(StudyTask(
      id: id(),
      title: topic,
      scope: TaskScope.daily,
      due: today.add(Duration(days: offset)),
      subject: subject,
      priority: TaskPriority.values[rnd.nextInt(3)],
      estimateMinutes: [30, 45, 60][rnd.nextInt(3)],
      status: TaskStatus.todo,
      createdAt: today,
    ));
  }

  return tasks;
}

List<StudySession> demoSessions(DateTime now) {
  final rnd = Random(23);
  final today = dateOnly(now);
  final sessions = <StudySession>[];
  var n = 0;

  for (var offset = 42; offset >= 0; offset--) {
    final day = today.subtract(Duration(days: offset));
    final keepStreak = offset < 9;
    if (!keepStreak && rnd.nextDouble() < 0.22) continue;
    final count = offset == 0 ? 2 : (1 + rnd.nextInt(3));
    var cursor = day.add(Duration(hours: 7 + rnd.nextInt(4), minutes: rnd.nextBool() ? 0 : 30));
    for (var i = 0; i < count; i++) {
      final subject = kPresetSubjects[rnd.nextInt(kPresetSubjects.length)];
      final topic = _topics[subject]![rnd.nextInt(_topics[subject]!.length)];
      final minutes = [25, 30, 45, 50, 60, 75, 90][rnd.nextInt(7)];
      final ended = cursor.add(Duration(minutes: minutes));
      sessions.add(StudySession(
        id: 'demo-session-${n++}',
        topic: topic,
        subject: subject,
        minutes: minutes,
        startedAt: cursor,
        endedAt: ended,
      ));
      cursor = ended.add(Duration(minutes: 15 + rnd.nextInt(45)));
    }
  }

  // Make today feel alive with two sessions already logged.
  sessions.removeWhere((s) => isSameDay(s.startedAt, today));
  sessions.add(StudySession(
    id: 'demo-session-today-1',
    topic: 'Calculus II · integration by parts',
    subject: 'Mathematics',
    minutes: 50,
    startedAt: today.add(const Duration(hours: 8, minutes: 40)),
    endedAt: today.add(const Duration(hours: 9, minutes: 30)),
  ));
  sessions.add(StudySession(
    id: 'demo-session-today-2',
    topic: 'Cell biology recall',
    subject: 'Biology',
    minutes: 30,
    startedAt: today.add(const Duration(hours: 11, minutes: 10)),
    endedAt: today.add(const Duration(hours: 11, minutes: 40)),
  ));

  sessions.sort((a, b) => a.startedAt.compareTo(b.startedAt));
  return sessions;
}
