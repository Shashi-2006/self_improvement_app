// ─────────────────────────────────────────────────────────────────────────────
// WEEKLY ORBIT RECAP — the dynamic end-of-week show from the spec.
//
// SEQUENCE (exactly as decided 25 Nov 2026):
//  1. On load, the top wasting apps fly in ONE BY ONE, biggest first, and
//     circle fast around the centre total.
//  2. The orbit stops and the TOP app pops up — "this was the top app which
//     utilized most of the time" — with its weekly time.
//  3. That app's logo then runs in the background while its detail card is
//     shown, then the next app's logo takes over for the next card.
//  4. After all apps, the deltas vs last week (+1h 20m / −40m) and the
//     reality check appear.
//
// The stage looks like the mockup: dashed rings, an 88px centre total, the
// apps as rounded brand tiles with rank badges, the detail card floating
// over the stage, and the app's own logo running behind it. "Logos" are
// coloured tiles with the app's tag letters — no image files, no trademark
// logos shipped in the repo.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'glass.dart';

/// Brand tile colours for the orbit icons (from the mockup).
const Map<String, Color> _appColours = {
  'Instagram': Color(0xFFE1306C),
  'YouTube': Color(0xFFC62F2F),
  'TikTok': Color(0xFF22252A),
  'Snapchat': Color(0xFFC9A227),
  'Facebook': Color(0xFF1877F2),
  'WhatsApp': Color(0xFF1F9D55),
  'LinkedIn': Color(0xFF1D6FB8),
  'Netflix': Color(0xFFE50914),
  'X': Color(0xFF000000),
  'Reddit': Color(0xFFFF4500),
  'Games': Color(0xFF3F6212),
  'Mobile games': Color(0xFF3F6212),
  'LeetCode': Color(0xFF8A6D1B),
};

Color appColour(String name) => _appColours[name] ?? AppTheme.sky;

class OrbitRecap extends StatefulWidget {
  const OrbitRecap({super.key, required this.apps, required this.realityCheck});

  /// Top wasting apps, biggest first.
  final List<AppUsageEntry> apps;

  /// The projection text shown at the end.
  final String realityCheck;

  @override
  State<OrbitRecap> createState() => _OrbitRecapState();
}

class _OrbitRecapState extends State<OrbitRecap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// Index of the app currently showcased (-1 = still orbiting).
  int get _showcaseIndex {
    if (widget.apps.isEmpty) return -1;
    final progress = _controller.value;
    if (progress < 0.5) return -1;
    final slice = 0.5 / widget.apps.length;
    final index = ((progress - 0.5) / slice).floor();
    return index.clamp(0, widget.apps.length - 1);
  }

  bool get _finished => _controller.value >= 1.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3 + widget.apps.length * 2),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant OrbitRecap oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Compare by content, not identity: the parent rebuilds the apps list
    // fresh on every notify (and the status-bar clock ticks every 20s), so
    // an identity check would restart the show - and hide the finished
    // sections - every 20 seconds. Only replay when the apps or their
    // minutes actually change.
    if (!_sameApps(oldWidget.apps, widget.apps)) {
      _controller
        ..reset()
        ..forward();
    }
  }

  static bool _sameApps(List<AppUsageEntry> a, List<AppUsageEntry> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].packageName != b[i].packageName ||
          a[i].minutesToday != b[i].minutesToday) {
        return false;
      }
    }
    return true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    if (widget.apps.isEmpty) {
      return const AppCard(
        child: Text('No wasted time this week — nothing to orbit.'),
      );
    }
    final totalMinutes =
        widget.apps.fold<int>(0, (sum, a) => sum + a.minutesToday * 7);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final showcase = _showcaseIndex;
        final orbiting = showcase < 0;
        final finished = _finished;
        return Column(
          children: [
            // ── The stage: rings, centre total, orbiting tiles ────────
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final radius =
                    math.max(78.0, math.min(99.0, width / 2 - 52));
                const centerY = 272 * 0.46;                return Container(
                  height: 272,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: p.line),
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.15),
                      radius: 1.1,
                      colors: [p.orbitBgCenter, p.orbitBgEdge],
                      stops: const [0.0, 0.68],
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: Stack(
                      children: [
                        // Dashed outer ring + solid inner ring.
                        Positioned(
                          left: width / 2 - 99,
                          top: centerY - 99,
                          child: Container(
                            width: 198,
                            height: 198,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: p.orbitRing,
                                width: 1.5,
                                style: BorderStyle.solid,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: width / 2 - 64,
                          top: centerY - 64,
                          child: Container(
                            width: 128,
                            height: 128,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: p.orbitRing2,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                        // Centre total. The Column sizes to its content
                        // (mainAxisSize.min inside a Center) so a long
                        // total can never overflow the 88px circle.
                        Positioned(
                          left: width / 2 - 44,
                          top: centerY - 44,
                          child: Container(
                            width: 88,
                            height: 88,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: p.accentSoft,
                              border: Border.all(color: p.accentLine),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    formatMinutes(totalMinutes),
                                    style: AppTheme.mono(
                                      context,
                                      size: 15,
                                      color: p.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'on these ${widget.apps.length} apps\n'
                                    'this week',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      color: p.ink2,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Background logo of the showcased app.
                        if (showcase >= 0)
                          _BackgroundLogo(
                            app: widget.apps[showcase],
                            progress: _controller.value,
                            stageWidth: width,
                          ),
                        // The orbiting tiles.
                        for (var i = 0; i < widget.apps.length; i++)
                          _orbitIcon(
                            i,
                            orbiting,
                            showcase,
                            width,
                            centerY,
                            radius,
                          ),
                        // Caption pill (top app pops out).
                        if (showcase == 0)
                          Positioned(
                            left: 10,
                            right: 10,
                            top: 10,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: p.orbitPanel,
                                  border: Border.all(color: p.amberLine),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text.rich(
                                  TextSpan(
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: p.amberInk,
                                      height: 1.45,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: '#1 · ${widget.apps[0].appName}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: p.amberStrong,
                                        ),
                                      ),
                                      const TextSpan(
                                        text: ' - this was the top app which '
                                            'utilized most of the time · ',
                                      ),
                                      TextSpan(
                                        text: formatMinutes(
                                          widget.apps[0].minutesToday * 7,
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const TextSpan(text: ' this week'),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        // Detail card (bottom of the stage).
                        if (showcase >= 0)
                          Positioned(
                            left: 12,
                            right: 12,
                            bottom: 36,
                            child: _DetailCard(
                              app: widget.apps[showcase],
                              index: showcase,
                              count: widget.apps.length,
                            ),
                          ),
                        // Status line.
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 10,
                          child: Text(
                            finished
                                ? 'That\'s your week in orbit - now the '
                                    'choice for next week is yours.'
                                : orbiting
                                    ? 'Spinning fast - your top wasters are '
                                        'circling…'
                                    : showcase == 0
                                        ? 'Orbit\'s in the background now - '
                                            '${widget.apps[0].appName}\'s '
                                            'time, with its logo running '
                                            'behind it…'
                                        : 'Now ${widget.apps[showcase].appName} '
                                            '- its logo takes over the '
                                            'background…',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: p.ink2,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            // ── Controls ───────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: GlassButton(
                    label: finished ? '↻ Replay orbit recap' : '▶ Play orbit recap',
                    enabled: !_controller.isAnimating || finished,
                    onPressed: () {
                      _controller
                        ..reset()
                        ..forward();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GhostButton(
                    label: 'Skip to results',
                    onPressed: () {
                      _controller.value = 1.0;
                    },
                  ),
                ),
              ],
            ),
            // ── Net change + deltas + reality (after the show) ────────
            if (finished) ...[
              const SizedBox(height: 12),
              _NetBox(apps: widget.apps),
              const SizedBox(height: 6),
              _DeltasList(apps: widget.apps),
              const SizedBox(height: 12),
              _RealityBox(
                apps: widget.apps,
                realityCheck: widget.realityCheck,
              ),
            ],
          ],
        );
      },
    );
  }

  /// One app tile on the orbit. Entrance is staggered: app i flies in
  /// during its own slice of the first half, then the whole ring spins
  /// fast and eases to a stop.
  Widget _orbitIcon(
    int index,
    bool orbiting,
    int showcase,
    double stageWidth,
    double centerY,
    double radius,
  ) {
    final p = AppTheme.paletteOf(context);
    final app = widget.apps[index];
    final count = widget.apps.length;
    final baseAngle = (2 * math.pi * index / count) - math.pi / 2;
    final spin = orbiting
        ? Curves.easeOut.transform(
              (_controller.value / 0.5).clamp(0.0, 1.0),
            ) *
            4 *
            math.pi
        : 4 * math.pi;
    final angle = baseAngle + spin;
    final entranceStart = index * 0.08;
    final entrance = Curves.easeOut.transform(
      ((_controller.value - entranceStart) / 0.25).clamp(0.0, 1.0),
    );
    final maxM = widget.apps
        .map((a) => a.minutesToday)
        .reduce((a, b) => a > b ? a : b);
    final size = (36 + (app.minutesToday / maxM) * 16) * entrance;
    if (size <= 1) return const SizedBox.shrink();
    final isShowcased = index == showcase;
    final isTop = index == 0;
    final cx = stageWidth / 2 + math.cos(angle) * radius;
    final cy = centerY + math.sin(angle) * radius;
    final scale = isShowcased ? 1.25 : 1.0;
    return Positioned(
      left: cx - (size * scale) / 2,
      top: cy - (size * scale) / 2,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size * scale,
            height: size * scale,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isShowcased ? p.amber : p.oiBorder,
                width: isShowcased ? 2.5 : 1.5,
              ),
              boxShadow: p.popShadow,
              gradient: app.appName == 'Instagram'
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFB13AA8), Color(0xFFE2703A)],
                    )
                  : null,
              color: app.appName == 'Instagram'
                  ? null
                  : appColour(app.appName),
            ),
            alignment: Alignment.center,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  BrandTile.tagFor(app.appName),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: size >= 48 ? 12 : 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Positioned(
                  top: -7,
                  right: -7,
                  child: Container(
                    width: 17,
                    height: 17,
                    decoration: BoxDecoration(
                      color: p.rkBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: p.bg, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: p.rkInk,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: isTop && !orbiting ? p.amber : p.orbitChip,
              border: Border.all(
                color: isTop && !orbiting ? p.amber : p.oiBorder,
              ),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '#${index + 1} · ${app.appName}',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: isTop && !orbiting ? const Color(0xFF231A02) : p.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The showcased app's logo, running on a small circular path behind the
/// detail card, like the mockup's .orbit-bg-logo.
class _BackgroundLogo extends StatelessWidget {
  const _BackgroundLogo({
    required this.app,
    required this.progress,
    required this.stageWidth,
  });

  final AppUsageEntry app;
  final double progress;
  final double stageWidth;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final cx = stageWidth / 2;
    const cy = 272 * 0.36;
    final angle = progress * math.pi * 4;
    final left = cx + math.cos(angle) * 52 - 58;
    final top = cy + math.sin(angle) * 30 - 58;
    return Positioned(
      left: left,
      top: top,
      child: Opacity(
        opacity: 0.42,
        child: Transform.rotate(
          angle: math.sin(angle) * 0.12,
          child: Container(
            width: 116,
            height: 116,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: p.oiBorder, width: 2),
              boxShadow: p.popShadow,
              gradient: app.appName == 'Instagram'
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFB13AA8), Color(0xFFE2703A)],
                    )
                  : null,
              color: app.appName == 'Instagram'
                  ? null
                  : appColour(app.appName),
            ),
            alignment: Alignment.center,
            child: Text(
              BrandTile.tagFor(app.appName),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The detail card floating over the stage for the showcased app.
class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.app,
    required this.index,
    required this.count,
  });

  final AppUsageEntry app;
  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final thisWeek = app.minutesToday * 7;
    final diff = app.weeklyDeltaMinutes;
    final up = diff > 0;
    final label = index == 0
        ? 'This was the top app which utilized most of the time'
        : '${index + 1}${_ordinalSuffix(index + 1)} biggest this week';
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
      decoration: BoxDecoration(
        color: p.orbitPanel,
        border: Border.all(color: p.accentLine),
        borderRadius: BorderRadius.circular(16),
        boxShadow: p.popShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              BrandTile(appName: app.appName, size: 38, radius: 11),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#${index + 1} · ${app.appName}',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: p.amberStrong,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatMinutes(thisWeek),
                    style: AppTheme.mono(context, size: 17, color: p.ink),
                  ),
                  Text(
                    'this week',
                    style: TextStyle(fontSize: 10, color: p.ink2),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Last week ${formatMinutes(app.minutesLastWeek)} · its '
                  'logo is running behind this card',
                  style: TextStyle(fontSize: 11.5, color: p.ink2),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: up ? p.deltaUpBg : p.deltaDownBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  up
                      ? '▲ +${formatMinutes(diff)} vs last week'
                      : '▼ −${formatMinutes(diff.abs())} · time back',
                  style: AppTheme.mono(
                    context,
                    size: 11,
                    color: up ? p.deltaUpInk : p.deltaDownInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(count, (i) {
              return Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == index ? p.amber : p.orbitRing,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  static String _ordinalSuffix(int n) {
    if (n == 1) return 'st';
    if (n == 2) return 'nd';
    if (n == 3) return 'rd';
    return 'th';
  }
}

/// "Net change: +1h 30m more on these apps than last week (36h 50m →
/// 38h 20m). Three went up, two came down."
class _NetBox extends StatelessWidget {
  const _NetBox({required this.apps});

  final List<AppUsageEntry> apps;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final thisWeek =
        apps.fold<int>(0, (sum, a) => sum + a.minutesToday * 7);
    final lastWeek =
        apps.fold<int>(0, (sum, a) => sum + a.minutesLastWeek);
    final diff = thisWeek - lastWeek;
    final upCount = apps.where((a) => a.weeklyDeltaMinutes > 0).length;
    final downCount = apps.length - upCount;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Text.rich(
        TextSpan(
          style: TextStyle(fontSize: 12.5, color: p.ink2, height: 1.5),
          children: [
            const TextSpan(text: 'Net change: '),
            TextSpan(
              text: diff >= 0
                  ? '+${formatMinutes(diff)} more'
                  : '−${formatMinutes(diff.abs())} less',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: p.dangerText,
              ),
            ),
            TextSpan(
              text: ' on these apps than last week '
                  '(${formatMinutes(lastWeek)} → ${formatMinutes(thisWeek)}). '
                  '$upCount went up, $downCount came down.',
            ),
          ],
        ),
      ),
    );
  }
}

/// One delta row per app: icon, name, this week vs last week, pill.
class _DeltasList extends StatelessWidget {
  const _DeltasList({required this.apps});

  final List<AppUsageEntry> apps;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Column(
      children: [
        for (var i = 0; i < apps.length; i++) ...[
          if (i > 0) Divider(height: 1, color: p.line),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              children: [
                BrandTile(appName: apps[i].appName, size: 30, radius: 9),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        apps[i].appName,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'This week ${formatMinutes(apps[i].minutesToday * 7)} '
                        '· last week ${formatMinutes(apps[i].minutesLastWeek)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: p.ink2,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: apps[i].weeklyDeltaMinutes > 0
                            ? p.deltaUpBg
                            : p.deltaDownBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        apps[i].weeklyDeltaMinutes > 0
                            ? '▲ +${formatMinutes(apps[i].weeklyDeltaMinutes)}'
                            : '▼ −${formatMinutes(apps[i].weeklyDeltaMinutes.abs())}',
                        style: AppTheme.mono(
                          context,
                          size: 12,
                          color: apps[i].weeklyDeltaMinutes > 0
                              ? p.deltaUpInk
                              : p.deltaDownInk,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      apps[i].weeklyDeltaMinutes > 0
                          ? 'more than last week'
                          : 'less · time back',
                      style: TextStyle(fontSize: 10, color: p.ink2),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The reality projection after the orbit: amber box, big mono headline,
/// the projection text.
class _RealityBox extends StatelessWidget {
  const _RealityBox({required this.apps, required this.realityCheck});

  final List<AppUsageEntry> apps;
  final String realityCheck;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final top = apps.first;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.amberBg,
        border: Border.all(color: p.amberLine),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'REALITY CHECK · AFTER THE ORBIT',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: p.amberStrong,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${formatMinutes(top.minutesToday * 7)} on ${top.appName} '
            'this week',
            style: AppTheme.mono(
              context,
              size: 21,
              color: p.amberStrong,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            realityCheck,
            style: TextStyle(
              fontSize: 13,
              color: p.amberInk,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
