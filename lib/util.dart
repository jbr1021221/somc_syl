// Small date / text helpers shared across the app (no external deps).

const List<String> kMonths = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];
const List<String> kMonthsFull = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August',
  'September', 'October', 'November', 'December'
];

/// Academic week order: 0 = Saturday … 5 = Thursday, 6 = Friday (weekly off).
const List<String> kDow = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
const List<String> kDowFull = [
  'Saturday', 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'
];

int dowOf(DateTime d) => (d.weekday + 1) % 7; // Dart: Mon=1..Sun=7 → Sat=0
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

int daysBetween(DateTime a, DateTime b) => DateTime.utc(b.year, b.month, b.day)
    .difference(DateTime.utc(a.year, a.month, a.day))
    .inDays;

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String fmtShort(DateTime d) => '${kDow[dowOf(d)]}, ${d.day} ${kMonths[d.month - 1]}';
String fmtLong(DateTime d) =>
    '${kDowFull[dowOf(d)]}, ${d.day} ${kMonthsFull[d.month - 1]} ${d.year}';
String fmtDM(DateTime d) => '${d.day} ${kMonths[d.month - 1]}';
String fmtDMY(DateTime d) => '${d.day} ${kMonths[d.month - 1]} ${d.year}';

String fmtRange(DateTime a, DateTime b) {
  if (sameDay(a, b)) return fmtDM(a);
  if (a.month == b.month && a.year == b.year) {
    return '${a.day} – ${b.day} ${kMonths[a.month - 1]}';
  }
  return '${fmtDM(a)} – ${fmtDM(b)}';
}

/// The PDFs number weeks 1..52 for 2026 and continue "Next Year" weeks as 53+.
String quarterLabel(int w) {
  if (w >= 53) {
    final n = w - 52;
    final q = ((n - 1) ~/ 13) + 1;
    return 'Next year · ${_ord(q)} Quarter';
  }
  final q = ((w - 1) ~/ 13) + 1;
  return '${_ord(q.clamp(1, 4).toInt())} Quarter';
}

String weekTitle(int w) => w >= 53 ? 'Week ${w - 52} (next year)' : 'Week $w';

String _ord(int n) {
  switch (n) {
    case 1:
      return '1st';
    case 2:
      return '2nd';
    case 3:
      return '3rd';
    default:
      return '${n}th';
  }
}

/// Sort key (minutes since midnight) for strings such as "9–10 am", "11 am–12 pm".
int timeKey(String? t) {
  if (t == null || t.isEmpty) return 99999;
  final m = RegExp(r'(\d{1,2})(?::(\d{2}))?\s*(am|pm)?', caseSensitive: false).firstMatch(t);
  if (m == null) return 99999;
  var h = int.parse(m.group(1)!);
  final min = int.tryParse(m.group(2) ?? '0') ?? 0;
  var ap = m.group(3)?.toLowerCase();
  if (ap == null) {
    final later = RegExp(r'(am|pm)', caseSensitive: false).firstMatch(t);
    ap = later?.group(1)?.toLowerCase();
    // "11–12 pm": start hour larger than the end hour means the start is am
    final all = RegExp(r'(\d{1,2})').allMatches(t).toList();
    if (all.length >= 2 && ap == 'pm') {
      final h2 = int.parse(all[1].group(1)!);
      if (h > h2 && h != 12) ap = 'am';
    }
  }
  if (ap == 'pm' && h != 12) h += 12;
  if (ap == 'am' && h == 12) h = 0;
  return h * 60 + min;
}

String countdown(int days) {
  if (days < 0) return '${-days} day${days == -1 ? '' : 's'} ago';
  if (days == 0) return 'Today';
  if (days == 1) return 'Tomorrow';
  if (days < 14) return 'In $days days';
  if (days < 60) return 'In ${(days / 7).round()} weeks';
  return 'In ${(days / 30).round()} months';
}
