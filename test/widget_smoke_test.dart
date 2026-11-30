// Smoke tests: the app launches on the login screen, the demo button opens
// the full app with the banner, and all 5 tabs render. This catches crashes
// on startup — the most common first-build failure — without testing every
// pixel.
//
// NOTE: widget tests run with mock SharedPreferences, so AppState.load()
// finishes with no saved data and no session — the login screen shows.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:self_improvement_app/main.dart';
import 'package:self_improvement_app/services/auth_service.dart';
import 'package:self_improvement_app/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The app with in-memory auth stores: the real secure-storage channel has
// no test mock, so its session-restore read never returns and the app stays
// on the loading spinner forever (pumpAndSettle times out).
Widget _testApp() => SelfImprovementApp(
      state: AppState(
        auth: AuthService(
          tokens: MemoryTokenStore(),
          accounts: MemoryAccountStore(),
        ),
      ),
    );

Future<void> _enterDemo(WidgetTester tester) async {
  await tester.pumpWidget(_testApp());
  await tester.pumpAndSettle();
  expect(find.text('Try the demo — no password needed'), findsOneWidget);
  await tester.tap(find.text('Try the demo — no password needed'));
  await tester.pumpAndSettle();
  expect(find.textContaining('DEMO MODE'), findsOneWidget);
}

void main() {
  setUpAll(() {
    // SharedPreferences needs mock values in widget tests, or
    // getInstance() throws and the app never leaves the loading screen.
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('app launches on the login screen', (tester) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    expect(find.text('Self-Improvement'), findsOneWidget);
    expect(find.text('Try the demo — no password needed'), findsOneWidget);
    // The taller hero card pushes the sign-in form below the fold in the
    // short test viewport, past the list's cache, so it is not built yet.
    // Drag the list up to bring it into view. (scrollUntilVisible cannot
    // be used here: the two TextFields each contain their own Scrollable,
    // so its default scrollable lookup finds too many.)
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('demo opens Today with the 5 habits and all 5 tabs',
      (tester) async {
    await _enterDemo(tester);

    // The habit list is scrollable and the test viewport is short, so
    // cards below the fold are not built until scrolled to. Check them
    // in list order (Wake, Gym, Water, Study, Sleep): scrollUntilVisible
    // only scrolls down, so a card scrolled past can never be found.
    await tester.scrollUntilVisible(find.text('Wake up early'), 200);
    expect(find.text('Wake up early'), findsOneWidget);
    expect(find.text('Gym'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Drink water'), 200);
    expect(find.text('Drink water'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Study'), 200);
    expect(find.text('Study'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Sleep on time'), 200);
    expect(find.text('Sleep on time'), findsOneWidget);

    // All 5 tabs exist. Settings lives behind the gear icon in the
    // header (mockup layout), not as a sixth tab.
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Plan AI'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Ranks'), findsOneWidget);
    expect(find.text('Chat'), findsOneWidget);
    // The gear lives in the greeting header, which scrolled out of view
    // while checking the habits - scroll back up to it (negative delta).
    await tester.scrollUntilVisible(find.byIcon(Icons.settings), -200);
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    // SectionTitle renders its text uppercased.
    expect(find.text('XP RATES - OWNER DECIDES'), findsOneWidget);
    // Demo mode shows "Exit demo" (not "Sign out") at the bottom.
    await tester.scrollUntilVisible(find.text('Exit demo'), 200);
    expect(find.text('Exit demo'), findsOneWidget);
  });

  testWidgets('tapping Plan AI opens the planner', (tester) async {
    await _enterDemo(tester);

    await tester.tap(find.text('Plan AI'));
    await tester.pumpAndSettle();
    expect(find.text('Build my plan'), findsOneWidget);
  });

  testWidgets('tapping Progress opens the chart and orbit recap',
      (tester) async {
    await _enterDemo(tester);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    // The recap sections sit below the chart in a scrollable column.
    // Check them top-to-bottom (orbit, yesterday, top time):
    // scrollUntilVisible only scrolls down.
    await tester.scrollUntilVisible(find.text('Your week in orbit'), 200);
    expect(find.text('Your week in orbit'), findsOneWidget);
    // SectionTitle renders its text uppercased.
    await tester.scrollUntilVisible(find.text("YESTERDAY'S RECAP"), 200);
    // scrollUntilVisible can return with the sliver layout one frame
    // stale (the next title still reports its pre-scroll position), so
    // let it settle before the next scroll - otherwise the drag loop
    // overshoots a title that is already on screen.
    await tester.pumpAndSettle();
    expect(find.text("YESTERDAY'S RECAP"), findsOneWidget);
    await tester.scrollUntilVisible(find.text('YOUR TOP TIME TODAY'), 200);
    expect(find.text('YOUR TOP TIME TODAY'), findsOneWidget);
  });

  testWidgets('tapping Ranks opens the leaderboard', (tester) async {
    await _enterDemo(tester);

    await tester.tap(find.text('Ranks'));
    await tester.pumpAndSettle();
    expect(find.text('Leaderboard'), findsOneWidget);
    // SectionTitle renders its text uppercased.
    expect(find.text('YOUR FRIENDS GROUP'), findsOneWidget);
    // "How XP works" sits below the board, past the fold.
    await tester.scrollUntilVisible(find.text('How XP works'), 200);
    expect(find.text('How XP works'), findsOneWidget);
  });

  testWidgets('tapping Chat opens the Gym Crew chat', (tester) async {
    await _enterDemo(tester);

    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();
    expect(find.text('Gym Crew · 4 PM Squad'), findsOneWidget);
    expect(find.text('Ask: pre-workout food?'), findsOneWidget);
    expect(find.text('Ask: leg day tips?'), findsOneWidget);
  });

  testWidgets('demo mode is read-only: finishing a timer does not save',
      (tester) async {
    await _enterDemo(tester);

    // In demo mode the gym session for today is already seeded as done,
    // so the gym card shows a done badge instead of a start button - the
    // Study timer is the one that can start. A running timer ticks every
    // second, so pumpAndSettle would never settle — pump manually instead.
    // scrollUntilVisible (not ensureVisible) builds the card first: the
    // Study card sits below the fold and ListView builds it lazily.
    await tester.scrollUntilVisible(find.text('Start timer'), 200);
    await tester.pump();
    await tester.tap(find.text('Start timer').first);
    await tester.pump();
    // Focus-lock ask is inline in the study card: choose "On - allow them".
    await tester.tap(find.text('On - allow them'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    // Starting the timer expands the study card, pushing Finish below
    // the fold under the floating tab bar - drag it up above the tab
    // bar first, as a real user would, or the tap lands on the tab bar.
    // (scrollUntilVisible cannot do this: the button is inside the
    // viewport already, so ensureVisible does not scroll it clear of
    // the overlay. Timed pumps, not pumpAndSettle - the running timer
    // ticks every second so pumpAndSettle would never settle.)
    for (var i = 0; i < 10; i++) {
      final y = tester.getTopLeft(find.text('Finish & check in')).dy;
      if (y < 500) break;
      await tester.drag(find.byType(ListView).first, const Offset(0, -100));
      await tester.pump(const Duration(milliseconds: 500));
    }
    await tester.tap(find.text('Finish & check in'));
    // The start showed its own SnackBar, so the finish message queues
    // behind it and only appears about 5s after the Finish tap. Pump
    // in 1s steps, not one big jump: the queued bar is only inserted
    // once the first bar's exit animation gets frames to run.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.textContaining('Demo mode'), findsWidgets);
  });
}
