import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state.dart';
import '../theme.dart';

const _phases = <int, List<String>>{
  1: ['Anatomy', 'Physiology', 'Biochemistry'],
  2: ['Pharmacology', 'Forensic Medicine & Toxicology', 'Pathology', 'Microbiology', 'Medicine & Allied', 'Surgery & Allied'],
  3: ['Pathology', 'Microbiology', 'Community Medicine', 'Medicine & Allied', 'Surgery & Allied', 'Obstetrics & Gynaecology'],
  4: ['Medicine & Allied', 'Surgery & Allied', 'Obstetrics & Gynaecology'],
};
const _exam = {1: '1st Professional', 2: '2nd Professional', 3: '3rd Professional', 4: 'Final Professional'};
const _roman = {1: 'I', 2: 'II', 3: 'III', 4: 'IV'};

class OnboardingScreen extends StatelessWidget {
  final bool changing;
  const OnboardingScreen({super.key, this.changing = false});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final st = context.read<AppState>();
    return Scaffold(
      appBar: changing ? AppBar(title: const Text('Change phase')) : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (!changing) ...[
              const SizedBox(height: 16),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: p.primary, borderRadius: BorderRadius.circular(16)),
                child: Icon(Icons.medical_services_outlined, color: p.onPrimary, size: 30),
              ),
              const SizedBox(height: 20),
              Text('SOMC Planner', style: poppins(28, FontWeight.w700, p.onSurface)),
              const SizedBox(height: 6),
              Text('Sylhet MAG Osmani Medical College\nAcademic Calendar & Lesson Planner 2026',
                  style: inter(14, FontWeight.w400, p.onVar, height: 1.5)),
              const SizedBox(height: 28),
            ],
            Text('Select your phase', style: poppins(20, FontWeight.w600, p.onSurface)),
            const SizedBox(height: 4),
            Text('You can change this later in Settings.',
                style: inter(13, FontWeight.w400, p.onVar)),
            const SizedBox(height: 16),
            for (final e in _phases.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    await st.setPhase(e.key);
                    if (changing && context.mounted) Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: p.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: st.phase == e.key ? p.primary : p.outlineVar,
                          width: st.phase == e.key ? 2 : 1),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                              color: p.secC, borderRadius: BorderRadius.circular(999)),
                          child: Text('Phase ${_roman[e.key]}',
                              style: inter(12, FontWeight.w700, p.onSecC)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text('${_exam[e.key]} MBBS',
                              style: poppins(16, FontWeight.w600, p.onSurface)),
                        ),
                        Icon(Icons.chevron_right, color: p.outline),
                      ]),
                      const SizedBox(height: 10),
                      Wrap(spacing: 6, runSpacing: 6, children: [
                        for (final s in e.value)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                                color: p.low, borderRadius: BorderRadius.circular(999)),
                            child: Text(s, style: inter(12, FontWeight.w500, p.onVar)),
                          ),
                      ]),
                    ]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
