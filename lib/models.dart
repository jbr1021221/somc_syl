import 'util.dart';

class ClassItem {
  final String id, subject, kind, title, desc, slot;
  final String? dept, time, unit, label, exam;
  final int week, weekTo;
  final int? dow;
  final List<String> topics;
  final bool approx;

  ClassItem({
    required this.id,
    required this.subject,
    required this.kind,
    required this.title,
    required this.desc,
    required this.slot,
    required this.week,
    required this.weekTo,
    required this.topics,
    required this.approx,
    this.dept,
    this.time,
    this.unit,
    this.label,
    this.exam,
    this.dow,
  });

  factory ClassItem.fromJson(Map<String, dynamic> j) => ClassItem(
        id: j['id'] as String,
        subject: j['subject'] as String,
        kind: j['kind'] as String,
        title: (j['title'] ?? '') as String,
        desc: (j['desc'] ?? '') as String,
        slot: (j['slot'] ?? '') as String,
        week: j['week'] as int,
        weekTo: (j['weekTo'] ?? j['week']) as int,
        dow: j['dow'] as int?,
        time: j['time'] as String?,
        dept: j['dept'] as String?,
        unit: j['unit'] as String?,
        label: j['label'] as String?,
        exam: j['exam'] as String?,
        approx: (j['approx'] ?? false) as bool,
        topics: ((j['topics'] ?? const []) as List).map((e) => e.toString()).toList(),
      );

  bool get isExam => exam != null;
}

class EventItem {
  final int week, weekTo;
  final String type, title;
  final List<String> subjects;
  final DateTime? start, end;

  EventItem({
    required this.week,
    required this.weekTo,
    required this.type,
    required this.title,
    required this.subjects,
    this.start,
    this.end,
  });

  factory EventItem.fromJson(Map<String, dynamic> j) => EventItem(
        week: j['week'] as int,
        weekTo: (j['weekTo'] ?? j['week']) as int,
        type: j['type'] as String,
        title: j['title'] as String,
        subjects: ((j['subjects'] ?? const []) as List).map((e) => e.toString()).toList(),
        start: j['start'] == null ? null : DateTime.parse(j['start'] as String),
        end: j['end'] == null ? null : DateTime.parse(j['end'] as String),
      );

  bool get isExam =>
      type == 'cardfinal' || type == 'term' || type == 'professional' || type == 'item';
}

class NoteItem {
  final String subject, title;
  final List<String> lines;
  NoteItem({required this.subject, required this.title, required this.lines});

  factory NoteItem.fromJson(Map<String, dynamic> j) => NoteItem(
        subject: j['subject'] as String,
        title: (j['title'] ?? 'Info') as String,
        lines: ((j['lines'] ?? const []) as List).map((e) => e.toString()).toList(),
      );
}

class DatedItem {
  final DateTime date;
  final String title, coordinator;
  final List<String> disciplines;
  DatedItem({
    required this.date,
    required this.title,
    required this.coordinator,
    required this.disciplines,
  });

  factory DatedItem.fromJson(Map<String, dynamic> j) => DatedItem(
        date: DateTime.parse(j['date'] as String),
        title: (j['title'] ?? '') as String,
        coordinator: (j['coordinator'] ?? '') as String,
        disciplines: ((j['disciplines'] ?? const []) as List).map((e) => e.toString()).toList(),
      );
}

class PhaseData {
  final int phase;
  final List<String> subjects;
  final List<ClassItem> classes;
  final List<EventItem> events;
  final List<NoteItem> notes;
  final List<DatedItem> dated;
  final Map<int, List<ClassItem>> byWeek = {};
  int maxWeek = 52;

  PhaseData({
    required this.phase,
    required this.subjects,
    required this.classes,
    required this.events,
    required this.notes,
    required this.dated,
  }) {
    var mx = 52;
    for (final c in classes) {
      for (var w = c.week; w <= c.weekTo; w++) {
        byWeek.putIfAbsent(w, () => []).add(c);
      }
      if (c.weekTo > mx) mx = c.weekTo;
    }
    for (final e in events) {
      if (e.weekTo > mx && e.type != 'professional') mx = e.weekTo;
    }
    maxWeek = mx;
  }

  factory PhaseData.fromJson(Map<String, dynamic> j) => PhaseData(
        phase: j['phase'] as int,
        subjects: (j['subjects'] as List)
            .map((e) => (e as Map<String, dynamic>)['id'] as String)
            .toList(),
        classes: (j['classes'] as List)
            .map((e) => ClassItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        events: (j['events'] as List)
            .map((e) => EventItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        notes: (j['notes'] as List)
            .map((e) => NoteItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        dated: (j['dated'] as List)
            .map((e) => DatedItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// One entry in the Exams tab.
class ExamEntry {
  final String title, kind; // kind: item | cardfinal | term | professional
  final List<String> subjects;
  final DateTime start, end;
  final String? covered;
  ExamEntry({
    required this.title,
    required this.kind,
    required this.subjects,
    required this.start,
    required this.end,
    this.covered,
  });

  String get kindLabel {
    switch (kind) {
      case 'item':
        return 'Item exam';
      case 'cardfinal':
        return 'Card Final';
      case 'term':
        return 'Term exam';
      default:
        return 'Professional';
    }
  }

  String get dateLabel => fmtRange(start, end);
}

/// Everything shown for a single calendar day.
class DayPlan {
  final DateTime date;
  final int week;
  final List<ClassItem> timed; // classes with a specific weekday
  final List<DatedItem> dated; // exact-date sessions (integrated teaching)
  final List<ClassItem> weekLevel; // topics for the week without a fixed day
  final List<EventItem> events; // exams / leave etc. for this week
  final EventItem? holiday;
  DayPlan({
    required this.date,
    required this.week,
    required this.timed,
    required this.dated,
    required this.weekLevel,
    required this.events,
    required this.holiday,
  });

  bool get hasClasses => timed.isNotEmpty || dated.isNotEmpty;
}
