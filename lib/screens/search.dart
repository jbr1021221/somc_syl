import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets.dart';
import 'subject_detail.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctl = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final pl = st.planner!;
    final p = context.pal;
    final q = _q.trim().toLowerCase();

    final subjects = q.length < 2
        ? <String>[]
        : st.data!.subjects.where((s) => (kSubjectNames[s] ?? s).toLowerCase().contains(q)).toList();
    final exams = q.length < 2
        ? <ExamEntry>[]
        : pl.exams().where((e) => '${e.title} ${e.covered ?? ''}'.toLowerCase().contains(q)).take(12).toList();
    final topics = pl.searchClasses(q);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _ctl,
          autofocus: true,
          onChanged: (v) => setState(() => _q = v),
          style: inter(16, FontWeight.w400, p.onSurface),
          decoration: InputDecoration(
            hintText: 'Search topics, subjects, exams',
            hintStyle: inter(16, FontWeight.w400, p.outline),
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (_q.isNotEmpty)
            IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  _ctl.clear();
                  setState(() => _q = '');
                }),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          if (q.length < 2)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: InfoState(
                  icon: Icons.search,
                  title: 'Find any topic',
                  text: 'Type at least two letters, e.g. "cardiac", "TB" or "Card Final".'),
            ),
          if (q.length >= 2 && subjects.isEmpty && exams.isEmpty && topics.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: InfoState(
                  icon: Icons.search_off,
                  title: 'No results',
                  text: 'Try a shorter or different keyword.'),
            ),
          if (subjects.isNotEmpty) ...[
            SectionHeader('Subjects'),
            for (final s in subjects)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: SubjectChip(s),
                title: Text(kSubjectNames[s] ?? s),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => SubjectDetailScreen(subjectId: s))),
              ),
          ],
          if (exams.isNotEmpty) ...[
            SectionHeader('Exams'),
            for (final e in exams)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(e.title, style: inter(14, FontWeight.w600, p.onSurface)),
                subtitle: Text('${e.kindLabel} · ${e.dateLabel}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).pop();
                  st.openWeek(pl.weekOf(e.start));
                },
              ),
          ],
          if (topics.isNotEmpty) ...[
            SectionHeader('Topics',
                trailing: Text('${topics.length}${topics.length >= 80 ? '+' : ''}',
                    style: inter(12, FontWeight.w600, p.onVar))),
            for (final c in topics)
              ClassCard(c,
                  dateLabel: '${weekTitle(c.week)}${c.dow != null ? ' · ${fmtShort(pl.classDate(c))}' : ''}'),
          ],
        ],
      ),
    );
  }
}
