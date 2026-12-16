import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../day_body.dart';
import '../state.dart';
import '../theme.dart';
import '../util.dart';

class DayDetailScreen extends StatefulWidget {
  final DateTime date;
  const DayDetailScreen({super.key, required this.date});
  @override
  State<DayDetailScreen> createState() => _DayDetailScreenState();
}

class _DayDetailScreenState extends State<DayDetailScreen> {
  late DateTime _d = dateOnly(widget.date);

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final pl = st.planner!;
    final p = context.pal;
    final w = pl.weekOf(_d);
    return Scaffold(
      appBar: AppBar(
        title: Text(fmtShort(_d)),
        actions: [
          IconButton(
              tooltip: 'Previous day',
              icon: const Icon(Icons.chevron_left),
              onPressed: () => setState(() => _d = addDays(_d, -1))),
          IconButton(
              tooltip: 'Next day',
              icon: const Icon(Icons.chevron_right),
              onPressed: () => setState(() => _d = addDays(_d, 1))),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Text(fmtLong(_d), style: poppins(22, FontWeight.w600, p.onSurface, height: 1.3)),
          const SizedBox(height: 4),
          Text(pl.inRange(w) ? '${weekTitle(w)} · ${quarterLabel(w)}' : 'Outside the academic plan',
              style: inter(13, FontWeight.w500, p.onVar)),
          const SizedBox(height: 16),
          ...buildDayBody(context, pl, _d, weekTopicLimit: 40),
        ],
      ),
    );
  }
}
