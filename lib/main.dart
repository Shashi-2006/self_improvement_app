// ─────────────────────────────────────────────────────────────────────────────
// SELF-IMPROVEMENT APP — v1.0.0 (Full v1)
//
// The idea: turn a good habit into a hobby, like brushing teeth — at the set
// time the app gets you into the mood to start, so you don't skip it just
// because you're lazy. Use the phone to get AWAY from the phone.
//
// WHAT THIS FILE DOES: it is the front door. It creates the AppState, loads
// the saved data, restores the session, and shows one of two things:
//   * the login screen (with the "Try the demo" button), or
//   * the 5 tabs: Today · Plan AI · Progress · Ranks · Chat (the mockup's
//     tab bar — Chat is its own tab, not hidden inside Ranks).
// In Demo Mode an amber banner stays visible at the top of every tab.
//
// The top of the app is the mockup's status bar: live clock on the left,
// the sun/moon theme toggle pill, then 5G and battery on the right.
// Settings opens from the gear icon next to the avatar on Today, and
// sign-out lives inside Settings.
//
// HOW TO READ THIS PROJECT (for Shashwat — Dart beginner notes):
//  * lib/models/      — plain data classes (Habit, WaterLog, ...)
//  * lib/services/    — the rules: XP maths, water cap, plan parsing,
//                       screen time, focus lock, Firebase interface,
//                       auth (local accounts + lockout + secure storage)
//  * lib/state/       — AppState: the one object that owns all data
//  * lib/screens/     — login + the 5 tabs (Settings opens from Today)
//  * lib/widgets/     — shared cards, glass buttons, chart, orbit recap
//  * lib/theme/       — light + dark themes, exact mockup tokens
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:async';

import 'package:flutter/material.dart';

import 'screens/chat_screen.dart';
import 'screens/login_screen.dart';
import 'screens/planner_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/ranks_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/today_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/glass.dart';
import 'widgets/loading_splash.dart';

void main() {
  runApp(const SelfImprovementApp());
}

class SelfImprovementApp extends StatefulWidget {
  /// Optional state injection — the real app always omits it and gets a
  /// default AppState. Widget tests pass one built with in-memory auth
  /// stores, because the real secure-storage channel has no test mock and
  /// its read would never return, leaving the app on the loading spinner.
  const SelfImprovementApp({super.key, AppState? state})
      : _injectedState = state;

  final AppState? _injectedState;

  @override
  State<SelfImprovementApp> createState() => _SelfImprovementAppState();
}

class _SelfImprovementAppState extends State<SelfImprovementApp> {
  late final AppState _state = widget._injectedState ?? AppState();
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    // Load saved data + restore the session, then rebuild. Until then the
    // loading spinner shows.
    _state.load();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // AnimatedBuilder rebuilds this widget whenever AppState calls
    // notifyListeners() — that is how the timer ticks and the theme flips.
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        if (!_state.loaded) {
          // Branded loading splash (same look as web/index.html) while the
          // saved data and session restore.
          return const MaterialApp(home: LoadingSplash());
        }
        final signedIn = _state.isSignedIn || _state.demoMode;
        return MaterialApp(
          title: 'Self-Improvement App',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          // The toggle in the status bar flips this; the choice is saved.
          themeMode: _state.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: signedIn
              ? _TabsScaffold(
                  state: _state,
                  tabIndex: _tabIndex,
                  onTabChanged: (index) => setState(() => _tabIndex = index),
                )
              : LoginScreen(state: _state),
        );
      },
    );
  }
}

/// The 5-tab scaffold, with the mockup's status bar on top and the floating
/// glass tab bar at the bottom. Settings lives behind the gear icon on
/// Today, not as a tab.
class _TabsScaffold extends StatelessWidget {
  const _TabsScaffold({
    required this.state,
    required this.tabIndex,
    required this.onTabChanged,
  });

  final AppState state;
  final int tabIndex;
  final ValueChanged<int> onTabChanged;

  void _openSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: SettingsScreen(state: state),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Scaffold(
      body: Container(
        decoration: AppTheme.pageBackground(context),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // ── Mockup status bar: clock · theme toggle · 5G + battery ──
              _StatusBar(state: state),
              // ── Demo Mode banner: always visible, on every tab ─────────
              if (state.demoMode)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  color: p.amber,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.visibility,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'DEMO MODE - sample data, read-only. '
                          'Nothing you do here is saved.',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: state.exitDemo,
                        child: const Text(
                          'Exit demo',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: Stack(
                  children: [
                    IndexedStack(
                      // IndexedStack keeps all 5 tabs alive, so the timer
                      // keeps ticking when you look at Progress and come
                      // back.
                      index: tabIndex,
                      children: [
                        TodayScreen(
                          state: state,
                          onOpenSettings: () => _openSettings(context),
                        ),
                        PlannerScreen(state: state),
                        ProgressScreen(state: state),
                        RanksScreen(state: state),
                        ChatScreen(state: state),
                      ],
                    ),
                    // ── Floating glass tab bar ──────────────────────────
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: GlassBar(
                        child: Row(
                          children: [
                            _TabButton(
                              icon: Icons.access_time,
                              label: 'Today',
                              selected: tabIndex == 0,
                              onTap: () => onTabChanged(0),
                            ),
                            _TabButton(
                              icon: Icons.auto_awesome,
                              label: 'Plan AI',
                              selected: tabIndex == 1,
                              onTap: () => onTabChanged(1),
                            ),
                            _TabButton(
                              icon: Icons.bar_chart,
                              label: 'Progress',
                              selected: tabIndex == 2,
                              onTap: () => onTabChanged(2),
                            ),
                            _TabButton(
                              icon: Icons.emoji_events,
                              label: 'Ranks',
                              selected: tabIndex == 3,
                              onTap: () => onTabChanged(3),
                            ),
                            _TabButton(
                              icon: Icons.chat_bubble_outline,
                              label: 'Chat',
                              selected: tabIndex == 4,
                              onTap: () => onTabChanged(4),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One tab in the glass bar: 21px icon over a 10.5px label. The active tab
/// gets the accent-soft pill background and accent text, like the mockup.
class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: selected ? p.accentSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 21,
                color: selected ? p.accentText : p.ink3,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? p.accentText : p.ink3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The mockup's status bar: live clock left, sun/moon toggle pill, then
/// 5G and battery right. The toggle is 64x30 with a 22px sliding knob.
class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 13, 20, 5),
      child: Row(
        children: [
          _ClockText(color: p.ink2),
          const Spacer(),
          _ThemeToggle(state: state),
          const SizedBox(width: 10),
          Text(
            '5G',
            style: AppTheme.mono(context, size: 11, color: p.ink3),
          ),
          const SizedBox(width: 6),
          Icon(Icons.battery_std, size: 18, color: p.ink3),
        ],
      ),
    );
  }
}

/// The live clock in the status bar, ticking every 20 seconds like the
/// mockup's clock.
class _ClockText extends StatefulWidget {
  const _ClockText({required this.color});

  final Color color;

  @override
  State<_ClockText> createState() => _ClockTextState();
}

class _ClockTextState extends State<_ClockText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 20),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final ampm = now.hour >= 12 ? 'PM' : 'AM';
    return Text(
      '$hour:$minute $ampm',
      style: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: widget.color,
      ),
    );
  }
}

/// The sun/moon pill toggle: 64x30, sliding 22px knob, remembered choice.
class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final isDark = state.isDarkMode;
    return GestureDetector(
      onTap: state.toggleTheme,
      child: Semantics(
        button: true,
        label: isDark
            ? 'Dark mode on - tap to switch to light mode'
            : 'Light mode on - tap to switch to dark mode',
        child: Container(
          width: 64,
          height: 30,
          decoration: BoxDecoration(
            color: p.toggleBg,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: p.lineStrong),
          ),
          child: Stack(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Icon(
                      Icons.wb_sunny,
                      size: 15,
                      color: isDark ? p.ink3 : p.amberStrong,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.nightlight_round,
                      size: 15,
                      color: isDark ? const Color(0xFFF5D78E) : p.ink3,
                    ),
                  ),
                ],
              ),
              AnimatedAlign(
                alignment:
                    isDark ? Alignment.centerRight : Alignment.centerLeft,
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeInOut,
                child: Container(
                  width: 22,
                  height: 22,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: p.knobBg,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
