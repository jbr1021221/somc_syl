import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets.dart';
import 'day_detail.dart';

class WeekScreen extends StatefulWidget {
  const WeekScreen({super.key});
  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  int? _w;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final pl = st.planner!;
    final p = context.pal;
    final today = dateOnly(DateTime.now());

    if (st.requestedWeek != null) {
      _w = st.requestedWeek;
      st.requestedWeek = null;
    }
    _w ??= pl.weekOf(today).clamp(1, pl.maxWeek).toInt();
    final w = _w!.clamp(1, pl.maxWeek).toInt();

    final events = pl.eventsInWeek(w);
    final topics = pl.weekLevel(w);
    final days = List.generate(7, (i) => addDays(pl.weekStart(w), i));
    final todayIdx = days.indexWhere((d) => sameDay(d, today));

    return ListView(
      key: PageStorageKey('week-list-$w'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.outlineVar),
          ),
          child: Row(children: [
            IconButton(
                onPressed: w > 1 ? () => setState(() => _w = w - 1) : null,
                icon: const Icon(Icons.chevron_left)),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _pickWeek(context, pl.maxWeek, w),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(children: [
                    Text('${weekTitle(w)} of ${pl.maxWeek >= 53 ? '${pl.maxWeek}' : '52'}',
                        style: poppins(16, FontWeight.w600, p.onSurface)),
                    const SizedBox(height: 2),
                    Text('${fmtRange(pl.weekStart(w), pl.weekEnd(w))} · ${quarterLabel(w)}',
                        style: inter(12, FontWeight.w400, p.onVar)),
                  ]),
                ),
              ),
            ),
            IconButton(
                onPressed: w < pl.maxWeek ? () => setState(() => _w = w + 1) : null,
                icon: const Icon(Icons.chevron_right)),
          ]),
        ),
        if (pl.weekOf(today) != w && pl.inRange(pl.weekOf(today)))
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => setState(() => _w = pl.weekOf(today)),
              icon: const Icon(Icons.today, size: 16),
              label: const Text('Jump to this week'),
            ),
          ),
        const SizedBox(height: 12),
        for (final e in events) EventBanner(e),
        const SizedBox(height: 4),
        for (var i = 0; i < 7; i++)
          _DayTile(
            key: ValueKey('$w-$i-$todayIdx'),
            date: days[i],
            initiallyExpanded: todayIdx >= 0
                ? i == todayIdx
                : (i == days.indexWhere((d) => pl.dayHasClasses(d))),
          ),
        if (topics.isNotEmpty) ...[
          SectionHeader('Topics for the week',
              trailing: Text('${topics.length} item${topics.length == 1 ? '' : 's'}',
                  style: inter(12, FontWeight.w600, p.onVar))),
          for (final c in topics) ClassCard(c),
        ],
      ],
    );
  }

  void _pickWeek(BuildContext context, int max, int current) {
    final p = context.pal;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: p.card,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Jump to week', style: poppins(16, FontWeight.w600, p.onSurface)),
            const SizedBox(height: 12),
            Flexible(
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (var i = 1; i <= max; i++)
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        setState(() => _w = i);
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i == current ? p.primary : p.low,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text('${i >= 53 ? i - 52 : i}',
                            style: inter(13, FontWeight.w600,
                                i == current ? p.onPrimary : (i >= 53 ? p.tertiary : p.onSurface))),
                      ),
                    ),
                ],
              ),
            ),
            if (max >= 53)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Amber numbers are "next year" weeks (after Week 52).',
                    style: inter(11, FontWeight.w400, p.onVar)),
              ),
          ]),
        ),
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  final DateTime date;
  final bool initiallyExpanded;
  const _DayTile({super.key, required this.date, required this.initiallyExpanded});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final pl = st.planner!;
    final p = context.pal;
    final plan = pl.planFor(date);
    final isToday = sameDay(date, dateOnly(DateTime.now()));
    final count = plan.timed.length + plan.dated.length;

    String sub;
    if (plan.holiday != null) {
      sub = plan.holiday!.title;
    } else if (dowOf(date) == 6) {
      sub = 'Weekly off';
    } else if (count > 0) {
      sub = '$count class${count == 1 ? '' : 'es'}';
    } else {
      sub = 'No fixed-time classes';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isToday ? p.primary : p.outlineVar, width: isToday ? 1.5 : 1),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          // Keep each day's expansion state separate from the list's scroll offset.
          key: PageStorageKey(date),
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
          shape: const Border(),
          collapsedShape: const Border(),
          title: Row(children: [
            Text(fmtShort(date), style: poppins(15, FontWeight.w600, p.onSurface)),
            if (isToday) ...[
              const SizedBox(width: 8),
              Badge2('Today', bg: p.primaryC, fg: p.onPrimaryC),
            ],
          ]),
          subtitle: Text(sub,
              style: inter(12, FontWeight.w500,
                  plan.holiday != null ? p.secondary : p.onVar)),
          children: [
            if (plan.holiday != null) EventBanner(plan.holiday!, compact: true),
            for (final c in plan.timed) ClassCard(c),
            for (final d in plan.dated) DatedCard(d),
            if (plan.holiday == null && count == 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                      dowOf(date) == 6
                          ? 'No classes on Friday.'
                          : 'No class is fixed to this day. See "Topics for the week" below.',
                      style: inter(13, FontWeight.w400, p.onVar)),
                ),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => DayDetailScreen(date: date))),
                child: const Text('Open day'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
