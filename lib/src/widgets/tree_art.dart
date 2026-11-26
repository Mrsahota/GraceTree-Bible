import 'dart:math';

import 'package:flutter/material.dart';

import '../themes/app_theme.dart';

/// Appends a quadratic Bezier curve from [from] via [control] to [to] as a
/// short polyline. (Uses only moveTo/lineTo, which exist on every Path.)
void _quadraticTo(Path path, Offset from, Offset control, Offset to,
    {int segments = 14}) {
  for (var i = 1; i <= segments; i++) {
    final t = i / segments;
    final mt = 1 - t;
    path.lineTo(
      mt * mt * from.dx + 2 * mt * t * control.dx + t * t * to.dx,
      mt * mt * from.dy + 2 * mt * t * control.dy + t * t * to.dy,
    );
  }
}

/// Paints a wallpaper: gradient sky, optional stars/hills/ground and the
/// "grace tree" (trunk, branches, leafy canopy, golden fruit). Deterministic.
class GraceTreePainter extends CustomPainter {
  final WallpaperDef wallpaper;
  final double treeScale;

  GraceTreePainter(this.wallpaper, {this.treeScale = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final bg = Paint()
      ..shader = LinearGradient(
        colors: wallpaper.gradient,
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);
    canvas.drawRect(rect, bg);

    final rnd = Random(42);

    if (wallpaper.stars) {
      final p = Paint()..color = Colors.white.withValues(alpha: 0.85);
      for (var i = 0; i < 70; i++) {
        final x = rnd.nextDouble() * size.width;
        final y = rnd.nextDouble() * size.height * 0.55;
        final r = rnd.nextDouble() * 1.6 + 0.4;
        canvas.drawCircle(Offset(x, y), r, p);
      }
    }

    final groundY = size.height * 0.88;

    if (wallpaper.hills) {
      final hp = Paint()..color = wallpaper.trunk.withValues(alpha: 0.22);
      final h0 = size.height * 0.84;
      final path = Path()..moveTo(0, h0);
      _quadraticTo(path, Offset(0, h0),
          Offset(size.width * 0.25, size.height * 0.70),
          Offset(size.width * 0.5, h0));
      _quadraticTo(path, Offset(size.width * 0.5, h0),
          Offset(size.width * 0.75, size.height * 0.96),
          Offset(size.width, size.height * 0.82));
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.close();
      canvas.drawPath(path, hp);
    }

    // ground strip
    final gp = Paint()..color = wallpaper.trunk.withValues(alpha: 0.5);
    canvas.drawRect(
        Rect.fromLTWH(0, groundY, size.width, size.height - groundY), gp);

    // ---- the grace tree ----
    final cx = size.width / 2;
    final h = size.height * 0.52 * treeScale;

    // trunk
    final trunkPath = Path();
    final baseL = Offset(cx - h * 0.045, groundY);
    final topL = Offset(cx - h * 0.012, groundY - h * 0.72);
    final topR = Offset(cx + h * 0.012, groundY - h * 0.72);
    final baseR = Offset(cx + h * 0.045, groundY);
    trunkPath.moveTo(baseL.dx, baseL.dy);
    _quadraticTo(trunkPath, baseL,
        Offset(cx - h * 0.02, groundY - h * 0.5), topL);
    trunkPath.lineTo(topR.dx, topR.dy);
    _quadraticTo(
        trunkPath, topR, Offset(cx + h * 0.02, groundY - h * 0.5), baseR);
    trunkPath.close();
    canvas.drawPath(trunkPath, Paint()..color = wallpaper.trunk);

    // branches
    final bp = Paint()
      ..color = wallpaper.trunk
      ..strokeWidth = h * 0.018
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final dir in [-1.0, 1.0]) {
      canvas.drawLine(Offset(cx + dir * h * 0.01, groundY - h * 0.66),
          Offset(cx + dir * h * 0.16, groundY - h * 0.80), bp);
      canvas.drawLine(Offset(cx + dir * h * 0.01, groundY - h * 0.60),
          Offset(cx + dir * h * 0.10, groundY - h * 0.72), bp);
    }

    // leafy canopy
    final canopyY = groundY - h * 0.86;
    for (var i = 0; i < 46; i++) {
      final ang = rnd.nextDouble() * 2 * pi;
      final rad = rnd.nextDouble();
      final fx = cx + cos(ang) * rad * h * 0.30;
      final fy = canopyY + sin(ang) * rad * h * 0.24;
      final fr = h * (0.05 + rnd.nextDouble() * 0.075);
      final c = wallpaper.leaves[i % wallpaper.leaves.length];
      canvas.drawCircle(
          Offset(fx, fy), fr, Paint()..color = c.withValues(alpha: 0.92));
    }

    // golden fruit
    final fp = Paint()..color = Colors.amberAccent.withValues(alpha: 0.95);
    for (var i = 0; i < 14; i++) {
      final ang = rnd.nextDouble() * 2 * pi;
      final rad = rnd.nextDouble() * 0.8;
      canvas.drawCircle(
        Offset(cx + cos(ang) * rad * h * 0.26, canopyY + sin(ang) * rad * h * 0.20),
        h * 0.012,
        fp,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Full-bleed wallpaper behind the given child.
class WallpaperBackground extends StatelessWidget {
  final WallpaperDef wallpaper;
  final Widget child;

  const WallpaperBackground({
    super.key,
    required this.wallpaper,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
            child: CustomPaint(painter: GraceTreePainter(wallpaper))),
        child,
      ],
    );
  }
}

/// Small standalone tree logo.
class TreeLogo extends StatelessWidget {
  final double size;
  final WallpaperDef? wallpaper;

  const TreeLogo({super.key, required this.size, this.wallpaper});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.14),
        child: Image.asset(
          'assets/images/app_icon.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => CustomPaint(
            painter: GraceTreePainter(wallpaper ?? wallpaperById('orchard')),
          ),
        ),
      ),
    );
  }
}
