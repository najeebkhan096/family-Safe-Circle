import 'dart:ui';

import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:flutter/material.dart';

/// Avatar wrapped in the signature Halo status ring.
class HaloRingAvatar extends StatelessWidget {
  const HaloRingAvatar({super.key, required this.member, this.size = 48});
  final FamilyMember member;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final ring = switch (member.status) {
      MemberStatus.online => t.aurora,
      MemberStatus.driving => LinearGradient(
        colors: [t.warning, t.warning.withValues(alpha: .4)],
      ),
      MemberStatus.sos => LinearGradient(colors: [t.error, t.error]),
      _ => LinearGradient(colors: [t.border, t.border]),
    };
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: ring),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: member.color,
          border: Border.all(color: t.card, width: 2.5),
        ),
        alignment: Alignment.center,
        child: Text(
          member.initials,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: size * .30,
          ),
        ),
      ),
    );
  }
}

/// E1 card on `card` surface with r-lg corners.
class HaloCard extends StatelessWidget {
  const HaloCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Sp.s16),
    this.onTap,
    this.color,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return Container(
      decoration: BoxDecoration(
        color: color ?? t.card,
        borderRadius: BorderRadius.circular(Rd.lg),
        boxShadow: t.e1,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(Rd.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Frosted glass card for surfaces floating over the map.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Sp.s16),
    this.radius = Rd.lg,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: t.glassSurface,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: t.border.withValues(alpha: .7)),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// 56dp Aurora-gradient primary button with glow.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return AnimatedScaleButton(
      onTap: onPressed,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          gradient: t.aurora,
          borderRadius: BorderRadius.circular(Rd.md),
          boxShadow: t.glow,
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: Sp.s8),
            ],
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: .1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tonal secondary button.
class TonalButton extends StatelessWidget {
  const TonalButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return AnimatedScaleButton(
      onTap: onPressed,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: t.primaryContainer,
          borderRadius: BorderRadius.circular(Rd.md),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: t.onPrimaryContainer, size: 20),
              const SizedBox(width: Sp.s8),
            ],
            Text(
              label,
              style: TextStyle(
                color: t.onPrimaryContainer,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Universal press feedback: scale .97 over 110ms.
class AnimatedScaleButton extends StatefulWidget {
  const AnimatedScaleButton({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  State<AnimatedScaleButton> createState() => _AnimatedScaleButtonState();
}

class _AnimatedScaleButtonState extends State<AnimatedScaleButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? .97 : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutQuad,
        child: widget.child,
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.bg,
    required this.fg,
    this.dot = false,
  });
  final String label;
  final Color bg;
  final Color fg;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class BatteryPill extends StatelessWidget {
  const BatteryPill({super.key, required this.member});
  final FamilyMember member;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final (bg, fg) = member.battery <= 15
        ? (t.errorContainer, t.error)
        : member.battery <= 30
        ? (t.warningContainer, t.warning)
        : (t.successContainer, t.success);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            member.charging ? Icons.bolt_rounded : Icons.battery_std_rounded,
            size: 13,
            color: fg,
          ),
          const SizedBox(width: 3),
          Text(
            '${member.battery}%',
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// `label-sm` uppercase section eyebrow.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.label, {super.key, this.action, this.onAction});
  final String label;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return Row(
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.4,
            color: t.textSecondary,
          ),
        ),
        const Spacer(),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              action!,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: t.primary,
              ),
            ),
          ),
      ],
    );
  }
}

/// Rounded icon tile used in list rows and cards.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    required this.colorKey,
    this.size = 40,
  });
  final IconData icon;
  final String colorKey;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final (bg, fg) = switch (colorKey) {
      'teal' => (t.tealContainer, t.teal),
      'violet' => (t.violet.withValues(alpha: .18), t.violet),
      'warning' => (t.warningContainer, t.warning),
      'error' => (t.errorContainer, t.error),
      'success' => (t.successContainer, t.success),
      _ => (t.primaryContainer, t.primary),
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Rd.sm),
      ),
      child: Icon(icon, color: fg, size: size * .55),
    );
  }
}

/// Stylized branded map placeholder (roads on mapTint) with member pins.
class MockMap extends StatelessWidget {
  const MockMap({
    super.key,
    this.members = const [],
    this.pinSize = 40,
    this.onPinTap,
    this.selected,
  });
  final List<FamilyMember> members;
  final double pinSize;
  final ValueChanged<FamilyMember>? onPinTap;
  final FamilyMember? selected;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return LayoutBuilder(
      builder: (context, box) => Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _MapPainter(t)),
          for (final m in members)
            Positioned(
              left: m.mapOffset.dx * box.maxWidth - pinSize / 2,
              top: m.mapOffset.dy * box.maxHeight - pinSize / 2,
              child: GestureDetector(
                onTap: onPinTap == null ? null : () => onPinTap!(m),
                child: AnimatedScale(
                  scale: selected == m ? 1.15 : 1,
                  duration: HaloMotion.base,
                  curve: HaloMotion.easeOutBack,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: t.e2,
                        ),
                        child: HaloRingAvatar(member: m, size: pinSize),
                      ),
                      if (m.status == MemberStatus.driving &&
                          m.speedKmh != null)
                        Container(
                          margin: const EdgeInsets.only(top: 3),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: t.warningContainer,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '${m.speedKmh} km/h',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: t.warning,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.t);
  final HaloTokens t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = t.mapTint);
    final road = Paint()
      ..color = t.mapRoad
      ..strokeCap = StrokeCap.round;

    void h(double y, double w) => canvas.drawLine(
      Offset(-10, size.height * y),
      Offset(size.width + 10, size.height * y),
      road..strokeWidth = w,
    );
    void v(double x, double w) => canvas.drawLine(
      Offset(size.width * x, -10),
      Offset(size.width * x, size.height + 10),
      road..strokeWidth = w,
    );

    h(.24, 8);
    h(.55, 5);
    h(.82, 7);
    v(.20, 6);
    v(.52, 4);
    v(.84, 8);

    // Diagonal avenue.
    canvas.drawLine(
      Offset(0, size.height * .95),
      Offset(size.width, size.height * .35),
      road..strokeWidth = 6,
    );

    // Park block.
    final park = Paint()..color = t.teal.withValues(alpha: .12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .58,
          size.height * .06,
          size.width * .2,
          size.height * .12,
        ),
        const Radius.circular(12),
      ),
      park,
    );
    // Water.
    final water = Paint()..color = t.primary.withValues(alpha: .10);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .04,
          size.height * .60,
          size.width * .13,
          size.height * .3,
        ),
        const Radius.circular(16),
      ),
      water,
    );
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.t != t;
}
