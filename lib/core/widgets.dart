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

/// Pretty message ticks, drawn with round strokes so they stay crisp
/// and cute at small sizes: one soft tick = sent, two = delivered,
/// two glowing sky ticks = read. Animates when the state changes.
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
    if (read) {
      paint.shader = const LinearGradient(
        colors: [Color(0xFF38BDF8), Color(0xFF22D3EE)],
      ).createShader(Offset.zero & size);
    } else {
      paint.color = Colors.white.withValues(alpha: 0.78);
    }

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
  const ChatWallpaper({super.key, required this.index, this.child});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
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
