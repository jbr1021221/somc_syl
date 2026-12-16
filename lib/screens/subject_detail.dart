import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets.dart';

const _kindOrder = ['lecture', 'tutorial', 'dissection', 'histology'];

class SubjectDetailScreen extends StatelessWidget {
  final String subjectId;
  const SubjectDetailScreen({super.key, required this.subjectId});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final data = st.data!;
    final p = context.pal;
    final s = subjectStyle(context, subjectId);
    final kinds = _kindOrder
        .where((k) => data.classes.any((c) => c.subject == subjectId && c.kind == k))
        .toList();
    final notes = data.notes.where((n) => n.subject == subjectId).toList();
    final tabs = <String>[...kinds, if (notes.isNotEmpty) 'info'];
    final name = kSubjectNames[subjectId] ?? subjectId;

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(name, style: poppins(17, FontWeight.w600, p.onSurface)),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: s.fg,
            indicatorColor: s.fg,
            unselectedLabelColor: p.onVar,
            labelStyle: inter(13, FontWeight.w600, s.fg),
            tabs: [
              for (final t in tabs) Tab(text: t == 'info' ? 'Info' : (kKindLabels[t] ?? t)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final t in tabs)
              t == 'info'
                  ? _InfoTab(notes: notes)
                  : _KindTab(subjectId: subjectId, kind: t),
          ],
        ),
      ),
    );
  }
}

class _KindTab extends StatefulWidget {
  final String subjectId, kind;
  const _KindTab({required this.subjectId, required this.kind});
  @override
  State<_KindTab> createState() => _KindTabState();
}

class _KindTabState extends State<_KindTab> with AutomaticKeepAliveClientMixin {
  String? _dept;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final st = context.watch<AppState>();
    final pl = st.planner!;
    final p = context.pal;
    final all = st.data!.classes
        .where((c) => c.subject == widget.subjectId && c.kind == widget.kind)
        .toList();
    final depts = all.map((c) => c.dept ?? '').where((d) => d.isNotEmpty).toSet().toList()..sort();
    final list = _dept == null ? all : all.where((c) => c.dept == _dept).toList();

    final byWeek = <int, List<ClassItem>>{};
    for (final c in list) {
      byWeek.putIfAbsent(c.week, () => []).add(c);
    }
    // subject-specific + phase-wide notices for the weeks shown
    final evByWeek = <int, List<EventItem>>{};
    if (widget.kind == 'lecture' || widget.kind == 'dissection') {
      for (final e in st.data!.events) {
        final related = e.subjects.contains(widget.subjectId);
        if (!related || e.type == 'holiday') continue;
        for (var w = e.week; w <= e.weekTo; w++) {
          evByWeek.putIfAbsent(w, () => []).add(e);
        }
      }
    }
    final weeks = {...byWeek.keys, ...evByWeek.keys}.toList()..sort();
    final today = dateOnly(DateTime.now());
    final curWeek = pl.weekOf(today);

    int? lastQ;
    final children = <Widget>[];
    if (depts.length > 1) {
      children.add(SizedBox(
        height: 44,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
                label: const Text('All'),
                selected: _dept == null,
                onSelected: (_) => setState(() => _dept = null)),
          ),
          for (final d in depts)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                  label: Text(d),
                  selected: _dept == d,
                  onSelected: (_) => setState(() => _dept = d)),
            ),
        ]),
      ));
    }
    for (final w in weeks) {
      final q = w >= 53 ? 5 + ((w - 53) ~/ 13) : ((w - 1) ~/ 13);
      if (q != lastQ) {
        lastQ = q;
        children.add(Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(quarterLabel(w).toUpperCase(),
              style: inter(12, FontWeight.w700, p.primary, ls: 0.6)),
        ));
      }
      final items = [...(byWeek[w] ?? const <ClassItem>[])];
      final evs = evByWeek[w] ?? const <EventItem>[];
      items.sort((a, b) {
        final d = (a.dow ?? 9).compareTo(b.dow ?? 9);
        return d != 0 ? d : (a.label ?? '').compareTo(b.label ?? '');
      });
      children.add(Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: w == curWeek ? p.primary : p.outlineVar, width: w == curWeek ? 1.5 : 1),
        ),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            key: PageStorageKey('${widget.subjectId}-${widget.kind}-$_dept-$w'),
            initiallyExpanded: w == curWeek,
            shape: const Border(),
            collapsedShape: const Border(),
            tilePadding: const EdgeInsets.symmetric(horizontal: 16),
            childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
            title: Row(children: [
              Text(weekTitle(w), style: poppins(14, FontWeight.w600, p.onSurface)),
              if (w == curWeek) ...[
                const SizedBox(width: 8),
                Badge2('This week', bg: p.primaryC, fg: p.onPrimaryC),
              ],
              if (evs.any((e) => e.isExam)) ...[
                const SizedBox(width: 8),
                const ExamBadge('Exam'),
              ],
            ]),
            subtitle: Text(
              [
                fmtRange(pl.weekStart(w), pl.weekEnd(w)),
                if (items.isNotEmpty) items.first.title else if (evs.isNotEmpty) evs.first.title,
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: inter(12, FontWeight.w400, p.onVar),
            ),
            children: [
              for (final e in evs) EventBanner(e, compact: true),
              for (final c in items)
                ClassCard(c,
                    dateLabel: c.dow != null ? fmtShort(pl.classDate(c)) : null),
            ],
          ),
        ),
      ));
    }
    if (weeks.isEmpty) {
      children.add(const InfoState(
          icon: Icons.inbox_outlined, title: 'Nothing here yet', text: 'No lessons found.'));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: children,
    );
  }
}

class _InfoTab extends StatelessWidget {
  final List<NoteItem> notes;
  const _InfoTab({required this.notes});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        for (final n in notes)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.outlineVar),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(n.title, style: poppins(15, FontWeight.w600, p.onSurface)),
              const SizedBox(height: 8),
              for (final l in n.lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(l.replaceAll('●', '•'),
                      style: inter(13, FontWeight.w400, p.onVar, height: 1.45)),
                ),
            ]),
          ),
      ],
    );
  }
}
