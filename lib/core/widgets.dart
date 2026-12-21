import 'dart:convert';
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
        : name
              .trim()
              .split(RegExp(r'\s+'))
              .take(2)
              .map((w) => w[0])
              .join()
              .toUpperCase();
    Widget avatar = CircleAvatar(
      radius: radius,
      backgroundColor: FlowColors.avatarColor(name),
      backgroundImage: photo.isNotEmpty ? NetworkImage(photo) : null,
      child: photo.isEmpty
          ? Text(
              initials,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: radius * 0.72,
              ),
            )
          : null,
    );
    if (showRing) {
      avatar = Container(
        padding: const EdgeInsets.all(2.6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: ringSeen
              ? const LinearGradient(
                  colors: [Color(0xFFB9C4CC), Color(0xFFB9C4CC)],
                )
              : const LinearGradient(
                  colors: [
                    Color(0xFF818CF8),
                    Color(0xFF4F46E5),
                    Color(0xFF8B5CF6),
                  ],
                ),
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
                color: Theme.of(context).colorScheme.surface,
                width: 2.2,
              ),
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

/// Splash icon that fills with liquid (wave surface rising) over ~1s.
class LiquidFillIcon extends StatefulWidget {
  final double size;
  const LiquidFillIcon({super.key, this.size = 118});

  @override
  State<LiquidFillIcon> createState() => _LiquidFillIconState();
}

class _LiquidFillIconState extends State<LiquidFillIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = FlowThemes.current;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) {
        final t = Curves.easeInOut.transform(_c.value);
        return ClipRRect(
          borderRadius: BorderRadius.circular(widget.size * 0.28),
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              children: [
                Opacity(opacity: 0.35, child: CFlowIcon(size: widget.size)),
                Positioned.fill(
                  child: CustomPaint(painter: _LiquidPainter(t, palette)),
                ),
                CFlowIcon(size: widget.size),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LiquidPainter extends CustomPainter {
  final double t;
  final FlowPalette palette;
  const _LiquidPainter(this.t, this.palette);

  @override
  void paint(Canvas canvas, Size size) {
    final level = size.height * (1 - t);
    final path = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width; x += 4) {
      final y = level + math.sin(x / 16 + t * 9) * 5 * (1 - t);
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            palette.gradientEnd.withValues(alpha: 0.55),
            palette.primary.withValues(alpha: 0.75),
          ],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_LiquidPainter old) => old.t != t;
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
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat();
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
        final y =
            baseY +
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
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );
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
          offset: Offset(0, 56 * (1 - curve.value)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// WhatsApp-style ticks, unmistakable at a glance:
/// one grey tick = sent, two grey ticks = delivered,
/// two bright blue ticks = read.
class Ticks extends StatelessWidget {
  final TickState state;
  final double size;
  const Ticks({super.key, required this.state, this.size = 16});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      transitionBuilder: (child, anim) => ScaleTransition(
        scale: Tween(
          begin: 0.6,
          end: 1.0,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutBack)),
        child: FadeTransition(opacity: anim, child: child),
      ),
      child: CustomPaint(
        key: ValueKey(state),
        size: Size(size * 1.45, size),
        painter: _TicksPainter(state),
      ),
    );
  }
}

class _TicksPainter extends CustomPainter {
  final TickState state;
  const _TicksPainter(this.state);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final read = state == TickState.read;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.17
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // WhatsApp colours: grey until read, then bright blue.
    paint.color = read ? const Color(0xFF53BDEB) : const Color(0xFFB3C2C9);

    void tick(double left) {
      final path = Path()
        ..moveTo(left, h * 0.56)
        ..lineTo(left + w * 0.20, h * 0.80)
        ..lineTo(left + w * 0.52, h * 0.22);
      canvas.drawPath(path, paint);
    }

    if (state == TickState.sent) {
      tick(w * 0.22);
    } else {
      tick(0);
      tick(w * 0.34);
    }
  }

  @override
  bool shouldRepaint(_TicksPainter old) => old.state != state;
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: FlowColors.flowGradient,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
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
        gradient: muted
            ? null
            : const LinearGradient(
                colors: [Color(0xFFFB7185), Color(0xFFF43F5E)],
              ),
        color: muted ? const Color(0xFF9A9AB0) : null,
        borderRadius: BorderRadius.circular(11),
        boxShadow: muted
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFFF43F5E).withValues(alpha: 0.4),
                  blurRadius: 7,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Cute textured chat wallpaper: soft gradient plus a drawn pattern
/// (bubbles, hearts, stars, confetti...) chosen from the chat 3-dot menu.
class ChatWallpaper extends StatelessWidget {
  final int index;
  final Widget? child;

  /// Base64 gallery image when index == -1 (user's own wallpaper).
  final String? customImage;
  const ChatWallpaper({
    super.key,
    required this.index,
    this.child,
    this.customImage,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (index < 0 && customImage != null && customImage!.isNotEmpty) {
      return ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.memory(base64Decode(customImage!), fit: BoxFit.cover),
            Container(
              color: (dark ? Colors.black : Colors.white).withValues(
                alpha: 0.25,
              ),
            ),
            ?child,
          ],
        ),
      );
    }
    final photo = Wallpapers.photoUrl(index);
    if (photo != null) {
      return ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              photo,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: Wallpapers.colors(index, dark),
                  ),
                ),
              ),
            ),
            Container(
              color: (dark ? Colors.black : Colors.white).withValues(
                alpha: dark ? 0.38 : 0.30,
              ),
            ),
            ?child,
          ],
        ),
      );
    }
    return ClipRect(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: Wallpapers.colors(index, dark),
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: CustomPaint(
          painter: _WallpaperPatternPainter(index, dark),
          child: child,
        ),
      ),
    );
  }
}

/// Small wallpaper preview tile used in the picker sheets.
class WallpaperThumb extends StatelessWidget {
  final int index;
  final bool selected;
  final double width;
  final double height;
  const WallpaperThumb({
    super.key,
    required this.index,
    required this.selected,
    this.width = 64,
    this.height = 88,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected
              ? FlowColors.emerald
              : Colors.grey.withValues(alpha: 0.4),
          width: selected ? 2.6 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: ChatWallpaper(
          index: index,
          child: selected
              ? Center(
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: FlowColors.emerald,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _WallpaperPatternPainter extends CustomPainter {
  final int index;
  final bool dark;
  const _WallpaperPatternPainter(this.index, this.dark);

  double _jitter(int a, int b, double amp) =>
      math.sin(a * 127.1 + b * 311.7) * amp;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final pattern = Wallpapers.patterns[index % Wallpapers.patterns.length];
    final accent = Wallpapers.accent(index, dark);
    // Soft mesh-gradient blobs in theme colours, under the motif layer,
    // so the wallpaper feels rich instead of flat pastel.
    final theme = FlowThemes.current;
    void blob(Offset c, double r, Color color, double alpha) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: alpha),
              color.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    final blobAlpha = dark ? 0.20 : 0.16;
    blob(
      Offset(size.width * 0.12, size.height * 0.08),
      size.width * 0.55,
      theme.gradientEnd,
      blobAlpha,
    );
    blob(
      Offset(size.width * 0.92, size.height * 0.38),
      size.width * 0.5,
      accent,
      blobAlpha,
    );
    blob(
      Offset(size.width * 0.25, size.height * 0.92),
      size.width * 0.6,
      theme.primary,
      blobAlpha * 0.85,
    );
    final ink = accent.withValues(alpha: dark ? 0.26 : 0.30);
    final softInk = Colors.white.withValues(alpha: dark ? 0.10 : 0.35);
    final fill = Paint()..color = ink;
    final softFill = Paint()..color = softInk;
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    // ---- Premium designs (Claude-consulted), patterns 11-22 ----
    final glow = theme.gradientEnd;
    Paint line(Color c, double a, double w) => Paint()
      ..color = c.withValues(alpha: a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    Paint fillP(Color c, double a) => Paint()..color = c.withValues(alpha: a);
    final rnd = math.Random(42 + pattern);

    if (pattern == 11) {
      // Abyssal Silk: aurora mesh + grain.
      final spots = [
        (0.1, 0.1),
        (0.9, 0.25),
        (0.3, 0.55),
        (0.85, 0.75),
        (0.15, 0.95),
      ];
      for (var i = 0; i < spots.length; i++) {
        blob(
          Offset(size.width * spots[i].$1, size.height * spots[i].$2),
          size.longestSide * (0.5 + i * 0.07),
          i.isEven ? accent : glow,
          dark ? 0.22 : 0.16,
        );
      }
      for (var i = 0; i < 500; i++) {
        canvas.drawCircle(
          Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height),
          0.6,
          fillP(accent, 0.05),
        );
      }
      return;
    }
    if (pattern == 12) {
      // Gatsby Fan: art-deco semicircle fans.
      const r = 36.0;
      var row = 0;
      for (var y = 0.0; y < size.height + r; y += r, row++) {
        for (
          var x = (row.isOdd ? r : 0.0);
          x < size.width + r * 2;
          x += r * 2
        ) {
          for (final f in [1.0, 0.75, 0.5, 0.25]) {
            canvas.drawArc(
              Rect.fromCircle(center: Offset(x, y), radius: r * f),
              math.pi,
              math.pi,
              false,
              line(f == 1 ? accent : glow, f == 1 ? 0.20 : 0.10, 1),
            );
          }
          for (var k = 0; k <= 4; k++) {
            final a = math.pi + k * math.pi / 4;
            canvas.drawLine(
              Offset(x + math.cos(a) * r * 0.25, y + math.sin(a) * r * 0.25),
              Offset(x + math.cos(a) * r * 0.5, y + math.sin(a) * r * 0.5),
              line(glow, 0.10, 1),
            );
          }
        }
      }
      return;
    }
    if (pattern == 13) {
      // Survey Lines: topographic contour rings.
      final hills = [
        for (var i = 0; i < 6; i++)
          Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height),
      ];
      for (final hill in hills) {
        for (var ring = 1; ring <= 7; ring++) {
          final path = Path();
          for (var a = 0.0; a <= math.pi * 2 + 0.1; a += 0.15) {
            final wob =
                1 + 0.18 * math.sin(a * 3 + ring) + 0.1 * math.cos(a * 5);
            final pt = Offset(
              hill.dx + math.cos(a) * ring * 26 * wob,
              hill.dy + math.sin(a) * ring * 20 * wob,
            );
            if (a == 0) {
              path.moveTo(pt.dx, pt.dy);
            } else {
              path.lineTo(pt.dx, pt.dy);
            }
          }
          canvas.drawPath(
            path,
            line(
              ring % 5 == 0 ? accent : glow,
              ring % 5 == 0 ? 0.20 : 0.10,
              ring % 5 == 0 ? 1.6 : 0.8,
            ),
          );
        }
      }
      return;
    }
    if (pattern == 14) {
      // Cut Crystal: jittered triangle facets.
      const cell = 72.0;
      final pts = <List<Offset>>[];
      for (var y = -cell; y < size.height + cell; y += cell) {
        final rowPts = <Offset>[];
        for (var x = -cell; x < size.width + cell; x += cell) {
          rowPts.add(
            Offset(
              x + _jitter(x.toInt(), y.toInt(), 22),
              y + _jitter(y.toInt(), x.toInt(), 22),
            ),
          );
        }
        pts.add(rowPts);
      }
      for (var r = 0; r < pts.length - 1; r++) {
        for (var c = 0; c < pts[r].length - 1; c++) {
          final a = pts[r][c],
              b = pts[r][c + 1],
              d = pts[r + 1][c],
              e = pts[r + 1][c + 1];
          for (final tri in [
            [a, b, d],
            [b, e, d],
          ]) {
            final shade = (math.sin(tri[0].dx * 0.7 + tri[0].dy) + 1) / 2;
            final path = Path()
              ..moveTo(tri[0].dx, tri[0].dy)
              ..lineTo(tri[1].dx, tri[1].dy)
              ..lineTo(tri[2].dx, tri[2].dy)
              ..close();
            canvas.drawPath(path, fillP(accent, shade * 0.10));
            canvas.drawPath(path, line(glow, 0.06, 0.8));
          }
        }
      }
      return;
    }
    if (pattern == 15) {
      // Gilded Vein: marble veins, layered strokes.
      for (var v = 0; v < 4; v++) {
        var pos = Offset(rnd.nextDouble() * size.width * 0.5, -10);
        var heading = 0.9;
        final path = Path()..moveTo(pos.dx, pos.dy);
        while (pos.dy < size.height + 10) {
          heading += (rnd.nextDouble() - 0.5) * 0.7;
          heading += (0.95 - heading) * 0.08;
          pos += Offset(math.sin(heading) * 14, math.cos(heading) * 14);
          path.lineTo(pos.dx, pos.dy);
        }
        canvas.drawPath(path, line(accent, 0.05, 10));
        canvas.drawPath(path, line(accent, 0.12, 3));
        canvas.drawPath(path, line(glow, 0.38, 0.9));
      }
      return;
    }
    if (pattern == 16) {
      // Hanami Drift: sakura petals.
      void petal(Offset c, double len, double rot, double a) {
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(rot);
        final path = Path()
          ..moveTo(0, 0)
          ..cubicTo(
            -0.55 * len,
            -0.25 * len,
            -0.5 * len,
            -0.9 * len,
            -0.15 * len,
            -len,
          )
          ..lineTo(0, -0.85 * len)
          ..lineTo(0.15 * len, -len)
          ..cubicTo(0.5 * len, -0.9 * len, 0.55 * len, -0.25 * len, 0, 0);
        canvas.drawPath(path, fillP(glow, a));
        canvas.restore();
      }

      void flower(Offset c, double len) {
        for (var k = 0; k < 5; k++) {
          petal(c, len, k * math.pi * 2 / 5, 0.20);
        }
        canvas.drawCircle(c, len * 0.16, fillP(accent, 0.40));
      }

      flower(Offset(size.width * 0.85, size.height * 0.12), 26);
      flower(Offset(size.width * 0.72, size.height * 0.24), 18);
      flower(Offset(size.width * 0.14, size.height * 0.88), 24);
      flower(Offset(size.width * 0.28, size.height * 0.78), 16);
      for (var i = 0; i < 34; i++) {
        petal(
          Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height),
          7 + rnd.nextDouble() * 7,
          rnd.nextDouble() * math.pi * 2,
          0.14,
        );
      }
      return;
    }
    if (pattern == 17) {
      // Horizon Grid: neon perspective + striped sun.
      final horizon = size.height * 0.66;
      final sunC = Offset(size.width / 2, horizon);
      canvas.drawCircle(sunC, size.width * 0.22, fillP(glow, 0.16));
      for (var i = -12; i <= 12; i++) {
        canvas.drawLine(
          Offset(size.width / 2, horizon),
          Offset(size.width / 2 + i * 56, size.height),
          line(accent, 0.20, 1),
        );
      }
      for (var k = 0; k <= 12; k++) {
        final y = horizon + (size.height - horizon) * math.pow(k / 12, 2.2);
        canvas.drawLine(
          Offset(0, y),
          Offset(size.width, y),
          line(accent, 0.20, 1),
        );
      }
      for (var i = 0; i < 60; i++) {
        canvas.drawCircle(
          Offset(
            rnd.nextDouble() * size.width,
            rnd.nextDouble() * horizon * 0.9,
          ),
          1,
          fillP(accent, 0.22),
        );
      }
      return;
    }
    if (pattern == 18) {
      // Pressroom: halftone dots fading from corners.
      const step = 14.0;
      var row = 0;
      for (var y = step / 2; y < size.height; y += step, row++) {
        for (
          var x = step / 2 + (row.isOdd ? step / 2 : 0);
          x < size.width;
          x += step
        ) {
          final dTop = (Offset(x, y) - Offset(size.width, 0)).distance;
          final dBot = (Offset(x, y) - Offset(0, size.height)).distance;
          final r1 =
              4.5 * math.pow(math.max(0, 1 - dTop / (size.height * 0.75)), 2);
          final r2 =
              4.5 * math.pow(math.max(0, 1 - dBot / (size.height * 0.75)), 2);
          if (r1 > 0.4)
            canvas.drawCircle(Offset(x, y), r1.toDouble(), fillP(accent, 0.20));
          if (r2 > 0.4)
            canvas.drawCircle(Offset(x, y), r2.toDouble(), fillP(glow, 0.16));
        }
      }
      return;
    }
    if (pattern == 19) {
      // Kumiko Lattice: asanoha triangle joinery.
      const side = 56.0;
      final hgt = side * 0.866;
      var row = 0;
      for (var y = 0.0; y < size.height + hgt; y += hgt, row++) {
        for (
          var x = (row.isOdd ? side / 2 : 0.0) - side;
          x < size.width + side;
          x += side
        ) {
          final a = Offset(x, y + hgt);
          final b = Offset(x + side / 2, y);
          final c = Offset(x + side, y + hgt);
          final centroid = Offset(x + side / 2, y + hgt * 0.66);
          for (final seg in [
            [a, b],
            [b, c],
            [c, a],
            [centroid, a],
            [centroid, b],
            [centroid, c],
          ]) {
            canvas.drawLine(
              seg[0] + const Offset(1, 1),
              seg[1] + const Offset(1, 1),
              line(Colors.black, 0.05, 0.9),
            );
            canvas.drawLine(seg[0], seg[1], line(accent, 0.13, 0.9));
          }
        }
      }
      return;
    }
    if (pattern == 20) {
      // Star Atlas: constellations + sparkles.
      final count = (size.width * size.height / 2500).round();
      for (var i = 0; i < count; i++) {
        canvas.drawCircle(
          Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height),
          0.5 + rnd.nextDouble(),
          fillP(accent, 0.14 + rnd.nextDouble() * 0.2),
        );
      }
      for (var g = 0; g < 7; g++) {
        var pos = Offset(
          rnd.nextDouble() * size.width,
          rnd.nextDouble() * size.height,
        );
        for (var k = 0; k < 5; k++) {
          final next =
              pos +
              Offset(
                (rnd.nextDouble() - 0.3) * 90,
                (rnd.nextDouble() - 0.5) * 90,
              );
          canvas.drawLine(pos, next, line(glow, 0.22, 0.7));
          canvas.drawCircle(pos, 2.2, fillP(glow, 0.45));
          pos = next;
        }
        _star(canvas, pos, 8, fillP(glow, 0.45));
      }
      return;
    }
    if (pattern == 21) {
      // Folded Satin: filled ribbon bands.
      for (var i = 0; i < 7; i++) {
        final y0 = size.height * (i / 7);
        final path = Path()
          ..moveTo(-20, y0 + size.height * 0.25)
          ..cubicTo(
            size.width * 0.3,
            y0 - 40,
            size.width * 0.6,
            y0 + 90,
            size.width + 20,
            y0 - 30,
          )
          ..lineTo(size.width + 20, y0 + 70)
          ..cubicTo(
            size.width * 0.6,
            y0 + 180,
            size.width * 0.3,
            y0 + 50,
            -20,
            y0 + size.height * 0.25 + 100,
          )
          ..close();
        canvas.drawPath(path, fillP(i.isEven ? accent : glow, 0.10));
      }
      return;
    }
    if (pattern == 22) {
      // Pocket Doodles: premium line icons, sparse.
      const cell = 64.0;
      var row = 0;
      for (var y = cell / 2; y < size.height; y += cell, row++) {
        var col = 0;
        for (
          var x = cell / 2 + (row.isOdd ? cell / 2 : 0);
          x < size.width;
          x += cell, col++
        ) {
          final c = Offset(x + _jitter(col, row, 7), y + _jitter(row, col, 7));
          final paint = line(
            (row * 7 + col) % 7 == 0 ? accent : glow,
            0.20,
            1.4,
          );
          canvas.save();
          canvas.translate(c.dx, c.dy);
          canvas.rotate(_jitter(col, row, 0.3));
          switch ((row * 3 + col) % 6) {
            case 0: // paper plane
              canvas.drawPath(
                Path()
                  ..moveTo(-11, 0)
                  ..lineTo(11, -8)
                  ..lineTo(3, 10)
                  ..lineTo(0, 2)
                  ..close(),
                paint,
              );
              break;
            case 1: // heart
              _heart(canvas, Offset.zero, 11, fillP(glow, 0.20));
              break;
            case 2: // moon
              canvas.drawArc(
                Rect.fromCircle(center: Offset.zero, radius: 10),
                -1.2,
                4.2,
                false,
                paint,
              );
              canvas.drawArc(
                Rect.fromCircle(center: const Offset(5, -3), radius: 8),
                -1.2,
                4.2,
                false,
                paint,
              );
              break;
            case 3: // music note
              canvas.drawLine(const Offset(6, -11), const Offset(6, 7), paint);
              canvas.drawCircle(const Offset(1, 9), 4.5, fillP(glow, 0.22));
              break;
            case 4: // star
              _star(canvas, Offset.zero, 11, fillP(glow, 0.20));
              break;
            default: // camera
              canvas.drawRRect(
                RRect.fromRectAndRadius(
                  Rect.fromCenter(center: Offset.zero, width: 24, height: 17),
                  const Radius.circular(4),
                ),
                paint,
              );
              canvas.drawCircle(Offset.zero, 5, paint);
          }
          canvas.restore();
        }
      }
      return;
    }

    // ---- Themed premium designs 23-30 (stars/cars/cricket/...) ----
    if (pattern >= 23) {
      const cell = 110.0;
      var row = 0;
      for (var y = cell / 2; y < size.height + cell; y += cell, row++) {
        var col = 0;
        for (
          var x = cell / 2 + (row.isOdd ? cell / 2 : 0);
          x < size.width + cell;
          x += cell, col++
        ) {
          final c = Offset(
            x + _jitter(col, row, 14),
            y + _jitter(row, col, 14),
          );
          final main = (row + col).isEven ? accent : glow;
          canvas.save();
          canvas.translate(c.dx, c.dy);
          canvas.rotate(_jitter(col, row, 0.22));
          switch (pattern) {
            case 23: // Starry Night
              _star(canvas, Offset.zero, 17, fillP(main, 0.30));
              _star(canvas, const Offset(26, 18), 8, fillP(glow, 0.28));
              canvas.drawCircle(
                const Offset(-24, -16),
                2.4,
                fillP(accent, 0.35),
              );
              break;
            case 24: // Speed Cars
              final body = Path()
                ..moveTo(-30, 8)
                ..quadraticBezierTo(-28, -4, -14, -6)
                ..quadraticBezierTo(-6, -17, 6, -16)
                ..quadraticBezierTo(20, -14, 28, -4)
                ..quadraticBezierTo(32, 2, 30, 8)
                ..close();
              canvas.drawPath(body, fillP(main, 0.26));
              canvas.drawLine(
                const Offset(-34, 14),
                const Offset(34, 14),
                line(main, 0.30, 2),
              );
              for (final wx in [-17.0, 17.0]) {
                canvas.drawCircle(Offset(wx, 10), 6.5, fillP(main, 0.42));
                canvas.drawCircle(
                  Offset(wx, 10),
                  2.6,
                  fillP(Colors.white, 0.7),
                );
              }
              break;
            case 25: // Cricket Fever: bat, ball, stumps
              canvas.save();
              canvas.rotate(-0.6);
              canvas.drawRRect(
                RRect.fromRectAndRadius(
                  Rect.fromCenter(
                    center: const Offset(0, 8),
                    width: 15,
                    height: 44,
                  ),
                  const Radius.circular(6),
                ),
                fillP(main, 0.28),
              );
              canvas.drawRect(
                Rect.fromCenter(
                  center: const Offset(0, -24),
                  width: 6,
                  height: 22,
                ),
                fillP(main, 0.40),
              );
              canvas.restore();
              canvas.drawCircle(const Offset(24, 16), 10, fillP(glow, 0.38));
              canvas.drawArc(
                Rect.fromCircle(center: const Offset(24, 16), radius: 10),
                -1.1,
                2.2,
                false,
                line(Colors.white, 0.75, 1.4),
              );
              for (var i = -1; i <= 1; i++) {
                canvas.drawLine(
                  Offset(-26 + i * 7.0, -20),
                  Offset(-26 + i * 7.0, 12),
                  line(main, 0.34, 3),
                );
              }
              break;
            case 26: // Football Arena
              canvas.drawCircle(Offset.zero, 21, fillP(Colors.white, 0.55));
              canvas.drawCircle(Offset.zero, 21, line(main, 0.38, 1.8));
              final pent = Path();
              for (var k = 0; k < 5; k++) {
                final a = -math.pi / 2 + k * math.pi * 2 / 5;
                final pt = Offset(math.cos(a) * 8, math.sin(a) * 8);
                if (k == 0) {
                  pent.moveTo(pt.dx, pt.dy);
                } else {
                  pent.lineTo(pt.dx, pt.dy);
                }
              }
              pent.close();
              canvas.drawPath(pent, fillP(main, 0.45));
              for (var k = 0; k < 5; k++) {
                final a = -math.pi / 2 + k * math.pi * 2 / 5;
                canvas.drawLine(
                  Offset(math.cos(a) * 8, math.sin(a) * 8),
                  Offset(math.cos(a) * 20, math.sin(a) * 20),
                  line(main, 0.38, 1.4),
                );
              }
              break;
            case 27: // Space Trip: planet + rocket trail
              canvas.drawCircle(Offset.zero, 16, fillP(main, 0.30));
              canvas.drawOval(
                Rect.fromCenter(center: Offset.zero, width: 58, height: 17),
                line(glow, 0.38, 2.4),
              );
              _star(canvas, const Offset(30, -24), 8, fillP(glow, 0.34));
              canvas.drawCircle(const Offset(-30, 22), 2.4, fillP(accent, 0.4));
              break;
            case 28: // Music Beats
              canvas.drawLine(
                const Offset(8, -20),
                const Offset(8, 12),
                line(main, 0.4, 2.6),
              );
              canvas.drawLine(
                const Offset(8, -20),
                const Offset(24, -14),
                line(main, 0.4, 2.6),
              );
              canvas.drawLine(
                const Offset(24, -14),
                const Offset(24, 8),
                line(main, 0.4, 2.6),
              );
              canvas.drawCircle(const Offset(1, 14), 7, fillP(main, 0.38));
              canvas.drawCircle(const Offset(17, 10), 7, fillP(glow, 0.38));
              break;
            case 29: // Gaming Zone: controller
              canvas.drawRRect(
                RRect.fromRectAndRadius(
                  Rect.fromCenter(center: Offset.zero, width: 54, height: 32),
                  const Radius.circular(16),
                ),
                fillP(main, 0.26),
              );
              canvas.drawLine(
                const Offset(-16, -6),
                const Offset(-16, 6),
                line(Colors.white, 0.75, 3),
              );
              canvas.drawLine(
                const Offset(-22, 0),
                const Offset(-10, 0),
                line(Colors.white, 0.75, 3),
              );
              for (final o in [
                const Offset(14, -6),
                const Offset(22, 2),
                const Offset(6, 2),
              ]) {
                canvas.drawCircle(o, 3.4, fillP(glow, 0.55));
              }
              break;
            default: // Love Hearts
              _heart(canvas, Offset.zero, 18, fillP(main, 0.30));
              _heart(canvas, const Offset(26, 16), 10, fillP(glow, 0.28));
              _heart(canvas, const Offset(-26, -14), 8, fillP(accent, 0.26));
          }
          canvas.restore();
        }
      }
      return;
    }

    if (pattern == 7) {
      // Candy stripes: soft diagonal bands.
      final band = Paint()..color = ink.withValues(alpha: 0.10);
      for (var x = -size.height; x < size.width; x += 56) {
        final path = Path()
          ..moveTo(x, size.height)
          ..lineTo(x + 26, size.height)
          ..lineTo(x + 26 + size.height, 0)
          ..lineTo(x + size.height, 0)
          ..close();
        canvas.drawPath(path, band);
      }
      return;
    }
    if (pattern == 8) {
      // Notebook grid.
      final line = Paint()
        ..color = ink.withValues(alpha: 0.16)
        ..strokeWidth = 1;
      for (var x = 28.0; x < size.width; x += 28) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
      }
      for (var y = 28.0; y < size.height; y += 28) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
      }
      return;
    }
    if (pattern == 9) {
      // Layered ocean waves along the bottom half.
      for (var row = 0; row < 5; row++) {
        final baseY = size.height * (0.55 + row * 0.11);
        final path = Path();
        for (var x = -10.0; x <= size.width + 10; x += 8) {
          final y = baseY + math.sin(x / 46 + row * 1.3) * 13;
          if (x == -10) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }
        canvas.drawPath(
          path,
          Paint()
            ..color = ink.withValues(alpha: 0.13 + row * 0.035)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 9
            ..strokeCap = StrokeCap.round,
        );
      }
      return;
    }

    const spacing = 94.0;
    var row = 0;
    for (var y = spacing / 2; y < size.height + spacing; y += spacing) {
      var col = 0;
      for (var x = spacing / 2; x < size.width + spacing; x += spacing) {
        final cx = x + (row.isOdd ? spacing / 2 : 0) + _jitter(col, row, 9);
        final cy = y + _jitter(row, col, 9);
        final c = Offset(cx, cy);
        final alt = (row + col).isEven;
        switch (pattern) {
          case 0: // bubbles
            canvas.drawCircle(c, alt ? 17 : 10, stroke);
            canvas.drawCircle(c + const Offset(-4, -4), 2.6, softFill);
            break;
          case 1: // four-point stars + tiny dots
            _star(canvas, c, alt ? 14 : 9, alt ? fill : softFill);
            canvas.drawCircle(c + const Offset(20, 14), 2.2, fill);
            break;
          case 2: // clouds
            _cloud(canvas, c, alt ? 1.0 : 0.7, softFill);
            break;
          case 3: // hearts
            _heart(canvas, c, alt ? 14 : 10, alt ? fill : softFill);
            break;
          case 4: // confetti
            canvas.save();
            canvas.translate(cx, cy);
            canvas.rotate(_jitter(col, row, 0.9));
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(center: Offset.zero, width: 13, height: 5),
                const Radius.circular(2.5),
              ),
              alt ? fill : softFill,
            );
            canvas.restore();
            canvas.drawCircle(c + const Offset(16, 12), 2.6, fill);
            break;
          case 5: // leaves
            canvas.save();
            canvas.translate(cx, cy);
            canvas.rotate(0.7 + _jitter(col, row, 0.5));
            canvas.drawOval(
              Rect.fromCenter(center: Offset.zero, width: 10, height: 22),
              alt ? fill : softFill,
            );
            canvas.restore();
            break;
          case 10: // chat doodles: bubbles, hearts, stars, notes
            canvas.save();
            canvas.translate(cx, cy);
            canvas.rotate(_jitter(row, col, 0.35));
            final kind = (row * 3 + col) % 5;
            if (kind == 0) {
              // speech bubble with tail + dots
              final bubble = RRect.fromRectAndRadius(
                Rect.fromCenter(center: Offset.zero, width: 30, height: 22),
                const Radius.circular(8),
              );
              canvas.drawRRect(bubble, stroke);
              final tail = Path()
                ..moveTo(-6, 11)
                ..lineTo(-10, 19)
                ..lineTo(2, 11);
              canvas.drawPath(tail, stroke);
              for (var d = -1; d <= 1; d++) {
                canvas.drawCircle(Offset(d * 7.0, 0), 2, fill);
              }
            } else if (kind == 1) {
              _heart(canvas, Offset.zero, 12, fill);
            } else if (kind == 2) {
              _star(canvas, Offset.zero, 13, fill);
            } else if (kind == 3) {
              // music note
              canvas.drawLine(const Offset(6, -12), const Offset(6, 8), stroke);
              canvas.drawLine(
                const Offset(6, -12),
                const Offset(14, -8),
                stroke,
              );
              canvas.drawCircle(const Offset(1, 10), 5, fill);
            } else {
              // camera
              canvas.drawRRect(
                RRect.fromRectAndRadius(
                  Rect.fromCenter(center: Offset.zero, width: 28, height: 20),
                  const Radius.circular(5),
                ),
                stroke,
              );
              canvas.drawCircle(Offset.zero, 6, stroke);
              canvas.drawCircle(const Offset(9, -6), 1.8, fill);
            }
            canvas.restore();
            break;
          default: // 6 golden dots
            canvas.drawCircle(c, alt ? 5 : 3.2, fill);
            canvas.drawCircle(c + const Offset(22, 18), 2, softFill);
        }
        col++;
      }
      row++;
    }
  }

  void _star(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4 - math.pi / 2;
      final rad = i.isEven ? r : r * 0.38;
      final p = c + Offset(math.cos(angle) * rad, math.sin(angle) * rad);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _cloud(Canvas canvas, Offset c, double scale, Paint paint) {
    canvas.drawCircle(c + Offset(-11 * scale, 3 * scale), 9 * scale, paint);
    canvas.drawCircle(c + Offset(0, -3 * scale), 12 * scale, paint);
    canvas.drawCircle(c + Offset(12 * scale, 3 * scale), 9 * scale, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: c + Offset(0, 6 * scale),
          width: 34 * scale,
          height: 11 * scale,
        ),
        Radius.circular(6 * scale),
      ),
      paint,
    );
  }

  void _heart(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy + r * 0.85)
      ..cubicTo(
        c.dx - r * 1.25,
        c.dy,
        c.dx - r * 0.72,
        c.dy - r,
        c.dx,
        c.dy - r * 0.32,
      )
      ..cubicTo(
        c.dx + r * 0.72,
        c.dy - r,
        c.dx + r * 1.25,
        c.dy,
        c.dx,
        c.dy + r * 0.85,
      )
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WallpaperPatternPainter old) =>
      old.index != index || old.dark != dark;
}

/// Shows [builder] once a deferred library has loaded; a small spinner
/// meanwhile. Keeps heavy features (calls, emoji, video) out of the
/// first-load bundle.
class DeferredWidget extends StatelessWidget {
  final Future<void> Function() load;
  final Widget Function() builder;
  const DeferredWidget({super.key, required this.load, required this.builder});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: load(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.done) {
          if (snap.hasError) {
            return const Center(
              child: Text('Could not load. Please refresh the app.'),
            );
          }
          return builder();
        }
        return const Center(
          child: SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 2.6),
          ),
        );
      },
    );
  }
}

/// Clean professional menu card anchored directly under the button
/// that opened it (works on mobile and web two-pane).
Future<String?> showFlowMenu(
  BuildContext buttonContext, {
  required List<(String, IconData, String)> items,
  bool showLogout = false,
}) async {
  final palette = FlowThemes.current;
  final dark = Theme.of(buttonContext).brightness == Brightness.dark;
  final box = buttonContext.findRenderObject() as RenderBox?;
  final overlay =
      Overlay.of(buttonContext).context.findRenderObject() as RenderBox?;
  var anchor = const Offset(16, 76);
  if (box != null && overlay != null) {
    anchor = box.localToGlobal(
      Offset(box.size.width, box.size.height),
      ancestor: overlay,
    );
  }
  final screen = MediaQuery.sizeOf(buttonContext);
  const cardWidth = 262.0;
  final left = (anchor.dx - cardWidth).clamp(8.0, screen.width - cardWidth - 8);
  final top = (anchor.dy + 8).clamp(8.0, screen.height - 120);
  return showGeneralDialog<String>(
    context: buttonContext,
    barrierDismissible: true,
    barrierLabel: 'Menu',
    barrierColor: Colors.black.withValues(alpha: 0.22),
    transitionDuration: const Duration(milliseconds: 190),
    transitionBuilder: (_, anim, _, child) => FadeTransition(
      opacity: anim,
      child: ScaleTransition(
        scale: Tween(
          begin: 0.94,
          end: 1.0,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        alignment: Alignment.topRight,
        child: child,
      ),
    ),
    pageBuilder: (ctx, _, _) => Stack(
      children: [
        Positioned(
          left: left,
          top: top,
          width: cardWidth,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (dark ? palette.darkSurface : Colors.white).withValues(
                  alpha: 0.98,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: Colors.black.withValues(alpha: dark ? 0.2 : 0.06),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.20),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (value, icon, label) in items)
                    _FlowMenuRow(
                      icon: icon,
                      label: label,
                      color: palette.primaryDeep,
                      onTap: () => Navigator.pop(ctx, value),
                    ),
                  if (showLogout) ...[
                    const Divider(height: 14),
                    _FlowMenuRow(
                      icon: Icons.logout,
                      label: 'Log out',
                      color: FlowColors.danger,
                      bold: true,
                      onTap: () => Navigator.pop(ctx, 'logout'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _FlowMenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool bold;
  final VoidCallback onTap;
  const _FlowMenuRow({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                  color: bold ? color : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
