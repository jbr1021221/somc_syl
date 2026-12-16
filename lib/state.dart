import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'planner.dart';
import 'util.dart';

/// Academic Week 1 of the 2026 planner starts on Saturday 27 Dec 2025.
/// (Calibrated from the Phase IV integrated-teaching dates: Thursdays from 01.01.26.)
final DateTime kDefaultWeekOne = DateTime(2025, 12, 27);

class AppState extends ChangeNotifier {
  SharedPreferences? _p;
  bool ready = false;
  int? phase;
  PhaseData? data;
  Planner? planner;
  DateTime weekOne = kDefaultWeekOne;
  ThemeMode themeMode = ThemeMode.system;
  Set<String> done = {};

  /// Tab index requested from a child screen (e.g. "open Week tab on week N").
  int tab = 0;
  int? requestedWeek;

  Future<void> init() async {
    _p = await SharedPreferences.getInstance();
    final tm = _p!.getString('theme') ?? 'system';
    themeMode = tm == 'dark'
        ? ThemeMode.dark
        : tm == 'light'
            ? ThemeMode.light
            : ThemeMode.system;
    final w1 = _p!.getString('weekOne');
    if (w1 != null) weekOne = DateTime.tryParse(w1) ?? kDefaultWeekOne;
    done = (_p!.getStringList('done') ?? const []).toSet();
    final ph = _p!.getInt('phase');
    if (ph != null) {
      await _loadPhase(ph);
    }
    ready = true;
    notifyListeners();
  }

  Future<void> _loadPhase(int ph) async {
    final raw = await rootBundle.loadString('assets/data/phase$ph.json');
    data = PhaseData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    phase = ph;
    planner = Planner(data!, weekOne);
  }

  Future<void> setPhase(int ph) async {
    await _loadPhase(ph);
    await _p?.setInt('phase', ph);
    tab = 0;
    notifyListeners();
  }

  Future<void> setWeekOne(DateTime d) async {
    // snap to the Saturday on or before the chosen date
    var x = dateOnly(d);
    x = addDays(x, -dowOf(x));
    weekOne = x;
    if (data != null) planner = Planner(data!, weekOne);
    await _p?.setString('weekOne', weekOne.toIso8601String());
    notifyListeners();
  }

  Future<void> resetWeekOne() async {
    await setWeekOne(kDefaultWeekOne);
  }

  Future<void> setTheme(ThemeMode m) async {
    themeMode = m;
    await _p?.setString('theme', m == ThemeMode.dark ? 'dark' : m == ThemeMode.light ? 'light' : 'system');
    notifyListeners();
  }

  bool isDone(String id) => done.contains(id);

  Future<void> toggleDone(String id) async {
    if (!done.remove(id)) done.add(id);
    await _p?.setStringList('done', done.toList());
    notifyListeners();
  }

  Future<void> clearProgress() async {
    done.clear();
    await _p?.setStringList('done', <String>[]);
    notifyListeners();
  }

  void openWeek(int w) {
    requestedWeek = w;
    tab = 1;
    notifyListeners();
  }

  void setTab(int i) {
    tab = i;
    notifyListeners();
  }
}
