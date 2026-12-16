import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets.dart';

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key});
  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  String _f = 'all';
  bool _showPast = false;

  static const _filters = {
    'all': 'All',
    'item': 'Item exam',
    'cardfinal': 'Card Final',
    'term': 'Term exam',
    'professional': 'Professional',
  };

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final pl = st.planner!;
    final p = context.pal;
    final today = dateOnly(DateTime.now());
    final all = pl.exams().where((e) => _f == 'all' || e.kind == _f).toList();
    final upcoming = all.where((e) => !e.end.isBefore(today)).toList();
    final past = all.where((e) => e.end.isBefore(today)).toList().reversed.toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Text('Exams & Class Tests', style: poppins(24, FontWeight.w600, p.onSurface)),
        const SizedBox(height: 4),
        Text('Item exams, Card Finals, Term and Professional exams from the planner.',
            style: inter(13, FontWeight.w400, p.onVar)),
        const SizedBox(height: 14),
        SizedBox(
          height: 40,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final e in _filters.entries)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(e.value),
                  selected: _f == e.key,
                  onSelected: (_) => setState(() => _f = e.key),
                ),
              ),
          ]),
        ),
        SectionHeader('Upcoming'),
        if (upcoming.isEmpty)
          const InfoState(
              icon: Icons.assignment_turned_in_outlined,
              title: 'No upcoming exams',
              text: 'Nothing matches this filter after today.'),
        for (final e in upcoming) _ExamCard(e: e, today: today),
        if (past.isNotEmpty) ...[
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _showPast = !_showPast),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(children: [
                Text('Past exams', style: poppins(16, FontWeight.w600, p.onSurface)),
                const SizedBox(width: 8),
                Badge2('${past.length}', bg: p.low, fg: p.onVar),
                const Spacer(),
                Icon(_showPast ? Icons.expand_less : Icons.expand_more, color: p.onVar),
              ]),
            ),
          ),
          if (_showPast)
            for (final e in past) _ExamCard(e: e, today: today, past: true),
        ],
      ],
    );
  }
}

class _ExamCard extends StatelessWidget {
  final ExamEntry e;
  final DateTime today;
  final bool past;
  const _ExamCard({required this.e, required this.today, this.past = false});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final st = context.read<AppState>();
    final days = daysBetween(today, e.start);
    final ongoing = !past && days <= 0;
    return Opacity(
      opacity: past ? 0.7 : 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => st.openWeek(st.planner!.weekOf(e.start)),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.outlineVar),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Wrap(spacing: 6, runSpacing: 4, children: [
                  if (e.subjects.length >= 4)
                    Badge2('All subjects', bg: p.low, fg: p.onVar)
                  else
                    for (final s in e.subjects.take(3)) SubjectChip(s, small: true),
                  ExamBadge(e.kindLabel),
                ]),
              ),
              const SizedBox(width: 8),
              Text(past ? 'Done' : (ongoing ? 'This week' : countdown(days)),
                  style: inter(12, FontWeight.w700, past ? p.onVar : p.tertiary)),
            ]),
            const SizedBox(height: 10),
            Text(e.title, style: poppins(15, FontWeight.w600, p.onSurface, height: 1.3)),
            if (e.covered != null) ...[
              const SizedBox(height: 4),
              Text('Covered: ${e.covered}', style: inter(13, FontWeight.w400, p.onVar, height: 1.4)),
            ],
            const SizedBox(height: 8),
            Row(children: [
              Icon(Icons.event, size: 14, color: p.outline),
              const SizedBox(width: 6),
              Text('${e.dateLabel} · Week ${st.planner!.weekOf(e.start)}',
                  style: inter(12, FontWeight.w500, p.outline)),
            ]),
          ]),
        ),
      ),
    );
  }
}
