import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:somc_planner/screens/week.dart';
import 'package:somc_planner/state.dart';
import 'package:somc_planner/theme.dart';

void main() {
  testWidgets('restoring a week keeps scroll and day expansion separate',
      (tester) async {
    final state = AppState();
    await tester.runAsync(() => state.setPhase(1));
    final bucket = PageStorageBucket();

    Future<void> showWeek() async {
      state.openWeek(1);
      await tester.pumpWidget(ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(
            body: PageStorage(bucket: bucket, child: const WeekScreen()),
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    await showWeek();
    final list = find.byType(ListView);
    await tester.drag(list, const Offset(0, -100));
    await tester.pumpAndSettle();
    final scroll = find.byType(Scrollable).first;
    final offset = tester.state<ScrollableState>(scroll).position.pixels;
    expect(offset, greaterThan(0));
    await tester.pumpWidget(const SizedBox());
    await showWeek();
    expect(tester.takeException(), isNull);
    expect(tester.state<ScrollableState>(scroll).position.pixels, offset);
    expect(find.byType(ExpansionTile), findsWidgets);
  });
}
