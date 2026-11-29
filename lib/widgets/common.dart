import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/models.dart';
import '../theme/hana_theme.dart';
import '../utils/date_utils.dart';

class AppBackground extends StatelessWidget {
  const AppBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [c.bg, c.bg2],
                ),
              ),
            ),
          ),
          Positioned(
            top: -260,
            left: -200,
            width: 720,
            height: 720,
            child: _Glow(color: c.accent, opacity: c.isDark ? 0.17 : 0.12),
          ),
          Positioned(
            bottom: -300,
            right: -220,
            width: 780,
            height: 780,
            child: _Glow(color: c.accent3, opacity: c.isDark ? 0.10 : 0.10),
          ),
          Positioned(
            top: 120,
            right: -180,
            width: 520,
            height: 520,
            child: _Glow(color: c.accent2, opacity: c.isDark ? 0.07 : 0.05),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: _GrainPainter(
                color: c.isDark ? Colors.white : const Color(0xFF211A33),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double opacity;
  const _Glow({required this.color, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: opacity), color.withValues(alpha: 0)],
          stops: const [0.0, 1.0],
        ),
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  final Color color;
  _GrainPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    final paint = Paint()..color = color.withValues(alpha: 0.022);
    for (var i = 0; i < 1100; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), rnd.nextDouble() * 0.9 + 0.2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GrainPainter oldDelegate) => oldDelegate.color != color;
}

/// The complete Hana Kiyotaka Study OS logo supplied as artwork.
class LogoBadge extends StatelessWidget {
  final double size;

  const LogoBadge({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Hana Kiyotaka Study OS',
      child: Image.asset(
        'assets/icons/logo.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}

/// SVG wordmark ("Hana Kiyotaka" + "STUDY OS"), tinted to the current theme.
class BrandWordmark extends StatelessWidget {
  final double titleHeight;
  final double subtitleHeight;
  final Color? subtitleColor;

  const BrandWordmark({
    super.key,
    this.titleHeight = 44,
    this.subtitleHeight = 18,
    this.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Semantics(
      label: 'Hana Kiyotaka Study OS',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            'assets/icons/wordmark.svg',
            height: titleHeight,
            colorFilter: ColorFilter.mode(c.text, BlendMode.srcIn),
          ),
          SizedBox(height: subtitleHeight * 0.22),
          SvgPicture.asset(
            'assets/icons/wordmark-sub.svg',
            height: subtitleHeight,
            colorFilter: ColorFilter.mode(subtitleColor ?? c.accent, BlendMode.srcIn),
          ),
        ],
      ),
    );
  }
}

/// Icon + wordmark lockup for bigger brand moments (e.g. settings footer).
class LogoWordmark extends StatelessWidget {
  final double iconSize;
  final double titleHeight;
  final double subtitleHeight;
  final double gap;

  const LogoWordmark({
    super.key,
    this.iconSize = 40,
    this.titleHeight = 30,
    this.subtitleHeight = 13,
    this.gap = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LogoBadge(size: iconSize),
        SizedBox(width: gap),
        BrandWordmark(
          titleHeight: titleHeight,
          subtitleHeight: subtitleHeight,
        ),
      ],
    );
  }
}

/// Header avatar. Shows the user's uploaded photo when they have one;
/// otherwise falls back to the first letter of their name.
class ProfileAvatar extends StatelessWidget {
  final String name;
  final String? imageData;
  final double size;

  const ProfileAvatar({
    super.key,
    required this.name,
    this.imageData,
    this.size = 34,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    Uint8List? bytes;
    if (imageData != null && imageData!.isNotEmpty) {
      try {
        bytes = base64Decode(imageData!);
      } catch (_) {
        bytes = null;
      }
    }
    final initial = name.trim().isEmpty ? 'C' : name.trim().characters.first.toUpperCase();
    Widget fallback = Center(
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: c.accentGradient,
        boxShadow: [
          BoxShadow(
            color: c.accent.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: bytes == null
          ? fallback
          : Image.memory(
              bytes,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            ),
    );
  }
}

class GlassCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final Gradient? gradient;
  final Color? borderColor;
  final VoidCallback? onTap;
  final bool hoverable;
  final bool clip;
  final BoxShadow? shadow;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.radius = 24,
    this.gradient,
    this.borderColor,
    this.onTap,
    this.hoverable = true,
    this.clip = false,
    this.shadow,
  });

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final hovering = widget.hoverable && _hover && widget.onTap != null;
    final radius = BorderRadius.circular(widget.radius);
    Widget content = Padding(padding: widget.padding, child: widget.child);
    if (widget.onTap != null) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: radius,
          child: content,
        ),
      );
    }
    if (widget.clip) {
      content = ClipRRect(borderRadius: radius, child: content);
    }
    return MouseRegion(
      cursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) {
        if (widget.hoverable) setState(() => _hover = true);
      },
      onExit: (_) {
        if (widget.hoverable) setState(() => _hover = false);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        margin: widget.margin,
        transform: Matrix4.translationValues(0, hovering ? -2 : 0, 0),
        decoration: BoxDecoration(
          gradient: widget.gradient ?? c.cardGradient,
          borderRadius: radius,
          border: Border.all(
            color: widget.borderColor ??
                (hovering ? c.accent.withValues(alpha: 0.28) : c.border),
          ),
          boxShadow: widget.shadow != null
              ? [widget.shadow!]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: c.isDark ? 0.20 : 0.055),
                    blurRadius: 30,
                    offset: const Offset(0, 14),
                  ),
                  if (hovering)
                    BoxShadow(
                      color: c.accent.withValues(alpha: 0.08),
                      blurRadius: 42,
                      offset: const Offset(0, 16),
                    ),
                ],
        ),
        child: content,
      ),
    );
  }
}

class GradientButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expand;
  final double height;
  final Gradient? gradient;
  final Color? foreground;

  const GradientButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.expand = false,
    this.height = 46,
    this.gradient,
    this.foreground,
  });

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final enabled = widget.onPressed != null;
    final fg = widget.foreground ?? Colors.white;
    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: widget.height,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        gradient: widget.gradient ?? c.accentGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: c.accent.withValues(alpha: _hover ? 0.38 : 0.24),
                  blurRadius: _hover ? 26 : 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.icon != null) ...[
            Icon(widget.icon, size: 18, color: fg),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover && enabled ? 1.02 : 1,
        duration: const Duration(milliseconds: 160),
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onPressed,
              borderRadius: BorderRadius.circular(14),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

class GhostButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expand;
  final Color? color;

  const GhostButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.expand = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final fg = color ?? c.text;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: c.surfaceAlt.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.border),
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 17, color: fg),
                const SizedBox(width: 7),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: fg,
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

class IconAction extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final bool filled;
  final Color? color;
  final bool active;

  const IconAction({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.size = 38,
    this.filled = false,
    this.color,
    this.active = false,
  });

  @override
  State<IconAction> createState() => _IconActionState();
}

class _IconActionState extends State<IconAction> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final color = widget.color ?? (widget.active ? c.accent : c.muted);
    return Tooltip(
      message: widget.tooltip,
      waitDuration: const Duration(milliseconds: 450),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(widget.size / 2),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: widget.filled || _hover
                    ? (widget.active
                        ? c.accent.withValues(alpha: 0.16)
                        : c.surfaceAlt)
                    : Colors.transparent,
                shape: BoxShape.circle,
                border: widget.filled ? Border.all(color: c.border) : null,
              ),
              child: Icon(widget.icon, size: widget.size * 0.47, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

class ProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final Gradient? gradient;
  final Color? trackColor;
  final bool animate;

  const ProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.gradient,
    this.trackColor,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final clamped = value.clamp(0.0, 1.0);
    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: trackColor ?? c.surfaceHi),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: clamped,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: gradient ?? c.accentGradient,
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (!animate) return bar;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: clamped),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: trackColor ?? c.surfaceHi),
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: v,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: gradient ?? c.accentGradient,
                    borderRadius: BorderRadius.circular(height),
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

class SegmentItem<T> {
  final T value;
  final String label;
  final IconData? icon;
  final String? badge;
  const SegmentItem({
    required this.value,
    required this.label,
    this.icon,
    this.badge,
  });
}

class SegmentedTabs<T> extends StatelessWidget {
  final List<SegmentItem<T>> items;
  final T value;
  final ValueChanged<T> onChanged;
  final bool expand;
  final bool dense;

  const SegmentedTabs({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.expand = false,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surface.withValues(alpha: c.isDark ? 0.55 : 0.7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: items.map((item) {
          final selected = item.value == value;
          final child = AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(
              horizontal: dense ? 12 : 16,
              vertical: dense ? 7 : 9,
            ),
            decoration: BoxDecoration(
              color: selected ? c.surfaceHi : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: selected ? Border.all(color: c.borderStrong) : null,
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: c.isDark ? 0.18 : 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (item.icon != null) ...[
                  Icon(
                    item.icon,
                    size: dense ? 15 : 16,
                    color: selected ? c.accent : c.muted,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: dense ? 12 : 12.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? c.text : c.muted,
                  ),
                ),
                if (item.badge != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: c.surface.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item.badge!,
                      style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: c.muted),
                    ),
                  ),
                ],
              ],
            ),
          );
          return expand
              ? Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onChanged(item.value),
                      borderRadius: BorderRadius.circular(10),
                      child: Center(child: child),
                    ),
                  ),
                )
              : Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => onChanged(item.value),
                    borderRadius: BorderRadius.circular(10),
                    child: child,
                  ),
                );
        }).toList(),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 17,
                        letterSpacing: -0.3,
                      ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle!,
                    style: TextStyle(fontSize: 12, color: c.muted),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class TagChip extends StatelessWidget {
  final String label;
  final Color? color;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool selected;
  final bool dense;

  const TagChip({
    super.key,
    required this.label,
    this.color,
    this.icon,
    this.onTap,
    this.selected = false,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final tint = color ?? c.muted;
    final chip = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 3.5 : 5,
      ),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: selected ? 0.20 : 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: tint.withValues(alpha: selected ? 0.45 : 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 11 : 12, color: tint),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: dense ? 10 : 11,
              fontWeight: FontWeight.w600,
              color: tint,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return chip;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: chip,
    );
  }
}

Color priorityColor(TaskPriority priority, HanaColors c) {
  return switch (priority) {
    TaskPriority.low => c.mint,
    TaskPriority.medium => c.amber,
    TaskPriority.high => c.rose,
  };
}

Color statusColor(TaskStatus status, HanaColors c) {
  return switch (status) {
    TaskStatus.todo => c.faint,
    TaskStatus.doing => c.amber,
    TaskStatus.done => c.mint,
  };
}

class TaskCheck extends StatelessWidget {
  final TaskStatus status;
  final VoidCallback? onTap;
  final double size;

  const TaskCheck({
    super.key,
    required this.status,
    this.onTap,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final done = status == TaskStatus.done;
    final doing = status == TaskStatus.doing;
    final color = done ? c.mint : (doing ? c.amber : c.borderStrong);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? c.mint : (doing ? c.amber.withValues(alpha: 0.12) : Colors.transparent),
            border: Border.all(color: color, width: 1.6),
          ),
          child: done
              ? Icon(Icons.check_rounded, size: size * 0.62, color: Colors.black)
              : (doing
                  ? Center(
                      child: Container(
                        width: size * 0.34,
                        height: size * 0.34,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: c.amber),
                      ),
                    )
                  : null),
        ),
      ),
    );
  }
}

class TaskListTile extends StatefulWidget {
  final StudyTask task;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;
  final VoidCallback? onMore;
  final bool showDue;
  final bool showScope;
  final EdgeInsetsGeometry padding;

  const TaskListTile({
    super.key,
    required this.task,
    this.onTap,
    this.onToggle,
    this.onMore,
    this.showDue = false,
    this.showScope = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  });

  @override
  State<TaskListTile> createState() => _TaskListTileState();
}

class _TaskListTileState extends State<TaskListTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final task = widget.task;
    final done = task.isDone;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: _hover ? c.surfaceAlt.withValues(alpha: 0.75) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hover ? c.border : Colors.transparent,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: widget.padding,
              child: Row(
                children: [
                  TaskCheck(status: task.status, onTap: widget.onToggle),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            height: 1.3,
                            color: done ? c.faint : c.text,
                            decoration: done ? TextDecoration.lineThrough : null,
                            decorationColor: c.faint,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              task.subject,
                              style: TextStyle(fontSize: 10.5, color: c.muted),
                            ),
                            _Dot(color: priorityColor(task.priority, c), size: 4),
                            Text(
                              '${task.estimateMinutes}m',
                              style: TextStyle(fontSize: 10.5, color: c.faint),
                            ),
                            if (widget.showDue) ...[
                              _Dot(color: c.faint, size: 3),
                              Text(
                                shortDate(task.due),
                                style: TextStyle(fontSize: 10.5, color: c.faint),
                              ),
                            ],
                            if (widget.showScope)
                              TagChip(
                                label: task.scope.label,
                                dense: true,
                                color: c.accent,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (widget.onMore != null)
                    IconAction(
                      icon: Icons.more_horiz_rounded,
                      tooltip: 'Target options',
                      size: 32,
                      onPressed: widget.onMore,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  final double size;
  const _Dot({required this.color, this.size = 4});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? caption;
  final Color color;
  final Widget? trailing;

  const StatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
    required this.color,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      radius: 20,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.18)),
            ),
            child: Icon(icon, size: 19, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'InterDisplay',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5, color: c.muted),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return Padding(
      padding: padding,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.accent.withValues(alpha: 0.09),
                border: Border.all(color: c.accent.withValues(alpha: 0.16)),
              ),
              child: Icon(icon, size: 25, color: c.accent),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14.5),
            ),
            const SizedBox(height: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, height: 1.5, color: c.muted),
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 14),
              GhostButton(label: actionLabel!, onPressed: onAction, icon: Icons.add_rounded),
            ],
          ],
        ),
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget? actions;

  const PageHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 640;
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (eyebrow != null) ...[
              Text(
                eyebrow!.toUpperCase(),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                  color: c.accent,
                ),
              ),
              const SizedBox(height: 7),
            ],
            Text(
              title,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontSize: narrow ? 28 : 32,
                  ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 5),
              Text(
                subtitle!,
                style: TextStyle(fontSize: 13, color: c.muted, height: 1.4),
              ),
            ],
          ],
        );
        if (actions == null) return text;
        if (narrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [text, const SizedBox(height: 16), actions!],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [Expanded(child: text), const SizedBox(width: 20), actions!],
        );
      },
    );
  }
}

class SubjectChipPicker extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final List<String> subjects;

  const SubjectChipPicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.subjects,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.hana;
    final shown = subjects.where((s) => s.trim().isNotEmpty).take(7).toList();
    if (value.trim().isNotEmpty && !shown.contains(value)) shown.add(value);
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: shown
          .map((s) => TagChip(
                label: s,
                selected: s == value,
                color: s == value ? c.accent : c.muted,
                onTap: () => onChanged(s),
              ))
          .toList(),
    );
  }
}

class DividerLine extends StatelessWidget {
  final double height;
  const DividerLine({super.key, this.height = 1});
  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      color: context.hana.border,
    );
  }
}

class FadeIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final double offset;
  const FadeIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 10,
  });

  @override
  State<FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<FadeIn> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : Offset(0, widget.offset / 100),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
