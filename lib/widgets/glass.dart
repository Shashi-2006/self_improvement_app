// ─────────────────────────────────────────────────────────────────────────────
// LIQUID GLASS — Apple's liquid-glass look, hand-rolled in pure Flutter.
//
// No new pub dependency (pub.dev is blocked on this machine): each glass
// piece is a BackdropFilter blur plus a translucent tint, a 1px gradient
// border that is brighter on the top edge (the specular highlight), a soft
// top inner highlight, and a soft drop shadow. Primary CTAs use it; ghost
// and secondary buttons stay exactly as the mockup has them.
//
// GlassButton tints:
//   green  — the accent CTA (Start timer, Finish, Build my plan, ...)
//   blue   — the water log button
//   amber  — the "Give me another one" reality-check button
//   danger — "Off - block them" in the focus-lock ask
// The tint is thin (about 0.40 alpha) so the blurred background shows
// through and the button reads as glass, not a solid gradient. The
// label ink follows the theme - white on the dark frosted face, dark
// ink on the light one - so labels stay fully legible in both themes
// without a heavy tint. A strong 1px gradient border (brighter on the
// top edge) and a soft top highlight sell the glass edge.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum GlassTint { green, blue, amber, danger }

/// A primary CTA with the liquid-glass treatment. Same size and type as the
/// mockup's .btn (13px radius, 13.5px, weight 700, 42px min height) with a
/// 0.98 press scale.
class GlassButton extends StatefulWidget {
  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.tint = GlassTint.green,
    this.icon,
    this.enabled = true,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final GlassTint tint;
  final IconData? icon;
  final bool enabled;
  final bool expanded;

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final enabled = widget.enabled && widget.onPressed != null;
    final (Color top, Color bottom) = switch (widget.tint) {
      GlassTint.green => (p.accentBright, p.accent),
      GlassTint.blue => (p.blue, p.blue),
      GlassTint.amber => (p.amber, p.amber),
      GlassTint.danger => (p.danger, p.danger),
    };
    // Label ink follows the theme, not the tint: the frosted face is
    // dark in dark mode and pale in light mode, so white ink reads on
    // one and dark ink on the other. The old per-tint ink (near-black
    // on green, white on danger) only worked with a near-opaque tint.
    final text = p.isDark ? Colors.white : p.ink;
    // Translucent tint: thin enough that the blurred background shows
    // through and the button reads as glass.
    const tintAlpha = 0.40;
    final borderTop = Colors.white.withValues(alpha: p.isDark ? 0.70 : 0.90);
    final borderBottom =
        Colors.white.withValues(alpha: p.isDark ? 0.15 : 0.40);
    final highlight =
        Colors.white.withValues(alpha: p.isDark ? 0.45 : 0.55);

    final content = Row(
      mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: 18, color: text),
          const SizedBox(width: 7),
        ],
        Flexible(
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: text,
            ),
          ),
        ),
      ],
    );

    Widget button = AnimatedScale(
      scale: _pressed && enabled ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 120),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color: p.accentShadow,
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          // 1px gradient border: brighter on the top edge.
          child: Container(
            padding: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [borderTop, borderBottom],
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        top.withValues(alpha: tintAlpha),
                        bottom.withValues(alpha: tintAlpha),
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Soft top inner highlight.
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: 24,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [highlight, highlight.withValues(alpha: 0)],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: content,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.expanded) {
      button = SizedBox(width: double.infinity, child: button);
    }

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: () => setState(() => _pressed = false),
      onTap: enabled ? widget.onPressed : null,
      child: button,
    );
  }
}

/// The mockup's ghost button: translucent ink background, no blur, same
/// size and press scale as the glass buttons.
class GhostButton extends StatefulWidget {
  const GhostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = false,
    this.enabled = true,
    this.danger = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;
  final bool enabled;

  /// Danger styling (red-tinted background and text).
  final bool danger;

  @override
  State<GhostButton> createState() => _GhostButtonState();
}

class _GhostButtonState extends State<GhostButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final enabled = widget.enabled && widget.onPressed != null;
    Widget button = AnimatedScale(
      scale: _pressed && enabled ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 120),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          decoration: BoxDecoration(
            color: widget.danger ? p.dangerBg : p.ghostBg,
            borderRadius: BorderRadius.circular(13),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize:
                widget.expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  size: 18,
                  color: widget.danger ? p.dangerText : p.ink,
                ),
                const SizedBox(width: 7),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: widget.danger ? p.dangerText : p.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (widget.expanded) {
      button = SizedBox(width: double.infinity, child: button);
    }
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: () => setState(() => _pressed = false),
      onTap: enabled ? widget.onPressed : null,
      child: button,
    );
  }
}

/// The floating glass shell for the bottom tab bar: translucent, blurred,
/// with a soft border and shadow — the mockup's tabbar-bg, lifted off the
/// page instead of docked to it. Same glass treatment as GlassButton:
/// thin tint so the blurred page shows through, strong 1px gradient
/// border, soft top highlight.
class GlassBar extends StatelessWidget {
  const GlassBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final borderTop = Colors.white.withValues(alpha: p.isDark ? 0.70 : 0.90);
    final borderBottom =
        Colors.white.withValues(alpha: p.isDark ? 0.15 : 0.40);
    final highlight =
        Colors.white.withValues(alpha: p.isDark ? 0.45 : 0.55);
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: p.popShadow,
      ),
      // 1px gradient border: brighter on the top edge.
      child: Container(
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [borderTop, borderBottom],
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              decoration: BoxDecoration(
                // Thin shell tint: the blurred page shows through, so
                // the bar reads as glass instead of a solid slab.
                color: p.tabbarBg.withValues(alpha: 0.60),
                borderRadius: BorderRadius.circular(21),
              ),
              child: Stack(
                children: [
                  // Soft top inner highlight.
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: 24,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            highlight,
                            highlight.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    child: child,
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
