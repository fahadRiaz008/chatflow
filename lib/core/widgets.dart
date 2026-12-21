import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'theme.dart';
import 'utils.dart';

void flowSnack(String title, String message, {bool error = false}) {
  Get.snackbar(
    title,
    message,
    snackPosition: SnackPosition.BOTTOM,
    margin: EdgeInsets.all(14),
    borderRadius: 14,
    backgroundColor: error ? FlowColors.danger : FlowColors.tealDark,
    colorText: Colors.white,
    duration: const Duration(seconds: 3),
  );
}

class FlowAvatar extends StatelessWidget {
  final String name;
  final String photo;
  final double radius;
  final bool online;
  final bool showRing;
  final bool ringSeen;
  const FlowAvatar({
    super.key,
    required this.name,
    this.photo = '',
    this.radius = 24,
    this.online = false,
    this.showRing = false,
    this.ringSeen = false,
  });

  @override
  Widget build(BuildContext context) {
    final initials = name.trim().isEmpty
        ? '?'
        : name.trim().split(RegExp(r'\s+')).take(2).map((w) => w[0]).join().toUpperCase();
    Widget avatar = CircleAvatar(
      radius: radius,
      backgroundColor: FlowColors.avatarColor(name),
      backgroundImage: photo.isNotEmpty ? NetworkImage(photo) : null,
      child: photo.isEmpty
          ? Text(initials,
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: radius * 0.72))
          : null,
    );
    if (showRing) {
      avatar = Container(
        padding: const EdgeInsets.all(2.6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: ringSeen
              ? const LinearGradient(colors: [Color(0xFFB9C4CC), Color(0xFFB9C4CC)])
              : const LinearGradient(
                  colors: [Color(0xFF818CF8), Color(0xFF4F46E5), Color(0xFF8B5CF6)]),
        ),
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.surface,
          ),
          child: avatar,
        ),
      );
    }
    if (!online) return avatar;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: radius * 0.52,
            height: radius * 0.52,
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6),
              shape: BoxShape.circle,
              border: Border.all(
                  color: Theme.of(context).colorScheme.surface, width: 2.2),
            ),
          ),
        ),
      ],
    );
  }
}

/// ChatFlow "C Flow" app icon, drawn in code so its colours always match
/// the selected colour theme (Deep Ocean, Molten Gold, Coral Sunset, ...).
/// Same mark as the launcher/PWA icon: a bold C with chat dots inside and
/// a coral live dot on the lower tip.
class CFlowIcon extends StatelessWidget {
  final double size;
  const CFlowIcon({super.key, this.size = 112});

  @override
  Widget build(BuildContext context) {
    final palette = FlowThemes.current;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.nav, palette.primaryDeep],
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: palette.primary.withValues(alpha: 0.4),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: CustomPaint(painter: _CFlowPainter(palette)),
    );
  }
}

class _CFlowPainter extends CustomPainter {
  final FlowPalette palette;
  const _CFlowPainter(this.palette);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final center = Offset(s / 2, s / 2);
    final radius = s * 0.32;
    final stroke = s * 0.125;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // The C: theme gradient sweeping from primary to gradient end.
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        // Mono Minimal's primary is near-black, so its C goes silver-white
        // to stay visible on the black tile.
        colors: palette.id == 'mono_minimal'
            ? const [Color(0xFF9CA3AF), Colors.white]
            : [palette.gradientEnd, palette.primary],
      ).createShader(rect);
    canvas.drawArc(rect, 0.73, 4.82, false, arcPaint);

    // Chat dots inside the C.
    final dotColors = [Colors.white, palette.softBubble, Colors.white];
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(center.dx + (i - 1) * s * 0.117, center.dy),
        s * 0.041,
        Paint()..color = dotColors[i],
      );
    }

    // Coral live dot on the lower-right tip of the C.
    final tip = Offset(
      center.dx + radius * math.cos(0.73),
      center.dy + radius * math.sin(0.73),
    );
    canvas.drawCircle(tip, stroke * 0.27, Paint()..color = FlowColors.coral);
  }

  @override
  bool shouldRepaint(_CFlowPainter old) => old.palette.id != palette.id;
}

/// Signature animated "flow waves" backdrop (paint once per frame phase,
/// cheap sine paths; used on splash/auth/empty states).
class FlowWaves extends StatefulWidget {
  final double opacity;
  const FlowWaves({super.key, this.opacity = 0.16});
  @override
  State<FlowWaves> createState() => _FlowWavesState();
}

class _FlowWavesState extends State<FlowWaves>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(seconds: 9))
    ..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) => CustomPaint(
        painter: _WavePainter(_c.value, widget.opacity),
        size: Size.infinite,
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double phase;
  final double opacity;
  _WavePainter(this.phase, this.opacity);
  @override
  void paint(Canvas canvas, Size size) {
    final colors = [FlowColors.emerald, FlowColors.tickBlue, FlowColors.violet];
    for (var i = 0; i < 3; i++) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 26 - i * 6
        ..color = colors[i].withValues(alpha: opacity - i * 0.035);
      final path = Path();
      final baseY = size.height * (0.72 + i * 0.09);
      for (var x = -20.0; x <= size.width + 20; x += 8) {
        final y = baseY +
            math.sin((x / size.width * 2.2 + phase * 2 + i * 0.7) * math.pi) *
                26;
        if (x == -20) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.phase != phase;
}

/// Soft scroll reveal: fade + 56px rise (Fahad's standing web rule),
/// staggered by [index].
class SoftReveal extends StatefulWidget {
  final Widget child;
  final int index;
  const SoftReveal({super.key, required this.child, this.index = 0});
  @override
  State<SoftReveal> createState() => _SoftRevealState();
}

class _SoftRevealState extends State<SoftReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 620));
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 40 * (widget.index % 8)), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: curve,
      builder: (_, child) => Opacity(
        opacity: curve.value,
        child: Transform.translate(
            offset: Offset(0, 56 * (1 - curve.value)), child: child),
      ),
      child: widget.child,
    );
  }
}

class Ticks extends StatelessWidget {
  final TickState state;
  final double size;
  Ticks({super.key, required this.state, this.size = 16});
  @override
  Widget build(BuildContext context) {
    final color = state == TickState.read
        ? FlowColors.tickBlue
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
    if (state == TickState.sent) {
      return Icon(Icons.check, size: size, color: color);
    }
    return SizedBox(
      width: size + 5,
      child: Stack(children: [
        Icon(Icons.check, size: size, color: color),
        Positioned(
            left: 5, child: Icon(Icons.check, size: size, color: color)),
      ]),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
                gradient: FlowColors.flowGradient, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 36),
          ),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6))),
          if (actionLabel != null) ...[
            const SizedBox(height: 16),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ]),
      ),
    );
  }
}

class UnreadBadge extends StatelessWidget {
  final int count;
  final bool muted;
  const UnreadBadge({super.key, required this.count, this.muted = false});
  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    return Container(
      constraints: const BoxConstraints(minWidth: 21),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: muted ? const Color(0xFF9A9AB0) : FlowColors.coral,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(count > 99 ? '99+' : '$count',
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
    );
  }
}
