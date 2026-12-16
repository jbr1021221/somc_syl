import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/calendar.dart';
import 'screens/exams.dart';
import 'screens/home.dart';
import 'screens/onboarding.dart';
import 'screens/search.dart';
import 'screens/settings.dart';
import 'screens/subjects.dart';
import 'screens/week.dart';
import 'state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ChangeNotifierProvider(
    create: (_) => AppState()..init(),
    child: const SomcApp(),
  ));
}

class SomcApp extends StatelessWidget {
  const SomcApp({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    return MaterialApp(
      title: 'SOMC Planner',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: st.themeMode,
      home: !st.ready
          ? const _Splash()
          : st.phase == null
              ? const OnboardingScreen()
              : const Shell(),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
}

class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final p = context.pal;
    const titles = ['Today', 'Week', 'Subjects', 'Exams', 'Calendar'];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: p.primary, borderRadius: BorderRadius.circular(10)),
            child: Icon(Icons.medical_services_outlined, size: 18, color: p.onPrimary),
          ),
          const SizedBox(width: 10),
          Text('SOMC Planner', style: poppins(18, FontWeight.w600, p.primary)),
        ]),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const SearchScreen())),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: IndexedStack(
        index: st.tab,
        children: const [
          HomeScreen(),
          WeekScreen(),
          SubjectsScreen(),
          ExamsScreen(),
          CalendarScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: st.tab,
        onDestinationSelected: st.setTab,
        destinations: [
          for (final e in const [
            [Icons.today_outlined, Icons.today],
            [Icons.calendar_view_week_outlined, Icons.calendar_view_week],
            [Icons.menu_book_outlined, Icons.menu_book],
            [Icons.assignment_outlined, Icons.assignment],
            [Icons.calendar_month_outlined, Icons.calendar_month],
          ].asMap().entries)
            NavigationDestination(
              icon: Icon(e.value[0]),
              selectedIcon: Icon(e.value[1]),
              label: titles[e.key],
            ),
        ],
      ),
    );
  }
}
