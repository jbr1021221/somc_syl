import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../day_body.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets.dart';
import 'day_detail.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime? _sel;

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final pl = st.planner!;
    final p = context.pal;
    final today = dateOnly(DateTime.now());
    final sel = _sel ?? today;
    final w = pl.weekOf(sel);
    final days = List.generate(7, (i) => addDays(pl.weekStart(w), i));

    // next upcoming exam within 30 days
    ExamEntry? alert;
    for (final e in pl.exams()) {
      if (e.kind == 'professional') continue;
      if (!e.end.isBefore(today) && daysBetween(today, e.start) <= 30) {
        alert = e;
        break;
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: p.primaryC, borderRadius: BorderRadius.circular(999)),
            child: Text(
                pl.inRange(w) ? '${weekTitle(w)} · ${quarterLabel(w)}' : 'Outside plan',
                style: inter(12, FontWeight.w600, p.onPrimaryC)),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: p.secC, borderRadius: BorderRadius.circular(999)),
            child: Text('Phase ${['I', 'II', 'III', 'IV'][(st.phase ?? 1) - 1]}',
                style: inter(12, FontWeight.w700, p.onSecC)),
          ),
        ]),
        const SizedBox(height: 14),
        Text(_greeting(), style: poppins(28, FontWeight.w700, p.onSurface, height: 1.25)),
        const SizedBox(height: 2),
        Text(fmtLong(today), style: inter(14, FontWeight.w400, p.onVar)),
        const SizedBox(height: 16),
        SizedBox(
          height: 68,
          child: Row(children: [
            for (final d in days)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _DayPill(
                    date: d,
                    selected: sameDay(d, sel),
                    isToday: sameDay(d, today),
                    hasClass: pl.dayHasClasses(d),
                    hasExam: pl.dayHasExam(d),
                    onTap: () => setState(() => _sel = d),
                  ),
                ),
              ),
          ]),
        ),
        if (alert != null) ...[
          const SizedBox(height: 16),
          _ExamAlert(e: alert, today: today),
        ],
        SectionHeader(
          sameDay(sel, today) ? 'Today\'s schedule' : fmtShort(sel),
          trailing: TextButton(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => DayDetailScreen(date: sel))),
            child: const Text('Full day detail'),
          ),
        ),
        ...buildDayBody(context, pl, sel),
      ],
    );
  }
}

class _DayPill extends StatelessWidget {
  final DateTime date;
  final bool selected, isToday, hasClass, hasExam;
  final VoidCallback onTap;
  const _DayPill({
    required this.date,
    required this.selected,
    required this.isToday,
    required this.hasClass,
    required this.hasExam,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final bg = selected ? p.primary : p.card;
    final fg = selected ? p.onPrimary : p.onSurface;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isToday && !selected ? p.primary : p.outlineVar),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(kDow[dowOf(date)], style: inter(11, FontWeight.w600, fg.withAlpha(selected ? 230 : 170))),
          const SizedBox(height: 2),
          Text('${date.day}', style: poppins(16, FontWeight.w600, fg)),
          const SizedBox(height: 4),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (hasClass)
              Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                      color: selected ? p.onPrimary : p.primary, shape: BoxShape.circle)),
            if (hasClass && hasExam) const SizedBox(width: 3),
            if (hasExam)
              Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                      color: selected ? p.tertC : p.tertiary, shape: BoxShape.circle)),
            if (!hasClass && !hasExam) const SizedBox(height: 5),
          ]),
        ]),
      ),
    );
  }
}

class _ExamAlert extends StatelessWidget {
  final ExamEntry e;
  final DateTime today;
  const _ExamAlert({required this.e, required this.today});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final st = context.read<AppState>();
    final days = daysBetween(today, e.start);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => st.openWeek(st.planner!.weekOf(e.start)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.tertC,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.tertiary.withAlpha(90)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.notifications_active_outlined, size: 18, color: p.onTertC),
            const SizedBox(width: 6),
            Expanded(
                child: Text('Exam alert · ${e.kindLabel}',
                    style: inter(12, FontWeight.w700, p.onTertC, ls: 0.3))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: p.tertiary, borderRadius: BorderRadius.circular(999)),
              child: Text(countdown(days),
                  style: inter(11, FontWeight.w700, context.isDark ? const Color(0xFF451A03) : Colors.white)),
            ),
          ]),
          const SizedBox(height: 10),
          Text(e.title, style: poppins(17, FontWeight.w600, p.onTertC, height: 1.3)),
          if (e.covered != null) ...[
            const SizedBox(height: 4),
            Text('Covers: ${e.covered}', style: inter(13, FontWeight.w400, p.onTertC)),
          ],
          const SizedBox(height: 8),
          Text('${e.subjects.length >= 4 ? 'All subjects' : e.subjects.map(subjectShort).join(', ')}  ·  ${e.dateLabel}',
              style: inter(12, FontWeight.w600, p.onTertC)),
        ]),
      ),
    );
  }
}
