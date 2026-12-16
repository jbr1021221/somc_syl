import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state.dart';
import '../theme.dart';
import '../util.dart';
import 'onboarding.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final p = context.pal;
    const roman = ['I', 'II', 'III', 'IV'];
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          _group(context, 'Phase', [
            ListTile(
              leading: const Icon(Icons.school_outlined),
              title: Text('Phase ${roman[(st.phase ?? 1) - 1]}'),
              subtitle: const Text('Tap to change phase'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const OnboardingScreen(changing: true))),
            ),
          ]),
          _group(context, 'Appearance', [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto)),
                  ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
                ],
                selected: {st.themeMode},
                onSelectionChanged: (s) => st.setTheme(s.first),
              ),
            ),
          ]),
          _group(context, 'Calendar', [
            ListTile(
              leading: const Icon(Icons.event_outlined),
              title: const Text('Week 1 starts on'),
              subtitle: Text(fmtLong(st.weekOne)),
              trailing: const Icon(Icons.edit_calendar_outlined),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: st.weekOne,
                  firstDate: DateTime(2025, 6, 1),
                  lastDate: DateTime(2027, 6, 30),
                  helpText: 'Pick the first day of Week 1 (snaps to Saturday)',
                );
                if (d != null) await st.setWeekOne(d);
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                'The PDFs number weeks 1–52 but give dates only for holidays. Week 1 is set to '
                'Saturday 27 Dec 2025 so that Thursday 1 Jan 2026 (the first Phase IV integrated '
                'class) falls in Week 1. If your department\'s calendar is shifted, change it here.',
                style: inter(12, FontWeight.w400, p.onVar, height: 1.45),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.restart_alt),
              title: const Text('Reset to default'),
              onTap: st.resetWeekOne,
            ),
          ]),
          _group(context, 'Progress', [
            ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: Text('${st.done.length} lessons marked as done'),
              subtitle: const Text('Clear all completion marks'),
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Clear progress?'),
                    content: const Text('This removes all "done" marks on this device.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
                    ],
                  ),
                );
                if (ok == true) await st.clearProgress();
              },
            ),
          ]),
          _group(context, 'About', [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'SOMC Planner · offline\n\n'
                'Content comes from the Sylhet MAG Osmani Medical College "Academic Calendar & '
                'Lesson Planner 2026" (Phases I–IV, MBBS curriculum 2021). Topics are shown exactly as '
                'written in the planner. Where several topics share a week, the day each topic falls on '
                'is inferred from the order of the class slots and marked as approximate.\n\n'
                'Always confirm changes with your department or the Medical Education Unit.',
                style: inter(13, FontWeight.w400, p.onVar, height: 1.5),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _group(BuildContext context, String title, List<Widget> children) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title.toUpperCase(),
              style: inter(12, FontWeight.w700, p.primary, ls: 0.6)),
        ),
        Container(
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.outlineVar),
          ),
          child: Column(children: children),
        ),
      ]),
    );
  }
}
