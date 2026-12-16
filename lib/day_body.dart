import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'planner.dart';
import 'state.dart';
import 'theme.dart';
import 'util.dart';
import 'widgets.dart';

/// Builds the schedule section for one calendar day (shared by Today + Day detail).
List<Widget> buildDayBody(BuildContext context, Planner pl, DateTime date,
    {int weekTopicLimit = 8}) {
  final p = context.pal;
  final plan = pl.planFor(date);
  final w = plan.week;
  final out = <Widget>[];

  if (!pl.inRange(w)) {
    out.add(InfoState(
      icon: Icons.event_busy_outlined,
      title: w < 1 ? 'Before the academic plan' : 'After the academic plan',
      text: 'The planner covers ${fmtRange(pl.weekStart(1), pl.weekEnd(pl.maxWeek))}. '
          'Use the calendar or Settings to adjust the Week 1 start date.',
    ));
    return out;
  }

  for (final e in plan.events) {
    out.add(EventBanner(e));
  }

  if (plan.holiday != null) {
    final h = plan.holiday!;
    out.add(InfoState(
      icon: Icons.celebration_outlined,
      tint: p.secondary,
      title: h.title,
      text: h.start != null && h.end != null
          ? 'Holiday break · ${fmtRange(h.start!, h.end!)}. No regular classes.'
          : 'Holiday break. No regular classes.',
    ));
  } else if (plan.hasClasses) {
    for (final c in plan.timed) {
      out.add(ClassCard(c));
    }
    for (final d in plan.dated) {
      out.add(DatedCard(d));
    }
  } else if (dowOf(date) == 6) {
    out.add(const InfoState(
      icon: Icons.weekend_outlined,
      title: 'Friday · weekly off',
      text: 'No classes are scheduled on Fridays. Check the week\'s topics below.',
    ));
  } else {
    out.add(InfoState(
      icon: Icons.event_available_outlined,
      title: 'No fixed-time classes today',
      text: plan.weekLevel.isNotEmpty
          ? 'This week\'s topics are listed below.'
          : (plan.events.isNotEmpty
              ? 'See the notice above for this week.'
              : 'Nothing is scheduled in the planner for this day.'),
    ));
  }

  if (plan.weekLevel.isNotEmpty && plan.holiday == null) {
    out.add(SectionHeader('This week\'s topics',
        trailing: Text(weekTitle(w), style: inter(12, FontWeight.w600, p.onVar))));
    final shown = plan.weekLevel.take(weekTopicLimit).toList();
    for (final c in shown) {
      out.add(ClassCard(c));
    }
    if (plan.weekLevel.length > weekTopicLimit) {
      out.add(Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: () => context.read<AppState>().openWeek(w),
          child: Text('Show all ${plan.weekLevel.length} topics in Week view'),
        ),
      ));
    }
  }
  return out;
}
