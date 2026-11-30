// Shared small widgets: section titles, XP labels, progress bars, icon
// chips and brand tiles. Keeping them here avoids copy-pasting the same
// card styling on 5 screens. All sizes and colours come from the mockup.

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A rounded card with the mockup's border and soft shadow.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding, this.color});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.line),
        boxShadow: p.cardShadow,
      ),
      child: child,
    );
  }
}

/// "RIGHT NOW" style eyebrow heading above a section: 11.5px, uppercase,
/// letter-spaced, ink-3 — exactly like the mockup's .secttl.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            text.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.15,
              color: p.ink3,
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// A mono XP label ("80 XP / hour", "+40 XP") in the mockup's accent text.
/// The mockup shows these as plain mono text, not a pill.
class XpChip extends StatelessWidget {
  const XpChip(this.label, {super.key, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Text(
      label,
      textAlign: TextAlign.right,
      style: AppTheme.mono(
        context,
        size: 11.5,
        color: color ?? p.accentText,
      ),
    );
  }
}

/// A thin progress bar (XP-to-next-level, water, streaks). The mockup's
/// bars are 9px with a theme track colour.
class ThinProgress extends StatelessWidget {
  const ThinProgress({
    super.key,
    required this.value,
    this.color,
    this.height = 9,
    this.trackColor,
  });

  /// 0.0 to 1.0.
  final double value;
  final Color? color;
  final double height;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: trackColor ?? p.track,
        valueColor: AlwaysStoppedAnimation<Color>(color ?? p.accent),
      ),
    );
  }
}

/// The 44px tinted icon chip on a habit card (mockup's .hic).
class HabitIconChip extends StatelessWidget {
  const HabitIconChip({
    super.key,
    required this.icon,
    required this.tint,
    required this.iconColor,
  });

  final IconData icon;
  final Color tint;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 22, color: iconColor),
    );
  }
}

/// Brand colours for app tiles, from the mockup. Instagram is a gradient;
/// the rest are flat brand colours. Unknown apps fall back to sky.
class BrandTile extends StatelessWidget {
  const BrandTile({
    super.key,
    required this.appName,
    this.size = 30,
    this.radius = 9,
    this.fontSize,
  });

  final String appName;
  final double size;
  final double radius;
  final double? fontSize;

  static const Map<String, Color> flat = {
    'YouTube': Color(0xFFC62F2F),
    'TikTok': Color(0xFF22252A),
    'Snapchat': Color(0xFFC9A227),
    'Games': Color(0xFF3F6212),
    'Mobile games': Color(0xFF3F6212),
    'WhatsApp': Color(0xFF1F9D55),
    'LinkedIn': Color(0xFF1D6FB8),
    'LeetCode': Color(0xFF8A6D1B),
    'Facebook': Color(0xFF1877F2),
    'Netflix': Color(0xFFE50914),
    'X': Color(0xFF000000),
    'Reddit': Color(0xFFFF4500),
  };

  /// Two-letter tag shown on the tile, like the mockup (IG, YT, TT, ...).
  static String tagFor(String name) {
    const tags = {
      'Instagram': 'IG',
      'YouTube': 'YT',
      'TikTok': 'TT',
      'Snapchat': 'SC',
      'Games': 'GM',
      'Mobile games': 'GM',
      'WhatsApp': 'WA',
      'LinkedIn': 'IN',
      'LeetCode': 'LC',
      'Facebook': 'FB',
      'Netflix': 'NF',
      'Reddit': 'RD',
    };
    final tag = tags[name];
    if (tag != null) return tag;
    final letters = name.replaceAll(RegExp(r'[^A-Za-z]'), '');
    if (letters.length >= 2) return letters.substring(0, 2).toUpperCase();
    return letters.toUpperCase();
  }

  static Color colorFor(String name) =>
      flat[name] ?? AppTheme.sky;

  @override
  Widget build(BuildContext context) {
    final isInstagram = appName == 'Instagram';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: isInstagram
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFB13AA8), Color(0xFFE2703A)],
              )
            : null,
        color: isInstagram ? null : colorFor(appName),
      ),
      alignment: Alignment.center,
      child: Text(
        tagFor(appName),
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize ?? (size >= 44 ? 12 : 10.5),
          fontWeight: FontWeight.w800,
          fontFamily: 'Manrope',
        ),
      ),
    );
  }
}

/// Formats seconds as "12:34".
String formatDuration(int totalSeconds) {
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}';
}

/// Formats minutes as "1h 20m" or "45m".
String formatMinutes(int minutes) {
  if (minutes < 60) return '${minutes}m';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return m == 0 ? '${h}h' : '${h}h ${m}m';
}

/// Formats hours with one decimal, like the mockup's totals ("25.0 h").
String formatHours(double hours) => '${hours.toStringAsFixed(1)} h';

/// "1,240" — thousands separators, like the mockup's XP and rank numbers.
String formatNumber(int n) {
  final s = n.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return n < 0 ? '-${buf.toString()}' : buf.toString();
}
