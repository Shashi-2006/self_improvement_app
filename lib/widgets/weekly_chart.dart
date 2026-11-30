// Weekly utilisation chart: two bars per day — utilised (green) and
// wasted (orange) — with dashed grid lines at 0 / 2.5 / 5 hours, mono
// value labels above each bar, day labels below, and the footnote
// "Sunday is today so far - the day isn't over."

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/recap_service.dart';
import '../theme/app_theme.dart';

const _maxHours = 5.0;
const _chartHeight = 110.0;
const _gridLabels = ['0h', '2.5h', '5h'];

/// Bar value label, like the mockup: "3.5h", "2h", "1.5h".
String _hoursLabel(int minutes) {
  final hours = minutes / 60;
  final text = hours.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
  return '${text}h';
}

class WeeklyChart extends StatelessWidget {
  const WeeklyChart({super.key, required this.days});

  final List<DaySummary> days;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final isToday = days.length - 1;
    final labels = days.map((d) => d.dayLabel).toList();
    return Column(
      children: [
        SizedBox(
          height: _chartHeight + 18,
          child: CustomPaint(
            size: const Size(double.infinity, _chartHeight + 18),
            painter: _WeeklyChartPainter(
              days: days,
              isToday: isToday,
              utilised: p.accent,
              wasted: p.danger,
              grid: p.line,
              gridLabel: p.ink3,
              value: p.ink,
              todayMarker: p.line,
            ),
          ),
        ),
        // Day labels row.
        Row(
          children: List.generate(labels.length, (i) {
            return Expanded(
              child: Text(
                labels[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight:
                      i == isToday ? FontWeight.w700 : FontWeight.w500,
                  color: i == isToday ? p.ink : p.ink3,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        // Footnote.
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Sunday is today so far - the day isn\'t over.',
            style: TextStyle(fontSize: 11, color: p.ink3, height: 1.45),
          ),
        ),
      ],
    );
  }
}

class LegendDot extends StatelessWidget {
  const LegendDot({super.key, required this.color, required this.label});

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

class _WeeklyChartPainter extends CustomPainter {
  _WeeklyChartPainter({
    required this.days,
    required this.isToday,
    required this.utilised,
    required this.wasted,
    required this.grid,
    required this.gridLabel,
    required this.value,
    required this.todayMarker,
  });

  final List<DaySummary> days;
  final int isToday;
  final Color utilised;
  final Color wasted;
  final Color grid;
  final Color gridLabel;
  final Color value;
  final Color todayMarker;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 24.0;
    const bw = 13.0;
    const slotGap = 2.0;
    final plotW = size.width - leftPad;
    final slot = plotW / days.length;
    const chartTop = 14.0;
    const chartBottom = _chartHeight;

    double yForHours(double h) =>
        chartTop + (_chartHeight - chartTop) * (1 - (h / _maxHours).clamp(0, 1));

    // Grid lines + labels at 0 / 2.5 / 5h.
    final gridPaint = Paint()
      ..color = grid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final labelStyle = TextStyle(
      color: gridLabel,
      fontSize: 9.5,
      fontFamily: 'IBM Plex Mono',
    );
    for (var i = 0; i < _gridLabels.length; i++) {
      final h = i == 0 ? 0.0 : (i == 1 ? 2.5 : 5.0);
      final y = yForHours(h);
      // Dashed grid line.
      _drawDashedLine(
        canvas,
        Offset(leftPad, y),
        Offset(size.width, y),
        gridPaint,
      );
      final tp = TextPainter(
        text: TextSpan(text: _gridLabels[i], style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    // Bars + value labels.
    for (var i = 0; i < days.length; i++) {
      final d = days[i];
      final cx = leftPad + slot * i + slot / 2;
      final uH = (d.utilisedMinutes / 60).clamp(0.0, _maxHours);
      final wH = (d.wastedMinutes / 60).clamp(0.0, _maxHours);
      final uY = yForHours(uH);
      final wY = yForHours(wH);

      // Utilised bar (left).
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(cx - bw - slotGap, uY, cx - slotGap, chartBottom),
          topLeft: const Radius.circular(2),
          topRight: const Radius.circular(2),
        ),
        Paint()..color = utilised,
      );
      // Wasted bar (right).
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(cx + slotGap, wY, cx + bw + slotGap, chartBottom),
          topLeft: const Radius.circular(2),
          topRight: const Radius.circular(2),
        ),
        Paint()..color = wasted,
      );

      // Value labels above each bar (mono 8.5px).
      final valueStyle = TextStyle(
        color: value,
        fontSize: 8.5,
        fontFamily: 'IBM Plex Mono',
      );
      final uText = _hoursLabel(d.utilisedMinutes);
      final wText = _hoursLabel(d.wastedMinutes);
      final uTp = TextPainter(
        text: TextSpan(text: uText, style: valueStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      uTp.paint(
        canvas,
        Offset(cx - bw / 2 - slotGap - uTp.width / 2, uY - 12),
      );
      final wTp = TextPainter(
        text: TextSpan(text: wText, style: valueStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      wTp.paint(
        canvas,
        Offset(cx + bw / 2 + slotGap - wTp.width / 2, wY - 12),
      );

      // Today marker: subtle dashed vertical line under today's slot.
      if (i == isToday) {
        _drawDashedLine(
          canvas,
          Offset(cx, chartTop - 2),
          Offset(cx, chartBottom),
          Paint()
            ..color = todayMarker.withValues(alpha: 0.5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
      }
    }
  }

  void _drawDashedLine(Canvas canvas, Offset from, Offset to, Paint paint) {    const dash = 4.0;
    const gap = 4.0;
    final dx = to.dx - from.dx;
    final dy = to.dy - from.dy;
    final length = math.sqrt(dx * dx + dy * dy);
    if (length == 0) return;
    final ux = dx / length;
    final uy = dy / length;
    var dist = 0.0;
    while (dist < length) {
      final end = (dist + dash).clamp(0.0, length);
      canvas.drawLine(
        Offset(from.dx + ux * dist, from.dy + uy * dist),
        Offset(from.dx + ux * end, from.dy + uy * end),
        paint,
      );
      dist += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyChartPainter old) =>
      old.days != days || old.isToday != isToday;
}
