// TODAY — the home screen, laid out exactly like the mockup.
//
//  Greeting ("Hey Shashwat" + weekday + streak) → XP card → the amber
//  "Gym window is open" ask card → habit cards in mockup order (Wake, Gym,
//  Water, Study, Sleep) → spike prompt when one fires.
//
// The gym card holds the whole focus-lock flow inline (no dialogs, like
// the mockup): Start timer → "Do you want unproductive apps on or off?" →
// the 148px timer ring → Pause/Resume/Finish → mood chips after finishing
// → the unproductive-apps tray. The screen listens to AppState and never
// holds timer data itself; the only local state is UI state (which ask is
// showing, the selected water amount, the finished session's mood).

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/water_cap.dart';
import '../services/xp_calculator.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/glass.dart';

/// What the finished session looked like, kept so the mood chips can show
/// after Finish (the timer itself is already reset by then).
class _FinishedInfo {
  const _FinishedInfo({required this.elapsedSeconds, required this.earnedXp});

  final int elapsedSeconds;
  final int earnedXp;
}

class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    required this.state,
    required this.onOpenSettings,
  });

  final AppState state;
  final VoidCallback onOpenSettings;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  /// The gym-window ask card: 0 = showing, 1 = said yes, 2 = said no
  /// (streak-freeze note).
  int _askState = 0;

  /// The habit whose inline focus-lock ask is showing, if any.
  String? _focusAskHabitId;

  /// Finished sessions waiting for a mood tap, by habit id.
  final Map<String, _FinishedInfo> _finished = {};

  /// Moods already tapped, by habit id.
  final Map<String, String> _moods = {};

  AppState get state => widget.state;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final level = levelFor(state.totalXp);
    final gym = state.habits.firstWhere((h) => h.id == 'gym');
    final gymDone = _doneToday(gym);
    final showAsk = !gymDone && state.timerStatus == TimerStatus.idle;
    final ordered = _orderedHabits();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 110),
      children: [
        // ── Greeting: "Hey Shashwat" + weekday + streak + avatar ────────
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hey Shashwat',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_weekdayName(DateTime.now().weekday)} · '
                    'Day ${state.streakDays} of your streak',
                    style: TextStyle(fontSize: 12.5, color: p.ink2),
                  ),
                ],
              ),
            ),
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: p.amber,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                'S',
                style: TextStyle(
                  color: Color(0xFF231A02),
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Settings',
              icon: Icon(Icons.settings, color: p.ink2),
              onPressed: widget.onOpenSettings,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // ── XP card ─────────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(18, 17, 18, 17),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [p.heroA, p.heroB],
            ),
            border: Border.all(color: p.accentLine),
            borderRadius: BorderRadius.circular(22),
            boxShadow: p.cardShadow,
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text.rich(
                    TextSpan(
                      text: 'Level ${level.level} · ',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                      children: [
                        TextSpan(
                          text: levelName(level.level),
                          style: TextStyle(color: p.accentText),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${formatNumber(state.totalXp)} XP',
                    style: AppTheme.mono(context, size: 12.5),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              ThinProgress(
                value: level.xpIntoLevel / level.xpForNextLevel,
                color: p.accent,
                height: 9,
              ),
              const SizedBox(height: 9),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${level.xpForNextLevel - level.xpIntoLevel} XP to '
                    'Level ${level.level + 1}',
                    style: TextStyle(fontSize: 12, color: p.ink2),
                  ),
                  Text(
                    '🔥 ${state.streakDays}-day streak',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: p.amberStrong,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // ── "Gym window is open" ask card ───────────────────────────────
        if (showAsk && _askState != 1) ...[
          const SectionTitle('Right now'),
          if (_askState == 0)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.amberBg,
                border: Border.all(color: p.amberLine),
                borderRadius: BorderRadius.circular(20),
                boxShadow: p.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gym window is open - '
                    '${_prettyTime(gym.windowStart)} to '
                    '${_prettyTime(gym.windowEnd)}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your session is ${_prettyTime(gym.preferredStart)} - '
                    '${_prettyTime(_addMinutes(gym.preferredStart, gym.targetMinutes))}. '
                    'Are you doing it today? Starting inside the window is '
                    'what counts, not starting on the dot.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: p.amberInk,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GlassButton(
                          label: "Yes, I'm in",
                          onPressed: () {
                            setState(() {
                              _askState = 1;
                              _focusAskHabitId = gym.id;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GhostButton(
                          label: 'Not today',
                          onPressed: () =>
                              setState(() => _askState = 2),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else if (_askState == 2)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.amberBg,
                border: Border.all(color: p.amberLine),
                borderRadius: BorderRadius.circular(20),
                boxShadow: p.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'No problem - streak freeze used',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'One missed day doesn\'t break anything. Your window '
                    'tomorrow is the same: '
                    '${_prettyTime(gym.windowStart)}-'
                    '${_prettyTime(gym.windowEnd)}. We\'ll check in then, '
                    'a little earlier.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: p.amberInk,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
        ],

        // ── Habit cards, in mockup order ─────────────────────────────────
        const SectionTitle('Today\'s habits'),
        for (final habit in ordered)
          _HabitCard(
            key: ValueKey(habit.id),
            state: state,
            habit: habit,
            showFocusAsk: _focusAskHabitId == habit.id,
            onShowFocusAsk: () =>
                setState(() => _focusAskHabitId = habit.id),
            onHideFocusAsk: () {
              if (_focusAskHabitId == habit.id) {
                setState(() => _focusAskHabitId = null);
              }
            },
            finished: _finished[habit.id],
            mood: _moods[habit.id],
            onFinished: (info) =>
                setState(() => _finished[habit.id] = info),
            onMood: (mood) {
              setState(() => _moods[habit.id] = mood);
              if (!state.demoMode) {
                state.logMood(habit.id, mood);
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(_moodReply(mood))),
              );
            },
          ),

        // ── Spike prompt ──────────────────────────────────────────────────
        if (state.spikePromptApp != null) ...[
          const SectionTitle('Quick question'),
          _SpikePromptCard(state: state, app: state.spikePromptApp!),
        ],
      ],
    );
  }

  /// Mockup order: Wake, Gym, Water, Study, Sleep.
  List<Habit> _orderedHabits() {
    const order = ['wake', 'gym', 'water', 'study', 'sleep'];
    final byId = {for (final h in state.habits) h.id: h};
    return [
      for (final id in order)
        if (byId.containsKey(id)) byId[id]!,
      for (final h in state.habits)
        if (!order.contains(h.id)) h,
    ];
  }

  bool _doneToday(Habit habit) {
    final today = _todayKey();
    if (habit.kind == HabitKind.checkIn) {
      return state.checkInToday(habit.id);
    }
    return state.sessions.any(
      (s) =>
          s.habitId == habit.id && s.completed && s.date == today,
    );
  }

  static String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  static String _weekdayName(int weekday) => const [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ][weekday - 1];

  static String _moodReply(String mood) => switch (mood) {
        'Great' => 'Logged: felt great. Same time tomorrow?',
        'Good' => 'Logged: good session. Consistency beats intensity.',
        'Tired' =>
          'Logged: tired but showed up - that\'s the day that counts most.',
        _ =>
          'Logged: tough one. Tomorrow\'s window stays the same; we go '
              'lighter if needed.',
      };
}

/// Pretty "4 PM" / "10:30 PM" from a "16:00" string.
String _prettyTime(String hhmm) {
  final parts = hhmm.split(':');
  var hour = int.parse(parts[0]);
  final minute = parts[1];
  final ampm = hour >= 12 ? 'PM' : 'AM';
  hour = hour % 12;
  if (hour == 0) hour = 12;
  return minute == '00' ? '$hour $ampm' : '$hour:$minute $ampm';
}

String _addMinutes(String hhmm, int minutes) {
  final parts = hhmm.split(':');
  final total = int.parse(parts[0]) * 60 + int.parse(parts[1]) + minutes;
  final h = (total ~/ 60) % 24;
  final m = total % 60;
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}

// ── One habit card ───────────────────────────────────────────────────────────

class _HabitCard extends StatefulWidget {
  const _HabitCard({
    super.key,
    required this.state,
    required this.habit,
    required this.showFocusAsk,
    required this.onShowFocusAsk,
    required this.onHideFocusAsk,
    required this.finished,
    required this.mood,
    required this.onFinished,
    required this.onMood,
  });

  final AppState state;
  final Habit habit;
  final bool showFocusAsk;
  final VoidCallback onShowFocusAsk;
  final VoidCallback onHideFocusAsk;
  final _FinishedInfo? finished;
  final String? mood;
  final ValueChanged<_FinishedInfo> onFinished;
  final ValueChanged<String> onMood;

  @override
  State<_HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<_HabitCard>
    with SingleTickerProviderStateMixin {
  // Created in initState, not lazily: a late final created on first access
  // would be built inside dispose() for cards never shaken, and creating
  // an AnimationController on a deactivated element throws.
  late final AnimationController _shakeController;
  int _waterMl = 250;
  WaterCapResult? _lastWaterResult;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
  }

  AppState get state => widget.state;
  Habit get habit => widget.habit;

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final doneToday = _doneToday();
    final isActiveTimer =
        state.timerStatus != TimerStatus.idle &&
        state.activeHabitId == habit.id;
    final (IconData icon, Color tint, Color iconColor) = _habitStyle();
    final xpLabel = switch (habit.kind) {
      HabitKind.timer =>
        '${state.xpRates.perHourFor(habit.id)} XP / hour',
      HabitKind.checkIn =>
        '${state.xpRates.perDayFor(habit.id)} XP / day',
      HabitKind.log =>
        '${state.xpRates.waterPer500ml} XP / 500 ml · max '
            '${state.xpRates.waterMaxPerDay}/day',
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
        decoration: BoxDecoration(
          color: p.surface,
          border: Border.all(
            color: doneToday && !isActiveTimer ? p.accentLine : p.line,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: p.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                HabitIconChip(
                  icon: icon,
                  tint: tint,
                  iconColor: iconColor,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(_subText(doneToday), style: TextStyle(
                        fontSize: 12,
                        color: p.ink2,
                      )),
                    ],
                  ),
                ),
                if ((doneToday || _waterGoalReached()) && !isActiveTimer)
                  _DoneBadge(label: _doneLabel(doneToday))
                else
                  XpChip(xpLabel),
              ],
            ),
            if (habit.id == 'gym') ...[
              _ZoneRow(),
              if (!isActiveTimer && !doneToday)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: GlassButton(
                          label: 'Start timer',
                          onPressed: widget.onShowFocusAsk,
                        ),
                      ),
                    ],
                  ),
                ),
              if (widget.showFocusAsk && !isActiveTimer && !doneToday)
                _FocusAskCard(
                  onOff: () => _beginTimer(focusLock: true),
                  onOn: () => _beginTimer(focusLock: false),
                ),
              if (isActiveTimer) ...[
                const SizedBox(height: 14),
                _TimerBlock(
                  state: state,
                  habit: habit,
                  shakeController: _shakeController,
                  onFinish: _finishTimer,
                ),
              ],
              _FocusAppsGrid(
                state: state,
                onBlockedTap: () {
                  _shakeController.forward(from: 0);
                },
              ),
              if (state.focusBlockedMessage != null) ...[
                const SizedBox(height: 9),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: p.dangerBg,
                    border: Border.all(color: p.dangerLine),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    state.focusBlockedMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: p.dangerInk,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ] else if (habit.id == 'water') ...[
              _WaterBody(
                state: state,
                habit: habit,
                selectedMl: _waterMl,
                onSelect: (ml) => setState(() => _waterMl = ml),
                lastResult: _lastWaterResult,
                onLog: (result) => setState(() => _lastWaterResult = result),
              ),
            ] else if (habit.kind == HabitKind.timer) ...[
              // Study: reminder + start, like the mockup's Study card.
              if (!isActiveTimer && !doneToday)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: GhostButton(
                          label: 'Remind me at 6:55 PM',
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Study timer opens at 7:00 PM - we\'ll '
                                  'nudge you at 6:55.',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GlassButton(
                          label: 'Start timer',
                          onPressed: widget.onShowFocusAsk,
                        ),
                      ),
                    ],
                  ),
                ),
              if (widget.showFocusAsk && !isActiveTimer && !doneToday)
                _FocusAskCard(
                  onOff: () => _beginTimer(focusLock: true),
                  onOn: () => _beginTimer(focusLock: false),
                ),
              if (isActiveTimer) ...[
                const SizedBox(height: 14),
                _TimerBlock(
                  state: state,
                  habit: habit,
                  shakeController: _shakeController,
                  onFinish: _finishTimer,
                ),
              ],
            ] else if (habit.kind == HabitKind.checkIn) ...[
              // Wake / Sleep: done badge, or a check-in button.
              if (!doneToday)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      if (habit.id == 'sleep')
                        Expanded(
                          child: GhostButton(
                            label: 'Wind-down at 10:15 PM',
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Wind-down starts 10:15 PM - screens '
                                    'dim, Gym Crew chat mutes itself.',
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      if (habit.id == 'sleep') const SizedBox(width: 8),
                      Expanded(
                        child: GlassButton(
                          label: 'Check in',
                          onPressed: () => _checkIn(context),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            // ── Mood chips, after a real finished session ──────────────
            if (widget.finished != null &&
                widget.finished!.elapsedSeconds > 0 &&
                widget.mood == null) ...[
              const SizedBox(height: 12),
              Text(
                'Session logged. How did it feel?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: p.ink2),
              ),
              const SizedBox(height: 8),
              Row(
                children: ['Great', 'Good', 'Tired', 'Tough'].map((m) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GhostButton(
                        label: m,
                        onPressed: () => widget.onMood(m),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  bool _waterGoalReached() {
    if (habit.id != 'water') return false;
    return state.waterDrunkTodayMl >= (habit.waterGoalMl ?? 5000);
  }

  String _doneLabel(bool doneToday) {
    if (habit.id == 'water') return 'Done ✓';
    if (habit.kind == HabitKind.checkIn) {
      return 'Done ✓ +${state.xpRates.perDayFor(habit.id)} XP';
    }
    if (widget.finished != null && widget.finished!.earnedXp > 0) {
      return 'Done ✓ +${widget.finished!.earnedXp} XP';
    }
    return 'Done ✓';
  }

  bool _doneToday() {
    final today = _TodayScreenState._todayKey();
    if (habit.kind == HabitKind.checkIn) {
      return state.checkInToday(habit.id);
    }
    return state.sessions.any(
      (s) => s.habitId == habit.id && s.completed && s.date == today,
    );
  }

  String _subText(bool doneToday) {
    switch (habit.id) {
      case 'gym':
        if (doneToday) {
          var text = 'Done today';
          if (widget.mood != null) {
            text += ' · mood: ${widget.mood!.toLowerCase()}';
          }
          return '$text · next session in your plan';
        }
        return '${_prettyTime(habit.preferredStart)}-'
            '${_prettyTime(_addMinutes(habit.preferredStart, habit.targetMinutes))} '
            '· inside ${_prettyTime(habit.windowStart)}-'
            '${_prettyTime(habit.windowEnd)} window · '
            '${habit.frequencyPerWeek}× this week';
      case 'water':
        return 'Every day · spread across the day';
      case 'study':
        return '1 hour · '
            '${_prettyTime(habit.preferredStart)}-'
            '${_prettyTime(_addMinutes(habit.preferredStart, habit.targetMinutes))} '
            '· after dinner';
      case 'sleep':
        return 'In bed by ${_prettyTime(habit.preferredStart)} '
            '· phone down at 10:15';
      case 'wake':
        return '${_prettyTime(habit.preferredStart)} · one check-in a day';
      default:
        return habit.kind == HabitKind.timer
            ? 'Window ${_prettyTime(habit.windowStart)}-'
                '${_prettyTime(habit.windowEnd)} · '
                '${habit.targetMinutes} min'
            : 'One check-in a day';
    }
  }

  (IconData, Color, Color) _habitStyle() {
    final p = AppTheme.paletteOf(context);
    switch (habit.id) {
      case 'gym':
        return (Icons.fitness_center, p.tintGreen, const Color(0xFF2FBF71));
      case 'wake':
        return (Icons.wb_sunny, p.tintAmber, const Color(0xFFD99A16));
      case 'water':
        return (Icons.water_drop, p.tintBlue, const Color(0xFF0E9BD8));
      case 'study':
        return (Icons.menu_book, p.tintViolet, const Color(0xFF9A7BFF));
      case 'sleep':
        return (Icons.nightlight_round, p.tintSky, const Color(0xFF4AA8E0));
      default:
        return (Icons.check_circle, p.tintGreen, p.accent);
    }
  }

  void _beginTimer({required bool focusLock}) {
    widget.onHideFocusAsk();
    state.startTimer(habit, focusLockChoice: focusLock);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          focusLock
              ? 'Focus lock ON · unproductive apps OFF this session'
              : 'Apps stay ON · timer running, no blocking',
        ),
      ),
    );
  }

  void _finishTimer() {
    final elapsed = state.elapsedSeconds;
    final earned = state.currentSessionXp;
    final saved = state.finishTimer(mood: null);
    widget.onFinished(
      _FinishedInfo(elapsedSeconds: elapsed, earnedXp: earned),
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            !saved
                ? state.demoBlockedMessage ??
                    'Demo mode - session not saved.'
                : earned > 0
                    ? 'Nice work! +$earned XP banked.'
                    : 'Stopped at 0:00 - 0 XP, nothing banked.',
          ),
        ),
      );
    }
  }

  void _checkIn(BuildContext context) {
    final saved = state.checkIn(habit.id);
    if (!saved && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state.demoBlockedMessage ?? 'Already checked in today.',
          ),
        ),
      );
    }
  }
}

/// "Done ✓ +40 XP" — the mockup's done badge on a finished habit card.
class _DoneBadge extends StatelessWidget {
  const _DoneBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Text(
      label,
      style: TextStyle(
        color: p.accentText,
        fontWeight: FontWeight.w800,
        fontSize: 12.5,
      ),
    );
  }
}

// ── "Get in the zone" ────────────────────────────────────────────────────────

class _ZoneRow extends StatefulWidget {
  @override
  State<_ZoneRow> createState() => _ZoneRowState();
}

class _ZoneRowState extends State<_ZoneRow>
    with SingleTickerProviderStateMixin {
  bool _playing = false;
  // Created in initState, not lazily: a late final created on first access
  // would be built inside dispose() for rows never played, and creating
  // an AnimationController on a deactivated element throws.
  late final AnimationController _eqController;

  @override
  void initState() {
    super.initState();
    // No ..repeat() here: the bars only animate while playing, so the
    // controller must sit still otherwise (a repeating ticker would keep
    // pumpAndSettle from ever settling, and burn battery on a static row).
    _eqController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void dispose() {
    _eqController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: p.accentSoft,
        border: Border.all(color: p.accentLine),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: p.accent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: p.accentShadow,
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(
                _playing ? Icons.pause : Icons.play_arrow,
                color: p.accentInk,
                size: 18,
              ),
              onPressed: () {
                setState(() => _playing = !_playing);
                if (_playing) {
                  _eqController.repeat();
                } else {
                  _eqController.stop();
                }
              },
              tooltip: 'Play your gym mix',
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Get in the zone',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                Text(
                  _playing
                      ? 'Now playing: Gym Mix · your "before" photo is up'
                      : 'Your pick: Gym Mix playlist · "before" photo on '
                          'lock screen',
                  style: TextStyle(fontSize: 11.5, color: p.ink2),
                ),
              ],
            ),
          ),
          if (_playing)
            AnimatedBuilder(
              animation: _eqController,
              builder: (context, _) {
                final t = _eqController.value * math.pi * 2;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(4, (i) {
                    final h =
                        5 + 12 * (0.5 + 0.5 * math.sin(t + i * 1.1));
                    return Container(
                      width: 3,
                      height: h,
                      margin: const EdgeInsets.only(right: 3),
                      decoration: BoxDecoration(
                        color: p.accentBright,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  }),
                );
              },
            ),
        ],
      ),
    );
  }
}

// ── Focus-lock ask (inline, before the timer starts) ────────────────────────

class _FocusAskCard extends StatelessWidget {
  const _FocusAskCard({required this.onOff, required this.onOn});

  final VoidCallback onOff;
  final VoidCallback onOn;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.dangerBg,
        border: Border.all(color: p.dangerLine),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Do you want unproductive apps on or off during this session?',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Instagram, YouTube, TikTok, Snapchat and games. Pick Off and '
            'they stay blocked while the timer is running - trying to open '
            'one bounces you back here. Pick On and nothing is blocked, '
            'the timer just runs.',
            style: TextStyle(
              fontSize: 12,
              color: p.dangerInk,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: GlassButton(
                  tint: GlassTint.danger,
                  label: 'Off - block them',
                  onPressed: onOff,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GhostButton(label: 'On - allow them', onPressed: onOn),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── The running / paused timer ───────────────────────────────────────────────

class _TimerBlock extends StatelessWidget {
  const _TimerBlock({
    required this.state,
    required this.habit,
    required this.shakeController,
    required this.onFinish,
  });

  final AppState state;
  final Habit habit;
  final AnimationController shakeController;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final running = state.timerStatus == TimerStatus.running;
    final target = state.activeTargetSeconds;
    final progress = target == 0
        ? 0.0
        : (state.elapsedSeconds / target).clamp(0.0, 1.0);
    final ringColor = running ? p.accent : p.amber;

    return AnimatedBuilder(
      animation: shakeController,
      builder: (context, child) {
        final t = shakeController.value;
        final offset = t == 0 || t == 1
            ? 0.0
            : math.sin(t * math.pi * 4) * (1 - t) * 6;
        return Transform.translate(
          offset: Offset(offset, 0),
          child: child,
        );
      },
      child: Column(
        children: [
          // ── 148px ring, elapsed time inside ──────────────────────────
          SizedBox(
            width: 148,
            height: 148,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 148,
                  height: 148,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 9,
                    backgroundColor: p.track,
                    valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatDuration(state.elapsedSeconds),
                      style: AppTheme.mono(context, size: 30),
                    ),
                    Text(
                      'of ${habit.targetMinutes} min goal',
                      style: TextStyle(fontSize: 11, color: p.ink2),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // ── Status line ──────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: running ? p.accentSoft : p.amberBg,
              border: Border.all(
                color: running ? p.accentLine : p.amberLine,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              running
                  ? '● Timer running - '
                      '${formatDuration(state.elapsedSeconds)} elapsed '
                      'and counting.'
                  : '⏸ Paused at ${formatDuration(state.elapsedSeconds)} '
                      '- your elapsed time is saved. Resume continues '
                      'from here, Finish ends it and XP is calculated on '
                      '${formatDuration(state.elapsedSeconds)} only.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: running ? p.badgeInk : p.amberInk,
                height: 1.5,
              ),
            ),
          ),
          // ── Focus status ─────────────────────────────────────────────
          if (state.timerStatus != TimerStatus.idle) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: state.focusLockOn ? p.dangerBg : p.accentSoft,
                border: Border.all(
                  color:
                      state.focusLockOn ? p.dangerLine : p.accentLine,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                state.focusLockOn
                    ? (running
                        ? '🔒 Focus lock ON - unproductive apps are OFF '
                            'for this session. Instagram, YouTube, TikTok, '
                            'Snapchat and games are blocked while the '
                            'timer runs.'
                        : '⏸ Paused - focus lock lifted for now. Your '
                            'choice was unproductive apps OFF; the block '
                            'comes back the moment you Resume.')
                    : 'Focus lock OFF - you chose to keep unproductive '
                        'apps ON for this session. Nothing is blocked; '
                        'the timer just runs.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: state.focusLockOn ? p.dangerInk : p.badgeInk,
                  height: 1.5,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: running
                    ? GhostButton(
                        label: '⏸ Pause',
                        onPressed: state.pauseTimer,
                      )
                    : GlassButton(
                        label: '▶ Resume',
                        onPressed: state.resumeTimer,
                      ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: running
                    ? GlassButton(
                        label: 'Finish & check in',
                        onPressed: onFinish,
                      )
                    : GhostButton(
                        label:
                            'Finish · XP on ${formatDuration(state.elapsedSeconds)} only',
                        onPressed: onFinish,
                      ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            'Paused? Resume continues from the exact elapsed time. '
            'Finish ends it here - XP is on elapsed time only.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: p.ink2, height: 1.5),
          ),
        ],
      ),
    );
  }
}

// ── Unproductive apps tray ───────────────────────────────────────────────────

class _FocusAppsGrid extends StatelessWidget {
  const _FocusAppsGrid({required this.state, required this.onBlockedTap});

  final AppState state;
  final VoidCallback onBlockedTap;

  static const _apps = ['Instagram', 'YouTube', 'TikTok', 'Snapchat', 'Games'];

  bool get _lockActive =>
      state.focusLockOn && state.timerStatus == TimerStatus.running;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final running = state.timerStatus == TimerStatus.running;
    final paused = state.timerStatus == TimerStatus.paused;
    final sub = state.timerStatus == TimerStatus.idle
        ? 'Timer not started yet - these open normally. Start a session '
            'with them Off and, while the timer runs, tapping one bounces '
            'you back to the timer instead.'
        : _lockActive
            ? 'Focus lock is on - tap one while the timer runs and you\'ll '
                'bounce back to the timer instead of opening it.'
            : running
                ? 'You chose On for this session - no blocking. Tapping '
                    'one just opens it, the timer keeps running.'
                : paused && state.focusLockOn
                    ? 'Timer is paused, so the lock is lifted. Resume and '
                        'Instagram, YouTube, TikTok, Snapchat and games '
                        'are blocked again.'
                    : 'Session finished - the lock is over. These open '
                        'normally again.';
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.surface2,
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'UNPRODUCTIVE APPS · TRY OPENING ONE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
              color: p.ink3,
            ),
          ),
          const SizedBox(height: 3),
          Text(sub, style: TextStyle(fontSize: 11.5, color: p.ink2,
              height: 1.45)),
          const SizedBox(height: 9),
          Row(
            children: _apps.map((name) {
              final locked = _lockActive;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: GestureDetector(
                    onTap: () => _tapApp(context, name),
                    child: Opacity(
                      opacity: locked ? 0.55 : 1.0,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(2, 8, 2, 7),
                        decoration: BoxDecoration(
                          color: p.ghostBg,
                          border: Border.all(
                            color: locked ? p.dangerLine : p.lineStrong,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            BrandTile(appName: name, size: 28, radius: 8),
                            const SizedBox(height: 5),
                            Text(
                              locked ? '$name 🔒' : name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _tapApp(BuildContext context, String name) {
    final running = state.timerStatus == TimerStatus.running;
    final paused = state.timerStatus == TimerStatus.paused;
    final now = DateTime.now();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final finishedToday = state.sessions.any(
      (s) => s.habitId == 'gym' && s.date == today,
    );
    String message;
    if (_lockActive) {
      message = '🔒 $name is blocked. You chose unproductive apps OFF '
          'for this session - bounced back to your timer at '
          '${formatDuration(state.elapsedSeconds)} of '
          '${state.activeHabit?.targetMinutes ?? 60} min. Finish or pause '
          'the session to open it.';
      state.showFocusBlockedMessage(message);
      onBlockedTap();
    } else if (finishedToday && state.timerStatus == TimerStatus.idle) {
      message = 'Opening $name… · session finished, no lock';
    } else if (running && !state.focusLockOn) {
      message =
          'Opening $name… · you kept apps ON, timer keeps running';
    } else if (paused && state.focusLockOn) {
      message = 'Opening $name… · timer paused, lock lifted until Resume';
    } else {
      message = 'Opening $name… · no focus session running';
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

// ── Water ────────────────────────────────────────────────────────────────────

class _WaterBody extends StatelessWidget {
  const _WaterBody({
    required this.state,
    required this.habit,
    required this.selectedMl,
    required this.onSelect,
    required this.lastResult,
    required this.onLog,
  });

  final AppState state;
  final Habit habit;
  final int selectedMl;
  final ValueChanged<int> onSelect;
  final WaterCapResult? lastResult;
  final ValueChanged<WaterCapResult> onLog;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final goal = habit.waterGoalMl ?? 5000;
    final drunk = state.waterDrunkTodayMl;
    final maxPerLog = goal ~/ 10;
    final maxPerHour = goal ~/ 5;
    final now = DateTime.now();
    final hourAgo = now.subtract(const Duration(hours: 1));
    final hourlyMl = state.waterToday
        .where((w) => w.at.isAfter(hourAgo))
        .fold<int>(0, (sum, w) => sum + w.ml);
    final remainingHour = maxPerHour - hourlyMl < 0
        ? 0
        : maxPerHour - hourlyMl;
    final goalReached = drunk >= goal;
    final hourlyCapped = hourlyMl >= maxPerHour;
    final overSelected = selectedMl > remainingHour && !goalReached;
    // Next log opens when the oldest log inside the last hour slides out
    // of the 60-minute window.
    final nextLogInMins = _nextLogInMinutes();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        ThinProgress(
          value: drunk / goal,
          color: p.blue,
          trackColor: p.trackBlue,
          height: 9,
        ),
        const SizedBox(height: 9),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${(drunk / 1000).toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '')} L of ${goal ~/ 1000} L',
              style: AppTheme.mono(context, size: 12.5),
            ),
            Text(
              '${((drunk / goal) * 100).round()}% of goal',
              style: AppTheme.mono(context, size: 12.5, color: p.blueText),
            ),
          ],
        ),
        // ── Safe-cap box ───────────────────────────────────────────────
        Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: p.blueBg,
            border: Border.all(color: p.blueLine),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SAFE LOGGING CAP · SHOWN BEFORE YOU LOG',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: p.blueText,
                ),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  Expanded(
                    child: _CapRuleBox(
                      big: '$maxPerLog ml max',
                      small: 'per log · 10% of your ${goal ~/ 1000} L goal',
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: _CapRuleBox(
                      big: '$maxPerHour ml max',
                      small: 'per hour · 20% of goal · then cooldown',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  style: TextStyle(
                    fontSize: 11.5,
                    color: p.ink2,
                    height: 1.55,
                  ),
                  children: [
                    const TextSpan(
                      text: 'Why not 1,250 ml at once? Your kidneys clear '
                          'only ',
                    ),
                    TextSpan(
                      text: '~0.8-1.0 L per hour',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                    const TextSpan(
                      text: '. 1,250 ml in one log is over that - it isn\'t '
                          'absorbed better, it just gets excreted and, '
                          'pushed further, can dilute sodium. So the cap '
                          'scales as a ',
                    ),
                    TextSpan(
                      text: 'percentage of your goal',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                    const TextSpan(
                      text: ': change the goal and the cap changes with it. '
                          'After the hourly cap, wait ',
                    ),
                    TextSpan(
                      text: '30-60 min',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                    const TextSpan(
                      text: ' - the app shows exactly when you can log next.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // ── Amount picker ──────────────────────────────────────────────
        const SizedBox(height: 11),
        Row(
          children: [100, 250, 500].map((ml) {
            final selected = selectedMl == ml;
            final isMax = ml == maxPerLog;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 6),
                child: GestureDetector(
                  onTap: () => onSelect(ml),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? p.blueBg : p.ghostBg,
                      border: Border.all(
                        color: selected ? p.blue : p.lineStrong,
                        width: selected ? 1.5 : 1,
                      ),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$ml ml',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: selected ? p.blueText : p.ink2,
                          ),
                        ),
                        if (ml == 250)
                          Text(
                            '1 glass',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: p.ink3,
                            ),
                          )
                        else if (isMax)
                          Text(
                            'MAX PER LOG',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: p.amberStrong,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        // ── This hour ──────────────────────────────────────────────────
        const SizedBox(height: 11),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('This hour', style: TextStyle(
              fontSize: 11.5,
              color: p.ink2,
            )),
            Text(
              '$hourlyMl / $maxPerHour ml',
              style: AppTheme.mono(context, size: 12, color: p.ink),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: (hourlyMl / maxPerHour).clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: p.trackBlue,
            valueColor: AlwaysStoppedAnimation<Color>(
              hourlyCapped ? p.danger : p.blue,
            ),
          ),
        ),
        // ── Cooldown / over-cap note ───────────────────────────────────
        if ((hourlyCapped || overSelected) && !goalReached) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: p.amberBg,
              border: Border.all(color: p.amberLine),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                  fontSize: 12,
                  color: p.amberInk,
                  height: 1.55,
                ),
                children: [
                  TextSpan(
                    text: hourlyCapped
                        ? 'Hourly cap reached - next log in '
                            '$nextLogInMins min. '
                        : 'That would go over the hourly cap. ',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: p.amberStrong,
                    ),
                  ),
                  TextSpan(
                    text: hourlyCapped
                        ? 'You\'ve logged $maxPerHour ml in the last hour '
                            '(20% of your goal). That\'s the most your '
                            'kidneys can clear in an hour (~0.8-1.0 L). '
                            'Wait 30-60 min so your body can actually use '
                            'it, then log again. This isn\'t a block for '
                            'the day - just pacing.'
                        : 'Only $remainingHour ml left in this hour\'s '
                            '$maxPerHour ml allowance. Pick a smaller '
                            'amount, or wait - next full log in '
                            '$nextLogInMins min.',
                  ),
                ],
              ),
            ),
          ),
        ],
        // ── Log button ─────────────────────────────────────────────────
        const SizedBox(height: 10),
        GlassButton(
          tint: GlassTint.blue,
          expanded: true,
          label: goalReached
              ? 'Goal reached ✓'
              : hourlyCapped
                  ? 'Hourly cap reached'
                  : '+ Log $selectedMl ml',
          enabled: !goalReached && !hourlyCapped,
          onPressed: () => _logWater(context),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            goalReached
                ? '${goal ~/ 1000} L done for today - nicely spread out, '
                    'not gulped.'
                : hourlyCapped
                    ? 'Cooldown running - next log in $nextLogInMins min.'
                    : 'You can log up to $remainingHour ml more this hour '
                        '· max $maxPerLog ml per log.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: p.ink3, height: 1.5),
          ),
        ),
      ],
    );
  }

  /// Minutes until the next log opens: the oldest log inside the last
  /// hour, plus 60 minutes, minus now. Falls back to the last blocked
  /// attempt's answer, then 30.
  int _nextLogInMinutes() {
    final now = DateTime.now();
    final hourAgo = now.subtract(const Duration(hours: 1));
    final recent =
        state.waterToday.where((w) => w.at.isAfter(hourAgo)).toList();
    if (recent.isNotEmpty) {
      final oldest = recent
          .map((w) => w.at)
          .reduce((a, b) => a.isBefore(b) ? a : b);
      final mins = oldest.add(const Duration(hours: 1)).difference(now)
          .inMinutes;
      return mins < 1 ? 1 : mins;
    }
    if (lastResult?.nextLogIn != null) {
      return lastResult!.nextLogIn!.inMinutes;
    }
    return 30;
  }

  void _logWater(BuildContext context) {
    final result = state.tryLogWater(selectedMl);
    onLog(result);
    final message = result.allowed
        ? '+$selectedMl ml logged.'
        : result.blockedReason ?? 'Could not log that right now.';
    final suffix = result.nextLogIn != null
        ? ' Next log in ${result.nextLogIn!.inMinutes} min.'
        : '';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$message$suffix')),
    );
  }
}

class _CapRuleBox extends StatelessWidget {
  const _CapRuleBox({required this.big, required this.small});

  final String big;
  final String small;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
      decoration: BoxDecoration(
        color: p.ghostBg,
        border: Border.all(color: p.blueLine),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            big,
            style: AppTheme.mono(context, size: 13, color: p.ink),
          ),
          const SizedBox(height: 2),
          Text(
            small,
            style: TextStyle(fontSize: 10.5, color: p.ink2, height: 1.35),
          ),
        ],
      ),
    );
  }
}

// ── Spike prompt ─────────────────────────────────────────────────────────────

class _SpikePromptCard extends StatelessWidget {
  const _SpikePromptCard({required this.state, required this.app});

  final AppState state;
  final AppUsageEntry app;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${app.appName} is taking more of your time - '
            '${formatMinutes(app.minutesToday)} today, up from '
            '${formatMinutes(app.minutesYesterday)} yesterday.',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          if (app.isGame)
            const Text('This looks like a game - count it as non-productive?'),
          const SizedBox(height: 4),
          const Text('Is it productive or non-productive for you?'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GlassButton(
                  label: 'Productive',
                  onPressed: () =>
                      state.setUsageTag(app.packageName, UsageTag.productive),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GhostButton(
                  label: 'Non-productive',
                  onPressed: () => state.setUsageTag(
                    app.packageName,
                    UsageTag.nonProductive,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
