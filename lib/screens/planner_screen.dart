// PLAN — the AI weekly planner, laid out like the mockup.
//
// FLOW (from the spec):
//  1. The user describes the week in plain words.
//  2. The planner parses it into a structured plan and shows it back:
//     "Is this what you meant?"
//  3. The user edits timings, days and frequency inline, right there.
//  4. "Yes, lock it in" schedules it for the week.
//
// v1 uses the on-device rule-based parser (no API key, works offline).
// A real LLM can be plugged in later — see plan_parser.dart.

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/plan_parser.dart';
import '../services/xp_calculator.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/glass.dart';

/// "5" for 5000 ml, "4.5" for 4500 ml — the litres label for water goals.
String _litresText(int ml) {
  final litres = ml / 1000;
  return litres == litres.roundToDouble()
      ? '${litres.round()}'
      : litres.toString();
}

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key, required this.state});

  final AppState state;

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final _textController = TextEditingController(
    text: 'I want to go to the gym three times a week for one hour, '
        '4 PM to 5 PM, keep the slot as 4 to 6. And I want to drink '
        '5 litres of water every day.',
  );
  ParsedPlan? _parsed;
  List<PlannedHabit> _editable = [];
  bool _parsing = false;
  bool _confirmed = false;
  String _confirmedText = '';
  int _realityIndex = 0;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _parse() async {
    setState(() {
      _parsing = true;
      _confirmed = false;
    });
    final parsed = await widget.state.parsePlanText(_textController.text);
    setState(() {
      _parsed = parsed;
      _editable = List<PlannedHabit>.from(parsed.habits);
      _parsing = false;
    });
  }

  List<String> _realityChecks() => [
        'Yesterday you scrolled Instagram for 3 hours against a '
            '1-hour limit. That\'s not a willpower problem, it\'s a '
            'trade: 2 hours a day is 60 hours a month - 60 gym sessions, '
            'gone. Today you get to choose again.',
        'You\'ve opened Instagram 34 times today. None of those opens '
            'was a decision - they were a reflex. Put the app on your '
            'last home screen and watch the number halve.',
        'Your streak is ${widget.state.streakDays} days. The people who '
            'quit don\'t quit on the hard workout - they quit on the '
            'ordinary Tuesday. Today is an ordinary Tuesday. Show up '
            'anyway.',
        'Sleep check: in bed by 10:30 means phone down at 10:15. Every '
            'late night this week cost you the 6 AM wake-up. The chain '
            'starts tonight, not tomorrow morning.',
      ];

  String _timeNow() {
    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${now.hour >= 12 ? 'PM' : 'AM'}';
  }

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final plan = widget.state.plan;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 110),
      children: [
        // ── Greeting ────────────────────────────────────────────────────
        Text(
          'Plan my week',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Say it like you\'d say it to a friend.',
          style: TextStyle(fontSize: 12.5, color: p.ink2),
        ),
        const SizedBox(height: 16),

        // ── Describe your week ──────────────────────────────────────────
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Describe your week',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 5),
              Text(
                'No forms, no dropdowns. The planner reads your words, '
                'pulls out the habits, days, durations and time windows - '
                'then checks with you before anything is scheduled.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: p.ink2,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _textController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'e.g. gym 3 times a week for 1 hour, 4 to 5 pm, '
                      'and drink 5 litres of water every day',
                ),
              ),
              const SizedBox(height: 10),
              GlassButton(
                expanded: true,
                label: _parsing ? 'Reading…' : 'Build my plan',
                icon: _parsing ? null : Icons.auto_awesome,
                enabled: !_parsing,
                onPressed: _parse,
              ),
              if (_parsed != null) ...[
                const SizedBox(height: 14),
                const Text(
                  'Here\'s your plan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  'Is this what you meant? Edit anything - timings, days, '
                  'amounts - right here.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: p.amberStrong,
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < _editable.length; i++)
                  _EditablePlanRow(
                    habit: _editable[i],
                    rates: widget.state.xpRates,
                    onChanged: (updated) {
                      setState(() => _editable[i] = updated);
                    },
                  ),
                for (final note in _parsed!.unparsedNotes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Note: $note',
                      style: const TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: GhostButton(
                        label: 'Start over',
                        onPressed: () {
                          setState(() => _parsed = null);
                          _textController.clear();
                          FocusScope.of(context).unfocus();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: GlassButton(
                        label: 'Yes, lock it in',
                        onPressed: _confirmPlan,
                      ),
                    ),
                  ],
                ),
              ],
              if (_confirmed) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.accentSoft,
                    border: Border.all(color: p.accentLine),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _confirmedText,
                    style: TextStyle(
                      fontSize: 13,
                      color: p.badgeInk,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        // ── Coach: motivation ───────────────────────────────────────────
        Container(
          margin: const EdgeInsets.only(top: 14),
          padding: const EdgeInsets.fromLTRB(17, 15, 17, 15),
          decoration: BoxDecoration(
            color: p.surface,
            border: Border.all(color: p.accentLine),
            borderRadius: BorderRadius.circular(20),
            boxShadow: p.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR COACH · ${_timeNow()}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: p.accentText,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Gym window opens in 2 minutes. Shoes by the door, '
                'playlist queued - the hardest rep is standing up. '
                'Future-you is already grateful.',
                style: TextStyle(fontSize: 13.5, height: 1.55),
              ),
            ],
          ),
        ),

        // ── Coach: reality check ────────────────────────────────────────
        Container(
          margin: const EdgeInsets.only(top: 14),
          padding: const EdgeInsets.fromLTRB(17, 15, 17, 15),
          decoration: BoxDecoration(
            color: p.dangerBg,
            border: Border.all(color: p.dangerLine),
            borderRadius: BorderRadius.circular(20),
            boxShadow: p.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'REALITY CHECK',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: p.dangerText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _realityChecks()[_realityIndex],
                style: const TextStyle(fontSize: 13.5, height: 1.55),
              ),
              const SizedBox(height: 11),
              GlassButton(
                tint: GlassTint.amber,
                label: 'Give me another one',
                onPressed: () {
                  setState(() {
                    _realityIndex =
                        (_realityIndex + 1) % _realityChecks().length;
                  });
                },
              ),
            ],
          ),
        ),

        // ── Current plan ────────────────────────────────────────────────
        if (plan != null) ...[
          const SectionTitle('Your current plan'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '"${plan.text}"',
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 10),
                for (final habit in plan.habits)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(habit.name),
                        Text(
                          habit.waterGoalMl != null
                              ? '${habit.waterGoalMl! ~/ 1000}L daily'
                              : '${habit.frequencyPerWeek}x/week · '
                                  '${habit.durationMinutes} min · '
                                  '${habit.preferredStart}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        AppCard(
          child: Text(
            'How it works: v1 parses your words on the device - no account, '
            'no API key, works offline. A real AI can be plugged in later '
            'at one point in the code (see lib/services/plan_parser.dart); '
            'the confirm-and-edit screen stays the same either way.',
            style: TextStyle(fontSize: 12, color: p.ink2, height: 1.5),
          ),
        ),
      ],
    );
  }

  void _confirmPlan() {
    final saved = widget.state.confirmPlan(
      WeeklyPlan(
        text: _textController.text,
        habits: _editable,
        createdAt: DateTime.now(),
      ),
    );
    final bits = <String>[];
    for (final p in _editable) {
      if (p.waterGoalMl != null) {
        bits.add('${p.name} ${_litresText(p.waterGoalMl!)} L every day');
      } else {
        bits.add(
          '${p.name} ${p.frequencyPerWeek}×/week · ${p.durationMinutes} min '
          '· ${_fmtTime(p.preferredStart)} inside '
          '${_fmtTime(p.windowStart)}-${_fmtTime(p.windowEnd)}',
        );
      }
    }
    setState(() {
      _parsed = null;
      _confirmed = saved;
      _confirmedText = saved
          ? 'Plan locked in. ${bits.join(' · ')}. Reminders, XP and your '
              'Gym Crew group are set from this - change it any time by '
              'describing your week again.'
          : '';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Plan confirmed ✓'
              : widget.state.demoBlockedMessage ?? 'Plan not saved.',
        ),
      ),
    );
  }

  static String _fmtTime(String hhmm) {
    final parts = hhmm.split(':');
    var h = int.parse(parts[0]);
    final ampm = h >= 12 ? 'PM' : 'AM';
    h = h % 12;
    if (h == 0) h = 12;
    return '$h:${parts[1]} $ampm';
  }
}

/// One planned habit with inline editors in the mockup's 2-column grid:
/// times/week, session length, window start/end, preferred start, days.
class _EditablePlanRow extends StatelessWidget {
  const _EditablePlanRow({
    required this.habit,
    required this.rates,
    required this.onChanged,
  });

  final PlannedHabit habit;
  final XpRates rates;
  final ValueChanged<PlannedHabit> onChanged;

  String get _rateLabel {
    if (habit.waterGoalMl != null) {
      return '${rates.waterPer500ml} XP / 500 ML · '
          'MAX ${rates.waterMaxPerDay}/DAY · EDITABLE';
    }
    final perHour =
        habit.name == 'Study' ? rates.studyPerHour : rates.gymPerHour;
    return '$perHour XP/HR · EDITABLE';
  }

  String _defaultDays() {
    if (habit.frequencyPerWeek >= 7) return 'Every day';
    if (habit.frequencyPerWeek == 3) return 'Mon · Wed · Fri';
    return 'Any ${habit.frequencyPerWeek} days';
  }

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final isWater = habit.waterGoalMl != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: p.accentSoft,
        border: Border.all(color: p.accentLine),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                habit.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                _rateLabel,
                style: AppTheme.mono(
                  context,
                  size: 11,
                  color: p.accentText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.6,
            children: isWater
                ? [
                    _NumberField(
                      label: 'Target per day (litres)',
                      value: _litresText(habit.waterGoalMl!),
                      onChanged: (v) {
                        final litres = double.tryParse(v);
                        if (litres != null && litres >= 1 && litres <= 8) {
                          onChanged(
                            habit.copyWith(
                              waterGoalMl: (litres * 1000).round(),
                            ),
                          );
                        }
                      },
                    ),
                    const _DaysField(defaultValue: 'Every day'),
                  ]
                : [
                    _NumberField(
                      label: 'Times per week',
                      value: '${habit.frequencyPerWeek}',
                      onChanged: (v) {
                        final n = int.tryParse(v);
                        if (n != null && n >= 1 && n <= 7) {
                          onChanged(
                            habit.copyWith(frequencyPerWeek: n),
                          );
                        }
                      },
                    ),
                    _NumberField(
                      label: 'Session length (min)',
                      value: '${habit.durationMinutes}',
                      onChanged: (v) {
                        final n = int.tryParse(v);
                        if (n != null && n >= 10) {
                          onChanged(habit.copyWith(durationMinutes: n));
                        }
                      },
                    ),
                    _TimeField(
                      label: 'Window starts',
                      value: habit.windowStart,
                      onChanged: (v) =>
                          onChanged(habit.copyWith(windowStart: v)),
                    ),
                    _TimeField(
                      label: 'Window ends',
                      value: habit.windowEnd,
                      onChanged: (v) =>
                          onChanged(habit.copyWith(windowEnd: v)),
                    ),
                    _TimeField(
                      label: 'Preferred start',
                      value: habit.preferredStart,
                      onChanged: (v) =>
                          onChanged(habit.copyWith(preferredStart: v)),
                    ),
                    _DaysField(
                      defaultValue: _defaultDays(),
                      anyDaysLabel: 'Any ${habit.frequencyPerWeek} days',
                    ),
                  ],
          ),
        ],
      ),
    );
  }
}

class _PlanFieldLabel extends StatelessWidget {
  const _PlanFieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Text(label, style: TextStyle(fontSize: 11, color: p.ink2));
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PlanFieldLabel(label),
        const SizedBox(height: 4),
        Expanded(
          child: TextFormField(
            initialValue: value,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 13),
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 7,
              ),
            ),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PlanFieldLabel(label),
        const SizedBox(height: 4),
        Expanded(
          child: TextFormField(
            initialValue: value,
            keyboardType: TextInputType.datetime,
            style: const TextStyle(fontSize: 13),
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 7,
              ),
            ),
            onChanged: (text) {
              // Accept "HH:MM" only; anything else is ignored until valid.
              if (RegExp(r'^([01]?\d|2[0-3]):[0-5]\d$')
                  .hasMatch(text.trim())) {
                final parts = text.trim().split(':');
                onChanged(
                  '${parts[0].padLeft(2, '0')}:${parts[1]}',
                );
              }
            },
          ),
        ),
      ],
    );
  }
}

class _DaysField extends StatefulWidget {
  const _DaysField({required this.defaultValue, this.anyDaysLabel});

  final String defaultValue;
  final String? anyDaysLabel;

  @override
  State<_DaysField> createState() => _DaysFieldState();
}

class _DaysFieldState extends State<_DaysField> {
  late String _value = widget.defaultValue;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _PlanFieldLabel('Days'),
        const SizedBox(height: 4),
        Expanded(
          child: DropdownButtonFormField<String>(
            initialValue: _value,
            isExpanded: true,
            style: const TextStyle(fontSize: 13),
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 7,
              ),
            ),
            items: [
              'Mon · Wed · Fri',
              'Tue · Thu · Sat',
              widget.anyDaysLabel ?? 'Any 3 days',
              'Every day',
            ]
                .map(
                  (d) => DropdownMenuItem(value: d, child: Text(d)),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _value = v);
            },
          ),
        ),
      ],
    );
  }
}
