import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hana_kiyotaka_study_os/main.dart';
import 'package:hana_kiyotaka_study_os/screens/root_shell.dart';
import 'package:hana_kiyotaka_study_os/state/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('onboarding flows into the shell and every tab builds', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const HanaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enter Study OS'));
    await tester.pumpAndSettle();

    expect(find.byType(RootShell), findsOneWidget);

    for (final label in ['Targets', 'Calendar', 'Focus', 'Stats']) {
      final finder = find.text(label);
      expect(finder, findsWidgets, reason: 'Missing navigation item $label');
      await tester.tap(finder.first);
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
    }

    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });
}
