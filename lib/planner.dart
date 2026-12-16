import 'models.dart';
import 'util.dart';

/// Pure scheduling logic: maps academic weeks ↔ calendar dates and builds day plans.
class Planner {
  final PhaseData data;
  final DateTime weekOne; // Saturday that starts Week 1

  Planner(this.data, this.weekOne);

  DateTime weekStart(int w) => addDays(dateOnly(weekOne), 7 * (w - 1));
  DateTime weekEnd(int w) => addDays(weekStart(w), 6);

  int weekOf(DateTime d) {
    final diff = daysBetween(dateOnly(weekOne), dateOnly(d));
    return (diff / 7).floor() + 1;
  }

  int get maxWeek => data.maxWeek;
  bool inRange(int w) => w >= 1 && w <= maxWeek;

  DateTime classDate(ClassItem c) => addDays(weekStart(c.week), c.dow ?? 0);

  List<EventItem> eventsInWeek(int w) =>
      data.events.where((e) => e.week <= w && e.weekTo >= w).toList();

  /// Holiday that covers [d] (explicit dates win; otherwise the whole week).
  EventItem? holidayOn(DateTime d) {
    final w = weekOf(d);
    for (final e in data.events) {
      if (e.type != 'holiday') continue;
      if (e.start != null && e.end != null) {
        if (!d.isBefore(e.start!) && !d.isAfter(e.end!)) return e;
      } else if (e.week <= w && e.weekTo >= w) {
        return e;
      }
    }
    return null;
  }

  List<DatedItem> datedOn(DateTime d) =>
      data.dated.where((x) => sameDay(x.date, d)).toList();

  List<ClassItem> weekLevel(int w) {
    final l = (data.byWeek[w] ?? const <ClassItem>[]).where((c) => c.dow == null).toList();
    l.sort((a, b) {
      final s = a.subject.compareTo(b.subject);
      if (s != 0) return s;
      final k = a.kind.compareTo(b.kind);
      if (k != 0) return k;
      return (a.label ?? '').compareTo(b.label ?? '');
    });
    return l;
  }

  List<ClassItem> timedOn(DateTime d) {
    final w = weekOf(d);
    final dw = dowOf(d);
    final l = (data.byWeek[w] ?? const <ClassItem>[]).where((c) => c.dow == dw).toList();
    l.sort((a, b) {
      final t = timeKey(a.time).compareTo(timeKey(b.time));
      if (t != 0) return t;
      return a.subject.compareTo(b.subject);
    });
    return l;
  }

  DayPlan planFor(DateTime d) {
    final day = dateOnly(d);
    final w = weekOf(day);
    final hol = holidayOn(day);
    return DayPlan(
      date: day,
      week: w,
      timed: hol != null ? const [] : timedOn(day),
      dated: hol != null ? const [] : datedOn(day),
      weekLevel: weekLevel(w),
      events: eventsInWeek(w).where((e) => e.type != 'holiday').toList(),
      holiday: hol,
    );
  }

  /// Days of week [w] that have timed classes or exact-date sessions.
  bool dayHasClasses(DateTime d) {
    if (holidayOn(d) != null) return false;
    return timedOn(d).isNotEmpty || datedOn(d).isNotEmpty;
  }

  bool dayHasExam(DateTime d) {
    final w = weekOf(d);
    for (final c in data.byWeek[w] ?? const <ClassItem>[]) {
      if (c.exam != null && c.dow == dowOf(d)) return true;
    }
    for (final e in data.events) {
      if (!e.isExam || e.type == 'professional') continue;
      final s = weekStart(e.week), t = weekEnd(e.weekTo);
      if (!d.isBefore(s) && !d.isAfter(t) && dowOf(d) != 6) return true;
    }
    return false;
  }

  // ------------------------------------------------------------------ exams
  List<ExamEntry> exams() {
    final out = <ExamEntry>[];
    for (final e in data.events) {
      if (!e.isExam) continue;
      var title = e.title;
      String? covered;
      final m = RegExp(r'^(.*?)\s*\((.*)\)\s*$').firstMatch(title);
      if (m != null) {
        title = m.group(1)!.trim();
        covered = m.group(2)!.trim();
      } else {
        final m2 = RegExp(r'^(.*?):\s*(.*)$').firstMatch(title);
        if (m2 != null && e.type == 'cardfinal') {
          title = m2.group(1)!.trim();
          covered = m2.group(2)!.trim();
        }
      }
      out.add(ExamEntry(
        title: title,
        kind: e.type == 'item' ? 'item' : e.type,
        subjects: e.subjects,
        start: weekStart(e.week),
        end: e.type == 'professional' ? weekEnd(e.weekTo) : weekEnd(e.weekTo),
        covered: covered,
      ));
    }
    for (final c in data.classes) {
      if (c.exam == null) continue;
      final d = classDate(c);
      out.add(ExamEntry(
        title: c.title,
        kind: 'item',
        subjects: [c.subject],
        start: c.dow != null ? d : weekStart(c.week),
        end: c.dow != null ? d : weekEnd(c.week),
        covered: (c.unit != null && c.unit!.isNotEmpty) ? c.unit : null,
      ));
    }
    out.sort((a, b) => a.start.compareTo(b.start));
    return out;
  }

  // ----------------------------------------------------------------- search
  List<ClassItem> searchClasses(String q, {int limit = 80}) {
    final s = q.toLowerCase().trim();
    if (s.length < 2) return const [];
    final out = <ClassItem>[];
    final seen = <String>{};
    for (final c in data.classes) {
      final hay = '${c.title} ${c.desc} ${c.topics.join(' ')} ${c.unit ?? ''} ${c.dept ?? ''}'
          .toLowerCase();
      if (hay.contains(s)) {
        final key = '${c.subject}|${c.kind}|${c.week}|${c.title}';
        if (seen.add(key)) out.add(c);
        if (out.length >= limit) break;
      }
    }
    return out;
  }
}
