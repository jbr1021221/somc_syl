import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state.dart';
import '../theme.dart';
import 'subject_detail.dart';

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final data = st.data!;
    final p = context.pal;
    final total = <String, int>{};
    final done = <String, int>{};
    for (final c in data.classes) {
      total[c.subject] = (total[c.subject] ?? 0) + 1;
      if (st.isDone(c.id)) done[c.subject] = (done[c.subject] ?? 0) + 1;
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Text('Subjects', style: poppins(24, FontWeight.w600, p.onSurface)),
        const SizedBox(height: 4),
        Text('Tap a subject to see its full syllabus, week by week.',
            style: inter(13, FontWeight.w400, p.onVar)),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.05,
          children: [
            for (final id in data.subjects)
              _SubjectCard(
                id: id,
                total: total[id] ?? 0,
                done: done[id] ?? 0,
              ),
          ],
        ),
      ],
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final String id;
  final int total, done;
  const _SubjectCard({required this.id, required this.total, required this.done});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = subjectStyle(context, id);
    final frac = total == 0 ? 0.0 : done / total;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => SubjectDetailScreen(subjectId: id))),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.outlineVar),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: s.container, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.menu_book_outlined, color: s.fg, size: 22),
          ),
          const Spacer(),
          Text(kSubjectNames[id] ?? id,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: poppins(14, FontWeight.w600, p.onSurface, height: 1.25)),
          const SizedBox(height: 4),
          Text('$total lessons · $done done',
              style: inter(11, FontWeight.w500, p.onVar)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: frac,
              minHeight: 6,
              color: s.fg,
              backgroundColor: s.container,
            ),
          ),
        ]),
      ),
    );
  }
}
