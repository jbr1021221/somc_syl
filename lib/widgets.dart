import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models.dart';
import 'state.dart';
import 'theme.dart';
import 'util.dart';

// ------------------------------------------------------------------ chips
class SubjectChip extends StatelessWidget {
  final String id;
  final String? dept;
  final bool small;
  const SubjectChip(this.id, {super.key, this.dept, this.small = false});

  @override
  Widget build(BuildContext context) {
    final s = subjectStyle(context, id);
    var label = subjectShort(id);
    if (dept != null && dept!.isNotEmpty && dept != label && dept != kSubjectNames[id]) {
      label = '$label · $dept';
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 8 : 10, vertical: small ? 2 : 4),
      decoration: BoxDecoration(color: s.container, borderRadius: BorderRadius.circular(999)),
      child: Text(label,
          style: inter(small ? 11 : 12, FontWeight.w600, s.onContainer),
          maxLines: 1,
          overflow: TextOverflow.ellipsis),
    );
  }
}

class Badge2 extends StatelessWidget {
  final String text;
  final Color bg, fg;
  final IconData? icon;
  const Badge2(this.text, {super.key, required this.bg, required this.fg, this.icon});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 12, color: fg), const SizedBox(width: 4)],
          Text(text, style: inter(11, FontWeight.w600, fg)),
        ]),
      );
}

class KindBadge extends StatelessWidget {
  final String kind;
  const KindBadge(this.kind, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Badge2(kKindLabels[kind] ?? kind, bg: p.low, fg: p.onVar);
  }
}

class ExamBadge extends StatelessWidget {
  final String text;
  const ExamBadge(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Badge2(text, bg: p.tertC, fg: p.onTertC, icon: Icons.assignment_outlined);
  }
}

// ------------------------------------------------------------ section header
class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const SectionHeader(this.title, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Row(children: [
        Expanded(child: Text(title, style: poppins(18, FontWeight.w600, p.onSurface))),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

class InfoState extends StatelessWidget {
  final IconData icon;
  final String title, text;
  final Color? tint;
  const InfoState({super.key, required this.icon, required this.title, required this.text, this.tint});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final c = tint ?? p.primary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.outlineVar),
      ),
      child: Column(children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(color: c.withAlpha(30), shape: BoxShape.circle),
          child: Icon(icon, color: c, size: 28),
        ),
        const SizedBox(height: 12),
        Text(title, textAlign: TextAlign.center, style: poppins(16, FontWeight.w600, p.onSurface)),
        const SizedBox(height: 6),
        Text(text,
            textAlign: TextAlign.center, style: inter(13, FontWeight.w400, p.onVar, height: 1.45)),
      ]),
    );
  }
}

// -------------------------------------------------------------- event banner
class EventBanner extends StatelessWidget {
  final EventItem e;
  final bool compact;
  const EventBanner(this.e, {super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    Color bg, fg;
    IconData icon;
    if (e.isExam) {
      bg = p.tertC;
      fg = p.onTertC;
      icon = Icons.assignment_outlined;
    } else if (e.type == 'holiday') {
      bg = p.secC;
      fg = p.onSecC;
      icon = Icons.celebration_outlined;
    } else {
      bg = p.primaryC;
      fg = p.onPrimaryC;
      icon = e.type == 'leave' ? Icons.menu_book_outlined : Icons.event_note_outlined;
    }
    final subs = e.subjects.length >= 4
        ? 'All subjects'
        : e.subjects.map(subjectShort).join(', ');
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: fg, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.title, style: inter(14, FontWeight.w600, fg, height: 1.3)),
            if (!compact && subs.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(subs, style: inter(12, FontWeight.w400, fg)),
              ),
          ]),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------- class card
class ClassCard extends StatelessWidget {
  final ClassItem c;
  final String? dateLabel;
  final bool showWeek;
  const ClassCard(this.c, {super.key, this.dateLabel, this.showWeek = false});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final st = context.watch<AppState>();
    final s = subjectStyle(context, c.subject);
    final done = st.isDone(c.id);
    final meta = <String>[
      if (c.label != null && c.label!.isNotEmpty) c.label!,
      if (c.time != null && c.time!.isNotEmpty) c.time!,
      if (dateLabel != null) dateLabel!,
    ];
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => showClassSheet(context, c),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.outlineVar),
        ),
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: s.fg,
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (meta.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(meta.join('  ·  '),
                          style: inter(12, FontWeight.w600, p.primary, ls: 0.2)),
                    ),
                  Wrap(spacing: 6, runSpacing: 4, children: [
                    SubjectChip(c.subject, dept: c.dept, small: true),
                    KindBadge(c.kind),
                    if (c.isExam) const ExamBadge('Item exam'),
                  ]),
                  const SizedBox(height: 8),
                  Text(c.title,
                      style: poppins(15, FontWeight.w600, p.onSurface, height: 1.3),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis),
                  if (c.desc.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(c.desc,
                        style: inter(13, FontWeight.w400, p.onVar, height: 1.4),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ],
                  if (c.unit != null && c.unit!.isNotEmpty && c.kind != 'lecture') ...[
                    const SizedBox(height: 6),
                    Text(c.unit!, style: inter(11, FontWeight.w500, p.outline)),
                  ],
                ]),
              ),
            ),
            IconButton(
              tooltip: done ? 'Mark as not done' : 'Mark as done',
              onPressed: () => st.toggleDone(c.id),
              icon: Icon(done ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: done ? p.primary : p.outline),
            ),
          ]),
        ),
      ),
    );
  }
}

class DatedCard extends StatelessWidget {
  final DatedItem d;
  const DatedCard(this.d, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.outlineVar),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 6, children: [
          Badge2('Integrated', bg: p.primaryC, fg: p.onPrimaryC, icon: Icons.hub_outlined),
          if (d.coordinator.isNotEmpty)
            Badge2('Coordinator: ${d.coordinator}', bg: p.low, fg: p.onVar),
        ]),
        const SizedBox(height: 8),
        Text(d.title, style: poppins(15, FontWeight.w600, p.onSurface, height: 1.3)),
        if (d.disciplines.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text('Disciplines: ${d.disciplines.join(', ')}',
              style: inter(13, FontWeight.w400, p.onVar, height: 1.4)),
        ],
      ]),
    );
  }
}

// ------------------------------------------------------------- detail sheet
void showClassSheet(BuildContext context, ClassItem c) {
  final st = context.read<AppState>();
  final pl = st.planner!;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.pal.card,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.62,
      minChildSize: 0.35,
      maxChildSize: 0.95,
      builder: (ctx, ctrl) {
        final p = ctx.pal;
        final date = pl.classDate(c);
        final when = c.dow != null
            ? '${fmtLong(date)}${c.time != null ? '  ·  ${c.time}' : ''}'
            : '${weekTitle(c.week)}  ·  ${fmtRange(pl.weekStart(c.week), pl.weekEnd(c.week))}';
        return ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            Wrap(spacing: 6, runSpacing: 4, children: [
              SubjectChip(c.subject, dept: c.dept),
              KindBadge(c.kind),
              if (c.isExam) const ExamBadge('Item exam'),
            ]),
            const SizedBox(height: 12),
            Text(c.title, style: poppins(20, FontWeight.w600, p.onSurface, height: 1.3)),
            const SizedBox(height: 8),
            Row(children: [
              Icon(Icons.schedule, size: 16, color: p.primary),
              const SizedBox(width: 6),
              Expanded(child: Text(when, style: inter(13, FontWeight.w600, p.primary))),
            ]),
            if (c.slot.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(children: [
                Icon(Icons.repeat, size: 16, color: p.onVar),
                const SizedBox(width: 6),
                Expanded(
                    child: Text('Regular slot: ${c.slot}',
                        style: inter(12, FontWeight.w400, p.onVar))),
              ]),
            ],
            if (c.unit != null && c.unit!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(children: [
                Icon(Icons.folder_open, size: 16, color: p.onVar),
                const SizedBox(width: 6),
                Expanded(child: Text(c.unit!, style: inter(12, FontWeight.w400, p.onVar))),
              ]),
            ],
            const SizedBox(height: 16),
            Text('Syllabus', style: poppins(15, FontWeight.w600, p.onSurface)),
            const SizedBox(height: 8),
            for (final t in (c.topics.isEmpty ? [c.title] : c.topics))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7, right: 10),
                    child: Icon(Icons.circle, size: 6, color: p.primary),
                  ),
                  Expanded(
                      child: Text(t,
                          style: inter(14, FontWeight.w400, p.onSurface, height: 1.5))),
                ]),
              ),
            if (c.approx) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: p.low, borderRadius: BorderRadius.circular(10)),
                child: Text(
                    'The planner lists this week\'s topics together. Which topic falls on which '
                    'day is inferred from the order of the class slots, so confirm with your department.',
                    style: inter(12, FontWeight.w400, p.onVar, height: 1.4)),
              ),
            ],
            const SizedBox(height: 16),
            Consumer<AppState>(
              builder: (ctx, s, _) => FilledButton.icon(
                onPressed: () => s.toggleDone(c.id),
                icon: Icon(s.isDone(c.id) ? Icons.check_circle : Icons.check_circle_outline),
                label: Text(s.isDone(c.id) ? 'Completed' : 'Mark as done'),
              ),
            ),
          ],
        );
      },
    ),
  );
}
