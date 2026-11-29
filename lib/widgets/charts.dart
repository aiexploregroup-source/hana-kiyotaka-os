import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/hana_theme.dart';
import '../utils/date_utils.dart';

// -----------------------------------------------------------------------------
// Shared helpers
// -----------------------------------------------------------------------------

void _drawText(
  Canvas canvas,
  String text,
  Offset offset,
  TextStyle style, {
  TextAlign align = TextAlign.left,
  double maxWidth = double.infinity,
}) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textAlign: align,
  )..layout(maxWidth: maxWidth);
  var dx = offset.dx;
  if (align == TextAlign.center) dx -= tp.width / 2;
  if (align == TextAlign.right) dx -= tp.width;
  tp.paint(canvas, Offset(dx, offset.dy));
}

Path _smoothPath(List<Offset> points) {
  if (points.isEmpty) return Path();
  final path = Path()..moveTo(points.first.dx, points.first.dy);
  if (points.length == 1) return path;
  for (var i = 0; i < points.length - 1; i++) {
    final p0 = i == 0 ? points[i] : points[i - 1];
    final p1 = points[i];
    final p2 = points[i + 1];
    final p3 = i + 2 < points.length ? points[i + 2] : p2;
    final cp1 = Offset(
      p1.dx + (p2.dx - p0.dx) / 6,
      p1.dy + (p2.dy - p0.dy) / 6,
    );
    final cp2 = Offset(
      p2.dx - (p3.dx - p1.dx) / 6,
      p2.dy - (p3.dy - p1.dy) / 6,
    );
    path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p2.dx, p2.dy);
  }
  return path;
}

void _dashedLine(Canvas canvas, Offset a, Offset b, Paint paint) {
  const dash = 5.0;
  const gap = 4.0;
  final total = (b - a).distance;
  final dir = (b - a) / total;
  var travelled = 0.0;
  while (travelled < total) {
    final end = math.min(travelled + dash, total);
    canvas.drawLine(a + dir * travelled, a + dir * end, paint);
    travelled = end + gap;
  }
}

void _tooltip(
  Canvas canvas,
  Size size,
  Offset anchor,
  String title,
  String value,
  HanaColors c,
) {
  final titleTp = TextPainter(
    text: TextSpan(
      text: title,
      style: TextStyle(fontSize: 9.5, color: c.muted, fontWeight: FontWeight.w500),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final valueTp = TextPainter(
    text: TextSpan(
      text: value,
      style: TextStyle(fontSize: 12, color: c.text, fontWeight: FontWeight.w700),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final w = math.max(titleTp.width, valueTp.width) + 24;
  const h = 48.0;
  final left = (anchor.dx - w / 2)
      .clamp(6.0, math.max(6.0, size.width - w - 6))
      .toDouble();
  var top = anchor.dy - h - 14;
  if (top < 4) top = anchor.dy + 14;
  final rect = RRect.fromRectAndRadius(
    Rect.fromLTWH(left, top, w, h),
    const Radius.circular(10),
  );
  canvas.drawRRect(
    rect.shift(const Offset(0, 4)),
    Paint()
      ..color = Colors.black.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
  );
  canvas.drawRRect(rect, Paint()..color = c.surface);
  canvas.drawRRect(
    rect,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = c.borderStrong,
  );
  titleTp.paint(canvas, Offset(left + 12, top + 9));
  valueTp.paint(canvas, Offset(left + 12, top + 25));
}

String _axisLabel(int minutes) {
  if (minutes <= 0) return '0';
  if (minutes < 60) return '${minutes}m';
  final h = minutes / 60;
  return h == h.roundToDouble() ? '${h.round()}h' : '${h.toStringAsFixed(1)}h';
}

// -----------------------------------------------------------------------------
// Study time area chart
// -----------------------------------------------------------------------------

class StudyAreaChart extends StatefulWidget {
  final List<DayStat> data;
  final double height;
  final int? goalMinutes;
  final bool showGoal;
  final Color? color;

  const StudyAreaChart({
    super.key,
    required this.data,
    this.height = 190,
    this.goalMinutes,
    this.showGoal = false,
    this.color,
  });

  @override
  State<StudyAreaChart> createState() => _StudyAreaChartState();
}

class _StudyAreaChartState extends State<StudyAreaChart> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int? _selected;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectAt(Offset local, Size size) {
    if (widget.data.isEmpty) return;
    const left = 38.0;
    const right = 12.0;
    final plotW = size.width - left - right;
    final t = ((local.dx - left) / plotW).clamp(0.0, 1.0);
    final index = (t * (widget.data.length - 1)).round();
    if (index != _selected) setState(() => _selected = index);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    if (widget.data.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: Center(
          child: Text('No study data yet', style: TextStyle(color: c.muted, fontSize: 12)),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, widget.height);
        return MouseRegion(
          onHover: (event) => _selectAt(event.localPosition, size),
          onExit: (_) => setState(() => _selected = null),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => _selectAt(d.localPosition, size),
            onHorizontalDragUpdate: (d) => _selectAt(d.localPosition, size),
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, __) => CustomPaint(
                  size: size,
                  painter: _AreaPainter(
                    data: widget.data,
                    animation: Curves.easeOutCubic.transform(_controller.value),
                    selected: _selected,
                    color: widget.color ?? c.accent,
                    secondary: c.accent2,
                    c: c,
                    goal: widget.goalMinutes,
                    showGoal: widget.showGoal,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AreaPainter extends CustomPainter {
  final List<DayStat> data;
  final double animation;
  final int? selected;
  final Color color;
  final Color secondary;
  final HanaColors c;
  final int? goal;
  final bool showGoal;

  _AreaPainter({
    required this.data,
    required this.animation,
    required this.selected,
    required this.color,
    required this.secondary,
    required this.c,
    required this.goal,
    required this.showGoal,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const left = 38.0;
    const right = 12.0;
    const top = 18.0;
    const bottom = 28.0;
    final plot = Rect.fromLTRB(left, top, size.width - right, size.height - bottom);
    final maxData = data.fold<int>(0, (m, d) => math.max(m, d.minutes));
    final goalValue = showGoal ? (goal ?? 0) : 0;
    final rawMax = math.max(30, math.max(maxData, goalValue));
    final step = rawMax <= 90 ? 30 : (rawMax <= 240 ? 60 : 120);
    final niceMax = (rawMax / step).ceil() * step;

    final gridPaint = Paint()
      ..color = c.border.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = plot.bottom - plot.height * i / 3;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      _drawText(
        canvas,
        _axisLabel((niceMax * i / 3).round()),
        Offset(0, y - 6),
        TextStyle(fontSize: 9.5, color: c.faint, fontWeight: FontWeight.w500),
      );
    }

    final n = data.length;
    final points = List.generate(n, (i) {
      final x = n == 1 ? plot.center.dx : plot.left + plot.width * i / (n - 1);
      final y = plot.bottom - (data[i].minutes / niceMax) * plot.height;
      return Offset(x, y);
    });

    if (showGoal && goalValue > 0 && goalValue <= niceMax) {
      final gy = plot.bottom - (goalValue / niceMax) * plot.height;
      _dashedLine(
        canvas,
        Offset(plot.left, gy),
        Offset(plot.right, gy),
        Paint()
          ..color = c.amber.withValues(alpha: 0.55)
          ..strokeWidth = 1,
      );
      _drawText(
        canvas,
        'goal',
        Offset(plot.right, gy - 14),
        TextStyle(fontSize: 9, color: c.amber, fontWeight: FontWeight.w600),
        align: TextAlign.right,
      );
    }

    final path = _smoothPath(points);
    final area = Path.from(path)
      ..lineTo(points.last.dx, plot.bottom)
      ..lineTo(points.first.dx, plot.bottom)
      ..close();

    canvas.save();
    canvas.clipRect(Rect.fromLTRB(plot.left - 2, 0, plot.left + plot.width * animation + 2, size.height));
    canvas.drawPath(
      area,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(plot.center.dx, plot.top),
          Offset(plot.center.dx, plot.bottom),
          [color.withValues(alpha: 0.30), color.withValues(alpha: 0.015)],
        ),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = ui.Gradient.linear(
          Offset(plot.left, 0),
          Offset(plot.right, 0),
          [color, secondary],
        ),
    );
    canvas.restore();

    // X labels.
    final labelEvery = n <= 8 ? 1 : (n / 6).ceil();
    for (var i = 0; i < n; i++) {
      if (i != 0 && i != n - 1 && i % labelEvery != 0) continue;
      final align = i == 0
          ? TextAlign.left
          : (i == n - 1 ? TextAlign.right : TextAlign.center);
      _drawText(
        canvas,
        DateFormatLite.short(data[i].date),
        Offset(points[i].dx, plot.bottom + 9),
        TextStyle(fontSize: 9.5, color: c.faint, fontWeight: FontWeight.w500),
        align: align,
      );
    }

    // Last point marker.
    final last = points.last;
    canvas.drawCircle(last, 4.5, Paint()..color = c.surface);
    canvas.drawCircle(last, 3, Paint()..color = color);

    if (selected != null && selected! < points.length) {
      final p = points[selected!];
      final vPaint = Paint()
        ..color = color.withValues(alpha: 0.35)
        ..strokeWidth = 1;
      canvas.drawLine(Offset(p.dx, plot.top), Offset(p.dx, plot.bottom), vPaint);
      canvas.drawCircle(p, 8, Paint()..color = color.withValues(alpha: 0.16));
      canvas.drawCircle(p, 4.5, Paint()..color = c.surface);
      canvas.drawCircle(p, 3.4, Paint()..color = color);
      _tooltip(
        canvas,
        size,
        p,
        DateFormatLite.medium(data[selected!].date),
        '${formatMinutes(data[selected!].minutes)} studied',
        c,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AreaPainter old) =>
      old.animation != animation ||
      old.selected != selected ||
      old.data != data ||
      old.color != color ||
      old.c != c;
}

// -----------------------------------------------------------------------------
// Tasks completed bar chart
// -----------------------------------------------------------------------------

class TaskBarChart extends StatefulWidget {
  final List<DayStat> data;
  final double height;
  final Color? color;

  const TaskBarChart({
    super.key,
    required this.data,
    this.height = 180,
    this.color,
  });

  @override
  State<TaskBarChart> createState() => _TaskBarChartState();
}

class _TaskBarChartState extends State<TaskBarChart> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int? _selected;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectAt(Offset local, Size size) {
    if (widget.data.isEmpty) return;
    const left = 24.0;
    const right = 8.0;
    final plotW = size.width - left - right;
    final t = ((local.dx - left) / plotW).clamp(0.0, 1.0);
    final index = (t * widget.data.length).floor().clamp(0, widget.data.length - 1);
    if (index != _selected) setState(() => _selected = index);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    if (widget.data.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: Center(child: Text('No targets completed yet', style: TextStyle(fontSize: 12, color: c.muted))),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, widget.height);
        return MouseRegion(
          onHover: (e) => _selectAt(e.localPosition, size),
          onExit: (_) => setState(() => _selected = null),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => _selectAt(d.localPosition, size),
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, __) => CustomPaint(
                  size: size,
                  painter: _BarPainter(
                    data: widget.data,
                    animation: Curves.easeOutCubic.transform(_controller.value),
                    selected: _selected,
                    color: widget.color ?? c.mint,
                    c: c,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BarPainter extends CustomPainter {
  final List<DayStat> data;
  final double animation;
  final int? selected;
  final Color color;
  final HanaColors c;

  _BarPainter({
    required this.data,
    required this.animation,
    required this.selected,
    required this.color,
    required this.c,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const left = 24.0;
    const right = 8.0;
    const top = 16.0;
    const bottom = 26.0;
    final plot = Rect.fromLTRB(left, top, size.width - right, size.height - bottom);
    final maxData = data.fold<int>(0, (m, d) => math.max(m, d.tasksDone));
    final niceMax = math.max(4, ((maxData + 1) / 4).ceil() * 4);

    final gridPaint = Paint()
      ..color = c.border.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = plot.bottom - plot.height * i / 2;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      _drawText(
        canvas,
        '${(niceMax * i / 2).round()}',
        Offset(0, y - 6),
        TextStyle(fontSize: 9.5, color: c.faint),
      );
    }

    final n = data.length;
    final slot = plot.width / n;
    final barW = (slot * 0.48).clamp(5.0, 24.0);
    for (var i = 0; i < n; i++) {
      final value = data[i].tasksDone;
      final cx = plot.left + slot * (i + 0.5);
      final fullH = (value / niceMax) * plot.height;
      final h = fullH * animation;
      final isSelected = selected == i;
      final isLast = i == n - 1;
      final track = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, plot.bottom - 2), width: barW, height: math.max(4, fullH)),
        Radius.circular(barW / 2),
      );
      canvas.drawRRect(
        track,
        Paint()..color = c.surfaceHi.withValues(alpha: 0.65),
      );
      if (value > 0 && h > 1) {
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTRB(cx - barW / 2, plot.bottom - h, cx + barW / 2, plot.bottom),
          Radius.circular(barW / 2),
        );
        canvas.drawRRect(
          rect,
          Paint()
            ..shader = ui.Gradient.linear(
              Offset(0, plot.bottom - h),
              Offset(0, plot.bottom),
              [color, color.withValues(alpha: 0.45)],
            ),
        );
      }
      if (isSelected || isLast) {
        canvas.drawCircle(
          Offset(cx, plot.bottom - h - 8),
          2.5,
          Paint()..color = isSelected ? color : color.withValues(alpha: 0.4),
        );
      }

      final labelEvery = n <= 8 ? 1 : (n / 6).ceil();
      if (i == 0 || i == n - 1 || i % labelEvery == 0) {
        _drawText(
          canvas,
          DateFormatLite.short(data[i].date),
          Offset(cx, plot.bottom + 9),
          TextStyle(fontSize: 9.5, color: c.faint),
          align: i == 0 ? TextAlign.left : (i == n - 1 ? TextAlign.right : TextAlign.center),
        );
      }
    }

    if (selected != null) {
      final i = selected!;
      final cx = plot.left + slot * (i + 0.5);
      final value = data[i].tasksDone;
      final h = (value / niceMax) * plot.height;
      final anchor = Offset(cx, plot.bottom - h);
      _tooltip(
        canvas,
        size,
        anchor,
        DateFormatLite.medium(data[i].date),
        '$value ${value == 1 ? 'target' : 'targets'} completed',
        c,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarPainter old) =>
      old.animation != animation || old.selected != selected || old.data != data || old.c != c;
}

// -----------------------------------------------------------------------------
// Subject donut
// -----------------------------------------------------------------------------

class SubjectDonut extends StatefulWidget {
  final List<SubjectStat> data;
  final double size;
  final double strokeWidth;

  const SubjectDonut({
    super.key,
    required this.data,
    this.size = 176,
    this.strokeWidth = 17,
  });

  @override
  State<SubjectDonut> createState() => _SubjectDonutState();
}

class _SubjectDonutState extends State<SubjectDonut> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final total = widget.data.fold<int>(0, (s, e) => s + e.minutes);
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          final t = Curves.easeOutCubic.transform(_controller.value);
          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _DonutPainter(
                  data: widget.data,
                  colors: c.chartPalette,
                  track: c.surfaceHi,
                  progress: t,
                  strokeWidth: widget.strokeWidth,
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      total == 0 ? '—' : formatMinutes(total, compact: true),
                      style: const TextStyle(
                        fontFamily: 'InterDisplay',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'studied',
                      style: TextStyle(fontSize: 10.5, color: c.muted),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<SubjectStat> data;
  final List<Color> colors;
  final Color track;
  final double progress;
  final double strokeWidth;

  _DonutPainter({
    required this.data,
    required this.colors,
    required this.track,
    required this.progress,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2 - 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = track;
    canvas.drawCircle(center, radius, trackPaint);

    final total = data.fold<int>(0, (s, e) => s + e.minutes);
    if (total == 0) return;
    var start = -math.pi / 2;
    const gap = 0.035;
    for (var i = 0; i < data.length; i++) {
      final fraction = data[i].minutes / total;
      final sweep = fraction * math.pi * 2 * progress;
      if (sweep <= 0.002) continue;
      final color = colors[i % colors.length];
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = color;
      final effectiveSweep = data.length == 1 ? sweep : math.max(0.012, sweep - gap);
      canvas.drawArc(rect, start + gap / 2, effectiveSweep, false, paint);
      start += fraction * math.pi * 2;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.progress != progress || old.data != data || old.colors != colors;
}

class SubjectLegend extends StatelessWidget {
  final List<SubjectStat> data;
  final int maxItems;

  const SubjectLegend({super.key, required this.data, this.maxItems = 6});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    if (data.isEmpty) {
      return Text('No subject data yet', style: TextStyle(fontSize: 12, color: c.muted));
    }
    final total = data.fold<int>(0, (s, e) => s + e.minutes);
    final items = data.take(maxItems).toList();
    return Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: c.chartPalette[i % c.chartPalette.length],
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    items[i].subject,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: c.text),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${((items[i].minutes / total) * 100).round()}%',
                  style: TextStyle(fontSize: 10.5, color: c.muted, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 42,
                  child: Text(
                    formatMinutes(items[i].minutes, compact: true),
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: 10.5, color: c.faint),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Consistency heatmap
// -----------------------------------------------------------------------------

class StudyHeatmap extends StatefulWidget {
  final Map<String, int> minutesByDay;
  final int weeks;

  const StudyHeatmap({
    super.key,
    required this.minutesByDay,
    this.weeks = 16,
  });

  @override
  State<StudyHeatmap> createState() => _StudyHeatmapState();
}

class _StudyHeatmapState extends State<StudyHeatmap> {
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final today = dateOnly(DateTime.now());
    final start = startOfWeek(today).subtract(Duration(days: (widget.weeks - 1) * 7));
    return LayoutBuilder(
      builder: (context, constraints) {
        const left = 24.0;
        const gap = 3.0;
        final available = constraints.maxWidth - left;
        final cell = ((available - gap * (widget.weeks - 1)) / widget.weeks).clamp(8.0, 18.0);
        final gridW = cell * widget.weeks + gap * (widget.weeks - 1);
        final gridH = cell * 7 + gap * 6;
        final height = gridH + 24;
        final size = Size(gridW + left, height);
        final selected = _selected;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) {
                final local = details.localPosition;
                final col = ((local.dx - left) / (cell + gap)).floor();
                final row = ((local.dy - 20) / (cell + gap)).floor();
                if (col < 0 || col >= widget.weeks || row < 0 || row > 6) return;
                final date = start.add(Duration(days: col * 7 + row));
                setState(() => _selected = date);
              },
              child: RepaintBoundary(
                child: CustomPaint(
                  size: size,
                  painter: _HeatmapPainter(
                    start: start,
                    weeks: widget.weeks,
                    cell: cell,
                    gap: gap,
                    minutes: widget.minutesByDay,
                    selected: selected,
                    c: c,
                    today: today,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (selected != null) ...[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${DateFormatLite.medium(selected)} · ${formatMinutes(widget.minutesByDay[dateKey(selected)] ?? 0)}',
                    style: TextStyle(fontSize: 10.5, color: c.muted),
                  ),
                ] else
                  Text(
                    'Tap a day to inspect your consistency',
                    style: TextStyle(fontSize: 10.5, color: c.faint),
                  ),
                const Spacer(),
                Text('Less', style: TextStyle(fontSize: 9.5, color: c.faint)),
                const SizedBox(width: 5),
                for (var i = 0; i < 5; i++) ...[
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: i == 0
                          ? (c.isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFE9E6F0))
                          : c.accent.withValues(alpha: 0.15 + i * 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
                const SizedBox(width: 5),
                Text('More', style: TextStyle(fontSize: 9.5, color: c.faint)),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  final DateTime start;
  final int weeks;
  final double cell;
  final double gap;
  final Map<String, int> minutes;
  final DateTime? selected;
  final HanaColors c;
  final DateTime today;

  _HeatmapPainter({
    required this.start,
    required this.weeks,
    required this.cell,
    required this.gap,
    required this.minutes,
    required this.selected,
    required this.c,
    required this.today,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const left = 24.0;
    const top = 20.0;

    for (var col = 0; col < weeks; col++) {
      final weekDate = start.add(Duration(days: col * 7));
      final monthLabel = DateFormatLite.monthShort(weekDate);
      final previous = col == 0 ? null : DateFormatLite.monthShort(weekDate.subtract(const Duration(days: 7)));
      if (col == 0 || (monthLabel != previous && weekDate.day <= 7)) {
        _drawText(
          canvas,
          monthLabel,
          Offset(left + col * (cell + gap), 0),
          TextStyle(fontSize: 9.5, color: c.faint, fontWeight: FontWeight.w500),
        );
      }
    }

    for (final row in [0, 2, 4]) {
      final label = ['Mon', 'Wed', 'Fri'][row ~/ 2];
      _drawText(
        canvas,
        label,
        Offset(0, top + row * (cell + gap) + cell / 2 - 5),
        TextStyle(fontSize: 8.5, color: c.faint),
      );
    }

    final maxMinutes = minutes.values.fold<int>(0, (m, v) => math.max(m, v));
    final thresholds = [0.12, 0.32, 0.58, 0.82].map((f) => math.max(1, (maxMinutes * f).round())).toList();

    for (var col = 0; col < weeks; col++) {
      for (var row = 0; row < 7; row++) {
        final date = start.add(Duration(days: col * 7 + row));
        final value = minutes[dateKey(date)] ?? 0;
        var level = 0;
        if (value > 0) {
          level = 1;
          if (value >= thresholds[0]) level = 2;
          if (value >= thresholds[1]) level = 3;
          if (value >= thresholds[2]) level = 4;
          if (value >= thresholds[3]) level = 5;
        }
        final color = level == 0
            ? (c.isDark ? Colors.white.withValues(alpha: 0.055) : const Color(0xFFE9E6F0))
            : c.accent.withValues(alpha: [0.0, 0.24, 0.42, 0.64, 0.82, 1.0][level]);
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(left + col * (cell + gap), top + row * (cell + gap), cell, cell),
          const Radius.circular(3),
        );
        canvas.drawRRect(rect, Paint()..color = color);
        if (isSameDay(date, today)) {
          canvas.drawRRect(
            rect,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.2
              ..color = c.text.withValues(alpha: 0.55),
          );
        }
        if (selected != null && isSameDay(date, selected)) {
          canvas.drawRRect(
            rect.inflate(1.5),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6
              ..color = c.accent,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HeatmapPainter old) =>
      old.selected != selected || old.minutes != minutes || old.c != c || old.start != start;
}

// -----------------------------------------------------------------------------
// Weekday pattern
// -----------------------------------------------------------------------------

class WeekdayPatternChart extends StatelessWidget {
  final List<double> averages;
  final double height;
  final Color? color;

  const WeekdayPatternChart({
    super.key,
    required this.averages,
    this.height = 150,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final maxV = averages.fold<double>(0, (m, v) => math.max(m, v));
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 7; i++) ...[
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    maxV == 0 ? '' : formatMinutes(averages[i].round(), compact: true),
                    style: TextStyle(fontSize: 8.5, color: c.faint),
                  ),
                  const SizedBox(height: 5),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: maxV == 0 ? 0 : averages[i] / maxV),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOutCubic,
                    builder: (_, t, __) => Container(
                      height: math.max(4, (height - 42) * t),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            (color ?? c.accent).withValues(alpha: 0.35),
                            color ?? c.accent,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    ['M', 'T', 'W', 'T', 'F', 'S', 'S'][i],
                    style: TextStyle(
                      fontSize: 9.5,
                      color: averages[i] == maxV && maxV > 0 ? c.text : c.faint,
                      fontWeight: averages[i] == maxV && maxV > 0 ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (i != 6) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Radial progress ring
// -----------------------------------------------------------------------------

class RadialRing extends StatelessWidget {
  final double value;
  final double size;
  final double strokeWidth;
  final Gradient gradient;
  final Color? track;
  final Widget? child;
  final bool glow;
  final Duration duration;

  const RadialRing({
    super.key,
    required this.value,
    required this.size,
    this.strokeWidth = 10,
    required this.gradient,
    this.track,
    this.child,
    this.glow = false,
    this.duration = const Duration(milliseconds: 650),
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder: (context, v, _) {
          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _RingPainter(
                  value: v,
                  strokeWidth: strokeWidth,
                  gradient: gradient,
                  track: track ?? c.surfaceHi,
                  glow: glow,
                  accent: c.accent,
                ),
              ),
              if (child != null) Center(child: child),
            ],
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;
  final double strokeWidth;
  final Gradient gradient;
  final Color track;
  final bool glow;
  final Color accent;

  _RingPainter({
    required this.value,
    required this.strokeWidth,
    required this.gradient,
    required this.track,
    required this.glow,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = track,
    );

    if (value <= 0) return;
    final shader = gradient.createShader(rect);
    final sweep = math.pi * 2 * value;
    if (glow) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..color = accent.withValues(alpha: 0.30)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..shader = shader,
    );

    if (value < 0.999) {
      final endAngle = -math.pi / 2 + sweep;
      final end = center + Offset(math.cos(endAngle), math.sin(endAngle)) * radius;
      canvas.drawCircle(end, strokeWidth * 0.24, Paint()..color = Colors.white.withValues(alpha: 0.9));
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.value != value || old.strokeWidth != strokeWidth || old.track != track || old.glow != glow;
}

// -----------------------------------------------------------------------------
// Tiny date formatter (avoids repeated intl lookups in painters)
// -----------------------------------------------------------------------------

class DateFormatLite {
  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  static String short(DateTime d) => '${_months[d.month - 1]} ${d.day}';
  static String medium(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';
  static String monthShort(DateTime d) => _months[d.month - 1];
}
