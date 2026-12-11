import 'dart:math';
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

enum PenKind { circle, strike }

/// 채점자가 빨간펜으로 긋는 표시. 동그라미(정답)·빗금(고른 오답).
/// 선이 그려지는 과정이 보이도록 경로를 앞에서부터 잘라 그린다.
class PenMark extends StatefulWidget {
  const PenMark({
    super.key,
    required this.kind,
    required this.child,
    this.delay = Duration.zero,
  });
  final PenKind kind;
  final Widget child;
  final Duration delay;

  @override
  State<PenMark> createState() => _PenMarkState();
}

class _PenMarkState extends State<PenMark> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _PenPainter(
      widget.kind,
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic),
    ),
    child: widget.child,
  );
}

class _PenPainter extends CustomPainter {
  _PenPainter(this.kind, this.t) : super(repaint: t);
  final PenKind kind;
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t.value == 0) return;
    final path = kind == PenKind.circle ? _loop(size) : _strike(size);
    final paint = Paint()
      ..color = Palette.redPen
      ..style = PaintingStyle.stroke
      ..strokeWidth = kind == PenKind.circle ? 2.6 : 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final PathMetric m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * t.value), paint);
    }
  }

  /// 손으로 그린 타원: 시작과 끝이 겹치고, 반지름이 조금씩 흔들린다.
  static Path _loop(Size s) {
    final c = s.center(Offset.zero);
    final rx = s.width / 2 + 16;
    final ry = s.height / 2 + 8;
    final p = Path();
    const n = 72;
    const start = -2.5;
    const sweep = 2 * pi * 1.07;
    for (var i = 0; i <= n; i++) {
      final k = i / n;
      final a = start + sweep * k;
      final wob = 1 + 0.025 * sin(k * pi * 3) + 0.04 * k;
      final pt = Offset(
        c.dx + cos(a) * rx * wob,
        c.dy + sin(a) * ry * wob - 2 * k,
      );
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    return p;
  }

  /// 살짝 올라가는 한 줄 빗금.
  static Path _strike(Size s) => Path()
    ..moveTo(-6, s.height * 0.58)
    ..quadraticBezierTo(
      s.width * 0.5,
      s.height * 0.46,
      s.width + 6,
      s.height * 0.42,
    );

  @override
  bool shouldRepaint(_PenPainter old) => old.kind != kind;
}

/// 비어 있는 화면. 화면 정가운데(가로·세로)에 둔다.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.note});
  final String title;
  final String note;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, textAlign: TextAlign.center, style: AppText.title),
            const SizedBox(height: Gap.s),
            Text(
              note,
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(height: 1.6),
            ),
          ],
        ),
      ),
    ),
  );
}
