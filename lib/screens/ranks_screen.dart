// RANKS — leaderboard only. The Gym Crew chat is its own bottom tab now.
//
// "Habit-only" is a rule, not a suggestion: the chat is for asking people
// doing the same habit how they do it. In v1 the data is local demo data;
// Firebase (groups + messages) replaces it later.

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class RanksScreen extends StatefulWidget {
  const RanksScreen({super.key, required this.state});

  final AppState state;

  @override
  State<RanksScreen> createState() => _RanksScreenState();
}

class _RanksScreenState extends State<RanksScreen> {
  bool _friendsOnly = true;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final entries = _friendsOnly
        ? widget.state.leaderboard
        : widget.state.globalLeaderboard;
    final rates = widget.state.xpRates;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // ── Head ─────────────────────────────────────────────────────────
        Text(
          'Leaderboard',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: p.ink,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'XP resets every season · 34 days left',
          style: TextStyle(fontSize: 12, color: p.ink3),
        ),
        const SizedBox(height: 14),

        // ── Rank hero ────────────────────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [p.heroA, p.heroB],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: p.cardShadow,
          ),
          child: Column(
            children: [
              Text(
                'YOUR GLOBAL RANK',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: p.ink3,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '#4,382',
                style: AppTheme.mono(
                  context,
                  size: 34,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'of 128,540 people building habits this season',
                style: TextStyle(fontSize: 12.5, color: p.ink2),
              ),
              const SizedBox(height: 8),
              Text(
                'Demo rank - real global ranks come with Firebase.',
                style: TextStyle(fontSize: 11, color: p.ink2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Scope chips ──────────────────────────────────────────────────
        Row(
          children: [
            _ScopeChip(
              label: 'Friends',
              selected: _friendsOnly,
              onTap: () => setState(() => _friendsOnly = true),
            ),
            const SizedBox(width: 8),
            _ScopeChip(
              label: 'Global',
              selected: !_friendsOnly,
              onTap: () => setState(() => _friendsOnly = false),
            ),
            const Spacer(),
            Text(
              'Demo data until Firebase is connected',
              style: TextStyle(fontSize: 11, color: p.ink3),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ── Friends group board ──────────────────────────────────────────
        const SectionTitle('Your friends group'),
        for (var i = 0; i < entries.length; i++)
          _RankRow(
            rank: i + 1,
            entry: entries[i],
            gapXp: entries[i].isYou && i > 0
                ? entries[i - 1].xp - entries[i].xp
                : null,
            gapName: entries[i].isYou && i > 0
                ? entries[i - 1].name.split(' ').first
                : null,
          ),
        const SizedBox(height: 16),

        // ── How XP works ─────────────────────────────────────────────────
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'How XP works',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'XP is divided by task, not one flat rate - and it\'s '
                'dynamic, not all-or-nothing: timed habits pay '
                'proportionally to the time you actually did, so 30 min of '
                'study (${rates.studyPerHour} XP/hr) earns '
                '${rates.studyPerHour ~/ 2} XP and 30 min of gym '
                '(${rates.gymPerHour} XP/hr) earns ${rates.gymPerHour ~/ 2} '
                'XP. Stopping at 0:00 earns 0 XP, with no mood or streak '
                'bonus on a zero session. Miss a day: no penalty, no shame.',
                style: TextStyle(
                  fontSize: 13,
                  color: p.ink2,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 12),
              _RateRow('Study', '${rates.studyPerHour} XP / hour'),
              _RateRow('Gym', '${rates.gymPerHour} XP / hour'),
              _RateRow('Wake up early', '${rates.wakePerDay} XP / day'),
              _RateRow('Sleep on time', '${rates.sleepPerDay} XP / day'),
              _RateRow(
                'Water',
                '${rates.waterPer500ml} XP / 500 ml · max ${rates.waterMaxPerDay}/day',
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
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
                        text: 'Owner settings: ',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: p.amberStrong,
                        ),
                      ),
                      const TextSpan(
                        text: 'these rates are decided by you, the app '
                            'owner - not fixed by the app. Edit any XP rate '
                            'in ',
                      ),
                      const TextSpan(
                        text: 'Settings → XP rates',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const TextSpan(
                        text: ' (raise study, lower water, rebalance gym) '
                            'and every habit card and calculation updates '
                            'from the new value.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScopeChip extends StatelessWidget {
  const _ScopeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? p.accent : p.surface2,
          border: Border.all(color: selected ? p.accent : p.line),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : p.ink,
          ),
        ),
      ),
    );
  }
}

class _RateRow extends StatelessWidget {
  const _RateRow(this.name, this.rate);

  final String name;
  final String rate;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            name,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          Text(
            rate,
            style: AppTheme.mono(context, size: 12, color: p.accentText),
          ),
        ],
      ),
    );
  }
}

/// One leaderboard row in the mockup's .lrow style: mono position,
/// 36px avatar circle with initial, name + note (+ gap text for You),
/// mono XP on the right.
class _RankRow extends StatelessWidget {
  const _RankRow({
    required this.rank,
    required this.entry,
    this.gapXp,
    this.gapName,
  });

  final int rank;
  final LeaderboardEntry entry;
  final int? gapXp;
  final String? gapName;

  static const _avatarColours = [
    Color(0xFFC39BFF),
    Color(0xFF7CC4FF),
    Color(0xFFF2B33D),
    Color(0xFF7DDBA3),
    Color(0xFFF08A8A),
    Color(0xFF8F6FE8),
  ];

  Color _avatarColour(String name) {
    const known = {
      'Aarav Mehta': Color(0xFFC39BFF),
      'Priya Nair': Color(0xFF7CC4FF),
      'Kabir Singh': Color(0xFFF2B33D),
      'Ananya Rao': Color(0xFF7DDBA3),
    };
    if (known.containsKey(name)) return known[name]!;
    if (entry.isYou) return const Color(0xFFF2B33D);
    return _avatarColours[name.hashCode.abs() % _avatarColours.length];
  }

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final initial =
        entry.name.isEmpty ? '?' : entry.name.trim()[0].toUpperCase();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: entry.isYou ? p.amberBg : p.surface,
          border: Border.all(
            color: entry.isYou ? p.amberLine : p.line,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: p.cardShadow,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(
                '$rank',
                style: AppTheme.mono(context, size: 13, color: p.ink2),
              ),
            ),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _avatarColour(entry.name),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (entry.note.isNotEmpty)
                    Text(
                      entry.note,
                      style: TextStyle(fontSize: 11, color: p.ink2),
                    ),
                  if (gapXp != null && gapName != null)
                    Text(
                      '${formatNumber(gapXp!)} XP behind $gapName',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: p.accentText,
                      ),
                    ),
                ],
              ),
            ),
            Text(
              formatNumber(entry.xp),
              style: AppTheme.mono(context, size: 15, color: p.ink),
            ),
          ],
        ),
      ),
    );
  }
}
