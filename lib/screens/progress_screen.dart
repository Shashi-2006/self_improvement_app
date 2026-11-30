// PROGRESS — "This week" head, utilised-vs-wasted chart card, the weekly
// orbit recap, yesterday's recap, and the top-time-today card.
//
// When the user has no real data yet, the chart shows a clearly-labelled
// SAMPLE week (the numbers from the mockup) so the screen is not empty —
// real sessions replace it as soon as they exist.

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/recap_service.dart';
import '../services/screen_time_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/glass.dart';
import '../widgets/orbit_recap.dart';
import '../widgets/weekly_chart.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.state});

  final AppState state;

  /// Sample week (from the mockup) shown only until real data exists.
  /// Utilised sums to 25.0 h, wasted to 13.0 h, so the totals boxes read
  /// 25.0 h / 13.0 h / 66% exactly like the mockup.
  List<DaySummary> _sampleWeek() {
    final now = DateTime.now();
    final utilised = [270, 270, 240, 180, 210, 180, 150];
    final wasted = [120, 60, 120, 150, 120, 120, 90];
    return List.generate(7, (i) {
      final date = now.subtract(Duration(days: 6 - i));
      final key =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      return DaySummary(
        date: key,
        doneHabitIds: utilised[i] > 0 ? ['gym'] : [],
        missedHabitIds: utilised[i] == 0 ? ['gym', 'study'] : ['study'],
        xpEarned: utilised[i],
        waterMl: 4000,
        wastedMinutes: wasted[i],
        utilisedMinutes: utilised[i],
      );
    });
  }

  bool get _hasRealData =>
      state.sessions.isNotEmpty || state.waterLogs.isNotEmpty;

  static String _fmtDate(String key) {
    final d = DateTime.parse(key);
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${weekdays[d.weekday - 1]} ${d.day} ${months[d.month - 1]}';
  }

  String _yesterdayRecap(List<DaySummary> days) {
    if (!_hasRealData || days.length < 6) {
      return 'Gym 60 min, water 4.5 L. No Instagram after 10 PM - small win. '
          'Missed study by 30 min. Small miss, but streaks are built on '
          'boring days like this.';
    }
    final habitNames = {
      for (final h in state.habits) h.id: h.name,
    };
    return buildEndOfDayRecap(
      today: days[5],
      yesterday: days[4],
      habitNames: habitNames,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final days = _hasRealData ? state.last7DaySummaries : _sampleWeek();
    final totals = weeklyTotals(days);
    final wasting = topWastingApps(state.usage);
    final utilisedPct = totals.utilisedMinutes + totals.wastedMinutes == 0
        ? 0
        : (totals.utilisedMinutes /
                (totals.utilisedMinutes + totals.wastedMinutes) *
                100)
            .round();
    return ListView(
      // A generous cache keeps the orbit, recap and top-time sections
      // built while scrolling, so they do not pop in and out of the tree.
      // It must cover the whole list (about 2100px): with a shorter
      // cache the last section sits outside it at offset 0, the list
      // reports an estimated (too large) max extent, and scrollUntilVisible
      // lands section titles just off the viewport where the onstage
      // finder cannot see them.
      cacheExtent: 2000,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // ── Head: "This week" + week range ───────────────────────────────
        Text(
          'This week',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: p.ink,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '${_fmtDate(days.first.date)} - ${_fmtDate(days.last.date)}',
          style: TextStyle(fontSize: 12, color: p.ink3),
        ),
        const SizedBox(height: 14),

        // ── Utilised vs wasted chart card ────────────────────────────────
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Utilised vs wasted',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Row(
                    children: [
                      LegendDot(color: p.accent, label: 'Utilised'),
                      const SizedBox(width: 12),
                      LegendDot(color: p.danger, label: 'Wasted'),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              WeeklyChart(days: days),
              const SizedBox(height: 12),
              // Totals boxes: utilised / wasted / percent.
              Row(
                children: [
                  _TotalBox(
                    value: (totals.utilisedMinutes / 60).toStringAsFixed(1),
                    unit: ' h',
                    label: 'utilised',
                    valueColor: p.accentText,
                  ),
                  const SizedBox(width: 8),
                  _TotalBox(
                    value: (totals.wastedMinutes / 60).toStringAsFixed(1),
                    unit: ' h',
                    label: 'wasted',
                    valueColor: p.dangerText,
                  ),
                  const SizedBox(width: 8),
                  _TotalBox(
                    value: '$utilisedPct',
                    unit: '%',
                    label: 'utilised',
                    valueColor: p.ink,
                  ),
                ],
              ),
              if (!_hasRealData) ...[
                const SizedBox(height: 10),
                Text(
                  'Sample data - your real week replaces this as soon as '
                  'you log sessions.',
                  style: TextStyle(fontSize: 11, color: p.ink3),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ── Orbit recap card ─────────────────────────────────────────────
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Your week in orbit',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: p.surface2,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${wasting.length} apps',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: p.ink2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OrbitRecap(apps: wasting, realityCheck: state.realityCheck),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ── Yesterday's recap ────────────────────────────────────────────
        const SectionTitle("Yesterday's recap"),
        AppCard(
          child: Text(
            _yesterdayRecap(days),
            style: TextStyle(fontSize: 13.5, color: p.ink, height: 1.6),
          ),
        ),
        const SizedBox(height: 14),

        // ── Top time today ───────────────────────────────────────────────
        const SectionTitle('Your top time today'),
        _TopTimeCard(state: state),
        const SizedBox(height: 10),

        // ── Demo data note ───────────────────────────────────────────────
        if (state.usageIsDemo)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Real numbers need Usage Access permission. Until then '
                  'you are seeing demo data.',
                  style: TextStyle(fontSize: 13, color: p.ink2, height: 1.5),
                ),
                const SizedBox(height: 10),
                GhostButton(
                  label: 'Grant Usage Access',
                  onPressed: state.requestUsagePermission,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One of the three totals boxes under the chart.
class _TotalBox extends StatelessWidget {
  const _TotalBox({
    required this.value,
    required this.unit,
    required this.label,
    required this.valueColor,
  });

  final String value;
  final String unit;
  final String label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: p.surface2,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: value,
                    style: AppTheme.mono(
                      context,
                      size: 17,
                      color: valueColor,
                    ),
                  ),
                  TextSpan(
                    text: unit,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: valueColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: p.ink2),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Your top time today" — productive / non-productive / you-decide split
/// bar, the reduce list for non-productive apps, the top app's limit
/// slider, and the weekly projection.
class _TopTimeCard extends StatefulWidget {
  const _TopTimeCard({required this.state});

  final AppState state;

  @override
  State<_TopTimeCard> createState() => _TopTimeCardState();
}

class _TopTimeCardState extends State<_TopTimeCard> {
  double? _sliderValue;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final state = widget.state;
    final apps = state.usage;
    final total = apps.fold<int>(0, (s, a) => s + a.minutesToday);
    final productive = apps
        .where((a) => a.tag == UsageTag.productive)
        .fold<int>(0, (s, a) => s + a.minutesToday);
    final nonProductive = apps
        .where((a) => a.tag == UsageTag.nonProductive)
        .fold<int>(0, (s, a) => s + a.minutesToday);
    final undecided = total - productive - nonProductive;
    final nonProductiveApps =
        apps.where((a) => a.tag == UsageTag.nonProductive).toList();
    final topWaster = nonProductiveApps.isEmpty ? null : nonProductiveApps.first;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'These apps took the most time - tap to reduce.',
            style: TextStyle(fontSize: 12.5, color: p.ink2, height: 1.5),
          ),
          const SizedBox(height: 12),
          // Split bar.
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Row(
              children: [
                _SplitSegment(
                  flex: productive,
                  color: p.accent,
                  label: 'Productive',
                ),
                _SplitSegment(
                  flex: nonProductive,
                  color: p.danger,
                  label: 'Non-productive',
                ),
                _SplitSegment(
                  flex: undecided,
                  color: p.amber,
                  label: 'You decide',
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Split legend.
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              _SplitLegend(
                color: p.accent,
                label: 'Productive ${formatMinutes(productive)}',
              ),
              _SplitLegend(
                color: p.danger,
                label: 'Non-productive ${formatMinutes(nonProductive)}',
              ),
              _SplitLegend(
                color: p.amber,
                label: 'You decide ${formatMinutes(undecided)}',
              ),
            ],
          ),
          // Reduce list.
          if (nonProductiveApps.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'REDUCE THESE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: p.ink3,
              ),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < nonProductiveApps.length; i++) ...[
              if (i > 0) Divider(height: 1, color: p.line),
              _ReduceRow(
                state: state,
                app: nonProductiveApps[i],
              ),
            ],
          ],
          // Top app limit slider.
          if (topWaster != null) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${topWaster.appName} daily limit',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  formatMinutes(
                    (_sliderValue ??
                            (topWaster.dailyLimitMinutes ??
                                    topWaster.minutesToday)
                                .toDouble())
                        .round(),
                  ),
                  style: AppTheme.mono(context, size: 14, color: p.ink),
                ),
              ],
            ),
            Slider(
              value: (_sliderValue ??
                      (topWaster.dailyLimitMinutes ??
                              topWaster.minutesToday)
                          .toDouble())
                  .clamp(0.0, 240.0),
              min: 0,
              max: 240,
              divisions: 48,
              activeColor: p.accent,
              inactiveColor: p.track,
              onChanged: (v) => setState(() => _sliderValue = v),
              onChangeEnd: (v) {
                state.setAppLimit(topWaster.packageName, v.round());
                setState(() => _sliderValue = null);
              },
            ),
            Text(
              'Currently ${formatMinutes(topWaster.minutesToday)} today',
              style: TextStyle(fontSize: 11.5, color: p.ink2),
            ),
            const SizedBox(height: 10),
            Text(
              _projection(topWaster),
              style: TextStyle(fontSize: 12.5, color: p.ink2, height: 1.55),
            ),
          ],
          // Unclassified apps: tag them here.
          if (apps.any((a) => a.tag == UsageTag.unclassified)) ...[
            const SizedBox(height: 16),
            Text(
              'YOU DECIDE - TAP TO TAG',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: p.ink3,
              ),
            ),
            const SizedBox(height: 8),
            for (final app in apps.where(
              (a) => a.tag == UsageTag.unclassified,
            ))
              _TagRow(state: state, app: app),
          ],
        ],
      ),
    );
  }

  String _projection(AppUsageEntry app) {
    final weekly = app.minutesToday * 7;
    final diff = weekly - app.minutesLastWeek;
    if (diff > 0) {
      return 'If you keep this pace, ${app.appName} will hit '
          '${formatMinutes(weekly)} this week - that\'s '
          '${formatMinutes(diff)} more than last week.';
    }
    return 'If you keep this pace, ${app.appName} will hit '
        '${formatMinutes(weekly)} this week - that\'s '
        '${formatMinutes(diff.abs())} less than last week.';
  }
}

class _SplitSegment extends StatelessWidget {
  const _SplitSegment({
    required this.flex,
    required this.color,
    required this.label,
  });

  final int flex;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (flex <= 0) return const SizedBox.shrink();
    return Expanded(
      flex: flex,
      child: Container(height: 12, color: color),
    );
  }
}

class _SplitLegend extends StatelessWidget {
  const _SplitLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 11.5, color: p.ink2)),
      ],
    );
  }
}

/// One row of the reduce list: brand tile, name + time, tag pill
/// (tap to change the tag), and a -10m chip that drops the daily limit
/// by ten minutes.
class _ReduceRow extends StatelessWidget {
  const _ReduceRow({required this.state, required this.app});

  final AppState state;
  final AppUsageEntry app;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          BrandTile(appName: app.appName, size: 38, radius: 11),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.appName,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatMinutes(app.minutesToday)} today'
                  '${app.dailyLimitMinutes != null ? ' · limit ${formatMinutes(app.dailyLimitMinutes!)}' : ''}',
                  style: TextStyle(fontSize: 11.5, color: p.ink2),
                ),
              ],
            ),
          ),
          PopupMenuButton<UsageTag>(
            tooltip: 'Tag this app',
            onSelected: (tag) => state.setUsageTag(app.packageName, tag),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: UsageTag.productive,
                child: Text('Productive'),
              ),
              PopupMenuItem(
                value: UsageTag.nonProductive,
                child: Text('Non-productive'),
              ),
              PopupMenuItem(
                value: UsageTag.unclassified,
                child: Text('You decide'),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: p.dangerBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Non-productive',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: p.dangerText,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              final current =
                  app.dailyLimitMinutes ?? app.minutesToday;
              state.setAppLimit(
                app.packageName,
                (current - 10).clamp(0, 240),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: p.surface2,
                border: Border.all(color: p.line),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '-10m',
                style: AppTheme.mono(context, size: 11.5, color: p.ink),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Unclassified app row: three tag chips, same actions as before.
class _TagRow extends StatelessWidget {
  const _TagRow({required this.state, required this.app});

  final AppState state;
  final AppUsageEntry app;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          BrandTile(appName: app.appName, size: 34, radius: 10),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.appName,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${formatMinutes(app.minutesToday)} today',
                  style: TextStyle(fontSize: 11.5, color: p.ink2),
                ),
              ],
            ),
          ),
          _TagChip(
            label: 'Productive',
            onTap: () =>
                state.setUsageTag(app.packageName, UsageTag.productive),
          ),
          const SizedBox(width: 6),
          _TagChip(
            label: 'Non-productive',
            onTap: () =>
                state.setUsageTag(app.packageName, UsageTag.nonProductive),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: p.surface2,
          border: Border.all(color: p.line),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
