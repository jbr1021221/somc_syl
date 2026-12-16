import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../planner.dart';
import '../state.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets.dart';
import 'day_detail.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime? _m;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final pl = st.planner!;
    final p = context.pal;
    final today = dateOnly(DateTime.now());
    final first = DateTime(pl.weekStart(1).year, pl.weekStart(1).month, 1);
    final lastD = pl.weekEnd(pl.maxWeek);
    final last = DateTime(lastD.year, lastD.month, 1);
    var m = _m ?? DateTime(today.year, today.month, 1);
    if (m.isBefore(first)) m = first;
    if (m.isAfter(last)) m = last;
    final daysIn = DateTime(m.year, m.month + 1, 0).day;
    final offset = dowOf(m); // Sat = 0
    final rows = ((offset + daysIn) / 7).ceil();

    // events that intersect this month (holidays / exams) for the list below
    final monthStart = m;
    final monthEnd = DateTime(m.year, m.month, daysIn);
    final notable = <String>[];
    for (final e in st.data!.events) {
      if (e.type != 'holiday' && !e.isExam) continue;
      final s = e.start ?? pl.weekStart(e.week);
      final t = e.end ?? pl.weekEnd(e.weekTo);
      if (!t.isBefore(monthStart) && !s.isAfter(monthEnd)) {
        notable.add('${fmtRange(s, t)}  ·  ${e.title}');
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Row(children: [
          IconButton(
              onPressed: m.isAfter(first)
                  ? () => setState(() => _m = DateTime(m.year, m.month - 1, 1))
                  : null,
              icon: const Icon(Icons.chevron_left)),
          Expanded(
            child: Center(
              child: Text('${kMonthsFull[m.month - 1]} ${m.year}',
                  style: poppins(20, FontWeight.w600, p.onSurface)),
            ),
          ),
          IconButton(
              onPressed: m.isBefore(last)
                  ? () => setState(() => _m = DateTime(m.year, m.month + 1, 1))
                  : null,
              icon: const Icon(Icons.chevron_right)),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Center(
                child: Text(kDow[i],
                    style: inter(12, FontWeight.w600, i == 6 ? p.secondary : p.onVar)),
              ),
            ),
        ]),
        const SizedBox(height: 6),
        for (var r = 0; r < rows; r++)
          Row(children: [
            for (var c = 0; c < 7; c++)
              Expanded(child: _cell(context, pl, m, r * 7 + c - offset + 1, daysIn, today)),
          ]),
        const SizedBox(height: 16),
        Wrap(spacing: 16, runSpacing: 6, children: [
          _legend(p.primary, 'Classes'),
          _legend(p.tertiary, 'Exam'),
          _legend(p.secondary, 'Holiday'),
        ]),
        if (notable.isNotEmpty) ...[
          SectionHeader('This month'),
          for (final n in notable)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(n, style: inter(13, FontWeight.w500, p.onVar, height: 1.4)),
            ),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => _m = DateTime(today.year, today.month, 1)),
            icon: const Icon(Icons.today, size: 16),
            label: const Text('Go to today'),
          ),
        ),
      ],
    );
  }

  Widget _legend(Color c, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(t, style: inter(12, FontWeight.w500, context.pal.onVar)),
      ]);

  Widget _cell(BuildContext context, Planner pl, DateTime m, int day, int daysIn, DateTime today) {
    final p = context.pal;
    if (day < 1 || day > daysIn) return const SizedBox(height: 56);
    final d = DateTime(m.year, m.month, day);
    final isToday = sameDay(d, today);
    final w = pl.weekOf(d);
    final inPlan = pl.inRange(w);
    final hol = inPlan && pl.holidayOn(d) != null;
    final cls = inPlan && pl.dayHasClasses(d);
    final ex = inPlan && pl.dayHasExam(d);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => DayDetailScreen(date: d))),
      child: Container(
        height: 56,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: hol ? p.secC : (inPlan ? p.card : Colors.transparent),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isToday ? p.primary : (inPlan ? p.outlineVar : Colors.transparent), width: isToday ? 2 : 1),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('$day',
              style: inter(14, isToday ? FontWeight.w700 : FontWeight.w500,
                  hol ? p.onSecC : (inPlan ? p.onSurface : p.outline))),
          const SizedBox(height: 4),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (cls) Container(width: 6, height: 6, margin: const EdgeInsets.symmetric(horizontal: 1.5), decoration: BoxDecoration(color: p.primary, shape: BoxShape.circle)),
            if (ex) Container(width: 6, height: 6, margin: const EdgeInsets.symmetric(horizontal: 1.5), decoration: BoxDecoration(color: p.tertiary, shape: BoxShape.circle)),
            if (hol) Container(width: 6, height: 6, margin: const EdgeInsets.symmetric(horizontal: 1.5), decoration: BoxDecoration(color: p.secondary, shape: BoxShape.circle)),
            if (!cls && !ex && !hol) const SizedBox(height: 6),
          ]),
        ]),
      ),
    );
  }
}
